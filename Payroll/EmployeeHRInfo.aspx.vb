'' Purpose : To  Payroll/EmployeeHRInfo

''      Who                   When                What  
''   ----------             -----------           -------
''  Palani                  28-08-2015           Initial
''
''  Palani                  04-09-15             To restrict the row selecting when insert or Edit.
''
''  Bala                    05-10-2015           Assigned Datasource on Tabclick, Split New Model Changes
''
''  Palani                  02-11-2015           To change the filter condition in all format.
''
''  Yogesh                  12-11-2015           Fixed over all issues in pages.
''
''  Palani                  21-04-2016           Add Redirect to welcome screen & Page_Unload() event.
''
''  Palani                  03-05-2016           To fixed attachment (Type Filter) ajax problem and attachment usercontrol added into main page.
''
''  Ramsekar.K              06-09-2016           Implement style for Row Select.
''
'' Shabitha S               12-14-2016           Changed ucAttachment.ascx into ucClientAttachments.ascx.
''=====================================================================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI

Partial Class Payroll_EmployeeHRInfo
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
