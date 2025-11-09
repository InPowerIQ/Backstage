
'=====================================================================================
'' Purpose : Find the insured Person 
''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj, 16-Apr-2015           Initial
''
''  Sangeetha M           03-Jan-2020          Added Member ID column
'=====================================================================================
' Need to Pass Parameters to this 1 hidden fields.
'
' hfAccGrpId     --- "GRP_ID" ' Need to pass which type of foreign key need to be use
'
'=====================================================================================
Partial Class Tools_ucInsuredParty

    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
    End Sub
End Class
