'========================================================================
' Purpose : Notes Types
''=======================================================================
''=======================================================================
'    Who                     When           What
''--------                  -------        ----------------------
''   Saranya                18-Aug-14      Initial 
''
''   Saravanan Thangaraj    02-Nov-2015    implemented Show filter and Filter insensitive Implemented
''=======================================================================
'' Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''  Uma            14-Jul-2015      Functionalities & Alignments    
''  Bala           16-Sep-2015      Added in OnClientKeyPressing for (rcbNoteActionType) combo box.
''  Shahithya      06-Oct-2015      Model Name = GeneralModel
''  Vignesh        12-Sep-2016      Added Stylesheet Link.
''  Dhamu          13-Jun-2018      Audit Notes Type added
'' Mohanapriya      26-Jun-2018     Changed the condition for Audit Notes Type
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_NotesTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim NTkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsNoteTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "GeneralModel")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgNotesTypes.MasterTableView.GetColumn("NOT_TYPE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgNotesTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgNotesTypes.MasterTableView.GetColumn("NOT_ACTION_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgNotesTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgNotesTypes.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                NTkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("NOT_TYPE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            NTkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgNotesTypes.AllowFilteringByColumn = True
            TryCast(rgNotesTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgNotesTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgNotesTypes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgNotesTypes.AllowFilteringByColumn = False
            NotesTypesClearFilter(rgNotesTypes)
            TryCast(rgNotesTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgNotesTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgNotesTypes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            NotesTypesClearFilter(rgNotesTypes)
            rgNotesTypes.Rebind()
            rgNotesTypes.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgNotesTypes.Rebind()
        End If

    End Sub

    Protected Sub rgNotesTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgNotesTypes.ItemDataBound
     
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgNotesTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide edit and delete button while editing
            If rgNotesTypes.EditIndexes.Count > 0 Or rgNotesTypes.MasterTableView.IsItemInserted Then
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
                linInsBtn.Text = "Edit Notes Type : " + DataBinder.Eval(e.Item.DataItem, "NOT_TYPE_CODE").ToString
                linInsBtn.OnClientClick = "return false"
                linInsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linkinsBtn.Text = "Add Notes Type"
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("Cursor", "default")

            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgNotesTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("NOT_TYPE_CODE").FindControl("rtbNoteType"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgNotesTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("NOT_TYPE_CODE").FindControl("rtbNoteType"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub


    Protected Sub rgNotesTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgNotesTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgNotesTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgNotesTypes.ItemInserted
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

    Protected Sub rgNotesTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgNotesTypes.ItemUpdated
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

    Protected Sub edsNoteTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsNoteTypes.Inserted
        If e.Exception Is Nothing Then
            NTkey = DirectCast(e.Entity, GeneralModel.NOTES_TYPES).NOT_TYPE_ID
        End If
    End Sub

    Protected Sub edsNoteTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsNoteTypes.Selecting
        If e.DataSource.Where <> String.Empty Then
            If rgNotesTypes.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgNotesTypes, e.DataSource.Where).ToUpper
            End If
        End If

    End Sub

    Protected Sub edsNoteTypes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsNoteTypes.Updated
        If e.Exception Is Nothing Then
            NTkey = DirectCast(e.Entity, GeneralModel.NOTES_TYPES).NOT_TYPE_ID
        End If
    End Sub

    Protected Sub rgNotesTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgNotesTypes.PreRender
        If NTkey = "" Then
            If rgNotesTypes.Items.Count > 0 And rgNotesTypes.EditIndexes.Count = 0 And Not rgNotesTypes.MasterTableView.IsItemInserted And rgNotesTypes.SelectedIndexes.Count = 0 Then
                rgNotesTypes.Items(0).Selected = True
                rgNotesTypes.SelectedIndexes.Add(0)
                rgNotesTypes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgNotesTypes.MasterTableView.FindItemByKeyValue("NOT_TYPE_ID", Convert.ToInt32(NTkey)) IsNot Nothing Then
                rgNotesTypes.MasterTableView.FindItemByKeyValue("NOT_TYPE_ID", Convert.ToInt32(NTkey)).Selected = True
            End If
        End If

        If rgNotesTypes.AllowFilteringByColumn Then
            TryCast(rgNotesTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgNotesTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgNotesTypes.AllowFilteringByColumn Then
            TryCast(rgNotesTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgNotesTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgNotesTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub NotesTypesClearFilter(ByVal filtergrid As RadGrid)
        For Each Altcol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Altcol Is GridTemplateColumn Then
                Dim AltkeyClumn As GridTemplateColumn = TryCast(Altcol, GridTemplateColumn)
                AltkeyClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
