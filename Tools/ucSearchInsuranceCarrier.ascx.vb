
''==========================================================================================
'' Purpose :  To Search Insurance Info by carrier Name and Zip
''
'' Assign the values to following Parameters
''      
''      hfSelectedGrpID - Assign GroupID

''================================================================================================
'' Modification History
''-------------------------------------------------------------------------------------------------
''  Who                 When                    What
''-------------------------------------------------------------------------------------------------
'' Vigneshwari,       23-Mar-2015                 Initial
''
'' Vigneshwari        08-Aug-2015                Increase carrier name textbox
''
'' Prasanna           19-Oct-2015                Checked null Value of INS_CAR_ID, PM_INS_CAR_ID and AMD_EXT_CAR_LOOK_ID in rgSearchResults client side row selecting event.
''
''--------------------------------------------------------------------------------------------------


Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Tools_ucInsuranceCarrier
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))

    End Sub
   

    Protected Sub btnInsSearch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnInsSearch.Click
        If rgInsSearchResults.Items.Count = 0 Then
            rgInsSearchResults.MasterTableView.NoMasterRecordsText = "No Records"
        End If

    End Sub
End Class
