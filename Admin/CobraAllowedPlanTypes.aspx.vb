''=================================================================================
'' Purpose :  Cobra Allowed Plan Types(ex.HRAPLUS, HRA AGGREGATE PLAN)

'' Who               When           What
''--------           ---------      -----------------------------------------------
''Santhi             19-Sep-14      Initial
''Bala               16-Sep-15      Added in OnClientKeyPressing for (rcbPlanType) combo box.
''Shahithya          06-Oct-2015    Model Name = GeneralModel
''
''Santhi             02-Nov-2015    Set Row Selection
''Vignesh            12-Sep-2016    Added Stylesheet Link.
''
'' Ruba P           31-Jul-2019     Added orderby in rcbPlanType.
'' Rekha M          15-Sep-2020     Added orderby in rcbCobraPlanType.

''=================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Partial Class Admin_CobraAllowedPlanTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_sqlConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_CobraPlnTypInsertedCount As String = ""
    Dim l_CobraPlnTypUpdatedCount As String = ""
    Dim CobraName As String
    Dim ErrMsg As String = ""
    Dim l_CbrPlnID As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsCobraAllowedPlanTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "GeneralModel")
        edsPlanTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "GeneralModel")

        lblErrMsg.Text = ""
    End Sub

    Protected Sub lblCobraErrMsg_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim lblCobraErrMsg As Label = TryCast(sender, Label)
        If CobraName <> "" Then
            lblCobraErrMsg.Text = String.Format("{0} - Cobra Allowed Plan Types already exists.", CobraName)
        Else
            lblCobraErrMsg.Text = ""
        End If
    End Sub

    Protected Sub rgCbrPlnTyp_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCbrPlnTyp.ItemCommand

        If e.CommandName = "Update" Then
            edsCobraAllowedPlanTypes.UpdateParameters("CBR_PLN_TYP_ID").DefaultValue = TryCast(e.Item.FindControl("rcbCobraPlanTypes"), RadComboBox).SelectedValue
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_CbrPlnID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CBR_PLN_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_CbrPlnID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgCbrPlnTyp.ClientSettings.Selecting.AllowRowSelect = False
            rgCbrPlnTyp.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgCbrPlnTyp.ClientSettings.Selecting.AllowRowSelect = True
        End If
        If e.CommandName = "ShowFilter" Then
            rgCbrPlnTyp.AllowFilteringByColumn = True
            TryCast(rgCbrPlnTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCbrPlnTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgCbrPlnTyp.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCbrPlnTyp.AllowFilteringByColumn = False
            ClearFilter(rgCbrPlnTyp)
            TryCast(rgCbrPlnTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCbrPlnTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgCbrPlnTyp.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgCbrPlnTyp)
            rgCbrPlnTyp.Rebind()
            rgCbrPlnTyp.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgCbrPlnTyp.Rebind()
        End If
    End Sub

    Protected Sub rgCbrPlnTyp_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCbrPlnTyp.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgCbrPlnTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)

            If rgCbrPlnTyp.EditIndexes.Count > 0 Or rgCbrPlnTyp.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                lnkinsbtn.Text = "Edit Cobra Allowed Plan Type : " + DataBinder.Eval(e.Item.DataItem, "PLAN_TYPES.PLN_TYP_CODE").ToString
                lnkinsbtn.OnClientClick = "return false"
                lnkinsbtn.Style.Add("Cursor", "default")
            ElseIf e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format(" return confirm('Are you sure want to delete the CobraAllowedplanType - {0}?');", TryCast(dataitem.FindControl("lblPlnTypCode"), Label).Text)
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                lnkinsbtn.Text = "Add Cobra Allowed Plan Type"
                lnkinsbtn.OnClientClick = "return false"
                lnkinsbtn.Style.Add("Cursor", "default")
            End If
        End If
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgCbrPlnTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide edit and delete button while editing
            If rgCbrPlnTyp.EditIndexes.Count > 0 Or rgCbrPlnTyp.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linInsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linInsBtn.Text = "Edit Cobra Allowed Plan Type : " + DataBinder.Eval(e.Item.DataItem, "PLAN_TYPES.PLN_TYP_CODE").ToString
                linInsBtn.OnClientClick = "return false"
                linInsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linkinsBtn.Text = "Add Cobra Allowed Plan Type"
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("Cursor", "default")

            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCbrPlnTyp.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCbrPlnTyp.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rcbPlanType_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        Try
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            Dim query As String = "SELECT description FROM plan_types WHERE pln_typ_id=" & sender.SelectedValue.ToString & " "
            cmd = New OracleCommand(query, con)
            sender.NamingContainer.FindControl("lblCbPlnDesc").Text = cmd.ExecuteScalar.ToString
        Catch ex As Exception
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub edsCobraAllowedPlanTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCobraAllowedPlanTypes.Inserted
        If e.Exception Is Nothing Then
            l_CbrPlnID = TryCast(e.Entity, GeneralModel.COBRA_ALLOWED_PLAN_TYPES).CBR_PLN_ID
        End If
    End Sub

    Protected Sub edsCobraAllowedPlanTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCobraAllowedPlanTypes.Selecting

        If rgCbrPlnTyp.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgCbrPlnTyp, e.DataSource.Where).ToUpper
        End If


    End Sub

    Protected Sub edsCobraAllowedPlanTypes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCobraAllowedPlanTypes.Updated
        If e.Exception Is Nothing Then
            l_CbrPlnID = TryCast(e.Entity, GeneralModel.COBRA_ALLOWED_PLAN_TYPES).CBR_PLN_ID
        End If
    End Sub



    Protected Sub rgCbrPlnTyp_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCbrPlnTyp.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCbrPlnTyp_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCbrPlnTyp.ItemInserted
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

    Protected Sub rgCbrPlnTyp_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCbrPlnTyp.ItemUpdated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCbrPlnTyp_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCbrPlnTyp.PreRender
        If rgCbrPlnTyp.AllowFilteringByColumn Then
            TryCast(rgCbrPlnTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCbrPlnTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCbrPlnTyp.AllowFilteringByColumn Then
            TryCast(rgCbrPlnTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCbrPlnTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCbrPlnTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    Protected Sub ClearFilter(ByVal filtergrid As RadGrid)
        For Each col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf col Is GridTemplateColumn Then
                Dim Clumn As GridTemplateColumn = TryCast(col, GridTemplateColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgCbrPlnTyp.MasterTableView.GetColumn("PLAN_TYPES.PLN_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgCbrPlnTyp.MasterTableView.GetColumn("PLAN_TYPES1.PLN_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgCbrPlnTyp.MasterTableView.GetColumn("PLAN_TYPES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class


