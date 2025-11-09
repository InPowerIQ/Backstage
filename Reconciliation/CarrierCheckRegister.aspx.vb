
''========================================================================
' Purpose : To Carrier Check Register 
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' K.K.Prem           09-Dec-15        Initial
'' Ramsekar.K         06-Sep-16        Revisit Page.    
'' Ramsekar.K         04-Nov-16        Change the Date Format. (MM-dd-yyyy)  
'' Shalini K          23-Dec-2019      RDF to Trdx conversion and Report Calling path via ReportsWS webservice. 
''=======================================================================
''Grid Used
'' 1. rgCarrierCheckRegister  - SQLDataSource - sdsCarrierCheckRegister
''
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports ReportsWS

Partial Class Reconciliation_CarrierCheckRegister
    Inherits System.Web.UI.Page
    Dim l_Connstr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsReconciliation.asmx"))
        imgFindCarrierCheckRegister.Focus()
        sdsCarrierCheckRegister.ConnectionString = l_Connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunBillReconCheckRegisterReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "BillReconCheckRegister", paramlist, "PDF")
        Return OutFileName
    End Function

    Protected Sub btnRebind_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRebind.Click
        rgCarrierCheckRegister.Rebind()
    End Sub

    Protected Sub rgCarrierCheckRegister_PreRender(sender As Object, e As System.EventArgs) Handles rgCarrierCheckRegister.PreRender
        If rgCarrierCheckRegister.MasterTableView.Items.Count > 0 And rgCarrierCheckRegister.SelectedIndexes.Count = 0 Then
            rgCarrierCheckRegister.SelectedIndexes.Add(0)
            rgCarrierCheckRegister.MasterTableView.Items(0).Selected = True
        End If
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class













