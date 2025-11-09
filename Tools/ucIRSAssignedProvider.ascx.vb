'========================================================================
' Purpose : To get Assigned Provider for the Selected IRS Payee
''
''Called From Page : IRSPayeeMaster.aspx
''=======================================================================
'    Who               When                  What
''--------           -------------        ----------------------
'' Anupriya            20-Nov-15            Initial
'' 
'' M.Ushanandhini      24-Oct-17            In ProviderBindGrid function set GridClientSelectColumn as false 
''=======================================================================
Partial Class Tools_ucIRSAssignedProvider
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
    End Sub
End Class
