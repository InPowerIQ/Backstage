'=====================================================================================
'' Purpose : To Add Contract
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Vigneshwari             23-Apr-2015           Initial

''  Vigneshwari             25-Aug-2015           set Recipientname,Recipient column  as nowrap
''   Jaiyanthi              18-Sep-2015          In all Combo Box did Changes for dropDown selection using Tab
''  Palani                  02-Oct-2015          Added the new model PMContractSetup instead of PMModel
'' Prasanna                 02-Nov-2015          Called GenerateWhereClause for filter in edsPMContracts Selecting event.
''
'' Vigneshwari              13-Nov-2015          When Add button click hide filter
'=====================================================================================
' Need to Pass Parameters to this  hidden field
'
'hfHealthCenterid
'hfRevShareRangeCount
'hfContractCount
'
'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Tools_ucPMContract
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim conContract, conContractCount As OracleConnection
    Dim cmdContract, cmdContractCount As OracleCommand
    Dim ContractCount, l_ContractCount, l_EditContractCount As String
    Dim TierType, InvType, Effectivedate, TermDate, PayeeName, PayeeAdd, MailIns, lblInvType, lblEffectiveDate As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsPMContracts.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PMContractSetup")
        hfEditInsert.Value = ""
        hfKeyValue.Value = ""
        lblError.Text = ""
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgContract.MasterTableView.GetColumn("MAILING_INSTRUCTIONS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgContract.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgContract.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
    End Sub

    Protected Sub edsPMContracts_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPMContracts.Inserted

        If e.Exception Is Nothing Then
            hfKeyValue.Value = DirectCast(e.Entity, PMContractSetupModel.PM_CONTRACTS).PM_CONTRACT_ID
        End If

    End Sub

    Protected Sub edsPMContracts_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPMContracts.Inserting

        Dim l_Contract As PMContractSetupModel.PM_CONTRACTS = TryCast(e.Entity, PMContractSetupModel.PM_CONTRACTS)

        Dim l_HealthCenerid = hfHealthCenterid.Value
        If l_Contract IsNot Nothing Then
            Try

                conContractCount = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))


                Dim ContractCountQuery As String = " SELECT  " & _
                                                        " COUNT(*)  " & _
                                                   "  FROM " & _
                                                       " pm_contracts pc " & _
                                                    "  WHERE " & _
                                                        " pc.hc_id = " & hfHealthCenterid.Value & _
                                                    " AND " & _
                                                         " ( " & _
                                                             " '" & Format(l_Contract.EFFECTIVE_DATE, "dd-MMM-yyyy") & "' BETWEEN pc.effective_date AND pc.termination_date " & _
                                                             " OR " & _
                                                             " '" & Format(l_Contract.EFFECTIVE_DATE, "dd-MMM-yyyy") & "' BETWEEN pc.effective_date AND pc.termination_date" & _
                                                             " OR" & _
                                                             " pc.effective_date BETWEEN '" & Format(l_Contract.EFFECTIVE_DATE, "dd-MMM-yyyy") & "' AND '" & Format(l_Contract.TERMINATION_DATE, "dd-MMM-yyyy") & "' " & _
                                                             " OR " & _
                                                             " pc.termination_date BETWEEN  '" & Format(l_Contract.EFFECTIVE_DATE, "dd-MMM-yyyy") & "' AND '" & Format(l_Contract.TERMINATION_DATE, "dd-MMM-yyyy") & "' " & _
                                                        " )"

                conContractCount.Open()
                cmdContractCount = New OracleCommand(ContractCountQuery, conContractCount)

                l_ContractCount = cmdContractCount.ExecuteScalar()
                If l_ContractCount > 0 Then

                    e.ExceptionHandled = True
                    e.Cancel = True
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Error: Contract is overlapping")

                End If

            Catch ex As Exception
                e.Cancel = True

                lblError.Text = "Problem in getting Contract Count"
            Finally
                cmdContractCount.Dispose()
                conContractCount.Close()
            End Try

        End If

    End Sub

    Protected Sub edsPMContracts_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPMContracts.Updating
        Dim l_Contract As PMContractSetupModel.PM_CONTRACTS = TryCast(e.Entity, PMContractSetupModel.PM_CONTRACTS)

        Dim l_HealthCenerid = hfHealthCenterid.Value
        If l_Contract IsNot Nothing Then
            Try

                conContractCount = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))


                Dim ContractCountQuery As String = " SELECT  " & _
                                                        " COUNT(*)  " & _
                                                   "  FROM " & _
                                                       " pm_contracts pc " & _
                                                    "  WHERE " & _
                                                        " pc.hc_id = " & hfHealthCenterid.Value & _
                                                    " AND " & _
                                                         " ( " & _
                                                             " '" & Format(l_Contract.EFFECTIVE_DATE, "dd-MMM-yyyy") & "' BETWEEN pc.effective_date AND pc.termination_date " & _
                                                             " OR " & _
                                                             " '" & Format(l_Contract.EFFECTIVE_DATE, "dd-MMM-yyyy") & "' BETWEEN pc.effective_date AND pc.termination_date" & _
                                                             " OR" & _
                                                             " pc.effective_date BETWEEN '" & Format(l_Contract.EFFECTIVE_DATE, "dd-MMM-yyyy") & "' AND '" & Format(l_Contract.TERMINATION_DATE, "dd-MMM-yyyy") & "' " & _
                                                             " OR " & _
                                                             " pc.termination_date BETWEEN  '" & Format(l_Contract.EFFECTIVE_DATE, "dd-MMM-yyyy") & "' AND '" & Format(l_Contract.TERMINATION_DATE, "dd-MMM-yyyy") & "' " & _
                                                        " )" & _
                                                      " AND pc.pm_contract_id <> " & l_Contract.PM_CONTRACT_ID & ""

                conContractCount.Open()
                cmdContractCount = New OracleCommand(ContractCountQuery, conContractCount)

                l_EditContractCount = cmdContractCount.ExecuteScalar()
                If l_EditContractCount > 0 Then

                    e.ExceptionHandled = True
                    e.Cancel = True

                    RadAjaxManager.GetCurrent(Me.Page).Alert("Error : Contract is Overlap")
                End If


            Catch ex As Exception
                lblError.Text = "Problem in getting Contract Count"
            Finally
                cmdContractCount.Dispose()
                conContractCount.Close()

            End Try

        End If
    End Sub

    Protected Sub edsPMContracts_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPMContracts.Selecting

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        e.DataSource.Where += "it.HC_ID=" & If(hfHealthCenterid.Value = "", "0", hfHealthCenterid.Value)

        '' Added by Prasanna on 02-Nov-2015
        If rgContract.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgContract, e.DataSource.Where).ToUpper
        End If

    End Sub

    Protected Sub rgContract_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgContract.ItemCommand


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                hfKeyValue.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_CONTRACT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            hfKeyValue.Value = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgContract.AllowFilteringByColumn = False
            ClearFilterExpression(rgContract)
            rgContract.MasterTableView.ClearSelectedItems()

        End If


        If e.CommandName = "ShowFilter" Then
            rgContract.AllowFilteringByColumn = True
            ClearFilterExpression(rgContract)
            rgContract.Rebind()
            TryCast(rgContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgContract.AllowFilteringByColumn = False
            rgContract.Rebind()
            TryCast(rgContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgContract)
        End If


        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgContract.ClientSettings.Selecting.AllowRowSelect = False
            rgContract.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgContract.ClientSettings.Selecting.AllowRowSelect = True
            rgContract.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgContract.Rebind()
        End If

    End Sub

    Protected Sub rgContract_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgContract.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim cmdItem As GridCommandItem = DirectCast(rgContract.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)


            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddContract"), LinkButton).Text = "Edit Contract "
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddContract"), LinkButton).OnClientClick = "return false"
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddContract"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")

            End If


            If rgContract.EditIndexes.Count > 0 Or rgContract.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteColumn").Controls(0), ImageButton).Visible = False
                End If

            End If

            ''To set tabindex when insert
            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgContract.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbTierType As RadComboBox = TryCast(edititem("TIER_TYPE").FindControl("rcbTierType"), RadComboBox)
                    rcbTierType.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 9
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 10
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If

            End If

            ''To set tab index when edit
            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgContract.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbTierType As RadComboBox = TryCast(edititem("TIER_TYPE").FindControl("rcbTierType"), RadComboBox)
                    rcbTierType.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 9
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 10
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))


                End If

            End If

            ''  To find count If any transaction exist for that contract ,if exist not allow to edit Invoicing type and effective date

            If e.Item.IsInEditMode And Not rgContract.MasterTableView.IsItemInserted Then
                Dim l_ContractID As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_CONTRACT_ID").ToString
                Try
                    conContract = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))


                    Dim l_ContactExist As String = " SELECT " & _
                                                         " COUNT(*) " & _
                                                  " FROM " & _
                                                          " pm_proc_groups ppg " & _
                                                          " JOIN pm_revenue_shares           prs       ON ( prs.pm_proc_group_id = ppg.pm_proc_group_id )" & _
                                                          " JOIN pm_monthly_rev_shares       pmrs      ON ( pmrs.pm_rev_share_id = prs.pm_rev_share_id )" & _
                                                  "  WHERE " & _
                                                          " ppg.pm_contract_id = " & l_ContractID

                    '                                       

                    conContract.Open()
                    cmdContract = New OracleCommand(l_ContactExist, conContract)
                    ContractCount = cmdContract.ExecuteScalar()
                    TryCast(FindControl("hfContractCount"), HiddenField).Value = ContractCount

                    If ContractCount > 0 Then
                        TryCast(e.Item.FindControl("lblEditInvType"), Label).Visible = True
                        TryCast(e.Item.FindControl("rcbInvoiceType"), RadComboBox).Visible = False
                        TryCast(e.Item.FindControl("lblReqInvoice"), Label).Visible = False
                        TryCast(e.Item.FindControl("rdpEffdate"), RadDatePicker).Visible = False
                        TryCast(e.Item.FindControl("lblEditEffdate"), Label).Visible = True
                        TryCast(e.Item.FindControl("lblReqEffdate"), Label).Visible = False
                    Else
                        TryCast(e.Item.FindControl("lblEditInvType"), Label).Visible = False
                        TryCast(e.Item.FindControl("rcbInvoiceType"), RadComboBox).Visible = True
                        TryCast(e.Item.FindControl("lblReqInvoice"), Label).Visible = True
                        TryCast(e.Item.FindControl("rdpEffdate"), RadDatePicker).Visible = True
                        TryCast(e.Item.FindControl("lblEditEffdate"), Label).Visible = False
                        TryCast(e.Item.FindControl("lblReqEffdate"), Label).Visible = True

                    End If

                Catch ex As Exception
                    lblError.Text = "Problem in getting Contract Count"

                Finally
                    cmdContract.Dispose()
                    conContract.Close()
                End Try

            End If

        End If

    End Sub

    Protected Sub rgContract_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgContract.ItemDeleted

        If e.Exception IsNot Nothing Then

            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then

                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If

        End If

    End Sub

    Protected Sub rgContract_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgContract.ItemInserted

        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        TierType = TryCast(edititem.FindControl("rcbTierType"), RadComboBox).Text

        InvType = TryCast(edititem.FindControl("rcbInvoiceType"), RadComboBox).Text
        Effectivedate = TryCast(edititem.FindControl("rdpEffdate"), RadDatePicker).SelectedDate
        TermDate = TryCast(edititem.FindControl("rdpTermdate"), RadDatePicker).SelectedDate
        PayeeName = TryCast(edititem.FindControl("rtbPayeeName"), RadTextBox).Text
        PayeeAdd = TryCast(edititem.FindControl("rtbPayeeAddress"), RadTextBox).Text
        MailIns = TryCast(edititem.FindControl("rtbMailing"), RadTextBox).Text


        If e.Exception IsNot Nothing Then

            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If

        End If
        If l_ContractCount > 0 Then
            TryCast(edititem.FindControl("rcbTierType"), RadComboBox).SelectedValue = TryCast(edititem.FindControl("rcbTierType"), RadComboBox).SelectedValue
            e.KeepInInsertMode = True
        End If


    End Sub

    Protected Sub rgContract_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgContract.ItemUpdated

        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        TierType = TryCast(edititem.FindControl("rcbTierType"), RadComboBox).Text

        lblInvType = TryCast(edititem.FindControl("lblEditInvType"), Label).Text
        InvType = TryCast(edititem.FindControl("rcbInvoiceType"), RadComboBox).Text
        Effectivedate = TryCast(edititem.FindControl("rdpEffdate"), RadDatePicker).SelectedDate
        lblEffectiveDate = TryCast(edititem.FindControl("lblEditEffdate"), Label).Text
        TermDate = TryCast(edititem.FindControl("rdpTermdate"), RadDatePicker).SelectedDate
        PayeeName = TryCast(edititem.FindControl("rtbPayeeName"), RadTextBox).Text
        PayeeAdd = TryCast(edititem.FindControl("rtbPayeeAddress"), RadTextBox).Text
        MailIns = TryCast(edititem.FindControl("rtbMailing"), RadTextBox).Text


        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            If l_EditContractCount > 0 Then
                e.KeepInEditMode = True

            End If
        End If


    End Sub

    Protected Sub rgContract_PreRender(sender As Object, e As System.EventArgs) Handles rgContract.PreRender

        If rgContract.AllowFilteringByColumn Then
            TryCast(rgContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgContract.AllowFilteringByColumn Then
            TryCast(rgContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If


        If hfKeyValue.Value = "" Then
            If rgContract.Items.Count > 0 And rgContract.EditIndexes.Count = 0 And Not rgContract.MasterTableView.IsItemInserted And rgContract.SelectedIndexes.Count = 0 Then
                rgContract.Items(0).Selected = True
                rgContract.SelectedIndexes.Add(0)
                rgContract.Items(0).FireCommandEvent("RowClick", "")
            End If

        Else
            If rgContract.MasterTableView.FindItemByKeyValue("PM_CONTRACT_ID", Convert.ToInt32(hfKeyValue.Value)) IsNot Nothing Then
                rgContract.MasterTableView.FindItemByKeyValue("PM_CONTRACT_ID", Convert.ToInt32(hfKeyValue.Value)).Selected = True
                rgContract.MasterTableView.FindItemByKeyValue("PM_CONTRACT_ID", Convert.ToInt32(hfKeyValue.Value)).FireCommandEvent("RowClick", rgContract.MasterTableView.FindItemByKeyValue("PM_CONTRACT_ID", Convert.ToInt32(hfKeyValue.Value)).ItemIndex)

            End If

        End If

        If rgContract.EditIndexes.Count > 0 Then
            rgContract.EditItems(0).Selected = True
            rgContract.EditItems(0).FireCommandEvent("RowClick", "")
        End If

        If rgContract.EditIndexes.Count = 1 Or rgContract.MasterTableView.IsItemInserted Then
            rgContract.ClientSettings.Selecting.AllowRowSelect = False
            rgContract.ClientSettings.EnablePostBackOnRowClick = False
        End If

    End Sub

    Public Sub ClearFilterExpression(filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsPMContracts_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPMContracts.Updated
        If e.Exception Is Nothing Then
            hfKeyValue.Value = DirectCast(e.Entity, PMContractSetupModel.PM_CONTRACTS).PM_CONTRACT_ID
        End If
    End Sub

    Protected Sub TierType_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If TierType <> "" Then
            TryCast(sender, RadComboBox).Text = TierType
            If TierType = "BILLED CLAIM COUNT" Then
                TryCast(sender, RadComboBox).SelectedValue = "BILLED_CLAIM_COUNT"
            Else
                TryCast(sender, RadComboBox).SelectedValue = "INS_PAID_AMOUNT"
            End If
        End If
    End Sub

    Protected Sub InvType_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If InvType <> "" Then
            TryCast(sender, RadComboBox).Text = InvType
            If InvType = "DUE FROM" Then
                TryCast(sender, RadComboBox).SelectedValue = "DUE_FROM"
            Else
                TryCast(sender, RadComboBox).SelectedValue = "DUE_TO"
            End If
        End If
    End Sub

    Protected Sub Effdate_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If Effectivedate <> "" Then
            TryCast(sender, RadDatePicker).SelectedDate = Effectivedate
        End If
    End Sub

    Protected Sub Termdate_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If TermDate <> "" Then
            TryCast(sender, RadDatePicker).SelectedDate = TermDate
        End If
    End Sub

    Protected Sub PayeeName_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If PayeeName <> "" Then
            TryCast(sender, RadTextBox).Text = PayeeName
        End If
    End Sub

    Protected Sub PayAddress_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If PayeeAdd <> "" Then
            TryCast(sender, RadTextBox).Text = PayeeAdd
        End If
    End Sub

    Protected Sub Mail_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If MailIns <> "" Then
            TryCast(sender, RadTextBox).Text = MailIns
        End If
    End Sub

    Protected Sub lblInvType_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If lblInvType <> "" Then
            TryCast(sender, RadTextBox).Text = lblInvType
        End If
    End Sub

    Protected Sub lblEffdate_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If lblEffectiveDate <> "" Then
            TryCast(sender, RadTextBox).Text = lblEffectiveDate
        End If
    End Sub
End Class
