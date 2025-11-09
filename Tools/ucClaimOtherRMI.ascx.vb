'================================================================================================================================
' Purpose : To view Other RMI for the Patient.

' Who              When           What
''--------        -------        -------
''Malathy        08-Feb-19        Initial
''
''Anusha S      23-Jul-2020         Changed Report calling path via ReportsWS webservice for Rdf-Trdx conversion(rmi_letter)
''================================================================================================================================
Partial Class Tools_ucClaimOtherRMI
    Inherits System.Web.UI.UserControl
    Dim TelerikReport As New wsBackStage
    Protected Sub btnOtherRMI_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnOtherRMI.Click
        TelerikReport.ShowBlobDirFile(hfRMIReportName.Value)
    End Sub
End Class
