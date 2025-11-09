'========================================================================
' Purpose : Procedure Codes
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
''   Saranya       16-Oct-14      Initial 
''  
''=======================================================================
'' Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''  Uma            23-Jul-2015    Functionalities & Alignments
''  Ramsekar       16-Sep-2015    Added OnClientKeyPressing for ComboBox  
''  Revathy        06-Oct-15      Made Change of Admin Model in to AdmClaimCodeModel
''  Ramsekar.K     14-Jun-2016    Revisit Page.   
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_ProcedureCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim PCkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsProcedureCode.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimCodeModel")
    End Sub

    Protected Sub rgProcedureCode_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgProcedureCode.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PCkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PRC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PCkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgProcedureCode.AllowFilteringByColumn = True
            ClearFilterExpression(rgProcedureCode)
            rgProcedureCode.Rebind()
            TryCast(rgProcedureCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgProcedureCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgProcedureCode.AllowFilteringByColumn = False
            rgProcedureCode.Rebind()
            TryCast(rgProcedureCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgProcedureCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgProcedureCode)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgProcedureCode)
            rgProcedureCode.AllowFilteringByColumn = False
            rgProcedureCode.Rebind()
        End If
    End Sub

    Protected Sub rgProcedureCode_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgProcedureCode.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgProcedureCode.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgProcedureCode.EditIndexes.Count > 0 Or rgProcedureCode.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditProcedureCode").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteProcedureCode").Controls(0), ImageButton).Visible = False
                End If
            End If

            ' hide add new record button and show edit imagebutton.
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Procedure Code : " + DataBinder.Eval(e.Item.DataItem, "PRC_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ' hide add new record button and show add imagebutton.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgProcedureCode.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("PRC_CODE").FindControl("rtbPrccode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgProcedureCode.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("PRC_CODE").FindControl("rtbPrccode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgProcedureCode_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgProcedureCode.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgProcedureCode_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgProcedureCode.ItemInserted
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

    Protected Sub rgProcedureCode_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgProcedureCode.ItemUpdated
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

    Protected Sub edsProcedureCode_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProcedureCode.Inserted
        If e.Exception Is Nothing Then
            PCkey = DirectCast(e.Entity, AdmClaimCodeModel.PROCEDURE_CODES).PRC_ID
        End If
    End Sub

    Protected Sub edsProcedureCode_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsProcedureCode.Selecting
        If rgProcedureCode.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgProcedureCode, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsProcedureCode_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProcedureCode.Updated
        If e.Exception Is Nothing Then
            PCkey = DirectCast(e.Entity, AdmClaimCodeModel.PROCEDURE_CODES).PRC_ID
        End If
    End Sub

    Protected Sub rgProcedureCode_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgProcedureCode.PreRender
        If PCkey = "" Then
            If rgProcedureCode.Items.Count > 0 And rgProcedureCode.EditIndexes.Count = 0 And Not rgProcedureCode.MasterTableView.IsItemInserted And rgProcedureCode.SelectedIndexes.Count = 0 Then
                rgProcedureCode.Items(0).Selected = True
                rgProcedureCode.SelectedIndexes.Add(0)
            End If
        Else
            If rgProcedureCode.MasterTableView.FindItemByKeyValue("PRC_ID", Convert.ToInt32(PCkey)) IsNot Nothing Then
                rgProcedureCode.MasterTableView.FindItemByKeyValue("PRC_ID", Convert.ToInt32(PCkey)).Selected = True
            End If
        End If

        If rgProcedureCode.EditIndexes.Count = 1 Or rgProcedureCode.MasterTableView.IsItemInserted Then
            rgProcedureCode.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgProcedureCode.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgProcedureCode.AllowFilteringByColumn Then
            TryCast(rgProcedureCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgProcedureCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgProcedureCode.AllowFilteringByColumn Then
            TryCast(rgProcedureCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgProcedureCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgProcedureCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Admin_ProcedureCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgProcedureCode.MasterTableView.GetColumn("PRC_CODE").CurrentFilterValue = "" Then
            rgProcedureCode.MasterTableView.GetColumn("PRC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProcedureCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgProcedureCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub
   
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProcedureCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProcedureCol Is GridTemplateColumn Then
                Dim ProcedureClmn As GridTemplateColumn = TryCast(ProcedureCol, GridTemplateColumn)
                ProcedureClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
