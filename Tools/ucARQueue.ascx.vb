'=====================================================================================
'' Purpose : AR Queue

''   Who                    When                    What  
'' ----------              -----------             -------
'' Jeyashree                31-Dec-2015             Initial
''
'' Jeyashree                04-Jan-2016             Rowselect while clicking hcfa form.
''                                                  Done changes for downloading Receipt. 
''                                                  Separating claim option is done.
''
'' Jeyashree                06-Jan-2016             While closing refreshing AR Queue
''                                                  Fixed issue with response
'' 
'' Jeyashree                08-Jan-2016             Included Allocation description in posting details query
''                                                  Taken allocation code from subquery
''                                                  
'' Jeyashree                12-Jan-2016             Added HCFA in Preview and save option
''
'' Jeyashree                18-Jan-2016             Assigned value for tax#
''
'' Jeyashree                20-Jan-2016             Added parameter for report
''                                                  Fixed issues with insurance id card, allocation detail changes
''                                                  Hided grp id  label
''
'' Jeyashree                21-Jan-2016             Changed getinfo query
''
'' Jeyashree                26-Jan-2016             Changed condition to get report window and added clinical notes
'' Kavikumar                28-Jan-2016             Add New report Med_rec_Attestation and Hide Accident document
''
'' Jeyashree                29-Jan-2016             Added payer control num, corected flag, corrected notes
''
'' Jeyashree                05-Feb-2016             Fixed alignment and wrap issue of claim notes in claim history 
''
'' Jeyashree                12-Feb-2016             Included no claim report, dx code, cpt description, pre auth info
''
'' Jeyashree                16-Feb-2016             Alignment changes and remove sorting  
''                                                  Changed order by
''
'' Jeyashree                17-Feb-2016             Fixed issue while saving payer control number and notes of claims
''
'' Jeyashree                26-Feb-2016             Changed query and alignments.
''
'' Jeyashree                03-Mar-2016             Changed claim# column in Edi histories
''
'' Kavikumar                08-Mar-2016             Make Allocation Window and PreAuth Window Movable
''
'' Jeyashree                08-Mar-2016             Fixed alignment issue while scrolling
''
'' Jeyashree                11-Mar-2016             NPI and TIN change
''
'' Jeyashree                23-Mar-2016             Changes done for Report and Billing
''
'' Jeyashree                30-Mar-2016             Corrected spelling for carrier website
''
'' Jeyashree                01-Apr-2016             Allowed provison to empty coversheet textbox for no authorization.
''
'' Jeyashree                13-Apr-2016             Changed Student Medical Record Report 
''
'' Kavi                     22-Apr-2016             Removed clinical notes
''
'' Kavikumar                12-May-2016             Fixed production issue for allocation.  
''
'' Jeyashree                11-May-2016             To add related AR and assign to user
''
'' Jeyashree                20-May-2016             To add IVR functionality
''                                                  To fix IVR issue
''
'' Jeyashree                23-May-2016             Done changes for IVR
''
'' Jeyashree                24-May-2016             Included Rate for IVR
''                                                  Fixed issue in IE
'' 
'' Jeyashree                27-May-2016             Added BCBS option and Stop button
''
'' Jeyashree                27-May-2016             Added option for UTAB to add attachment
''                                                  Added new coversheet and report changes
''                                                  Changed DOS option to IVR
''
'' Jeyashree                01-Jun-2016             Replaced . with .; in IVR
''                                                  Mandated coversheet for all need action
''
'' Jeyashree                06-Jun-2016             Added alert if the txn closed
''
'' Jeyashree                09-Jun-2016             Added helping words
''
'' Jeyashree               13-Jun-2016              Added IVR for AR Claims 
''
'' Sridevi                  19-AUG-2016             Added 38 - SERVICES NOT PROVIDED OR AUTHORIZED reason 
''
'' Saranya. A               19-Aug-2016             New State Appeal implemented
'' prem                     12-sep-2016             Flag add recong by carrier only asp.side
''
'' Saranya. A               11-Nov-2016             Use GetServerCurrentDate function for Retriving CurrentDate 
''
'' Sridevi K R              14-Nov-2016             Added replace function for fields sending to the report
''
'' Sridevi K R              16-Nov-2016             Removed replace function for carrier name and address Parameteres and changed StuChartCover.trdx Report
''
'' Prem                     17-Nov-2016             Added P_USER_ENTERED_VALUES
''
'' Shankari                 17-Nov-2016             To add the Concussion Evaluation in ADS Medical reports.
''
'' Sridevi K R              09-Dec-2016             Add new fonts for report change
''
'' Sridevi K R              05-Jan-2017             To Fix Report with empty coversheet values 
''
'' Sridevi K R              05-Jan-2017             Change to Client Attachments
''
'' Sridevi K R              01-Feb-2017             Add coversheets for Second level Appeal, Removed all comment codes only
''
'' Dhamu                    24-Feb-2017             Specified voice Google US English Male for Sepach
''
'' Sridevi K R              13-Mar-2017             change reason code spelling issue
''
'' Sridevi K R              24-Mar-2017             Added P_FAX parameter to fix Paging problem
''
'' Sridevi K R              11-Sep-2017             Added Replace functionality for Special characters
''
'' Balkis                   09-Oct-2017             Added 'Custom Messages' as one of the item in rcbCvrSheet radcombobox.
''
'' Kavitha M H              25-Oct-2017             Added AutoSave Options For Notes,PayerControl 
''
'' Krishnamoorthy           27-Oct-2017             Added New Parameters-P_EDI_CLM_BAT_ID,P_EDI_CLM_HDR_ID In Ar_stu_chart.trdx
''                                                  Delete Existing Parameters-P_STU_ID,P_INJ_FROM,P_INJ_TO,P_SHOW_STU_CHART In Ar_stu_chart.trdx
''
'' Malathy                  16-Nov-2017             Revert the AutoSave Options For Notes,PayerControl
''
'' Sridevi K R              01-08-2018              Changed report book  concept and called 1 report only
''
'' Suganya R                27-Mar-2020             Change the datatype of oracleparameter from 'varchar' into 'char' for OracleMigration
'' ---------------------------------------------------------------------------------------------------------

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports Telerik.Web.UI.GridExcelBuilder
Imports System.Collections.Generic
Imports System.IO
Imports System.Configuration

Partial Class Tools_ucARQueue
    Inherits System.Web.UI.UserControl
    Dim l_connStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim sdr As OracleDataReader
    Dim errmsg, faxErrMsg, FaxResult, NewTxnId As OracleParameter
    Dim report As New wsBackStage
    Dim dtEdiInfo, datastuinfo As New Data.DataTable
    Dim Report_file_name As New OracleParameter
    Dim Attachcon As New OracleConnection
    Dim daa, dadtl As New OracleDataAdapter
    Dim dset, dsdtl As New DataSet
    Dim strFilePath As String
    Dim UserEnteredValue As String
    Dim RptFontName As String


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsAction.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsResponse.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsCurrTxnClaims.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsStuOpenARTxns.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsRecipientState.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        rtbBenefitPh.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rtbStatusPh.ClientID, ""))

        rtbCarName.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rtbAttention.ClientID, ""))
        rtbAttention.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rtbAddress1.ClientID, rtbCarName.ClientID))
        rtbAddress1.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rtbAddr2.ClientID, rtbAttention.ClientID))
        rtbAddr2.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rtbCity.ClientID, rtbAddress1.ClientID))
        rtbCity.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rtbState.ClientID, rtbAddr2.ClientID))
        rtbState.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rtbCarrZip.ClientID, rtbCity.ClientID))
        rtbCarrZip.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rbMailClose.ClientID, rtbState.ClientID))
        rbMailClose.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", "", rtbCarrZip.ClientID))

        rtbCommonNotes.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rbCommonNotesClose.ClientID, ""))
        rbCommonNotesClose.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", "", rtbCommonNotes.ClientID))

        rtbRwCoverSheetNotes.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rbCoversheetNoteClose.ClientID, ""))
        rbCoversheetNoteClose.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", "", rtbRwCoverSheetNotes.ClientID))
        rwARHistory.VisibleOnPageLoad = False
        rwReceiptHistory.VisibleOnPageLoad = False
        strFilePath = Session("blob_dir")

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
    End Sub

    Protected Sub rgClaimDetail_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgClaimDetail.ItemCommand
        If e.CommandName = "Preview" Then
            Dim clmDetails As String() = TryCast(TryCast(e.CommandSource, ImageButton).NamingContainer.FindControl("hfEdiClmBatHdrID"), HiddenField).Value.Split("-")
            Dim reportName As String = "hcfa_claim_paper"
            Dim paramList As String = "+P_PREVIEW_ONLY=Y+P_EDI_CLM_BAT_ID=" + clmDetails(1) + "+P_EDI_CLM_HDR_ID=" + clmDetails(0)
            report.RunReport(reportName, "PDF", paramList)
        End If
    End Sub

    Protected Sub rgClaimDetail_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgClaimDetail.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim item As GridDataItem = DirectCast(e.Item, GridDataItem)
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("background-color", "Transparent")
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("border-width", "0px")

            ''Added new image button while select image the row to be selected
            Dim imgBtnAttach As ImageButton = DirectCast(e.Item.FindControl("imgbtnAttach"), ImageButton)
            imgBtnAttach.OnClientClick = String.Format("return imgbtnAttach_OnClientClick(this,'{0}');", e.Item.ItemIndex)

            Dim rtbclmNotes As RadTextBox = DirectCast(e.Item.FindControl("rtbclmNotes"), RadTextBox)
            rtbclmNotes.Attributes.Add("OnClick", String.Format("javascript: return rtbclmNotes_OnClick(this, '{0}');", e.Item.ItemIndex))

            Dim rtbclmPayCtrlNo As RadTextBox = DirectCast(e.Item.FindControl("rtbclmPayCtrlNo"), RadTextBox)
            rtbclmPayCtrlNo.Attributes.Add("OnClick", String.Format("javascript: return rtbclmPayCtrlNo_OnClick(this, '{0}');", e.Item.ItemIndex))

            Dim imgARHistory As ImageButton = DirectCast(e.Item.FindControl("imgARHistory"), ImageButton)
            imgARHistory.OnClientClick = String.Format("return imgARHistory_OnClientClick(this,'{0}');", e.Item.ItemIndex)

            Dim imgEDIHistory As ImageButton = DirectCast(e.Item.FindControl("imgEDIHistory"), ImageButton)
            imgEDIHistory.OnClientClick = String.Format("return imgEDIHistory_OnClientClick(this,'{0}');", e.Item.ItemIndex)

            Dim imgReceiptHist As ImageButton = DirectCast(e.Item.FindControl("imgReceiptHist"), ImageButton)
            imgReceiptHist.OnClientClick = String.Format("return imgReceiptHist_OnClientClick(this,'{0}');", e.Item.ItemIndex)

            If rgClaimDetail.MasterTableView.DataKeyValues(e.Item.ItemIndex)("EdiClmCnt").ToString = "0" Then
                imgBtnAttach.Style.Add("display", "none")
            End If

            Dim rwClmNotes As RadWindow = DirectCast(e.Item.FindControl("rwClmNotes"), RadWindow)
            Dim rtbRwClmNotes As RadTextBox = DirectCast(rwClmNotes.Controls(0).FindControl("rtbRwClmNotes"), RadTextBox)
            Dim rbClmNotesClose As RadButton = DirectCast(rwClmNotes.Controls(0).FindControl("rbClmNotesClose"), RadButton)

            rtbRwClmNotes.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rbClmNotesClose.ClientID, ""))
            rbClmNotesClose.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", "", rtbRwClmNotes.ClientID))

            If hfOwner.Value <> Session("Username") Then
                rtbclmNotes.Enabled = False
                rtbclmPayCtrlNo.Enabled = False
            End If

        End If

        If TypeOf e.Item Is GridNestedViewItem Then
            DirectCast(e.Item.FindControl("rgClaimLineDetails"), RadGrid).DataSource = String.Empty
            DirectCast(e.Item.FindControl("rgClaimLineDetails"), RadGrid).Rebind()
        End If
    End Sub

    Protected Sub lnkAttachDoc_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles lnkAttachDoc.Click
        ViewAttachments(lblInsIDFront.Text)
    End Sub

    Protected Sub lnkAttachDoc_2_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles lnkAttachDoc_2.Click
        ViewAttachments(lblInsIDBack.Text)
    End Sub

    ' To view attachment when click View link button
    Function ViewAttachments(ByVal att_id As String) As String
        Dim _FileName As String
        Dim Report_file_name As New OracleParameter
        Dim strFilePath = Session("blob_dir")
        Try
            con = New OracleConnection(l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db")))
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
    End Function

    Public Function SavePCN(ByVal updatenotes As String) As String
        Dim l_ediXmlvalue As String = ""
        Dim p_Edited_q_clm_xml As String = ""
        Dim l_UpdateErrMsg As String = ""
        Dim retMsg As String = "SUCCESS"
        Dim errMsg As OracleParameter

        Try
            con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            con.Open()

            For Each item As GridDataItem In rgClaimDetail.Items
                ''Saving PCN
                Dim PayerCtrlNum As String = TryCast(rgClaimDetail.MasterTableView.Items(item.ItemIndex)("PayerCtrlNumber").FindControl("rtbclmPayCtrlNo"), RadTextBox).Text.Trim
                Dim UpdatePayCtrlNum As String

                UpdatePayCtrlNum = " BEGIN " & _
                                        " UPDATE amd_claim_hdrs SET clm_payer_ctrl_num = :P_PAYER_CTL_NUM WHERE amd_clm_hdr_id = :P_AMD_CLM_HDR_ID AND ((NVL(clm_payer_ctrl_num,'~') <>  :P_PAYER_CTL_NUM) OR clm_payer_ctrl_num IS NOT NULL); " & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                        " :P_MESSAGE := SQLERRM; " & _
                                    " END; "
                'End If
                cmd = New OracleCommand(UpdatePayCtrlNum, con)
                cmd.CommandType = CommandType.Text

                cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number).Value = item.GetDataKeyValue("claimNo").ToString
                If PayerCtrlNum = "" Then
                    cmd.Parameters.Add("P_PAYER_CTL_NUM", OracleType.VarChar, 40).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_PAYER_CTL_NUM", OracleType.VarChar, 40).Value = PayerCtrlNum
                End If
                cmd.Parameters.Add("P_PAYER_CTL_NUM", OracleType.VarChar, 400).Value = PayerCtrlNum
                errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                errMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(errMsg)
                cmd.ExecuteNonQuery()
                errMsg.Value = errMsg.Value.ToString().Trim()
                '' Saving Notes
                If updatenotes = "Y" Then
                    Dim ThisClaimNotes As String = TryCast(rgClaimDetail.MasterTableView.Items(item.ItemIndex)("ThisClaimNotes").FindControl("rtbclmNotes"), RadTextBox).Text.Trim
                    Dim UpdateThisClaimmNotes As String
                    UpdateThisClaimmNotes = " BEGIN " & _
                                                " UPDATE pm_ar_queue_claims SET this_claim_notes = :P_THIS_CLAIM_NOTE WHERE amd_clm_hdr_id = :P_AMD_CLM_HDR_ID AND pm_ar_queue_txn_id = :P_PM_AR_QUEUE_TXN_ID AND resolved_org_usr_id IS NULL; " & _
                                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                            " EXCEPTION " & _
                                                " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := SQLERRM; " & _
                                            " END; "
                    cmd = New OracleCommand(UpdateThisClaimmNotes, con)
                    cmd.CommandType = CommandType.Text
                    cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number).Value = item.GetDataKeyValue("claimNo").ToString
                    cmd.Parameters.Add("P_PM_AR_QUEUE_TXN_ID", OracleType.Number).Value = hfTxnID.Value
                    cmd.Parameters.Add("P_THIS_CLAIM_NOTE", OracleType.VarChar, 4000).Value = ThisClaimNotes
                    errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                    errMsg.Direction = ParameterDirection.Output
                    cmd.Parameters.Add(errMsg)
                    cmd.ExecuteNonQuery()
                    errMsg.Value = errMsg.Value.ToString().Trim()
                End If
            Next
            cmd.Dispose()
            con.Close()


        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            retMsg = ex.Message
        Finally
            cmd.Dispose()
            con.Close()

        End Try
        Return retMsg
    End Function

    Public Function GenerateReport(ByVal IsSaveFile As Boolean) As String
        Dim fileName As String = "AR_CoverSheet.pdf"

        'Dim rbMedRecord As New Telerik.Reporting.ReportBook()
        Dim l_reportSource As New Telerik.Reporting.UriReportSource()
        Dim medReport As New Telerik.Reporting.Report
        'Dim chartReport As New Telerik.Reporting.Report
        'Dim AttestReport As New Telerik.Reporting.Report
        'Dim stuReport As New Telerik.Reporting.Report
        'Dim evalReport As New Telerik.Reporting.Report
        Dim carAddress As String = ""
        'Dim l_UpdateErrMsg As String = ""
        con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim strFilePath As String = ""
        Try
            Dim logo_sql As String = "SELECT att_id FROM attachments a " & _
                                           " JOIN attachment_types at ON ( a.att_typ_id = at.att_typ_id " & _
                                           " AND at.att_typ_code = 'LGSMALL') WHERE a.grp_id = (SELECT s.grp_id FROM students s WHERE s.stu_id = " & hfStudid.Value & _
                                           ")"
            con.Open()
            Dim logo_cmd As OracleCommand = New OracleCommand(logo_sql, con)
            Dim reader As OracleDataReader = logo_cmd.ExecuteReader()
            ' logo_cmd.Dispose()



            If reader.HasRows Then
                reader.Read()
                Try
                    cmd = New OracleCommand("att_pkg.export_attachment", con)
                    cmd.CommandType = Data.CommandType.StoredProcedure
                    cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = reader("att_id").ToString
                    Dim logo_filename As OracleParameter = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
                    logo_filename.Direction = Data.ParameterDirection.Output
                    cmd.Parameters.Add(logo_filename)
                    cmd.ExecuteNonQuery()
                    logo_filename.Value = logo_filename.Value.ToString().Trim()
                    cmd.Dispose()
                    con.Close()
                    strFilePath = Session("blob_dir") & logo_filename.Value
                Catch ex As Exception
                    strFilePath = ""
                Finally
                    cmd.Dispose()
                    con.Close()
                    reader.Dispose()

                End Try

            End If
        Catch ex As Exception
        Finally
            cmd.Dispose()
            con.Close()
        End Try


        If rcbOutBoundType.SelectedValue = "MAIL" Or hfRecipient.Value = "STATE" Then
            carAddress = String.Format("{0}{1}{2}{3}{4}{5}{6}", rtbCarName.Text, If(rtbAttention.Text = "", "", "<br/>" & rtbAttention.Text), If(rtbAddress1.Text = "", "", "<br/>" & rtbAddress1.Text), If(rtbAddr2.Text = "", "", "<br/>" & rtbAddr2.Text), If(rtbCity.Text = "", "", "<br/>" & rtbCity.Text), If(rtbState.Text = "", "", ", " & rtbState.Text), If(rtbCarrZip.Text = "", "", " " & rtbCarrZip.Text))
        Else
            carAddress = String.Format("{0}{1}{2}", rtbCarName.Text, If(rtbFaxAttention.Text = "", "", "<br/>" & rtbFaxAttention.Text), If(rtbFax.Text = "", "", "<br/>" & "Fax : " & rtbFax.Text))
        End If

        l_reportSource.Uri = Server.MapPath("~/Reports/StuChartCover.trdx")
        medReport = DeserializeReport(l_reportSource)

        'Get Oracle Sequence 
        Try
            If con.State = ConnectionState.Closed Then
                con.Open()
            End If
            cmd = New OracleCommand("SELECT cla_ar_rep_seq.NEXTVAL FROM DUAL", con)
            Dim RandomNumb As String = cmd.ExecuteScalar
            RandomNumb = RandomNumb Mod 7

            If RandomNumb = "1" Then
                RptFontName = "Courier New"
            ElseIf RandomNumb = "2" Then
                RptFontName = "Calibri Light"
            ElseIf RandomNumb = "3" Then
                RptFontName = "Arial"
            ElseIf RandomNumb = "4" Then
                RptFontName = "Times New Roman"
            ElseIf RandomNumb = "5" Then
                RptFontName = "Tahoma"
            ElseIf RandomNumb = "6" Then
                RptFontName = "Arial Narrow"
            Else
                RptFontName = "Franklin Gothic Medium"
            End If
        Catch ex As Exception
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        If RptFontName <> "" Then
            '' Find TblNoclaim
            Dim tblNoClaim As Telerik.Reporting.Table = TryCast(medReport.Items.Find("TblNoClaim", True)(0), Telerik.Reporting.Table)
            Dim txtHdr As Telerik.Reporting.TextBox = TryCast(tblNoClaim.Items.Find("txtHdr", True)(0), Telerik.Reporting.TextBox)
            Dim txtDateHdr As Telerik.Reporting.TextBox = TryCast(tblNoClaim.Items.Find("txtDateHdr", True)(0), Telerik.Reporting.TextBox)
            Dim txtDate As Telerik.Reporting.TextBox = TryCast(tblNoClaim.Items.Find("txtDate", True)(0), Telerik.Reporting.TextBox)
            Dim txtSubHdr As Telerik.Reporting.TextBox = TryCast(tblNoClaim.Items.Find("txtSubHdr", True)(0), Telerik.Reporting.TextBox)
            Dim txtSub As Telerik.Reporting.TextBox = TryCast(tblNoClaim.Items.Find("txtSub", True)(0), Telerik.Reporting.TextBox)
            Dim htmlTxtcont As Telerik.Reporting.HtmlTextBox = TryCast(tblNoClaim.Items.Find("htmlTxtcont", True)(0), Telerik.Reporting.HtmlTextBox)
            Dim htmlTxtMsg As Telerik.Reporting.HtmlTextBox = TryCast(tblNoClaim.Items.Find("htmlTxtMsg", True)(0), Telerik.Reporting.HtmlTextBox)
            txtHdr.Style.Font.Name = RptFontName
            txtDateHdr.Style.Font.Name = RptFontName
            txtDate.Style.Font.Name = RptFontName
            txtSubHdr.Style.Font.Name = RptFontName
            txtSub.Style.Font.Name = RptFontName
            htmlTxtcont.Style.Font.Name = RptFontName
            htmlTxtMsg.Style.Font.Name = RptFontName

            '' Find Coversheet
            Dim CoverShtTitle As Telerik.Reporting.TextBox = TryCast(medReport.Items.Find("CoverSheet", True)(0), Telerik.Reporting.TextBox)
            CoverShtTitle.Style.Font.Name = RptFontName

            '' Find tbl_addrs
            Dim tbl_addrs As Telerik.Reporting.Table = TryCast(medReport.Items.Find("tbl_addrs", True)(0), Telerik.Reporting.Table)
            Dim txtCarrAddrs As Telerik.Reporting.HtmlTextBox = TryCast(tbl_addrs.Items.Find("htmlTxtCarDtls", True)(0), Telerik.Reporting.HtmlTextBox)
            Dim txtGrpName As Telerik.Reporting.HtmlTextBox = TryCast(tbl_addrs.Items.Find("htmlTxtGrpName", True)(0), Telerik.Reporting.HtmlTextBox)
            Dim txtPtName As Telerik.Reporting.HtmlTextBox = TryCast(tbl_addrs.Items.Find("htmlTxtPTName", True)(0), Telerik.Reporting.HtmlTextBox)
            Dim txtID As Telerik.Reporting.HtmlTextBox = TryCast(tbl_addrs.Items.Find("htmlTxtID", True)(0), Telerik.Reporting.HtmlTextBox)
            Dim txtDOB As Telerik.Reporting.HtmlTextBox = TryCast(tbl_addrs.Items.Find("htmlTxtDOB", True)(0), Telerik.Reporting.HtmlTextBox)
            txtCarrAddrs.Style.Font.Name = RptFontName
            txtGrpName.Style.Font.Name = RptFontName
            txtPtName.Style.Font.Name = RptFontName
            txtID.Style.Font.Name = RptFontName
            txtDOB.Style.Font.Name = RptFontName

            '' Find tbl_claim
            Dim tbl_claim As Telerik.Reporting.Table = TryCast(medReport.Items.Find("tbl_claim", True)(0), Telerik.Reporting.Table)
            Dim txtPatAccNo As Telerik.Reporting.TextBox = TryCast(tbl_claim.Items.Find("txtPatAccNoHdr", True)(0), Telerik.Reporting.TextBox)
            Dim txtPayerCtrlNo As Telerik.Reporting.TextBox = TryCast(tbl_claim.Items.Find("txtPayerCtrlHdr", True)(0), Telerik.Reporting.TextBox)
            Dim txtDOS As Telerik.Reporting.TextBox = TryCast(tbl_claim.Items.Find("txtDOSHdr", True)(0), Telerik.Reporting.TextBox)
            Dim txtBillAmt As Telerik.Reporting.TextBox = TryCast(tbl_claim.Items.Find("txtBillAmtHdr", True)(0), Telerik.Reporting.TextBox)
            Dim txtSubDate As Telerik.Reporting.TextBox = TryCast(tbl_claim.Items.Find("txtSubDateHdr", True)(0), Telerik.Reporting.TextBox)
            Dim txtNPI As Telerik.Reporting.TextBox = TryCast(tbl_claim.Items.Find("txtNPIHdr", True)(0), Telerik.Reporting.TextBox)
            Dim txtTIN As Telerik.Reporting.TextBox = TryCast(tbl_claim.Items.Find("txtTINHdr", True)(0), Telerik.Reporting.TextBox)
            Dim txtFldPatAccNo As Telerik.Reporting.TextBox = TryCast(tbl_claim.Items.Find("txtPatAccNo", True)(0), Telerik.Reporting.TextBox)
            Dim txtFldPayerCtrlNo As Telerik.Reporting.TextBox = TryCast(tbl_claim.Items.Find("txtPayerCtrl", True)(0), Telerik.Reporting.TextBox)
            Dim txtFldDOS As Telerik.Reporting.TextBox = TryCast(tbl_claim.Items.Find("txtDOS", True)(0), Telerik.Reporting.TextBox)
            Dim txtFldBillAmt As Telerik.Reporting.TextBox = TryCast(tbl_claim.Items.Find("txtBillAmt", True)(0), Telerik.Reporting.TextBox)
            Dim txtFldSubDate As Telerik.Reporting.TextBox = TryCast(tbl_claim.Items.Find("txtSubDate", True)(0), Telerik.Reporting.TextBox)
            Dim txtFldNPI As Telerik.Reporting.TextBox = TryCast(tbl_claim.Items.Find("txtNPI", True)(0), Telerik.Reporting.TextBox)
            Dim txtFldTIN As Telerik.Reporting.TextBox = TryCast(tbl_claim.Items.Find("txtTIN", True)(0), Telerik.Reporting.TextBox)
            txtPatAccNo.Style.Font.Name = RptFontName
            txtPayerCtrlNo.Style.Font.Name = RptFontName
            txtDOS.Style.Font.Name = RptFontName
            txtBillAmt.Style.Font.Name = RptFontName
            txtSubDate.Style.Font.Name = RptFontName
            txtNPI.Style.Font.Name = RptFontName
            txtTIN.Style.Font.Name = RptFontName
            txtFldPatAccNo.Style.Font.Name = RptFontName
            txtFldPayerCtrlNo.Style.Font.Name = RptFontName
            txtFldDOS.Style.Font.Name = RptFontName
            txtFldBillAmt.Style.Font.Name = RptFontName
            txtFldSubDate.Style.Font.Name = RptFontName
            txtFldNPI.Style.Font.Name = RptFontName
            txtFldTIN.Style.Font.Name = RptFontName

            '' find contents
            Dim htbnoauth As Telerik.Reporting.HtmlTextBox = TryCast(medReport.Items.Find("htbnoauth", True)(0), Telerik.Reporting.HtmlTextBox)
            Dim tbtime As Telerik.Reporting.TextBox = TryCast(medReport.Items.Find("tbtime", True)(0), Telerik.Reporting.TextBox)
            Dim htbflAppeal As Telerik.Reporting.HtmlTextBox = TryCast(medReport.Items.Find("htbflAppeal", True)(0), Telerik.Reporting.HtmlTextBox)
            Dim htbMaxBen As Telerik.Reporting.HtmlTextBox = TryCast(medReport.Items.Find("htbMaxBen", True)(0), Telerik.Reporting.HtmlTextBox)
            Dim htbNonCovered As Telerik.Reporting.HtmlTextBox = TryCast(medReport.Items.Find("htbNonCovered", True)(0), Telerik.Reporting.HtmlTextBox)
            Dim tbtimesub As Telerik.Reporting.TextBox = TryCast(medReport.Items.Find("tbtimesub", True)(0), Telerik.Reporting.TextBox)
            Dim tbW9 As Telerik.Reporting.TextBox = TryCast(medReport.Items.Find("tbW9", True)(0), Telerik.Reporting.TextBox)
            Dim tblStateAppeal As Telerik.Reporting.Table = TryCast(medReport.Items.Find("tblStateAppeal", True)(0), Telerik.Reporting.Table)
            Dim htbStateContent As Telerik.Reporting.HtmlTextBox = TryCast(tblStateAppeal.Items.Find("htbStateContent", True)(0), Telerik.Reporting.HtmlTextBox)
            Dim htmlTxtCont1 As Telerik.Reporting.HtmlTextBox = TryCast(tblStateAppeal.Items.Find("htmlTxtCont1", True)(0), Telerik.Reporting.HtmlTextBox)
            Dim htmlTxtCont2 As Telerik.Reporting.HtmlTextBox = TryCast(tblStateAppeal.Items.Find("htmlTxtCont2", True)(0), Telerik.Reporting.HtmlTextBox)
            Dim htmlTxtCont3 As Telerik.Reporting.HtmlTextBox = TryCast(tblStateAppeal.Items.Find("htmlTxtCont3", True)(0), Telerik.Reporting.HtmlTextBox)
            htbnoauth.Style.Font.Name = RptFontName
            tbtime.Style.Font.Name = RptFontName
            htbflAppeal.Style.Font.Name = RptFontName
            htbMaxBen.Style.Font.Name = RptFontName
            txtSubDate.Style.Font.Name = RptFontName
            htbNonCovered.Style.Font.Name = RptFontName
            tbtimesub.Style.Font.Name = RptFontName
            tbW9.Style.Font.Name = RptFontName
            htbStateContent.Style.Font.Name = RptFontName
            htmlTxtCont1.Style.Font.Name = RptFontName
            htmlTxtCont2.Style.Font.Name = RptFontName
            htmlTxtCont3.Style.Font.Name = RptFontName

            '' Find thanks and Please forward items
            Dim txtPlsFwd As Telerik.Reporting.TextBox = TryCast(medReport.Items.Find("txtPlsFwd", True)(0), Telerik.Reporting.TextBox)
            Dim tblpseudo As Telerik.Reporting.Table = TryCast(medReport.Items.Find("tblpseudo", True)(0), Telerik.Reporting.Table)
            Dim txtTanku As Telerik.Reporting.TextBox = TryCast(tblpseudo.Items.Find("txtTanku", True)(0), Telerik.Reporting.TextBox)
            Dim txtPseudoName As Telerik.Reporting.TextBox = TryCast(tblpseudo.Items.Find("txtPseudoName", True)(0), Telerik.Reporting.TextBox)
            txtPlsFwd.Style.Font.Name = RptFontName
            txtTanku.Style.Font.Name = RptFontName
            txtPseudoName.Style.Font.Name = RptFontName

            ''Find Referral Table contents

            Dim tblReferral As Telerik.Reporting.Table = TryCast(medReport.Items.Find("tblReferral", True)(0), Telerik.Reporting.Table)
            Dim txtGroupName As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("txtGroupName", True)(0), Telerik.Reporting.TextBox)
            Dim txtHcName As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("txtHcName", True)(0), Telerik.Reporting.TextBox)
            Dim txtRefReq As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("txtRefReq", True)(0), Telerik.Reporting.TextBox)
            Dim textBox23 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox23", True)(0), Telerik.Reporting.TextBox)
            Dim textBox63 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox63", True)(0), Telerik.Reporting.TextBox)
            Dim textBox64 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox64", True)(0), Telerik.Reporting.TextBox)
            Dim textBox65 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox65", True)(0), Telerik.Reporting.TextBox)
            Dim textBox66 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox66", True)(0), Telerik.Reporting.TextBox)
            Dim textBox31 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox31", True)(0), Telerik.Reporting.TextBox)
            Dim textBox28 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox28", True)(0), Telerik.Reporting.TextBox)
            Dim textBox25 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox25", True)(0), Telerik.Reporting.TextBox)
            Dim textBox34 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox34", True)(0), Telerik.Reporting.TextBox)
            Dim textBox39 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox39", True)(0), Telerik.Reporting.TextBox)
            Dim textBox3 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox3", True)(0), Telerik.Reporting.TextBox)
            Dim txtGrpName1 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("txtGrpName1", True)(0), Telerik.Reporting.TextBox)
            Dim txtHCName1 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("txtHCName1", True)(0), Telerik.Reporting.TextBox)
            Dim txtRefreq1 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("txtRefreq1", True)(0), Telerik.Reporting.TextBox)
            Dim textBox26 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox26", True)(0), Telerik.Reporting.TextBox)
            Dim textBox42 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox42", True)(0), Telerik.Reporting.TextBox)
            Dim textBox52 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox52", True)(0), Telerik.Reporting.TextBox)
            Dim textBox61 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox61", True)(0), Telerik.Reporting.TextBox)
            Dim textBox8 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox8", True)(0), Telerik.Reporting.TextBox)
            Dim textBox43 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox43", True)(0), Telerik.Reporting.TextBox)
            Dim textBox48 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox48", True)(0), Telerik.Reporting.TextBox)
            Dim textBox49 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox49", True)(0), Telerik.Reporting.TextBox)
            Dim textBox51 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox51", True)(0), Telerik.Reporting.TextBox)
            Dim textBox53 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox53", True)(0), Telerik.Reporting.TextBox)
            Dim textBox55 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox55", True)(0), Telerik.Reporting.TextBox)
            Dim textBox56 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox56", True)(0), Telerik.Reporting.TextBox)
            Dim textBox57 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox57", True)(0), Telerik.Reporting.TextBox)
            Dim table3 As Telerik.Reporting.Table = TryCast(tblReferral.Items.Find("table3", True)(0), Telerik.Reporting.Table)
            Dim textBox41 As Telerik.Reporting.TextBox = TryCast(table3.Items.Find("textBox41", True)(0), Telerik.Reporting.TextBox)
            Dim table1 As Telerik.Reporting.Table = TryCast(tblReferral.Items.Find("table1", True)(0), Telerik.Reporting.Table)
            Dim textBox36 As Telerik.Reporting.TextBox = TryCast(table1.Items.Find("textBox36", True)(0), Telerik.Reporting.TextBox)
            Dim textBox27 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox27", True)(0), Telerik.Reporting.TextBox)
            Dim textBox68 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox68", True)(0), Telerik.Reporting.TextBox)
            Dim textBox60 As Telerik.Reporting.TextBox = TryCast(tblReferral.Items.Find("textBox60", True)(0), Telerik.Reporting.TextBox)
            txtGroupName.Style.Font.Name = RptFontName
            txtHcName.Style.Font.Name = RptFontName
            txtRefReq.Style.Font.Name = RptFontName
            textBox23.Style.Font.Name = RptFontName
            textBox63.Style.Font.Name = RptFontName
            textBox64.Style.Font.Name = RptFontName
            textBox65.Style.Font.Name = RptFontName
            textBox66.Style.Font.Name = RptFontName
            textBox31.Style.Font.Name = RptFontName
            textBox28.Style.Font.Name = RptFontName
            textBox25.Style.Font.Name = RptFontName
            textBox34.Style.Font.Name = RptFontName
            textBox39.Style.Font.Name = RptFontName
            textBox3.Style.Font.Name = RptFontName
            txtGrpName1.Style.Font.Name = RptFontName
            txtHCName1.Style.Font.Name = RptFontName
            txtRefreq1.Style.Font.Name = RptFontName
            textBox26.Style.Font.Name = RptFontName
            textBox42.Style.Font.Name = RptFontName
            textBox52.Style.Font.Name = RptFontName
            textBox61.Style.Font.Name = RptFontName
            textBox8.Style.Font.Name = RptFontName
            textBox43.Style.Font.Name = RptFontName
            textBox48.Style.Font.Name = RptFontName
            textBox49.Style.Font.Name = RptFontName
            textBox51.Style.Font.Name = RptFontName
            textBox53.Style.Font.Name = RptFontName
            textBox55.Style.Font.Name = RptFontName
            textBox56.Style.Font.Name = RptFontName
            textBox57.Style.Font.Name = RptFontName
            textBox41.Style.Font.Name = RptFontName
            textBox36.Style.Font.Name = RptFontName
            textBox27.Style.Font.Name = RptFontName
            textBox60.Style.Font.Name = RptFontName
            textBox68.Style.Font.Name = RptFontName
            textBox60.Style.Font.Name = RptFontName
        End If
        'rbMedRecord.Reports.Add(medReport)


        medReport.ReportParameters("P_PM_AR_Q_TXN_ID").Value = hfTxnID.Value
        medReport.ReportParameters("P_GRP_IMAGE").Value = strFilePath
        medReport.ReportParameters("P_CARRIER_DETAILS").Value = carAddress.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;").Replace("&lt;br/&gt;", "<br/>")
        medReport.ReportParameters("P_CARRIER_NAME").Value = If(rtbCarName.Text = "", lblCarrierDisp.Text.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;"), rtbCarName.Text.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;"))

        If hfRecipient.Value = "PCP" Then
            medReport.ReportParameters("P_COVER_TYP_TEMP").Value = "REFERRAL"
        ElseIf hfRecipient.Value = "STATE" Then
            medReport.ReportParameters("P_COVER_TYP_TEMP").Value = rcbNewComplaintAppeal.SelectedValue
        Else
            medReport.ReportParameters("P_COVER_TYP_TEMP").Value = rcbCvrSheet.SelectedValue
        End If

        If hfRecipient.Value = "STATE" Then
            medReport.ReportParameters("P_COVERSHEET_TITLE").Value = rtbCvrSheet.Text.ToString
            medReport.ReportParameters("P_FAX").Value = "N"
        Else
            medReport.ReportParameters("P_COVERSHEET_TITLE").Value = rtbCvrSheet.Text
            medReport.ReportParameters("P_FAX").Value = If(rcbOutBoundType.SelectedValue = "FAX", "Y", "N")
        End If

        Dim savePCNRetMsg As String = ""
        If IsSaveFile Then
            savePCNRetMsg = SavePCN("Y")
        Else
            savePCNRetMsg = SavePCN("N")
        End If
        If savePCNRetMsg = "SUCCESS" Then

            If rcbCvrSheet.SelectedValue = "NO_AUTH" Or rcbCvrSheet.SelectedValue = "NO_CLAIM" Or hfRecipient.Value = "PCP" Or rcbCvrSheet.SelectedValue = "SEC_NO_AUTH" Or rcbCvrSheet.SelectedValue = "CUSTOM" Then
                medReport.ReportParameters("P_CONTENT").Value = hfTypedValue1.Value.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;")
                If hfRecipient.Value = "PCP" Then
                    medReport.ReportParameters("P_CONTENT2").Value = hfTypedValue2.Value.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;")
                Else
                    hfTypedValue2.Value = ""
                End If
            Else
                If hfRecipient.Value = "STATE" Then
                    medReport.ReportParameters("P_CONTENT").Value = rtbDenialReason.Text.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;")
                    medReport.ReportParameters("P_CONTENT2").Value = rtbCarName.Text.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;")
                Else
                    medReport.ReportParameters("P_CONTENT").Value = ""
                    medReport.ReportParameters("P_CONTENT2").Value = ""
                End If
                hfTypedValue1.Value = ""
                hfTypedValue2.Value = ""
            End If

            '' Add by Prem
            If hfRecipient.Value = "STATE" Then
                UserEnteredValue = rcbNewComplaintAppeal.SelectedValue & "|" & rtbDenialReason.Text.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;")
            Else
                UserEnteredValue = rcbCvrSheet.SelectedValue & "|" & hfTypedValue1.Value.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;") & "|" & hfTypedValue2.Value.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;")
            End If


            If hfClaimSource.Value = "ADS" Then
                If rlbMRecord.FindItemByValue("P_SHOW_STU_CHART").Checked Then
                    '' Added by sridevi on 01-08-2018
                    medReport.ReportParameters("P_SHOW_STU_CHART").Value = "Y"
                Else
                    medReport.ReportParameters("P_SHOW_STU_CHART").Value = "N"
                End If
            Else
                medReport.ReportParameters("P_SHOW_STU_CHART").Value = "N"
            End If

            'l_reportSource.Uri = Server.MapPath("~/Reports/AR_Stu_Chart.trdx")
            'chartReport = DeserializeReport(l_reportSource)
            'rbMedRecord.Reports.Add(chartReport)
            'chartReport.ReportParameters("P_PM_AR_Q_TXN_ID").Value = hfTxnID.Value
            'If hfRecipient.Value = "STATE" Then
            '    chartReport.ReportParameters("P_FAX").Value = "N"
            'Else
            '    chartReport.ReportParameters("P_FAX").Value = If(rcbOutBoundType.SelectedValue = "FAX", "Y", "N")
            'End If
            ' '' Added by Krishnamoorthy on 10-27-2017 
            'chartReport.ReportParameters("P_EDI_CLM_BAT_ID").Value = ""
            'chartReport.ReportParameters("P_EDI_CLM_HDR_ID").Value = ""

            'Dim evaluationIDs As String = EvaluationRecord()

            'If evaluationIDs <> "" Then
            '    For item As Integer = 0 To evaluationIDs.Split(", ").Length - 1
            '        Dim evalid As String = evaluationIDs.Split(", ")(item)

            '        Dim tempRow As DataRow

            '        con.Open()
            '        Dim query As String = " SELECT " & _
            '                                 " 	ieh.eval_hdr_id  " & _
            '                                 " 	, ii.inj_inc_id " & _
            '                                 " 	, ii.injury_date " & _
            '                                 " 	, ieh.evaluation_date " & _
            '                                 "  , iet.description eval_type " & _
            '                                 "  , iet.report_name" & _
            '                                 " FROM  " & _
            '                                 " 	injury_evaluation_hdrs          ieh  " & _
            '                                 " 	JOIN injury_incidents           ii  ON  (ii.inj_inc_id = ieh.inj_inc_id)  " & _
            '                                 "   JOIN injury_evaluation_types   iet ON  (iet.eval_type_id = ieh.eval_type_id )" & _
            '                                 " WHERE " & _
            '                                                "ieh.eval_hdr_id=" & evaluationIDs.Split(", ")(item)
            '        cmd = New OracleCommand(query, con)
            '        daa.SelectCommand = cmd
            '        dset.Clear()
            '        daa.Fill(dset)
            '        Dim Inj_Eval As String
            '        Inj_Eval = dset.Tables(0).Rows(0)("eval_hdr_id")

            '        l_reportSource.Uri = Server.MapPath("~/Reports/" + dset.Tables(0).Rows(0)("report_name"))
            '        evalReport = DeserializeReport(l_reportSource)
            '        If hfRecipient.Value = "STATE" Then
            '            evalReport.ReportParameters("P_FAX").Value = "N"
            '        Else
            '            evalReport.ReportParameters("P_FAX").Value = If(rcbOutBoundType.SelectedValue = "FAX", "Y", "N")
            '        End If

            '        TryCast(evalReport.Items.Find("tbHeading", True)(0), Telerik.Reporting.TextBox).Value = dset.Tables(0).Rows(0)("eval_type")
            '        TryCast(evalReport.Items.Find("tbSubHeading", True)(0), Telerik.Reporting.TextBox).Value = "Evaluation Date: " + Format(dset.Tables(0).Rows(0)("evaluation_date"), "MM-dd-yyyy") + " / Injury Date: " + Format(dset.Tables(0).Rows(0)("injury_date"), "MM-dd-yyyy")

            '        Try
            '            If con.State = ConnectionState.Closed Then
            '                con.Open()
            '            End If
            '            Dim InjEvaldetails As String = " SELECT " & _
            '                                            "eval_dtl_id " & _
            '                                            ", field_name " & _
            '                                            ", field_value " & _
            '                                            ", eval_hdr_id " & _
            '                                    " FROM " & _
            '                                            "injury_evaluation_details " & _
            '                                    " WHERE " & _
            '                                            "eval_hdr_id=" & Inj_Eval
            '            cmd = New OracleCommand(InjEvaldetails, con)
            '            dadtl.SelectCommand = cmd
            '            dsdtl.Clear()
            '            dadtl.Fill(dsdtl)

            '            For rowIndexdtl = 0 To dsdtl.Tables(0).Rows.Count - 1
            '                tempRow = dsdtl.Tables(0).Rows(rowIndexdtl)
            '                Dim ctlName As String = tempRow("field_name")
            '                If ctlName <> "" Then
            '                    If evalReport.Items.Find(ctlName, True)(0).GetType().Name = "CheckBox" Then
            '                        TryCast(evalReport.Items.Find(ctlName, True)(0), Telerik.Reporting.CheckBox).Value = tempRow("field_value")
            '                    ElseIf evalReport.Items.Find(ctlName, True)(0).GetType().Name = "Panel" Then
            '                        Dim RadioListCount As Integer
            '                        For RadioListCount = 0 To evalReport.Items.Find(ctlName, True)(0).Items.Count - 1
            '                            If evalReport.Items.Find(ctlName, True)(0).Items(RadioListCount).GetType().Name = "CheckBox" Then
            '                                If TryCast(evalReport.Items.Find(ctlName, True)(0).Items(RadioListCount), Telerik.Reporting.CheckBox).Value = tempRow("field_value").ToString Then
            '                                    TryCast(evalReport.Items.Find(ctlName, True)(0).Items(RadioListCount), Telerik.Reporting.CheckBox).Value = True
            '                                Else
            '                                    TryCast(evalReport.Items.Find(ctlName, True)(0).Items(RadioListCount), Telerik.Reporting.CheckBox).Value = False
            '                                End If
            '                            End If
            '                        Next
            '                    ElseIf evalReport.Items.Find(ctlName, True)(0).GetType().Name = "TextBox" Then
            '                        TryCast(evalReport.Items.Find(ctlName, True)(0), Telerik.Reporting.TextBox).Value = tempRow("field_value").ToString
            '                    End If
            '                End If

            '            Next

            '        Catch ex As Exception

            '        Finally
            '            dsdtl.Dispose()
            '            cmd.Dispose()
            '            con.Close()
            '        End Try
            '        rbMedRecord.Reports.Add(evalReport)
            '    Next

            'End If

            'Added by Shankari on 17-Nov-2016
            ''Concussion Evaluation Reports
            'Try
            '    con.Open()
            '    Dim ConcQuery As String = " SELECT " & _
            '                                " DISTINCT cch.con_chk_hdr_id " & _
            '                                " , cch.physical_test_date " & _
            '                                " FROM  " & _
            '                                " 	pm_ar_queue_txns		        paqt " & _
            '                                " 	JOIN pm_ar_queue_claims	        paqc	ON  ( paqc.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id ) " & _
            '                                " 	JOIN amd_claim_hdrs	            ach	    ON  ( ach.amd_clm_hdr_id = paqc.amd_clm_hdr_id ) " & _
            '                                " 	JOIN treatment_hdrs	            th	    ON  ( th.amd_clm_hdr_id = ach.amd_clm_hdr_id ) " & _
            '                                " 	JOIN injury_incidents 	        ii	    ON  ( ii.inj_inc_id = th.inj_inc_id ) " & _
            '                                " 	JOIN concussion_checklist_hdrs  cch     ON  ( cch.inj_inc_id = ii.inj_inc_id ) " & _
            '                                " WHERE " & _
            '                                " 	paqt.pm_ar_queue_txn_id = " & hfTxnID.Value & _
            '                                " 	AND paqt.resolved_org_usr_id IS NULL " & _
            '                                " 	AND cch.physical_test_date BETWEEN ii.injury_date AND ach.DOS  " & _
            '                                " ORDER BY " & _
            '                                " cch.physical_test_date "
            '    cmd = New OracleCommand(ConcQuery, con)
            '    dadtl.SelectCommand = cmd
            '    dsdtl.Clear()
            '    dadtl.Fill(dsdtl)
            '    Dim ConChkHdrID As String
            '    For rowIndex = 0 To dsdtl.Tables(0).Rows.Count - 1
            '        ConChkHdrID = dsdtl.Tables(0).Rows(rowIndex)("con_chk_hdr_id")
            '        l_reportSource.Uri = Server.MapPath("~/Reports/ConcussionEvaluation.trdx")
            '        medReport = DeserializeReport(l_reportSource)
            '        medReport.ReportParameters("P_CON_CHK_HDR_ID").Value = ConChkHdrID
            '        If hfRecipient.Value = "STATE" Then
            '            medReport.ReportParameters("P_FAX").Value = "N"
            '        Else
            '            medReport.ReportParameters("P_FAX").Value = If(rcbOutBoundType.SelectedValue = "FAX", "Y", "N")
            '        End If
            '        rbMedRecord.Reports.Add(medReport)
            '    Next
            'Catch ex As Exception

            'Finally
            '    cmd.Dispose()
            '    con.Close()
            'End Try

            'l_reportSource.Uri = Server.MapPath("~/Reports/Med_Rec_Attestation.trdx")
            'AttestReport = DeserializeReport(l_reportSource)
            'rbMedRecord.Reports.Add(AttestReport)
            'AttestReport.ReportParameters("P_PM_AR_Q_TXN_ID").Value = hfTxnID.Value
            'If hfRecipient.Value = "STATE" Then
            '    AttestReport.ReportParameters("P_FAX").Value = "N"
            'Else
            '    AttestReport.ReportParameters("P_FAX").Value = If(rcbOutBoundType.SelectedValue = "FAX", "Y", "N")
            'End If
            '    End If
            'End If

            Dim telerikReportViewer As New Telerik.ReportViewer.WebForms.ReportViewer
            telerikReportViewer.Report = medReport

            Dim nRandom As String = DateTime.Now.Year.ToString + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString + hfTxnID.Value
            fileName = String.Format("AR_CoverSheet_{0}.pdf", nRandom.ToString())
            Dim fileFormat As String = "PDF"
            Dim reportProcessor As New Telerik.Reporting.Processing.ReportProcessor()
            Dim result As Telerik.Reporting.Processing.RenderingResult = reportProcessor.RenderReport(fileFormat, telerikReportViewer.ReportSource, Nothing)

            If IsSaveFile Then
                Using fs As New FileStream(String.Format("{0}{1}", Session("blob_dir"), fileName), FileMode.Create)
                    fs.Write(result.DocumentBytes, 0, result.DocumentBytes.Length)
                End Using
            Else
                Response.Clear()
                Response.ContentType = result.MimeType
                Response.Cache.SetCacheability(HttpCacheability.Private)
                Response.Expires = -1
                Response.Buffer = True
                ' Uncomment to handle the file as attachment
                Response.AddHeader("Content-Disposition", String.Format("{0};FileName=""{1}""", "attachment", String.Format("AR_CoverSheet_{0}.pdf", nRandom.ToString())))
                Response.BinaryWrite(result.DocumentBytes)

                If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right("Invoice", 4)) = ".PDF" Then
                    Response.ContentType = "application/pdf"
                Else
                    Response.ContentType = "application/octet-stream"
                End If
                Response.End()
            End If

            Return fileName
        End If
    End Function

    Public Function EvaluationRecord() As String
        Dim l_evaluationID As String
        Dim Query As String
        Try
            con = New OracleConnection(l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            If con.State = ConnectionState.Closed Then
                con.Open()
            End If

            ' Displays Student's Information
            Query = " SELECT " & _
                        " 	LISTAGG(eval_hdr_id, ',') WITHIN GROUP ( ORDER BY evaluation_date DESC) " & _
                    " FROM " & _
                    " ( " & _
                        " SELECT DISTINCT " & _
                            " ieh.eval_hdr_id " & _
                            " , ieh.evaluation_date " & _
                        " FROM " & _
                        " 	pm_ar_queue_txns		    paqt " & _
                        " 	JOIN pm_ar_queue_claims	    paqc	ON  ( paqc.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id ) " & _
                        " 	JOIN amd_claim_hdrs	        ach	    ON  ( ach.amd_clm_hdr_id = paqc.amd_clm_hdr_id ) " & _
                        " 	JOIN treatment_hdrs	        th	    ON  ( th.amd_clm_hdr_id = ach.amd_clm_hdr_id ) " & _
                        " 	JOIN injury_incidents 	    ii	    ON  ( ii.inj_inc_id = th.inj_inc_id ) " & _
                        " 	JOIN injury_evaluation_hdrs	ieh	    ON  ( ieh.inj_inc_id = ii.inj_inc_id ) " & _
                        " WHERE " & _
                        " 	paqt.pm_ar_queue_txn_id = " & hfTxnID.Value & _
                        " 	AND paqt.resolved_org_usr_id IS NULL " & _
                        " 	AND ieh.evaluation_date BETWEEN ii.injury_date AND ach.DOS  " & _
                    " ) "

            cmd = con.CreateCommand
            cmd.CommandText = Query

            l_evaluationID = cmd.ExecuteScalar().ToString

        Catch ex As Exception

        Finally
            If con.State = ConnectionState.Open Then
                con.Close()
            End If
        End Try
        Return l_evaluationID
    End Function


    Protected Sub btnHCFA_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnHCFA.Click
        Dim query As String
        Dim l_EdiClmBatId As String = ""

        If hfEDIHCFA.Value = "" Then
            Try
                con = New OracleConnection(l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
                con.Open()
                ' Displays Student's Information
                query = " SELECT " & _
                          " ebhdr.edi_clm_hdr_id ||'|'|| ebhdr.edi_clm_bat_id EdiClmBatId " & _
                     " FROM  " & _
                          " edi_billing_claim_hdrs 		ebhdr " & _
                     " WHERE  " & _
                          " ebhdr.amd_clm_hdr_id =" & hfAMDclmhdrID.Value

                cmd = con.CreateCommand
                cmd.CommandText = query
                l_EdiClmBatId = cmd.ExecuteScalar()

            Catch ex As Exception

            Finally
                cmd.Dispose()
                con.Close()
            End Try
        Else
            l_EdiClmBatId = hfEDIHCFA.Value
        End If
        GetHcfa(l_EdiClmBatId)
    End Sub

    Protected Sub GetHcfa(ByVal EdiclmBatId As String)
        Dim Previewonly As String = ""
        Dim reportName As String = "hcfa_claim_paper"
        Dim clmDetails As String() = EdiclmBatId.ToString.Split("|")
        If rdbOriginalHCFA.Checked = True Then
            Previewonly = "I"
        Else
            Previewonly = "Y"
        End If
        Dim paramList As String = "+P_PREVIEW_ONLY=" + Previewonly + "+P_EDI_CLM_BAT_ID=" + clmDetails(1) + "+P_EDI_CLM_HDR_ID=" + clmDetails(0)
        report.RunReport(reportName, "PDF", paramList)
    End Sub

    Protected Sub rgEdiClm_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEdiClm.ItemCommand
        If e.CommandName = "Preview" Then
            Dim clmDetails As String() = TryCast(TryCast(e.CommandSource, ImageButton).NamingContainer.FindControl("hfEdiClmBatHdrID"), HiddenField).Value.Split("|")
            Dim reportName As String = "hcfa_claim_paper"
            Dim paramList As String = "+P_PREVIEW_ONLY=Y+P_EDI_CLM_BAT_ID=" + clmDetails(1) + "+P_EDI_CLM_HDR_ID=" + clmDetails(0)
            report.RunReport(reportName, "PDF", paramList)
        End If
    End Sub

    Protected Sub rgReceiptDetail_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgReceiptDetail.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            If Not e.Item.IsInEditMode Then
                Dim imgDocRec As ImageButton = DirectCast(e.Item.FindControl("imgDocRec"), ImageButton)
                imgDocRec.OnClientClick = String.Format("return lnkDocRec_OnClientClick('{0}');", e.Item.ItemIndex)
            End If
        End If
    End Sub

    Protected Sub btnViewAtt_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnViewAtt.Click
        If hfERAFlagRecIdEraId.Value.Split("|")(0) = "N" Then
            Dim pm_rec_id As Integer = hfERAFlagRecIdEraId.Value.Split("|")(1)

            Dim att_id As Integer
            Try
                con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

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
    Private Sub ViewERA(ByVal EDIERAID As String)
        Dim l_reportSource As New Telerik.Reporting.UriReportSource()
        l_reportSource.Uri = "Reports/Report_ERA.trdx"
        l_reportSource.Parameters.Add(New Telerik.Reporting.Parameter("P_EDI_ERA_ID", EDIERAID))
        Dim reportProcessor As New Telerik.Reporting.Processing.ReportProcessor
        Dim result As Telerik.Reporting.Processing.RenderingResult = reportProcessor.RenderReport("pdf", l_reportSource, Nothing)

        Response.Clear()
        Response.ContentType = result.MimeType
        Response.Cache.SetCacheability(HttpCacheability.Private)
        Response.Expires = -1
        Response.Buffer = True
        ' Uncomment to handle the file as attachment
        Response.AddHeader("Content-Disposition", String.Format("{0};FileName=""{1}""", "attachment", "ERA.pdf"))
        Response.BinaryWrite(result.DocumentBytes)

        '  Response.ContentType = "application/octet-stream"
        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right("ERA", 4)) = ".PDF" Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If
        Response.End()
    End Sub

    Protected Sub rbPreviewMR_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnViewDoc.Click
        Dim l_batidclmid As String = ""
        Dim l_clm_hdr_id As String = ""

        If rlbMRecord.FindItemByValue("P_HCFA").Checked And rlbMRecord.CheckedItems.Count < 2 Then
            If lblHCFACount.Text = "0" Then
                GenerateReport(False)
            End If
        Else
            GenerateReport(False)
        End If
    End Sub

    Public Function DeserializeReport(ByVal uriReportSource As Telerik.Reporting.UriReportSource) As Telerik.Reporting.Report
        Dim settings = New System.Xml.XmlReaderSettings()
        settings.IgnoreWhitespace = True
        Using xmlReader = System.Xml.XmlReader.Create(uriReportSource.Uri, settings)
            Dim xmlSerializer = New Telerik.Reporting.XmlSerialization.ReportXmlSerializer()
            Dim report = DirectCast(xmlSerializer.Deserialize(xmlReader), Telerik.Reporting.Report)
            Return report
        End Using
    End Function

    Protected Sub rcbAction_ItemsRequested(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemsRequestedEventArgs) Handles rcbAction.ItemsRequested
        sdsAction.SelectParameters("P_TXN_ID").DefaultValue = e.Context("pm_ar_queue_txn_id")
        rcbAction.DataSourceID = sdsAction.ID
        rcbAction.DataBind()
    End Sub

    Protected Sub rcbResponse_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemEventArgs) Handles rcbResponse.ItemDataBound
        e.Item.Attributes.Add("need_outbound_action", e.Item.DataItem("need_outbound_action").ToString)
        e.Item.Attributes.Add("allowed_to_edit_days", e.Item.DataItem("allowed_to_edit_days").ToString)
        e.Item.Attributes.Add("next_action_in_days", e.Item.DataItem("next_action_in_days").ToString)
        e.Item.Attributes.Add("ar_resp_code", e.Item.DataItem("ar_resp_code").ToString)
        e.Item.Attributes.Add("recipient", e.Item.DataItem("recipient").ToString)
        e.Item.Attributes.Add("sys_defined_flag", e.Item.DataItem("sys_defined_flag").ToString)
        e.Item.Attributes.Add("NextARCategory", e.Item.DataItem("NextARCategory").ToString)
        e.Item.Attributes.Add("NextARDescription", e.Item.DataItem("NextARDescription").ToString)
    End Sub

    Protected Sub rcbResponse_ItemsRequested(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemsRequestedEventArgs) Handles rcbResponse.ItemsRequested
        sdsResponse.SelectParameters("P_TXN_ID").DefaultValue = e.Context("pm_ar_queue_txn_id")
        sdsResponse.SelectParameters("P_APP_SOURCE").DefaultValue = e.Context("claimsource")
        rcbResponse.DataSourceID = sdsResponse.ID
        rcbResponse.DataBind()
    End Sub

    Public Sub getInfo(ByVal stu_id As String, ByVal stu_ins_info_id As String, ByVal pm_ar_queue_txn_id As String)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim Validateda As New OracleDataAdapter
        Dim cmd As New OracleCommand
        Dim Validateds As New Data.DataSet

        Try
            Dim counter As Integer = 0
            Dim l_querystr As String
            l_querystr = " WITH ar_att AS (  " & _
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



            Dim command As New OracleCommand(l_querystr, con)
            con.Open()
            Validateda = New OracleDataAdapter(command)
            Validateda.Fill(Validateds)

            For Each Validatedr As DataRow In Validateds.Tables(0).Rows

                rtbBenefitPh.Text = Validatedr.Item("benefit_phone").ToString
                lblPolicyDisp.Text = Validatedr.Item("policyNum").ToString
                rtbStatusPh.Text = Validatedr.Item("status_phone").ToString
                lblStuDOBDisp.Text = Validatedr.Item("student_dob").ToString
                lblSubNameDisp.Text = Validatedr.Item("SubscriberName").ToString
                lblgrpNumDisp.Text = Validatedr.Item("GRPNUM").ToString
                rtbFax.Text = Validatedr.Item("med_rec_fax").ToString
                rtbAddress1.Text = Validatedr.Item("Address1").ToString
                rtbAddr2.Text = Validatedr.Item("Address2").ToString
                rtbCity.Text = Validatedr.Item("city").ToString
                rtbState.Text = Validatedr.Item("state").ToString
                rtbCarrZip.Text = Validatedr.Item("zip").ToString
                lblAROutCount.Text = Validatedr.Item("AR_Out_att_count").ToString
                lblInsIDFront.Text = Validatedr.Item("ins_front_att_id").ToString
                lblInsIDBack.Text = Validatedr.Item("ins_back_att_id").ToString
                lblBCBSFlag.Text = Validatedr.Item("bcbs_mapping_flag").ToString
                tdHCFAValues.Style.Add("display", "none")
                lblFaxMail.Text = hfStuSclCarr.Value.Split("|")(2) + "|" + Validatedr.Item("med_rec_fax").ToString + "|" + Validatedr.Item("Address1").ToString + "|" + Validatedr.Item("Address2").ToString + "|" + Validatedr.Item("city").ToString + "|" + Validatedr.Item("state").ToString + "|" + Validatedr.Item("zip").ToString
                lblHCFACount.Text = Validatedr.Item("HCFACount").ToString
                lblGrpID.Text = Validatedr.Item("grp_id")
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
    End Sub

    Public Sub getProvider()
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim Validateda As New OracleDataAdapter
        Dim cmd As New OracleCommand
        Dim Validateds As New Data.DataSet

        Try
            Dim counter As Integer = 0
            Dim l_querystr As String
            l_querystr = " SELECT " & _
                            " 	pr.npi provider_npi  " & _
                            " 	, pr.first_name || ' ' || NVL2( pr.middle_initial, ' ' || pr.middle_initial, '' ) || pr.name provider_name	 " & _
                            " FROM " & _
                            " 	pm_ar_queue_claims	paqc " & _
                            " 	JOIN amd_claim_hdrs	ach	ON	( ach.amd_clm_hdr_id = paqc.amd_clm_hdr_id ) " & _
                            " 	JOIN pm_resources	pr	ON ( pr.pm_res_id = ach.orig_pm_res_id )  " & _
                            " WHERE " & _
                            " 	paqc.pm_ar_queue_txn_id = " & hfTxnID.Value & " " & _
                            " AND  " & _
                            " ( " & _
                            " SELECT " & _
                            " 	COUNT(DISTINCT ach.orig_pm_res_id	) " & _
                            " FROM " & _
                            " 	pm_ar_queue_claims	paqc " & _
                            " 	JOIN amd_claim_hdrs	ach	ON	( ach.amd_clm_hdr_id = paqc.amd_clm_hdr_id ) " & _
                            " 	JOIN pm_resources	pr	ON ( pr.pm_res_id = ach.orig_pm_res_id )  " & _
                            " WHERE " & _
                            " 	paqc.pm_ar_queue_txn_id = " & hfTxnID.Value & " " & _
                            " ) = 1 "



            Dim command As New OracleCommand(l_querystr, con)
            con.Open()
            Validateda = New OracleDataAdapter(command)
            Validateda.Fill(Validateds)

            For Each Validatedr As DataRow In Validateds.Tables(0).Rows
                rtbCoverSheetValue2.Text = "Requesting Physician: " + Validatedr.Item("provider_name").ToString + Environment.NewLine + Environment.NewLine + "NPI: " + Validatedr.Item("provider_npi").ToString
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
    End Sub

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
                l_claim.PayerCtrlNumber = drclmList("payer_ctrl_num").ToString
                l_claim.ThisClaimNotes = drclmList("this_claim_notes").ToString
                l_claim.hc_tin = drclmList("hc_tin").ToString
                l_claim.hc_npi = drclmList("hc_npi").ToString
                l_claim.ClaimSource = drclmList("ClaimSource").ToString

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
    Public Function getDocuments(ByVal pm_ar_queue_txn_id As String, ByVal l_recipient As String) As Generic.List(Of getDocumentsDetails)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim docList As New System.Collections.Generic.List(Of getDocumentsDetails)
        Dim daDocList As New OracleDataAdapter
        Dim dsDocList As New DataSet
        Dim l_Document As New getDocumentsDetails
        Dim l_docNeeded As String = ""
        Dim l_hcfa As String = ""

        If rcbCvrSheet.SelectedItem IsNot Nothing Then
            If l_docNeeded = "" Then
                l_docNeeded = rcbCvrSheet.SelectedItem.Text
            Else
                l_docNeeded = l_docNeeded & "/" & rcbCvrSheet.SelectedItem.Text
            End If
        End If

        For Each item As RadListBoxItem In rlbMRecord.CheckedItems
            If item.Text <> "HCFA" Then
                If l_docNeeded = "" Then
                    l_docNeeded = item.Text
                Else
                    l_docNeeded = l_docNeeded & "/" & item.Text
                End If
            Else
                l_hcfa = item.Text
            End If
        Next


        Try
            query = " SELECT " & _
                                " 	NULL	edi_clm_hdr_id " & _
                                " 	, NULL  edi_clm_bat_id " & _
                                "   , NULL 	date_submitted " & _
                                "   , NULL	ClaimNo " & _
                                " 	, '" & l_docNeeded & "'	doc_name " & _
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
                                            "  AND '" & l_hcfa & "' = 'HCFA'  " & _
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
                        " 'PCP' = '" & l_recipient & "'"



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

    Protected Sub btnARInital_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnARInital.Click
        If hfOwner.Value = Session("Username") Then
            trResponse.Style.Add("display", "")
            rbSave.Visible = True
            rbClear.Visible = True
            lnkSepClaims.Visible = True
            rtbBenefitPh.Enabled = True
            rtbStatusPh.Enabled = True
            rgStuOpenARTxns.MasterTableView.GetColumn("imgAssignColumn").Visible = True
            rbAssignToMe.Visible = False
            hfOwner.Value = Session("Username")
        Else
            trResponse.Style.Add("display", "none")
            rbSave.Visible = False
            rbClear.Visible = False
            lnkSepClaims.Visible = False
            rtbBenefitPh.Enabled = False
            rtbStatusPh.Enabled = False
            rgStuOpenARTxns.MasterTableView.GetColumn("imgAssignColumn").Visible = False
            rbAssignToMe.Visible = True
            rbAssignToMe.Text = "Assign to me (" + Session("Username") + ")"
        End If

        getInfo(hfStudid.Value, hfStuinsInfoID.Value, hfTxnID.Value)
        getProvider()
        lblSclDisp.Text = hfStuSclCarr.Value.Split("|")(1)
        lblStuNameDisp.Text = hfStuSclCarr.Value.Split("|")(0)
        lblCarrierDisp.Text = hfStuSclCarr.Value.Split("|")(2)
        If hfStuSclCarr.Value.Split("|")(3) <> "0" Then
            tdAttCorres.Style.Add("background-color", "#FFB6C1")
        Else
            tdAttCorres.Style.Add("background-color", "")
        End If

        If lblInsIDFront.Text = "" Then
            lnkAttachDoc.Style.Add("display", "none")
        Else
            lnkAttachDoc.Style.Add("display", "")
        End If

        If lblInsIDBack.Text = "" Then
            lnkAttachDoc_2.Style.Add("display", "none")
        Else
            lnkAttachDoc_2.Style.Add("display", "")
        End If

        rgClaimDetail.DataSource = getClmDetails(hfTxnID.Value)
        rgClaimDetail.Rebind()

        If rgClaimDetail.MasterTableView.Items.Count > 0 And rgClaimDetail.SelectedIndexes.Count = 0 Then
            rgClaimDetail.SelectedIndexes.Add(0)
            rgClaimDetail.Items(0).Selected = True
        End If

        If hfOwner.Value = Session("Username") Then
            If rgClaimDetail.MasterTableView.Items.Count > 1 Then
                lnkSepClaims.Visible = True
            Else
                lnkSepClaims.Visible = False
            End If
        End If

        Dim l_resp_id As String = rcbResponse.SelectedValue
        sdsResponse.SelectParameters("P_TXN_ID").DefaultValue = hfTxnID.Value
        sdsResponse.SelectParameters("P_APP_SOURCE").DefaultValue = hfClaimSource.Value
        rcbResponse.DataSourceID = sdsResponse.ID
        rcbResponse.SelectedValue = l_resp_id
        rcbResponse.DataBind()
        rcbAction.DataBind()
        rtbBenefitPh.Focus()

        rgStuOpenARTxns.DataSourceID = sdsStuOpenARTxns.ID
        rgStuOpenARTxns.Rebind()

    End Sub

    Public Class ClaimDetails
        Private _claimNo As String
        Private _amtCharge As String
        Private _clm_open_amt As String
        Private _ErrMsg, _pm_ar_queue_txn_id As String
        Private _dos, _provName, _AR_amt, _minDOS, _maxDOS, _EdiClmCnt, _Payer_ctrl_num, _this_claim_notes, _Last_billed_date, _hc_npi, _hc_tin As String
        Private _ClaimSource As String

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

    Protected Sub btnSaveHidden_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSaveHidden.Click
        Dim l_docNeeded As String = ""
        Dim l_saveHCFA As String = "N"
        Dim l_hcfa_type As String = ""

        If rcbResponse.SelectedItem.Attributes("sys_defined_flag") = "N" Then
            If rcbCvrSheet.SelectedItem IsNot Nothing Then
                If rcbCvrSheet.SelectedItem.Text <> "" And rcbCvrSheet.SelectedItem.Text <> "Select" Then
                    If l_docNeeded <> "" Then
                        l_docNeeded = l_docNeeded & "|" & rcbCvrSheet.SelectedItem.Text
                    Else
                        l_docNeeded = rcbCvrSheet.SelectedItem.Text
                    End If
                End If
            End If
            If rcbNewComplaintAppeal.SelectedItem IsNot Nothing Then
                If rcbNewComplaintAppeal.SelectedItem.Text <> "" And rcbNewComplaintAppeal.SelectedItem.Text <> "Select" Then
                    If l_docNeeded <> "" Then
                        l_docNeeded = l_docNeeded & "|" & rcbNewComplaintAppeal.SelectedItem.Text
                    Else
                        l_docNeeded = rcbNewComplaintAppeal.SelectedItem.Text
                    End If
                End If
            End If
        End If

        For Each item As RadListBoxItem In rlbMRecord.CheckedItems
            If l_docNeeded = "" Then
                l_docNeeded = item.Text
                If item.Text = "HCFA" Then
                    l_saveHCFA = "Y"
                    If rdbOriginalHCFA.Checked = True Then
                        l_hcfa_type = "N"
                    Else
                        l_hcfa_type = "Y"
                    End If
                End If
            Else
                If item.Text = "HCFA" Then
                    l_saveHCFA = "Y"
                    If rdbOriginalHCFA.Checked = True Then
                        l_hcfa_type = "N"
                    Else
                        l_hcfa_type = "Y"
                    End If
                End If
                l_docNeeded = l_docNeeded & "|" & item.Text
            End If
        Next
        Dim l_ediXmlvalue As String = ""
        Dim p_Edited_q_clm_xml As String = ""

        Dim correctedflag As String = ""
        If cbCorrected.Checked = True Then
            correctedflag = "Y"
        Else
            correctedflag = "N"
        End If

        Dim retMsg As String

        '' Added by Saranya. A to save State Level Appeal
        If hfRecipient.Value = "STATE" Then
            retMsg = SaveAR(hfTxnID.Value, rcbResponse.SelectedValue, rcbAction.SelectedValue, rtbFax.Text, rtbBenefitPh.Text, rtbStatusPh.Text, rtbNotes.Text, rtbCarName.Text, rtbAddress1.Text, rtbAddr2.Text, rtbCity.Text, rtbState.Text, rtbCarrZip.Text, rdpfollowupDate.SelectedDate, rtbFaxAttention.Text, rtbAttention.Text, "MAIL", l_docNeeded, rcbResponse.SelectedItem.Attributes("recipient"), l_saveHCFA, l_hcfa_type, p_Edited_q_clm_xml, correctedflag, rtbCorrectedNotes.Text, hfAttID.Value)
        Else
            retMsg = SaveAR(hfTxnID.Value, rcbResponse.SelectedValue, rcbAction.SelectedValue, rtbFax.Text, rtbBenefitPh.Text, rtbStatusPh.Text, rtbNotes.Text, rtbCarName.Text, rtbAddress1.Text, rtbAddr2.Text, rtbCity.Text, rtbState.Text, rtbCarrZip.Text, rdpfollowupDate.SelectedDate, rtbFaxAttention.Text, rtbAttention.Text, rcbOutBoundType.SelectedValue, l_docNeeded, rcbResponse.SelectedItem.Attributes("recipient"), l_saveHCFA, l_hcfa_type, p_Edited_q_clm_xml, correctedflag, rtbCorrectedNotes.Text, hfAttID.Value)
        End If

        If retMsg = "SUCCESS" Then
            Dim params As String() = {"Refresh"}
            Page.GetType().InvokeMember("RefreshGrid", Reflection.BindingFlags.InvokeMethod, Nothing, Me.Page, params)
        Else
            RadAjaxManager.GetCurrent(Me.Page).Alert(retMsg)
            rwARQueueTxns.VisibleOnPageLoad = True
            rwARQueueTxns.Visible = True
        End If


    End Sub

    Public Function SaveAR(ByVal pm_ar_Q_txn_id As String, ByVal ar_resp_id As String, ByVal ar_action_id As String, ByVal fax_number As String, ByVal rtbBenefitPh As String, ByVal rtbStatusPh As String, ByVal notes As String, ByVal carrierName As String, ByVal Address1 As String, ByVal Address2 As String, ByVal city As String, ByVal state As String, ByVal zip As String, ByVal Followup_date As String, ByVal rtbFaxAttention As String, ByVal rtbAttention As String, ByVal rcbOutBoundType As String, ByVal DocumentNeeded As String, ByVal rcbRecipient As String, ByVal l_saveHCFA As String, ByVal l_hcfa_type As String, ByVal p_Edited_q_clm_xml As String, ByVal correctedflag As String, ByVal correctedNotesValue As String, ByVal Att_Id As String) As String

        Dim l_conStr As New ConnString
        Dim sCon As New OracleConnection
        sCon.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim sCmd As New OracleCommand
        Dim retMsg As String = "SUCCESS"
        Dim l_fileDesc As String = ""
        Dim ReportRetMsg As String = ""
        Dim savePCNRetMsg As String = ""

        If rcbResponse.SelectedItem.Attributes("need_outbound_action") = "Y" Then
            ReportRetMsg = GenerateReport(True)

            If ReportRetMsg = "" Then
                retMsg = "ERROR"
            End If
        Else
            retMsg = SavePCN("Y")
        End If

        If retMsg = "SUCCESS" Then
            If hfRecipient.Value = "PCP" Then
                l_fileDesc = "Referral Request"
            End If

            If rcbResponse.SelectedItem.Attributes("sys_defined_flag") = "N" Then
                If rcbCvrSheet.SelectedItem IsNot Nothing Then
                    If rcbCvrSheet.SelectedItem.Text <> "" And rcbCvrSheet.SelectedItem.Text <> "Select" Then
                        If l_fileDesc <> "" Then
                            l_fileDesc = l_fileDesc & "|" & rcbCvrSheet.SelectedItem.Text
                        Else
                            l_fileDesc = rcbCvrSheet.SelectedItem.Text
                        End If
                    End If
                End If

                If rcbNewComplaintAppeal.SelectedItem IsNot Nothing Then
                    If rcbNewComplaintAppeal.SelectedItem.Text <> "" And rcbNewComplaintAppeal.SelectedItem.Text <> "Select" Then
                        If l_fileDesc <> "" Then
                            l_fileDesc = l_fileDesc & "|" & rcbNewComplaintAppeal.SelectedItem.Text
                        Else
                            l_fileDesc = rcbNewComplaintAppeal.SelectedItem.Text
                        End If
                    End If
                End If
            End If

            For Each item As RadListBoxItem In rlbMRecord.CheckedItems
                If l_fileDesc = "" Then
                    l_fileDesc = item.Attributes("AName")
                Else
                    l_fileDesc = l_fileDesc & "/" & item.Attributes("AName")
                End If
            Next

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
                sCmd.Parameters.Add("P_FAX_NUMBER", OracleType.VarChar, 20).Value = fax_number.ToString
                sCmd.Parameters.Add("P_BENEFIT_PHONE", OracleType.VarChar, 20).Value = rtbBenefitPh.ToString()
                sCmd.Parameters.Add("P_STATUS_PHONE", OracleType.VarChar, 20).Value = rtbStatusPh.ToString()
                sCmd.Parameters.Add("P_NOTES", OracleType.VarChar, 4000).Value = notes.ToString()
                sCmd.Parameters.Add("P_ORG_USR_ID", OracleType.Number, 10).Value = HttpContext.Current.Session("org_usr_id")
                sCmd.Parameters.Add("P_OUTBOUND_TYPE", OracleType.VarChar, 20).Value = rcbOutBoundType.ToString()
                sCmd.Parameters.Add("P_DOCUMENTS", OracleType.VarChar, 500).Value = DocumentNeeded.ToString()
                sCmd.Parameters.Add("P_RECIPIENT", OracleType.VarChar, 20).Value = rcbRecipient.ToString()

                If rcbReason.SelectedItem IsNot Nothing Then
                    sCmd.Parameters.Add("P_REASON", OracleType.VarChar, 60).Value = rcbReason.SelectedValue
                End If

                If rcbOutBoundType = "" Or rcbOutBoundType = Nothing Then
                    sCmd.Parameters.Add("P_ATTENTION_TO", OracleType.VarChar, 100).Value = ""
                ElseIf rcbOutBoundType = "FAX" Then
                    sCmd.Parameters.Add("P_ATTENTION_TO", OracleType.VarChar, 100).Value = rtbFaxAttention
                ElseIf rcbOutBoundType = "MAIL" Then
                    sCmd.Parameters.Add("P_ATTENTION_TO", OracleType.VarChar, 100).Value = rtbAttention
                End If

                sCmd.Parameters.Add("P_CARRIER_NAME", OracleType.VarChar, 100).Value = carrierName.ToString()
                sCmd.Parameters.Add("P_ADDRESS_1", OracleType.VarChar, 100).Value = Address1.ToString()
                sCmd.Parameters.Add("P_ADDRESS_2", OracleType.VarChar, 100).Value = Address2.ToString()
                sCmd.Parameters.Add("P_CITY", OracleType.VarChar, 100).Value = city.ToString()
                sCmd.Parameters.Add("P_STATE", OracleType.VarChar, 100).Value = state.ToString()
                sCmd.Parameters.Add("P_ZIP", OracleType.VarChar, 100).Value = zip.ToString()

                sCmd.Parameters.Add("P_FOLLOWUP_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(Followup_date), "MM-dd-yyyy")
                sCmd.Parameters.Add("P_CORRECTED_FLAG", OracleType.VarChar, 1).Value = correctedflag
                sCmd.Parameters.Add("P_CORRECTED_NOTE", OracleType.VarChar, 4000).Value = correctedNotesValue
                sCmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 225).Value = Att_Id

                If rcbResponse.SelectedItem.Attributes("need_outbound_action") = "Y" Then
                    sCmd.Parameters.Add("P_ATTACH_FILE_NAME", OracleType.VarChar, 100).Value = ReportRetMsg
                    sCmd.Parameters.Add("P_FILE_DESC", OracleType.VarChar, 20).Value = l_fileDesc
                    sCmd.Parameters.Add("P_ADD_HCFA_FORM", OracleType.VarChar, 10).Value = l_saveHCFA.ToString()
                    sCmd.Parameters.Add("P_HCFA_TYPE", OracleType.VarChar, 10).Value = l_hcfa_type.ToString()
                    sCmd.Parameters.Add("P_USER_ENTERED_VALUES", OracleType.VarChar, 4000).Value = UserEnteredValue
                Else
                    sCmd.Parameters.Add("P_ATTACH_FILE_NAME", OracleType.VarChar, 100).Value = ""
                    sCmd.Parameters.Add("P_FILE_DESC", OracleType.VarChar, 20).Value = ""
                    sCmd.Parameters.Add("P_ADD_HCFA_FORM", OracleType.VarChar, 10).Value = "N"
                    sCmd.Parameters.Add("P_HCFA_TYPE", OracleType.VarChar, 10).Value = l_hcfa_type.ToString()
                    sCmd.Parameters.Add("P_USER_ENTERED_VALUES", OracleType.VarChar, 4000).Value = ""

                End If

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                sCmd.Parameters.Add(ErrMsg)
                sCmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                If ErrMsg.Value = "TXN_ALREADY_CLOSED" Then
                    retMsg = "The current AR transaction is already closed. "
                ElseIf ErrMsg.Value <> "SUCCESS" Then
                    retMsg = " Problem in updating AR Records. Please contact Administrator. " & ErrMsg.Value.ToString.Replace("""", "'")
                End If
            Catch ex As Exception
                retMsg = " Problem in updating AR Records. Please contact Administrator. " & ex.Message.ToString.Replace("""", "'")
            Finally
                sCmd.Dispose()
                sCon.Dispose()
                sCon.Close()
            End Try
        End If

        Return retMsg
    End Function

    Protected Sub rbSepClaims_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSepClaims.Click
        rgCurTxnClms.Rebind()
        rwSepClaims.VisibleOnPageLoad = True
        rwSepClaims.Visible = True
    End Sub

    Protected Sub rbCreatAR_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCreatAR.Click

        Dim l_clmhdr As String = ""
        For Each item As GridDataItem In rgCurTxnClms.SelectedItems
            If l_clmhdr = "" Then
                l_clmhdr = item.GetDataKeyValue("claimNo").ToString
            Else
                l_clmhdr = l_clmhdr + "," + item.GetDataKeyValue("claimNo").ToString
            End If

        Next
        Try
            con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand("pm_ar_pkg.create_sep_ar_txn", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.VarChar, 4000).Value = l_clmhdr
            cmd.Parameters.Add("P_PM_AR_QUEUE_TXN_ID", OracleType.Number, 10).Value = hfTxnID.Value
            cmd.Parameters.Add("P_NOTES", OracleType.VarChar, 4000).Value = rtbSepCatNotes.Text
            cmd.Parameters.Add("P_ORG_USR_ID", OracleType.Number, 10).Value = Session("org_usr_id")

            NewTxnId = New OracleParameter("P_NEW_AR_Q_TXN_ID", OracleType.Char, 2000)
            NewTxnId.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(NewTxnId)

            errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errmsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errmsg)

            cmd.ExecuteNonQuery()
            NewTxnId.Value = NewTxnId.Value.ToString().Trim()
            errmsg.Value = errmsg.Value.ToString().Trim()
            If errmsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(errmsg.Value.ToString.Replace("""", "'"))
            ElseIf errmsg.Value = "SUCCESS" Then
                hfTxnID.Value = NewTxnId.Value
                hfRefreshClose.Value = "Y"
                cmd.Dispose()
                con.Close()

                Try
                    con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                    con.Open()
                    cmd = New OracleCommand(" SELECT " & _
                                                  " paqt.pm_ar_queue_txn_id  " & _
                                                  " , TO_CHAR(paqt.followup_date, 'MM-dd-yyyy') 	                                Followup_date " & _
                                                  " , DECODE(paqt.application_name, 'PM', 'HEALTH','ADS', 'ATHLETIC', paqt.application_name )           application_name " & _
                                                  " , pac.description                                                                 Category " & _
                                                  " , (Select username from organization_users ou where ou.org_usr_id = paqt.org_usr_id)   Owner " & _
                                                  " , ROUND(SYSDATE - paqt.followup_date)                                             AR_Age " & _
                                            " FROM  " & _
                                                  " pm_ar_queue_txns  paqt " & _
                                                  " JOIN pm_ar_categories pac ON (pac.pm_ar_cat_id = paqt.pm_ar_cat_id) " & _
                                            " WHERE " & _
                                                  " paqt.pm_ar_queue_txn_id = " & hfTxnID.Value & " ", con)

                    datastuinfo.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
                    cmd.ExecuteReader()
                    Dim l_app_name As String = "Application: " + datastuinfo.Rows(0)("application_name").ToString() + " / Category: " + datastuinfo.Rows(0)("Category").ToString() + " / AR Age: " + datastuinfo.Rows(0)("AR_Age").ToString() + " / Followup Date: " + datastuinfo.Rows(0)("Followup_date").ToString() + " / Owner: " + datastuinfo.Rows(0)("Owner").ToString() + " / AR Ref# " + datastuinfo.Rows(0)("pm_ar_queue_txn_id").ToString()
                    ScriptManager.RegisterStartupScript(Page, Page.GetType(), "script", "<script type = 'text/javascript'> set_Windowtitle('" & l_app_name & "'); </script>", False)
                    cmd.Dispose()

                Catch ex As Exception
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try

                btnARInital_Click(sender, e)
                rwSepClaims.VisibleOnPageLoad = False
                rwSepClaims.Visible = False

            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rgEdiClm_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEdiClm.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim item As GridDataItem = DirectCast(e.Item, GridDataItem)

            ''Added new image button while select image the row to be selected
            Dim imgEdiClm As ImageButton = DirectCast(e.Item.FindControl("imgEdiClm"), ImageButton)
            imgEdiClm.OnClientClick = String.Format("return imgEdiClm_OnClientClick(this,'{0}');", e.Item.ItemIndex)

        End If
    End Sub

    Protected Sub rbClose_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnCloseRefresh.Click
        Dim params As String() = {"Refresh"}
        Page.GetType().InvokeMember("RefreshGrid", Reflection.BindingFlags.InvokeMethod, Nothing, Me.Page, params)
    End Sub

    Protected Sub rbPreviewMR_Click1(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPreviewMR.Click
        rgPreviewDoc.DataSource = getDocuments(hfTxnID.Value, hfRecipient.Value)
        rgPreviewDoc.Rebind()
        rwPreviewDoc.Title = "Documents to be previewed - AR Ref# " + hfTxnID.Value
        rwPreviewDoc.VisibleOnPageLoad = True
    End Sub

    Protected Sub rgPreviewDoc_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPreviewDoc.ItemCommand
        If e.CommandName = "ViewDoc" Then
            If e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("Doc_type") = "HCFA" Then
                GetHcfa(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("edi_clm_hdr_id") + "|" + e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("edi_clm_bat_id"))
            ElseIf e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("Doc_type") = "MEDRECORD" Or e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("Doc_type") = "REFERRAL" Then
                GenerateReport(False)
            ElseIf e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("Doc_type") = "ATTACHMENT" Then
                Dim attid As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("att_id")
                ViewAttachments(attid)
            End If
        End If
    End Sub

    Protected Sub btnAttClose_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnAttClose.Click
        lblAROutCount.Text = getOutBoundARCount()
    End Sub

    Public Function getOutBoundARCount() As String
        Dim Query As String
        Dim outboundcound As String = ""
        Try
            con = New OracleConnection(l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            con.Open()
            ' Displays Student's Information
            Query = " SELECT " & _
                      " count(*) " & _
                 " FROM  " & _
                      " attachments 		att " & _
                 " WHERE  " & _
                      " att.att_typ_id = (SELECT atype.att_typ_id FROM attachment_types atype WHERE atype.att_typ_code ='OUTBOUNDAR')" & _
                      " AND att.pm_ar_queue_txn_id = " & hfTxnID.Value

            cmd = con.CreateCommand
            cmd.CommandText = Query
            outboundcound = cmd.ExecuteScalar()

        Catch ex As Exception
            'lblError.Text = "Error in loading Student details. Please contact Administrator"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return outboundcound

    End Function

    Protected Sub rgPreAuthInfo_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPreAuthInfo.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            If Not e.Item.IsInEditMode Then
                Dim item = DirectCast(e.Item, GridDataItem)
                Dim ImgEditButton = DirectCast(item("ImgEditButton").Controls(0), ImageButton)
                ImgEditButton.OnClientClick = String.Format("return ImgEditButton_onclientClick('{0}');", e.Item.ItemIndex)
                'ImgEditButton.Attributes.Add("OnClick", String.Format("javascript: return ImgEditButton_onclientClick('{0}');", e.Item.ItemIndex))
            End If
        End If
    End Sub

    Protected Sub rgEdiClaimHistories_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEdiClaimHistories.ItemCommand
        If e.CommandName = "Preview" Then
            Dim report As New wsBackStage
            Dim clmDetails As String() = TryCast(TryCast(e.CommandSource, ImageButton).NamingContainer.FindControl("hfEdiClmBatHdrID"), HiddenField).Value.Split("-")
            Dim reportName As String = "hcfa_claim_paper"
            Dim paramList As String = "+P_PREVIEW_ONLY=Y+P_EDI_CLM_BAT_ID=" + clmDetails(1) + "+P_EDI_CLM_HDR_ID=" + clmDetails(0)
            report.RunReport(reportName, "PDF", paramList)
        End If
    End Sub

    Protected Sub rgStuOpenARTxns_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgStuOpenARTxns.ItemCommand
        If e.CommandName = "AssignARTxns" Then
            If AssignARTxns(TryCast(e.Item, GridDataItem).GetDataKeyValue("pm_ar_queue_txn_id")) = "SUCCESS" Then
                hfRefreshClose.Value = "Y"
                rgStuOpenARTxns.Rebind()
            End If
        End If
    End Sub

    Protected Sub rgStuOpenARTxns_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgStuOpenARTxns.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            If Not e.Item.IsInEditMode Then
                Dim imgExistARAttment As ImageButton = DirectCast(e.Item.FindControl("imgExistARAttment"), ImageButton)
                imgExistARAttment.OnClientClick = String.Format("return imgExistARAttment_OnClientClick('{0}');", e.Item.ItemIndex)
            End If

            Dim linkbtn As LinkButton = TryCast(e.Item.FindControl("lnkVwCategory"), LinkButton)

            linkbtn.ForeColor = System.Drawing.Color.Blue
            linkbtn.Style.Add("Text-Decoration", "underline")
            linkbtn.Attributes.Add("onclick", String.Format("javascript: return lnkVwCategory_OnClientClick('{0}');", e.Item.ItemIndex))

            Dim imgAssign As ImageButton = DirectCast(e.Item.FindControl("imgAssign"), ImageButton)
            imgAssign.OnClientClick = String.Format("return imgAssign_OnClientClick('{0}');", e.Item.ItemIndex)

            If e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("Owner").ToString = Session("Username") Or e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("sys_defined_flag").ToString = "Y" Then
                TryCast(e.Item.FindControl("imgAssign"), ImageButton).Style.Add("display", "none")
            End If

            Dim item As GridDataItem = DirectCast(e.Item, GridDataItem)

            If (e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("att_count") <> "0") Then
                TryCast(item("imgAttmentColumn"), GridTableCell).Style.Add("background-color", "#FFB6C1")
            End If

        End If

    End Sub

    Protected Sub btnCloseExist_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnCloseExist.Click
        btnARInital_Click(sender, e)
    End Sub

    Function AssignARTxns(ByVal pm_ar_queue_txn_id As String) As String

        Try
            con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand("pm_ar_pkg.change_ar_user", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_PM_AR_QUEUE_TXN_ID", OracleType.Number, 10).Value = pm_ar_queue_txn_id
            cmd.Parameters.Add("P_ORG_USR_ID", OracleType.VarChar, 10).Value = Session("org_usr_id")

            errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errmsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errmsg)

            cmd.ExecuteNonQuery()
            errmsg.Value = errmsg.Value.ToString().Trim()
            If errmsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(errmsg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))

            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
            Exit Function

        Finally

            ' Checking with connection. If it is open the close the connection.
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try
        Return errmsg.Value
    End Function

    Protected Sub rbAssignToMe_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbAssignToMe.Click
        If AssignARTxns(hfTxnID.Value) = "SUCCESS" Then
            hfOwner.Value = Session("Username")
            hfRefreshClose.Value = "Y"

            Try
                con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(" SELECT " & _
                                              " paqt.pm_ar_queue_txn_id  " & _
                                              " , TO_CHAR(paqt.followup_date, 'MM-dd-yyyy') 	                                Followup_date " & _
                                              " , DECODE(paqt.application_name, 'PM', 'HEALTH','ADS', 'ATHLETIC', paqt.application_name )           application_name " & _
                                              " , pac.description                                                                 Category " & _
                                              " , (Select username from organization_users ou where ou.org_usr_id = paqt.org_usr_id)   Owner " & _
                                              " , ROUND(SYSDATE - paqt.followup_date)                                             AR_Age " & _
                                        " FROM  " & _
                                              " pm_ar_queue_txns  paqt " & _
                                              " JOIN pm_ar_categories pac ON (pac.pm_ar_cat_id = paqt.pm_ar_cat_id) " & _
                                        " WHERE " & _
                                              " paqt.pm_ar_queue_txn_id = " & hfTxnID.Value & " ", con)

                datastuinfo.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
                cmd.ExecuteReader()
                Dim l_app_name As String = "Application: " + datastuinfo.Rows(0)("application_name").ToString() + " / Category: " + datastuinfo.Rows(0)("Category").ToString() + " / AR Age: " + datastuinfo.Rows(0)("AR_Age").ToString() + " / Followup Date: " + datastuinfo.Rows(0)("Followup_date").ToString() + " / Owner: " + datastuinfo.Rows(0)("Owner").ToString() + " / AR Ref# " + datastuinfo.Rows(0)("pm_ar_queue_txn_id").ToString()
                ScriptManager.RegisterStartupScript(Page, Page.GetType(), "script", "<script type = 'text/javascript'> set_Windowtitle('" & l_app_name & "'); </script>", False)
                cmd.Dispose()

            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try

            btnARInital_Click(sender, e)

        End If
    End Sub

    Protected Sub btnViewAttach_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnViewAttach.Click
        ViewAttachments(hfViewAttahId.Value)
    End Sub
End Class
