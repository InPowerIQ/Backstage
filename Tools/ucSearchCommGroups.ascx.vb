'=====================================================================================
'' Purpose : To select Commission Group from grid
''
'=====================================================================================
'' Following code should be added in calling programs :
''
'' Call ucSearchCommGroup() from javascript to bind groups in the grid.
''
'' Add this function in javascript of calling page :
''      ucSearchCommGroupResult(CommGrpID){
''          'Action after select the Commission Group
''      }
''================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name              Created By
'' ----------------------------------------------------------------------------------------
'' Tools/CommissionGroups.aspx      Commission              Yogesh
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Yogesh              02-Sep-2015            Initial

'' Yogesh               23-Feb-2016            Removed the alert from rgFindCommGroup_GridCreated event.
''
'' Balkis               12-Apr-2017            Set Focus for filter textbox.
''
'' Sathish S            10-Feb-2020            Increased FilterControlWidth in rgFindCommGroup Grid.
''================================================================================================ 

Imports Telerik.Web.UI
Partial Class Tools_ucSearchCommGroups
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsCommission.asmx"))
    End Sub
End Class
