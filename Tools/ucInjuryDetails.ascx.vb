'================================================================================================================================
' Purpose : To view Injury Information.

' Who              When           What
''--------        -------        -------
''Malathy           08-Feb-19        Initial
''
''Sangeetha M       14-Mar-19       Added a new parameter in imgRefView_OnClientClick().
''
''Sangeetha K       22-Jul-2019     Secondary - System Requests(Changes for injury details in Claim Lines).
''
'' Naveen Kumar S   06-Feb-2020     Added a new column High Risk?.
''
'' Anusha S         01-Jun-2020     Added trdxReportName parameter for report calling in imgRefView_OnClientClick()
''
'' Prema Latha S    02-Jan-2024     Changed imgRefView_OnClientClick() for injury referral report download.
''================================================================================================================================

Partial Class Tools_ucInjuryDetails
    Inherits System.Web.UI.UserControl
    Dim TelerikReport As New wsBackStage

    Protected Sub btnAttachment_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnAttachment.Click
        TelerikReport.ShowBlobDirFile(hfFileName.Value)
    End Sub
End Class
