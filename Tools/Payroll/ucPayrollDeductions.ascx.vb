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
'' TryCast(ucPayrollWorkComp.FindControl("hfPayInfoIdERMatch"), HiddenField).Value = hfPayrollid.Value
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
''Uma             18-Aug-15        Fixed issues in alignments
''Uma             07-Oct-15        Made Changes for loading usercontrol Ondemand
''Saranya.R       02-Nov-15        Made changes for multiple filter conditions 
''Ramsekar.K      12-Nov-15        Update Problem and filter Issues Fixed. 
''Saranya. A      09-Mar-15        Revisit with new documentation

'' Yogesh R       10-May-16        Added the If Condition while assigning the CurrentFilter function in Page_PreRender event.
''Saranya. A      26-Aug-16        Changed Payee Category combo box 
''Saranya. A      31-Aug-16        To fix Employer GL Description Column value populating issue 
''Saranya. A      13-Sep-16        To fix FrozenColumns issue
''
''Vignesh Babu.S.S 02-Dec-16       To Fix the Grid Min height issue in rgDeduction_OnGridCreated() function 
''
'' Karthik        12-20-2016       Implemented paging and changed rcbDeductionCode to client side.
''
'' Keerthana D    07-24-2020       To change header text Draft to Flex125 Draft? in rgDeduction
''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Tools_Payroll_ucPayrollDeductions
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim PDkey As String
    Dim updatedFlag As String = "N"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsCliEarnSet.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayDedERMatchModel")
        edsClientDeductions.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayDedERMatchModel")
        edsEarnDedFrequencie.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayDedERMatchModel")
        edsPayrollGL.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayDedERMatchModel")
        edsPayrollGLs.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayDedERMatchModel")
        edsEarnDedFrequencies.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayDedERMatchModel")
        sdsPayTimeCodes.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim InitInsertButton As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        InitInsertButton.Text = heading
        InitInsertButton.OnClientClick = "return false"
        InitInsertButton.Style.Add("Cursor", "default")
        GridName.MasterTableView.GetColumn("EditDeduction").Visible = False
        GridName.MasterTableView.GetColumn("DeleteDeduction").Visible = False
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgDeduction.MasterTableView.GetColumn("DEDUCTIONS.DEDUCTION_CODE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("DEDUCTIONS.DEDUCTION_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("CLIENT_DEDUCTION_DESC").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("CLIENT_DEDUCTION_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("DEDUCTIONS.DEDUCTION_CATEGORY").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("DEDUCTIONS.DEDUCTION_CATEGORY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("EARN_DED_FREQUENCIES2.FRQ_CODE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("EARN_DED_FREQUENCIES2.FRQ_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("DEDUCTION_PRIORITY").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("DEDUCTION_PRIORITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgDeduction.MasterTableView.GetColumn("PAYEE_CATEGORY").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("PAYEE_CATEGORY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("ER_PERCENT").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("ER_PERCENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgDeduction.MasterTableView.GetColumn("ER_AMOUNT").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("ER_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgDeduction.MasterTableView.GetColumn("ER_LIMIT_AMOUNT").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("ER_LIMIT_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgDeduction.MasterTableView.GetColumn("ER_PERCENT").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("ER_PERCENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgDeduction.MasterTableView.GetColumn("EARN_DED_FREQUENCIES1.FRQ_CODE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("EARN_DED_FREQUENCIES1.FRQ_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("EE_LIMIT_AMOUNT").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("EE_LIMIT_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgDeduction.MasterTableView.GetColumn("EARN_DED_FREQUENCIES.FRQ_CODE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("EARN_DED_FREQUENCIES.FRQ_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("ER_PERCENT").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("ER_PERCENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgDeduction.MasterTableView.GetColumn("DATA_TYPE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("DATA_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("DEFAULT_FLAT_AMT").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("DEFAULT_FLAT_AMT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgDeduction.MasterTableView.GetColumn("DEFAULT_PERCENT").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("DEFAULT_PERCENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgDeduction.MasterTableView.GetColumn("W2_TARGET_BOX").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("W2_TARGET_BOX").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgDeduction.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgDeduction.MasterTableView.GetColumn("CLIENT_EARNINGS.CLIENT_EARNING_DESC").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("CLIENT_EARNINGS.CLIENT_EARNING_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("CLI_EARN_SET.CLI_EAR_SET_CODE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("CLI_EARN_SET.CLI_EAR_SET_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.GL_NUMBER").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.GL_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("CLIENT_PAYROLL_GL1.GL_NUMBER").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("CLIENT_PAYROLL_GL1.GL_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.DESCRIPTION").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("CLIENT_PAYROLL_GL1.DESCRIPTION").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("CLIENT_PAYROLL_GL1.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("DEDUCTIONS.DESCRIPTION").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("DEDUCTIONS.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("CAPTION_401K").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("CAPTION_401K").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("CATEGORY_401K").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("CATEGORY_401K").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("OPT_REPORT_FIELD_1").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("OPT_REPORT_FIELD_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("OPT_REPORT_FIELD_2").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("OPT_REPORT_FIELD_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDeduction.MasterTableView.GetColumn("OPT_REPORT_FIELD_3").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("OPT_REPORT_FIELD_3").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


    End Sub

    Protected Sub rgDeduction_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDeduction.ItemCommand

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkEmployerContribFlag As CheckBox = DirectCast(e.Item.FindControl("chkEmployerContribFlag"), CheckBox)
            Dim chkEmployeeContribFlag As CheckBox = DirectCast(e.Item.FindControl("chkEmployeeContribFlag"), CheckBox)
            Dim chkIncludeinAddlCheckFlag As CheckBox = DirectCast(e.Item.FindControl("chkIncludeinAddlCheckFlag"), CheckBox)
            Dim chkDraftFlag As CheckBox = DirectCast(e.Item.FindControl("chkDraftFlag"), CheckBox)
            Dim chkActiveFlag As CheckBox = DirectCast(e.Item.FindControl("chkActiveFlag"), CheckBox)

            edsClientDeductions.InsertParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(chkEmployeeContribFlag.Checked, "Y", "N")
            edsClientDeductions.InsertParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(chkEmployerContribFlag.Checked, "Y", "N")
            edsClientDeductions.InsertParameters("INCLUDE_IN_ADDL_CHECK_FLAG").DefaultValue = IIf(chkIncludeinAddlCheckFlag.Checked, "Y", "N")
            edsClientDeductions.InsertParameters("DRAFT_FLAG").DefaultValue = IIf(chkDraftFlag.Checked, "Y", "N")
            edsClientDeductions.InsertParameters("PAYEE_CATEGORY").DefaultValue = "Y"
            edsClientDeductions.InsertParameters("EARN_DED_FRQ_ID").DefaultValue = TryCast(e.Item.FindControl("rcbFrequencyCode"), RadComboBox).SelectedValue
            edsClientDeductions.InsertParameters("DEDUCTION_ID").DefaultValue = TryCast(e.Item.FindControl("rcbDeductionCode"), RadComboBox).SelectedValue
            edsClientDeductions.InsertParameters("CLIENT_DEDUCTION_ID").DefaultValue = "0"
            edsClientDeductions.InsertParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActiveFlag.Checked, "Y", "N")

            edsClientDeductions.UpdateParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(chkEmployeeContribFlag.Checked, "Y", "N")
            edsClientDeductions.UpdateParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(chkEmployerContribFlag.Checked, "Y", "N")
            edsClientDeductions.UpdateParameters("INCLUDE_IN_ADDL_CHECK_FLAG").DefaultValue = IIf(chkIncludeinAddlCheckFlag.Checked, "Y", "N")
            edsClientDeductions.UpdateParameters("DRAFT_FLAG").DefaultValue = IIf(chkDraftFlag.Checked, "Y", "N")
            edsClientDeductions.UpdateParameters("PAYEE_CATEGORY").DefaultValue = "Y"
            edsClientDeductions.UpdateParameters("EARN_DED_FRQ_ID").DefaultValue = TryCast(e.Item.FindControl("rcbFrequencyCode"), RadComboBox).SelectedValue
            edsClientDeductions.UpdateParameters("DEDUCTION_ID").DefaultValue = TryCast(e.Item.FindControl("rcbDeductionCode"), RadComboBox).SelectedValue
            edsClientDeductions.UpdateParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActiveFlag.Checked, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PDkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLIENT_DEDUCTION_ID").ToString
                updatedFlag = "Y"
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PDkey = ""
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgDeduction.ClientSettings.Scrolling.FrozenColumnsCount = 2
            rgDeduction.ClientSettings.Scrolling.ScrollLeft = True
        End If

        If e.CommandName = "InitInsert" Then
            rgDeduction.AllowFilteringByColumn = False
            ClearFilterExpression(rgDeduction)
            rgDeduction.MasterTableView.ClearSelectedItems()
            rgDeduction.MasterTableView.SortExpressions.Clear()
        End If

        If e.CommandName = "ShowFilter" Then
            rgDeduction.AllowFilteringByColumn = True
            ClearFilterExpression(rgDeduction)
            rgDeduction.Rebind()
            TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgDeduction.AllowFilteringByColumn = False
            rgDeduction.Rebind()
            TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgDeduction)
        End If
    End Sub

    Protected Sub rgDeduction_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgDeduction.ItemDataBound



        ' Deduction ComboBox
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not DirectCast(e.Item.DataItem, PayDedERMatchModel.CLIENT_DEDUCTIONS).DEDUCTIONS.DEDUCTION_CODE Is Nothing Then
                    Dim rcbDeductionCode As RadComboBox = TryCast(e.Item.FindControl("rcbDeductionCode"), RadComboBox)
                    rcbDeductionCode.SelectedValue = DirectCast(e.Item.DataItem, PayDedERMatchModel.CLIENT_DEDUCTIONS).DEDUCTIONS.DEDUCTION_ID
                    rcbDeductionCode.Text = DirectCast(e.Item.DataItem, PayDedERMatchModel.CLIENT_DEDUCTIONS).DEDUCTIONS.DEDUCTION_CODE
                End If
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgDeduction.EditIndexes.Count > 0 Or rgDeduction.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditDeduction").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteDeduction").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                rgDeduction.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Deduction : " + DataBinder.Eval(e.Item.DataItem, "DEDUCTIONS.DEDUCTION_CODE").ToString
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
                rgDeduction.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgDeduction.MasterTableView.IsItemInserted Then     'Insert
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbDeductionCode As RadComboBox = TryCast(edititem("DEDUCTIONS.DEDUCTION_CODE").FindControl("rcbDeductionCode"), RadComboBox)
                rcbDeductionCode.Focus()

                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 33
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 34
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                TryCast(e.Item.FindControl("rntbPriority"), RadNumericTextBox).Text = 0
                TryCast(e.Item.FindControl("rntbERPercent"), RadNumericTextBox).Text = 0
                TryCast(e.Item.FindControl("rntbERAmount"), RadNumericTextBox).Text = 0
                TryCast(e.Item.FindControl("rntbERLimitAmount"), RadNumericTextBox).Text = 0
                TryCast(e.Item.FindControl("rntbEELimitAmout"), RadNumericTextBox).Text = 0
                TryCast(e.Item.FindControl("rntbDefaultFlatAmt"), RadNumericTextBox).Text = 0
                TryCast(e.Item.FindControl("rntbDefaultPercent"), RadNumericTextBox).Text = 0
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgDeduction.MasterTableView.IsItemInserted Then   'Update
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbDeductionCode As RadComboBox = TryCast(edititem("DEDUCTIONS.DEDUCTION_CODE").FindControl("rcbDeductionCode"), RadComboBox)
                rcbDeductionCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 33
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 34
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgDeduction_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgDeduction.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgDeduction_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgDeduction.ItemInserted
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

    Protected Sub rgDeduction_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgDeduction.ItemUpdated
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

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each DeductionCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf DeductionCol Is GridTemplateColumn Then
                Dim DeductionClmn As GridTemplateColumn = TryCast(DeductionCol, GridTemplateColumn)
                DeductionClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgDeduction_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDeduction.PreRender

        If PDkey = "" Then
            If rgDeduction.Items.Count > 0 And rgDeduction.EditIndexes.Count = 0 And Not rgDeduction.MasterTableView.IsItemInserted And rgDeduction.SelectedIndexes.Count = 0 Then
                rgDeduction.Items(0).Selected = True
                rgDeduction.SelectedIndexes.Add(0)
            End If
        Else
            If rgDeduction.MasterTableView.FindItemByKeyValue("CLIENT_DEDUCTION_ID", Convert.ToInt32(PDkey)) Is Nothing And updatedFlag = "N" Then
                Dim con As New OracleConnection
                Dim cmd As New OracleCommand
                Dim query As String
                con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
                Dim rowIndex As Int32 = 0

                Try
                    query = " SELECT " & _
                                " q.rnum " & _
                            " FROM " & _
                                " ( " & _
                                    " SELECT " & _
                                        " ROW_NUMBER() OVER (order by d.deduction_code) rnum " & _
                                        " , cd.client_deduction_id " & _
                                    " FROM " & _
                                        " client_deductions cd " & _
                                        " JOIN deductions d ON (d.deduction_id = cd.deduction_id and cd.client_pay_info_id = " & hfPayInfoIdDeduction.Value & " ) " & _
                                " ) q " & _
                            " WHERE " & _
                                " q.client_deduction_id = " & PDkey

                    con.Open()
                    cmd = New OracleCommand(query, con)
                    rowIndex = cmd.ExecuteScalar

                Catch ex As Exception
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
                rgDeduction.CurrentPageIndex = Math.Truncate((rowIndex - 1) / rgDeduction.PageSize)
                rgDeduction.Rebind()
            End If
            If rgDeduction.MasterTableView.FindItemByKeyValue("CLIENT_DEDUCTION_ID", Convert.ToInt32(PDkey)) IsNot Nothing Then
                rgDeduction.MasterTableView.FindItemByKeyValue("CLIENT_DEDUCTION_ID", Convert.ToInt32(PDkey)).Selected = True
            End If
        End If

        If rgDeduction.AllowFilteringByColumn Then
            TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgDeduction.AllowFilteringByColumn Then
            TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If rgDeduction.EditIndexes.Count = 1 Or rgDeduction.MasterTableView.IsItemInserted Then
            rgDeduction.ClientSettings.Selecting.AllowRowSelect = False
            rgDeduction.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgDeduction.ClientSettings.Selecting.AllowRowSelect = True

        End If

        If Request("Context") = "View" Then
            BindViewPage(rgDeduction, "Deduction")
        End If
    End Sub

    Protected Sub edsClientDeductions_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientDeductions.Inserted
        If e.Exception Is Nothing Then
            PDkey = DirectCast(e.Entity, PayDedERMatchModel.CLIENT_DEDUCTIONS).CLIENT_DEDUCTION_ID
        End If
    End Sub

    Protected Sub edsClientDeductions_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientDeductions.Inserting

        Dim clientDeduction = TryCast(e.Entity, PayDedERMatchModel.CLIENT_DEDUCTIONS)
        If clientDeduction IsNot Nothing Then
            If clientDeduction.CAPTION_401K IsNot Nothing Then
                clientDeduction.CAPTION_401K = clientDeduction.CAPTION_401K.Trim.ToUpper
            End If
            If clientDeduction.CATEGORY_401K IsNot Nothing Then
                clientDeduction.CATEGORY_401K = clientDeduction.CATEGORY_401K.Trim.ToUpper
            End If
            If clientDeduction.W2_TARGET_BOX IsNot Nothing Then
                clientDeduction.W2_TARGET_BOX = clientDeduction.W2_TARGET_BOX.Trim.ToUpper
            End If
        End If

    End Sub

    Protected Sub edsClientDeductions_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientDeductions.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgDeduction.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgDeduction, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdDeduction.Value = "", "0", hfPayInfoIdDeduction.Value)
    End Sub

    Protected Sub edsClientDeductions_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientDeductions.Updated
        If e.Exception Is Nothing Then
            PDkey = DirectCast(e.Entity, PayDedERMatchModel.CLIENT_DEDUCTIONS).CLIENT_DEDUCTION_ID
            updatedFlag = "Y"
        End If
    End Sub

    Protected Sub edsClientDeductions_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientDeductions.Updating

        Dim clientDeduction = TryCast(e.Entity, PayDedERMatchModel.CLIENT_DEDUCTIONS)
        If clientDeduction IsNot Nothing Then
            If clientDeduction.CAPTION_401K IsNot Nothing Then
                clientDeduction.CAPTION_401K = clientDeduction.CAPTION_401K.Trim.ToUpper
            End If
            If clientDeduction.CATEGORY_401K IsNot Nothing Then
                clientDeduction.CATEGORY_401K = clientDeduction.CATEGORY_401K.Trim.ToUpper
            End If
            If clientDeduction.W2_TARGET_BOX IsNot Nothing Then
                clientDeduction.W2_TARGET_BOX = clientDeduction.W2_TARGET_BOX.Trim.ToUpper
            End If
        End If
    End Sub
End Class
