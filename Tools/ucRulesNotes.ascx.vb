'=====================================================================================
'' Purpose : Enrollment
''
''   Who                    When                What  
'' ----------            -----------           -------
''  kavi                 01-July-2014          Initial
'' 
'' kavi                 02-Oct-2015           To change Model Name
''
'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Tools_ucRulesNotes
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        sdsRuleNotes.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub
    Protected Sub rgRuleNote_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRuleNote.ItemCommand

        If e.CommandName = "RowClick" Then
            Dim Comments As String
            Comments = rgRuleNote.MasterTableView.DataKeyValues(rgRuleNote.SelectedItems(0).ItemIndex)("comments")
            rtbComments.Text = Comments
        End If

    End Sub

    Protected Sub rgRuleNote_PreRender(sender As Object, e As System.EventArgs) Handles rgRuleNote.PreRender
        If rgRuleNote.MasterTableView.Items.Count <> 0 And rgRuleNote.SelectedIndexes.Count = 0 Then
            rgRuleNote.SelectedIndexes.Add(0)
            rgRuleNote.MasterTableView.Items(0).Selected = True
            rgRuleNote.MasterTableView.Items(0).FireCommandEvent("RowClick", "")

        End If
        If rgRuleNote.MasterTableView.Items.Count = 0 Then
            rtbComments.Text = ""
        End If
    End Sub

End Class
