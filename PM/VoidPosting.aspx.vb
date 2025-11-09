'=============================================================================================
'' Purpose : To Void Claims
''
'==============================================================================================
'' Dependent Pages:
''
'' Page Name                    Menu Name               Created By
''----------------------------------------------------------------------------------------------
''
'' ucPostedClaims.ascx                                  Balkis
''
''===============================================================================================
'' Modification History :
''
''   Who                    When                What  
'' ----------------------------------------------------------------------------------------------
''  Santhi                19-May-15             Initial
''  
''  Santhi                24-Aug-15             Pass value(Void Posting) to the parameter for HiddenField(hfCallingProgram) in ucPostedClaims , to bind posted claims.
''
''  Jeyashree             09-Oct-2015           Added Page_Unload Event  
''
''  Santhi                22-Dec-2015           Added Group filter
''
''================================================================================================  

Imports System.Data.OracleClient
Imports Telerik.Web.UI

Partial Class PM_VoidPosting
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsPMSystem.asmx"))
        TryCast(ucPostedClaims.FindControl("hfCallingProgram"), HiddenField).Value = "VoidPosting"
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbGetClaims_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetClaims.Click
        TryCast(ucPostedClaims.FindControl("hfCallingProgram"), HiddenField).Value = "VoidPosting"
        TryCast(ucPostedClaims.FindControl("hfGrpID"), HiddenField).Value = rtbGrpID.Text
        ucPostedClaims.BindPostedClaims()
    End Sub
End Class
