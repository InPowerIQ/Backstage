'========================================================================
' Purpose : Pre-Cert Reason Codes
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
''   Saranya       10-Oct-14      Initial 
''  
''=======================================================================
'' Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''  Uma            24-Jul-2015    Functionalities & Alignments  
''
''  Revathy        25-Aug-2015   Changes Made For Connection String
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_PreCertContactTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim PRCkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsPreReasonCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminModel")

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgPreReasonCodes.MasterTableView.GetColumn("PRE_REA_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPreReasonCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgPreReasonCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPreReasonCodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PRCkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PRE_REA_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PRCkey = ""
        End If
    End Sub
    Protected Sub rgPreReasonCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPreReasonCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPreReasonCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            Dim imgEdit As ImageButton = TryCast(dataItem("editPreReasonCodes").Controls(0), ImageButton)
            If rgPreReasonCodes.EditIndexes.Count > 0 Or rgPreReasonCodes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("deletePreReasonCodes").Controls(0), ImageButton).Visible = False
                End If
            End If
            ' hide add new record button and show edit reason code linkbutton.
            If e.Item.IsInEditMode Or rgPreReasonCodes.EditIndexes.Count > 0 Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Pre-Cert Reason Code : " + DataBinder.Eval(e.Item.DataItem, "PRE_REA_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
            ' hide add new record button and show add reason code linkbutton.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add New Pre-Cert Reason Codes "
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPreReasonCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbPreReaCode As RadTextBox = TryCast(edititem("PRE_REA_CODE").FindControl("rtbPreReaCode"), RadTextBox)
                rtbPreReaCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPreReasonCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbPreReaCode As RadTextBox = TryCast(edititem("PRE_REA_CODE").FindControl("rtbPreReaCode"), RadTextBox)
                rtbPreReaCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgPreReasonCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPreReasonCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPreReasonCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPreReasonCodes.ItemInserted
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

    Protected Sub rgPreReasonCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPreReasonCodes.ItemUpdated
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


    Protected Sub edsPreReasonCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPreReasonCodes.Inserted
        If e.Exception Is Nothing Then
            PRCkey = DirectCast(e.Entity, AdminModel.PRE_REASON_CODES).PRE_REA_ID
        End If
    End Sub

    Protected Sub edsPreReasonCodes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPreReasonCodes.Updated
        If e.Exception Is Nothing Then
            PRCkey = DirectCast(e.Entity, AdminModel.PRE_REASON_CODES).PRE_REA_ID
        End If
    End Sub

    Protected Sub rgPreReasonCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPreReasonCodes.PreRender
        If PRCkey = "" Then
            If rgPreReasonCodes.Items.Count > 0 And rgPreReasonCodes.EditIndexes.Count = 0 And Not rgPreReasonCodes.MasterTableView.IsItemInserted And rgPreReasonCodes.SelectedIndexes.Count = 0 Then
                rgPreReasonCodes.Items(0).Selected = True
                rgPreReasonCodes.SelectedIndexes.Add(0)
                rgPreReasonCodes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgPreReasonCodes.MasterTableView.FindItemByKeyValue("PRE_REA_ID", Convert.ToInt32(PRCkey)) IsNot Nothing Then
                rgPreReasonCodes.MasterTableView.FindItemByKeyValue("PRE_REA_ID", Convert.ToInt32(PRCkey)).Selected = True
            End If
        End If
    End Sub
End Class
