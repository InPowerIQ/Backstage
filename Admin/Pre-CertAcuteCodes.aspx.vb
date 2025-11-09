'========================================================================
''Purpose : To add Pre-Cert Acute Codes 

''Who             When           What
''--------        -------        ----------------------
''Shahithya       09-Oct-14      Initial   
''=======================================================================
' Grid Used
' 1. rgPrAtCode  - EntityDataSource - edsPreAtCodes
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_Pre_CertAcuteCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_PreAcuteCde As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsPreAtCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminModel")
    End Sub

    Protected Sub rgPrAtCode_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPrAtCode.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_PreAcuteCde = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PRE_ACU_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_PreAcuteCde = ""
        End If
    End Sub

    Protected Sub rgPrAtCode_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPrAtCode.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPrAtCode.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("PrAtCdEdit").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgPrAtCode.EditIndexes.Count > 0 Or rgPrAtCode.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("PrAtCdDetColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Pre-Cert Acute Code : " + DataBinder.Eval(e.Item.DataItem, "PRE_ACU_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Pre-Cert Acute Code"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPrAtCode.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbPrAtCd"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPrAtCode.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbPrAtCd"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgPrAtCode_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPrAtCode.ItemInserted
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

    Protected Sub rgPrAtCode_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPrAtCode.ItemUpdated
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

    Protected Sub rgPrAtCode_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPrAtCode.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgPrAtCode.MasterTableView.GetColumn("PRE_ACU_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPrAtCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub edsPreAtCodes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPreAtCodes.Inserted
        If e.Exception Is Nothing Then
            l_PreAcuteCde = TryCast(e.Entity, AdminModel.PRE_ACUTE_CODES).PRE_ACU_ID
        End If
    End Sub

    Protected Sub edsPreAtCodes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPreAtCodes.Updated
        If e.Exception Is Nothing Then
            l_PreAcuteCde = TryCast(e.Entity, AdminModel.PRE_ACUTE_CODES).PRE_ACU_ID
        End If
    End Sub

    Protected Sub rgPrAtCode_PreRender(sender As Object, e As System.EventArgs) Handles rgPrAtCode.PreRender
        If l_PreAcuteCde = "" Then
            If rgPrAtCode.MasterTableView.Items.Count <> 0 And rgPrAtCode.MasterTableView.IsItemInserted <> True Then
                If rgPrAtCode.SelectedIndexes.Count = 0 And rgPrAtCode.EditIndexes.Count = 0 Then
                    rgPrAtCode.SelectedIndexes.Add(0)
                    rgPrAtCode.MasterTableView.Items(0).Selected = True
                    rgPrAtCode.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgPrAtCode.MasterTableView.FindItemByKeyValue("PRE_ACU_ID", Convert.ToInt32(l_PreAcuteCde)) IsNot Nothing Then
                rgPrAtCode.MasterTableView.FindItemByKeyValue("PRE_ACU_ID", Convert.ToInt32(l_PreAcuteCde)).Selected = True
            End If
        End If
    End Sub
End Class
