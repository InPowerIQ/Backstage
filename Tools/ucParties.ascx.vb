'=====================================================================================
'' Purpose : User Control Party Search in Combo box
''
''   Who                    When                             What  
'' ----------            -----------                        ---------
'' Vigneshwari.G         28-Aug-2015                      Initial
''  
'' Vigneshwari           18-Jan-2015                      Add Enable virtual scrolling propert to rcbParties combobox  
''
'' Balkis                11-Apr-2017                      Initialize alertFlag variable in javascript as "YES".
''
'' Yohapriya S           11-Jun-2020                      Added enter keycode in OnClientKeyPressing . 
'' Parameters:
'' hfPartyType -> Need send Which party type parties need to find (Eg: 'AGN', 'AGY', 'BRO' )

Imports Telerik.Web.UI

Partial Class Tools_ucParties
    Inherits System.Web.UI.UserControl
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsCommission.asmx"))
    End Sub
End Class
