'=====================================================================================
'' Purpose : To Add ProcedureGroup,Procedure Group Ranges,Revenue Share
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Vigneshwari             14-Apr-2015           Initial

''  Vigneshwari              25-Aug-2015          Remove the restriction for default flag in ranges grid
''
''  Vigneshwari              03-Sep-2015          Change Caption Our % to Vivature %
''
''  Palani                   02-Oct-2015          Added the new model PMContractSetup instead of PMModel
''
'' Yogesh                    02-Nov-2015          Removed the Refresh text in grid.
'' 
'' Vigneshwari               13-Nov-2015          Change caption for procedure group,ranges grid
''
'' Vigneshwari               12-Jan-2015          Remove validation of Vivature % 0.01 to 100
''
'' Vigneshwari               12-Jan-2015          Validation range for School % 0.01 to 100 Changed to 0.00 to 100
''
'' Vigneshwari               18-Jan-2015          pass proc_code_from and proc_code_to value in single quotes in  edsProcGroupRanges_Inserting  
''                                                and edsProcGroupRanges_Updating event 
'=====================================================================================
' Need to Pass Parameters to this  hidden field
'
'hfContractID  --        pass the contract id of contract grid
'hfRevHealthCenterid  -  selected healthcenter value
'hfTierType          -   selected tier type value from contract grid
'hfContractMode      -   Contract gris is in edit mode or not
'hfContractEditInsert -  is edit or Insert Contract Grid

'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services

Partial Class Tools_ucRevenueShare
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim l_ProcGrpName As String
    Dim conTier, conProcode, conPeriodMet, conProcGroup As OracleConnection
    Dim cmdTier, cmdProcgroup, cmdPeriodMet, cmdProcedureGrp As OracleCommand
    Dim l_tier_value, l_proc_range_count, l_tier_count, rtbcodefrom, rcbcodeto, rtbProcCost, PeriodMetValue, ProcedureGroupCount As String
    Dim chkActive As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        edsProcGroupRanges.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PMContractSetup")
        edsProcGroups.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PMContractSetup")
        edsRevenueShare.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PMContractSetup")

        lblError.Text = ""
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPMSystem.asmx"))

        hfRevShareEditInsert.Value = ""
        hfRangesEditInsert.Value = ""
        hfContractEditInsert.Value = ""


    End Sub

    '' Procedure Group Grid
    Protected Sub rgProcGroup_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgProcGroup.ItemCommand


        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkDefault As CheckBox = DirectCast(e.Item.FindControl("chkDefault"), CheckBox)
            edsProcGroups.InsertParameters("DEFAULT_FLAG").DefaultValue = IIf(chkDefault.Checked, "Y", "N")
            edsProcGroups.UpdateParameters("DEFAULT_FLAG").DefaultValue = IIf(chkDefault.Checked, "Y", "N")

        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                hfProcGroupKeyValue.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_PROC_GROUP_ID").ToString

            End If
        End If

        If e.CommandName = "Edit" Then
            rgRevenueShare.SelectedIndexes.Clear()
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            hfProcGroupKeyValue.Value = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgProcGroup.ClientSettings.Selecting.AllowRowSelect = False
            rgProcGroup.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgProcGroup.ClientSettings.Selecting.AllowRowSelect = True
            rgProcGroup.ClientSettings.EnablePostBackOnRowClick = True
        End If


        '' while insert ProcGroup display ranges commandItem
        If e.CommandName = "InitInsert" Then
            hfProcGroupID.Value = ""

            rgRanges.MasterTableView.IsItemInserted = False
            If rgRanges.EditItems.Count > 0 Then
                rgRanges.EditItems(0).Edit = False

            End If

            rgRevenueShare.MasterTableView.IsItemInserted = False
            If rgRevenueShare.EditItems.Count > 0 Then
                rgRevenueShare.EditItems(0).Edit = False

            End If

        End If


        If e.CommandName = "RowClick" Then
            hfdefault.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DEFAULT_FLAG").ToString
            hfProcGroupID.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_PROC_GROUP_ID").ToString
            rgProcGroup.ClientSettings.Selecting.AllowRowSelect = True
            rgProcGroup.ClientSettings.EnablePostBackOnRowClick = True
            hfRangesKeyValue.Value = ""
            hfRevShareKeyValue.Value = ""
            rgRevenueShare.Rebind()
            rgRanges.Rebind()

        End If

    End Sub

    Protected Sub rgProcGroup_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgProcGroup.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then

            Dim cmdItem As GridCommandItem = DirectCast(rgProcGroup.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
            Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)


            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn.Text = "Edit Procedure Group : " + DataBinder.Eval(e.Item.DataItem, "PM_PROC_GROUP_NAME").ToString
                l_ProcGrpName = DataBinder.Eval(e.Item.DataItem, "PM_PROC_GROUP_NAME").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If


            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn.Text = "Add Procedure Group"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")

            End If


            If rgProcGroup.EditIndexes.Count > 0 Or rgProcGroup.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteColumn").Controls(0), ImageButton).Visible = False
                End If

            End If


            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgProcGroup.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 204
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 205
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgProcGroup.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 204
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 205
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If


            '' To find period met value count

            If Not rgProcGroup.MasterTableView.IsItemInserted Then
                Dim l_ProcGroupID As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_PROC_GROUP_ID").ToString
                Try
                    conPeriodMet = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))


                    Dim PeriodMetValue As String = " SELECT " & _
                                                       " PERIOD_MET_VALUE " & _
                                                     " FROM " & _
                                                        " PM_PROC_GRP_PER_MET_VAL " & _
                                                     " WHERE " & _
                                                          " PM_PROC_GROUP_ID=" & l_ProcGroupID


                    conPeriodMet.Open()
                    cmdPeriodMet = New OracleCommand(PeriodMetValue, conPeriodMet)

                    Dim PeriodMetValueCount As String = cmdPeriodMet.ExecuteScalar()
                    If PeriodMetValueCount <> Nothing Then
                        TryCast(e.Item.FindControl("lblPeriodMetValue"), Label).Text = PeriodMetValueCount
                    End If

                Catch ex As Exception
                    lblError.Text = "Problem in getting Period Met Value"
                    e.Canceled = True

                Finally
                    cmdPeriodMet.Dispose()
                    conPeriodMet.Close()
                End Try

            End If

        End If

    End Sub

    Protected Sub rgProcGroup_PreRender(sender As Object, e As System.EventArgs) Handles rgProcGroup.PreRender

        If hfProcGroupKeyValue.Value = "" Then
            If rgProcGroup.Items.Count > 0 And rgProcGroup.EditIndexes.Count = 0 And Not rgProcGroup.MasterTableView.IsItemInserted And rgProcGroup.SelectedIndexes.Count = 0 Then
                rgProcGroup.Items(0).Selected = True
                rgProcGroup.SelectedIndexes.Add(0)
                rgProcGroup.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgProcGroup.MasterTableView.FindItemByKeyValue("PM_PROC_GROUP_ID", Convert.ToInt32(hfProcGroupKeyValue.Value)) IsNot Nothing Then
                rgProcGroup.MasterTableView.FindItemByKeyValue("PM_PROC_GROUP_ID", Convert.ToInt32(hfProcGroupKeyValue.Value)).Selected = True
                hfProcGroupID.Value = rgProcGroup.SelectedValue
            End If

        End If

        If rgProcGroup.EditIndexes.Count > 0 Then
            rgProcGroup.EditItems(0).Selected = True
            rgProcGroup.EditItems(0).FireCommandEvent("RowClick", "")
        End If


        If rgProcGroup.Items.Count = 0 Then
            hfProcGroupID.Value = ""
            rgRevenueShare.Rebind()
            rgRanges.Rebind()
        End If

        ''when edit rgProcGroup
        If rgProcGroup.EditIndexes.Count = 1 And Not rgProcGroup.MasterTableView.IsItemInserted Then

            hfProcGroupMode.Value = "Edit"
        Else
            hfProcGroupMode.Value = ""
        End If

        If rgProcGroup.EditIndexes.Count = 1 Or rgProcGroup.MasterTableView.IsItemInserted Then
            rgProcGroup.ClientSettings.Selecting.AllowRowSelect = False
            rgProcGroup.ClientSettings.EnablePostBackOnRowClick = False
        End If

    End Sub

    Protected Sub rgProcGroup_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgProcGroup.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgProcGroup_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgProcGroup.ItemInserted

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

    Protected Sub rgProcGroup_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgProcGroup.ItemUpdated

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

    Protected Sub edsProcGroups_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProcGroups.Inserted, edsProcGroups.Updated
        If e.Exception Is Nothing Then
            hfProcGroupKeyValue.Value = DirectCast(e.Entity, PMContractSetupModel.PM_PROC_GROUPS).PM_PROC_GROUP_ID
            hfdefault.Value = DirectCast(e.Entity, PMContractSetupModel.PM_PROC_GROUPS).DEFAULT_FLAG
        End If

    End Sub

    ''Ranges Grid

    Protected Sub rgRanges_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgRanges.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)


            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then

                Dim cmdItem As GridCommandItem = DirectCast(rgRanges.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim l_RangeFrom As String = DataBinder.Eval(e.Item.DataItem, "PROC_CODE_FROM")
                Dim l_RangeTo As String = DataBinder.Eval(e.Item.DataItem, "PROC_CODE_TO")

                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn.Text = "Edit Procedure Group Range :  " + l_RangeFrom + " - " + l_RangeTo
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")

            End If



            If e.Item.OwnerTableView.IsItemInserted Then
                Dim cmdItem As GridCommandItem = DirectCast(rgRanges.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn.Text = "Add Procedure Group Range"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")

            End If


            If rgRanges.EditIndexes.Count > 0 Or rgRanges.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteColumn").Controls(0), ImageButton).Visible = False
                End If

            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRanges.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbProcGroupRange As RadComboBox = TryCast(edititem("PROC_CODE_FROM").FindControl("rcbcodefrom"), RadComboBox)
                    rcbProcGroupRange.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 305
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 306
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If


            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode Then
                Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
                Dim chkEditActiveFlag As CheckBox = DirectCast(item.FindControl("chkEditActiveFlag"), CheckBox)
                If rgRanges.MasterTableView.IsItemInserted Then
                    chkEditActiveFlag.Checked = True
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRanges.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbProcGroupRange As RadComboBox = TryCast(edititem("PROC_CODE_FROM").FindControl("rcbcodefrom"), RadComboBox)
                    rcbProcGroupRange.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 305
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 306
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

            '' To set default proc cost to 0 when insert and edit
            If e.Item.OwnerTableView.IsItemInserted And e.Item.IsInEditMode Then
                TryCast(e.Item.FindControl("rtbProcCost"), RadNumericTextBox).Text = 0

            End If



        End If

        If rgRanges.MasterTableView.Items.Count <> 0 And rgRanges.MasterTableView.IsItemInserted <> True Then
            If rgRanges.SelectedIndexes.Count = 0 And rgRanges.EditIndexes.Count = 0 Then
                rgRanges.SelectedIndexes.Add(0)
                rgRanges.MasterTableView.Items(0).Selected = True
            End If
        End If

    End Sub

    Protected Sub rcbcodefrom_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If rtbcodefrom <> "" Then
            TryCast(sender, RadComboBox).Text = rtbcodefrom
        End If
    End Sub

    Protected Sub rcbcodeto_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If rcbcodeto <> "" Then
            TryCast(sender, RadComboBox).Text = rcbcodeto
        End If
    End Sub

    Protected Sub rtbProcCost_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If rtbProcCost <> "" Then
            TryCast(sender, RadNumericTextBox).Text = rtbProcCost
        End If
    End Sub

    Protected Sub chkActiveFlag_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If chkActive <> "False" And chkActive <> "" Then
            TryCast(sender, CheckBox).Checked = chkActive
        End If
    End Sub

    Protected Sub rgRanges_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRanges.ItemUpdated

        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        rtbcodefrom = TryCast(edititem.FindControl("rcbcodefrom"), RadComboBox).Text
        rcbcodeto = TryCast(edititem.FindControl("rcbcodeto"), RadComboBox).Text
        rtbProcCost = TryCast(edititem.FindControl("rtbProcCost"), RadNumericTextBox).Text
        chkActive = TryCast(edititem.FindControl("chkEditActiveFlag"), CheckBox).Checked

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If


        If l_proc_range_count > 0 Then
            e.KeepInEditMode = True
        End If
    End Sub

    Protected Sub rgRanges_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRanges.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If


    End Sub

    Protected Sub rgRanges_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRanges.ItemInserted

        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        rtbcodefrom = TryCast(edititem.FindControl("rcbcodefrom"), RadComboBox).Text
        rcbcodeto = TryCast(edititem.FindControl("rcbcodeto"), RadComboBox).Text
        rtbProcCost = TryCast(edititem.FindControl("rtbProcCost"), RadNumericTextBox).Text
        chkActive = TryCast(edititem.FindControl("chkEditActiveFlag"), CheckBox).Checked


        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

        If l_proc_range_count > 0 Then
            e.KeepInInsertMode = True
        End If

    End Sub

    Protected Sub edsProcGroupRanges_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProcGroupRanges.Inserted, edsProcGroupRanges.Updated
        If e.Exception Is Nothing Then
            hfRangesKeyValue.Value = DirectCast(e.Entity, PMContractSetupModel.PM_PROC_GROUP_RANGES).PM_PROC_GRP_RANGE_ID
        End If
    End Sub

    Protected Sub edsProcGroupRanges_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsProcGroupRanges.Inserting
        Dim l_proc_grp_range As PMContractSetupModel.PM_PROC_GROUP_RANGES = TryCast(e.Entity, PMContractSetupModel.PM_PROC_GROUP_RANGES)
        If l_proc_grp_range IsNot Nothing Then

            Dim Procgroup As String

            ''To find Procedure code is overlap when insert

            Try
                conProcode = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))


                Procgroup = " SELECT " & _
                                                   " COUNT(*)" & _
                            " FROM " & _
                                                   " pm_proc_groups ppg " & _
                                                   " JOIN pm_proc_group_ranges	ppgr ON ( ppgr.pm_proc_group_id = ppg.pm_proc_group_id )" & _
                            " WHERE " & _
                                                   " ppg.pm_contract_id = " & hfContractID.Value & _
                                                   " AND ppgr.active_flag='Y' " & _
                                                   " AND " & _
                                                         "(" & _
                                                                 "  '" & l_proc_grp_range.PROC_CODE_FROM & "'  BETWEEN ppgr.proc_code_from AND ppgr.proc_code_to " & _
                                                             " OR " & _
                                                                 "  '" & l_proc_grp_range.PROC_CODE_TO & "' BETWEEN ppgr.proc_code_from AND ppgr.proc_code_to" & _
                                                             " OR  " & _
                                                                 " (  " & _
                                                                     " ppgr.proc_code_from BETWEEN '" & l_proc_grp_range.PROC_CODE_FROM & "' AND '" & l_proc_grp_range.PROC_CODE_TO & "' " & _
                                                                     " OR    " & _
                                                                    " ppgr.proc_code_to BETWEEN '" & l_proc_grp_range.PROC_CODE_FROM & "' AND '" & l_proc_grp_range.PROC_CODE_TO & "' " & _
                                                                 " ) " & _
                                                        " )"


                conProcode.Open()
                cmdProcgroup = New OracleCommand(Procgroup, conProcode)
                l_proc_range_count = cmdProcgroup.ExecuteScalar()
                If l_proc_range_count > 0 Then

                    'e.ExceptionHandled = True
                    e.Cancel = True
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Error: Procedure Code is overlapping")
                End If

            Catch ex As Exception
                lblError.Text = "Problem in getting Procedure Code Overlapping count"
                e.Cancel = True
            Finally
                cmdProcgroup.Dispose()
                conProcode.Close()
            End Try
        End If
    End Sub

    Protected Sub edsProcGroupRanges_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsProcGroupRanges.Updating
        Dim l_proc_grp_range As PMContractSetupModel.PM_PROC_GROUP_RANGES = TryCast(e.Entity, PMContractSetupModel.PM_PROC_GROUP_RANGES)
        If l_proc_grp_range IsNot Nothing Then

            Dim Procgroup As String


            ''To find Procedure code is overlap when edit

            Try
                conProcode = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))


                Procgroup = " SELECT " & _
                                           " COUNT(*)" & _
                            " FROM " & _
                                            " pm_proc_groups ppg " & _
                                            " JOIN pm_proc_group_ranges	ppgr ON ( ppgr.pm_proc_group_id = ppg.pm_proc_group_id )" & _
                             " WHERE" & _
                                             " ppg.pm_contract_id = " & hfContractID.Value & _
                                             " AND ppgr.active_flag='Y' " & _
                                             " AND " & _
                                             "(" & _
                                                      "  '" & l_proc_grp_range.PROC_CODE_FROM & "' BETWEEN ppgr.proc_code_from AND ppgr.proc_code_to " & _
                                              " OR " & _
                                                     "  '" & l_proc_grp_range.PROC_CODE_TO & "' BETWEEN ppgr.proc_code_from AND ppgr.proc_code_to" & _
                                              " OR  " & _
                                                      "(  " & _
                                                          " ppgr.proc_code_from BETWEEN '" & l_proc_grp_range.PROC_CODE_FROM & "' AND '" & l_proc_grp_range.PROC_CODE_TO & "' " & _
                                                          " OR    " & _
                                                          " ppgr.proc_code_to BETWEEN '" & l_proc_grp_range.PROC_CODE_FROM & "' AND '" & l_proc_grp_range.PROC_CODE_TO & "' " & _
                                                       ") " & _
                                                 " )" & _
                                                 " AND ppgr.pm_proc_grp_range_id <> " & l_proc_grp_range.PM_PROC_GRP_RANGE_ID & ""


                conProcode.Open()
                cmdProcgroup = New OracleCommand(Procgroup, conProcode)
                l_proc_range_count = cmdProcgroup.ExecuteScalar()
                If l_proc_range_count > 0 Then

                    'e.ExceptionHandled = True
                    e.Cancel = True
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Error: Procedure Code is overlapping")
                End If

            Catch ex As Exception
                lblError.Text = "Problem in getting Procedure Code Overlapping count"
                e.Cancel = True
            Finally
                cmdProcgroup.Dispose()
                conProcode.Close()
            End Try
        End If
    End Sub

    Protected Sub rgRanges_PreRender(sender As Object, e As System.EventArgs) Handles rgRanges.PreRender
        If hfRangesKeyValue.Value <> "" Then
            If rgRanges.MasterTableView.FindItemByKeyValue("PM_PROC_GRP_RANGE_ID", Convert.ToInt32(hfRangesKeyValue.Value)) IsNot Nothing Then
                rgRanges.MasterTableView.FindItemByKeyValue("PM_PROC_GRP_RANGE_ID", Convert.ToInt32(hfRangesKeyValue.Value)).Selected = True
            End If
        End If
    End Sub

    Protected Sub rgRanges_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRanges.ItemCommand
        Dim whereConditon As String = ""
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                hfRangesKeyValue.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_PROC_GRP_RANGE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            hfRangesKeyValue.Value = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRangesEditInsert.Value = "True"
            rgRanges.ClientSettings.Selecting.AllowRowSelect = False
            rgRanges.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgRanges.ClientSettings.Selecting.AllowRowSelect = True
        End If


        Dim chkEditActiveFlag As CheckBox = DirectCast(e.Item.FindControl("chkEditActiveFlag"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsProcGroupRanges.InsertParameters("ACTIVE_FLAG").DefaultValue = IIf(chkEditActiveFlag.Checked, "Y", "N")
            edsProcGroupRanges.InsertParameters("PROC_CODE_FROM").DefaultValue = TryCast(e.Item.FindControl("rcbcodefrom"), RadComboBox).Text
            edsProcGroupRanges.InsertParameters("PROC_CODE_TO").DefaultValue = TryCast(e.Item.FindControl("rcbcodeto"), RadComboBox).Text
        End If
        If e.CommandName = "Update" Then
            edsProcGroupRanges.UpdateParameters("ACTIVE_FLAG").DefaultValue = IIf(chkEditActiveFlag.Checked, "Y", "N")
            edsProcGroupRanges.UpdateParameters("PROC_CODE_FROM").DefaultValue = TryCast(e.Item.FindControl("rcbcodefrom"), RadComboBox).Text
            edsProcGroupRanges.UpdateParameters("PROC_CODE_TO").DefaultValue = TryCast(e.Item.FindControl("rcbcodeto"), RadComboBox).Text
        End If


        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim codefrom As String = TryCast(e.Item.FindControl("rcbcodefrom"), RadComboBox).Text
            Dim codeto As String = TryCast(e.Item.FindControl("rcbcodeto"), RadComboBox).Text
            If e.CommandName = "Update" Then
                Dim ProcgroupRange As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_PROC_GRP_RANGE_ID").ToString()
                whereConditon = "  AND ppgr.pm_proc_grp_range_id <> " & ProcgroupRange
            End If
        End If

    End Sub


    '' RevenueShare Grid

    Protected Sub rgRevenueShare_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRevenueShare.ItemCommand
        Dim whereCond As String = ""
        Dim TierValue As String

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRevShareEditInsert.Value = "True"
            rgRevenueShare.ClientSettings.Selecting.AllowRowSelect = False
            rgRevenueShare.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgRevenueShare.ClientSettings.Selecting.AllowRowSelect = True
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Or e.CommandName = "Update" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                hfRevShareKeyValue.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_REV_SHARE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            hfRevShareKeyValue.Value = ""
        End If


        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then

            Dim tierfrom As String = TryCast(e.Item.FindControl("rtbtierfrom"), RadNumericTextBox).Text
            Dim tierto As String = TryCast(e.Item.FindControl("rtbTierTo"), RadNumericTextBox).Text
            If e.CommandName = "Update" Then
                Dim ProcgroupRange As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_REV_SHARE_ID").ToString()
                whereCond = "  AND prs.pm_rev_share_id  <> " & ProcgroupRange
            End If

            ''To find tier value Overlap condition

            Try
                conProcode = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))


                TierValue = " SELECT " & _
                                                   " COUNT(*)" & _
                                           " FROM " & _
                                                   " pm_revenue_shares prs " & _
                                            " WHERE" & _
                                                             " prs.pm_proc_group_id =  " & hfProcGroupID.Value & _
                                                   " AND " & _
                                                   "(" & _
                                                         "(" & _
                                                             "  " & tierfrom & "  BETWEEN prs.tier_from_value  AND prs.tier_to_value " & _
                                                             " OR " & _
                                                             "  " & tierto & " BETWEEN prs.tier_from_value  AND prs.tier_to_value" & _
                                                             ")" & _
                                                            " OR " & _
                                                        " ( " & _
                                                          "prs.tier_from_value BETWEEN " & tierfrom & " AND " & tierto & _
                                                        " OR   " & _
                                                       " prs.tier_to_value BETWEEN " & tierfrom & " AND " & tierto & _
                                                             "  ) " & _
                                                             ")" &
                                                     whereCond


                conProcode.Open()
                cmdProcgroup = New OracleCommand(TierValue, conProcode)
                l_tier_count = cmdProcgroup.ExecuteScalar()
                If l_tier_count > 0 Then
                    e.Canceled = True

                    RadAjaxManager.GetCurrent(Me.Page).Alert("Error: Tier Value is overlapping")
                End If

            Catch ex As Exception
                lblError.Text = "Problem in Tier Value overlapping Count"
                e.Canceled = True
            Finally
                cmdProcgroup.Dispose()
                conProcode.Close()
            End Try
        End If

    End Sub

    Protected Sub rgRevenueShare_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgRevenueShare.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim cmdItem As GridCommandItem = DirectCast(rgRevenueShare.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
            Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim l_TierAmountFrom As String = String.Format("{0:n2}", DataBinder.Eval(e.Item.DataItem, "TIER_FROM_VALUE"))
                Dim l_TierAmountTo As String = String.Format("{0:n2}", DataBinder.Eval(e.Item.DataItem, "TIER_TO_VALUE"))
                Dim l_TierCountFrom As String = String.Format("{0:n0}", DataBinder.Eval(e.Item.DataItem, "TIER_FROM_VALUE"))
                Dim l_TierCountTo As String = String.Format("{0:n0}", DataBinder.Eval(e.Item.DataItem, "TIER_TO_VALUE"))
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                If hfTierType.Value = "INS_PAID_AMOUNT" Then
                    lnkinsBtn.Text = "Edit Revenue Share : " + l_TierAmountFrom + " - " + l_TierAmountTo
                ElseIf hfTierType.Value = "BILLED_CLAIM_COUNT" Then
                    lnkinsBtn.Text = "Edit Revenue Share : " + l_TierCountFrom + " - " + l_TierCountTo
                End If
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn.Text = "Add Revenue Share"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If rgRevenueShare.EditIndexes.Count > 0 Or rgRevenueShare.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteColumn").Controls(0), ImageButton).Visible = False
                End If

            End If

            '' To find Maximum of Tier Value
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted Then

                If hfProcGroupID.Value <> "" And rgRevenueShare.Items.Count > 0 Then

                    Try
                        conTier = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
                        Dim tierValue As String = String.Format(" SELECT MAX(TIER_TO_VALUE) " & _
                                                                " FROM " & _
                                                                   " PM_REVENUE_SHARES " & _
                                                                " WHERE   PM_PROC_GROUP_ID = {0}", hfProcGroupID.Value)

                        conTier.Open()
                        cmdTier = New OracleCommand(tierValue, conTier)
                        l_tier_value = cmdTier.ExecuteScalar()

                    Catch ex As Exception
                        lblError.Text = "Problem in getting Maximum of Tier Value"
                        e.Canceled = True
                    Finally
                        cmdTier.Dispose()
                        conTier.Close()
                    End Try

                End If

            End If


            If hfTierType.Value = "INS_PAID_AMOUNT" Then

                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted Then '' Insert
                    Dim rtbtierfrom = TryCast(e.Item.FindControl("rtbtierfrom"), RadNumericTextBox)
                    rtbtierfrom.Text = l_tier_value + 0.01
                    rtbtierfrom.NumberFormat.DecimalDigits = "2"
                    Dim lblType = TryCast(e.Item.FindControl("lblEType"), Label)
                    lblType.Text = "Amount"
                    Dim rtbtierto = TryCast(e.Item.FindControl("rtbTierTo"), RadNumericTextBox)
                    rtbtierto.NumberFormat.DecimalDigits = "2"
                ElseIf e.Item.IsInEditMode Then '' Edit
                    Dim rtbtierfrom = TryCast(e.Item.FindControl("rtbtierfrom"), RadNumericTextBox)
                    rtbtierfrom.NumberFormat.DecimalDigits = "2"
                    Dim lblType = TryCast(e.Item.FindControl("lblEType"), Label)
                    lblType.Text = "Amount"
                    Dim rtbtierto = TryCast(e.Item.FindControl("rtbTierTo"), RadNumericTextBox)
                    rtbtierto.NumberFormat.DecimalDigits = "2"

                Else
                    TryCast(e.Item.FindControl("lblType"), Label).Text = "Amount"

                    TryCast(e.Item.FindControl("lblTierFrom"), Label).Text = String.Format("{0:n2}", Decimal.Parse(TryCast(e.Item.FindControl("lblTierFrom"), Label).Text))
                    TryCast(e.Item.FindControl("lblTierto"), Label).Text = String.Format("{0:n2}", Decimal.Parse(TryCast(e.Item.FindControl("lblTierto"), Label).Text))
                End If

            Else

                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted Then    '' Insert
                    Dim rtbtierfrom = TryCast(e.Item.FindControl("rtbtierfrom"), RadNumericTextBox)
                    If l_tier_value = Nothing Then
                        rtbtierfrom.Text = "0"
                    Else
                        rtbtierfrom.Text = l_tier_value + 1
                    End If
                    rtbtierfrom.NumberFormat.DecimalDigits = "0"
                    Dim rtbtierto = TryCast(e.Item.FindControl("rtbTierTo"), RadNumericTextBox)
                    Dim lblType = TryCast(e.Item.FindControl("lblEType"), Label)
                    lblType.Text = "Count"
                    rtbtierfrom.MinValue = "0"
                    rtbtierto.MinValue = "0"
                    rtbtierto.NumberFormat.DecimalDigits = "0"

                ElseIf e.Item.IsInEditMode Then '' Edit
                    Dim rtbtierfrom = TryCast(e.Item.FindControl("rtbtierfrom"), RadNumericTextBox)
                    rtbtierfrom.Type = NumericType.Number
                    rtbtierfrom.MinValue = "0"
                    rtbtierfrom.NumberFormat.DecimalDigits = "0"
                    Dim lblType = TryCast(e.Item.FindControl("lblEType"), Label)
                    lblType.Text = "Count"
                    Dim rtbtierto = TryCast(e.Item.FindControl("rtbTierTo"), RadNumericTextBox)
                    rtbtierto.Type = NumericType.Number
                    rtbtierto.MinValue = "0"
                    rtbtierto.NumberFormat.DecimalDigits = "0"
                Else
                    TryCast(e.Item.FindControl("lblType"), Label).Text = "Count"
                    TryCast(e.Item.FindControl("lblTierFrom"), Label).Text = String.Format("{0:n0}", Decimal.Parse(TryCast(e.Item.FindControl("lblTierFrom"), Label).Text))
                    TryCast(e.Item.FindControl("lblTierto"), Label).Text = String.Format("{0:n0}", Decimal.Parse(TryCast(e.Item.FindControl("lblTierto"), Label).Text))

                End If

            End If


            ''To set focus,TabIndex when insert
            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRevenueShare.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 105
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 106
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            ''To set focus,TabIndex when edit
            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRevenueShare.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 105
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 106
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If

        If rgRevenueShare.MasterTableView.Items.Count <> 0 And rgRevenueShare.MasterTableView.IsItemInserted <> True Then
            If rgRevenueShare.SelectedIndexes.Count = 0 And rgRevenueShare.EditIndexes.Count = 0 Then
                rgRevenueShare.SelectedIndexes.Add(0)
                rgRevenueShare.MasterTableView.Items(0).Selected = True
            End If
        End If
    End Sub

    Protected Sub rgRevenueShare_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRevenueShare.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRevenueShare_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRevenueShare.ItemInserted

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

    Protected Sub rgRevenueShare_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRevenueShare.ItemUpdated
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

    Protected Sub rgRevenueShare_PreRender(sender As Object, e As System.EventArgs) Handles rgRevenueShare.PreRender

        If hfRevShareKeyValue.Value <> "" Then
            If rgRevenueShare.MasterTableView.FindItemByKeyValue("PM_REV_SHARE_ID", Convert.ToInt32(hfRevShareKeyValue.Value)) IsNot Nothing Then
                rgRevenueShare.MasterTableView.FindItemByKeyValue("PM_REV_SHARE_ID", Convert.ToInt32(hfRevShareKeyValue.Value)).Selected = True
            End If
        End If


    End Sub

    Protected Sub edsRevenueShare_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRevenueShare.Inserted, edsRevenueShare.Updated
        If e.Exception Is Nothing Then
            hfRevShareKeyValue.Value = DirectCast(e.Entity, PMContractSetupModel.PM_REVENUE_SHARES).PM_REV_SHARE_ID
        End If
    End Sub

End Class
