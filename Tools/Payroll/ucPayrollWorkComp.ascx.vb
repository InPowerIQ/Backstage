''================================================================================================================================
''================================================================================================================================
' This user control is being called from the following pages:
'' Page Name                           Menu Name                           Created By
'' ------------------           --------------------------------     ------------------------------------------
'' PayrollClientInfo.aspx              Payroll                              Saranya
''================================================================================================================================
''Following code should be added in calling programs :
''
'' Pass CLIENT_PAY_INFO_ID while calling the usercontrol as a hiddenfield(hfPayInfoIdWorkComp)
'' TryCast(ucPayrollWorkComp.FindControl("hfPayInfoIdWorkComp"), HiddenField).Value = hfPayrollid.Value
''
''================================================================================================================================
''
''Modification History:
''
''
'' Who              When           What
''--------        ---------        -------
''
''Saranya.K       08-April-14      Intial
''Uma             18-Aug-15        Fixed issues alignment
''Palani          05-OCt-15        Added new model PayLeaveWorkCompModel and removed PayrollModel for performance issue.
''Uma             02-Nov-15        Made changes for filtering
''Ramsekar.K      11-Nov-15        Update Problem and clicking AddNewRecord grid rebind issuse Fixed.
''Saranya         14-Mar-16        Revisit with new documentation      
'' 
'' Vignesh Babu.S.S 02-Dec-16      To Set Grid Min Height
'' Nandhinidevi     27-Apr-17      Added  WY_WC_TAX_RATE,WA_LI_EE_TAX_RATE,WA_LI_ER_TAX_RATE columns in WorkComp tab and Rate_factor field decimal places increased from 4 to 6.
'' 
'' Surya K          19-Feb-19      Added columns WY Tax Rate, WA L&I ER Rate, and WA L&I EE in rgWorkComp

''=============================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Tools_Payroll_ucPayrollWorkComp
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim WCkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsClientWorkCompClass.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLeaveWorkCompModel")
        edsWorkClientPayrollGL.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLeaveWorkCompModel")
        sdsWorkersCompClass.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")
        GridName.MasterTableView.GetColumn("EditWorkComp").Visible = False
        GridName.MasterTableView.GetColumn("DeleteWorkComp").Visible = False
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgWorkComp.MasterTableView.GetColumn("WORKERS_COMP_CLASS.WRK_COMP_CODE").CurrentFilterValue = "" Then
            rgWorkComp.MasterTableView.GetColumn("WORKERS_COMP_CLASS.WRK_COMP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgWorkComp.MasterTableView.GetColumn("WORKERS_COMP_CLASS.DESCRIPTION").CurrentFilterValue = "" Then
            rgWorkComp.MasterTableView.GetColumn("WORKERS_COMP_CLASS.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgWorkComp.MasterTableView.GetColumn("RATE_FACTOR").CurrentFilterValue = "" Then
            rgWorkComp.MasterTableView.GetColumn("RATE_FACTOR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgWorkComp.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.GL_NUMBER").CurrentFilterValue = "" Then
            rgWorkComp.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.GL_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgWorkComp.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.DESCRIPTION").CurrentFilterValue = "" Then
            rgWorkComp.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgWorkComp.MasterTableView.GetColumn("WY_WC_TAX_RATE").CurrentFilterValue = "" Then
            rgWorkComp.MasterTableView.GetColumn("WY_WC_TAX_RATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgWorkComp.MasterTableView.GetColumn("WA_LI_EE_TAX_RATE").CurrentFilterValue = "" Then
            rgWorkComp.MasterTableView.GetColumn("WA_LI_EE_TAX_RATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgWorkComp.MasterTableView.GetColumn("WA_LI_ER_TAX_RATE").CurrentFilterValue = "" Then
            rgWorkComp.MasterTableView.GetColumn("WA_LI_ER_TAX_RATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

    End Sub

    Protected Sub rgWorkComp_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgWorkComp.ItemCommand
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkWorkTaxable As CheckBox = DirectCast(e.Item.FindControl("chkWorkTaxable"), CheckBox)
            Dim chkWorkEmployerContrib As CheckBox = DirectCast(e.Item.FindControl("chkWorkEmployerContrib"), CheckBox)
            Dim chkWorkEmployeeContrib As CheckBox = DirectCast(e.Item.FindControl("chkWorkEmployeeContrib"), CheckBox)
            Dim chkWorkDraft As CheckBox = DirectCast(e.Item.FindControl("chkWorkDraft"), CheckBox)

            edsClientWorkCompClass.InsertParameters("TAXABLE_FLAG").DefaultValue = IIf(chkWorkTaxable.Checked, "Y", "N")
            edsClientWorkCompClass.InsertParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(chkWorkEmployerContrib.Checked, "Y", "N")
            edsClientWorkCompClass.InsertParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(chkWorkEmployeeContrib.Checked, "Y", "N")
            edsClientWorkCompClass.InsertParameters("DRAFT_FLAG").DefaultValue = IIf(chkWorkDraft.Checked, "Y", "N")
            edsClientWorkCompClass.InsertParameters("WRK_COMP_ID").DefaultValue = hfWorkCompID.Value

            edsClientWorkCompClass.UpdateParameters("TAXABLE_FLAG").DefaultValue = IIf(chkWorkTaxable.Checked, "Y", "N")
            edsClientWorkCompClass.UpdateParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(chkWorkEmployerContrib.Checked, "Y", "N")
            edsClientWorkCompClass.UpdateParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(chkWorkEmployeeContrib.Checked, "Y", "N")
            edsClientWorkCompClass.UpdateParameters("DRAFT_FLAG").DefaultValue = IIf(chkWorkDraft.Checked, "Y", "N")

        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                WCkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_WRK_COMP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            WCkey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgWorkComp.AllowFilteringByColumn = False
            ClearFilterExpression(rgWorkComp)
            rgWorkComp.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgWorkComp.AllowFilteringByColumn = True
            ClearFilterExpression(rgWorkComp)
            rgWorkComp.Rebind()
            TryCast(rgWorkComp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgWorkComp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgWorkComp.AllowFilteringByColumn = False
            rgWorkComp.Rebind()
            TryCast(rgWorkComp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgWorkComp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgWorkComp)
        End If

    End Sub

    Protected Sub rgWorkComp_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgWorkComp.ItemDataBound
        ' Work Comp ComboBox
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not DirectCast(e.Item.DataItem, PayLeaveWorkCompModel.CLIENT_WORK_COMP_CLASS).WORKERS_COMP_CLASS.WRK_COMP_CODE Is Nothing Then
                    Dim rcbWorkCompCode As RadComboBox = TryCast(e.Item.FindControl("rcbWorkCompCode"), RadComboBox)
                    Dim WorkCompCode As New RadComboBoxItem()
                    WorkCompCode.Value = DirectCast(e.Item.DataItem, PayLeaveWorkCompModel.CLIENT_WORK_COMP_CLASS).WORKERS_COMP_CLASS.WRK_COMP_ID
                    hfWorkCompID.Value = DirectCast(e.Item.DataItem, PayLeaveWorkCompModel.CLIENT_WORK_COMP_CLASS).WORKERS_COMP_CLASS.WRK_COMP_ID
                    WorkCompCode.Text = DirectCast(e.Item.DataItem, PayLeaveWorkCompModel.CLIENT_WORK_COMP_CLASS).WORKERS_COMP_CLASS.WRK_COMP_CODE
                    WorkCompCode.Selected = True
                    rcbWorkCompCode.Items.Add(WorkCompCode)
                End If
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgWorkComp.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgWorkComp.EditIndexes.Count > 0 Or rgWorkComp.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditWorkComp").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteWorkComp").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Work Comp : " + DataBinder.Eval(e.Item.DataItem, "WORKERS_COMP_CLASS.WRK_COMP_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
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
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgWorkComp.MasterTableView.IsItemInserted Then  'Insert
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbWorkCompCode As RadComboBox = TryCast(edititem("WORKERS_COMP_CLASS.WRK_COMP_CODE").FindControl("rcbWorkCompCode"), RadComboBox)
                rcbWorkCompCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 12
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 13
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                TryCast(e.Item.FindControl("rntbWorkRateFactor"), RadNumericTextBox).Text = 0
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgWorkComp.MasterTableView.IsItemInserted Then 'Update
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbWorkCompCode As RadComboBox = TryCast(edititem("WORKERS_COMP_CLASS.WRK_COMP_CODE").FindControl("rcbWorkCompCode"), RadComboBox)
                rcbWorkCompCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 12
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 13
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If


    End Sub

    Protected Sub edsClientWorkCompClass_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientWorkCompClass.Inserted
        If e.Exception Is Nothing Then
            WCkey = DirectCast(e.Entity, PayLeaveWorkCompModel.CLIENT_WORK_COMP_CLASS).CLI_WRK_COMP_ID
        End If
    End Sub

    Protected Sub edsClientWorkCompClass_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientWorkCompClass.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgWorkComp.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgWorkComp, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdWorkComp.Value = "", "0", hfPayInfoIdWorkComp.Value)
    End Sub

    Protected Sub rgWorkComp_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgWorkComp.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgWorkComp_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgWorkComp.ItemInserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgWorkComp_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgWorkComp.ItemUpdated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInEditMode = True
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgWorkComp_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgWorkComp.PreRender
        If WCkey = "" Then
            If rgWorkComp.Items.Count > 0 And rgWorkComp.EditIndexes.Count = 0 And Not rgWorkComp.MasterTableView.IsItemInserted And rgWorkComp.SelectedIndexes.Count = 0 Then
                rgWorkComp.Items(0).Selected = True
                rgWorkComp.SelectedIndexes.Add(0)
            End If
        Else
            If rgWorkComp.MasterTableView.FindItemByKeyValue("CLI_WRK_COMP_ID", Convert.ToInt32(WCkey)) IsNot Nothing Then
                rgWorkComp.MasterTableView.FindItemByKeyValue("CLI_WRK_COMP_ID", Convert.ToInt32(WCkey)).Selected = True
            End If
        End If

        If rgWorkComp.AllowFilteringByColumn Then
            TryCast(rgWorkComp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgWorkComp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgWorkComp.AllowFilteringByColumn Then
            TryCast(rgWorkComp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgWorkComp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgWorkComp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If rgWorkComp.EditIndexes.Count = 1 Or rgWorkComp.MasterTableView.IsItemInserted Then
            rgWorkComp.ClientSettings.Selecting.AllowRowSelect = False
            rgWorkComp.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgWorkComp.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgWorkComp, "Work Comp")
        End If

    End Sub

    Protected Sub edsClientWorkCompClass_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientWorkCompClass.Updated
        If e.Exception Is Nothing Then
            WCkey = DirectCast(e.Entity, PayLeaveWorkCompModel.CLIENT_WORK_COMP_CLASS).CLI_WRK_COMP_ID
        End If
    End Sub

    Protected Sub edsClientWorkCompClass_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientWorkCompClass.Updating
        Dim a As Integer = hfWorkCompID.Value


        Dim WorkComp = TryCast(e.Entity, PayLeaveWorkCompModel.CLIENT_WORK_COMP_CLASS)
        If WorkComp IsNot Nothing Then
            WorkComp.WRK_COMP_ID = hfWorkCompID.Value.ToString
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each WorkCompCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf WorkCompCol Is GridTemplateColumn Then
                Dim WorkCompClmn As GridTemplateColumn = TryCast(WorkCompCol, GridTemplateColumn)
                WorkCompClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
End Class
