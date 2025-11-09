'========================================================================
' Purpose : ASO Service Status
''=======================================================================
''=======================================================================
'    Who               When                  What
''--------           -------------        ----------------------
'' Anupriya           04-Dec-14             Initial 
''   
''Anupriya           24-Aug-2015           Changed Connectionstring
''Sethupathi          07-oct-2015          AdminASOModel
''Ramsekar.K          02-Nov-2015          Filter Condition. - All Cases. 
''Palani R            27-Jun-2016          Revisit
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Admin_ASOServiceStatus
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim ASO_Srv_Sta_id As String
    Dim StatusCode As String
  
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsASOServiceStatus.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminASOModel")

    End Sub

    Protected Sub rgASOServiceStatus_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgASOServiceStatus.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ASO_Srv_Sta_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ASO_SRV_STA_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ASO_Srv_Sta_id = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgASOServiceStatus.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgASOServiceStatus.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgASOServiceStatus.AllowFilteringByColumn = True
            ClearFilterExpression(rgASOServiceStatus)
            rgASOServiceStatus.Rebind()
            TryCast(rgASOServiceStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgASOServiceStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgASOServiceStatus.AllowFilteringByColumn = False
            rgASOServiceStatus.Rebind()
            TryCast(rgASOServiceStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgASOServiceStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgASOServiceStatus)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgASOServiceStatus)
            rgASOServiceStatus.AllowFilteringByColumn = False
            rgASOServiceStatus.Rebind()
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ASOServiceTypeCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ASOServiceTypeCol Is GridTemplateColumn Then
                Dim ASOServiceTypeClmn As GridTemplateColumn = TryCast(ASOServiceTypeCol, GridTemplateColumn)
                ASOServiceTypeClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgASOServiceStatus_ItemDataBound(ByVal sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgASOServiceStatus.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgASOServiceStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("ASOEditStatus").Controls(0), ImageButton)

            ''To hide edit and delete button  while editing
            If rgASOServiceStatus.EditIndexes.Count > 0 Or rgASOServiceStatus.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("columnDeleteStatus").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkASOServiceStatus"), LinkButton).Text = "Edit ASO Status : " + DataBinder.Eval(e.Item.DataItem, "ASO_STATUS_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkASOServiceStatus As LinkButton = DirectCast(cmdItem.FindControl("lnkASOServiceStatus"), LinkButton)
                lnkASOServiceStatus.OnClientClick = "return false"
                lnkASOServiceStatus.Style.Add("Cursor", "default")
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkASOServiceStatus As LinkButton = DirectCast(cmdItem.FindControl("lnkASOServiceStatus"), LinkButton)
                lnkASOServiceStatus.OnClientClick = "return false"
                lnkASOServiceStatus.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgASOServiceStatus.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(e.Item.FindControl("rtbStatus"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgASOServiceStatus.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(e.Item.FindControl("rtbStatus"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub edsASOServiceStatus_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsASOServiceStatus.Inserted
        If e.Exception Is Nothing Then
            ASO_Srv_Sta_id = TryCast(e.Entity, AdminASOModel.ASO_SERVICE_STATUS).ASO_SRV_STA_ID
        End If
    End Sub

    Protected Sub edsASOServiceStatus_Inserting(ByVal sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsASOServiceStatus.Inserting
        If e.Exception Is Nothing Then
            Dim StatusCode = TryCast(e.Entity, AdminASOModel.ASO_SERVICE_STATUS)
            If StatusCode IsNot Nothing Then
                StatusCode.ASO_STATUS_CODE = StatusCode.ASO_STATUS_CODE.Trim.ToUpper
            End If
        End If
    End Sub

    Protected Sub edsASOServiceStatus_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsASOServiceStatus.Selecting
        If rgASOServiceStatus.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgASOServiceStatus, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsASOServiceStatus_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsASOServiceStatus.Updated
        If e.Exception Is Nothing Then
            ASO_Srv_Sta_id = TryCast(e.Entity, AdminASOModel.ASO_SERVICE_STATUS).ASO_SRV_STA_ID
        End If
    End Sub

    Protected Sub edsASOServiceStatus_Updating(ByVal sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsASOServiceStatus.Updating
        Dim StatusCode = TryCast(e.Entity, AdminASOModel.ASO_SERVICE_STATUS)
        If StatusCode IsNot Nothing Then
            StatusCode.ASO_STATUS_CODE = StatusCode.ASO_STATUS_CODE.Trim.ToUpper
        End If
    End Sub

    Protected Sub rgASOServiceStatus_ItemDeleted(ByVal sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgASOServiceStatus.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgASOServiceStatus_ItemInserted(ByVal sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgASOServiceStatus.ItemInserted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgASOServiceStatus_ItemUpdated(ByVal sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgASOServiceStatus.ItemUpdated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgASOServiceStatus.MasterTableView.GetColumn("ASO_STATUS_CODE").CurrentFilterValue = "" Then
            rgASOServiceStatus.MasterTableView.GetColumn("ASO_STATUS_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgASOServiceStatus.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgASOServiceStatus.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgASOServiceStatus_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgASOServiceStatus.PreRender
        If ASO_Srv_Sta_id = "" Then
            If rgASOServiceStatus.MasterTableView.Items.Count <> 0 And rgASOServiceStatus.MasterTableView.IsItemInserted <> True Then
                If rgASOServiceStatus.SelectedIndexes.Count = 0 And rgASOServiceStatus.EditIndexes.Count = 0 Then
                    rgASOServiceStatus.SelectedIndexes.Add(0)
                    rgASOServiceStatus.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgASOServiceStatus.MasterTableView.FindItemByKeyValue("ASO_SRV_STA_ID", Convert.ToInt32(ASO_Srv_Sta_id)) IsNot Nothing Then
                rgASOServiceStatus.MasterTableView.FindItemByKeyValue("ASO_SRV_STA_ID", Convert.ToInt32(ASO_Srv_Sta_id)).Selected = True
            End If
        End If

        If rgASOServiceStatus.AllowFilteringByColumn Then
            TryCast(rgASOServiceStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgASOServiceStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgASOServiceStatus.AllowFilteringByColumn Then
            TryCast(rgASOServiceStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgASOServiceStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgASOServiceStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Admin_ASOServiceStatus_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
