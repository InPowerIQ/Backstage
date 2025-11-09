'================================================================================================================
' Purpose : To retrieve the Group & Plan details based on group 
''
''===============================================================================================================
'    Who               When                     What
''--------           -------------        ----------------------
'' Saranya.A           05-09-2016              Initial
''
'' Malathy             06-Sep-2016              Added Group Name filter
''
'' Saranya.A           23-Sep-2016              Added Plan Type filter 
''
Partial Class Tools_ucClaimPlanSearch
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
    End Sub
End Class