'========================================================================
' Purpose : Occurence Codes
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
''   Saranya       16-Oct-14      Initial 
''  
''   Revathy       06-Oct-15     Made Change of Admin Model in to AdmClaimCodeModel
''
''   Bala          02-Nov-2015   Done changes for case sensitivity in entity grid filter, commanditemtemplate alignment. 
''=======================================================================
'' Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''  Uma            23-Jul-2015    Functionalities & Alignments   
''  Ramsekar.K     13-Jun-2016    Revisit Page.   
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_OccurenceCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim OCkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsOccurenceCode.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimCodeModel")
    End Sub

    Protected Sub rgOccurenceCode_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgOccurenceCode.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                OCkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("OCC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            OCkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgOccurenceCode.AllowFilteringByColumn = True
            ClearFilterExpression(rgOccurenceCode)
            TryCast(rgOccurenceCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOccCodeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOccurenceCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOccCodeShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgOccurenceCode.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgOccurenceCode.AllowFilteringByColumn = False
            rgOccurenceCode.Rebind()
            TryCast(rgOccurenceCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOccCodeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOccurenceCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOccCodeShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgOccurenceCode)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgOccurenceCode)
            rgOccurenceCode.AllowFilteringByColumn = False
            rgOccurenceCode.Rebind()
        End If
    End Sub

    Protected Sub ClearFilterExpression(ByVal filtergrid As RadGrid)
        For Each OccCodeCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf OccCodeCol Is GridTemplateColumn Then
                Dim OccCodeClmn As GridTemplateColumn = TryCast(OccCodeCol, GridTemplateColumn)
                OccCodeClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgOccurenceCode_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgOccurenceCode.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgOccurenceCode.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgOccurenceCode.EditIndexes.Count > 0 Or rgOccurenceCode.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("OccurenceCodeEdit").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("OccurenceCodeDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            ' hide add new record button.
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Occurence Code : " + DataBinder.Eval(e.Item.DataItem, "OCC_CODE").ToString
                DirectCast(cmdItem.FindControl("lnkOccCodeShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkOccCodeClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkOccCodeClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkOccCodeShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgOccurenceCode.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("OCC_CODE").FindControl("rtbOccCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgOccurenceCode.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("OCC_CODE").FindControl("rtbOccCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgOccurenceCode_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgOccurenceCode.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgOccurenceCode_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgOccurenceCode.ItemInserted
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

    Protected Sub rgOccurenceCode_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgOccurenceCode.ItemUpdated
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

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgOccurenceCode.MasterTableView.GetColumn("OCC_CODE").CurrentFilterValue = "" Then
            rgOccurenceCode.MasterTableView.GetColumn("OCC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgOccurenceCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgOccurenceCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsOccurenceCode_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsOccurenceCode.Inserted
        If e.Exception Is Nothing Then
            OCkey = DirectCast(e.Entity, AdmClaimCodeModel.OCCURENCE_CODES).OCC_ID
        End If
    End Sub

    Protected Sub edsOccurenceCode_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsOccurenceCode.Selecting
        If rgOccurenceCode.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgOccurenceCode, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsOccurenceCode_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsOccurenceCode.Updated
        If e.Exception Is Nothing Then
            OCkey = DirectCast(e.Entity, AdmClaimCodeModel.OCCURENCE_CODES).OCC_ID
        End If
    End Sub

    Protected Sub rgOccurenceCode_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgOccurenceCode.PreRender
        If OCkey = "" Then
            If rgOccurenceCode.Items.Count > 0 And rgOccurenceCode.EditIndexes.Count = 0 And Not rgOccurenceCode.MasterTableView.IsItemInserted And rgOccurenceCode.SelectedIndexes.Count = 0 Then
                rgOccurenceCode.Items(0).Selected = True
                rgOccurenceCode.SelectedIndexes.Add(0)
            End If
        Else
            If rgOccurenceCode.MasterTableView.FindItemByKeyValue("OCC_ID", Convert.ToInt32(OCkey)) IsNot Nothing Then
                rgOccurenceCode.MasterTableView.FindItemByKeyValue("OCC_ID", Convert.ToInt32(OCkey)).Selected = True
            End If
        End If

        If rgOccurenceCode.EditIndexes.Count = 1 Or rgOccurenceCode.MasterTableView.IsItemInserted Then
            rgOccurenceCode.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgOccurenceCode.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgOccurenceCode.AllowFilteringByColumn Then
            TryCast(rgOccurenceCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOccCodeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOccurenceCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOccCodeShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgOccurenceCode.AllowFilteringByColumn Then
            TryCast(rgOccurenceCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOccCodeShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgOccurenceCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOccCodeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOccurenceCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOccCodeClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
