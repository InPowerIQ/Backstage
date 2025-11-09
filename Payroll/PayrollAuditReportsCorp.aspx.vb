'================================================================================================================================
' Purpose : To get a Payroll Audit Reports

' Who               When           What
''--------         -------        -------
''Siddharth.R      28-Aug-15       Intial
''Siddharth.R      18-Nov-15       Group DropdownClosed,set focus and RestrictEnterkey.
''Saranya. A       21-Mar-15       Revisit with new documentation
''M.Ushanandhini   13-Sep-2016     To add Stylesheet
''Vignesh Babu.S.S 03-Oct-16       To Add Ajax Loading Panel.
''
''K.K.PremKumar	   15-Dec-16	   Adding Two Buttons for W2 Check Lists
''Naveen kumar S   05-May-2020     Report calling path via ReportsWS webservice in the pages(PayAuditClientMatchYtd)   
''GnanaJothi S     12-May-2020     Report calling path via ReportWS webservice for PayAuditClientLastSchPay and PayAuditIncompleteManualChecks report
''Rekha M ,        11-May-2020     Report calling path via ReportsWS webservice in the pages(PayAuditPendingVoidChecks) 
'' Kavitha S
'' Haris          13-May-2020      Report calling path via ReportsWS webservice in the pages (PayAuditCliTaxInfo)
''YogeshKumar KG   13-May-2020     RDF to TRDX Conversion - To change the report calling Method (PayAuditCliCodesWoGl).
''Saranya A        14-May-2020     Rdf to Trdx report conversion for rbDeduction(PayAuditClientDeductionCodes)
''Naveen Kumar S , 26-May-2020     Report calling path via ReportsWS webservice in the pages (PayAuditEmpStatusWithTermDate,PayAuditClientEarningCodes)
''Sruthi G
'' Eileen S        27-May-2020    Report calling path via ReportsWS webservice in the pages(PayAuditInvolDed)
'' Bala N ,                       Report calling path via ReportsWS webservice in the pages (PayW2EmpChkLstAllGrp)
'' Eileen S        02-Jun-2020    Changed webmethod name for PayAuditInvolDed
''Naveen Kumar S ,  18-Jun-2020     Report calling path via ReportsWS webservice in the pages(PayAuditClientPayTimeCodes,PayAuditFutaExemptForMastertax,PayAuditEftChildSupport)
''SivaParvathy S ,
''Abishek S
''Bala N          24-Jun-2020    Report calling path via ReportsWS webservice in the pages (PayW2EmpChkLstPrep)
''Meena B          01-July-2020    Report calling path via ReportsWS webservice in the pages (PayAuditStComp)
''Naveen Kumar S ,  02-Jul-2020     Report calling path via ReportsWS webservice in the pages(PayAuditFutaReductionWages,PayAuditEmpWithMulGrp)
''Nivetha P 
''Ramya V          16-Jun-2020    Report calling path via ReportsWS webservice in the pages (PayAuditCliWsWoTaxId) 
''=====================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class Payroll_PayrollAuditReportsCorp
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbPayrollGroups As RadComboBox = TryCast(ucCbPayrollLegalGroups.FindControl("rcbPayrollGroups"), RadComboBox)

        rcbPayrollGroups.OnClientSelectedIndexChanged = "rcbPayrollGroups_SelectedIndexChanged"
        rcbPayrollGroups.OnClientDropDownClosed = "rcbPayrollGroups_DropDownClosed"
        rcbPayrollGroups.TabIndex = "2"
        TryCast(ucCbPayrollLegalGroups.FindControl("hfAddRes"), HiddenField).Value = "Y"
        TryCast(ucCbPayrollLegalGroups.FindControl("hfTaxYear"), HiddenField).Value = "Y"

        If Not Page.IsPostBack Then
            rtbYear.Text = DateAndTime.Now.ToString("yyyy")
            rtbYear.Focus()
        End If

        rbManualChecks.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    '' Added By Vignesh Babu.S.S on 10-10-2016 To Retrieve the Report file
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    '' Added By Naveen Kumar S on 05-05-2020  
    ''called PayAuditClientLastSchPay and PayAuditIncompleteManualChecks report in below method by GnanaJothi S on 12-May-2020
    ''called PayAuditPendingVoidChecks report in below method by Rekha M, Kavitha S on 11-May-2020
    ''called PayAuditCliTaxInfo report in below method by Haris on 13-May-2020
    ''called PayAuditCliCodesWoGl report in below method by YogeshKumar KG on 13-May-2020
    ''called PayAuditInvolDed report in below method by Eileen S on 27-May-2020
    ''called PayW2EmpChkLstAllGrp report in below method by Bala N on 26-May-2020
    ''called PayW2EmpChkLstPrep report in below method by Bala N on 24-Jun-2020
    ''called PayAuditStComp report in below method by Meena B on 01-July-2020
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPayrollAuditReport(ByVal reportname As String, ByVal paramList As String, ByVal destformat As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportname, paramList, destformat)
        Return OutFileName
    End Function
End Class
