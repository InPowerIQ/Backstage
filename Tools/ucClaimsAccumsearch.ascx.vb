''====================================================================================
'' Purpose :To find the parties for accumulator.

''   Who                     When                What  
'' ----------             -----------          -------
''  Malathy                31-May-2016          Initial
''
'' Vijayalakshmi           08-Nov-2016          Added minDate and maxDate in RadDatePicker filter
''
'' Sahimeenal K            02-Jan-2020          Implemented member id
'======================================================================================
Partial Class Tools_ucClaimsAccumsearch
    Inherits System.Web.UI.UserControl
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
    End Sub
End Class
