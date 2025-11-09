'=====================================================================================
'' Purpose : Claim Inbox
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Prasanna               25-May-2015           Initial
''  
''  Prasanna               11-Sep-2015          Loading claims by SqlDataSource and Change Error as link
''
''  Prasanna               15-Sep-2015          Fixed the Assigning User problem and Initial rendering DX Code and Proc Code problem.
''
''  Prasanna               16-Sep-2015          Added image button to show EDI Claim Histories.
''
'' Prasanna                24-Sep-2015          Paging enabled.While changing checkbox value clear the Claims Grid.
''
'' Vigneshwari             28-Sep-2015          Added Billing options in Insurance
''
'' Prasanna                07-Oct-2015          Removed Insurance and Cancel button and added these button in Claim Grid itself.
''                                              Displayed Edi Clm Hdr ID column in Edi Claim Histories window.
''
'' Prasanna                09-Oct-2015          Order by Changed for Edi Claim Histories retrieve query.
''                                              Date column moved first in Edi Claim Histories.
''
'' Prasanna                14-Oct-2015          Displayed Status Date instead of Report Date in EDIClaimHistories.
''
''Vijayalakshmi            02-Nov-2015          Refresh text set as empty
''
'' Prasanna                09-Nov-2015          Shows Batch ID and Payer Claim ID in EDIClaimHistories.
''                                              Preview option added in EDIClaimHistories. Status Changing restrictions implemented.
''
'' Prasanna                16-Nov-2015          New Claim Status('HOLD') added in claimStatus combo box.
''                                              Set Pagesize property to EdiClaimHistories Grid.
''
'' Prasanna                21-Nov-2015          While updating status, if Organization User is 'ECS' get the org_usr_id and sent to update query
''                                              Order By given to Proc Codes grid
''
'' Prasanna                10-Dec-2015         Displayed last billed carrier, Address1, Address2, City, State and Zip
''
'' KKSri                   21-Dec-2015         Temporarily allow ADS Claims in the screen though the ADS Billing Method is NONE ( For Muzzy Request as shutting down the AMD System to Softcare)
''
'' Prasanna                07-Jan-2016         Shows PAYER_CLAIM_CTRL_NO instead of PAYER_CLAIM_ID in EDIClaimHistories. Sorting enabled.
''
'' Prasanna                12-Jan-2016         Query changed in GetEDIClaimHistories()  
''
'' Prasanna                14-Jan-2016         Datatype changed for EDIClmHdrId in GetEDIClaimHistories(). Exposed error message.
''
'' Jaiyanthi               21-Jan-2016        Allignment Changes in RadWindow:rwEdiClaimHistories, and added a validation if no Clm # means hide the Preview Image Button
''
'' Prasanna                02-Feb-2016         Added a new image button for Corrected. Gave option to update Claim Payer Control #,Corrected ?  and Corrected Notes.
''                                             Added a new column Payer Control # , Corrected? and Corrected Notes.In all Combo Box did changes for dropdown selection using tab.
''
'' Jaiyanthi               02-Mar-2016         Added a new column clm_pat_acct_num in edi_billing_claim_histories table,These changes done in  RadWindow:rwEdiClaimHistories.
''
'' Prasanna                06-Apr-2016         Added a new Two Buttons for Receipt History and UTAB Notes History. Exposed ed_last_sent_date as Last Submit Date.
''                                             New status ('RESUBMIT') added in Claim Status combo box. Shows confimation for RESUBMIT claims while Process.
''
'' Prasanna                07-Apr-2016         Payer Control # validating when corrected_flag is checked.
''
'' Jaiyanthi               15-Apr-2016         Added a new image button for AR History, Deny and Allocation,In Deny Writeoff radio button added.Reordered All Columns in
''                                             rgClaims and Student and Last Billed Carrier as Link button to Show Student and Carrier Details. While edit rgClaims if Claim Status is ERROR
''                                             will show rwErrorText to enter ERROR_TEXT.
''
'' Prasanna                25-May-2016         All functionalities changed to client side.rgAMDProcCodes implemented with BatchEdit.
''
'' Prasanna                25-May-2016         Fixed issue on Changing Insurance record.
''
'' Prasanna                31-May-2016         RadWindow title Changed for  rwCorrected and rwPMStudent
''
'' Prasanna                08-Jun-2016         Exposed edi_first_sent_date column as 'First Submit Date'.
''
'' Jaiyanthi               10-Jun-2016         Set Sorting and Filtering for First Submit Date.
''
'' Jaiyanthi               12-Sep-2016         Set Client Side Filtering for rgClaims.
''
'' Vijaya Vaishnavi.J.M    13-Sep-2016         Add StyleSheet
''
'' Jaiyanthi               16-Sep-2016         Fixed issue in Paging
''
'' Sridevi K R             21-Oct-2016        Fixed System closed flag - Not Binding Issue
''
'' Balkis                  02-Nov-2016        Display CPT, Units and charge from amd_claim_details instead of pm_visit_proc_codes in GetProcCodes page method as per miranda suggestion.
''
'' Karthik                 17-Nov-2016        Fixed issue while filtering with date, changed order by clause in getClmDetailsHistory method.
''
'' Karthik                 07-Dec-2016        Fixed issue with Paging.
''
'' Karthik                 31-Jan-2017        Cleared rlbAmdProcCodes after update, used a local variable for passing xml as clob in saveProcCodes function.
''
'' Karthik                 01-Feb-2017        Implemented emailing functionality if exception occurs in saveProcCodes function.
''
'' Nandhinidevi            20-Feb-2017        Added Error and CCI Edit Made Grid as Child Grid for Claims.
''
'' Balkis                  24-Apr-2017        Use 'Left Join' instead of 'Join' for claim_allocation_codes table in getPostedClmDetails webmethod.
''
'' Nandhinidevi            11-May-2017        Added Export to Excel Option.
''
'' Priyanka                16-May-2017        Added Ath Trainer column in claims grid.

'' Priyanka                24-May-2017        Added Current AR Category column in claims grid.
''
'' Karthik                 01-Jun-2017        Fixed issue with sort icon after post back when student insurance info button is clicked.
''
'' RajaGanapathy           01-Aug-2017        Include Nutrition Claims.
''
'' Karthik                 18-Sep-2017        Fixed issue with date filter between and null functions.
''
'' Nandhinidevi            20-Oct-2017        Paging Implementation in EDIHistory Grid. 
''
'' Nandhinidevi            06-Nov-2017        Added Manual Claim Flag column in Claims Grid and Update the Units and Amtcharged
''                                            Column in Procedure Grid for ADS Claim Source.
''
'' Priyanka C.S.            30-Nov-2017        Added a Errors combo box in tblFilter.
''
'' Priyanka C.S.            11-Dec-2017        Fixed the School combo box issue. 
''
'' Priyanka C.S.            23-Jan-2018        Added a Current AR Owner column  in claims grid.
'' 
'' Krishnamoorthy S         08-Feb-2018        Added a Rebill Notes column while Editing claims and also show Rebill Notes in Notes(RadWindow)
''
'' Nandhinidevi,             19-Apr-2018        Added Rendering Prov Taxonomy column in Claims grid and adjust the window size for ucInsurenceInfo
'' Priyanka C.S
''
'' Nandhinidevi              10-May-2018        To change no_reply Mail Shows with a Error
''
'' Meenakshi                 05-Jun-2018        Added filter starts with and mark first match properties in rcbUserName
''
'' Priyanka C.S.             02-Aug-2018        Added Nutrition claim? column in claims grid.
''
'' Karthik                  10-Aug-2018         Modified Ajax settings for Insurance Info to enhance performance and to fix stu_id update issue.
''
'' Sushmitha.S.R.           22-Aug-2018         Added 'Current AR Category Age' Column In Grid.
''
'' Sushmitha.S.R.           07-Sep-2018         Query changed in 'GetClaims' and 'EportToExcelClm' function to fix EportToExcel issue.
''
'' Karthik                  28-Sep-2018         Fixed insurance info showing previous record issue.
''
'' Sangeetha M              18-Dec-2018         Disable the controls for 'View Claim Inbox page'
''
'' Bilal J                  01-Feb-2019         Added 'Authorization' Column In Grid.
''
'' Priyanka C.S.            04-Feb-2019         Changed report calling path via new webservice.
''
'' Yohapriyadharshni S      29-May-2019         Added 'Billing Provider' column in Grid.
'' 
'' Saranya R                18-Jun-2019         Query changed for Billing Provider (Showing rendering provider name which gets printed in box31 in HCFA form)
''
'' Balkis                   25-Jun-2019         Remove Billing provider column in grid.
''
'' Poorna K                 26-Jun-2019         Removed unwanted codes and revisit.
''
'' Poorna K                 01-Oct-2019         Hide Ajax Loading Panel after last record is processed in grid.
''
'' Poorna K                 02-Oct-2019         To fix EDIHistory downloading empty PDF.
''
'' Balkis                   16-Oct-2019         Added Injury Details window.
''
'' Madhumitha M             10-Dec-2019         Added GetPreAuthRespHistory Function For Exposing PreAuth History Window. 
''
'' Balabhuvana              09-Jan-2020         Added a new column in rgEdiClaimHistories and added a new function called ExportAttachment for PWk Attachment.
''
'' Poorna K                 06-Apr-2020         Changed the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                              To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''
'' Anusha S                 01-Jun-2020          Added trdxReportName parameter for report calling in imgRefView_OnClientClick()
''
'' Karthika R               04-Nov-2020         Rdf to Trdx Conversion and TrdxReport calling via New Webservice call for HCFAClaimPaper report. 
''
'' Pavithra R               29-Dec-2020         Added error column in Export to Excel.
''
''Jeevithamary T            03-Nov-2021         Added cov_clm_bch_id column in rgClaims. 
''
'' Deepika M                15-Jun-2022         Added creation_date column in rgClaims, rgAMDProcCodes and rwErrorText.
''
'' Deepika M                20-Jun-2022         Changed the creation_date column from amd_claim_hdrs to pm_visit_proc_codes table in GetProcCodes().
''
'' Mahalakshmi C            29-Aug-2022         Added where condition for reduce the records in GetStudents webmethod.
''
''Mahalakshmi C             29-Aug-2022         Change the filter condition in rcbSearchStudents.
''
''Mahalakshmi C             31-Aug-2022         Reverted the changes back to changeset #16102.
''
''Premalatha R,             02-Sep-2022         Added search button imgFindStudent for student search.
''Mahalakshmi C
''
''Prema Latha S             29-Dec-2023         Changed imgRefView_OnClientClick() for injury referral report download.
''
'========================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports System.IO
Imports System.Runtime.Serialization
Imports System.Collections.Generic
Imports Telerik.Web.UI.GridExcelBuilder
Imports ReportsWS

Partial Class PM_ClaimInbox
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim IsShowErrorClaims As Boolean = True
    Dim IsShowAllUserClaims As Boolean = False
    Dim con As OracleConnection
    Dim cmd As OracleCommand
    Dim chkShowAllChecked As String = ""
    Dim editClmHdrID As String
    Dim ClaimEditCancelFlag As Boolean = False
    Dim ClaimEditIndex As Integer = 0
    Dim GetFile As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx")) ''Added by Balkis on 16-Oct-2019 - for injury details
        ''Added by Sangeetha - 17-Dec-2018 - Start
        If Request("Context") = "View" Then
            rgClaims.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgClaims.MasterTableView.Columns.FindByUniqueName("Cancel").Visible = False
            rgClaims.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            rgAMDProcCodes.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            rbUTAB.Style.Add("display", "none")
            rbProcess.Style.Add("display", "none")
            hfReqContext.Value = Request("Context")
            TryCast(ucInsuranceInfo.FindControl("rgInsurance"), RadGrid).MasterTableView.Columns.FindByUniqueName("DeleteColumn").Visible = False
            Dim rdfUpdatePayer As RadDataForm = TryCast(ucInsuranceInfo.FindControl("rdfUpdatePayer"), RadDataForm)
            AddHandler rdfUpdatePayer.ItemCreated, AddressOf rdfUpdatePayer_ItemCreated
        End If
        ''Added by Sangeetha - 17-Dec-2018 - End

        sdsOrgUsersClaim.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsOrgEditUser.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        rwClaimCancel.VisibleOnPageLoad = False
        rwUTAB.VisibleOnPageLoad = False
        rwCorrectedClaim.VisibleOnPageLoad = False
        rwDeny.VisibleOnPageLoad = False
        rwARHistory.VisibleOnPageLoad = False
        rwErrorText.VisibleOnPageLoad = False

        rwCarrierName.VisibleOnPageLoad = False
        TryCast(ucInsuranceInfo.FindControl("hfShowExternal"), HiddenField).Value = "No"

        If TryCast(ucPMStudent.FindControl("hfStuID"), HiddenField).Value = "" Then
            rwPMStudent.VisibleOnPageLoad = False
        End If

        If Not Page.IsPostBack Then
            sdsOrgUsersClaim.SelectParameters("P_USER_NAME").DefaultValue = Session("Username")
            rcbUserName.SelectedValue = Session("org_usr_id")
            rcbErrorStatus.SelectedValue = "ERROR"
            rgClaims.DataSource = String.Empty
            rgClaims.DataBind()

            rgAmdDXCode.DataSource = String.Empty
            rgAmdDXCode.DataBind()

            rgAMDProcCodes.DataSource = String.Empty
            rgAMDProcCodes.DataBind()

            rgErrorDesc.DataSource = String.Empty
            rgErrorDesc.DataBind()

            rgCciEditMade.DataSource = String.Empty
            rgCciEditMade.DataBind()

            '' Added by Prasanna on 04-Apr-2016
            rgReceiptDetail.DataSource = String.Empty
            rgReceiptDetail.DataBind()

            rgUtabHistory.DataSource = String.Empty
            rgUtabHistory.DataBind()
        End If

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientTextChange = "rcbGroup_OnClientTextChange"
        rcbGroup.Width = Unit.Pixel(100)
        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"

    End Sub

    '' Added by Sangeetha M on 17-Dec-2018
    Protected Sub rdfUpdatePayer_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs)
        If Request("Context") = "View" Then
            If TypeOf e.Item Is RadDataFormEditableItem Then
                Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)

                TryCast(edititem.FindControl("rtbUpdate"), ImageButton).Visible = False
                TryCast(edititem.FindControl("rtbDelete"), ImageButton).Visible = False

            End If
        End If
    End Sub

    Protected Sub rgClaims_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgClaims.ItemDataBound
        '' Added by Sangeetha on 17-Dec-2018 - Start
        If Request("Context") = "View" Then
            rgClaims.MasterTableView.Columns.FindByUniqueName("CorrectedIcon").Visible = False
        End If
    End Sub

    Protected Sub rgClaims_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgClaims.PreRender
        ''Added by Sangeetha - 17-Dec-2018 - Start
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgAMDProcCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkibProcSaveChanges"), LinkButton).Text = ""
            TryCast(cmdItem.FindControl("lnkibProcSaveChanges"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkibProcSaveChanges"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibProcSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lnkProcCancelChanges"), LinkButton).Text = ""
            TryCast(cmdItem.FindControl("lnkProcCancelChanges"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkProcCancelChanges"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibProcCancelChanges"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function UtabClaims(ByVal clmHdrIDs As String, ByVal utabNotes As String) As String
        Dim l_ConnStr As New ConnString
        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim l_msg As OracleParameter
        Dim cmd As OracleCommand
        Dim retMsg As String = "SUCCESS"

        Try

            Dim l_UpdateQuery As String = " BEGIN " &
                                                " :P_MESSAGE := 'SUCCESS'; " &
                                                " UPDATE amd_claim_hdrs " &
                                                " SET " &
                                                    " status = 'UTAB' " &
                                                    " , error_notes = :P_UTAB_NOTES " &
                                                    " , amd_error_type = NULL " &
                                                " WHERE " &
                                                    " amd_clm_hdr_id IN ( " & clmHdrIDs & " ); " &
                                        " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                                        " :P_MESSAGE := SQLERRM ; " &
                                        " END; "

            con.Open()
            cmd = New OracleCommand(l_UpdateQuery, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_UTAB_NOTES", OracleType.VarChar, 4000).Value = utabNotes
            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            l_msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_msg)
            cmd.ExecuteNonQuery()

            l_msg.Value = l_msg.Value.ToString().Trim()
            If l_msg.Value <> "SUCCESS" Then
                retMsg = "ERROR|" & l_msg.Value.ToString.Replace("""", "'")
            End If

        Catch ex As Exception
            retMsg = "ERROR|" & ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
            con.Dispose()
        End Try

        Return retMsg
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function CancelClaim(ByVal amdClmHdrID As String, ByVal cancelReason As String) As String
        Dim l_ConnStr As New ConnString
        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim l_msg As OracleParameter
        Dim cmd As OracleCommand
        Dim retMsg As String = "SUCCESS"

        Try

            Dim l_CancelQuery As String = " DECLARE " &
                                                " l_amd_process_bch_num	NUMBER; " &
                                                " l_result                VARCHAR2(2000) := 'SUCCESS'; " &
                                            " BEGIN " &
                                                " :P_MESSAGE := 'SUCCESS' ; " &
                                                " /* Get a process batch number */ " &
                                                " SELECT cla_amd_process_bch_num_seq.NEXTVAL INTO l_amd_process_bch_num FROM DUAL ; " &
                                                " /* Insert the txn record */ " &
                                                " INSERT INTO " &
                                                    " amd_process_batches(amd_clm_hdr_id, amd_process_bch_num) " &
                                                " VALUES " &
                                                    " (:P_amd_clm_hdr_id, l_amd_process_bch_num) ; " &
                                                " /* Now call the Void Program */ " &
                                                " amd_clm_pkg.amd_void_claim  ( P_AMD_PROCESS_BCH_NUM     => l_amd_process_bch_num " &
                                                    " , P_CANCEL_REASON           => :P_CANCEL_REASON " &
                                                    " , P_RECREATE_FLAG           => :P_RECREATE_CLAIM " &
                                                    " , P_OWNER_PM_RES_ID         => :P_PM_RES_ID " &
                                                    " , P_AMD_CLM_HDR_ID          => NULL " &
                                                    " , P_CANCELLED_PORT_USER_ID  => NULL " &
                                                    " , P_PORT_SESSION_ID         => NULL " &
                                                    " , P_MESSAGE                 => l_result " &
                                                " ) ; " &
                                                " /* Show message and refresh screen */ " &
                                                " IF l_result <> 'SUCCESS' THEN " &
                                                    " :P_MESSAGE := l_result; " &
                                                " END IF; " &
                                            " END; "

            con.Open()
            cmd = New OracleCommand(l_CancelQuery, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_CANCEL_REASON", OracleType.VarChar, 4000).Value = cancelReason
            cmd.Parameters.Add("P_RECREATE_CLAIM", OracleType.VarChar, 1).Value = "N"
            cmd.Parameters.Add("P_PM_RES_ID", OracleType.Number, 10).Value = DBNull.Value
            cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = amdClmHdrID

            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            l_msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_msg)
            cmd.ExecuteNonQuery()

            l_msg.Value = l_msg.Value.ToString().Trim()
            If l_msg.Value <> "SUCCESS" Then
                retMsg = "ERROR|" & l_msg.Value.ToString.Replace("""", "'")
            End If

        Catch ex As Exception
            retMsg = "ERROR|" & ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
            con.Dispose()
        End Try

        Return retMsg
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ProcessClaims(ByVal amdClmHdrIDs As String) As String
        Dim l_ConnStr As New ConnString
        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim l_msg As OracleParameter
        Dim cmd As OracleCommand
        Dim retMsg As String = "SUCCESS"

        Try
            Dim l_ProcessQuery As String = " DECLARE " &
                                                " l_amd_process_bch_num     NUMBER; " &
                                        " BEGIN " &
                                                " SELECT cla_amd_process_bch_num_seq.NEXTVAL INTO l_amd_process_bch_num FROM DUAL ; " &
                                                " FOR amd_clm_hdr_rec IN ( " &
                                                    " SELECT ach.amd_clm_hdr_id FROM amd_claim_hdrs ach WHERE ach.amd_clm_hdr_id IN (" & amdClmHdrIDs & ") " &
                                                " ) " &
                                                " LOOP " &
                                                    " /* Insert the txn record	*/ " &
                                                    " INSERT INTO  " &
                                                        " amd_process_batches(amd_clm_hdr_id, amd_process_bch_num) " &
                                                    " VALUES " &
                                                        " (amd_clm_hdr_rec.amd_clm_hdr_id, l_amd_process_bch_num) ; " &
                                                " END LOOP ; " &
                                                " /* Now call the procss program	*/ " &
                                                " edi_pkg.edi_process_claims(l_amd_process_bch_num) ; " &
                                             " :P_MESSAGE := 'SUCCESS'; " &
                                            " EXCEPTION " &
                                                            " WHEN OTHERS THEN " &
                                                                            " :P_MESSAGE := 'PROBLEM IN PROCESSING CLAIM - ' || SQLERRM ; " &
                                                                            " ROLLBACK ; " &
                                        " END; "

            con.Open()
            cmd = New OracleCommand(l_ProcessQuery, con)
            cmd.CommandType = CommandType.Text
            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            l_msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_msg)
            cmd.ExecuteNonQuery()

            l_msg.Value = l_msg.Value.ToString().Trim()
            If l_msg.Value <> "SUCCESS" Then
                retMsg = "ERROR|" & l_msg.Value.ToString.Replace("""", "'")
            End If
            ' rgClaims.Rebind()
        Catch ex As Exception
            retMsg = "ERROR|" & ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
            con.Close()
        End Try

        Return retMsg
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetError(ByVal clmHdrID As String) As Generic.IList(Of ClaimError)
        Dim l_ConnStr As New ConnString
        Dim conError As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim daError As New OracleDataAdapter
        Dim cmdError As New OracleCommand
        Dim dsError As New Data.DataSet
        Dim errorList As New Generic.List(Of ClaimError)()
        Dim l_error As ClaimError

        Try
            conError.Open()
            Dim query As String = " SELECT " &
                                                 " aec.description ErrorDesc" &
                                                 " , aec.resolution Resolution" &
                                                 " , ae.error_text ErrorText" &
                                             " FROM" &
                                                 " amd_errors ae " &
                                                 " JOIN amd_error_codes aec ON (aec.AMD_ERR_CODE_ID = ae.AMD_ERR_CODE_ID )" &
                                             " WHERE" &
                                                 " ae.amd_clm_hdr_id = " & clmHdrID

            cmdError = New OracleCommand(query, conError)
            daError.SelectCommand = cmdError
            daError.Fill(dsError)

            For Each row As DataRow In dsError.Tables(0).Rows
                l_error = New ClaimError
                l_error.ErrorDesc = row("ErrorDesc").ToString
                l_error.Resolution = row("Resolution").ToString
                l_error.ErrorText = row("ErrorText").ToString
                l_error.ErrorMsg = "SUCCESS"
                errorList.Add(l_error)
            Next

        Catch ex As Exception
            l_error = New ClaimError
            l_error.ErrorMsg = "ERROR"
            errorList.Add(l_error)
        Finally
            dsError.Dispose()
            daError.Dispose()
            cmdError.Dispose()
            conError.Close()
        End Try

        Return errorList
    End Function

    '' Added by Prasanna on 16-Sep-2016 - Begin
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetEDIClaimHistories(ByVal clmHdrID As String, ByVal CurrentPageIndex As Int16, ByVal PageSize As Int16) As Generic.IList(Of EDIClaimHistories)
        Dim l_ConnStr As New ConnString
        Dim conError As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim daError As New OracleDataAdapter
        Dim cmdError As New OracleCommand
        Dim dsError As New Data.DataSet
        Dim errorList As New Generic.List(Of EDIClaimHistories)()
        Dim l_error As EDIClaimHistories
        Dim fromRecNo, toRecNo As Integer
        Dim SortExpression As String

        fromRecNo = (CurrentPageIndex * PageSize) + 1
        toRecNo = fromRecNo + (PageSize - 1)

        SortExpression = " ORDER BY q.StatusDate desc, q.Edi_claim_hist_id "

        Try
            conError.Open()
            '' Modified by Prasanna
            Dim query As String = " SELECT * FROM ( " &
                                                " SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() EDIHistoryCnt" &
                                                    " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " &
                                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                " FROM ( " &
                                                    " SELECT " &
                                                         " ebch.edi_clm_hdr_id " &
                                                         " , ebch.status_datetime   StatusDate " &
                                                         " , ebch.source " &
                                                         " , ebch.doc_type " &
                                                         " , ebch.status " &
                                                         " , ebch.message " &
                                                         " , (SELECT ebhdr.edi_clm_bat_id FROM edi_billing_claim_hdrs ebhdr WHERE ebhdr.edi_clm_hdr_id = ebch.edi_clm_hdr_id ) EDIClmBatID  " &
                                                         " , ebch.ch_claim_status  " &
                                                         " , ebch.payer_claim_ctrl_no " &
                                                         " , ebch.clm_pat_acct_num " &
                                                         " , ebch.Edi_claim_hist_id " &
                                                         " , ( SELECT pot.pwk_out_txn_id FROM pwk_outbound_txns pot WHERE pot.edi_clm_hdr_Id = ebh.edi_clm_hdr_id  ) PWKOutTxnID " &
                                                         " , ( SELECT count(pot.pwk_out_txn_id) FROM pwk_outbound_txns pot WHERE pot.edi_clm_hdr_Id = ebh.edi_clm_hdr_id  ) PWKOutTxnIDCnt " &
                                                    " FROM " &
                                                         " edi_billing_claim_histories ebch" &
                                                        " JOIN edi_billing_claim_hdrs ebh ON (ebh.edi_clm_hdr_id  = ebch.edi_clm_hdr_id)" &
                                                    " WHERE " &
                                                         " ebch.amd_clm_hdr_id = " & clmHdrID &
                                                    " ) q WHERE 1 = 1 " &
                                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdError = New OracleCommand(query, conError)
            daError.SelectCommand = cmdError
            daError.Fill(dsError)

            For Each row As DataRow In dsError.Tables(0).Rows
                l_error = New EDIClaimHistories
                l_error.EdiClmHdrID = row("edi_clm_hdr_id").ToString
                l_error.PWKOutTxnID = row("PWKOutTxnID").ToString
                l_error.PWKOutTxnIDCnt = row("PWKOutTxnIDCnt").ToString
                l_error.StatusDate = Format(row("StatusDate"), "MM-dd-yyyy")
                l_error.Source = row("source").ToString
                l_error.DocType = row("doc_type").ToString
                l_error.Status = row("status").ToString
                l_error.ClaimStatus = row("ch_claim_status").ToString
                l_error.Message = row("message").ToString
                l_error.EDIClmBatID = row("EDIClmBatID").ToString
                l_error.PayerClmID = row("payer_claim_ctrl_no").ToString
                l_error.ClaimPatAcctNum = row("clm_pat_acct_num").ToString
                l_error.RowCount = row("EDIHistoryCnt").ToString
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
    '' Added by Prasanna on 16-Sep-2016 - End
    Public Class ClaimError
        Private l_errorDesc, l_resolution, l_errorText, _errorMsg As String

        Public Property ErrorDesc() As String
            Get
                Return Me.l_errorDesc
            End Get
            Set(ByVal value As String)
                If (Me.l_errorDesc <> value) Then
                    Me.l_errorDesc = value
                End If
            End Set
        End Property

        Public Property Resolution() As String
            Get
                Return Me.l_resolution
            End Get
            Set(ByVal value As String)
                If (Me.l_resolution <> value) Then
                    Me.l_resolution = value
                End If
            End Set
        End Property

        Public Property ErrorText() As String
            Get
                Return Me.l_errorText
            End Get
            Set(ByVal value As String)
                If (Me.l_errorText <> value) Then
                    Me.l_errorText = value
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

    '' Added by Prasanna on 16-Sep-2016 - Begin
    Public Class EDIClaimHistories
        Private l_statusDate, l_source, l_docType, l_status, l_message, l_pwkouttxnid, l_pwkouttxncnt, _errorMsg, l_Claimstatus, l_payerClmID, l_ediClmHdrID, l_ediClmBatID, l_clm_pat_acct_num, _RowCount As String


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

        Public Property PWKOutTxnID() As String
            Get
                Return Me.l_pwkouttxnid
            End Get
            Set(ByVal value As String)
                If (Me.l_pwkouttxnid <> value) Then
                    Me.l_pwkouttxnid = value
                End If
            End Set
        End Property
        Public Property PWKOutTxnIDCnt() As String
            Get
                Return Me.l_pwkouttxncnt
            End Get
            Set(ByVal value As String)
                If (Me.l_pwkouttxncnt <> value) Then
                    Me.l_pwkouttxncnt = value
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

        Public Property RowCount As String
            Get
                Return _RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
    End Class
    '' Added by Prasanna on 16-Sep-2016 - End

    '' Added By Prasanna on 23-Sep-2015
    Public Sub CloseAction(ByVal result As String)
        If result = "CLOSE" Then
            rwInsurance.VisibleOnPageLoad = False
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetStudents(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_ConnStr As New ConnString
        Dim query As String
        Dim matchStr As String = ""

        If context("matchStr").ToString <> "" Then
            If Not context("matchStr").ToString = "" Then
                matchStr = context("matchStr").ToString.ToUpper & "%"

                query = " SELECT " &
                                    " vpss.stud_last_name || ', ' || vpss.stud_first_name || ' (' || vpss.student_id || ') ' name " &
                                    " , vpss.stu_id " &
                        " FROM " &
                                    " vw_portal_select_stu vpss " &
                        " WHERE " &
                                    If(context("GrpID").ToString = "", "", " vpss.grp_id = " & context("GrpID").ToString & " ") &
                                    If(context("ActiveFlag").ToString = "True", " AND vpss.sel_for_active = 'Y' ", "") &
                                   "  AND " &
                                    " (vpss.stud_last_name LIKE '" & matchStr & "'" &
                                    "      OR vpss.student_id LIKE '" & matchStr & "'" &
                                    "      OR vpss.stud_first_name LIKE '" & matchStr & "')" &
                        " ORDER BY " &
                                    " 1 "
            End If

            Dim con As New OracleConnection
            con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)()
                con.Open()
                daStud.Fill(dtStud)

                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("name").ToString()
                    itemData.Value = dtRow("stu_id").ToString()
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
            End Try
        End If

        Return comboData
    End Function

    '' Added by Prasanna on 07-Oct-2015 - End

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Dim report As New wsBackStage
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    '' Added by Prasanna on 01-Feb-2016 - Begin

    <WebMethod(EnableSession:=True)>
    Public Shared Function UpdateCorrectedInfo(ByVal amdClmHdrID As String, ByVal clmPayerCtrlNum As String, ByVal correctedNote As String, ByVal correctedFlag As String, ByVal voidInsClaimFlag As String) As String
        Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim errMsg As OracleParameter
        Dim retMsg As String = ""

        Try
            Dim l_UpdateQuery As String = " BEGIN " &
                                                " UPDATE amd_claim_hdrs " &
                                                " SET " &
                                                    " clm_payer_ctrl_num = :P_CLM_PAYER_CTRL_NUM " &
                                                    " , corrected_note = :P_CORRECTED_NOTE " &
                                                    " , corrected_flag = :P_CORRECTED_FLAG " &
                                                    " , void_ins_claim_flag = :P_VOID_INS_CLAIM_FLAG " &
                                                " WHERE " &
                                                    " amd_clm_hdr_id = :P_AMD_CLM_HDR_ID ; " &
                                                " :P_MESSAGE := 'SUCCESS' ; " &
                                            " EXCEPTION " &
                                                " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := SQLERRM ; " &
                                            " END ; "

            con.Open()
            cmd = New OracleCommand(l_UpdateQuery, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number).Value = amdClmHdrID
            cmd.Parameters.Add("P_CLM_PAYER_CTRL_NUM", OracleType.VarChar, 38).Value = clmPayerCtrlNum
            cmd.Parameters.Add("P_CORRECTED_FLAG", OracleType.VarChar, 5).Value = correctedFlag
            cmd.Parameters.Add("P_CORRECTED_NOTE", OracleType.VarChar, 80).Value = correctedNote
            cmd.Parameters.Add("P_VOID_INS_CLAIM_FLAG", OracleType.VarChar, 5).Value = voidInsClaimFlag

            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()

            retMsg = errMsg.Value.ToString().Trim()
        Catch ex As Exception
            retMsg = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
            con.Dispose()
        End Try

        Return retMsg
    End Function
    '' Added by Prasanna on 01-Feb-2016 - End

    '' Added by Prasanna on 06-Apr-2016 - Begin
    Protected Sub btnViewAtt_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnViewAtt.Click
        Dim con As New OracleConnection
        Dim cmd As OracleCommand
        If hfERAFlagRecIdEraId.Value.Split("|")(0) = "N" Then
            Dim pm_rec_id As Integer = hfERAFlagRecIdEraId.Value.Split("|")(1)
            Dim att_id As Integer
            Try
                con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand("SELECT att.att_id FROM attachments att WHERE att.pm_rec_id = " & pm_rec_id, con)
                att_id = cmd.ExecuteScalar().ToString
                cmd.Dispose()
                con.Close()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            ViewAttachments(att_id)
        Else
            If hfERAFlagRecIdEraId.Value.Split("|")(2) <> "null" Then
                ViewERA(hfERAFlagRecIdEraId.Value.Split("|")(2))
            End If

        End If
    End Sub

    '' To view attachment when click View link button
    Public Sub ViewAttachments(ByVal att_id As String)
        Dim _FileName As String
        Dim Report_file_name As New OracleParameter
        Dim strFilePath = Session("blob_dir")
        Try
            con = New OracleConnection(l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db")))
            con.Open()
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = att_id
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)
            cmd.ExecuteNonQuery()

            Report_file_name.Value = Report_file_name.Value.ToString().Trim()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            _FileName = Server.MapPath("EmptyFile.txt")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        If File.Exists(strFilePath & Report_file_name.Value) Then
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

        If File.Exists(strFilePath & Report_file_name.Value) Then
            Response.TransmitFile(strFilePath & Report_file_name.Value)
        End If
        Response.End()
    End Sub

    '' To view attachment when click View link button
    Private Sub ViewERA(ByVal EDIERAID As String)
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        Dim paramlist = "+P_EDI_ERA_ID=" + EDIERAID
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "Report_ERA", paramlist, "PDF")
        If OutFileName.Split("|")(0) = "ERROR" Then
            RadAjaxManager.GetCurrent(Me.Page).Alert(OutFileName.Split("|")(1).ToString)
        Else
            GetFile.ShowBlobDirFile(OutFileName.Split("|")(1).ToString)
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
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
        Try
            con.Open()
            Query = String.Format(" SELECT " &
                         " pr.pm_rec_id " &
                         " , pr.document_num " &
                         " , pr.amount " &
                         " , pr.era_flag " &
                         " , ee.edi_era_id " &
                         " , ( SELECT count(*) FROM attachments a WHERE a.pm_rec_id = pr.pm_rec_id)         att_cnt " &
                         " , TO_CHAR(prb.pm_rec_bch_date, 'MM-DD-YYYY')    ReceiptDate" &
                    " FROM " &
                         " pm_receipts		        pr " &
                         " JOIN pm_receipt_batches  prb         ON  (prb.pm_rec_bch_id = pr.pm_rec_bch_id) " &
                         " LEFT JOIN edi_eras       ee          ON  (ee.pm_rec_id = pr.pm_rec_id)" &
                    " WHERE " &
                         " EXISTS ( " &
                                    " SELECT " &
                                                "  1 " &
                                    " FROM " &
                                                   " amd_claim_details		        acd " &
                                                   " JOIN amd_receipt_claim_details	arcd	ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " &
                                    " WHERE " &
                                                   " acd.amd_clm_hdr_id = {0} " &
                                                   " AND arcd.pm_rec_id = pr.pm_rec_id " &
                                    " ) ", amd_clm_hdr_id)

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
            EdiClamRecDet.ErrMsg = ex.Message.ToString.Replace("""", "'")
            EdiClamRec.Add(EdiClamRecDet)
        Finally
            dsEdiClamRec.Clear()
            dsEdiClamRec.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return EdiClamRec
    End Function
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function getUtabNotesHistroy(ByVal amd_clm_hdr_id As String) As System.Collections.Generic.IList(Of UtabNotesHistory)
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daUtabNotes As New OracleDataAdapter
        Dim dsUtabNotes As New Data.DataSet
        Dim UtabNotesHistories As New System.Collections.Generic.List(Of UtabNotesHistory)
        Dim UtabNotesHistory As New UtabNotesHistory
        Dim l_connstr As New ConnString
        Dim l_sortExpressions As String = ""
        Dim Query As String
        Try
            con.Open()
            Query = String.Format(" SELECT " &
                                        " notes_date " &
                                        " , DECODE(notes_type, 'UTAB-REQ', 'REBILL-DENY', notes_type) NotesType " &
                                        " , notes " &
                                        " , username " &
                                    " FROM " &
                                        " vw_claim_notes_history " &
                                    " WHERE " &
                                        " amd_clm_hdr_id = {0} " &
                                    " ORDER BY notes_date desc ", amd_clm_hdr_id)

            cmd = New OracleCommand(Query, con)
            daUtabNotes.SelectCommand = cmd
            daUtabNotes.Fill(dsUtabNotes)

            For Each drClaimBat As DataRow In dsUtabNotes.Tables(0).Rows
                UtabNotesHistory = New UtabNotesHistory
                UtabNotesHistory.NotesDate = Format(drClaimBat("notes_date"), "MM-dd-yyyy")
                UtabNotesHistory.NotesType = drClaimBat("NotesType").ToString
                UtabNotesHistory.Notes = drClaimBat("notes")
                UtabNotesHistory.UserName = drClaimBat("username").ToString
                UtabNotesHistory.ErrMsg = "SUCCESS"
                UtabNotesHistories.Add(UtabNotesHistory)
            Next
        Catch ex As Exception
            UtabNotesHistory = New UtabNotesHistory
            UtabNotesHistory.ErrMsg = ex.Message.ToString.Replace("""", "'")
            UtabNotesHistories.Add(UtabNotesHistory)
        Finally
            dsUtabNotes.Clear()
            dsUtabNotes.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return UtabNotesHistories

    End Function
    Public Class UtabNotesHistory
        Private _notesDate, _notesType, _notes, _userName, _ErrMsg As String
        Public Property NotesDate() As String
            Get
                Return Me._notesDate
            End Get
            Set(ByVal value As String)
                If Me._notesDate <> value Then
                    Me._notesDate = value
                End If
            End Set
        End Property

        Public Property NotesType() As String
            Get
                Return Me._notesType
            End Get
            Set(ByVal value As String)
                If Me._notesType <> value Then
                    Me._notesType = value
                End If
            End Set
        End Property

        Public Property Notes() As String
            Get
                Return Me._notes
            End Get
            Set(ByVal value As String)
                If Me._notes <> value Then
                    Me._notes = value
                End If
            End Set
        End Property

        Public Property UserName() As String
            Get
                Return Me._userName
            End Get
            Set(ByVal value As String)
                If Me._userName <> value Then
                    Me._userName = value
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

    '' Added by Prasanna on 06-Apr-2016 - Begin
    <WebMethod(EnableSession:=True)>
    Public Shared Function DenyClaim(ByVal amdClmHDrID As String, ByVal reason As String, ByVal writeOff As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim p_message As OracleParameter
        Dim retMsg As String = "SUCCESS"

        Try
            con.Open()
            cmd = New OracleCommand("amd_clm_pkg.mng_resubmit_deny", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = amdClmHDrID
            cmd.Parameters.Add("P_DENIAL_NOTE", OracleType.VarChar, 4000).Value = reason
            cmd.Parameters.Add("P_WRITEOFF_FLAG", OracleType.VarChar, 1).Value = writeOff
            p_message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            p_message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(p_message)
            cmd.ExecuteNonQuery()

            p_message.Value = p_message.Value.ToString().Trim()
            If p_message.Value.ToString <> "SUCCESS" Then
                retMsg = "ERROR|" & p_message.Value.ToString.Replace("""", "'")
            End If

        Catch ex As Exception
            retMsg = "ERROR|" & ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
            con.Dispose()
        End Try
        Return retMsg
    End Function

    '' Added by Jaiyanthi on 04-15-2016 - Begin
    <WebMethod(EnableSession:=True)>
    Public Shared Function getClmDetailsHistory(ByVal amd_clm_hdr_id As String) As Generic.List(Of ClaimDetailsHistory)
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
            query = " SELECT   " &
                                  " paqt.pm_ar_queue_txn_id        " &
                                  " , paqt.source_pm_ar_queue_txn_id        " &
                                  " , TO_CHAR(paqc.resolved_on, 'MM-DD-YYYY HH:MI AM')                                          last_update_date  " &
                                  " , (SELECT ou.username FROM  organization_users  ou WHERE ou.org_usr_id = paqt.org_usr_id )  user_name " &
                                  " , pac.description                                                                           category " &
                                  " , ar.description                                                                            response   " &
                                  " , pu.username                                                                               PortalUser   " &
                                  " , paqc.notes  " &
                                  " , (SELECT count(a.att_id) FROM attachments a where a.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id)  att_count" &
                                  " , (SELECT org_usr.username FROM organization_users org_usr WHERE org_usr.org_usr_id = paqc.resolved_org_usr_id )    resolver" &
                                  " , paqc.system_closed_flag  sys_closed " &
                                  " , paqc.this_claim_notes   this_claim_notes " &
                            " FROM        " &
                                  " pm_ar_queue_claims                  paqc " &
                                  " JOIN pm_ar_queue_txns               paqt    ON  (paqc.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id )  " &
                                  " JOIN pm_ar_categories               pac     ON  (pac.pm_ar_cat_id = paqt.pm_ar_cat_id) " &
                                  " LEFT JOIN ar_responses              ar      ON  (ar.ar_resp_id = paqt.ar_resp_id)" &
                                  " LEFT JOIN portal_users              pu      ON  (pu.port_user_id = paqt.port_user_id)" &
                            " WHERE        " &
                                  " paqc.amd_clm_hdr_id = " & amd_clm_hdr_id &
                            " ORDER BY paqc.resolved_on desc "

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
    <WebMethod(EnableSession:=True)>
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
            query = "    SELECT " &
                                                              " arcd.amd_rec_clm_det_id " &
                                                              " , arcd.allocation_code " &
                                                              " , TO_CHAR(arcd.allocation_date, 'MM-DD-YYYY') allocation_date " &
                                                              " , cac.description   alloc_description" &
                                                              " , arcd.allocation_type " &
                                                              " , arcd.amount " &
                                                              " , arcd.txn_type " &
                                                              " , arcd.orig_amd_rec_clm_det_id " &
                                                              " , arcd.memo " &
                                                              " , arcd.ar_flag " &
                                                              " , NVL(pr.document_num, arcd.check_number) document_num" &
                                                              " , TO_CHAR(prb.pm_rec_bch_date, 'MM-DD-YYYY')    ReceiptDate " &
                                             " FROM " &
                                                              " amd_claim_details acd " &
                                                              " JOIN amd_receipt_claim_details arcd ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " &
                                                              " LEFT JOIN claim_allocation_codes    cac ON  ( cac.allocation_code = arcd.allocation_code ) " &
                                                              " LEFT JOIN pm_receipts pr ON ( pr.pm_rec_id = arcd.pm_rec_id ) " &
                                                              " LEFT JOIN pm_receipt_batches  prb     ON  (prb.pm_rec_bch_id = pr.pm_rec_bch_id) " &
                                             " WHERE " &
                                                             " acd.amd_clm_det_id = " & l_amdClmDetID &
                                                             " AND arcd.allocation_Type IN ('PAYMENT','WRITEOFF') " &
                                             " ORDER BY " &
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

    Public Sub CloseActionStudent(ByVal result As String)
        If result = "CLOSE" Then
            rwPMStudent.Visible = False
            rwPMStudent.VisibleOnPageLoad = False
        End If
    End Sub
    'Added Jaiyanthi -21-04-2016-To Edit Claims
    '' Query Modified by Saranya R on 18-Jun-2019 - For Bill_Prov_Name (Showing rendering provider name which gets printed in box31 in HCFA form as per Tamil request)
    <WebMethod(EnableSession:=True)>
    Public Shared Function EditClaims(ByVal l_amd_hdr_id As String) As Generic.List(Of ClaimsList)
        Dim conClaim As New OracleConnection
        Dim l_connstr As New ConnString
        conClaim.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdClaim As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim daClaimList As New OracleDataAdapter
        Dim dsCliamList As New DataSet
        Dim query As String = String.Empty
        Dim ClaimsList As New ClaimsList

        Dim CliamsListSet As New System.Collections.Generic.List(Of ClaimsList)

        If HttpContext.Current.Session("username") Is Nothing Then
            ClaimsList = New ClaimsList
            ClaimsList.ErrMsg = "Session Expired"
            CliamsListSet.Add(ClaimsList)
        End If

        Try
            conClaim.Open()
            query = String.Format(" SELECT " &
                                                                                      " G.AMD_OFFICE_KEY " &
                                                                                      " , G.GRP_NUM " &
                                                                                      " , GABI.BILL_THROUGH_AMD_FLAG " &
                                                                                      " , ACH.STATUS  " &
                                                                                      " , ACH.AMD_ERROR_TYPE " &
                                                                                      " , OU.USERNAME   ORGNAME " &
                                                                                      " , TO_CHAR(ACH.DOS, 'MM-dd-yyyy') Dos " &
                                                                                      " , ACH.TOTAL_CHARGE " &
                                                                                      " , ACH.STUDENT_ID " &
                                                                                      " , ACH.PATIENT_NAME " &
                                                                                      " , ACH.PAT_ADDRESS_1 " &
                                                                                      " , ACH.PAT_ADDRESS_2 " &
                                                                                      " , ACH.PAT_CITY " &
                                                                                      " , ACH.PAT_STATE " &
                                                                                      " , ACH.PAT_ZIP " &
                                                                                      " , ACH.PAT_DOB " &
                                                                                      " , ACH.CLAIM_SOURCE " &
                                                                                      " , ACH.ACCIDENT_FLAG " &
                                                                                      " , ACH.PATIENT_AC_NUM " &
                                                                                      " , DECODE(ach.nutrition_visit_id,NULL,pm_pkg.get_resource_name(ach.orig_pm_res_id),ads_appt_pkg.get_ads_res_name(ach.nutrition_ads_res_id)) PROVNAME" &
                                                                                      " , G.NAME	GRPNAME " &
                                                                                      " , ACH.AMD_CLM_HDR_ID " &
                                                                                      " , ACH.AMD_VISIT_ID " &
                                                                                      " , ACH.GRP_ID " &
                                                                                      " , ACH.STU_ID " &
                                                                                      " , ACH.ORG_USR_ID " &
                                                                                      " , (SELECT count(*) FROM edi_billing_claim_histories ebch WHERE ebch.amd_clm_hdr_id = ach.amd_clm_hdr_id) EDIErrorCount " &
                                                                                      " , NVL(pic.vivature_payer_desc, ic.carrier_name)   CarrierName " &
                                                                                      " , NVL(pic.address_1, ic.address_1)   CarAddress1 " &
                                                                                      " , NVL(pic.address_2, ic.address_2)   CarAddress2 " &
                                                                                      " , NVL(pic.city, ic.city)   CarCity " &
                                                                                      " , NVL(pic.addr_state, ic.state)   CarState " &
                                                                                      " , NVL(pic.zip, ic.zip)   CarZip " &
                                                                                      " , ACH.CLM_PAYER_CTRL_NUM " &
                                                                                      " , ACH.CORRECTED_FLAG " &
                                                                                      " , ACH.CORRECTED_NOTE " &
                                                                                      " , TO_CHAR(ach.edi_last_sent_date, 'MM-dd-yyyy') EDILastSentDate " &
                                                                                      " , TO_CHAR(ach.edi_first_sent_date, 'MM-dd-yyyy') EDIFirstSentDate " &
                                                                                      " , NVL2(ach.ath_trainer_id, ath.last_name || ', ' || ath.first_name, NULL)  athTrainer " &
                                                                                      " , TO_CHAR(ach.creation_date,'MM-dd-yyyy') creationDate " &
                                                                                      " , ( SELECT pac.description " &
                                                                                      "     FROM " &
                                                                                      " 		pm_ar_categories	    pac	" &
                                                                                      " 		JOIN pm_ar_queue_txns   paqt ON ( pac.pm_ar_cat_id = paqt.pm_ar_cat_id AND paqt.resolved_org_usr_id IS NULL ) " &
                                                                                      " 		JOIN pm_ar_queue_claims	paqc ON ( paqt.pm_ar_queue_txn_id = paqc.pm_ar_queue_txn_id AND paqc.resolved_org_usr_id IS NULL ) " &
                                                                                      " 	WHERE " &
                                                                                      "         paqc.amd_clm_hdr_id = ach.amd_clm_hdr_id ) cat_desc " &
                                                                                      "  , ( SELECT " &
                                                                                      "         ROUND(TRUNC(SYSDATE) - paqt.followup_date) " &
                                                                                      "     FROM " &
                                                                                      "         pm_ar_queue_txns           paqt     " &
                                                                                      "         JOIN pm_ar_queue_claims    paqc     ON ( paqt.pm_ar_queue_txn_id = paqc.pm_ar_queue_txn_id AND paqc.resolved_org_usr_id IS NULL )  " &
                                                                                      "     WHERE " &
                                                                                      "         paqc.amd_clm_hdr_id = ach.amd_clm_hdr_id  " &
                                                                                      "         AND paqt.resolved_org_usr_id IS NULL  )   Category_Age " &
                                                                                      " , ( SELECT ou.username " &
                                                                                      "       FROM " &
                                                                                      "           pm_ar_queue_txns        pt " &
                                                                                      "           JOIN pm_ar_queue_claims pc ON ( pc.pm_ar_queue_txn_id = pt.pm_ar_queue_txn_id AND pc.resolved_org_usr_id IS NULL  )  " &
                                                                                      "           JOIN organization_users ou ON ( ou.org_usr_id = pt.org_usr_id ) " &
                                                                                      "       WHERE " &
                                                                                      "           pc.amd_clm_hdr_id = ach.amd_clm_hdr_id " &
                                                                                      "           AND pt.resolved_org_usr_id IS NULL  " &
                                                                                      "   )  ar_owner " &
                                                                                     " ,ach.rebill_notes" &
                                                                                     " , ach.rend_prov_taxonomy  rend_prov_taxonomy" &
                                                                                     " , edi_pkg.edi_get_pre_auth(NULL,ach.amd_clm_hdr_id) preAuthNo " &
                                                                                     " , (SELECT " &
                                                                                    "          NVL2(rend_prov_last_name, rend_prov_last_name || ', ' || rend_prov_first_name || NVL2(rend_prov_middle_name, ' ', NULL) || rend_prov_middle_name, NULL) " &
                                                                                     "    FROM " &
                                                                                     "          edi_billing_claim_hdrs " &
                                                                                     "    WHERE " &
                                                                                     "          edi_clm_hdr_id = (select max(edi_clm_hdr_id) from edi_billing_claim_hdrs where amd_clm_hdr_id = ach.amd_clm_hdr_id) " &
                                                                                     "    ) Bill_Prov_Name " &
                                                                                 " FROM " &
                                                                                      " amd_claim_hdrs			ach " &
                                                                                      " JOIN groups			g	ON	( g.grp_id = ach.grp_id ) " &
                                                                                      " JOIN group_amd_billing_info	gabi	ON	( gabi.grp_id = g.grp_id ) " &
                                                                                      " JOIN organization_users		ou	ON	( ou.org_usr_id = ach.org_usr_id ) " &
                                                                                      " LEFT JOIN insurance_carriers  ic  ON  ( ic.ins_car_id = ach.last_sent_ins_car_id AND ach.last_sent_pm_ins_car_id IS NULL ) " &
                                                                                      " LEFT JOIN pm_insurance_carriers  pic  ON  ( pic.pm_ins_car_id = ach.last_sent_pm_ins_car_id ) " &
                                                                                       " LEFT JOIN athletic_trainers ath ON (ath.ath_trainer_id=ach.ath_trainer_id) " &
                                                                    " WHERE " &
                                                                                      " ach.amd_clm_hdr_id= " & l_amd_hdr_id &
                                                                      " ORDER BY " &
                                                                                      " ach.dos ")
            cmdClaim = New OracleCommand(query, conClaim)
            daClaimList.SelectCommand = cmdClaim
            daClaimList.Fill(dsCliamList)

            For Each dr As DataRow In dsCliamList.Tables(0).Rows
                ClaimsList = New ClaimsList
                ClaimsList.GrpNum = dr("grp_num").ToString
                ClaimsList.ClaimSource = dr("CLAIM_SOURCE").ToString
                ClaimsList.AmdClmHdrID = dr("AMD_CLM_HDR_ID").ToString
                ClaimsList.PatientName = dr("PATIENT_NAME").ToString
                ClaimsList.DOS = dr("Dos").ToString
                ClaimsList.TotalCharge = String.Format("{0:n}", dr("TOTAL_CHARGE"))
                ClaimsList.Status = dr("STATUS").ToString
                ClaimsList.OrgName = dr("OrgName").ToString
                ClaimsList.ProvName = dr("PROVNAME").ToString
                ClaimsList.athTrainer = dr("athTrainer").ToString
                ClaimsList.creationDate = dr("creationDate").ToString
                ClaimsList.EDILastSentDate = dr("EDILastSentDate").ToString
                ClaimsList.CarrierName = dr("CarrierName").ToString
                ClaimsList.ClmPayerCtrlNum = dr("CLM_PAYER_CTRL_NUM").ToString
                ClaimsList.CorrectedFlag = (dr("CORRECTED_FLAG").ToString = "Y")
                ClaimsList.CorrectedNote = dr("CORRECTED_NOTE").ToString
                ClaimsList.EDIFirstSentDate = dr("EDIFirstSentDate").ToString   '' Added by Prasanna on 08-Jun-2016
                ClaimsList.cat_desc = dr("cat_desc").ToString
                ClaimsList.Category_Age = dr("Category_Age").ToString
                ClaimsList.ar_owner = dr("ar_owner").ToString
                ClaimsList.rebill_notes = dr("rebill_notes").ToString
                ClaimsList.rend_prov_taxonomy = dr("rend_prov_taxonomy").ToString
                ClaimsList.preAuthNo = dr("preAuthNo").ToString
                ClaimsList.Bill_Prov_Name = dr("Bill_Prov_Name").ToString
                ClaimsList.ErrMsg = "SUCCESS"
                CliamsListSet.Add(ClaimsList)
            Next

        Catch ex As Exception
            ClaimsList = New ClaimsList
            ClaimsList.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CliamsListSet.Add(ClaimsList)
        Finally
            dsCliamList.Clear()
            daClaimList.Dispose()
            cmdClaim.Dispose()
            conClaim.Close()
        End Try
        Return CliamsListSet
    End Function

    '' Modified by Prasanna on 08-Jun-2016 - EDI First Sent Date added
    Public Class ClaimsList
        Private _grpNum, _amdOfcKey, _grpName As String
        Private _claimSource, _amdErrType As String
        Private _amdClmHdrId, _amdVisitID, _grpID, _stuID, _orgUsrID, _ediErrCount As String
        Private _patientName, _studentID, _patientAcNum As String
        Private _dos As String
        Private _totalCharge As String
        Private _status, _billingStatus As String
        Private _orgName As String
        Private _provName As String
        Private _edi_last_sent_date, _edi_first_sent_date As String
        Private _carrierName, _carrierAddress As String
        Private _clmPayerCtrlNum As String
        Private _billThrAmdFlag, _accidentFlag As String
        Private _correctedNote As String
        Private _errMsg As String
        Private _count As Integer
        Private _correctedFlag As Boolean
        Private _athTrainer As String
        Private _creationDate As String
        Private _manual_entry As String
        Private _cat_desc As String
        Private _Category_Age As String
        Private _ar_owner As String
        Private _rebill_notes As String
        Private _rend_prov_taxonomy As String
        Private _nutrition_claim_flag As String
        Private _preAuthNo As String
        Private _Bill_Prov_Name As String
        Private _amdTrmtHdrID As String
        Private _Cov_Clm_Bch_Id As String

        Public Property GrpNum() As String
            Get
                Return Me._grpNum
            End Get
            Set(ByVal value As String)
                If Me._grpNum <> value Then
                    Me._grpNum = value
                End If
            End Set
        End Property

        Public Property AmdOfficeKey() As String
            Get
                Return Me._amdOfcKey
            End Get
            Set(ByVal value As String)
                If Me._amdOfcKey <> value Then
                    Me._amdOfcKey = value
                End If
            End Set
        End Property

        Public Property GrpName() As String
            Get
                Return Me._grpName
            End Get
            Set(ByVal value As String)
                If Me._grpName <> value Then
                    Me._grpName = value
                End If
            End Set
        End Property

        Public Property ClaimSource() As String
            Get
                Return Me._claimSource
            End Get
            Set(ByVal value As String)
                If Me._claimSource <> value Then
                    Me._claimSource = value
                End If
            End Set
        End Property

        Public Property AmdErrorType() As String
            Get
                Return Me._amdErrType
            End Get
            Set(ByVal value As String)
                If Me._amdErrType <> value Then
                    Me._amdErrType = value
                End If
            End Set
        End Property

        Public Property AmdClmHdrID() As String
            Get
                Return Me._amdClmHdrId
            End Get
            Set(ByVal value As String)
                If Me._amdClmHdrId <> value Then
                    Me._amdClmHdrId = value
                End If
            End Set
        End Property

        Public Property AmdVisitID() As String
            Get
                Return Me._amdVisitID
            End Get
            Set(ByVal value As String)
                If Me._amdVisitID <> value Then
                    Me._amdVisitID = value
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

        Public Property StuID() As String
            Get
                Return Me._stuID
            End Get
            Set(ByVal value As String)
                If Me._stuID <> value Then
                    Me._stuID = value
                End If
            End Set
        End Property

        Public Property OrgUsrID() As String
            Get
                Return Me._orgUsrID
            End Get
            Set(ByVal value As String)
                If Me._orgUsrID <> value Then
                    Me._orgUsrID = value
                End If
            End Set
        End Property

        Public Property EDIErrorCount() As String
            Get
                Return Me._ediErrCount
            End Get
            Set(ByVal value As String)
                If Me._ediErrCount <> value Then
                    Me._ediErrCount = value
                End If
            End Set
        End Property

        Public Property PatientName() As String
            Get
                Return Me._patientName
            End Get
            Set(ByVal value As String)
                If Me._patientName <> value Then
                    Me._patientName = value
                End If
            End Set
        End Property

        Public Property StudentID() As String
            Get
                Return Me._studentID
            End Get
            Set(ByVal value As String)
                If Me._studentID <> value Then
                    Me._studentID = value
                End If
            End Set
        End Property

        Public Property PatientAccNum() As String
            Get
                Return Me._patientAcNum
            End Get
            Set(ByVal value As String)
                If Me._patientAcNum <> value Then
                    Me._patientAcNum = value
                End If
            End Set
        End Property

        Public Property DOS() As String
            Get
                Return Me._dos
            End Get
            Set(ByVal value As String)
                If Me._dos <> value Then
                    Me._dos = value
                End If
            End Set
        End Property

        Public Property TotalCharge() As String
            Get
                Return Me._totalCharge
            End Get
            Set(ByVal value As String)
                If Me._totalCharge <> value Then
                    Me._totalCharge = value
                End If
            End Set
        End Property

        Public Property Status() As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property

        Public Property BillingStatus() As String
            Get
                Return Me._billingStatus
            End Get
            Set(ByVal value As String)
                If Me._billingStatus <> value Then
                    Me._billingStatus = value
                End If
            End Set
        End Property

        Public Property OrgName() As String
            Get
                Return Me._orgName
            End Get
            Set(ByVal value As String)
                If Me._orgName <> value Then
                    Me._orgName = value
                End If
            End Set
        End Property

        Public Property ProvName() As String
            Get
                Return Me._provName
            End Get
            Set(ByVal value As String)
                If Me._provName <> value Then
                    Me._provName = value
                End If
            End Set
        End Property

        Public Property athTrainer() As String
            Get
                Return Me._athTrainer
            End Get
            Set(ByVal value As String)
                If Me._athTrainer <> value Then
                    Me._athTrainer = value
                End If
            End Set
        End Property

        Public Property creationDate() As String
            Get
                Return Me._creationDate
            End Get
            Set(ByVal value As String)
                If Me._creationDate <> value Then
                    Me._creationDate = value
                End If
            End Set
        End Property

        Public Property EDILastSentDate() As String
            Get
                Return Me._edi_last_sent_date
            End Get
            Set(ByVal value As String)
                If Me._edi_last_sent_date <> value Then
                    Me._edi_last_sent_date = value
                End If
            End Set
        End Property

        Public Property EDIFirstSentDate() As String
            Get
                Return Me._edi_first_sent_date
            End Get
            Set(ByVal value As String)
                If Me._edi_first_sent_date <> value Then
                    Me._edi_first_sent_date = value
                End If
            End Set
        End Property
        Public Property Bill_Prov_Name() As String
            Get
                Return Me._Bill_Prov_Name
            End Get
            Set(ByVal value As String)
                If Me._Bill_Prov_Name <> value Then
                    Me._Bill_Prov_Name = value
                End If
            End Set
        End Property

        Public Property CarrierName() As String
            Get
                Return Me._carrierName
            End Get
            Set(ByVal value As String)
                If Me._carrierName <> value Then
                    Me._carrierName = value
                End If
            End Set
        End Property

        Public Property CarrierAddress() As String
            Get
                Return Me._carrierAddress
            End Get
            Set(ByVal value As String)
                If Me._carrierAddress <> value Then
                    Me._carrierAddress = value
                End If
            End Set
        End Property

        Public Property ClmPayerCtrlNum() As String
            Get
                Return Me._clmPayerCtrlNum
            End Get
            Set(ByVal value As String)
                If Me._clmPayerCtrlNum <> value Then
                    Me._clmPayerCtrlNum = value
                End If
            End Set
        End Property

        Public Property CorrectedFlag() As Boolean
            Get
                Return Me._correctedFlag
            End Get
            Set(ByVal value As Boolean)
                If Me._correctedFlag <> value Then
                    Me._correctedFlag = value
                End If
            End Set
        End Property

        Public Property BillThroughAmdFlag() As String
            Get
                Return Me._billThrAmdFlag
            End Get
            Set(ByVal value As String)
                If Me._billThrAmdFlag <> value Then
                    Me._billThrAmdFlag = value
                End If
            End Set
        End Property

        Public Property AccidentFlag() As String
            Get
                Return Me._accidentFlag
            End Get
            Set(ByVal value As String)
                If Me._accidentFlag <> value Then
                    Me._accidentFlag = value
                End If
            End Set
        End Property

        Public Property CorrectedNote() As String
            Get
                Return Me._correctedNote
            End Get
            Set(ByVal value As String)
                If Me._correctedNote <> value Then
                    Me._correctedNote = value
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

        Public Property Count As Integer
            Get
                Return _count
            End Get
            Set(ByVal value As Integer)
                If Me._count <> value Then
                    Me._count = value
                End If
            End Set
        End Property
        Public Property cat_desc() As String
            Get
                Return Me._cat_desc
            End Get
            Set(ByVal value As String)
                If Me._cat_desc <> value Then
                    Me._cat_desc = value
                End If
            End Set
        End Property

        Public Property Category_Age() As String
            Get
                Return Me._Category_Age
            End Get
            Set(ByVal value As String)
                If Me._Category_Age <> value Then
                    Me._Category_Age = value
                End If
            End Set
        End Property

        Public Property manual_entry() As String
            Get
                Return Me._manual_entry
            End Get
            Set(ByVal value As String)
                If Me._manual_entry <> value Then
                    Me._manual_entry = value
                End If
            End Set
        End Property
        Public Property ar_owner() As String
            Get
                Return Me._ar_owner
            End Get
            Set(ByVal value As String)
                If Me._ar_owner <> value Then
                    Me._ar_owner = value
                End If
            End Set
        End Property
        Public Property rebill_notes() As String
            Get
                Return Me._rebill_notes
            End Get
            Set(ByVal value As String)
                If Me._rebill_notes <> value Then
                    Me._rebill_notes = value
                End If
            End Set
        End Property
        Public Property rend_prov_taxonomy() As String
            Get
                Return Me._rend_prov_taxonomy
            End Get
            Set(ByVal value As String)
                If Me._rend_prov_taxonomy <> value Then
                    Me._rend_prov_taxonomy = value
                End If
            End Set
        End Property
        Public Property nutrition_claim_flag() As String
            Get
                Return Me._nutrition_claim_flag
            End Get
            Set(ByVal value As String)
                If Me._nutrition_claim_flag <> value Then
                    Me._nutrition_claim_flag = value
                End If
            End Set
        End Property
        Public Property preAuthNo() As String
            Get
                Return Me._preAuthNo
            End Get
            Set(ByVal value As String)
                If Me._preAuthNo <> value Then
                    Me._preAuthNo = value
                End If
            End Set
        End Property

        Public Property AMDTrmtHdrID() As String
            Get
                Return Me._amdTrmtHdrID
            End Get
            Set(ByVal value As String)
                If Me._amdTrmtHdrID <> value Then
                    Me._amdTrmtHdrID = value
                End If
            End Set
        End Property
        Public Property Cov_Clm_Bch_Id() As String
            Get
                Return Me._Cov_Clm_Bch_Id
            End Get
            Set(ByVal value As String)
                If Me._Cov_Clm_Bch_Id <> value Then
                    Me._Cov_Clm_Bch_Id = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function UpdateEditClaims(ByVal EditOrgUser As String, ByVal claimstatus As String, ByVal clmhdrId As String, ByVal Errortext As String, ByVal clmPayerCtrlNumE As String, ByVal CorrectedFlagE As String, ByVal CorrectedNotesE As String, ByVal RebillNotes As String, ByVal OrgUserIdE As String, ByVal rend_prov_taxonomy As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim conUpdateClaim As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdUpdateClaim As New OracleCommand
        Dim l_msg As OracleParameter
        Dim l_updOrgUser As String = ""
        Dim result As String = "SUCCESS"
        Dim query As String = ""


        Try
            '' Added By Prasanna on 21-Nov-2015 - Begin
            If EditOrgUser = "ECS" Then
                Dim l_orgUserQuery As String = " SELECT  " &
                                                    " org_usr_id " &
                                                " FROM " &
                                                    " organization_users " &
                                                " WHERE " &
                                                    " username = 'ECS' "

                conUpdateClaim.Open()
                cmdUpdateClaim = New OracleCommand(l_orgUserQuery, conUpdateClaim)
                l_updOrgUser = cmdUpdateClaim.ExecuteScalar.ToString
                cmdUpdateClaim.Dispose()
                conUpdateClaim.Close()
            Else
                If OrgUserIdE = "" Then
                    Dim l_orgUserQuery As String = " SELECT  " &
                                                   " org_usr_id " &
                                               " FROM " &
                                                   " organization_users " &
                                               " WHERE " &
                                                   " username = '" & EditOrgUser & "'"

                    conUpdateClaim.Open()
                    cmdUpdateClaim = New OracleCommand(l_orgUserQuery, conUpdateClaim)
                    l_updOrgUser = cmdUpdateClaim.ExecuteScalar.ToString
                    cmdUpdateClaim.Dispose()
                    conUpdateClaim.Close()
                Else
                    l_updOrgUser = OrgUserIdE
                End If

            End If
            '' Added By Prasanna on 21-Nov-2015 - End
            Dim l_UpdateQuery As String = " DECLARE " &
                                                      " l_old_status	VARCHAR2(20) ; " &
                                          " BEGIN " &
                                                     " /*  -- Getting claim old status  */  " &
                                                     " SELECT status INTO l_old_status FROM amd_claim_hdrs WHERE amd_clm_hdr_id = :P_AMD_CLM_HDR_ID ; " &
                                                     " UPDATE amd_claim_hdrs " &
                                                     " SET  " &
                                                          " status = :P_STATUS " &
                                                          " , org_usr_id = :P_ORG_USR_ID " &
                                                          " , clm_payer_ctrl_num = :P_CLM_PAYER_CTRL_NUM " &
                                                          " , corrected_flag = :P_CORRECTED_FLAG " &
                                                          " , corrected_note = :P_CORRECTED_NOTE " &
                                                          " , rebill_notes = :P_REBILL_NOTES " &
                                                          " , rend_prov_taxonomy = :P_REND_PROV_TAXONOMY " &
                                                    " WHERE  " &
                                                          " amd_clm_hdr_id = :P_AMD_CLM_HDR_ID; " &
                                          " IF l_old_status IN ('READY', 'SUBMITTED', 'COMPLETED', 'RECONCILE') AND :P_STATUS = 'ERROR' THEN " &
                                          " INSERT INTO " &
                                                                         " amd_errors ( " &
                                                                                         " error_type " &
                                                                                         " , amd_clm_hdr_id " &
                                                                                         " , amd_err_code_id " &
                                                                                         " , error_text " &
                                                                         " ) " &
                                                                         " SELECT " &
                                                                                         " 'RULE' " &
                                                                                         " , :P_AMD_CLM_HDR_ID " &
                                                                                         " , aec.amd_err_code_id " &
                                                                                         " , :P_ERROR_TEXT " &
                                                                         " FROM " &
                                                                                         " amd_error_codes aec " &
                                                                         " WHERE " &
                                                                                         " aec.error_code = 'MANUAL_ENTRY' ; " &
                                         " END IF ; " &
                                         " :P_MESSAGE := 'SUCCESS'; " &
                                        " EXCEPTION " &
                                                        " WHEN OTHERS THEN " &
                                                                        " :P_MESSAGE := 'PROBLEM IN UPDATING STATUS - ' || SQLERRM ; " &
                                                                        " ROLLBACK ; " &
                                        " END ; "

            conUpdateClaim.Open()
            cmdUpdateClaim = New OracleCommand(l_UpdateQuery, conUpdateClaim)
            cmdUpdateClaim.CommandType = CommandType.Text
            cmdUpdateClaim.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = claimstatus
            cmdUpdateClaim.Parameters.Add("P_ORG_USR_ID", OracleType.Number, 10).Value = l_updOrgUser
            cmdUpdateClaim.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = clmhdrId
            cmdUpdateClaim.Parameters.Add("P_REBILL_NOTES", OracleType.VarChar, 4000).Value = IIf(RebillNotes = "", DBNull.Value, RebillNotes)
            cmdUpdateClaim.Parameters.Add("P_ERROR_TEXT", OracleType.VarChar).Value = IIf(Errortext = "", DBNull.Value, Errortext)
            cmdUpdateClaim.Parameters.Add("P_CORRECTED_NOTE", OracleType.VarChar, 80).Value = IIf(CorrectedNotesE = "", DBNull.Value, CorrectedNotesE)
            cmdUpdateClaim.Parameters.Add("P_CLM_PAYER_CTRL_NUM", OracleType.VarChar, 38).Value = IIf(clmPayerCtrlNumE = "", DBNull.Value, clmPayerCtrlNumE)
            cmdUpdateClaim.Parameters.Add("P_CORRECTED_FLAG", OracleType.VarChar, 1).Value = CorrectedFlagE
            cmdUpdateClaim.Parameters.Add("P_REND_PROV_TAXONOMY", OracleType.VarChar, 50).Value = rend_prov_taxonomy

            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            l_msg.Direction = ParameterDirection.Output
            cmdUpdateClaim.Parameters.Add(l_msg)
            cmdUpdateClaim.ExecuteNonQuery()

            l_msg.Value = l_msg.Value.ToString().Trim()
            If l_msg.Value <> "SUCCESS" Then
                result = "ERROR|" & l_msg.Value.ToString.Replace("""", "'")
            End If
        Catch ex As Exception
            result = "ERROR|" & ex.Message.Replace("""", "'")
        Finally
            cmdUpdateClaim.Dispose()
            conUpdateClaim.Close()
            conUpdateClaim.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetDX(ByVal amdClmHdrID As String) As Generic.List(Of DXCode)
        Dim clmDxCode As New Generic.List(Of DXCode)
        Dim conDxCode As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdDxCode As New OracleCommand
        Dim l_dxCode As DXCode
        Dim drDxCode As OracleDataReader
        Try
            cmdDxCode = New OracleCommand(String.Format(" SELECT  " &
    " acdc.icd_type " &
    " , acdc.dx_code " &
    " , acdc.dx_code_2 " &
    " , acdc.dx_code_3 " &
    " , acdc.dx_code_4 " &
    " , acdc.dx_code_5 " &
    " , acdc.dx_code_6 " &
    " , acdc.dx_code_7 " &
    " , acdc.dx_code_8 " &
    " , acdc.dx_code_9 " &
    " , acdc.dx_code_10 " &
    " , acdc.dx_code_11 " &
    " , acdc.dx_code_12 " &
    " , acdc.amd_clm_hdr_id " &
    " , acdc.amd_clm_dx_id " &
    " , (SELECT description FROM diagnosis_codes dc WHERE dc.icd_type = acdc.icd_type AND dc.dx_code = REPLACE(acdc.dx_code, '.', '')) DxCodeDesc " &
    " , (SELECT description FROM diagnosis_codes dc WHERE dc.icd_type = acdc.icd_type AND dc.dx_code = REPLACE(acdc.dx_code_2, '.', '')) DxCodeDesc2 " &
    " , (SELECT description FROM diagnosis_codes dc WHERE dc.icd_type = acdc.icd_type AND dc.dx_code = REPLACE(acdc.dx_code_3, '.', '')) DxCodeDesc3 " &
    " , (SELECT description FROM diagnosis_codes dc WHERE dc.icd_type = acdc.icd_type AND dc.dx_code = REPLACE(acdc.dx_code_4, '.', '')) DxCodeDesc4 " &
    " , (SELECT description FROM diagnosis_codes dc WHERE dc.icd_type = acdc.icd_type AND dc.dx_code = REPLACE(acdc.dx_code_5, '.', '')) DxCodeDesc5 " &
    " , (SELECT description FROM diagnosis_codes dc WHERE dc.icd_type = acdc.icd_type AND dc.dx_code = REPLACE(acdc.dx_code_6, '.', '')) DxCodeDesc6 " &
    " , (SELECT description FROM diagnosis_codes dc WHERE dc.icd_type = acdc.icd_type AND dc.dx_code = REPLACE(acdc.dx_code_7, '.', '')) DxCodeDesc7 " &
    " , (SELECT description FROM diagnosis_codes dc WHERE dc.icd_type = acdc.icd_type AND dc.dx_code = REPLACE(acdc.dx_code_8, '.', '')) DxCodeDesc8 " &
    " , (SELECT description FROM diagnosis_codes dc WHERE dc.icd_type = acdc.icd_type AND dc.dx_code = REPLACE(acdc.dx_code_9, '.', '')) DxCodeDesc9 " &
    " , (SELECT description FROM diagnosis_codes dc WHERE dc.icd_type = acdc.icd_type AND dc.dx_code = REPLACE(acdc.dx_code_10, '.', '')) DxCodeDesc10 " &
    " , (SELECT description FROM diagnosis_codes dc WHERE dc.icd_type = acdc.icd_type AND dc.dx_code = REPLACE(acdc.dx_code_11, '.', '')) DxCodeDesc11 " &
    " , (SELECT description FROM diagnosis_codes dc WHERE dc.icd_type = acdc.icd_type AND dc.dx_code = REPLACE(acdc.dx_code_12, '.', '')) DxCodeDesc12 " &
    " FROM " &
    " amd_claim_dx_codes acdc " &
    " WHERE " &
    " amd_clm_hdr_id = {0} ", amdClmHdrID), conDxCode)
            conDxCode.Open()
            drDxCode = cmdDxCode.ExecuteReader()
            If drDxCode.HasRows Then
                drDxCode.Read()
                l_dxCode = New DXCode
                l_dxCode.ICD_TYPE = drDxCode("icd_type")
                l_dxCode.DX_CODE = drDxCode("dx_code").ToString() & "|" & drDxCode("DxCodeDesc").ToString()
                l_dxCode.DX_CODE_2 = drDxCode("dx_code_2").ToString() & "|" & drDxCode("DxCodeDesc2").ToString()
                l_dxCode.DX_CODE_3 = drDxCode("dx_code_3").ToString() & "|" & drDxCode("DxCodeDesc3").ToString()
                l_dxCode.DX_CODE_4 = drDxCode("dx_code_4").ToString() & "|" & drDxCode("DxCodeDesc4").ToString()
                l_dxCode.DX_CODE_5 = drDxCode("dx_code_5").ToString() & "|" & drDxCode("DxCodeDesc5").ToString()
                l_dxCode.DX_CODE_6 = drDxCode("dx_code_6").ToString() & "|" & drDxCode("DxCodeDesc6").ToString()
                l_dxCode.DX_CODE_7 = drDxCode("dx_code_7").ToString() & "|" & drDxCode("DxCodeDesc7").ToString()
                l_dxCode.DX_CODE_8 = drDxCode("dx_code_8").ToString() & "|" & drDxCode("DxCodeDesc8").ToString()
                l_dxCode.DX_CODE_9 = drDxCode("dx_code_9").ToString() & "|" & drDxCode("DxCodeDesc9").ToString()
                l_dxCode.DX_CODE_10 = drDxCode("dx_code_10").ToString() & "|" & drDxCode("DxCodeDesc10").ToString()
                l_dxCode.DX_CODE_11 = drDxCode("dx_code_11").ToString() & "|" & drDxCode("DxCodeDesc11").ToString()
                l_dxCode.DX_CODE_12 = drDxCode("dx_code_12").ToString() & "|" & drDxCode("DxCodeDesc12").ToString()
                l_dxCode.ErrMsg = "SUCCESS"
                clmDxCode.Add(l_dxCode)
                drDxCode.Close()
            End If
            drDxCode.Dispose()
        Catch ex As Exception
            l_dxCode = New DXCode
            l_dxCode.ErrMsg = ex.Message.Replace("""", "'")
            clmDxCode.Add(l_dxCode)
        Finally
            cmdDxCode.Dispose()
            conDxCode.Close()
        End Try
        Return clmDxCode
    End Function

    Class DXCode
        Private _icdType, _ErrMsg As String
        Private _dx_code, _dx_code_2, _dx_code_3, _dx_code_4, _dx_code_5, _dx_code_6, _dx_code_7, _dx_code_8, _dx_code_9, _dx_code_10, _dx_code_11, _dx_code_12 As String

        Public Property ICD_TYPE() As String
            Get
                Return Me._icdType
            End Get
            Set(ByVal value As String)
                If Me._icdType <> value Then
                    Me._icdType = value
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

        Public Property DX_CODE() As String
            Get
                Return Me._dx_code
            End Get
            Set(ByVal value As String)
                If Me._dx_code <> value Then
                    Me._dx_code = value
                End If
            End Set
        End Property

        Public Property DX_CODE_2() As String
            Get
                Return Me._dx_code_2
            End Get
            Set(ByVal value As String)
                If Me._dx_code_2 <> value Then
                    Me._dx_code_2 = value
                End If
            End Set
        End Property

        Public Property DX_CODE_3() As String
            Get
                Return Me._dx_code_3
            End Get
            Set(ByVal value As String)
                If Me._dx_code_3 <> value Then
                    Me._dx_code_3 = value
                End If
            End Set
        End Property

        Public Property DX_CODE_4() As String
            Get
                Return Me._dx_code_4
            End Get
            Set(ByVal value As String)
                If Me._dx_code_4 <> value Then
                    Me._dx_code_4 = value
                End If
            End Set
        End Property

        Public Property DX_CODE_5() As String
            Get
                Return Me._dx_code_5
            End Get
            Set(ByVal value As String)
                If Me._dx_code_5 <> value Then
                    Me._dx_code_5 = value
                End If
            End Set
        End Property

        Public Property DX_CODE_6() As String
            Get
                Return Me._dx_code_6
            End Get
            Set(ByVal value As String)
                If Me._dx_code_6 <> value Then
                    Me._dx_code_6 = value
                End If
            End Set
        End Property

        Public Property DX_CODE_7() As String
            Get
                Return Me._dx_code_7
            End Get
            Set(ByVal value As String)
                If Me._dx_code_7 <> value Then
                    Me._dx_code_7 = value
                End If
            End Set
        End Property

        Public Property DX_CODE_8() As String
            Get
                Return Me._dx_code_8
            End Get
            Set(ByVal value As String)
                If Me._dx_code_8 <> value Then
                    Me._dx_code_8 = value
                End If
            End Set
        End Property

        Public Property DX_CODE_9() As String
            Get
                Return Me._dx_code_9
            End Get
            Set(ByVal value As String)
                If Me._dx_code_9 <> value Then
                    Me._dx_code_9 = value
                End If
            End Set
        End Property

        Public Property DX_CODE_10() As String
            Get
                Return Me._dx_code_10
            End Get
            Set(ByVal value As String)
                If Me._dx_code_10 <> value Then
                    Me._dx_code_10 = value
                End If
            End Set
        End Property

        Public Property DX_CODE_11() As String
            Get
                Return Me._dx_code_11
            End Get
            Set(ByVal value As String)
                If Me._dx_code_11 <> value Then
                    Me._dx_code_11 = value
                End If
            End Set
        End Property
        Public Property DX_CODE_12() As String
            Get
                Return Me._dx_code_12
            End Get
            Set(ByVal value As String)
                If Me._dx_code_12 <> value Then
                    Me._dx_code_12 = value
                End If
            End Set
        End Property

    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetProcCodes(ByVal amdClmHdrID As String) As Generic.List(Of ClmProcCode)
        Dim clmPrcCode As New Generic.List(Of ClmProcCode)
        Dim conPrcCode As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdPrcCode As New OracleCommand
        Dim l_prcCode As ClmProcCode
        Dim daPrcCode As New OracleDataAdapter
        Dim dsPrcCode As New DataSet()

        Try
            cmdPrcCode = New OracleCommand(String.Format(" SELECT " &
                                                                     " acd.entered_prc_code " &
                                                                     " , pm_pkg.get_visit_prc_desc(acd.entered_prc_code, ach.hc_id, 'N')    prc_desc " &
                                                                     " , pvpc.mod_code " &
                                                                     " , pvpc.mod_code_2 " &
                                                                     " , pvpc.mod_code_3 " &
                                                                     " , pvpc.mod_code_4 " &
                                                                     " , acd.units " &
                                                                     " , acd.amount_charged " &
                                                                     " , pvpc.dx_sequence " &
                                                                     " , pvpc.exclude_flag " &
                                                                     " , pvpc.pm_visit_proc_id " &
                                                                     " , acd.amd_clm_det_id " &
                                                                     " , acd.amd_clm_hdr_id " &
                                                                     " , NVL2(acd.ath_trainer_id, ath.last_name || ', ' || ath.first_name, NULL) athTrainer " &
                                                                     " , ach.CLAIM_SOURCE ClaimSource" &
                                                                     " , TO_CHAR(pvpc.creation_date, 'MM-dd-yyyy') creationDate" &
                                                         " FROM " &
                                                                       " amd_claim_hdrs ach " &
                                                                       " JOIN amd_claim_details	acd	ON ( ach.amd_clm_hdr_id = acd.amd_clm_hdr_id ) " &
                                                                       " JOIN pm_visit_proc_codes pvpc ON (acd.pm_visit_proc_id = pvpc.pm_visit_proc_id) " &
                                                                       " LEFT JOIN athletic_trainers ath ON (ath.ath_trainer_id=acd.ath_trainer_id) " &
                                                         " WHERE " &
                                                                 " ach.amd_clm_hdr_id = {0} " &
                                                       " ORDER BY " &
                                                                  " pm_visit_proc_id ", amdClmHdrID), conPrcCode)
            conPrcCode.Open()
            daPrcCode.SelectCommand = cmdPrcCode
            daPrcCode.Fill(dsPrcCode)

            For Each row As DataRow In dsPrcCode.Tables(0).Rows
                l_prcCode = New ClmProcCode
                l_prcCode.PrcCode = row("entered_prc_code").ToString() & "|" & row("prc_desc").ToString()
                If row("mod_code").ToString() <> "" Then
                    l_prcCode.ModCode = row("mod_code").ToString()
                Else
                    l_prcCode.ModCode = ""
                End If
                l_prcCode.ModCode2 = row("mod_code_2").ToString()
                l_prcCode.ModCode3 = row("mod_code_3").ToString()
                l_prcCode.ModCode4 = row("mod_code_4").ToString()
                l_prcCode.Units = row("units").ToString()
                l_prcCode.AmountCharged = String.Format("${0:n2}", row("amount_charged"))
                l_prcCode.DXSequence = row("dx_sequence").ToString()
                l_prcCode.PMVisitProcID = row("pm_visit_proc_id").ToString()
                l_prcCode.ExcludeFlag = (row("exclude_flag") = "Y")
                l_prcCode.ClmDetID = row("amd_clm_det_id").ToString()
                If row("athTrainer").ToString = "" Then
                    l_prcCode.athTrainer = " "
                Else
                    l_prcCode.athTrainer = row("athTrainer").ToString
                End If
                l_prcCode.creationDate = row("creationDate").ToString()
                l_prcCode.ClaimSource = row("ClaimSource").ToString()
                l_prcCode.ErrMsg = "SUCCESS"
                clmPrcCode.Add(l_prcCode)
            Next

        Catch ex As Exception
            l_prcCode = New ClmProcCode
            l_prcCode.ErrMsg = ex.Message.Replace("""", "'")
            clmPrcCode.Add(l_prcCode)
        Finally
            cmdPrcCode.Dispose()
            conPrcCode.Close()
            daPrcCode.Dispose()
            dsPrcCode.Dispose()
        End Try


        Return clmPrcCode
    End Function

    Class ClmProcCode
        Private _prcCode, _ErrMsg As String
        Private _modCode, _modCode2, _modCode3, _modCode4, _units, _amtCharged, _dxSeq As String
        Private _pmVisitProcID, _clmDetID As Integer
        Private _excludeFlag As Boolean
        Private _athTrainer As String
        Private _creationDate As String
        Private _ClaimSource As String

        Public Property PrcCode() As String
            Get
                Return Me._prcCode
            End Get
            Set(ByVal value As String)
                If Me._prcCode <> value Then
                    Me._prcCode = value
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

        Public Property ModCode() As String
            Get
                Return Me._modCode
            End Get
            Set(ByVal value As String)
                If Me._modCode <> value Then
                    Me._modCode = value
                End If
            End Set
        End Property

        Public Property ModCode2() As String
            Get
                Return Me._modCode2
            End Get
            Set(ByVal value As String)
                If Me._modCode2 <> value Then
                    Me._modCode2 = value
                End If
            End Set
        End Property

        Public Property ModCode3() As String
            Get
                Return Me._modCode3
            End Get
            Set(ByVal value As String)
                If Me._modCode3 <> value Then
                    Me._modCode3 = value
                End If
            End Set
        End Property

        Public Property ModCode4() As String
            Get
                Return Me._modCode4
            End Get
            Set(ByVal value As String)
                If Me._modCode4 <> value Then
                    Me._modCode4 = value
                End If
            End Set
        End Property

        Public Property Units() As String
            Get
                Return Me._units
            End Get
            Set(ByVal value As String)
                If Me._units <> value Then
                    Me._units = value
                End If
            End Set
        End Property

        Public Property AmountCharged() As String
            Get
                Return Me._amtCharged
            End Get
            Set(ByVal value As String)
                If Me._amtCharged <> value Then
                    Me._amtCharged = value
                End If
            End Set
        End Property

        Public Property DXSequence() As String
            Get
                Return Me._dxSeq
            End Get
            Set(ByVal value As String)
                If Me._dxSeq <> value Then
                    Me._dxSeq = value
                End If
            End Set
        End Property

        Public Property ExcludeFlag() As Boolean
            Get
                Return Me._excludeFlag
            End Get
            Set(ByVal value As Boolean)
                If Me._excludeFlag <> value Then
                    Me._excludeFlag = value
                End If
            End Set
        End Property

        Public Property PMVisitProcID() As Integer
            Get
                Return Me._pmVisitProcID
            End Get
            Set(ByVal value As Integer)
                If Me._pmVisitProcID <> value Then
                    Me._pmVisitProcID = value
                End If
            End Set
        End Property

        Public Property ClmDetID() As Integer
            Get
                Return Me._clmDetID
            End Get
            Set(ByVal value As Integer)
                If Me._clmDetID <> value Then
                    Me._clmDetID = value
                End If
            End Set
        End Property

        Public Property athTrainer() As String
            Get
                Return Me._athTrainer
            End Get
            Set(ByVal value As String)
                If Me._athTrainer <> value Then
                    Me._athTrainer = value
                End If
            End Set
        End Property

        Public Property creationDate() As String
            Get
                Return Me._creationDate
            End Get
            Set(ByVal value As String)
                If Me._creationDate <> value Then
                    Me._creationDate = value
                End If
            End Set
        End Property

        Public Property ClaimSource() As String
            Get
                Return Me._ClaimSource
            End Get
            Set(ByVal value As String)
                If Me._ClaimSource <> value Then
                    Me._ClaimSource = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetClaims(ByVal orgUsrID As String, ByVal status As String, ByVal grpID As String, ByVal stuID As String, ByVal errorID As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExpressionsAsSQL As String, ByVal filterExpressionsAsSQL As String) As Generic.List(Of ClaimsList)
        Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim dsClaim As New DataSet()
        Dim daClaim As New OracleDataAdapter
        Dim claimList As New Generic.List(Of ClaimsList)
        Dim l_claim As ClaimsList
        Dim fromRecNo, toRecNo As Integer
        Dim l_wsBackStage As New wsBackStage
        sortExpressionsAsSQL = " ORDER BY " & If(sortExpressionsAsSQL = String.Empty, " dos", sortExpressionsAsSQL)

        If filterExpressionsAsSQL <> "" Then
            filterExpressionsAsSQL = Replace(filterExpressionsAsSQL, "cat_desc", "UPPER(cat_desc)")
            filterExpressionsAsSQL = Replace(filterExpressionsAsSQL, "ProvName", "UPPER(ProvName)")
            filterExpressionsAsSQL = Replace(filterExpressionsAsSQL, "CorrectedNote", "UPPER(CorrectedNote)")
            filterExpressionsAsSQL = Replace(filterExpressionsAsSQL, "rend_prov_taxonomy", "UPPER(rend_prov_taxonomy)")
            filterExpressionsAsSQL = Replace(filterExpressionsAsSQL, "Bill_Prov_Name", "UPPER(Bill_Prov_Name)")

            filterExpressionsAsSQL = filterExpressionsAsSQL.ToUpper
            filterExpressionsAsSQL = Replace(filterExpressionsAsSQL, "TRUE", "True")
            filterExpressionsAsSQL = Replace(filterExpressionsAsSQL, "FALSE", "False")
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        Try

            Dim whereCond As String = " 1 = 1 "

            If orgUsrID <> "0" Then
                whereCond = whereCond + " AND ach.org_usr_id = " & orgUsrID & " "
            End If

            If status <> "All" Then
                whereCond = whereCond + " AND ach.status = '" & status & "' "
            End If

            If grpID <> "" Then
                whereCond = whereCond + " AND ach.grp_id = " & grpID & " "
            End If

            If stuID <> "" Then
                whereCond = whereCond + " AND ach.stu_id = " & stuID & " "
            End If

            If errorID <> "" Then
                whereCond = whereCond + " AND EXISTS ( SELECT 1 " &
                                                                " FROM " &
                                                                        " amd_errors e " &
                                                                        " JOIN amd_error_codes c ON e.amd_err_code_id = c.amd_err_code_id " &
                                                                        " JOIN amd_claim_hdrs a ON e.amd_clm_hdr_id = a.amd_clm_hdr_id " &
                                                                " WHERE " &
                                                                        " a.amd_clm_hdr_id = ach.amd_clm_hdr_id " &
                                                                        " AND e.amd_err_code_id = " & errorID &
                                                        " ) "
            End If



            ''Query Modified by Prasanna on 06-Apr-2016 - Get the edi_last_sent_date
            '' Query Modified by Saranya R on 18-Jun-2019 - For Bill_Prov_Name (Showing rendering provider name which gets printed in box31 in HCFA form as per Tamil request)
            '' Query Modified by Balkis on 25-Jun-2019 - To remove billing provider
            Dim query As String = String.Format("SELECT * FROM ( " &
                                            "SELECT " &
                                                    " q.* " &
                                                    " , ROW_NUMBER() OVER ( " & sortExpressionsAsSQL & " ) rnum " &
                                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                             " FROM ( " &
                " SELECT " &
                                                                                    " G.AMD_OFFICE_KEY AmdOfficeKey " &
                                                                                    " , G.GRP_NUM GrpNum" &
                                                                                    " , GABI.BILL_THROUGH_AMD_FLAG BillThroughAmdFlag" &
                                                                                    " , ACH.STATUS  " &
                                                                                    " , ACH.AMD_ERROR_TYPE AmdErrorType" &
                                                                                    " , OU.USERNAME   ORGNAME " &
                                                                                    " , ACH.DOS " &
                                                                                    " , ACH.TOTAL_CHARGE TotalCharge" &
                                                                                    " , ACH.STUDENT_ID StudentID" &
                                                                                    " , ACH.PATIENT_NAME PatientName" &
                                                                                    " , ACH.CLAIM_SOURCE ClaimSource" &
                                                                                    " , ACH.ACCIDENT_FLAG AccidentFlag" &
                                                                                    " , ACH.PATIENT_AC_NUM PatientAccNum" &
                                                                                    " , DECODE(ach.nutrition_visit_id,NULL,pm_pkg.get_resource_name(ach.orig_pm_res_id),ads_appt_pkg.get_ads_res_name(ach.nutrition_ads_res_id)) PROVNAME" &
                                                                                    " , G.NAME	GRPNAME " &
                                                                                    " , ACH.AMD_CLM_HDR_ID AmdClmHdrID" &
                                                                                    " , ACH.AMD_VISIT_ID AmdVisitID" &
                                                                                    " , ACH.GRP_ID GrpID" &
                                                                                    " , ACH.STU_ID StuID" &
                                                                                    " , ACH.ORG_USR_ID OrgUsrID" &
                                                                                    " , (SELECT count(*) FROM edi_billing_claim_histories ebch WHERE ebch.amd_clm_hdr_id = ach.amd_clm_hdr_id) EDIErrorCount " &
                                                                                    " , NVL(pic.vivature_payer_desc, ic.carrier_name)   CarrierName " &
                                                                                    " , NVL(pic.address_1, ic.address_1)   CarAddress1 " &
                                                                                    " , NVL(pic.address_2, ic.address_2)   CarAddress2 " &
                                                                                    " , NVL(pic.city, ic.city)   CarCity " &
                                                                                    " , NVL(pic.addr_state, ic.state)   CarState " &
                                                                                    " , NVL(pic.zip, ic.zip)   CarZip " &
                                                                                    " , ACH.CLM_PAYER_CTRL_NUM ClmPayerCtrlNum" &
                                                                                    " , ACH.CORRECTED_FLAG CorrectedFlag" &
                                                                                    " , ACH.CORRECTED_NOTE CorrectedNote" &
                                                                                    " , ach.edi_last_sent_date   EDILastSentDate" &
                                                                                    " , ACH.BILLING_STATUS BillingStatus" &
                                                                                    " , ach.edi_first_sent_date  EDIFirstSentDate " &
                                                                                    " , NVL2(ach.ath_trainer_id, ath.last_name || ', ' || ath.first_name, NULL)  athTrainer " &
                                                                                    " , ( SELECT pac.description " &
                                                                                    "     FROM " &
                                                                                    " 		pm_ar_categories	    pac	" &
                                                                                    " 		JOIN pm_ar_queue_txns   paqt ON ( pac.pm_ar_cat_id = paqt.pm_ar_cat_id AND paqt.resolved_org_usr_id IS NULL ) " &
                                                                                    " 		JOIN pm_ar_queue_claims	paqc ON ( paqt.pm_ar_queue_txn_id = paqc.pm_ar_queue_txn_id AND paqc.resolved_org_usr_id IS NULL ) " &
                                                                                    " 	WHERE " &
                                                                                    "         paqc.amd_clm_hdr_id = ach.amd_clm_hdr_id ) cat_desc " &
                                                                                    "  , ( SELECT " &
                                                                                    "     ROUND(TRUNC(SYSDATE) - paqt.followup_date) " &
                                                                                    "   FROM " &
                                                                                    "     pm_ar_queue_txns             paqt  " &
                                                                                    "     JOIN pm_ar_queue_claims      paqc     ON ( paqt.pm_ar_queue_txn_id = paqc.pm_ar_queue_txn_id AND paqc.resolved_org_usr_id IS NULL )   " &
                                                                                    "   WHERE " &
                                                                                    "     paqc.amd_clm_hdr_id = ach.amd_clm_hdr_id " &
                                                                                    "     AND paqt.resolved_org_usr_id IS NULL ) Category_Age " &
                                                                                    " , ( SELECT ou.username " &
                                                                                    "       FROM " &
                                                                                    "           pm_ar_queue_txns        pt " &
                                                                                    "           JOIN pm_ar_queue_claims pc ON ( pc.pm_ar_queue_txn_id = pt.pm_ar_queue_txn_id AND pc.resolved_org_usr_id IS NULL  )  " &
                                                                                    "           JOIN organization_users ou ON ( ou.org_usr_id = pt.org_usr_id ) " &
                                                                                    "       WHERE " &
                                                                                    "           pc.amd_clm_hdr_id = ach.amd_clm_hdr_id " &
                                                                                    "           AND pt.resolved_org_usr_id IS NULL  " &
                                                                                    "   )  ar_owner " &
                                                                                    " , NVL((SELECT manual_entry FROM amd_treatment_hdrs ath WHERE ath.amd_trmt_hdr_id = ach.amd_trmt_hdr_id), 'N')  manual_entry " &
                                                                                    " , NVL2(ach.nutrition_visit_id, 'Y', 'N') nutrition_claim_flag " &
                                                                                    " , ach.rend_prov_taxonomy  rend_prov_taxonomy" &
                                                                                    " , edi_pkg.edi_get_pre_auth(NULL,ach.amd_clm_hdr_id) preAuthNo " &
                                                                                    " , ach.amd_trmt_hdr_id " &
                                                                                    " , ach.cov_clm_bch_id     Cov_Clm_Bch_Id  " &
                                                                                    " , ach.creation_date  creationDate  " &
                                                                    " FROM " &
                                                                                    " amd_claim_hdrs			ach " &
                                                                                    " JOIN groups			g	ON	( g.grp_id = ach.grp_id ) " &
                                                                                    " JOIN group_amd_billing_info	gabi	ON	( gabi.grp_id = g.grp_id ) " &
                                                                                    " JOIN organization_users		ou	ON	( ou.org_usr_id = ach.org_usr_id ) " &
                                                                                    " LEFT JOIN insurance_carriers  ic  ON  ( ic.ins_car_id = ach.last_sent_ins_car_id AND ach.last_sent_pm_ins_car_id IS NULL ) " &
                                                                                    " LEFT JOIN pm_insurance_carriers  pic  ON  ( pic.pm_ins_car_id = ach.last_sent_pm_ins_car_id ) " &
                                                                                    " LEFT JOIN athletic_trainers ath ON (ath.ath_trainer_id=ach.ath_trainer_id) " &
                                                                    " WHERE " &
                                                                                    " {0} " &
                                                                                    " ) q " &
                                                     " WHERE " &
                                                            " 1 = 1 " & filterExpressionsAsSQL &
                                                     " ) s" &
                                            " WHERE " &
                                                    " rnum BETWEEN " & fromRecNo & " AND " & toRecNo, whereCond)

            con.Open()
            cmd = New OracleCommand(query, con)
            daClaim.SelectCommand = cmd
            daClaim.Fill(dsClaim, "AMD_CLAIM_HDRS")

            For Each row As DataRow In dsClaim.Tables(0).Rows
                l_claim = New ClaimsList
                l_claim.AmdOfficeKey = row("AmdOfficeKey").ToString
                l_claim.GrpNum = row("GrpNum").ToString
                l_claim.BillThroughAmdFlag = row("BillThroughAmdFlag").ToString
                l_claim.Status = row("STATUS").ToString
                l_claim.AmdErrorType = row("AmdErrorType").ToString
                l_claim.OrgName = row("ORGNAME").ToString
                l_claim.DOS = Format(row("DOS"), "MM-dd-yyyy")
                l_claim.TotalCharge = String.Format("{0:n2}", row("TotalCharge"))
                l_claim.StudentID = row("StudentID").ToString
                l_claim.PatientName = row("PatientName").ToString
                l_claim.ClaimSource = row("ClaimSource").ToString
                l_claim.AccidentFlag = row("AccidentFlag").ToString
                l_claim.PatientAccNum = row("PatientAccNum").ToString
                l_claim.ProvName = row("PROVNAME").ToString
                l_claim.GrpName = row("GRPNAME").ToString
                l_claim.AmdClmHdrID = row("AmdClmHdrID")
                l_claim.AmdVisitID = row("AmdVisitID").ToString
                l_claim.GrpID = row("GrpID")
                l_claim.StuID = row("StuID")
                l_claim.OrgUsrID = row("OrgUsrID")
                l_claim.EDIErrorCount = row("EDIErrorCount")
                l_claim.CarrierName = row("CarrierName").ToString
                l_claim.CarrierAddress = String.Format("{0}|{1}|{2}|{3}|{4}", row("CarAddress1").ToString, row("CarAddress2").ToString, row("CarCity").ToString, row("CarState").ToString, row("CarZip").ToString)
                l_claim.ClmPayerCtrlNum = row("ClmPayerCtrlNum").ToString
                l_claim.CorrectedFlag = (row("CorrectedFlag").ToString = "Y")
                l_claim.CorrectedNote = row("CorrectedNote").ToString
                l_claim.EDILastSentDate = If(row("EDILastSentDate") Is DBNull.Value, "", Format(row("EDILastSentDate"), "MM-dd-yyyy"))
                l_claim.EDIFirstSentDate = If(row("EDIFirstSentDate") Is DBNull.Value, "", Format(row("EDIFirstSentDate"), "MM-dd-yyyy")) '' Added by Prasanna on 08-Jun-2016
                l_claim.BillingStatus = row("BillingStatus").ToString
                l_claim.athTrainer = row("athTrainer").ToString
                l_claim.creationDate = Format(row("creationDate"), "MM-dd-yyyy")
                If row("cat_desc").ToString = "" Then
                    l_claim.cat_desc = " "
                Else
                    l_claim.cat_desc = row("cat_desc").ToString
                End If
                If row("Category_Age").ToString = "" Then
                    l_claim.Category_Age = " "
                Else
                    l_claim.Category_Age = row("Category_Age").ToString
                End If
                If row("ar_owner").ToString = "" Then
                    l_claim.ar_owner = " "
                Else
                    l_claim.ar_owner = row("ar_owner").ToString
                End If
                l_claim.manual_entry = row("manual_entry").ToString
                l_claim.nutrition_claim_flag = row("nutrition_claim_flag").ToString
                l_claim.rend_prov_taxonomy = row("rend_prov_taxonomy").ToString
                If row("preAuthNo").ToString = "" Then
                    l_claim.preAuthNo = " "
                Else
                    l_claim.preAuthNo = row("preAuthNo").ToString
                End If
                l_claim.AMDTrmtHdrID = row("amd_trmt_hdr_id").ToString
                l_claim.Cov_Clm_Bch_Id = row("Cov_Clm_Bch_Id").ToString
                l_claim.ErrMsg = "SUCCESS"
                l_claim.Count = row("rows_count")
                claimList.Add(l_claim)
            Next

        Catch ex As Exception
            l_claim = New ClaimsList
            l_claim.ErrMsg = ex.Message.Replace("""", "'")
            claimList.Add(l_claim)
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return claimList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCarrierInfo(ByVal amdClmHdrID As String) As String
        Dim carrAddress As String = ""
        Dim conCarr As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdCarr As New OracleCommand
        Dim drCarr As OracleDataReader
        Try
            cmdCarr = New OracleCommand(String.Format(" SELECT " &
 " NVL(pic.vivature_payer_desc, ic.carrier_name)   CarrierName   " &
 " , NVL(pic.address_1, ic.address_1)   CarAddress1   " &
 " , NVL(pic.address_2, ic.address_2)   CarAddress2   " &
 " , NVL(pic.city, ic.city)   CarCity   " &
 " , NVL(pic.addr_state, ic.state)   CarState   " &
 " , NVL(pic.zip, ic.zip)   CarZip " &
 " , pic.id_payer " &
 " , pic.emcid " &
" FROM " &
 " amd_claim_hdrs ach " &
 " LEFT JOIN insurance_carriers  ic  ON  ( ic.ins_car_id = ach.last_sent_ins_car_id AND ach.last_sent_pm_ins_car_id IS NULL )   " &
 " LEFT JOIN pm_insurance_carriers  pic  ON  ( pic.pm_ins_car_id = ach.last_sent_pm_ins_car_id ) " &
" WHERE " &
 " ach.amd_clm_hdr_id = {0} ", amdClmHdrID), conCarr)
            conCarr.Open()
            drCarr = cmdCarr.ExecuteReader()
            If drCarr.HasRows Then
                drCarr.Read()
                carrAddress = String.Format("SUCCESS|{0}|{1}|{2}|{3}|{4}|{5}|{6}", drCarr("CarAddress1").ToString, drCarr("CarAddress2").ToString, drCarr("CarCity").ToString, drCarr("CarState").ToString, drCarr("CarZip").ToString, drCarr("id_payer").ToString, drCarr("emcid").ToString)
                drCarr.Close()
            End If
            drCarr.Dispose()
        Catch ex As Exception
            carrAddress = "ERROR|" & ex.Message.Replace("""", "'")
        Finally
            cmdCarr.Dispose()
            conCarr.Close()
        End Try

        Return carrAddress
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function saveProcCodes(ByVal ProcXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim conUpdateProcCode As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdUpdateProcCode As New OracleCommand
        Dim l_msg As OracleParameter
        Dim result As String = "SUCCESS"
        Dim query As String = ""
        Dim retVal As String

        Try
            Dim l_UpdateQuery As String = " DECLARE " &
                                                " l_proc_code_xml   CLOB ; " &
                                            " BEGIN " &
                                                  " l_proc_code_xml := :P_PROC_CODES_XML ; " &
                                                  " FOR  rec  IN " &
                                                  " ( " &
                                                   " SELECT " &
                                                    " TRIM(EXTRACTVALUE ( VALUE(X), '/PmVisitProcCode/PmVisitProcId')) 		pm_visit_proc_id " &
                                                    " , TRIM(EXTRACTVALUE (VALUE(X), '/PmVisitProcCode/ModCode'))		mode_code " &
                                                    " , TRIM(EXTRACTVALUE (VALUE(X), '/PmVisitProcCode/ModCode2'))		mode_code_2 " &
                                                    " , TRIM(EXTRACTVALUE (VALUE(X), '/PmVisitProcCode/ModCode3'))		mode_code_3 " &
                                                    " , TRIM(EXTRACTVALUE (VALUE(X), '/PmVisitProcCode/ModCode4'))		mode_code_4 " &
                                                    " , TRIM(EXTRACTVALUE (VALUE(X), '/PmVisitProcCode/ExcludeFlag'))		exclude_flag " &
                                                    " , TRIM(EXTRACTVALUE (VALUE(X), '/PmVisitProcCode/Units'))		        Units " &
                                                    " , TRIM(EXTRACTVALUE (VALUE(X), '/PmVisitProcCode/AmountCharged'))		AmountCharged " &
                                                   " FROM " &
                                                    " TABLE( XMLSEQUENCE (XMLTYPE (l_proc_code_xml).extract('/PmVisitProcCodes/PmVisitProcCode')))	X " &
                                                  " ) " &
                                                  " LOOP " &
                                                      " UPDATE  " &
                                                        " pm_visit_proc_codes  " &
                                                                              " SET " &
                                                        " mod_code = rec.mode_code " &
                                                                                          " , mod_code_2 = rec.mode_code_2 " &
                                                                                          " , mod_code_3 = rec.mode_code_3 " &
                                                                                          " , mod_code_4 = rec.mode_code_4 " &
                                                                                          " , exclude_flag = rec.exclude_flag " &
                                                                                          " , Units        = rec.Units " &
                                                                                          " , Amount_Charged = rec.AmountCharged " &
                                                                             " WHERE " &
                                                                                           " pm_visit_proc_id = rec.pm_visit_proc_id ; " &
                                                  " END LOOP ; " &
                                                                                        " :P_MESSAGE := 'SUCCESS' ;  " &
                                                 " EXCEPTION " &
                                                                 " WHEN OTHERS THEN   " &
                                                                               " :P_MESSAGE := 'Contact Administrator -' || SQLERRM ;   " &
                                                                               " ROLLBACK ; " &
                                            " END ; "
            conUpdateProcCode.Open()
            cmdUpdateProcCode = New OracleCommand(l_UpdateQuery, conUpdateProcCode)
            cmdUpdateProcCode.CommandType = CommandType.Text
            cmdUpdateProcCode.Parameters.Add("P_PROC_CODES_XML", OracleType.Clob).Value = IIf(ProcXML = "", DBNull.Value, ProcXML)

            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            l_msg.Direction = ParameterDirection.Output
            cmdUpdateProcCode.Parameters.Add(l_msg)
            cmdUpdateProcCode.ExecuteNonQuery()

            l_msg.Value = l_msg.Value.ToString().Trim()
            If l_msg.Value <> "SUCCESS" Then
                result = "ERROR|" & l_msg.Value
                conUpdateProcCode.Close()
                retVal = SendEmail(ProcXML, result)
                If retVal <> "SUCCESS" Then
                    result = result + ", " + retVal
                End If
            End If
        Catch ex As Exception
            result = "ERROR|" & ex.Message.Replace("""", "'")
            conUpdateProcCode.Close()
            retVal = SendEmail(ProcXML, result)
            If retVal <> "SUCCESS" Then
                result = result + ", " + retVal
            End If
        Finally
            cmdUpdateProcCode.Dispose()
            conUpdateProcCode.Close()
            conUpdateProcCode.Dispose()
        End Try
        Return result
    End Function

    Protected Shared Function SendEmail(ByVal XML As String, ByVal ErrorMsg As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            cmd = New OracleCommand("ecs_pkg.ecs_email", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_SENDER", OracleType.VarChar).Value = "no_reply@inpoweriq.com"
            cmd.Parameters.Add("P_RECIPIENT", OracleType.VarChar).Value = "ContactPerson@inpoweriq.com"
            cmd.Parameters.Add("P_SUBJECT", OracleType.VarChar).Value = "REG: Claim Inbox Error"
            cmd.Parameters.Add("P_MSG", OracleType.VarChar).Value = XML.ToString.Length & ", " & XML & " - " & ErrorMsg
            cmd.ExecuteNonQuery()
        Catch ex As Exception
            Return ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return "SUCCESS"
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetErrorDescription(ByVal AmdClmHdrID As String, ByVal sortExp As String) As Generic.IList(Of ClaimErrorDesc)
        Dim l_ConnStr As New ConnString
        Dim conError As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim daError As New OracleDataAdapter
        Dim cmdError As New OracleCommand
        Dim dsError As New Data.DataSet
        Dim errorList As New Generic.List(Of ClaimErrorDesc)
        Dim l_error As ClaimErrorDesc
        Dim SortExpression As String = ""

        SortExpression = "ORDER BY " & If(sortExp = String.Empty, "ErrorDesc", sortExp)

        Try
            conError.Open()

            Dim query As String = "SELECT " &
                                                    " q.* " &
                                                    " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " &
                                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                             " FROM ( " &
                                             " SELECT " &
                                                     " aec.description ErrorDesc" &
                                                     " , aec.resolution Resolution" &
                                                     " , ae.error_text  ErrorText" &
                                                     " , ae.AMD_ERR_CODE_ID  amd_err_code_id" &
                                             " FROM" &
                                                     " amd_errors ae " &
                                                 " JOIN amd_error_codes aec ON (aec.AMD_ERR_CODE_ID = ae.AMD_ERR_CODE_ID )" &
                                             " WHERE" &
                                                 " ae.amd_clm_hdr_id = " & AmdClmHdrID &
                                             " ) q "

            cmdError = New OracleCommand(query, conError)
            daError.SelectCommand = cmdError
            daError.Fill(dsError)

            For Each row As DataRow In dsError.Tables(0).Rows
                l_error = New ClaimErrorDesc
                l_error.ErrorDesc = row("ErrorDesc").ToString
                l_error.Resolution = row("Resolution").ToString
                l_error.ErrorText = row("ErrorText").ToString
                l_error.ErrMsg = "SUCCESS"
                errorList.Add(l_error)
            Next

        Catch ex As Exception
            l_error = New ClaimErrorDesc
            l_error.ErrMsg = ex.Message.ToString.Replace("""", "'")
            errorList.Add(l_error)
        Finally
            dsError.Dispose()
            daError.Dispose()
            cmdError.Dispose()
            conError.Close()
        End Try

        Return errorList
    End Function

    Public Class ClaimErrorDesc
        Private l_errorDesc, l_resolution, l_errorText, _ErrMsg As String

        Public Property ErrorDesc() As String
            Get
                Return Me.l_errorDesc
            End Get
            Set(ByVal value As String)
                If (Me.l_errorDesc <> value) Then
                    Me.l_errorDesc = value
                End If
            End Set
        End Property

        Public Property Resolution() As String
            Get
                Return Me.l_resolution
            End Get
            Set(ByVal value As String)
                If (Me.l_resolution <> value) Then
                    Me.l_resolution = value
                End If
            End Set
        End Property

        Public Property ErrorText() As String
            Get
                Return Me.l_errorText
            End Get
            Set(ByVal value As String)
                If (Me.l_errorText <> value) Then
                    Me.l_errorText = value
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
    Public Shared Function GetCciEditMade(ByVal AmdClmHdrID As String, ByVal sortExpr As String) As Generic.IList(Of CCIEditMade)
        Dim l_ConnStr As New ConnString
        Dim conEdit As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim dacciEdit As New OracleDataAdapter
        Dim cmdcciEdit As New OracleCommand
        Dim dscciEdit As New Data.DataSet
        Dim CCIEditList As New Generic.List(Of CCIEditMade)
        Dim l_error As CCIEditMade
        Dim SortExpression As String = ""

        SortExpression = "ORDER BY " & If(sortExpr = String.Empty, "edit_made", sortExpr)
        Try
            conEdit.Open()

            Dim query As String = "SELECT " &
                                                    " q.* " &
                                                    " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " &
                                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                             " FROM ( " &
                                   " SELECT " &
                                           " edit_made    " &
                                           " ,edit_reason " &
                                           " ,edit_date   " &
                                   " FROM  " &
                                           " edi_cci_edits " &
                                    " WHERE " &
                                           " amd_clm_hdr_id = " & AmdClmHdrID &
                                    " ) q "
            cmdcciEdit = New OracleCommand(query, conEdit)
            dacciEdit.SelectCommand = cmdcciEdit
            dacciEdit.Fill(dscciEdit)

            For Each dr As DataRow In dscciEdit.Tables(0).Rows
                l_error = New CCIEditMade
                l_error.edit_made = dr("edit_made").ToString
                l_error.edit_reason = dr("edit_reason").ToString
                l_error.edit_date = Format(dr("edit_date"), "MM-dd-yyyy")
                l_error.ErrMsg = "SUCCESS"
                CCIEditList.Add(l_error)
            Next
        Catch ex As Exception
            l_error = New CCIEditMade
            l_error.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CCIEditList.Add(l_error)
        Finally
            dscciEdit.Dispose()
            dacciEdit.Dispose()
            cmdcciEdit.Dispose()
            conEdit.Close()
        End Try

        Return CCIEditList
    End Function

    Class CCIEditMade
        Dim _edit_made, _edit_reason, _edit_date, _ErrMsg, _AmdClmHdrID As String
        Public Property edit_made As String
            Get
                Return _edit_made
            End Get
            Set(ByVal value As String)
                If Me._edit_made <> value Then
                    Me._edit_made = value
                End If
            End Set
        End Property
        Public Property edit_reason As String
            Get
                Return _edit_reason
            End Get
            Set(ByVal value As String)
                If Me._edit_reason <> value Then
                    Me._edit_reason = value
                End If
            End Set
        End Property
        Public Property edit_date As String
            Get
                Return _edit_date
            End Get
            Set(ByVal value As String)
                If Me._edit_date <> value Then
                    Me._edit_date = value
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
        Public Property AmdClmHdrID As String
            Get
                Return _AmdClmHdrID
            End Get
            Set(ByVal value As String)
                If Me._AmdClmHdrID <> value Then
                    Me._AmdClmHdrID = value
                End If
            End Set
        End Property
    End Class

    Protected Sub rbHiddenExportExcel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbHiddenExportExcel.Click
        EportToExcelClm()
    End Sub

    Private Sub EportToExcelClm()
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim dtExcel As New Data.DataTable
        Dim tw As New System.IO.StringWriter()
        Dim hw As New System.Web.UI.HtmlTextWriter(tw)
        Dim caption As String
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        Dim style As String = "<style>.text {mso-number-format:\@; } </style>"

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Dim whereCond As String = " 1 = 1 "

        If hfWherecond.Value <> "" Then
            hfWherecond.Value = Replace(hfWherecond.Value, "cat_desc", "UPPER(cat_desc)")
            hfWherecond.Value = Replace(hfWherecond.Value, "ProvName", "UPPER(ProvName)")
            hfWherecond.Value = Replace(hfWherecond.Value, "CorrectedNote", "UPPER(CorrectedNote)")
            hfWherecond.Value = Replace(hfWherecond.Value, "Bill_Prov_Name", "UPPER(Bill_Prov_Name)")
        End If

        If hfWherecond.Value.Split("|")(0) <> "0" Then
            whereCond = whereCond + " AND ach.org_usr_id = " & hfWherecond.Value.Split("|")(0) & " "
        End If

        If hfWherecond.Value.Split("|")(1) <> "All" Then
            whereCond = whereCond + " AND ach.status = '" & hfWherecond.Value.Split("|")(1) & "' "
        End If

        If hfWherecond.Value.Split("|")(2) <> "" Then
            whereCond = whereCond + " AND ach.grp_id = " & hfWherecond.Value.Split("|")(2) & " "
        End If

        If hfWherecond.Value.Split("|")(3) <> "" Then
            whereCond = whereCond + " AND ach.stu_id = " & hfWherecond.Value.Split("|")(3) & " "
        End If

        '' Query Modified by Saranya R on 18-Jun-2019 - For Bill_Prov_Name (Showing rendering provider name which gets printed in box31 in HCFA form as per Tamil request)
        Try
            con.Open()
            Dim Query As String = " SELECT " &
                                    " q.* " &
                                    " , (SELECT " &
                                            " LISTAGG(rownum || '. ' || aec.description, '<br>') WITHIN GROUP (ORDER BY rownum, ae.amd_clm_hdr_id)" &
                                        " FROM " &
                                            " amd_errors ae " &
                                            "JOIN amd_error_codes aec ON (aec.amd_err_code_id = ae.amd_err_code_id )" &
                                        " WHERE " &
                                            " ae.amd_clm_hdr_id = q.AmdClmHdrID )	 error_desc " &
                                    " FROM ( " &
                                                  " SELECT " &
                                                                  "  G.GRP_NUM GrpNum" &
                                                                  " , ACH.CLAIM_SOURCE ClaimSource" &
                                                                  " , ACH.AMD_CLM_HDR_ID AmdClmHdrID" &
                                                                  " , ACH.PATIENT_NAME PatientName" &
                                                                  " , ACH.DOS      DOS " &
                                                                  " , TO_CHAR(ACH.DOS, 'MM-dd-yyyy') ""DOS_CHAR"" " &
                                                                  " , ACH.TOTAL_CHARGE TotalCharge" &
                                                                  " , ( SELECT UPPER(pac.description) " &
                                                                  "     FROM " &
                                                                  " 		pm_ar_categories	    pac	" &
                                                                  " 		JOIN pm_ar_queue_txns   paqt ON ( pac.pm_ar_cat_id = paqt.pm_ar_cat_id AND paqt.resolved_org_usr_id IS NULL ) " &
                                                                  " 		JOIN pm_ar_queue_claims	paqc ON ( paqt.pm_ar_queue_txn_id = paqc.pm_ar_queue_txn_id AND paqc.resolved_org_usr_id IS NULL ) " &
                                                                  " 	WHERE " &
                                                                  "         paqc.amd_clm_hdr_id = ach.amd_clm_hdr_id ) cat_desc " &
                                                                  " , ( SELECT " &
                                                                  "       ROUND(TRUNC(SYSDATE) - paqt.followup_date)" &
                                                                  "   FROM " &
                                                                  "       pm_ar_queue_txns        paqt   " &
                                                                  "       JOIN pm_ar_queue_claims      paqc     ON ( paqt.pm_ar_queue_txn_id = paqc.pm_ar_queue_txn_id AND paqc.resolved_org_usr_id IS NULL )  " &
                                                                  "   WHERE " &
                                                                  "       paqc.amd_clm_hdr_id = ach.amd_clm_hdr_id  " &
                                                                  "       AND paqt.resolved_org_usr_id IS NULL  )   Category_Age " &
                                                                  " , ( SELECT ou.username " &
                                                                  "       FROM " &
                                                                  "           pm_ar_queue_txns        pt " &
                                                                  "           JOIN pm_ar_queue_claims pc ON ( pc.pm_ar_queue_txn_id = pt.pm_ar_queue_txn_id AND pc.resolved_org_usr_id IS NULL  )  " &
                                                                  "           JOIN organization_users ou ON ( ou.org_usr_id = pt.org_usr_id ) " &
                                                                  "       WHERE " &
                                                                  "           pc.amd_clm_hdr_id = ach.amd_clm_hdr_id " &
                                                                  "           AND pt.resolved_org_usr_id IS NULL  " &
                                                                  "   )  ar_owner " &
                                                                  " , ACH.STATUS  Status" &
                                                                  " , ACH.BILLING_STATUS BillingStatus" &
                                                                  " , OU.USERNAME   ORGNAME " &
                                                                  " , DECODE(ach.nutrition_visit_id,NULL,pm_pkg.get_resource_name(ach.orig_pm_res_id),ads_appt_pkg.get_ads_res_name(ach.nutrition_ads_res_id)) PROVNAME" &
                                                                  " , ach.rend_prov_taxonomy  rend_prov_taxonomy" &
                                                                  " , (SELECT " &
                                                                  "          NVL2(rend_prov_last_name, rend_prov_last_name || ', ' || rend_prov_first_name || NVL2(rend_prov_middle_name, ' ', NULL) || rend_prov_middle_name, NULL) " &
                                                                  "    FROM " &
                                                                  "          edi_billing_claim_hdrs " &
                                                                  "    WHERE " &
                                                                  "          edi_clm_hdr_id = (select max(edi_clm_hdr_id) from edi_billing_claim_hdrs where amd_clm_hdr_id = ach.amd_clm_hdr_id) " &
                                                                  "    ) Bill_Prov_Name " &
                                                                  " , NVL2(ach.ath_trainer_id, ath.last_name || ', ' || ath.first_name, NULL)  athTrainer " &
                                                                  " , TO_CHAR(ach.creation_date, 'MM-dd-yyyy') creationDate " &
                                                                  " , ach.edi_first_sent_date  EDIFirstSentDate " &
                                                                  " , TO_CHAR(ach.edi_first_sent_date, 'MM-dd-yyyy')  ""EDIFirstSentDate_CHAR"" " &
                                                                  " , ach.edi_last_sent_date   EDILastSentDate" &
                                                                  " , TO_CHAR(ach.edi_last_sent_date, 'MM-dd-yyyy')  ""EDILastSentDate_CHAR"" " &
                                                                  " , NVL(pic.vivature_payer_desc, ic.carrier_name)   CarrierName " &
                                                                  " , ACH.CLM_PAYER_CTRL_NUM ClmPayerCtrlNum" &
                                                                  " , ACH.CORRECTED_FLAG CorrectedFlag" &
                                                                  " , ACH.CORRECTED_NOTE CorrectedNote" &
                                                                  " , NVL((SELECT manual_entry FROM amd_treatment_hdrs ath WHERE ath.amd_trmt_hdr_id = ach.amd_trmt_hdr_id), 'N')  manual_entry" &
                                                                  " , NVL2(ach.nutrition_visit_id, 'Y', 'N') nutrition_claim_flag " &
                                                                  " , ach.cov_clm_bch_id     cov_clm_bch_id  " &
                                                 " FROM " &
                                                                  " amd_claim_hdrs			ach " &
                                                                  " JOIN groups			g	ON	( g.grp_id = ach.grp_id ) " &
                                                                  " JOIN group_amd_billing_info	gabi	ON	( gabi.grp_id = g.grp_id ) " &
                                                                  " JOIN organization_users		ou	ON	( ou.org_usr_id = ach.org_usr_id ) " &
                                                                  " LEFT JOIN insurance_carriers  ic  ON  ( ic.ins_car_id = ach.last_sent_ins_car_id AND ach.last_sent_pm_ins_car_id IS NULL ) " &
                                                                  " LEFT JOIN pm_insurance_carriers  pic  ON  ( pic.pm_ins_car_id = ach.last_sent_pm_ins_car_id ) " &
                                                                  " LEFT JOIN athletic_trainers ath ON (ath.ath_trainer_id=ach.ath_trainer_id) " &
                                                 " WHERE " &
                                                            whereCond &
                                                 " ORDER BY " &
                                                                  " dos" &
                                                 " ) q WHERE  1 = 1" & hfWherecond.Value.ToUpper.Split("|")(4).ToUpper

            cmd = New OracleCommand(Query, con)
            dtExcel.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
            cmd.ExecuteNonQuery()
            dtExcel.Columns.Remove("DOS")
            dtExcel.Columns.Remove("EDIFirstSentDate")
            dtExcel.Columns.Remove("EDILastSentDate")

            Dim dgExcelGrid As New DataGrid()
            dgExcelGrid.DataSource = dtExcel
            dtExcel.Columns("GrpNum").ColumnName = "School #"
            dtExcel.Columns("ClaimSource").ColumnName = "Claim Source"
            dtExcel.Columns("AmdClmHdrID").ColumnName = "Clm Hdr ID"
            dtExcel.Columns("PatientName").ColumnName = "Name"
            dtExcel.Columns("DOS_CHAR").ColumnName = "DOS"
            dtExcel.Columns("TotalCharge").ColumnName = "Total Charge"
            dtExcel.Columns("cat_desc").ColumnName = "Current AR Category"
            dtExcel.Columns("Category_Age").ColumnName = "Current AR Category Age"
            dtExcel.Columns("ar_owner").ColumnName = "Current AR Owner"
            dtExcel.Columns("Status").ColumnName = "Status"
            dtExcel.Columns("BillingStatus").ColumnName = "Client Side Status"
            dtExcel.Columns("ORGNAME").ColumnName = "Username"
            dtExcel.Columns("PROVNAME").ColumnName = "Rendering Prov Name"
            dtExcel.Columns("rend_prov_taxonomy").ColumnName = "Rendering Prov Taxonomy"
            dtExcel.Columns("Bill_Prov_Name").ColumnName = "Billing Provider"
            dtExcel.Columns("AthTrainer").ColumnName = "Ath Trainer"
            dtExcel.Columns("creationDate").ColumnName = "Creation Date"
            dtExcel.Columns("EDIFirstSentDate_CHAR").ColumnName = "First Submit Date"
            dtExcel.Columns("EDILastSentDate_CHAR").ColumnName = "Last Submit Date"
            dtExcel.Columns("CarrierName").ColumnName = "Last Billed Carrier"
            dtExcel.Columns("ClmPayerCtrlNum").ColumnName = "Payer Control #"
            dtExcel.Columns("CorrectedFlag").ColumnName = "Corrected"
            dtExcel.Columns("CorrectedNote").ColumnName = "Corrected Notes"
            dtExcel.Columns("manual_entry").ColumnName = "Manual Claim?"
            dtExcel.Columns("nutrition_claim_flag").ColumnName = "Nutrition Claim?"
            dtExcel.Columns("cov_clm_bch_id").ColumnName = "Covid Batch Id"
            dtExcel.Columns("error_desc").ColumnName = "Errors"
            dgExcelGrid.HeaderStyle.Font.Bold = True
            dgExcelGrid.BackColor = Drawing.Color.White
            dgExcelGrid.Font.Size = 10
            dgExcelGrid.Caption = "<div align='left' style='font-size: 9pt'><b> User : </b> " + rcbUserName.Text + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> Status : </b>  " + rcbErrorStatus.Text + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> School# : </b>  " + rcbGroup.Text + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> Student : </b>   " + rcbSearchStudents.Text + "</div>"
            dgExcelGrid.HeaderStyle.HorizontalAlign = HorizontalAlign.Center
            dgExcelGrid.DataBind()
            For i = 0 To dgExcelGrid.Items.Count - 1
                Convert.ToDecimal(dgExcelGrid.Items(i).Cells(5).Text).ToString("#,0.00")
            Next

            dgExcelGrid.RenderControl(hw)
            Response.AddHeader("content-disposition", "attachment; filename=Claim_Inbox.xls")
            Response.ContentType = "application/excel"
            Me.EnableViewState = False
            Response.Write(style.ToString())
            Response.Write(tw.ToString())
            Response.End()
        Catch ex As Exception
            ramClaimInbox.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            If CBool(con.State) Then
                dtExcel.Clear()
                cmd.Dispose()
                con.Close()
            End If
        End Try
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetErrors(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim GrpID, StuID, OrgID As String
        Dim l_sqlConnStr As New ConnString
        Dim WhereCondition As String = ""

        If context.ContainsKey("GrpID") Then
            GrpID = context("GrpID").ToString
        End If

        If context.ContainsKey("StuID") Then
            StuID = context("StuID").ToString
        End If

        If context.ContainsKey("OrgID") Then
            OrgID = context("OrgID").ToString
        End If

        If OrgID <> "" And OrgID <> 0 Then
            WhereCondition = WhereCondition & "  AND a.org_usr_id = " & OrgID
        End If

        If GrpID <> "" Then
            WhereCondition = WhereCondition & "  AND a.grp_id = " & GrpID
        End If

        If StuID <> "" Then
            WhereCondition = WhereCondition & "  AND a.stu_id = " & StuID
        End If

        query = " SELECT " &
                        " c.description       description" &
                        " , count(DISTINCT e.amd_clm_hdr_id)  ErrCount" &
                        ", e.amd_err_code_id  amd_err_code_id" &
                " FROM " &
                        " amd_errors   e " &
                        " JOIN amd_error_codes c ON e.amd_err_code_id = c.amd_err_code_id " &
                        " JOIN amd_claim_hdrs a ON a.amd_clm_hdr_id = e.amd_clm_hdr_id " &
                " WHERE " &
                        " 1 = 1 " &
                        " AND a.status = 'ERROR' " &
                        WhereCondition &
                " GROUP BY " &
                        " c.description " &
                         ",e.amd_err_code_id " &
                " ORDER BY " &
                        " 2 desc "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daAction As New OracleDataAdapter(cmd)
        Dim dtAction As New DataTable()

        Try
            con.Open()
            daAction.Fill(dtAction)
            For Each dtRow As DataRow In dtAction.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("description").ToString
                itemData.Value = dtRow("amd_err_code_id").ToString
                itemData.Attributes.Add("ErrCount", dtRow("ErrCount").ToString())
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
    Protected Sub btnForPostBack_Click(sender As Object, e As System.EventArgs) Handles btnForPostBack.Click
        TryCast(ucInsuranceInfo.FindControl("rgInsurance"), RadGrid).Rebind()
    End Sub

    ''Injury Details - Begin
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetInjuryIncident(ByVal context As RadComboBoxContext) As RadComboBoxData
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
        If (context("amdClmHdrID") <> "") Then

            query = " SELECT    DISTINCT " &
                                " ii.inj_inc_id                               inj_id" &
                                " , TO_CHAR(ii.injury_date, 'MM-DD-YYYY')     injury_date " &
                                " , ba.description                            body_area " &
                                " , bp.description                            body_part " &
                                " , ii.injury_side                            side" &
                                " , ads_pkg.get_ads_injuries(ii.inj_inc_id)   injuries " &
                                " , ii.athletic_related_inj_flag " &
                                " , ii.status " &
                                " , NVL(TO_CHAR(ii.closed_injury_date, 'MM-DD-YYYY' ),'') closed_date " &
                                " , ii.injury_date " &
                    " FROM " &
                                " amd_claim_hdrs                ach " &
                                " JOIN amd_treatment_hdrs       ath ON (ath.amd_trmt_hdr_id = ach.amd_trmt_hdr_id) " &
                                " JOIN amd_treatment_details atd ON (atd.amd_trmt_hdr_id = ath.amd_trmt_hdr_id) " &
                                " JOIN treatment_details td ON (td.treat_dtl_id = atd.treat_dtl_id)" &
                                " JOIN treatment_hdrs th ON (th.treat_hdr_id = td.treat_hdr_id)" &
                                " JOIN injury_incidents   ii  ON (ii.inj_inc_id = th.inj_inc_id) " &
                                " JOIN body_areas         ba  ON (ba.body_area_id = ii.body_area_id) " &
                                " JOIN body_parts         bp  ON (bp.body_part_id = ii.body_part_id) " &
                   " WHERE " &
                                " ach.amd_clm_hdr_id =" & context("amdClmHdrID") &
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetIncidentInfo(ByVal inj_inc_id As String)
        Dim con As New OracleConnection
        Dim l_OracleConnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader
        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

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
                                                 " , atr.npi_number     NPI " &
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
                  "|" + dr("username").ToString + "|" + dr("maintenance_flag").ToString + "|" + dr("init_eval_code").ToString + "|" + dr("athletic_related_inj_flag").ToString + "|" + dr("athletic_trainer_notes").ToString + "|" + dr("NPI").ToString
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

    <WebMethod(EnableSession:=True)>
    Public shared Function GetInjDet(ByVal inj_inc_id As String, ByVal dos As String) As System.Collections.Generic.IList(Of InjDet)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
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
                        " , (select ecs_pkg.get_icd_code(vaid.inj_dtl_id,'" & Format(Convert.ToDateTime(dos), "dd-MMM-yyyy") & "') FROM Dual) dx_code " &
                        " , vaid.injury " &
                        " , vaid.site " &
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
    ''Injury Details - End

    '' PreAuthResponseHistory - Start
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPreAuthRespHistory(ByVal clmHdrId As String, ByVal sortExpressions As String) As System.Collections.Generic.IList(Of PreAuthRespHistory)
        Dim l_SqlConnstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_SqlConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daPreAuthRespHistory As New OracleDataAdapter
        Dim dsPreAuthRespHistory As New DataSet()
        Dim Query As String
        Dim l_sortExpressions As String = ""
        Dim PreAuthRespHistory As New System.Collections.Generic.List(Of PreAuthRespHistory)
        Dim PreAuthRespHistType As New PreAuthRespHistory
        Try
            con.Open()
            l_sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "ads_pre_auth_call_resp_id DESC", sortExpressions)
            Query = "SELECT " &
                               " q.* " &
                               " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                               " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                   " FROM ( " &
                    " SELECT  DISTINCT " &
                                         " apacr.ads_pre_auth_call_resp_id              " &
                                         " ,apacr.created_by Caller                     " &
                                         " ,apacr.res_typ_id                            " &
                                         " ,apacr.followup_date                         " &
                                         " ,apacr.comments                              " &
                                         " ,apacr.reference_number                      " &
                                         " ,rt.description                              " &
                                         " ,apacr.last_update_date          Called_Date " &
                                         " , (  " &
                                                " SELECT  " &
                                                          " pr.first_name|| NVL2(pr.middle_initial, ' ' || pr.middle_initial, pr.middle_initial)  || ' ' || pr.name || ' ' || pr.title " &
                                                " FROM " &
                                                        " pm_resources  pr " &
                                                " WHERE " &
                                                        " pr.pm_res_id = apacr.pm_res_id " &
                                                " )                           prov_name  " &
                    " FROM " &
                           " amd_claim_hdrs ach                                                                                                      " &
                           " JOIN amd_treatment_hdrs                ath            ON (ath.amd_trmt_hdr_id = ach.amd_trmt_hdr_id)                    " &
                           " JOIN amd_treatment_details             atd            ON (ath.amd_trmt_hdr_id = atd.amd_trmt_hdr_id)                    " &
                           " JOIN treatment_details                 td             ON (td.treat_dtl_id = atd.treat_dtl_id)                           " &
                           " JOIN treatment_hdrs                    th             ON (th.treat_hdr_id = td.treat_hdr_id)                            " &
                           " JOIN injury_incidents                  ii             ON (ii.inj_inc_id = th.inj_inc_id)                                " &
                           " JOIN ads_pre_auth_queue_txns           apaqt          ON (apaqt.inj_inc_id = ii.inj_inc_id)                             " &
                           " JOIN ads_pre_auth_call_response        apacr          ON (apacr.ads_pre_aut_que_txn_id = apaqt.ads_pre_aut_que_txn_id)  " &
                           " JOIN response_types                    rt             ON (rt.res_typ_id = apacr.res_typ_id)                             " &
                    " WHERE " &
                            " ach.amd_clm_hdr_id = " & clmHdrId &
                            " ) q "
            cmd = New OracleCommand(Query, con)
            daPreAuthRespHistory.SelectCommand = cmd
            daPreAuthRespHistory.Fill(dsPreAuthRespHistory)

            For Each drPreAuthRespHistory As DataRow In dsPreAuthRespHistory.Tables(0).Rows
                PreAuthRespHistType = New PreAuthRespHistory
                PreAuthRespHistType.ads_pre_auth_call_resp_id = drPreAuthRespHistory("ads_pre_auth_call_resp_id").ToString
                PreAuthRespHistType.res_typ_id = drPreAuthRespHistory("res_typ_id").ToString
                If drPreAuthRespHistory("followup_date").ToString <> "" Then
                    PreAuthRespHistType.followup_date = Format(Convert.ToDateTime(drPreAuthRespHistory("followup_date")), "MM-dd-yyyy")
                Else
                    PreAuthRespHistType.followup_date = drPreAuthRespHistory("followup_date").ToString
                End If
                PreAuthRespHistType.Called_Date = Format(Convert.ToDateTime(drPreAuthRespHistory("Called_Date")), "MM-dd-yyyy")
                PreAuthRespHistType.comments = drPreAuthRespHistory("comments").ToString
                PreAuthRespHistType.description = drPreAuthRespHistory("description").ToString
                PreAuthRespHistType.RowCount = drPreAuthRespHistory("rows_count").ToString
                PreAuthRespHistType.Caller = drPreAuthRespHistory("Caller").ToString
                PreAuthRespHistType.reference_number = drPreAuthRespHistory("reference_number").ToString
                PreAuthRespHistType.prov_name = drPreAuthRespHistory("prov_name").ToString
                PreAuthRespHistType.ErrMsg = "SUCCESS"
                PreAuthRespHistory.Add(PreAuthRespHistType)
            Next

        Catch ex As Exception
            PreAuthRespHistType = New PreAuthRespHistory
            PreAuthRespHistType.ErrMsg = " Problem in retrieving Pre Auth History. Please Contact Administrator. " & ex.Message.ToString.Replace("""", "'")
            PreAuthRespHistory.Add(PreAuthRespHistType)
        Finally
            dsPreAuthRespHistory.Clear()
            daPreAuthRespHistory.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return PreAuthRespHistory
    End Function
    Public Class PreAuthRespHistory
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

    ''Added By Karthika R On 11-04-2020 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunClaimInboxReport(ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "HCFAClaimPaper", paramList, "PDF")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    '' Added by BalaBhuvana on 09-Jan-2020 - For PWK Attachment.
    <WebMethod(EnableSession:=True)>
    Public Shared Function ExportAttachment(ByVal pwk_out_txn_id As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_fileName As String = ""
        Dim Query As String
        Dim Report_file_name As OracleParameter
        Dim lPwkAtt As String
        Try
            'Open Database Connecton
            con.Open()

            Query = " SELECT " &
                        " a.att_id " &
                    " FROM " &
                        "  attachments a " &
                    " WHERE " &
                       " a.pwk_out_txn_id = :P_PWK_OUT_TXN_ID "
            cmd = New OracleCommand(Query, con)
            cmd.Parameters.Add("P_PWK_OUT_TXN_ID", OracleType.Number, 10).Value = IIf(String.IsNullOrEmpty(pwk_out_txn_id), DBNull.Value, pwk_out_txn_id)
            Query = cmd.ExecuteScalar()
            lPwkAtt = Query

            'Call Oracle Store Procedure to retrieve attachments

            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            'Set the INPUT and OUTPUT Parameters
            cmd.Parameters.Add("P_ATT_ID", OracleType.Number, 10).Value = lPwkAtt
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)

            cmd.ExecuteNonQuery()
            l_fileName = Report_file_name.Value.ToString().Trim()
        Catch ex As Exception
            Throw ex
        Finally
            cmd.Dispose()
            'Close database connections
            con.Close()
        End Try

        Return l_fileName
    End Function

End Class
