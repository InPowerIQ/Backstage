'=====================================================================================
'' Purpose : Setup the PerCerts .

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   01-Jul-2015           Initial
''
''  Vijayalakshmi         02-Feb-2017           Changed ItemStyle-Wrap="true" and adjusted width.
''
''  Sahimeenal K          03-Jan-2020           Implemented member_id
''=====================================================================================

Partial Class Tools_ucPrecert
    Inherits System.Web.UI.UserControl
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
    End Sub
End Class
