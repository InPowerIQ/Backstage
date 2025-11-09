'=====================================================================================
'' Purpose : Enrollment Dependents Networks
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar           18-Nov-2014            Initial
''  Anandhi             12-Nov-2015           Added Radgrid command event to remove PLN_NET_ID
''
'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Partial Class Tools_ucDepNetworks
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsDepNetworks.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EnrollPartyModel")

        If Request("Context") = "View" Then
            rgDepNetworks.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            rgDepNetworks.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        End If
    End Sub

    Protected Sub rgDepNetworks_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDepNetworks.ItemCommand
        If e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim oldValues As Hashtable = argument.OldValues

            Dim newValues As Hashtable = argument.NewValues
            newValues.Remove("PLN_NET_ID")

        End If
    End Sub

    Protected Sub rgDepNetworks_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgDepNetworks.ItemDataBound
        If rgDepNetworks.MasterTableView.CommandItemDisplay <> GridCommandItemDisplay.None Then

            If TypeOf e.Item Is GridDataItem Then
                Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
                Dim cmditem As GridCommandItem = DirectCast(rgDepNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                If TypeOf e.Item Is GridEditableItem Then

                    If rgDepNetworks.MasterTableView.IsItemInserted And e.Item.IsInEditMode Then
                        Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)

                    End If

                End If
                If e.Item.OwnerTableView.IsItemInserted = False Then
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure want to delete the Network - {0}?');", TryCast(dataitem.FindControl("lblDepNetwork"), Label).Text)
                End If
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
            ElseIf rgDepNetworks.MasterTableView.Items.Count = 0 Then
            End If
        End If

    End Sub

    Protected Sub rgDepNetworks_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgDepNetworks.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            If Page.ToString.Contains("enroll_aspx") Then
                Page.GetType().InvokeMember("post_term_claims", Reflection.BindingFlags.InvokeMethod, Nothing, Me.Page, Nothing)
            End If
        End If
    End Sub

    Protected Sub rgDepNetworks_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgDepNetworks.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            If Page.ToString.Contains("enroll_aspx") Then
                Page.GetType().InvokeMember("post_term_claims", Reflection.BindingFlags.InvokeMethod, Nothing, Me.Page, Nothing)
            End If
        End If
    End Sub

    Protected Sub rgDepNetworks_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgDepNetworks.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            If Page.ToString.Contains("enroll_aspx") Then
                Page.GetType().InvokeMember("post_term_claims", Reflection.BindingFlags.InvokeMethod, Nothing, Me.Page, Nothing)
            End If
        End If
    End Sub


    Protected Sub rgDepNetworks_PreRender(sender As Object, e As System.EventArgs) Handles rgDepNetworks.PreRender
        If rgDepNetworks.MasterTableView.Items.Count <> 0 And rgDepNetworks.SelectedIndexes.Count = 0 Then
            rgDepNetworks.SelectedIndexes.Add(0)
            rgDepNetworks.MasterTableView.Items(0).Selected = True
            ''  rgDepNetworks.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If
    End Sub

    Protected Sub edsDepNetworks_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDepNetworks.Deleted

    End Sub

    Protected Sub edsDepNetworks_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDepNetworks.Inserted

    End Sub

    Protected Sub edsDepNetworks_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsDepNetworks.Inserting

    End Sub

    Protected Sub edsDepNetworks_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDepNetworks.Updated

    End Sub
End Class
