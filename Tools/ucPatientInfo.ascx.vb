'=====================================================================================
'' Purpose : To Edit The Accident Details
''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj, 02-Apr-2015           Initial
''
'=====================================================================================
' Need to Pass Parameters to this 1 hidden fields.
'
' hfSelPtyID     --- "PTY_ID" ' Need to pass which type of foreign key need to be use
'
'=====================================================================================
Partial Class Tools_ucPatientInfo
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))


    End Sub


End Class
