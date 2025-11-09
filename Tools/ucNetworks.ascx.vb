'=====================================================================================
'' Purpose : Enrollment Employee Networks
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar           18-Nov-2014            Initial
''  Siddharth           11-Jan-2016            Removed the post_term_claims report for performance issues. 
''
'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Tools_ucNetworks
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsNetworks.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EnrollPartyModel")
        If Request("Context") = "View" Then
            rgNetworks.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            rgNetworks.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        End If
    End Sub

    Protected Sub rgNetworks_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgNetworks.ItemCommand
        If e.CommandName = "InitInsert" Then
        ElseIf e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)

            Dim newValues As Hashtable = argument.NewValues
            Dim oldvalues As Hashtable = argument.OldValues
        End If
    End Sub

    Protected Sub rgNetworks_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgNetworks.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure want to delete the Network - {0}?');", TryCast(dataitem.FindControl("lblNetwork"), Label).Text)
            End If
        End If

        If TypeOf e.Item Is GridCommandItem Then
            Dim cmditem As GridCommandItem = TryCast(e.Item, GridCommandItem)
            Dim lnkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
            If Request("Context") = "View" Then
                DirectCast(cmditem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("ibCancelChanges"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("ibSaveChanges"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lbSaveChanges"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lbCancelChanges"), LinkButton).Visible = False
                lnkinsbtn.Text = "Network"
                lnkinsbtn.OnClientClick = "return false"
                lnkinsbtn.Style.Add("Cursor", "default")
            ElseIf rgNetworks.MasterTableView.Items.Count = 0 Then

            End If
        End If
    End Sub

    Protected Sub rgNetworks_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgNetworks.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgNetworks_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgNetworks.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgNetworks_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgNetworks.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgNetworks_PreRender(sender As Object, e As System.EventArgs) Handles rgNetworks.PreRender
        If rgNetworks.MasterTableView.Items.Count <> 0 And rgNetworks.SelectedIndexes.Count = 0 And rgNetworks.EditIndexes.Count = 0 And Not rgNetworks.MasterTableView.IsItemInserted Then
            rgNetworks.SelectedIndexes.Add(0)
            rgNetworks.MasterTableView.Items(0).Selected = True
            rgNetworks.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If
    End Sub

    Protected Sub edsNetworks_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsNetworks.Updated

    End Sub

    Protected Sub edsNetworks_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsNetworks.Updating

    End Sub
End Class
