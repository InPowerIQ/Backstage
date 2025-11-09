'========================================================================
' Purpose : Email Alert Types
''=======================================================================
''=======================================================================
'    Who                       When           What
''--------                    -------        ----------------------
''   Saranya                21-Aug-14       Initial 
''
''   Saravanan Thangaraj    02-Nov-2015     implemented Show filter and Filter insensitive Implemented
''=======================================================================
'' Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''  Uma            22-Jul-2015    Functionalities & Alignments       
''  Shahithya      06-Oct-2015    Model Name = GeneralModel
''  Vignesh        12-Sep-2016    Added Stylesheet Link.
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_EmailAlertTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim ETkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsAlertTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "GeneralModel")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgAlertTypes.MasterTableView.GetColumn("ALR_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAlertTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgAlertTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAlertTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ETkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ALR_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ETkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgAlertTypes.AllowFilteringByColumn = True
            TryCast(rgAlertTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAlertTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAlertTypes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAlertTypes.AllowFilteringByColumn = False
            ClearFilter(rgAlertTypes)
            TryCast(rgAlertTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAlertTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgAlertTypes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgAlertTypes)
            rgAlertTypes.Rebind()
            rgAlertTypes.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgAlertTypes.Rebind()
        End If
    End Sub

    Protected Sub rgAlertTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAlertTypes.ItemDataBound
     
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgAlertTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide edit and delete button while editing
            If rgAlertTypes.EditIndexes.Count > 0 Or rgAlertTypes.MasterTableView.IsItemInserted Then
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
                linInsBtn.Text = "Edit Email Alert Type : " + DataBinder.Eval(e.Item.DataItem, "ALR_TYP_CODE").ToString
                linInsBtn.OnClientClick = "return false"
                linInsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linkinsBtn.Text = "Add Email Alert Types"
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("Cursor", "default")

            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAlertTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ALR_TYP_CODE").FindControl("rtbAlertTypes"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAlertTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ALR_TYP_CODE").FindControl("rtbAlertTypes"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgAlertTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAlertTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAlertTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAlertTypes.ItemInserted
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

    Protected Sub rgAlertTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAlertTypes.ItemUpdated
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


    Protected Sub edsAlertTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAlertTypes.Inserted
        If e.Exception Is Nothing Then
            ETkey = DirectCast(e.Entity, GeneralModel.EMAIL_ALERT_TYPES).ALR_TYP_ID
        End If
    End Sub

    Protected Sub edsAlertTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAlertTypes.Selecting
        If e.DataSource.Where <> String.Empty Then
            If rgAlertTypes.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgAlertTypes, e.DataSource.Where).ToUpper
            End If
        End If

    End Sub

    Protected Sub edsAlertTypes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAlertTypes.Updated
        If e.Exception Is Nothing Then
            ETkey = DirectCast(e.Entity, GeneralModel.EMAIL_ALERT_TYPES).ALR_TYP_ID
        End If
    End Sub

    Protected Sub rgAlertTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAlertTypes.PreRender
        If ETkey = "" Then
            If rgAlertTypes.Items.Count > 0 And rgAlertTypes.EditIndexes.Count = 0 And Not rgAlertTypes.MasterTableView.IsItemInserted And rgAlertTypes.SelectedIndexes.Count = 0 Then
                rgAlertTypes.Items(0).Selected = True
                rgAlertTypes.SelectedIndexes.Add(0)
                rgAlertTypes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgAlertTypes.MasterTableView.FindItemByKeyValue("ALR_TYP_ID", Convert.ToInt32(ETkey)) IsNot Nothing Then
                rgAlertTypes.MasterTableView.FindItemByKeyValue("ALR_TYP_ID", Convert.ToInt32(ETkey)).Selected = True
            End If
        End If

        If rgAlertTypes.AllowFilteringByColumn Then
            TryCast(rgAlertTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAlertTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAlertTypes.AllowFilteringByColumn Then
            TryCast(rgAlertTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAlertTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAlertTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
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

    Protected Sub Admin_EmailAlertTypes_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
