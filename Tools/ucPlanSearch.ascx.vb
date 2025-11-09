'=====================================================================================
'' Purpose : To get Plans Using Plan Details in Enrollment

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            14-Nov-2014           Initial
''
''  Santhi               03-Aug-2016           Changes done for Update Plan Termination Date and Update Plan/Rate Type screen
''
'====================================================================================
'' Grid Used 
'' 1. rgPlanNum - EntityDatasource - edsPlandate 

'====================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data

Partial Class ucPlanSearch
    Inherits System.Web.UI.UserControl



    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub


End Class
