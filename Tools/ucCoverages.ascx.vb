'=====================================================================================
'' Purpose : Enrollment Employee Location
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar           20-Nov-2014             Initial
''  Siddharth           11-Feb-2016             Removed the post_term_claims report for performance issues
''
'' Kavikumar            22-Mar-2016             Restrict the Voluntary Volume Update
'=====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Tools_ucCoverages
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim plans As String = ""
    Dim Coverage As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsCoverage.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EnrollPartyModel")
        edsVoluntryDep.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EnrollPartyModel")
        If Request("Context") = "View" Then
            rgCoverages.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            rgCoverages.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        End If
    End Sub

    Protected Sub rgCoverages_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCoverages.ItemCommand
        If e.CommandName = "InitInsert" Then
            If hfCvgDepents.Value <> "" Then
                edsCoverage.InsertParameters("CVG_DEPENDENTS").DefaultValue = hfCvgDepents.Value
            Else
                edsCoverage.InsertParameters("CVG_DEPENDENTS").DefaultValue = ""
            End If
        Else
            hfCvgDepents.Value = ""
        End If

        If e.CommandName = "RowClick" Then
            hfPrtCvgId.Value = rgCoverages.MasterTableView.DataKeyValues(rgCoverages.SelectedItems(0).ItemIndex)("PRT_CVG_ID")
            hfValCvgDep.Value = rgCoverages.MasterTableView.DataKeyValues(rgCoverages.SelectedItems(0).ItemIndex)("CVG_DEPENDENTS")
        Else
            ''  hfPrtCvgId.Value = ""
        End If

        If e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim oldValues As Hashtable = argument.OldValues

            Dim newValues As Hashtable = argument.NewValues
            newValues.Remove("PLN_CVG_ID")
        End If
    End Sub

    Protected Sub rgCoverages_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgCoverages.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure want to delete the Coverage - {0}?');", TryCast(dataitem.FindControl("lblcoverage"), Label).Text)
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
                lnkinsbtn.Text = "Coverage"
                lnkinsbtn.OnClientClick = "return false"
                lnkinsbtn.Style.Add("Cursor", "default")
            ElseIf rgCoverages.MasterTableView.Items.Count = 0 Then
            End If
        End If
    End Sub

    Protected Sub rgCoverages_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCoverages.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCoverages_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCoverages.ItemInserted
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

    Protected Sub rgCoverages_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCoverages.ItemUpdated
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

    Protected Sub rgCoverages_PreRender(sender As Object, e As System.EventArgs) Handles rgCoverages.PreRender
        If rgCoverages.MasterTableView.Items.Count <> 0 And rgCoverages.SelectedIndexes.Count = 0 And Not rgCoverages.MasterTableView.IsItemInserted Then
            rgCoverages.SelectedIndexes.Add(0)
            rgCoverages.MasterTableView.Items(0).Selected = True
            rgCoverages.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)

        DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
        lnkinsBtn.OnClientClick = "return false"
        lnkinsBtn.Text = "Voluantary Dependents"
        lnkinsBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub rgVoluntary_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgVoluntary.ItemCommand
        If e.CommandName = "InitInsert" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues
        End If
    End Sub

    Protected Sub rgVoluntary_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgVoluntary.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
        hfVolCvgID.Value = ""
    End Sub

    Protected Sub edsCoverage_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCoverage.Inserted
        If e.Exception Is Nothing Then
            hfVolCvgID.Value = DirectCast(e.Entity, EnrollPartyModel.PLAN_PARTICIPANT_COVERAGES).PRT_CVG_ID
        End If
    End Sub

    Protected Sub edsCoverage_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCoverage.Inserting
        If DirectCast(e.Entity, EnrollPartyModel.PLAN_PARTICIPANT_COVERAGES).VOLUNTARY_VOLUME Is Nothing Then
            DirectCast(e.Entity, EnrollPartyModel.PLAN_PARTICIPANT_COVERAGES).VOLUNTARY_VOLUME = 0
        End If
        If hfCvgAncilaryPlan.Value = "ANCILLARY" Then
            If DirectCast(e.Entity, EnrollPartyModel.PLAN_PARTICIPANT_COVERAGES).ANCILLARY_RATE = 0 Then
                e.Cancel = True
            End If
        End If
    End Sub

End Class
