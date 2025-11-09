'===============================================================================================================================
'' Purpose : To Add Attachemts for onboarding
''   Who                    When                What  
'' ----------            -----------           -------
''  Nandhini R           30-Oct-2018           Initial
''
''  Nandhini R           05-Nov-2018           Removed hfFacilityId,hfPmResId,hfAthTraId hidden fields and added hfTaskTxnId
''
''  Nandhini R           21-Nov-2018           Alignment changes and added virtual item count in BindEmpty grid
''
''  Vijaya Vaishnavi J M 22-Feb-2019           Changed GetGrpAttach as GetCredentialGrpAttach and Added GetTxnDetailGrpAttach function.
''
''==============================================================================================================================
Imports Telerik.Web.UI
Partial Class Tools_ucOnboardVWGrpAttach
    Inherits System.Web.UI.UserControl
    Dim Report As New wsBackStage
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsOnboarding.asmx"))
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackstage.asmx"))
    End Sub

    Private Sub btnViewAttach_Click(sender As Object, e As EventArgs) Handles btnViewAttach.Click
        Report.ShowBlobDirFile(hfViewAttId.Value)
    End Sub
End Class
