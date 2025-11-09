'================================================================================================================================
' Purpose : To Find Bank Accounts.
'
' Modification history
'
' Who              When           What
''--------        -------        -------
''Siddharth      16-Oct-14        Intial
''Siddharth      16-Oct-15        Changed the Find Bank Accounts fucntion server side to client side.
''Karthik        05-Jan-16        Changed function name 'EmptyGrid' as it conflicts with other user control.
''
''Karthik        11-Jul-16        Revisit.
''================================================================================================================================
Imports Telerik.Web.UI

Partial Class Admin_ucFindBnkAccnts
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub
End Class

