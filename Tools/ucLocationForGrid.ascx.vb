'=====================================================================================
'' Purpose : usercontrol for Locations.
''
'=====================================================================================
'' Following code should be added in calling programs :
''
'' Add this function in javascript of calling page :
''      ucLocation(){
''          
''      }
''================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                            Menu Name                                               Created By
'' --------------------------------------------------------------------------------------------------------
'' Account/RetireePayBrk.aspx           Account/Retiree Payment Breakdown Report                 karthik
'' Account/PremiumCommission.aspx       Account/Premium Commission                               karthik
'' Account/PremiumBrkDown.aspx          Account/Premium Breakdown Report                         karthik
''================================================================================================
'' Modification History :
''
''   Who             When           What
'' --------        -------        -------
''  Karthik        06-Jan-16       Intial
''
'' ================================================================================================================================

Partial Class Tools_ucLocationForGrid
    Inherits System.Web.UI.UserControl
    
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccount.asmx"))
    End Sub
End Class
