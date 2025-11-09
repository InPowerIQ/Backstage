''============================================================================================================================================
''   Who                                    When                 What  
'' ---------------------------------        -----------          -------
'' Ashok, Vignesh
'' Poorna, Sruthi,                          08-06-2021           Initial 
''
'' K. Jusmitha                              08-27-2021           Added new function - clearInjuryControls() Cleared all the controls
''                                                               when no injury is selected.
''=============================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Web.Services

Partial Class Tools_ucKAMSInjury
    Inherits System.Web.UI.UserControl
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPMSystem.asmx"))
    End Sub
End Class
