'================================================================================================================================
' Purpose : To Manage Softcare Carriers List in system level.

' Who             When           What
''--------        -------        -------
''Yogesh         25-Aug-15        Intial

''Yogesh         27-Aug-15        Modified the Payer Type column by Dropdown.

'' Yogesh        28-Aug-15       Fixed the frozen column issue

'' Yogesh        11-Sep-15       Added show and hide filter in grid and added three phone columns.

'' Yogesh        16-Sep-15       Added two fax columns.

'' Santhi        02-Oct-15       Changed the Entity Model 'PMModel' as 'PMAdminModel'
''
'' Prasanna      09-Oct-2015     Added Page_Unload Event  
''
'' Santhi        20-Oct-15       Add Columns for Paper Claims (Addess1, Adress2, City, Zip) 
''
'' Santhi        23-Oct-15       Add BCBS Mapping Flag column
''
'' Jaiyanthi     02-Nov-2015      Filter Set to Not Case Sensitive,Show Filte-Hide Filter Width changed
''
'' Jaiyanthi     13-Nov-2015      While filtering if we click add means, Hide the filter
''
'' Santhi        20-Nov-2015     Changed 'State' column caption as 'Payer State', added new column as 'State' and make it as editable 
''
'' Santhi        23-Nov-2015     Added columns (Address1, Address2, City, State, zip, BCBSMappingFlag, SubmitType) in Copy Functionality
''
'' Santhi        24-Nov-2015     Changed 'Primary Identfier' column as 'Payer ID' and Bind EMCID for that column. Replace the Address1
''                                  Address2, City, State, Zip as front (near by Vivature Payer Description) and moved phone columns at last 
''
'' Santhi        25-Nov-2015      Removed unwanted codes(Remove onKeydown function, remove inserting and updating, remove commanded codes)
''                                , Add code for Redirect to WelcomeScreen                
''
'' Santhi        08-Dec-2015      Removed selected value in 'rcbAddrState' RadCombobox

'' Yogesh        29-Jan-2016      Added BILLABLE_FLAG column and also if the CLAIM_SUBMIT_TYPE is PAPER, we allow to edit.

'' Yogesh        03-Mar-2016       Change the Payer Id column to editable.

'' Yogesh        04-Mar-2016       Change the Id Payer column to editable.

'' Yogesh        11-Apr-2016       Added new column ELIG_PAYER_ID.
''
'' Jaiyanthi     22-Jun-2016       Added Insert and Update Parameter for PROCESS_INACTIVE_EDI_FLAG in PM_INSURANCE_CARRIERS -Default value = N. 
''
'' Karthik       14-Sep-2016       Exposed enrollment_type in grid, Added stylesheet.
''
'' Shabitha S    27-Dec-2016       Added F8 option.
''
'' Surya K       17-Apr-2018       To Make BCBS Mapping Column as Editable.
''
'' Shobana V     04-May-2018       As per Miranda's suggestion,we have added new injury_date_box column in rgPMcarriers grid
''
'' Vinith C      24-Dec-2019       Added three new columns Send_PWK_Flag, Fax_Attention, Fax_Number
''
'' Team          05-05-2021        Added Covid Only? flag column.
''
'' Nandini R     06-06-2022        Added Ins_Category column.
''''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class PM_ManageSoftcareCarriers
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim pminscarid As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsPMCarriers.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMAdminModel")
        sdsPayrollStates.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If Request("Context") = "View" Then
            rgPMCarriers.ClientSettings.Scrolling.FrozenColumnsCount = 1
            rgPMCarriers.MasterTableView.GetColumn("PMCarrEditCmdClmn").Visible = False
            rgPMCarriers.MasterTableView.GetColumn("Copy").Visible = False
            rgPMCarriers.MasterTableView.GetColumn("SoftcareCarriersDelCmdClmn").Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgPMCarriers.MasterTableView.GetColumn("VIVATURE_PAYER_DESC").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("VIVATURE_PAYER_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("ID_PAYER").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("ID_PAYER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPMCarriers.MasterTableView.GetColumn("EMCID").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("EMCID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("PAYER_SHORT_NAME").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("PAYER_SHORT_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("PAYER_TYPE").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("PAYER_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("STATE").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("CPID").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("CPID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPMCarriers.MasterTableView.GetColumn("PAYER_NAME").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("PAYER_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("BENEFIT_PHONE").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("BENEFIT_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("STATUS_PHONE").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("STATUS_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("PRE_AUTH_PHONE").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("PRE_AUTH_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("MED_REC_FAX").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("MED_REC_FAX").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("PRE_AUTH_FAX").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("PRE_AUTH_FAX").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("CITY").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("ADDR_STATE").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("ADDR_STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("ZIP").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("PWK_FAX_ATTENTION").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("PWK_FAX_ATTENTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("PWK_FAX_NUMBER").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("PWK_FAX_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPMCarriers.MasterTableView.GetColumn("INS_CATEGORY").CurrentFilterValue = "" Then
            rgPMCarriers.MasterTableView.GetColumn("INS_CATEGORY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub SoftClearFilter(ByVal filtergrid As RadGrid)
        For Each SoftCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf SoftCol Is GridTemplateColumn Then
                Dim SoftClumn As GridTemplateColumn = TryCast(SoftCol, GridTemplateColumn)
                SoftClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPMCarriers_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPMCarriers.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                pminscarid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_INS_CAR_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Then
            pminscarid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgPMCarriers.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPMCarriers.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "PerformInsert" Then
            Dim cbBCBSFlag As CheckBox = DirectCast(e.Item.FindControl("cbBCBSFlag"), CheckBox)
            Dim cbSendPWKFlag As CheckBox = DirectCast(e.Item.FindControl("cbSendPWKFlag"), CheckBox)
            Dim cbBillableFlag As CheckBox = DirectCast(e.Item.FindControl("cbBillableFlag"), CheckBox)
            Dim cbCovidOnly As CheckBox = DirectCast(e.Item.FindControl("cbCovidOnly"), CheckBox)
            edsPMCarriers.InsertParameters("BCBS_MAPPING_FLAG").DefaultValue = IIf(cbBCBSFlag.Checked = True, "Y", "N")
            edsPMCarriers.InsertParameters("BILLABLE_FLAG").DefaultValue = IIf(cbBillableFlag.Checked = True, "Y", "N")
            edsPMCarriers.InsertParameters("PROCESS_INACTIVE_EDI_FLAG").DefaultValue = "N"
            edsPMCarriers.InsertParameters("SEND_PWK_FLAG").DefaultValue = IIf(cbSendPWKFlag.Checked = True, "Y", "N")
            edsPMCarriers.InsertParameters("COVID_ONLY_FLAG").DefaultValue = IIf(cbCovidOnly.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            Dim cbBCBSFlag As CheckBox = DirectCast(e.Item.FindControl("cbBCBSFlag"), CheckBox)
            Dim cbSendPWKFlag As CheckBox = DirectCast(e.Item.FindControl("cbSendPWKFlag"), CheckBox)
            Dim cbBillableFlag As CheckBox = DirectCast(e.Item.FindControl("cbBillableFlag"), CheckBox)
            Dim cbCovidOnly As CheckBox = DirectCast(e.Item.FindControl("cbCovidOnly"), CheckBox)
            edsPMCarriers.UpdateParameters("BCBS_MAPPING_FLAG").DefaultValue = IIf(cbBCBSFlag.Checked = True, "Y", "N")
            edsPMCarriers.UpdateParameters("BILLABLE_FLAG").DefaultValue = IIf(cbBillableFlag.Checked = True, "Y", "N")
            edsPMCarriers.UpdateParameters("PROCESS_INACTIVE_EDI_FLAG").DefaultValue = "N"
            edsPMCarriers.UpdateParameters("SEND_PWK_FLAG").DefaultValue = IIf(cbSendPWKFlag.Checked = True, "Y", "N")
            edsPMCarriers.UpdateParameters("COVID_ONLY_FLAG").DefaultValue = IIf(cbCovidOnly.Checked = True, "Y", "N")
        End If

        If e.CommandName = "InitInsert" Then
            rgPMCarriers.AllowFilteringByColumn = False
            SoftClearFilter(rgPMCarriers)
            rgPMCarriers.MasterTableView.ClearSelectedItems()
            rgPMCarriers.Rebind()
        End If


        If e.CommandName = "ShowFilter" Then
            rgPMCarriers.AllowFilteringByColumn = True
            TryCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPMCarriers.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPMCarriers.AllowFilteringByColumn = False
            SoftClearFilter(rgPMCarriers)
            TryCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgPMCarriers.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            SoftClearFilter(rgPMCarriers)
            rgPMCarriers.Rebind()
            rgPMCarriers.AllowFilteringByColumn = True
        End If

    End Sub

    Protected Sub rgPMCarriers_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPMCarriers.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            Dim lblEnrollType = TryCast(dataitem("ENROLLMENT_TYPE").FindControl("lblEnrollType"), Label)

            If lblEnrollType.Text = "Y" Then
                lblEnrollType.Text = "Required"
            ElseIf lblEnrollType.Text = "N" Then
                lblEnrollType.Text = "Not Required"
            ElseIf lblEnrollType.Text = "U" Or lblEnrollType.Text = " " Then
                lblEnrollType.Text = "Unknown"
            Else
                lblEnrollType.Text = ""
            End If

            ''To hide edit and delete button  while editing

            If Request("Context") = "Normal" Then

                If rgPMCarriers.EditIndexes.Count > 0 Or rgPMCarriers.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataitem("PMCarrEditCmdClmn").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        rgPMCarriers.MasterTableView.GetColumn("Copy").Visible = False
                        TryCast(dataitem("SoftcareCarriersDelCmdClmn").Controls(0), ImageButton).Visible = False
                        rgPMCarriers.ClientSettings.Scrolling.FrozenColumnsCount = 2
                    End If
                End If

                If rgPMCarriers.EditIndexes.Count = 0 Then
                    rgPMCarriers.MasterTableView.GetColumn("Copy").Visible = True
                    rgPMCarriers.ClientSettings.Scrolling.FrozenColumnsCount = 3
                End If

                If rgPMCarriers.MasterTableView.IsItemInserted Then
                    rgPMCarriers.MasterTableView.GetColumn("Copy").Visible = False
                    rgPMCarriers.ClientSettings.Scrolling.FrozenColumnsCount = 2
                End If

                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmditem.FindControl("lnkSoftCmdItmTxt"), LinkButton).Text = "Edit Softcare Carrier : " + DataBinder.Eval(e.Item.DataItem, "VIVATURE_PAYER_DESC").ToString
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkSoftShowFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkSoftClearFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkSoftCmdItmTxt"), LinkButton).OnClientClick = "return false"
                    DirectCast(cmditem.FindControl("lnkSoftCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
                End If

                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkSoftShowFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkSoftClearFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                    DirectCast(cmditem.FindControl("lnkSoftCmdItmTxt"), LinkButton).OnClientClick = "return false"
                    DirectCast(cmditem.FindControl("lnkSoftCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
                End If
            End If


            If Request("Context") = "View" Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSoftCmdItmTxt"), LinkButton).Visible = False
            End If

            '' hide add button and show edited field


            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPMCarriers.MasterTableView.IsItemInserted Then

                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)


                If hfImage.Value = "Yes" Then
                    Dim rtbITVivaPayeDesc As RadTextBox = TryCast(editItem("VIVATURE_PAYER_DESC").FindControl("rtbITVivaPayeDesc"), RadTextBox)
                    Dim rntbIDPayer As RadNumericTextBox = TryCast(editItem("ID_PAYER").FindControl("rntbIDPayer"), RadNumericTextBox)
                    Dim rtbPrimaryIdentifier As RadTextBox = TryCast(editItem("EMCID").FindControl("rtbPrimaryIdentifier"), RadTextBox)
                    Dim rtbPayShortName As RadTextBox = TryCast(editItem("PAYER_SHORT_NAME").FindControl("rtbPayShortName"), RadTextBox)
                    Dim rcbPayerType As RadComboBox = TryCast(editItem("PAYER_TYPE").FindControl("rcbPayerType"), RadComboBox)
                    Dim rcbSubmitType As RadComboBox = TryCast(editItem("CLAIM_SUBMIT_TYPE").FindControl("rcbSubmitType"), RadComboBox)
                    Dim rcbInjuryDateBox As RadComboBox = TryCast(editItem("INJURY_DATE_BOX").FindControl("rcbInjuryDateBox"), RadComboBox)
                    Dim lblITState As Label = TryCast(editItem("STATE").FindControl("lblITState"), Label)
                    Dim rntbCPID As RadNumericTextBox = TryCast(editItem("CPID").FindControl("rntbCPID"), RadNumericTextBox)
                    Dim rtbPayerName As RadTextBox = TryCast(editItem("PAYER_NAME").FindControl("rtbPayerName"), RadTextBox)

                    Dim cbBCBSFlag As CheckBox = TryCast(editItem("BCBS_MAPPING_FLAG").FindControl("cbBCBSFlag"), CheckBox)
                    Dim cbBillableFlag As CheckBox = TryCast(editItem("BILLABLE_FLAG").FindControl("cbBillableFlag"), CheckBox)
                    Dim rtbInsBenefitPhn As RadTextBox = TryCast(editItem("BENEFIT_PHONE").FindControl("rtbInsBenefitPhn"), RadTextBox)
                    Dim rtbInsStatusPhn As RadTextBox = TryCast(editItem("STATUS_PHONE").FindControl("rtbInsStatusPhn"), RadTextBox)
                    Dim rtbInsPreAuthPhn As RadTextBox = TryCast(editItem("PRE_AUTH_PHONE").FindControl("rtbInsPreAuthPhn"), RadTextBox)

                    Dim rtbITMedRecFax As RadTextBox = TryCast(editItem("MED_REC_FAX").FindControl("rtbITMedRecFax"), RadTextBox)
                    Dim rtbITPreAuthFax As RadTextBox = TryCast(editItem("PRE_AUTH_FAX").FindControl("rtbITPreAuthFax"), RadTextBox)

                    Dim rtbAddress_1 As RadTextBox = TryCast(editItem("ADDRESS_1").FindControl("rtbAddress_1"), RadTextBox)
                    Dim rtbAddress_2 As RadTextBox = TryCast(editItem("ADDRESS_2").FindControl("rtbAddress_2"), RadTextBox)
                    Dim rtbCity As RadTextBox = TryCast(editItem("CITY").FindControl("rtbCity"), RadTextBox)
                    Dim rcbAddrState As RadComboBox = TryCast(editItem("ADDR_STATE").FindControl("rcbAddrState"), RadComboBox)
                    Dim rtbZip As RadTextBox = TryCast(editItem("ZIP").FindControl("rtbZip"), RadTextBox)
                    Dim rtbEligPayerID As RadTextBox = TryCast(editItem("ELIG_PAYER_ID").FindControl("rtbEligPayerID"), RadTextBox)

                    Dim cbSendPWKFlag As CheckBox = TryCast(editItem("SEND_PWK_FLAG").FindControl("cbSendPWKFlag"), CheckBox)
                    Dim rtbPWKFaxAttention As RadTextBox = TryCast(editItem("PWK_FAX_ATTENTION").FindControl("rtbPWKFaxAttention"), RadTextBox)
                    Dim rtbPWKFaxNumber As RadMaskedTextBox = TryCast(editItem("PWK_FAX_NUMBER").FindControl("rtbPWKFaxNumber"), RadMaskedTextBox)

                    Dim cbCovidOnly As CheckBox = TryCast(editItem("COVID_ONLY_FLAG").FindControl("cbCovidOnly"), CheckBox)
                    Dim rcbInsCategory As RadComboBox = TryCast(editItem("INS_CATEGORY").FindControl("rcbInsCategory"), RadComboBox)
                    rtbITVivaPayeDesc.Text = hfVivaPayDesc.Value
                    rtbPayShortName.Text = hfPayShortName.Value

                    rcbPayerType.SelectedValue = hfPayerType.Value
                    rcbInjuryDateBox.SelectedValue = hfInjuryDateBox.Value

                    lblITState.Text = hfState.Value

                    rntbCPID.Text = hfCPID.Value

                    rcbSubmitType.SelectedValue = hfSubmitType.Value

                    rtbPrimaryIdentifier.Text = hfPriIden.Value

                    rntbIDPayer.Text = hfIDPayer.Value

                    If hfBCBSFlag.Value = "true" Then
                        cbBCBSFlag.Checked = True
                    Else
                        cbBCBSFlag.Checked = False
                    End If

                    If hfBillableFlag.Value = "true" Then
                        cbBillableFlag.Checked = True
                    Else
                        cbBillableFlag.Checked = False
                    End If
                    rtbPayerName.Text = hfPayerName.Value

                    rtbInsBenefitPhn.Text = hfBenPhone.Value


                    rtbInsStatusPhn.Text = hfStatPhone.Value


                    rtbInsPreAuthPhn.Text = hfPreAuthPhone.Value

                    rtbITMedRecFax.Text = hfMedRecFax.Value

                    rtbITPreAuthFax.Text = hfPreAuthFax.Value

                    rtbAddress_1.Text = hfAddress1.Value

                    rtbAddress_2.Text = hfAddress2.Value

                    rtbPWKFaxAttention.Text = hfPWKFaxAttention.Value

                    rtbPWKFaxNumber.Text = hfPWKFaxNumber.Value

                    rtbCity.Text = hfCity.Value

                    If rcbAddrState.FindItemByValue(hfAddrState.Value) IsNot Nothing Then
                        rcbAddrState.FindItemByValue(hfAddrState.Value).Selected = True
                    End If

                    rtbZip.Text = hfZip.Value

                    rtbEligPayerID.Text = hfEligPayerID.Value

                    If hfSendPWKFlag.Value = "true" Then
                        cbSendPWKFlag.Checked = True
                    Else
                        cbSendPWKFlag.Checked = False
                    End If

                    If hfCovidOnly.Value = "true" Then
                        cbCovidOnly.Checked = True
                    Else
                        cbCovidOnly.Checked = False
                    End If

                    rcbInsCategory.SelectedValue = hfInsCategory.Value

                    hfImage.Value = ""
                    rcbInjuryDateBox.TabIndex = 23
                    cbSendPWKFlag.TabIndex = 24
                    TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 28
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 29
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                Else
                    Dim rtbITVivaPayeDesc As RadTextBox = TryCast(editItem("VIVATURE_PAYER_DESC").FindControl("rtbITVivaPayeDesc"), RadTextBox)
                    rtbITVivaPayeDesc.Focus()
                    TryCast(editItem.FindControl("rcbInjuryDateBox"), RadComboBox).TabIndex = 23
                    TryCast(editItem.FindControl("cbSendPWKFlag"), CheckBox).TabIndex = 24
                    TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 28
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 29
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If


            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPMCarriers.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rcbETSubmitType As RadComboBox = TryCast(editItem("CLAIM_SUBMIT_TYPE").FindControl("rcbETSubmitType"), RadComboBox)
            Dim lblrfVETSubmitType As Label = TryCast(editItem("CLAIM_SUBMIT_TYPE").FindControl("lblrfVETSubmitType"), Label)
            Dim rfvETSubmitType As RequiredFieldValidator = TryCast(editItem("CLAIM_SUBMIT_TYPE").FindControl("rfvETSubmitType"), RequiredFieldValidator)
            Dim lblITSubmitType As Label = TryCast(editItem("CLAIM_SUBMIT_TYPE").FindControl("lblITSubmitType"), Label)


            If DataBinder.Eval(e.Item.DataItem, "CLAIM_SUBMIT_TYPE").ToString = "EDI" Then
                rcbETSubmitType.Visible = False
                lblrfVETSubmitType.Visible = False
                rfvETSubmitType.Enabled = False
                lblITSubmitType.Visible = True
            Else
                rcbETSubmitType.Visible = True
                lblrfVETSubmitType.Visible = True
                rfvETSubmitType.Enabled = True
                lblITSubmitType.Visible = False
            End If
            Dim rtbVivaPayeDesc As RadTextBox = TryCast(editItem("VIVATURE_PAYER_DESC").FindControl("rtbVivaPayeDesc"), RadTextBox)
            TryCast(editItem("VIVATURE_PAYER_DESC").FindControl("rtbVivaPayeDesc"), RadTextBox).Focus()
            TryCast(editItem("ADDRESS_1").FindControl("rtbAddress_1"), RadTextBox).TabIndex = 2
            TryCast(editItem("ADDRESS_2").FindControl("rtbAddress_2"), RadTextBox).TabIndex = 3
            TryCast(editItem("CITY").FindControl("rtbCity"), RadTextBox).TabIndex = 4
            TryCast(editItem("ADDR_STATE").FindControl("rcbAddrState"), RadComboBox).TabIndex = 5
            TryCast(editItem("ZIP").FindControl("rtbZip"), RadTextBox).TabIndex = 6
            TryCast(editItem("BILLABLE_FLAG").FindControl("cbBillableFlag"), CheckBox).TabIndex = 8
            TryCast(editItem("EMCID").FindControl("rtbEtPrimaryIdentifier"), RadTextBox).TabIndex = 9
            TryCast(editItem("ELIG_PAYER_ID").FindControl("rtbETEligPayerID"), RadTextBox).TabIndex = 10
            TryCast(editItem("BCBS_MAPPING_FLAG").FindControl("cbBCBSFlag"), CheckBox).TabIndex = 11
            TryCast(editItem("BENEFIT_PHONE").FindControl("rtbEdBenefitPhn"), RadTextBox).TabIndex = 12
            TryCast(editItem("STATUS_PHONE").FindControl("rtbEdStatusPhn"), RadTextBox).TabIndex = 13
            TryCast(editItem("PRE_AUTH_PHONE").FindControl("rtbEdPreAuthPhn"), RadTextBox).TabIndex = 14
            TryCast(editItem("MED_REC_FAX").FindControl("rtbMedRecFax"), RadTextBox).TabIndex = 15
            TryCast(editItem("PRE_AUTH_FAX").FindControl("rtbPreAuthFax"), RadTextBox).TabIndex = 16
            TryCast(editItem("INJURY_DATE_BOX").FindControl("rcbInjuryDateBox"), RadComboBox).TabIndex = 17
            TryCast(editItem("SEND_PWK_FLAG").FindControl("cbSendPWKFlag"), CheckBox).TabIndex = 18
            TryCast(editItem("PWK_FAX_ATTENTION").FindControl("rtbPWKFaxAttention"), RadTextBox).TabIndex = 19
            TryCast(editItem("PWK_FAX_NUMBER").FindControl("rtbPWKFaxNumber"), RadMaskedTextBox).TabIndex = 20
            TryCast(editItem("COVID_ONLY_FLAG").FindControl("cbCovidOnly"), CheckBox).TabIndex = 21
            TryCast(editItem("INS_CATEGORY").FindControl("rcbEditInsCategory"), RadComboBox).TabIndex = 22

            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 25
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 26
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        End If
    End Sub

    Protected Sub rgPMCarriers_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPMCarriers.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPMCarriers_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPMCarriers.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPMCarriers_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPMCarriers.PreRender
        If pminscarid = "" Then
            If rgPMCarriers.Items.Count > 0 And rgPMCarriers.EditIndexes.Count = 0 And Not rgPMCarriers.MasterTableView.IsItemInserted And rgPMCarriers.SelectedIndexes.Count = 0 Then
                rgPMCarriers.Items(0).Selected = True
                rgPMCarriers.SelectedIndexes.Add(0)
                rgPMCarriers.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgPMCarriers.MasterTableView.FindItemByKeyValue("PM_INS_CAR_ID", Convert.ToInt32(pminscarid)) IsNot Nothing Then
                rgPMCarriers.MasterTableView.FindItemByKeyValue("PM_INS_CAR_ID", Convert.ToInt32(pminscarid)).Selected = True
            End If

        End If


        If rgPMCarriers.AllowFilteringByColumn Then
            TryCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPMCarriers.AllowFilteringByColumn Then
            TryCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsPMCarriers_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPMCarriers.Selecting
        If rgPMCarriers.MasterTableView.FilterExpression <> "" Then
            If e.DataSource.Where.ToString.Contains("('U',' ')") Then
                e.DataSource.Where = rgPMCarriers.MasterTableView.FilterExpression.ToString.Replace("it.ENROLLMENT_TYPE = ""('U',' ')""", "it.ENROLLMENT_TYPE IN {'U',' '}")
            End If
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgPMCarriers, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsPMCarriers_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPMCarriers.Inserted, edsPMCarriers.Updated
        If e.Exception Is Nothing Then
            pminscarid = DirectCast(e.Entity, PMAdmin.PM_INSURANCE_CARRIERS).PM_INS_CAR_ID
        End If
    End Sub

    Protected Sub rbGetSoftcareCarriers_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetSoftcareCarriers.Click
        If rgPMCarriers.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            Dim rcbFSubmitType = DirectCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbFSubmitType"), RadComboBox).SelectedValue
            rgPMCarriers.MasterTableView.GetColumn("CLAIM_SUBMIT_TYPE").CurrentFilterValue = rcbFSubmitType
            rgPMCarriers.MasterTableView.GetColumn("CLAIM_SUBMIT_TYPE").CurrentFilterFunction = GridKnownFunction.StartsWith
            If rcbFSubmitType = "All" Then
                rgPMCarriers.MasterTableView.GetColumn("CLAIM_SUBMIT_TYPE").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If

            Dim rcbBillFlag = DirectCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbBillFlag"), RadComboBox).SelectedValue
            rgPMCarriers.MasterTableView.GetColumn("BILLABLE_FLAG").CurrentFilterValue = rcbBillFlag
            rgPMCarriers.MasterTableView.GetColumn("BILLABLE_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
            If rcbBillFlag = "All" Then
                rgPMCarriers.MasterTableView.GetColumn("BILLABLE_FLAG").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If

            Dim rcbFPayerType As String = DirectCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbFPayerType"), RadComboBox).SelectedValue
            rgPMCarriers.MasterTableView.GetColumn("PAYER_TYPE").CurrentFilterValue = rcbFPayerType
            rgPMCarriers.MasterTableView.GetColumn("PAYER_TYPE").CurrentFilterFunction = GridKnownFunction.StartsWith
            If rcbFPayerType = "All" Then
                rgPMCarriers.MasterTableView.GetColumn("PAYER_TYPE").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If

            Dim rcbInvoiceType = DirectCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbInvoiceType"), RadComboBox).SelectedValue
            rgPMCarriers.MasterTableView.GetColumn("BCBS_MAPPING_FLAG").CurrentFilterValue = rcbInvoiceType
            rgPMCarriers.MasterTableView.GetColumn("BCBS_MAPPING_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
            If rcbInvoiceType = "All" Then
                rgPMCarriers.MasterTableView.GetColumn("BCBS_MAPPING_FLAG").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If
            Dim rcbEnrollType = DirectCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbEnrollType"), RadComboBox).SelectedValue
            rgPMCarriers.MasterTableView.GetColumn("ENROLLMENT_TYPE").CurrentFilterValue = rcbEnrollType
            rgPMCarriers.MasterTableView.GetColumn("ENROLLMENT_TYPE").CurrentFilterFunction = GridKnownFunction.StartsWith
            If rcbEnrollType = "All" Then
                rgPMCarriers.MasterTableView.GetColumn("ENROLLMENT_TYPE").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If

            Dim rcbFSendPWK = DirectCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbFSendPWK"), RadComboBox).SelectedValue
            rgPMCarriers.MasterTableView.GetColumn("SEND_PWK_FLAG").CurrentFilterValue = rcbFSendPWK
            rgPMCarriers.MasterTableView.GetColumn("SEND_PWK_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
            If rcbFSendPWK = "All" Then
                rgPMCarriers.MasterTableView.GetColumn("SEND_PWK_FLAG").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If

            Dim rcbCovidOnly = DirectCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbCovidOnly"), RadComboBox).SelectedValue
            rgPMCarriers.MasterTableView.GetColumn("COVID_ONLY_FLAG").CurrentFilterValue = rcbCovidOnly
            rgPMCarriers.MasterTableView.GetColumn("COVID_ONLY_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
            If rcbCovidOnly = "All" Then
                rgPMCarriers.MasterTableView.GetColumn("COVID_ONLY_FLAG").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If

            Dim rcbFInsCategory = DirectCast(rgPMCarriers.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbFInsCategory"), RadComboBox).SelectedValue
            rgPMCarriers.MasterTableView.GetColumn("INS_CATEGORY").CurrentFilterValue = rcbFInsCategory
            rgPMCarriers.MasterTableView.GetColumn("INS_CATEGORY").CurrentFilterFunction = GridKnownFunction.StartsWith
            If rcbFInsCategory = "All" Then
                rgPMCarriers.MasterTableView.GetColumn("INS_CATEGORY").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If

            For Each item As GridFilteringItem In rgPMCarriers.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
