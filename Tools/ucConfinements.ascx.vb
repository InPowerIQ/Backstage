'========================================================================
' Purpose : Confinements
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
'' Malathy          19-May-16        Initial 
''   
'' Keerthana A      30-Dec-2019      Made changes for Member ID.
''=======================================================================
Partial Class Tools_ucConfinements
    Inherits System.Web.UI.UserControl
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))

    End Sub
End Class
