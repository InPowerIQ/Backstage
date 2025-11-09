'================================================================================================================
' Purpose : To retrieve the Users
''
''===============================================================================================================
'    Who               When                     What
''--------           -------------        ----------------------
'' Shahithya           15-APR-2015              Initial
'' Shahithya           02-Nov-2015              Clear the Selected Items
'' Ramsekar.K          24-Jun-2016              Fix the Alignment Issue 
''==============================================================================================================
Partial Class Tools_ucFindOrgainzationUsers
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub
End Class
