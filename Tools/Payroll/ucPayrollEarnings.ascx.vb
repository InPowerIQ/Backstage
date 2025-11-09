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
'' TryCast(ucPayrollGL.FindControl("hfPayInfoIdGL"), HiddenField).Value = hfPayrollid.Value
''
''================================================================================================================================
''
''Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''  Saranya.K       13-Mar-14       Intial
''  Uma             11-Aug-15       Earnings Grid functionality & Alignments
''  Palani          05-Oct-15       Added new model (PayHoursEarningModel) and removed PayrollMoel for performance issue.
''  Uma             07-Oct-15       Made Changes for loading usercontrol Ondemand
'' Saranya.R        02-Nov-15        Made changes for multiple filter conditions
'' KaviKumar        11-Nov-15       To fix the Save Changes and Cancel Changes alerts
''  Ramsekar.K      09-Mar-15       In rcbEarning_OnClientSelectedIndexChanged, implemented the missing return list parameter.
''                                  Order by implemented to Drop down lists. Caption changes, maxlength and alignment issue fixed.
'' Yogesh R       11-May-16        Added the If Condition while assigning the CurrentFilter function in Page_PreRender event.
'' Saranya. A     23-Sep-16        To fix FrozenColumns issue  
'' Nandhinidevi   07-Dec-16        Fixed issue with grid height and solve the Problem in
''                                 Non cash Deduction column ,it does not save the record after Clicking ok Button in alert box.
''
'' Karthik          20-Dec-16       Added paging and changed rcbEarning to client side.
'' Kavitha N       24-Jul-19       Added New Constraint in rcbDataType Combobox "UNIT_DEFAULT".
'' Naveen Kumar S  16-Jan-20       Added 4 decimal places on the "Default Unit Rate"
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Tools_Payroll_ucPayrollEarnings
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim EarningKey As String = ""
    Dim TaxExculsionKey As String = ""
    Dim updatedFlag As String = "N"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsClientEarnings.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayHoursEarningModel")
        edsEarnDedFrequencies.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayHoursEarningModel")
        edsEarningsTaxExclusions.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayHoursEarningModel")
        edsTaxTypeCode.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayHoursEarningModel")
        sdsNonCashFlag.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsClientPayrollGl.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayHoursEarningModel")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgEarnings.MasterTableView.GetColumn("EARNINGS.EARNING_CODE").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("EARNINGS.EARNING_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgEarnings.MasterTableView.GetColumn("CLIENT_EARNING_DESC").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("CLIENT_EARNING_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgEarnings.MasterTableView.GetColumn("TIME_CLOCK_EARNING_CODE").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("TIME_CLOCK_EARNING_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgEarnings.MasterTableView.GetColumn("EARN_DED_FREQUENCIES.FRQ_CODE").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("EARN_DED_FREQUENCIES.FRQ_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgEarnings.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.GL_NUMBER").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.GL_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgEarnings.MasterTableView.GetColumn("EARNINGS.WAGE_TYPE").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("EARNINGS.WAGE_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgEarnings.MasterTableView.GetColumn("DATA_TYPE").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("DATA_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgEarnings.MasterTableView.GetColumn("UNIT_RATE").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("UNIT_RATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgEarnings.MasterTableView.GetColumn("W2_TARGET_BOX").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("W2_TARGET_BOX").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgEarnings.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgEarnings.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgEarnings.MasterTableView.GetColumn("CLIENT_DEDUCTIONS1.CLIENT_DEDUCTION_DESC").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("CLIENT_DEDUCTIONS1.CLIENT_DEDUCTION_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgEarnings.MasterTableView.GetColumn("EARNINGS.DESCRIPTION").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("EARNINGS.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgEarnings.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.DESCRIPTION").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTaxExclusions.MasterTableView.GetColumn("TAX_TYPE_CODES.TAX_TYP_CODE").CurrentFilterValue = "" Then
            rgTaxExclusions.MasterTableView.GetColumn("TAX_TYPE_CODES.TAX_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTaxExclusions.MasterTableView.GetColumn("TAX_TYPE_CODES.TAX_AUTHORITY").CurrentFilterValue = "" Then
            rgTaxExclusions.MasterTableView.GetColumn("TAX_TYPE_CODES.TAX_AUTHORITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTaxExclusions.MasterTableView.GetColumn("TAX_TYPE_CODES.DESCRIPTION").CurrentFilterValue = "" Then
            rgTaxExclusions.MasterTableView.GetColumn("TAX_TYPE_CODES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub edsClientEarnings_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientEarnings.Inserting
        Dim clientEarning = TryCast(e.Entity, PayHoursEarningModel.CLIENT_EARNINGS)
        If clientEarning IsNot Nothing Then
            If clientEarning.W2_TARGET_BOX IsNot Nothing Then
                clientEarning.W2_TARGET_BOX = clientEarning.W2_TARGET_BOX.Trim.ToUpper
            End If
            If clientEarning.TIME_CLOCK_EARNING_CODE IsNot Nothing Then
                clientEarning.TIME_CLOCK_EARNING_CODE = clientEarning.TIME_CLOCK_EARNING_CODE.Trim.ToUpper
            End If
        End If
    End Sub

    Protected Sub edsClientEarnings_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientEarnings.Inserted
        If e.Exception Is Nothing Then
            EarningKey = DirectCast(e.Entity, PayHoursEarningModel.CLIENT_EARNINGS).CLIENT_EARNING_ID
        End If
    End Sub

    Protected Sub edsClientEarnings_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientEarnings.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgEarnings.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgEarnings, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdEarnings.Value = "", "0", hfPayInfoIdEarnings.Value)
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each EarningCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf EarningCol Is GridTemplateColumn Then
                Dim EarningClmn As GridTemplateColumn = TryCast(EarningCol, GridTemplateColumn)
                EarningClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgEarnings_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEarnings.ItemCommand

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkTaxable As CheckBox = DirectCast(e.Item.FindControl("chkTaxable"), CheckBox)
            Dim chkWCExclude As CheckBox = DirectCast(e.Item.FindControl("chkWCExclude"), CheckBox)
            Dim chkEarningEmployerContrib As CheckBox = DirectCast(e.Item.FindControl("chkEarningEmployerContrib"), CheckBox)
            Dim chkEarningEmployeeContrib As CheckBox = DirectCast(e.Item.FindControl("chkEarningEmployeeContrib"), CheckBox)
            Dim chkSavingsExclude As CheckBox = DirectCast(e.Item.FindControl("chkSavingsExclude"), CheckBox)
            Dim chkIncludeinAddlCheck As CheckBox = DirectCast(e.Item.FindControl("chkIncludeinAddlCheck"), CheckBox)
            Dim chkExclfromNetCalc As CheckBox = DirectCast(e.Item.FindControl("chkExclfromNetCalc"), CheckBox)
            Dim chkActive As CheckBox = DirectCast(e.Item.FindControl("chkActive"), CheckBox)
            Dim chkTips As CheckBox = DirectCast(e.Item.FindControl("chkTips"), CheckBox)

            edsClientEarnings.InsertParameters("TAXABLE_FLAG").DefaultValue = IIf(chkTaxable.Checked, "Y", "N")
            edsClientEarnings.InsertParameters("WC_EXCLUDE_FLAG").DefaultValue = IIf(chkWCExclude.Checked, "Y", "N")
            edsClientEarnings.InsertParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(chkEarningEmployerContrib.Checked, "Y", "N")
            edsClientEarnings.InsertParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(chkEarningEmployeeContrib.Checked, "Y", "N")
            edsClientEarnings.InsertParameters("SAVINGS_EXCLUDE_FLAG").DefaultValue = IIf(chkSavingsExclude.Checked, "Y", "N")
            edsClientEarnings.InsertParameters("INCLUDE_IN_ADDL_CHECK_FLAG").DefaultValue = IIf(chkIncludeinAddlCheck.Checked, "Y", "N")
            edsClientEarnings.InsertParameters("EXCL_FROM_NET_CALC_FLAG").DefaultValue = IIf(chkExclfromNetCalc.Checked, "Y", "N")
            edsClientEarnings.InsertParameters("TIPS_FLAG").DefaultValue = IIf(chkTips.Checked, "Y", "N")
            edsClientEarnings.InsertParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActive.Checked, "Y", "N")
            edsClientEarnings.InsertParameters("EARNING_ID").DefaultValue = TryCast(e.Item.FindControl("rcbEarning"), RadComboBox).SelectedValue

            edsClientEarnings.UpdateParameters("TAXABLE_FLAG").DefaultValue = IIf(chkTaxable.Checked, "Y", "N")
            edsClientEarnings.UpdateParameters("WC_EXCLUDE_FLAG").DefaultValue = IIf(chkWCExclude.Checked, "Y", "N")
            edsClientEarnings.UpdateParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(chkEarningEmployerContrib.Checked, "Y", "N")
            edsClientEarnings.UpdateParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(chkEarningEmployeeContrib.Checked, "Y", "N")
            edsClientEarnings.UpdateParameters("SAVINGS_EXCLUDE_FLAG").DefaultValue = IIf(chkSavingsExclude.Checked, "Y", "N")
            edsClientEarnings.UpdateParameters("INCLUDE_IN_ADDL_CHECK_FLAG").DefaultValue = IIf(chkIncludeinAddlCheck.Checked, "Y", "N")
            edsClientEarnings.UpdateParameters("EXCL_FROM_NET_CALC_FLAG").DefaultValue = IIf(chkExclfromNetCalc.Checked, "Y", "N")
            edsClientEarnings.UpdateParameters("TIPS_FLAG").DefaultValue = IIf(chkTips.Checked, "Y", "N")
            edsClientEarnings.UpdateParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActive.Checked, "Y", "N")
            edsClientEarnings.UpdateParameters("EARNING_ID").DefaultValue = TryCast(e.Item.FindControl("rcbEarning"), RadComboBox).SelectedValue
        End If

        If e.CommandName = "RowClick" Then
            rgTaxExclusions.Rebind()
        End If


        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgEarnings.ClientSettings.Scrolling.FrozenColumnsCount = 2
            rgEarnings.ClientSettings.Scrolling.ScrollLeft = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgEarnings.AllowFilteringByColumn = True
            ClearFilterExpression(rgEarnings)
            rgEarnings.Rebind()
            TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEarnings.AllowFilteringByColumn = False
            rgEarnings.Rebind()
            TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgEarnings)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                EarningKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLIENT_EARNING_ID").ToString
                updatedFlag = "Y"
            End If
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChanges.Value = "yes"
        ElseIf e.CommandName = "Cancel" Then
            hfSaveChanges.Value = ""
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            EarningKey = ""
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgEarnings)
            rgEarnings.AllowFilteringByColumn = False
            rgEarnings.Rebind()
            rgEarnings.MasterTableView.SortExpressions.Clear()
        End If
    End Sub

    Protected Sub rgEarnings_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEarnings.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgEarnings.EditIndexes.Count > 0 Or rgEarnings.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditEarning").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteEarning").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                rgEarnings.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Earning: " + DataBinder.Eval(e.Item.DataItem, "EARNINGS.EARNING_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                rgEarnings.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEarnings.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("EARNINGS.EARNING_CODE").FindControl("rcbEarning"), RadComboBox).Focus()
                TryCast(e.Item.FindControl("rtbUnitRates"), RadNumericTextBox).Text = 0
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 122
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 123
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEarnings.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("EARNINGS.EARNING_CODE").FindControl("rcbEarning"), RadComboBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 122
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 123
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem And Not e.Item.OwnerTableView.IsItemInserted Then
            If e.Item.IsInEditMode Then
                Dim rcbEarning As RadComboBox = TryCast(e.Item.FindControl("rcbEarning"), RadComboBox)
                If DirectCast(e.Item.DataItem, PayHoursEarningModel.CLIENT_EARNINGS).EARNINGS.EARNING_CODE IsNot Nothing Then
                    rcbEarning.SelectedValue = DirectCast(e.Item.DataItem, PayHoursEarningModel.CLIENT_EARNINGS).EARNINGS.EARNING_ID
                    rcbEarning.Text = DirectCast(e.Item.DataItem, PayHoursEarningModel.CLIENT_EARNINGS).EARNINGS.EARNING_CODE
                End If
            End If
        End If

    End Sub

    Protected Sub rgEarnings_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEarnings.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEarnings_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEarnings.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub rgEarnings_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEarnings.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub rgEarnings_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEarnings.PreRender
        If EarningKey = "" Then
            If rgEarnings.MasterTableView.Items.Count <> 0 And rgEarnings.SelectedItems.Count = 0 And rgEarnings.EditItems.Count = 0 And Not rgEarnings.MasterTableView.IsItemInserted Then
                rgEarnings.SelectedIndexes.Add(0)
                rgEarnings.Items(0).Selected = True
                rgEarnings.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgEarnings.MasterTableView.FindItemByKeyValue("CLIENT_EARNING_ID", Convert.ToInt32(EarningKey)) Is Nothing And updatedFlag = "N" Then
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
                                        " ROW_NUMBER() OVER (order by e.earning_code) rnum " & _
                                        " , ce.client_earning_id " & _
                                    " FROM " & _
                                        " client_earnings ce " & _
                                        " JOIN earnings e ON (e.earning_id = ce.earning_id and ce.client_pay_info_id = " & hfPayInfoIdEarnings.Value & " ) " & _
                                " ) q " & _
                            " WHERE " & _
                                " q.client_earning_id = " & EarningKey

                    con.Open()
                    cmd = New OracleCommand(query, con)
                    rowIndex = cmd.ExecuteScalar

                Catch ex As Exception
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
                rgEarnings.CurrentPageIndex = Math.Truncate((rowIndex - 1) / rgEarnings.PageSize)
                rgEarnings.Rebind()
            End If
            If rgEarnings.MasterTableView.FindItemByKeyValue("CLIENT_EARNING_ID", Convert.ToInt32(EarningKey)) IsNot Nothing Then
                rgEarnings.MasterTableView.FindItemByKeyValue("CLIENT_EARNING_ID", Convert.ToInt32(EarningKey)).Selected = True
                rgEarnings.MasterTableView.FindItemByKeyValue("CLIENT_EARNING_ID", Convert.ToInt32(EarningKey)).FireCommandEvent("RowClick", "")
            Else
                If rgEarnings.MasterTableView.Items.Count <> 0 Then
                    rgEarnings.SelectedIndexes.Add(0)
                    rgEarnings.Items(0).Selected = True
                    rgEarnings.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        End If

        If rgEarnings.MasterTableView.Items.Count = 0 Or rgEarnings.MasterTableView.IsItemInserted Then
            rgTaxExclusions.Rebind()
        End If

        If rgEarnings.EditIndexes.Count = 1 Or rgEarnings.MasterTableView.IsItemInserted Then
            rgEarnings.ClientSettings.Selecting.AllowRowSelect = False
            rgEarnings.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgEarnings.ClientSettings.Selecting.AllowRowSelect = True
            rgEarnings.ClientSettings.EnablePostBackOnRowClick = True
        End If

        'To Hide/Show filter
        If rgEarnings.AllowFilteringByColumn Then
            TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEarnings.AllowFilteringByColumn Then
            TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPages(rgEarnings, "Earnings")
        End If
    End Sub

    Protected Sub rgTaxExclusions_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTaxExclusions.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgTaxExclusions.AllowFilteringByColumn = True
            ClearFilterExpression(rgTaxExclusions)
            TryCast(rgTaxExclusions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTaxExclusions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            rgTaxExclusions.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTaxExclusions.AllowFilteringByColumn = False
            TryCast(rgTaxExclusions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTaxExclusions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            rgTaxExclusions.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTaxExclusions)
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfTaxEclus.Value = "yes"
        ElseIf e.CommandName = "Cancel" Then
            hfTaxEclus.Value = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                TaxExculsionKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("TAX_EXCL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            TaxExculsionKey = ""
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgTaxExclusions)
            rgTaxExclusions.AllowFilteringByColumn = False
            rgTaxExclusions.Rebind()
        End If
    End Sub

    Protected Sub rgTaxExclusions_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTaxExclusions.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgTaxExclusions.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgTaxExclusions.EditIndexes.Count > 0 Or rgTaxExclusions.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("editExclusion").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteExclusion").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Tax Exclusion : " + DataBinder.Eval(e.Item.DataItem, "TAX_TYPE_CODES.TAX_TYP_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTaxExclusions.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("TAX_TYPE_CODES.TAX_TYP_CODE").FindControl("rcbTaxType"), RadComboBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 202
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 203
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTaxExclusions.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("TAX_TYPE_CODES.TAX_TYP_CODE").FindControl("rcbTaxType"), RadComboBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 202
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 203
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgTaxExclusions_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTaxExclusions.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTaxExclusions_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTaxExclusions.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfTaxEclus.Value = ""
        End If
    End Sub

    Protected Sub rgTaxExclusions_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTaxExclusions.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfTaxEclus.Value = ""
        End If
    End Sub

    Protected Sub rgTaxExclusions_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTaxExclusions.PreRender
        If TaxExculsionKey = "" Then
            If rgTaxExclusions.MasterTableView.Items.Count <> 0 And rgTaxExclusions.SelectedItems.Count = 0 And rgTaxExclusions.EditItems.Count = 0 And Not rgTaxExclusions.MasterTableView.IsItemInserted Then
                rgTaxExclusions.SelectedIndexes.Add(0)
                rgTaxExclusions.Items(0).Selected = True
            End If
        Else
            If rgTaxExclusions.MasterTableView.FindItemByKeyValue("TAX_EXCL_ID", Convert.ToInt32(TaxExculsionKey)) IsNot Nothing Then
                rgTaxExclusions.MasterTableView.FindItemByKeyValue("TAX_EXCL_ID", Convert.ToInt32(TaxExculsionKey)).Selected = True
            End If
        End If

        If rgTaxExclusions.MasterTableView.IsItemInserted Or rgTaxExclusions.EditIndexes.Count = 1 Then
            rgTaxExclusions.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgTaxExclusions.ClientSettings.Selecting.AllowRowSelect = True
        End If
        'To Hide/Show filter
        If rgTaxExclusions.AllowFilteringByColumn Then
            TryCast(rgTaxExclusions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTaxExclusions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTaxExclusions.AllowFilteringByColumn Then
            TryCast(rgTaxExclusions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTaxExclusions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTaxExclusions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPages(rgTaxExclusions, "Tax Exclusions")
        End If
    End Sub

    Protected Sub edsEarningsTaxExclusions_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEarningsTaxExclusions.Inserted
        If e.Exception Is Nothing Then
            TaxExculsionKey = DirectCast(e.Entity, PayHoursEarningModel.EARNING_TAX_EXCLUSIONS).TAX_EXCL_ID
        End If
    End Sub

    Protected Sub edsEarningsTaxExclusions_Selected(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsEarningsTaxExclusions.Selected
        edsEarningsTaxExclusions.Where = ""
    End Sub

    Protected Sub edsEarningsTaxExclusions_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEarningsTaxExclusions.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgTaxExclusions.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgTaxExclusions, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += String.Format("it.CLIENT_EARNING_ID = {0}", If(rgEarnings.SelectedValue Is Nothing, "0", rgEarnings.SelectedValue))
    End Sub

    Public Sub BindViewPages(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim InitInsertButton As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        InitInsertButton.Text = heading
        InitInsertButton.OnClientClick = "return false"
        InitInsertButton.Style.Add("Cursor", "default")
        rgEarnings.MasterTableView.Columns.FindByUniqueName("EditEarning").Visible = False
        rgEarnings.MasterTableView.Columns.FindByUniqueName("DeleteEarning").Visible = False

        rgTaxExclusions.MasterTableView.Columns.FindByUniqueName("DeleteExclusion").Visible = False
        rgTaxExclusions.MasterTableView.Columns.FindByUniqueName("editExclusion").Visible = False
    End Sub
   
    Protected Sub edsClientEarnings_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientEarnings.Updating
        Dim clientEarning = TryCast(e.Entity, PayHoursEarningModel.CLIENT_EARNINGS)
        If clientEarning IsNot Nothing Then
            If clientEarning.W2_TARGET_BOX IsNot Nothing Then
                clientEarning.W2_TARGET_BOX = clientEarning.W2_TARGET_BOX.Trim.ToUpper
            End If
            If clientEarning.TIME_CLOCK_EARNING_CODE IsNot Nothing Then
                clientEarning.TIME_CLOCK_EARNING_CODE = clientEarning.TIME_CLOCK_EARNING_CODE.Trim.ToUpper
            End If
        End If
    End Sub

    Protected Sub edsClientEarnings_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientEarnings.Updated
        If e.Exception Is Nothing Then
            EarningKey = DirectCast(e.Entity, PayHoursEarningModel.CLIENT_EARNINGS).CLIENT_EARNING_ID
            updatedFlag = "Y"
        End If
    End Sub

    Protected Sub edsEarningsTaxExclusions_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEarningsTaxExclusions.Updated
        If e.Exception Is Nothing Then
            TaxExculsionKey = DirectCast(e.Entity, PayHoursEarningModel.EARNING_TAX_EXCLUSIONS).TAX_EXCL_ID
        End If
    End Sub
End Class
