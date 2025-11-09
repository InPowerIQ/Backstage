'=====================================================================================
'' Purpose : To select group with healthcenter from grid
''
'=====================================================================================
'' Following code should be added in calling programs :
''
'' Call ucSearchGroup() from javascript to bind groups in the grid.
''
'' Add this function in javascript of calling page :
''      ucSearchGroupResult(GrpNum, GrpID,hc_id, ACA_REPORT_BASIS, grpname, context){
''          'Action after select the group
''      }
''================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name              Created By
'' ----------------------------------------------------------------------------------------
'' PM/ContractSetup.aspx                                    Vigneshwari
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Vigneshwari              25-Aug-2015           Initial
''  
''================================================================================================  


Imports Telerik.Web.UI

Partial Class Tools_ucGroupwithHealthcenter
    Inherits System.Web.UI.UserControl
    
        Dim l_ConnStr As New ConnString

        Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPMSystem.asmx"))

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

