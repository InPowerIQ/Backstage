'========================================================================
' Purpose : To enter U and C Schedule Codes
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
''   Saranya       16-Oct-14      Initial 
'' 
''  Revathy       02-Nov-2015    Changes for show,hide filters.
''=======================================================================
'' Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''  Uma            24-Jul-2015    Functionalities & Alignments
''  Ramsekar       18-Sep-2015    Combobox Changes and Enterkey Restriction  
'  Yogesh        10-Oct-2015    Changed the entity container name.
'' Malathy      14-Jun-2016         Revisit
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_UandCSchedules
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim UCSkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsSchdules.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimCodeModel")
        edsUandCSource.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimCodeModel")
    End Sub

    Protected Sub rgUandCSchedules_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgUandCSchedules.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                UCSkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SCH_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            UCSkey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgUandCSchedules.AllowFilteringByColumn = False
            ClearFilterExpression(rgUandCSchedules)
            rgUandCSchedules.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgUandCSchedules.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgUandCSchedules.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgUandCSchedules.AllowFilteringByColumn = True
            ClearFilterExpression(rgUandCSchedules)
            rgUandCSchedules.Rebind()
            TryCast(rgUandCSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgUandCSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgUandCSchedules.AllowFilteringByColumn = False
            rgUandCSchedules.Rebind()
            TryCast(rgUandCSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgUandCSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgUandCSchedules)
        End If
    End Sub

    Protected Sub rgUandCSchedules_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgUandCSchedules.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgUandCSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgUandCSchedules.EditIndexes.Count > 0 Or rgUandCSchedules.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("UandCSchedulesEdit").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("UandCSchedulesDelete").Controls(0), ImageButton).Visible = False
                End If
            End If
            ' hide add new record button and show edit imagebutton.
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddSchedules As LinkButton = DirectCast(cmdItem.FindControl("lnkAddSchedules"), LinkButton)
                lnkAddSchedules.Text = "Edit U and C Schedule Code : " + DataBinder.Eval(e.Item.DataItem, "SCH_CODE").ToString
                lnkAddSchedules.OnClientClick = "return false"
                lnkAddSchedules.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
            End If

            ' hide add new record button and show add imagebutton.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                Dim lnkAddSchedules As LinkButton = DirectCast(cmdItem.FindControl("lnkAddSchedules"), LinkButton)
                lnkAddSchedules.OnClientClick = "return false"
                lnkAddSchedules.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgUandCSchedules.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem("SCH_CODE").FindControl("rtbSCHCode"), RadTextBox).Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgUandCSchedules.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem("SCH_CODE").FindControl("rtbSCHCode"), RadTextBox).Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgUandCSchedules_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgUandCSchedules.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgUandCSchedules_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgUandCSchedules.ItemInserted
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

    Protected Sub rgUandCSchedules_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgUandCSchedules.ItemUpdated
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

    Protected Sub edsSchdules_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSchdules.Inserted
        If e.Exception Is Nothing Then
            UCSkey = DirectCast(e.Entity, AdmClaimCodeModel.SCHEDULES).SCH_ID
        End If
    End Sub

    Protected Sub edsSchdules_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSchdules.Selecting
        If rgUandCSchedules.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgUandCSchedules, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsSchdules_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSchdules.Updated
        If e.Exception Is Nothing Then
            UCSkey = DirectCast(e.Entity, AdmClaimCodeModel.SCHEDULES).SCH_ID
        End If
    End Sub

    Protected Sub rgUandCSchedules_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgUandCSchedules.PreRender
        If UCSkey = "" Then
            If rgUandCSchedules.Items.Count > 0 And rgUandCSchedules.EditIndexes.Count = 0 And Not rgUandCSchedules.MasterTableView.IsItemInserted And rgUandCSchedules.SelectedIndexes.Count = 0 Then
                rgUandCSchedules.Items(0).Selected = True
                rgUandCSchedules.SelectedIndexes.Add(0)
                rgUandCSchedules.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgUandCSchedules.MasterTableView.FindItemByKeyValue("SCH_ID", Convert.ToInt32(UCSkey)) IsNot Nothing Then
                rgUandCSchedules.MasterTableView.FindItemByKeyValue("SCH_ID", Convert.ToInt32(UCSkey)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgUandCSchedules.AllowFilteringByColumn Then
                TryCast(rgUandCSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgUandCSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgUandCSchedules.AllowFilteringByColumn Then
                TryCast(rgUandCSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgUandCSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgUandCSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Public Sub ClearFilterExpression(filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgUandCSchedules.MasterTableView.GetColumn("SCH_CODE").CurrentFilterValue = "" Then
            rgUandCSchedules.MasterTableView.GetColumn("SCH_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgUandCSchedules.MasterTableView.GetColumn("PERCENTILE").CurrentFilterValue = "" Then
            rgUandCSchedules.MasterTableView.GetColumn("PERCENTILE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgUandCSchedules.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgUandCSchedules.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgUandCSchedules.MasterTableView.GetColumn("U_C_SOURCES.UCS_CODE").CurrentFilterValue = "" Then
            rgUandCSchedules.MasterTableView.GetColumn("U_C_SOURCES.UCS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgUandCSchedules.MasterTableView.GetColumn("SDESCRIPTION").CurrentFilterValue = "" Then
            rgUandCSchedules.MasterTableView.GetColumn("SDESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
