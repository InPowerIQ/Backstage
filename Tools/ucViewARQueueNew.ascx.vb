'=====================================================================================
'' Purpose : To View Related AR Records 

''   Who                     When                    What  
'' ----------               -----------             -------
'' Balkis                23-Nov-2017              New user control to view related AR and assign to user
''
'=====================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Web
Imports System.IO

Partial Class Tools_ucViewARQueueNew
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
    End Sub

    Protected Sub rbViewFile_Click(sender As Object, e As System.EventArgs) Handles rbViewFile.Click
        Dim wsBackStage As New wsBackStage
        wsBackStage.ShowBlobDirFile(hfViewReportName.Value)
    End Sub
End Class
