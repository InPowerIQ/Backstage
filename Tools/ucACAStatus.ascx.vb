'' ===============================================================================================================================================================================
'' ===============================================================================================================================================================================
''  Purpose:  To Insert/Update the ACA Status 
''
''  Parameters:1.  hfGrpId.Value        -  pass GrpId value to ACA  
''  Parameters:2   hfPtyId.Value        -  pass PtyId value to ACA  
''===============================================================================================================================================================================
'' Modification History:
'' 
''
''  Who             When            What
'' --------         ---------       ------------------------------------------
'' Anandhi                          Initial
'' Kavikumar                        Model Name Changed -EnrollFlexModel
'' Anandhi          23-Nov-2015     To change view in radgrid Prerender event
''=========================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI

Partial Class Tools_ucACAStatus
    Inherits System.Web.UI.UserControl
    Dim AltKeyName As String = ""
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsEmpAcaStatus.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EnrollFlexModel")
        edsAcaReportStatus.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EnrollFlexModel")
        edsReportingLocations.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EnrollFlexModel")
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsGroups.asmx"))

        If Request("Context") = "View" Then
            rgAcaStatus.MasterTableView.Columns.FindByUniqueName("ACAStaEditColumn").Visible = False
            rgAcaStatus.MasterTableView.Columns.FindByUniqueName("ACAStatDeletecolumn").Visible = False

        End If
    End Sub

    Protected Sub rgAcaStatus_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAcaStatus.ItemCommand

    End Sub

    Protected Sub rgAcaStatus_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAcaStatus.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgAcaStatus.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                Dim cmdItem As GridCommandItem = DirectCast(rgAcaStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                'hide edit and delete imagebutton while editing
                If rgAcaStatus.EditIndexes.Count > 0 Or rgAcaStatus.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataItem("ACAStaEditColumn").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataItem("ACAStatDeletecolumn").Controls(0), ImageButton).Visible = False
                    End If
                End If

                ' hide add new record button and show edit Alt keys imagebutton.
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit ACA Status : " + DataBinder.Eval(e.Item.DataItem, "ACA_REPORT_STATUS.STATUS_CODE").ToString
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                    'DirectCast(cmdItem.FindControl("lnkACAStaFilter"), LinkButton).Visible = False
                    'DirectCast(cmdItem.FindControl("lnkACAStaClearFilter"), LinkButton).Visible = False
                End If

                ' hide add new record button and show add Alt Keys imagebutton.
                If e.Item.OwnerTableView.IsItemInserted Then
                    Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Add ACA Status"
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                    'DirectCast(cmdItem.FindControl("lnkACAStaFilter"), LinkButton).Visible = False
                    'DirectCast(cmdItem.FindControl("lnkACAStaClearFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")

                End If

                ''For Tab key Purpose while inserting 
                If TypeOf e.Item Is GridDataItem Then
                    If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAcaStatus.MasterTableView.IsItemInserted Then
                        Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                        TryCast(item("AcaReportStatus").FindControl("rcbACARptStatus"), RadComboBox).Focus()
                        TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 505
                        TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 506
                        TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                    End If
                End If

                ''For Tab key Purpose while updating
                If TypeOf e.Item Is GridDataItem Then
                    If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAcaStatus.MasterTableView.IsItemInserted Then
                        Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                        TryCast(item("EFFECTIVE_DATE").FindControl("rdpAcaEffDate"), RadDatePicker).Focus()
                        TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 505
                        TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 506
                        TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                    End If
                End If
            End If
        End If
        'If Request("Context") = "View" Then
        '    BindViewPages(rgAcaStatus, "ACA Status")
        'End If
    End Sub

    Public Sub BindViewPages(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim InitInsertButton As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)

        InitInsertButton.Text = "ACA Status"
        InitInsertButton.OnClientClick = "return false"
        InitInsertButton.Style.Add("Cursor", "default")
    End Sub

    Protected Sub rgAcaStatus_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAcaStatus.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAcaStatus_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAcaStatus.ItemInserted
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

    Protected Sub rgAcaStatus_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAcaStatus.ItemUpdated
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

    Protected Sub rgAcaStatus_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAcaStatus.PreRender
        If rgAcaStatus.MasterTableView.Items.Count <> 0 And rgAcaStatus.MasterTableView.IsItemInserted <> True Then
            If rgAcaStatus.SelectedIndexes.Count = 0 And rgAcaStatus.EditIndexes.Count = 0 Then
                rgAcaStatus.SelectedIndexes.Add(0)
                rgAcaStatus.MasterTableView.Items(0).Selected = True
            End If
        End If
        If Request("Context") = "View" Then
            BindViewPages(rgAcaStatus, "ACA Status")
        End If
    End Sub

    Protected Sub btnACAStatus_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnACAStatus.Click
        rgAcaStatus.Rebind()
    End Sub
End Class
