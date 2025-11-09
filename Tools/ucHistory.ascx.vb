'========================================================================
' Purpose : History
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
'' Malathy          19-May-16        Alignment changes 
''
'' Malathy          22-Jul-2016     Grid Created added
''
''Surendar          05-Dec-2016     Added Error message attributes.
''=======================================================================
Imports Telerik.Web.UI

Partial Class Tools_ucHistory
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        'rwCustHist.VisibleOnPageLoad = False
    End Sub
End Class
