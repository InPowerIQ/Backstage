'=====================================================================================
'' Purpose : To View Attachment Records (View Only)

''   Who                     When                    What  
'' ----------               -----------             -------
'' Balkis                20-Nov-2017             Initial - ClientSide
''
'' Nandhinidevi          09-Jan-2018             ExportattachmentSave function while clicking View Button 
''
'' Dhamu                    18-Dec-2019             Added empty parameter in GetVWAttachments for PmAdsPreAuthCallRespId
'=====================================================================================

Partial Class Tools_ucVWAttachmentsNew
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    Protected Sub rbVwAttach_Click(sender As Object, e As System.EventArgs) Handles rbVwAttach.Click
        Dim wsBackStage As New wsBackStage
        wsBackStage.ShowBlobDirFile(hfVWAttFileName.Value)
    End Sub
End Class
