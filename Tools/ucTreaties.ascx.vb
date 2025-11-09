'=====================================================================================
'' Purpose : usercontrol for treaties
''
'=====================================================================================
'' Following code should be added in calling programs :
''
'' Add this function in javascript of calling page :
''      ucTreaty(){
''          
''      }
''================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                            Menu Name                           Created By
'' ----------------------------------------------------------------------------------------
'' Account/CashReport.aspx              Account/Cash Report                   karthik
'' Account/PremiumRecon.aspx            Account/Premium Reconciliation        karthik
'' Account/PremiumRevLag.aspx           Account/Premium Lag/Reserve           karthik
''================================================================================================
'' Modification History :
''
''   Who             When           What
'' --------        -------        -------
''  Karthik        22-Dec-15       Intial
''

''  Karthik        13-Jan-16       Modified BindTreatiesGrid() function for Order by clause.
''
''  Karthik        29-Sep-16       Changed description search option from '%desc%' to 'desc%'.
'' ================================================================================================================================

Partial Class Tools_ucTreaties
    Inherits System.Web.UI.UserControl

End Class
