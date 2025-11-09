
'================================================================================================================================
' Purpose : To RXCrrd.ascx.

'   Who             When           What
'' --------        -------        -------
''  Sethu         15-Jun-2015         Intial
''
''  Santhi        20-Jan-2020         Member ID changes. 
'' ,Balkis
'' 
'' Sangeetha M    26-Mar-2020         Changed Printed Date column next to Batch coulmn and fixed alignment issue.
'' ================================================================================================================================

Partial Class Tools_ucRxCards
    Inherits System.Web.UI.UserControl
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub
End Class
