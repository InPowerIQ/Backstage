'=====================================================================================
'' Purpose : To search the employee
''   Who                    When                What  
'' ----------            -----------           -------
''  Malathy               03-Jun-2016           call web method with show details flag N for accumulator adjustment
''  Anandhi               11-Jul-2016           To fix search issue when dob is given
''
'' Malathy                11-Aug-2016           Date format changed in details DOB
''
'' Karthik                13-Jan-2017           Added select Employee button for Enrollment screen.
''
'' Balkis                 03-Dec-2019           Add member ID.
''
'' Sahimeenal K           02-Jan-2020           Implemented member id
'=====================================================================================

Imports Telerik.Web.UI
Partial Class Tools_ucSearchEmployee
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub
End Class
