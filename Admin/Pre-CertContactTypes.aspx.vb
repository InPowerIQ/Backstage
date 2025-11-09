'========================================================================
' Purpose : Pre-Cert Contact Types
''=======================================================================
''=======================================================================
' Who             When           What
''--------        -------        ----------------------
''Yogalakshmi     10-Oct-14      Initial 
''   
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_Pre_CertContactTypes
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection(ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString)
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim l_ContactTypeUpdateCount As String = ""
    Dim l_ContactTypeInsertCount As String = ""
    Dim ContactTypes As String
    Dim ContactErr As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsPreCertContactTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminModel")
        lblContactErrMsg.Text = ""
    End Sub
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgPreCertContactTypes.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgPreCertContactTypes.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith

    End Sub


    Protected Sub rgPreCertContactTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPreCertContactTypes.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPreCertContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            Dim imgEdit As ImageButton = TryCast(dataItem("PreCertContactTypesEdit").Controls(0), ImageButton)
            If rgPreCertContactTypes.EditIndexes.Count > 0 Or rgPreCertContactTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("CertContTypesDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            ' hide add new record button and show edit Pre-Cert Contact type
            If e.Item.IsInEditMode Or rgPreCertContactTypes.EditIndexes.Count > 0 Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Pre-Cert Contact Types " + DataBinder.Eval(e.Item.DataItem, "PRE_CON_TYP_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            ElseIf e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("CertContTypesDeleteColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure want to delete the Pre-Cert Contatc Type - {0}?');", TryCast(dataItem.FindControl("lblPreConTypeCode"), Label).Text)
            End If
            ' hide add new record button and show add Pre-Cert Contact type
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Pre-Cert Contact Types"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPreCertContactTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PRE_CON_TYP_CODE").FindControl("rtbConTypeCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPreCertContactTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PRE_CON_TYP_CODE").FindControl("rtbConTypeCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub
    Protected Sub edsPreCertContactTypes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPreCertContactTypes.Inserting
        Dim l_ContactTypes = TryCast(e.Entity, AdminModel.PRE_CERT_CONTACT_TYPES)
        If l_ContactTypes IsNot Nothing Then
            Try
                con.Open()
                Dim PreCertContTypesInsertedCount As String = "SELECT  " & _
                                                                              " COUNT(*) " & _
                                                              " FROM " & _
                                                                              " pre_cert_contact_types " & _
                                                              " WHERE " & _
                                                                              " PRE_CON_TYP_CODE = '" & l_ContactTypes.PRE_CON_TYP_CODE.Trim.ToUpper & "' "

                cmd = New OracleCommand(PreCertContTypesInsertedCount, con)
                l_ContactTypeInsertCount = cmd.ExecuteScalar()
                If l_ContactTypeInsertCount <> 0 Then
                    ContactErr = "Pre-Cert Contact Types already exists."
                    e.Cancel = True
                End If
            Catch ex As Exception
                lblContactErrMsg.Text = "Problem in saving Pre-Cert Contact Types.Please contact Administrator."
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub edsPreCertContactTypes_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPreCertContactTypes.Updating
        Dim l_ContactTypes = TryCast(e.Entity, AdminModel.PRE_CERT_CONTACT_TYPES)
        If l_ContactTypes IsNot Nothing Then
            Try
                con.Open()
                Dim PreCertContTypesUpdatedCount As String = "SELECT  " & _
                                                                              " COUNT(*) " & _
                                                              " FROM " & _
                                                                              " pre_cert_contact_types " & _
                                                              " WHERE " & _
                                                                              " UPPER(PRE_CON_TYP_CODE) = '" & l_ContactTypes.PRE_CON_TYP_CODE.Trim.ToUpper & "' " & _
                                                                              " AND PRE_CON_TYP_ID <> " & l_ContactTypes.PRE_CON_TYP_ID
                cmd = New OracleCommand(PreCertContTypesUpdatedCount, con)
                l_ContactTypeUpdateCount = cmd.ExecuteScalar()
                If l_ContactTypeUpdateCount <> 0 Then
                    ContactErr = "Pre-Cert Contact Type already exists."
                    e.Cancel = True
                End If
            Catch ex As Exception
                lblContactErrMsg.Text = "Problem in saving Pre-Cert Contact Type.Please contact Administrator."
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub rgPreCertContactTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPreCertContactTypes.ItemInserted
        'If l_ContactTypeInsertCount <> 0 Then
        '    e.ExceptionHandled = True
        '    e.KeepInInsertMode = True
        'End If

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPreCertContactTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPreCertContactTypes.ItemUpdated
        'If l_ContactTypeUpdateCount <> 0 Then
        '    e.KeepInEditMode = True
        '    e.ExceptionHandled = True
        'End If

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPreCertContactTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPreCertContactTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If

        End If
    End Sub

    Protected Sub lblErrMsg_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim lblErrMsg As Label = TryCast(sender, Label)
        If ContactErr <> "" Then
            lblErrMsg.Text = ContactErr
        End If
    End Sub

    
End Class
