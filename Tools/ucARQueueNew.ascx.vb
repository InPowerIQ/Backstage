'' Who                  When            What  
'' ----------           -----------     -------
'' Nandhinidevi         25-Nov-2017     Initial
''
'' Nandhinidevi         03-Jan-2018     Fixed the issue in ClaimList Grid.
''
'' Nandhinidevi         03-Jan-2018     Added session Blob_dir Path in Preview Button
''
'' Nandhinidevi         04-Jan-2018     Fixed the Issue in saving for Invalid Insuarance Status
''
'' Nandhinidevi         04-Jan-2018     Fixed the issue in Create AR Process
''
'' Nandhinidevi         05-Jan-2018     Fixed the issue in Preview Button.
''
'' Nandhinidevi         08-Jan-2018     Fixed the Issue in Save Button.
''
'' Nandhinidevi,        09-Jan-2018     Updated Payercontrol number while clicking the preview Button .
''   Priyanka       
''
'' Nandhinidevi         10-Jan-2018     Fixed the Issue in View Button.
''
'' Nandhinidevi         10-Jan-2018     Notes column make it as an Link Button. 
''
'' Nandhinidevi         18-Jan-2018     Fixed the issue in No Claim On File Coversheet.
''
'' Nandhinidevi         23-Jan-2018     Fixed the issue in Payer control.
''
'' Nandhinidevi         07-Feb-2018     call StuChartCover Report instead of StuChartCover_client.
''
'' Nandhinidevi         23-Feb-2018     In Report Format added Miliseconds along with the date.
''
'' Nandhinidevi         04-May-2018     Set maxLength 25 for CarrierName in Mail OutBoundType.
''
'' Kavitha              12-Jun-2018     Added new Listbox(AOB) in rlbMRecord
''
'' Nandhinidevi         14-Jun-2018     Added Render Provider Name and NPI in claim level
''
'' Pavithra D           12-Nov-2018     Done calling trdx report to ReportsWs web service call
''
'' M.Ushanandhini       01-Feb-2019     Added Authorization # column in rgClaimDetail grid and Deleted  code related to PreAuthInfo Image
''
'' M.Ushanandhini       05-Feb-2019     To Restrict the Batcheditopen for PreAuthNo column in rgClaimDetail grid 
''
'' Vijaya Vaishnavi J M 16-Dec-2019     Added if condition in AppendSavePCNXML() function to check if PayerCtrlNumber != "" && ThisClaimNotes == ""
''
'' Vijaya Vaishnavi J M 17-Dec-2019     Modified if condition in SavePCNSuccess
''
'' Vijaya Vaishnavi J M 18-Dec-2019     Removed alert message in AppendSavePCNXML, SavePCNSuccess function and added if condition in SavePCNSuccess
''
'' Vijaya Vaishnavi J M 19-Dec-2019     Removed split('|')[0] in SavePCNSuccess function
''
'' BalaBhuvana          09-Jan-2020     Added a new column in rgEdiClaimHistories and added a new function called ExportAttachment for PWK Attachment.
''
'' Deepika G            27-Feb-2020     Changed the success and failure event name in imgPwkHistory() function.
''
'' Karthika R,          11-Dec-2020     Changed Report calling path via ReportsWS webservice for Rdf-Trdx conversion(hcfa_claim_paper) and added new function callReport in aspx
'' Vijaya Vaishnavi J M
''
'' Prema Latha R        08-Aug-2022     Added parameters for covid claim in RunARQueueReports
''
'' Prema Latha R        25-Aug-2022     Added condition for covid claim with medical record in ExportAttachmentSaveSuccess
''
''=================================================================================================================================================================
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
Imports ReportsWS

Partial Class Tools_ucARQueueNew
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
        'sdsAction.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        'sdsResponse.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        'sdsCurrTxnClaims.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        ''sdsStuOpenARTxns.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        'sdsRecipientState.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        'rtbBenefitPh.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rtbStatusPh.ClientID, ""))

        'rtbCarName.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rtbAttention.ClientID, ""))
        'rtbAttention.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rtbAddress1.ClientID, rtbCarName.ClientID))
        'rtbAddress1.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rtbAddr2.ClientID, rtbAttention.ClientID))
        'rtbAddr2.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rtbCity.ClientID, rtbAddress1.ClientID))
        'rtbCity.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rtbState.ClientID, rtbAddr2.ClientID))
        'rtbState.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rtbCarrZip.ClientID, rtbCity.ClientID))
        'rtbCarrZip.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rbMailClose.ClientID, rtbState.ClientID))
        'rbMailClose.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", "", rtbCarrZip.ClientID))

        'rtbCommonNotes.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rbCommonNotesClose.ClientID, ""))
        'rbCommonNotesClose.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", "", rtbCommonNotes.ClientID))

        'rtbRwCoverSheetNotes.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rbCoversheetNoteClose.ClientID, ""))
        'rbCoversheetNoteClose.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", "", rtbRwCoverSheetNotes.ClientID))
        rwARHistory.VisibleOnPageLoad = False
        rwReceiptHistory.VisibleOnPageLoad = False
        strFilePath = Session("blob_dir")

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsARQueue.asmx"))
    End Sub

    Protected Sub rgClaimDetail_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgClaimDetail.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            'Dim item As GridDataItem = DirectCast(e.Item, GridDataItem)
            'TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("background-color", "Transparent")
            'TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("border-width", "0px")

            ''Added new image button while select image the row to be selected
            'Dim imgBtnAttach As ImageButton = DirectCast(e.Item.FindControl("imgbtnAttach"), ImageButton)
            'imgBtnAttach.OnClientClick = String.Format("return imgbtnAttach_OnClientClick(this,'{0}');", e.Item.ItemIndex)

            'Dim rtbclmNotes As RadTextBox = DirectCast(e.Item.FindControl("rtbclmNotes"), RadTextBox)
            'rtbclmNotes.Attributes.Add("OnClick", String.Format("javascript: return rtbclmNotes_OnClick(this, '{0}');", e.Item.ItemIndex))

            'Dim rtbclmPayCtrlNo As RadTextBox = DirectCast(e.Item.FindControl("rtbclmPayCtrlNo"), RadTextBox)
            'rtbclmPayCtrlNo.Attributes.Add("OnClick", String.Format("javascript: return rtbclmPayCtrlNo_OnClick(this, '{0}');", e.Item.ItemIndex))

            'Dim imgARHistory As ImageButton = DirectCast(e.Item.FindControl("imgARHistory"), ImageButton)
            'imgARHistory.OnClientClick = String.Format("return imgARHistory_OnClientClick(this,'{0}');", e.Item.ItemIndex)

            'Dim imgEDIHistory As ImageButton = DirectCast(e.Item.FindControl("imgEDIHistory"), ImageButton)
            'imgEDIHistory.OnClientClick = String.Format("return imgEDIHistory_OnClientClick(this,'{0}');", e.Item.ItemIndex)

            'Dim imgReceiptHist As ImageButton = DirectCast(e.Item.FindControl("imgReceiptHist"), ImageButton)
            'imgReceiptHist.OnClientClick = String.Format("return imgReceiptHist_OnClientClick(this,'{0}');", e.Item.ItemIndex)

            'If rgClaimDetail.MasterTableView.DataKeyValues(e.Item.ItemIndex)("EdiClmCnt").ToString = "0" Then
            '    imgBtnAttach.Style.Add("display", "none")
            'End If

            Dim rwClmNotes As RadWindow = DirectCast(e.Item.FindControl("rwClmNotes"), RadWindow)
            Dim rtbRwClmNotes As RadTextBox = DirectCast(rwClmNotes.Controls(0).FindControl("rtbRwClmNotes"), RadTextBox)
            Dim rbClmNotesClose As RadButton = DirectCast(rwClmNotes.Controls(0).FindControl("rbClmNotesClose"), RadButton)

            rtbRwClmNotes.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", rbClmNotesClose.ClientID, ""))
            rbClmNotesClose.Attributes.Add("onkeydown", String.Format("return TextBox_OnKeyDown('{0}', '{1}');", "", rtbRwClmNotes.ClientID))

            '    If hfOwner.Value <> Session("Username") Then
            '        rtbclmNotes.Enabled = False
            '        rtbclmPayCtrlNo.Enabled = False
            '    End If

        End If

        'If TypeOf e.Item Is GridNestedViewItem Then
        '    DirectCast(e.Item.FindControl("rgClaimLineDetails"), RadGrid).DataSource = String.Empty
        '    DirectCast(e.Item.FindControl("rgClaimLineDetails"), RadGrid).Rebind()
        'End If
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Dim wsBackStage As New wsBackStage
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub

End Class
