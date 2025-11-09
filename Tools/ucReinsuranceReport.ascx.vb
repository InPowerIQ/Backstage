'================================================================================================================================
' Purpose : To get party and group dropdown

'   Who                       When          What
'' --------                -----------      -------
''  Saranya. A              01-Dec-15       Intial
''
''  Vijaya Vaishnavi.J.M    15-Dec-16       Revisit
''
''  Ramsekar.K              03-Jan-20       Made changes for Member ID.
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Tools_ReinsuranceReport
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsReinsurance.asmx"))
        If hfCallingProgram.Value = "AggregateSummary" Then
            lblLastRunBy.Visible = True
            lblLasRunDate.Visible = True
            rtbLastRunBy.Visible = True
            rdiLastRunDate.Visible = True
            tblPatient.Visible = False
            fsPatient.Visible = False
            tblShow.Visible = False
        ElseIf hfCallingProgram.Value = "GroupSpecificReport" Then
            lblLastRunBy.Visible = True
            lblLasRunDate.Visible = True
            rtbLastRunBy.Visible = True
            rdiLastRunDate.Visible = True
            tblPatient.Visible = False
            fsPatient.Visible = False
            tblShow.Visible = False
        ElseIf hfCallingProgram.Value = "RiskPoolClaimsReport" Then
            lblLastRunBy.Visible = True
            lblLasRunDate.Visible = True
            rtbLastRunBy.Visible = True
            rdiLastRunDate.Visible = True
            chkRecalucate.Checked = False
        ElseIf hfCallingProgram.Value = "PatientSpecificReport" Then
            lblLastRunBy.Visible = False
            lblLasRunDate.Visible = False
            rtbLastRunBy.Visible = False
            rdiLastRunDate.Visible = False
            tblRecalculate.Visible = False
            chkRecalucate.Visible = False
            lblAsOfDate.Visible = False
            rdpAsOfDate.Visible = False
            lblrfvAsOfDate.Visible = False
            rfvAsOfDate.Visible = False
        ElseIf hfCallingProgram.Value = "RiskPoolPremiumReport" Then
            lblLastRunBy.Visible = False
            lblLasRunDate.Visible = False
            rtbLastRunBy.Visible = False
            rdiLastRunDate.Visible = False
            chkRecalucate.Visible = False
            lblAsOfDate.Visible = False
            rdpAsOfDate.Visible = False
            lblrfvAsOfDate.Visible = False
            rfvAsOfDate.Visible = False
            tblRecalculate.Visible = False
            tblPatient.Visible = False
            fsPatient.Visible = False
            tblShow.Visible = False
        End If
        rdpAsOfDate.SelectedDate = Date.Today
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
