'=====================================================================================
'' Purpose : To select group from grid
''
'=====================================================================================
'' Following code should be added in calling programs :
''
'' Call ucSearchGroup() from javascript to bind groups in the grid.
''
'' Add this function in javascript of calling page :
''      ucSearchGroupResult(grpNum,grpID){
''          'Action after select the group
''      }
''================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name              Created By
'' ----------------------------------------------------------------------------------------
'' Tools/GroupInfo.ascx                                      Dhamu
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis              08-Oct-2014           Initial
''  Anandhi             24-Aug-2015           To clear filter expressions
''  Saravanan Thangaraj 28-Oct-2016           Telerik 2016 has changed the column visbility property, for that changed visiblity Property.
''  Santhi              12-Aug-2016           Remove Clear FilterExpressions in EmptyGrid function.  
''  M.Ushanandhini      30-Dec-2016           New Column MPI_C_Code added ,replace "\'" into "''" in GrpNum and Name textbox in the function GetGrpList()
''  Santhi              11-Jan-2017           Give Focus for GrpNum Filter TextBox.  
''================================================================================================  

Imports Telerik.Web.UI

Partial Class ucSearchGroup
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        If Page.Request.Params("__EVENTTARGET") IsNot Nothing Then
            If Not Page.Request.Params("__EVENTTARGET").Contains("rgFindGroup") Then
                rwFindGroup.VisibleOnPageLoad = False
            Else
                rwFindGroup.VisibleOnPageLoad = True
            End If
        Else
            rwFindGroup.VisibleOnPageLoad = False
        End If
    End Sub
 
End Class
