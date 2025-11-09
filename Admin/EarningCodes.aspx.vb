''========================================================================
' Purpose : To enter the Earning Codes
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            26-Jun-15        Initial 
'' Ramsekar.K           02-Nov-15        Filter Condition - Upper and Lower Case.
'' Ramsekar.K           06-Jun-16        Revisit Page.
'' Ramsekar.K           01-Sep-16        Fixed Object Reference Problem.
'' Divyaeswari R        14-Apr-20        Added new constraint(COVID19) in wage type column for COVID19 changes.
''=======================================================================
''Grid Used
'' 1. rgEarningCodes  - EntityDataSource - edsEarningCodes
''
''=======================================================================


Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_EarningCodes
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim ECkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsEarningCodes.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
        edsPayrollInterfaceGL.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
    End Sub

    Protected Sub rgEarningCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEarningCodes.ItemDataBound
        Dim cmdItem As GridCommandItem = DirectCast(rgEarningCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            'Hide edit and delete button while insert/edit
            If rgEarningCodes.EditIndexes.Count > 0 Or rgEarningCodes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditEarningCodes").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteEarningCodes").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Earning Code : " + DataBinder.Eval(e.Item.DataItem, "EARNING_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEarningCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("EARNING_CODE").FindControl("rtbEarningCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 12
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 13
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEarningCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 12
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 13
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgEarningCodes.MasterTableView.GetColumn("EARNING_CODE").CurrentFilterValue = "" Then
            rgEarningCodes.MasterTableView.GetColumn("EARNING_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEarningCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgEarningCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEarningCodes.MasterTableView.GetColumn("W2_TARGET_BOX").CurrentFilterValue = "" Then
            rgEarningCodes.MasterTableView.GetColumn("W2_TARGET_BOX").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEarningCodes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.DESCRIPTION").CurrentFilterValue = "" Then
            rgEarningCodes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEarningCodes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.GL_ACCOUNT").CurrentFilterValue = "" Then
            rgEarningCodes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.GL_ACCOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgEarningCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEarningCodes.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ECkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EARNING_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ECkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgEarningCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgEarningCodes)
            rgEarningCodes.Rebind()
            TryCast(rgEarningCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgEarningCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEarningCodes.AllowFilteringByColumn = False
            rgEarningCodes.Rebind()
            TryCast(rgEarningCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgEarningCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgEarningCodes)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgEarningCodes)
            rgEarningCodes.AllowFilteringByColumn = False
            rgEarningCodes.Rebind()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbTaxableFlag As CheckBox = DirectCast(e.Item.FindControl("cbTaxableFlag"), CheckBox)
            Dim cbEmployerContribFlag As CheckBox = DirectCast(e.Item.FindControl("cbEmployerContribFlag"), CheckBox)
            Dim cbEmployeeContribFlag As CheckBox = DirectCast(e.Item.FindControl("cbEmployeeContribFlag"), CheckBox)
            Dim cbInOutEarnFlag As CheckBox = DirectCast(e.Item.FindControl("cbInOutEarnFlag"), CheckBox)
            Dim cbTipsFlag As CheckBox = DirectCast(e.Item.FindControl("cbTipsFlag"), CheckBox)
            Dim cbNonCashEarnFlag As CheckBox = DirectCast(e.Item.FindControl("cbNonCashEarnFlag"), CheckBox)

            edsEarningCodes.InsertParameters("TAXABLE_FLAG").DefaultValue = IIf(cbTaxableFlag.Checked = True, "Y", "N")
            edsEarningCodes.InsertParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(cbEmployerContribFlag.Checked = True, "Y", "N")
            edsEarningCodes.InsertParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(cbEmployeeContribFlag.Checked = True, "Y", "N")
            edsEarningCodes.InsertParameters("IN_OUT_EARN_FLAG").DefaultValue = IIf(cbInOutEarnFlag.Checked = True, "Y", "N")
            edsEarningCodes.InsertParameters("TIPS_FLAG").DefaultValue = IIf(cbTipsFlag.Checked = True, "Y", "N")
            edsEarningCodes.InsertParameters("NONCASH_EARN_FLAG").DefaultValue = IIf(cbNonCashEarnFlag.Checked = True, "Y", "N")

            edsEarningCodes.UpdateParameters("TAXABLE_FLAG").DefaultValue = IIf(cbTaxableFlag.Checked = True, "Y", "N")
            edsEarningCodes.UpdateParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(cbEmployerContribFlag.Checked = True, "Y", "N")
            edsEarningCodes.UpdateParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(cbEmployeeContribFlag.Checked = True, "Y", "N")
            edsEarningCodes.UpdateParameters("IN_OUT_EARN_FLAG").DefaultValue = IIf(cbInOutEarnFlag.Checked = True, "Y", "N")
            edsEarningCodes.UpdateParameters("TIPS_FLAG").DefaultValue = IIf(cbTipsFlag.Checked = True, "Y", "N")
            edsEarningCodes.UpdateParameters("NONCASH_EARN_FLAG").DefaultValue = IIf(cbNonCashEarnFlag.Checked = True, "Y", "N")
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each EarningCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf EarningCol Is GridTemplateColumn Then
                Dim EarningClmn As GridTemplateColumn = TryCast(EarningCol, GridTemplateColumn)
                EarningClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsEarningCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEarningCodes.Inserted
        If e.Exception Is Nothing Then
            ECkey = DirectCast(e.Entity, AdminPayrollCycleModel.EARNINGS).EARNING_ID
        End If
    End Sub

    Protected Sub edsEarningCodes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsEarningCodes.Inserting
        Dim l_EarningCode = TryCast(e.Entity, AdminPayrollCycleModel.EARNINGS)
        If l_EarningCode.W2_TARGET_BOX IsNot Nothing Then
            l_EarningCode.W2_TARGET_BOX = l_EarningCode.W2_TARGET_BOX.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsEarningCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEarningCodes.Selecting
        If rgEarningCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgEarningCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsEarningCodes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEarningCodes.Updated
        If e.Exception Is Nothing Then
            ECkey = DirectCast(e.Entity, AdminPayrollCycleModel.EARNINGS).EARNING_ID
        End If
    End Sub

    Protected Sub edsEarningCodes_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsEarningCodes.Updating
        Dim l_EarningCode = TryCast(e.Entity, AdminPayrollCycleModel.EARNINGS)
        If l_EarningCode.W2_TARGET_BOX IsNot Nothing Then
            l_EarningCode.W2_TARGET_BOX = l_EarningCode.W2_TARGET_BOX.Trim.ToUpper
        End If
    End Sub

    Protected Sub rgEarningCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEarningCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEarningCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEarningCodes.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEarningCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEarningCodes.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEarningCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEarningCodes.PreRender
        If ECkey = "" Then
            If rgEarningCodes.Items.Count > 0 And rgEarningCodes.EditIndexes.Count = 0 And Not rgEarningCodes.MasterTableView.IsItemInserted And rgEarningCodes.SelectedIndexes.Count = 0 Then
                rgEarningCodes.Items(0).Selected = True
                rgEarningCodes.SelectedIndexes.Add(0)
            End If
        Else
            If rgEarningCodes.MasterTableView.FindItemByKeyValue("EARNING_ID", Convert.ToInt32(ECkey)) IsNot Nothing Then
                rgEarningCodes.MasterTableView.FindItemByKeyValue("EARNING_ID", Convert.ToInt32(ECkey)).Selected = True
            End If
        End If

        If rgEarningCodes.EditIndexes.Count = 1 Or rgEarningCodes.MasterTableView.IsItemInserted Then
            rgEarningCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgEarningCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgEarningCodes.AllowFilteringByColumn Then
            TryCast(rgEarningCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEarningCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEarningCodes.AllowFilteringByColumn Then
            TryCast(rgEarningCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEarningCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEarningCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Admin_EarningCodes_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
