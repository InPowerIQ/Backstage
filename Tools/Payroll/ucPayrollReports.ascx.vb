''================================================================================================================================
''================================================================================================================================
' This user control is being called from the following pages:
'' Page Name                           Menu Name                           Created By
'' ------------------           --------------------------------     ------------------------------------------
'' PayrollClientInfo.aspx              Payroll                              Saranya
''================================================================================================================================
''Following code should be added in calling programs :
''
'' Pass CLIENT_PAY_INFO_ID while calling the usercontrol as a hiddenfield(hfPayInfoIdReports)
''
''================================================================================================================================
''
''Modification History:
''
''
'' Who              When           What
''--------        ---------        -------
''
'' Uma             17-Aug-15        Fixed issues alignments
''
'' Palani          05-OCt-15        Added new model PayBillEarnSetModel and removed PayrollModel for performance issue.
''
'' Uma             02-Nov-15        Made changes for filtering
''
'' Yogesh R        15-Mar-16        Rework
''
'' Shabitha S      08-Nov-16        Fixed the grid height according to browser window height.
''
'' Anuranjana A    19-Jun-2019      Added a where condition in  edsPortalAttachmentTypes.
''
'' Anuranjana A    20-Jun-2019      Added a where condition (module_name='PAYROLL') in edsPortalAttachmentTypes.
'' 
'' Divya V         01-Apr-2020      Cloud Migration - Changed Varchar as char with size 2000
''
'' Priyadharshini P 15-Jan-2021     Changed char size as 500 for Cloud Migration
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Tools_Payroll_ucPayrollReports
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim PRkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsClientPayollReports.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayBillEarnSetModel")
        edsPortalAttachmentTypes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayBillEarnSetModel")
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")
        GridName.MasterTableView.Columns.FindByUniqueName("EditReport").Visible = False
        GridName.MasterTableView.Columns.FindByUniqueName("DeleteReport").Visible = False
        rbCopyReport.Enabled = False
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgReports.MasterTableView.GetColumn("PORTAL_ATTACHMENT_TYPES.PORT_ATT_TYP_CODE").CurrentFilterValue = "" Then
            rgReports.MasterTableView.GetColumn("PORTAL_ATTACHMENT_TYPES.PORT_ATT_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReports.MasterTableView.GetColumn("PORTAL_ATTACHMENT_TYPES.DESCRIPTION").CurrentFilterValue = "" Then
            rgReports.MasterTableView.GetColumn("PORTAL_ATTACHMENT_TYPES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReports.MasterTableView.GetColumn("PORTAL_ATTACHMENT_TYPES.DISPLAY_ORDER").CurrentFilterValue = "" Then
            rgReports.MasterTableView.GetColumn("PORTAL_ATTACHMENT_TYPES.DISPLAY_ORDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

    End Sub

    Public Sub copy_all_report_types(ByVal p_client_pay_info_id As Int32)
        Dim ErrMsg As New OracleParameter
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Try
            Dim sQuery As String = " BEGIN" & _
                                     " IF :P_CLIENT_PAY_INFO_ID IS NOT NULL THEN" & _
                                            " /* Copy all report types from report types */ " & _
                                        " INSERT INTO client_payroll_reports" & _
                                              " (client_pay_info_id, port_att_typ_id) " & _
                                        " SELECT :P_CLIENT_PAY_INFO_ID, port_att_typ_id" & _
                                              " FROM portal_attachment_types pat" & _
                                        "  WHERE module_name = 'PAYROLL'" & _
                                        " AND NOT EXISTS(" & _
                                              " SELECT 1 FROM client_payroll_reports WHERE" & _
                                                    " client_pay_info_id = :P_CLIENT_PAY_INFO_ID" & _
                                                    " AND port_att_typ_id = pat.port_att_typ_id) ; " & _
                                        " COMMIT ; " & _
                                      " END IF ;" & _
                                      " :P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                                    " End; "
            con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CLIENT_PAY_INFO_ID", OracleType.Int32, 10).Value = p_client_pay_info_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            rgReports.Rebind()
            con.Close()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rbCopyReport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCopyReport.Click
        Dim client_pay_info_id As Integer = hfPayInfoIdReports.Value
        copy_all_report_types(client_pay_info_id)
    End Sub

    Protected Sub rgReports_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReports.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PRkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_PAY_REP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PRkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgReports.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgReports.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgReports.AllowFilteringByColumn = False
            PayReportClearFilterExpression(rgReports)
            rgReports.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgReports.AllowFilteringByColumn = True
            PayReportClearFilterExpression(rgReports)
            rgReports.Rebind()
            TryCast(rgReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgReports.AllowFilteringByColumn = False
            rgReports.Rebind()
            TryCast(rgReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            PayReportClearFilterExpression(rgReports)
        End If
    End Sub

    Protected Sub rgReports_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgReports.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgReports.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If Not e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("EditReport").Controls(0), ImageButton).Visible = False
            End If

            ''To hide edit and delete button  while editing
            If rgReports.EditIndexes.Count > 0 Or rgReports.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditReport").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteReport").Controls(0), ImageButton).Visible = False
                End If
            End If

            If Not e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                rgReports.MasterTableView.GetColumn("EditReport").Visible = False
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Report : " + DataBinder.Eval(e.Item.DataItem, "PORTAL_ATTACHMENT_TYPES.PORT_ATT_TYP_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
                rgReports.MasterTableView.GetColumn("EditReport").Visible = True
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgReports.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("PORTAL_ATTACHMENT_TYPES.PORT_ATT_TYP_CODE").FindControl("rcbReports"), RadComboBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgReports.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("PORTAL_ATTACHMENT_TYPES.PORT_ATT_TYP_CODE").FindControl("rcbReports"), RadComboBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgReports_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgReports.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgReports_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgReports.ItemInserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgReports_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgReports.ItemUpdated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgReports_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReports.PreRender

        If Request("Context") = "View" Then
            BindViewPage(rgReports, "Report")
        End If

        If PRkey = "" Then
            If rgReports.Items.Count > 0 And rgReports.EditIndexes.Count = 0 And Not rgReports.MasterTableView.IsItemInserted And rgReports.SelectedIndexes.Count = 0 Then
                rgReports.Items(0).Selected = True
                rgReports.SelectedIndexes.Add(0)
            End If
        Else
            If rgReports.MasterTableView.FindItemByKeyValue("CLI_PAY_REP_ID", Convert.ToInt32(PRkey)) IsNot Nothing Then
                rgReports.MasterTableView.FindItemByKeyValue("CLI_PAY_REP_ID", Convert.ToInt32(PRkey)).Selected = True
            End If
        End If

        If rgReports.AllowFilteringByColumn Then
            TryCast(rgReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgReports.AllowFilteringByColumn Then
            TryCast(rgReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub edsClientPayollReports_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientPayollReports.Inserted
        If e.Exception Is Nothing Then
            PRkey = DirectCast(e.Entity, PayBillEarnModel.CLIENT_PAYROLL_REPORTS).CLI_PAY_REP_ID
        End If
    End Sub

    Protected Sub edsClientPayollReports_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientPayollReports.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgReports.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgReports, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdReports.Value = "", "0", hfPayInfoIdReports.Value)
    End Sub

    Protected Sub edsClientPayollReports_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientPayollReports.Updated
        If e.Exception Is Nothing Then
            PRkey = DirectCast(e.Entity, PayBillEarnModel.CLIENT_PAYROLL_REPORTS).CLI_PAY_REP_ID
        End If
    End Sub

    Public Sub PayReportClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each PayReportCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf PayReportCol Is GridTemplateColumn Then
                Dim PayReportClmn As GridTemplateColumn = TryCast(PayReportCol, GridTemplateColumn)
                PayReportClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
End Class
