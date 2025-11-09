'' Purpose : To get the Cobra Groups.

''      Who                   When                What  
''   ----------             -----------           -------
''  Palani                  13-10-2015           To get the cobra group name 
'' Yogesh                   02-12-2016            Changed the function name in rgCobraGroupGrid_OnCommand event for clearing the grid data.

Imports Telerik.Web.UI
Partial Class Tools_ucCobraGroupGrid
    Inherits System.Web.UI.UserControl
    Dim l_connStr As New ConnString

    Protected Sub Tools_ucCobraGroupGrid_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsCobra.asmx"))
    End Sub
End Class
