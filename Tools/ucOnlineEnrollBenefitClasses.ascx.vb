'=======================================================================================================
''Purpose : To add the Benefit Classes based on Online Enrollment Info

''Who             When           What
''--------        -------        -----------------------
'' Shahithya       07-July-2015      Initial
'' Shahithya       17-Sep-2015       RadComboBox Changes (Added Filter="Startswith" Property)
'' Shahithya       05-Oct-2015       Model Name = SetUpOnlineEnrollModel
'' Shahithya       02-Nov-2015       Filter MixedCase Changes
'' Shahithya       03-Nov-2015       To Rebind the Grid
'' Anandhi         09-May-2016       To change error message while clicking add button
'' Arantxa         03-Oct-2016       To Removed the old radgrid stylesheet
''Surendar         03-Mar-2017       To Remove the Rowclick function in (rgPlnBenefClass_ItemDataBound)          
''Surendar         06-Mar-2017       Revisit
'' Santhi          17-Mar-2017       Changed Contributions Per Payroll grid as Bacth Edit.
'' Surendar        04-May-2017       Added the hot key image button.
'' Anusha S        25-Nov-2019       Fixed alignment issue in rgContriPerPayroll
'' Sathesh Kumar K 19-Sep-2024       Added new column Disp for Enroll in the Contribution per Payroll Grid
''=======================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Partial Class Tools_ucOnlineEnrollBenefitClasses
    Inherits System.Web.UI.UserControl
    Dim con As New OracleConnection
    Dim l_Connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsPlnBenefitClasses.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "SetUpOnlineEnrollModel")
        edsBenefitClasses.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "SetUpOnlineEnrollModel")
        edsPlanBenefCvgRates.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "SetUpOnlineEnrollModel")
        con.ConnectionString = l_Connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        If Request("Context") = "View" Then
            rgPlnBenefClass.MasterTableView.GetColumn("PlanBenefClassEdit").Display = False
            rgPlnBenefClass.MasterTableView.GetColumn("PlanBenfClassDelete").Display = False
            rgContriPerPayroll.MasterTableView.GetColumn("ContriPerPayrollDelete").Display = False
            rgContriPerPayroll.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        End If

    End Sub
    Protected Sub rgContriPerPayroll_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgContriPerPayroll.ItemCommand
        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim oldValues As Hashtable = argument.OldValues
            Dim newValues As Hashtable = argument.NewValues
            newValues.Remove("PLAN_COVERAGE_TYPES.COVERAGE_TYPES.CVG_TYP_CODE")
        End If
    End Sub

    Protected Sub rgPlnBenefClass_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlnBenefClass.ItemCommand
        ''For row click while inserting  
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgPlnBenefClass.ClientSettings.Selecting.AllowRowSelect = False
            rgPlnBenefClass.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgPlnBenefClass.ClientSettings.Selecting.AllowRowSelect = True
            rgPlnBenefClass.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "RowClick" Then
            If e.Item.ItemIndex <> -1 Then
                hfBenfClass.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PLN_BEN_CLS_ID").ToString
            End If
            rgContriPerPayroll.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgPlnBenefClass.AllowFilteringByColumn = True
            rgPlnBenefClass.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPlnBenefClass.AllowFilteringByColumn = False
            ClearFilterExpression(rgPlnBenefClass)
            rgPlnBenefClass.Rebind()
            hfBenfClass.Value = ""
        ElseIf e.CommandName = "ClearFilter" Then
            rgPlnBenefClass.MasterTableView.FilterExpression = ""
            ClearFilterExpression(rgPlnBenefClass)
            rgPlnBenefClass.Rebind()
            rgPlnBenefClass.AllowFilteringByColumn = True
            hfBenfClass.Value = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                hfBenfClass.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PLN_BEN_CLS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Or e.CommandName = "Filter" Or e.CommandName = "Sort" Then
            hfBenfClass.Value = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgPlnBenefClass.AllowFilteringByColumn = False
            ClearFilterExpression(rgPlnBenefClass)
            rgPlnBenefClass.MasterTableView.ClearSelectedItems()
        End If

    End Sub

    Protected Sub rgPlnBenefClass_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPlnBenefClass.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPlnBenefClass.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataitem("PlanBenfClassDelete").Controls(0), ImageButton).OnClientClick = String.Format("return DeleteBenefitClass(this,'{0}','{1}');", TryCast(dataitem.FindControl("lblBenefitCde"), Label).Text, e.Item.ItemIndex)
            End If

            If Not e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataitem("PlanBenefClassEdit").Controls(0), ImageButton).Visible = False
            End If

            'To hide edit and delete button  while editing
            If rgPlnBenefClass.EditIndexes.Count > 0 Or rgPlnBenefClass.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("PlanBenefClassEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("PlanBenfClassDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkBenfLnkFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkBenfClearFilter"), LinkButton).Visible = False
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
            End If

            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPlnBenefClass.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbBenefitCde As RadComboBox = TryCast(item("BENEFIT_CLASSES.BEN_CLASS_CODE").FindControl("rcbBenefitCde"), RadComboBox)
                rcbBenefitCde.Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 12
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 13
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgPlnBenefClass, "Benefit Class")
        End If

    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub edsPlnBenefitClasses_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPlnBenefitClasses.Inserted
        If e.Exception Is Nothing Then
            hfBenfClass.Value = DirectCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CLASSES).PLN_BEN_CLS_ID
        End If
    End Sub

    Protected Sub edsPlnBenefitClasses_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPlnBenefitClasses.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgPlnBenefClass.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_Connstr.GenerateWhereClause(rgPlnBenefClass, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.PLN_ONLINE_INFO_ID=" & If(hfPlnOnlineInfoID.Value = "", "0", hfPlnOnlineInfoID.Value)
    End Sub

    Protected Sub rgPlnBenefClass_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPlnBenefClass.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlnBenefClass_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPlnBenefClass.ItemInserted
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

    Protected Sub rgPlnBenefClass_PreRender(sender As Object, e As System.EventArgs) Handles rgPlnBenefClass.PreRender
        If rgPlnBenefClass.AllowFilteringByColumn Then
            TryCast(rgPlnBenefClass.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenfLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlnBenefClass.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenfLnkFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPlnBenefClass.AllowFilteringByColumn Then
            TryCast(rgPlnBenefClass.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenfLnkFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPlnBenefClass.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenfLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlnBenefClass.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenfClearFilter"), LinkButton).Visible = False
        End If


        If hfBenfClass.Value = "" Then
            If rgPlnBenefClass.MasterTableView.Items.Count > 0 And rgPlnBenefClass.EditIndexes.Count = 0 And rgPlnBenefClass.MasterTableView.IsItemInserted <> True Then
                If rgPlnBenefClass.SelectedIndexes.Count = 0 Then
                    rgPlnBenefClass.SelectedIndexes.Add(0)
                    rgPlnBenefClass.MasterTableView.Items(0).Selected = True
                    rgPlnBenefClass.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgPlnBenefClass.MasterTableView.FindItemByKeyValue("PLN_BEN_CLS_ID", Convert.ToInt32(hfBenfClass.Value)) IsNot Nothing Then
                rgPlnBenefClass.MasterTableView.FindItemByKeyValue("PLN_BEN_CLS_ID", Convert.ToInt32(hfBenfClass.Value)).Selected = True
                rgPlnBenefClass.MasterTableView.FindItemByKeyValue("PLN_BEN_CLS_ID", Convert.ToInt32(hfBenfClass.Value)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgPlnBenefClass.MasterTableView.Items.Count = 0 Then
            rgContriPerPayroll.Rebind()
        End If

    End Sub

    Protected Sub rgContriPerPayroll_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgContriPerPayroll.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("ContriPerPayrollDelete").Controls(0), ImageButton).OnClientClick = String.Format("return DeleteContriPayroll(this,'{0}','{1}');", TryCast(dataItem.FindControl("lblCvgTypeCode"), Label).Text, e.Item.ItemIndex)
            End If
        End If

        If TypeOf e.Item Is GridCommandItem Then
            Dim cmdItem As GridCommandItem = TryCast(e.Item, GridCommandItem)
            If Request("Context") = "View" Then
                DirectCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Text = "Contributions Per Payroll"
                DirectCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Style.Add("cursor", "default")
                DirectCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).ToolTip = ""
                DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("imgHotKeys"), ImageButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub edsPlanBenefCvgRates_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPlanBenefCvgRates.Inserted
        If e.Exception Is Nothing Then
            hfContripay.Value = DirectCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).PLN_BEN_CVG_RATE_ID
        End If
    End Sub

    Protected Sub edsPlanBenefCvgRates_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPlanBenefCvgRates.Inserting
        If e.Exception IsNot Nothing Then
            ''   e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))

            End If
        Else
            If TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DEPENDENT_REQUIRED_FLAG Is Nothing Then
                TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DEPENDENT_REQUIRED_FLAG = "N"
            Else
                If (TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DEPENDENT_REQUIRED_FLAG = "false") Then
                    TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DEPENDENT_REQUIRED_FLAG = "N"
                Else
                    TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DEPENDENT_REQUIRED_FLAG = "Y"
                End If
            End If
            If TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DISP_FOR_ENROLL Is Nothing Then
                TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DISP_FOR_ENROLL = "Y"
            Else
                If (TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DISP_FOR_ENROLL = "false") Then
                    TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DISP_FOR_ENROLL = "N"
                Else
                    TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DISP_FOR_ENROLL = "Y"
                End If
            End If
        End If
    End Sub


    Protected Sub edsPlanBenefCvgRates_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPlanBenefCvgRates.Updating
        If e.Exception IsNot Nothing Then
            ''   e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))

            End If
        Else
            If TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DEPENDENT_REQUIRED_FLAG Is Nothing Then
                TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DEPENDENT_REQUIRED_FLAG = "N"
            Else
                If (TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DEPENDENT_REQUIRED_FLAG = "false") Then
                    TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DEPENDENT_REQUIRED_FLAG = "N"
                Else
                    TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DEPENDENT_REQUIRED_FLAG = "Y"
                End If
            End If
            If TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DISP_FOR_ENROLL Is Nothing Then
                TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DISP_FOR_ENROLL = "Y"
            Else
                If (TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DISP_FOR_ENROLL = "false") Then
                    TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DISP_FOR_ENROLL = "N"
                Else
                    TryCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).DISP_FOR_ENROLL = "Y"
                End If
            End If
        End If
    End Sub

    Protected Sub edsPlanBenefCvgRates_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPlanBenefCvgRates.Updated
        If e.Exception Is Nothing Then
            hfContripay.Value = DirectCast(e.Entity, SetUpOnlineEnrollModel.PLAN_BENEFIT_CVG_RATES).PLN_BEN_CVG_RATE_ID
        End If
    End Sub

    Public Sub BindContriPerPayrollViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
        Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        lnkinsBtn.Text = heading
        lnkinsBtn.OnClientClick = "return false"
        lnkinsBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub rgContriPerPayroll_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgContriPerPayroll.ItemInserted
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

    Protected Sub rgContriPerPayroll_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgContriPerPayroll.ItemUpdated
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

    Protected Sub rgContriPerPayroll_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgContriPerPayroll.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgPlnBenefClass.MasterTableView.GetColumn("BENEFIT_CLASSES.BEN_CLASS_CODE").CurrentFilterValue = "" Then
            rgPlnBenefClass.MasterTableView.GetColumn("BENEFIT_CLASSES.BEN_CLASS_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgPlnBenefClass.MasterTableView.GetColumn("BENEFIT_CLASSES.DESCRIPTION").CurrentFilterValue = "" Then
            rgPlnBenefClass.MasterTableView.GetColumn("BENEFIT_CLASSES.DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgPlnBenefClass.MasterTableView.GetColumn("BENEFIT_CLASSES.PAYROLL_CYCLES.PRC_CODE").CurrentFilterValue = "" Then
            rgPlnBenefClass.MasterTableView.GetColumn("BENEFIT_CLASSES.PAYROLL_CYCLES.PRC_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgContriPerPayroll_PreRender(sender As Object, e As System.EventArgs) Handles rgContriPerPayroll.PreRender
        If hfContripay.Value = "" Then
            If rgContriPerPayroll.MasterTableView.Items.Count > 0 And rgContriPerPayroll.SelectedIndexes.Count = 0 And rgContriPerPayroll.EditIndexes.Count = 0 And rgContriPerPayroll.MasterTableView.IsItemInserted <> True Then
                If rgContriPerPayroll.SelectedIndexes.Count = 0 Then
                    rgContriPerPayroll.SelectedIndexes.Add(0)
                    rgContriPerPayroll.MasterTableView.Items(0).Selected = True
                End If
            End If

            If rgContriPerPayroll.EditIndexes.Count > 0 Then
                rgContriPerPayroll.EditItems(0).Selected = True
            End If
        Else
            If rgContriPerPayroll.MasterTableView.FindItemByKeyValue("PLN_BEN_CVG_RATE_ID", Convert.ToInt32(hfContripay.Value)) IsNot Nothing Then
                rgContriPerPayroll.MasterTableView.FindItemByKeyValue("PLN_BEN_CVG_RATE_ID", Convert.ToInt32(hfContripay.Value)).Selected = True
            End If
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Gridfiltercolumn As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Gridfiltercolumn Is GridTemplateColumn Then
                Dim GridfilterTmpcolumn As GridTemplateColumn = TryCast(Gridfiltercolumn, GridTemplateColumn)
                GridfilterTmpcolumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
End Class








