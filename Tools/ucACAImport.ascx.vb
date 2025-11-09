'========================================================================
' Purpose : To Show the Errors in ACA Employee Import 
''
''This user control is being called from the following page:
''
'' Page Name                         Menu Name
'' -----------------------------------------------------------------------
''ACAEmployeeImport.aspx                Group
''
''  Who                When                  What
''--------           -------------        ----------------------
'' Anupriya          05-Nov-2015            Initial 
''   
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Partial Class Tools_ucACAImport
    Inherits System.Web.UI.UserControl
    Dim l_sqlConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        sdsACAErrorDownload.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsACABatchError.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub rgACAErrorDownload_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACAErrorDownload.ItemCommand
        rgACAErrorDownload.ClientSettings.Selecting.AllowRowSelect = True
        rgACAErrorDownload.ClientSettings.EnablePostBackOnRowClick = True

        If e.CommandName = "RowClick" Then
            TryCast(Me.Page.FindControl("rwACABatchErrors"), RadWindow).VisibleOnPageLoad = True
            rgACABatchError.Rebind()

        End If

    End Sub

    Protected Sub rgACAErrorDownload_PreRender(sender As Object, e As System.EventArgs) Handles rgACAErrorDownload.PreRender
        If rgACAErrorDownload.MasterTableView.Items.Count <> 0 And rgACAErrorDownload.SelectedIndexes.Count = 0 And Not rgACAErrorDownload.MasterTableView.IsItemInserted Then
            rgACAErrorDownload.SelectedIndexes.Add(0)
            rgACAErrorDownload.MasterTableView.Items(0).Selected = True
            rgACAErrorDownload.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgACAErrorDownload.SelectedIndexes.Count = 0 Then
            rgACABatchError.Rebind()
        End If
    End Sub
End Class
