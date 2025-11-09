''========================================================================
' Purpose : To enter the Time Codes
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            25-Jun-15        Initial 
'' Ramsekar.K           02-Nov-15        Filter Condition - Upper and Lower Case.
'' Ramsekar.K           07-Jun-16        Revisit Page.
'' Ramsekar.K           31-Aug-16        Fixed W2 Box - NUll - Object Reference Problem.
'' Thamarai Selvi.E     19-Jun-19        Added Worked Hours Flag Column
'' Divyaeswari R        10-Apr-20        Increased the decimal places in rate factor column.
'' Divyaeswari R        14-Apr-20        Added new column wage type for COVID19 changes.
'' Nivetha P            03-Nov-2020      Added a new column ALLOW_ONLINE_REQ_FLAG for leave request.
''=======================================================================
''Grid Used
'' 1. rgTimeCodes  - EntityDataSource - edsTimeCodes
''
''=======================================================================


Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_TimeCodes
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim TCkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsTimeCodes.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
        edsPayrollInterfaceGL.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
    End Sub

    Protected Sub rgTimeCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTimeCodes.ItemDataBound
        Dim cmdItem As GridCommandItem = DirectCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            'Hide edit and delete button while insert/edit
            If rgTimeCodes.EditIndexes.Count > 0 Or rgTimeCodes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditTimeCodes").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteTimeCodes").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Time Code : " + DataBinder.Eval(e.Item.DataItem, "PAY_TIME_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTimeCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("PAY_TIME_CODE").FindControl("rtbPayTimeCode"), RadTextBox).Focus()
                TryCast(edititem("RATE_FACTOR").FindControl("rntbRateFactor"), RadNumericTextBox).Value = "0"
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 13
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 14
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTimeCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 13
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 14
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgTimeCodes.MasterTableView.GetColumn("PAY_TIME_CODE").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("PAY_TIME_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTimeCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTimeCodes.MasterTableView.GetColumn("RATE_FACTOR").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("RATE_FACTOR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgTimeCodes.MasterTableView.GetColumn("W2_TARGET_BOX").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("W2_TARGET_BOX").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTimeCodes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.DESCRIPTION").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTimeCodes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.GL_ACCOUNT").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.GL_ACCOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each TimeCodeCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf TimeCodeCol Is GridTemplateColumn Then
                Dim TimeCodeClmn As GridTemplateColumn = TryCast(TimeCodeCol, GridTemplateColumn)
                TimeCodeClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgTimeCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTimeCodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                TCkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PAY_TIME_CODE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            TCkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgTimeCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgTimeCodes)
            rgTimeCodes.Rebind()
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTimeCodes.AllowFilteringByColumn = False
            rgTimeCodes.Rebind()
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTimeCodes)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgTimeCodes)
            rgTimeCodes.AllowFilteringByColumn = False
            rgTimeCodes.Rebind()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbTaxableFlag As CheckBox = DirectCast(e.Item.FindControl("cbTaxableFlag"), CheckBox)
            Dim cbEmpoyerContribFlag As CheckBox = DirectCast(e.Item.FindControl("cbEmpoyerContribFlag"), CheckBox)
            Dim cbEmployeeContribFlag As CheckBox = DirectCast(e.Item.FindControl("cbEmployeeContribFlag"), CheckBox)
            Dim cbShowInCalenderFlag As CheckBox = DirectCast(e.Item.FindControl("cbShowInCalenderFlag"), CheckBox)
            Dim cbWorkedHoursFlag As CheckBox = DirectCast(e.Item.FindControl("cbWorkedHoursFlag"), CheckBox)
            Dim cbOnlineReqFlag As CheckBox = DirectCast(e.Item.FindControl("cbOnlineReqFlag"), CheckBox)

            edsTimeCodes.InsertParameters("TAXABLE_FLAG").DefaultValue = IIf(cbTaxableFlag.Checked = True, "Y", "N")
            edsTimeCodes.InsertParameters("EMPOYER_CONTRIB_FLAG").DefaultValue = IIf(cbEmpoyerContribFlag.Checked = True, "Y", "N")
            edsTimeCodes.InsertParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(cbEmployeeContribFlag.Checked = True, "Y", "N")
            edsTimeCodes.InsertParameters("SHOW_IN_CALENDAR_FLAG").DefaultValue = IIf(cbShowInCalenderFlag.Checked = True, "Y", "N")
            edsTimeCodes.InsertParameters("WORKED_HOURS_FLAG").DefaultValue = IIf(cbWorkedHoursFlag.Checked = True, "Y", "N")
            edsTimeCodes.InsertParameters("ALLOW_ONLINE_REQ_FLAG").DefaultValue = IIf(cbOnlineReqFlag.Checked = True, "Y", "N")

            edsTimeCodes.UpdateParameters("TAXABLE_FLAG").DefaultValue = IIf(cbTaxableFlag.Checked = True, "Y", "N")
            edsTimeCodes.UpdateParameters("EMPOYER_CONTRIB_FLAG").DefaultValue = IIf(cbEmpoyerContribFlag.Checked = True, "Y", "N")
            edsTimeCodes.UpdateParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(cbEmployeeContribFlag.Checked = True, "Y", "N")
            edsTimeCodes.UpdateParameters("SHOW_IN_CALENDAR_FLAG").DefaultValue = IIf(cbShowInCalenderFlag.Checked = True, "Y", "N")
            edsTimeCodes.UpdateParameters("WORKED_HOURS_FLAG").DefaultValue = IIf(cbWorkedHoursFlag.Checked = True, "Y", "N")
            edsTimeCodes.UpdateParameters("ALLOW_ONLINE_REQ_FLAG").DefaultValue = IIf(cbOnlineReqFlag.Checked = True, "Y", "N")

        End If

    End Sub

    Protected Sub edsTimeCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTimeCodes.Inserted
        If e.Exception Is Nothing Then
            TCkey = DirectCast(e.Entity, AdminPayrollCycleModel.PAY_TIME_CODES).PAY_TIME_CODE_ID
        End If
    End Sub

    Protected Sub edsTimeCodes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTimeCodes.Inserting
        Dim l_PayTimeCode = TryCast(e.Entity, AdminPayrollCycleModel.PAY_TIME_CODES)
        If l_PayTimeCode.W2_TARGET_BOX IsNot Nothing Then
            l_PayTimeCode.W2_TARGET_BOX = l_PayTimeCode.W2_TARGET_BOX.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsTimeCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTimeCodes.Selecting
        If rgTimeCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgTimeCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsTimeCodes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTimeCodes.Updated
        If e.Exception Is Nothing Then
            TCkey = DirectCast(e.Entity, AdminPayrollCycleModel.PAY_TIME_CODES).PAY_TIME_CODE_ID
        End If
    End Sub

    Protected Sub edsTimeCodes_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTimeCodes.Updating
        Dim l_PayTimeCode = TryCast(e.Entity, AdminPayrollCycleModel.PAY_TIME_CODES)
        If l_PayTimeCode.W2_TARGET_BOX IsNot Nothing Then
            l_PayTimeCode.W2_TARGET_BOX = l_PayTimeCode.W2_TARGET_BOX.Trim.ToUpper
        End If
    End Sub

    Protected Sub rgTimeCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTimeCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTimeCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTimeCodes.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTimeCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTimeCodes.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTimeCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTimeCodes.PreRender
        If TCkey = "" Then
            If rgTimeCodes.Items.Count > 0 And rgTimeCodes.EditIndexes.Count = 0 And Not rgTimeCodes.MasterTableView.IsItemInserted And rgTimeCodes.SelectedIndexes.Count = 0 Then
                rgTimeCodes.Items(0).Selected = True
                rgTimeCodes.SelectedIndexes.Add(0)
            End If
        Else
            If rgTimeCodes.MasterTableView.FindItemByKeyValue("PAY_TIME_CODE_ID", Convert.ToInt32(TCkey)) IsNot Nothing Then
                rgTimeCodes.MasterTableView.FindItemByKeyValue("PAY_TIME_CODE_ID", Convert.ToInt32(TCkey)).Selected = True
            End If
        End If

        If rgTimeCodes.EditIndexes.Count = 1 Or rgTimeCodes.MasterTableView.IsItemInserted Then
            rgTimeCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgTimeCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgTimeCodes.AllowFilteringByColumn Then
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTimeCodes.AllowFilteringByColumn Then
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub Admin_TimeCodes_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
