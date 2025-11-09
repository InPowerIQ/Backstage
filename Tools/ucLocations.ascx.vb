'=====================================================================================
'' Purpose : Enrollment Employee Location
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar           18-Nov-2014             Initial
'' Siddharth.R          11-Feb-2016             Removed the post_term_claims reports for performance issues.
''
'=====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Tools_ucLocations
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsLocation.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EmploymentModel")
        edsReporting.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EmploymentModel")
        If Request("Context") = "View" Then
            rgLocations.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            rgLocations.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        End If
    End Sub

    Protected Sub rgLocations_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgLocations.ItemCommand
        If e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim oldValues As Hashtable = argument.OldValues

            Dim newValues As Hashtable = argument.NewValues
            newValues.Remove("REP_LOC_ID")
        End If
    End Sub

    Protected Sub rgLocations_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgLocations.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)

            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure want to delete the Location - {0}?');", TryCast(dataitem.FindControl("lblLocation"), Label).Text)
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

                lnkinsbtn.Text = "Location"
                lnkinsbtn.OnClientClick = "return false"
                lnkinsbtn.Style.Add("Cursor", "default")

            End If
        End If
    End Sub

    Protected Sub rgLocations_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgLocations.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgLocations_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgLocations.ItemInserted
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

    Protected Sub rgLocations_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgLocations.ItemUpdated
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

    Protected Sub rgLocations_PreRender(sender As Object, e As System.EventArgs) Handles rgLocations.PreRender
        Dim combobox = DirectCast(rgLocations.MasterTableView.GetBatchEditorContainer("REP_LOC_ID").Controls(1).FindControl("rcbLocation"), RadComboBox)
        combobox.DataSourceID = "edsReporting"
        combobox.DataTextField = "REP_LOC_CODE"
        combobox.DataValueField = "REP_LOC_ID"

        If rgLocations.MasterTableView.Items.Count <> 0 And rgLocations.SelectedIndexes.Count = 0 Then
            rgLocations.SelectedIndexes.Add(0)
            rgLocations.MasterTableView.Items(0).Selected = True
            rgLocations.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If
    End Sub

    Protected Sub edsLocation_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsLocation.Updated

    End Sub

    Protected Sub edsLocation_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsLocation.Updating

    End Sub
End Class
