'=====================================================================================
'' Purpose : To Find Plan Provider Network
''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj, 1O-Apr-2015           Initial
''
'=====================================================================================
' Need to Pass Parameters to this 3 hidden fields.
'
' hfselgrpnum     --- "GRP_ID" ' Need to pass which type of foreign key need to be use
'hfselnetwork      --- "PTY_ID" ' Need to pass which type of foreign key need to be use
'hfselPlnFndId      --- "PLN_FND_ID" ' Need to pass which type of foreign key need to be use
'=====================================================================================
Partial Class Tools_ucPlanProviderNetwork
    Inherits System.Web.UI.UserControl


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
    End Sub
End Class
