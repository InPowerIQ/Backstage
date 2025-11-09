'================================================================================================================================
' Purpose : To Create Commission Groups.

' Who             When           What
''--------        -------        -------
''Yogesh        09-Oct-15       Intial

''Yogesh        2-Nov-15        Fixed the Filter Upper and lower case issue, Include the page unload, show filter and hide filter alignment.

''Yogesh        22-Dec-15       Fix the ajax issuue while adding and again click the link button and also while adding clear the filters.
''                               If the page is view visible false the rgplans add button and also click the image button visible false the add button in usercontrol.

'' Yogesh       23-Feb-16       Added the code for redirect to welcome screen & also done if the dropdown is cleared means text box value also should clear.
''
'' Divya Priya  13-Sep-2016     To add style sheet
''
'' Nandhinidevi 21-oct-2016     Change ucAttachment to ucClientAttachments user control.
''
'' Balkis       11-Apr-2017     Assign value for hfPartyType hidden field in corresponding OnClientItemRequesting event.
''
'' Vignesh Babu.S.S 14-Apr-2017 To change Plan Type Combobox to Web Service 
'' 
'' Shabitha S   12-Jul-2017     Added F3, F4, F6 keys for enhancement and changed rowclick funtion to client side (GetCommPlans) Web Method
''
'' Karthik      11-Oct-2017     Implemented text highlight in rcbCommPlnTypes while focus.
''==========================================================================================================================================

Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports Telerik.Web.UI
Imports System.Web.Services

Partial Class Commission_CommissionGroups
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim CommPlanId As String = ""
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim sdr As OracleDataReader
    Dim gridEditedItem As GridEditableItem
    Dim rcbCommGrp As RadComboBox
    Dim CommGrpName, State As String
    Dim l_comm_pln_id As String
    Dim l_comm_pln_type_id As String
    Dim PlanType As String
    Dim PolicyNumber As String
    Dim EffDate As String
    Dim RenewDate As String
    Dim TermDate As String
    Dim ProductType As String
    Dim GroupType As String
    Dim proj_pre_amt As String
    Dim ProjHeadCount As String
    Dim ProjComm As String
    Dim ProjCommAmt As String
    Dim carrier As String
    Dim carrierValue As String
    Dim carrierName As String

    Dim FiltEffDate As String = ""
    Dim FiltRenewDate As String = ""
    Dim FiltTermDate As String = ""


    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        hfFilterdate.Value = "NO"

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsCommGrps.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "CommissionModel")
        edsCommPlans.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "CommissionModel")

        Dim rcbCarrier As RadComboBox = TryCast(ucParCarrier.FindControl("rcbParties"), RadComboBox)
        rcbCarrier.OnClientSelectedIndexChanged = "rcbCarrier_OnClientSelectedIndexChanged"
        rcbCarrier.OnClientTextChange = "rcbCarrier_OnClientTextChange"
        rcbCarrier.OnClientItemsRequesting = "rcbCarrier_OnClientItemsRequesting"

        Dim rcbAgency As RadComboBox = TryCast(ucParAgency.FindControl("rcbParties"), RadComboBox)
        rcbAgency.OnClientSelectedIndexChanged = "rcbAgency_OnClientSelectedIndexChanged"
        rcbAgency.OnClientTextChange = "rcbAgency_OnClientTextChange"
        rcbAgency.OnClientItemsRequesting = "rcbAgency_OnClientItemsRequesting"

        Dim rcbAgent As RadComboBox = TryCast(ucParAgent.FindControl("rcbParties"), RadComboBox)
        rcbAgent.OnClientSelectedIndexChanged = "rcbAgent_OnClientSelectedIndexChanged"
        rcbAgent.OnClientTextChange = "rcbAgent_OnClientTextChange"
        rcbAgent.OnClientItemsRequesting = "rcbAgent_OnClientItemsRequesting"

        Dim rcbRegAgent As RadComboBox = TryCast(ucParRegAgent.FindControl("rcbParties"), RadComboBox)
        rcbRegAgent.OnClientSelectedIndexChanged = "rcbRegAgent_OnClientSelectedIndexChanged"
        rcbRegAgent.OnClientTextChange = "rcbRegAgent_OnClientTextChange"
        rcbRegAgent.OnClientItemsRequesting = "rcbRegAgent_OnClientItemsRequesting"

        Dim rcbReffBy As RadComboBox = TryCast(ucParRefBy.FindControl("rcbParties"), RadComboBox)
        rcbReffBy.OnClientSelectedIndexChanged = "rcbReffBy_OnClientSelectedIndexChanged"
        rcbReffBy.OnClientTextChange = "rcbReffBy_OnClientTextChange"
        rcbReffBy.OnClientItemsRequesting = "rcbReffBy_OnClientItemsRequesting"



        If Request("Context") = "View" Then

            imgAddNew.Visible = False
            rgCoomGrps.MasterTableView.GetColumn("EditCommandColumn").Display = False
            rgCoomGrps.MasterTableView.GetColumn("DeleteColumn").Display = False

            rgPlans.MasterTableView.GetColumn("CommPlanEditCmdClmn").Display = False
            rgPlans.MasterTableView.GetColumn("CommDelCmdClmn").Display = False



            tdCarrier.Style.Add("display", "none")
            tdNumCarrier.Style.Add("display", "")

            tdAgency.Style.Add("display", "none")
            tdNumAgency.Style.Add("display", "")

            tdAgent.Style.Add("display", "none")
            tdNumAgent.Style.Add("display", "")

            tdRegAgent.Style.Add("display", "none")
            tdNumRegAgent.Style.Add("display", "")


            tdRefBy.Style.Add("display", "none")
            tdNumRefBy.Style.Add("display", "")
        Else
            imgAddNew.Visible = True
            rgCoomGrps.MasterTableView.GetColumn("EditCommandColumn").Display = True
            rgCoomGrps.MasterTableView.GetColumn("DeleteColumn").Display = True
            rgPlans.MasterTableView.GetColumn("CommPlanEditCmdClmn").Display = True
            rgPlans.MasterTableView.GetColumn("CommDelCmdClmn").Display = True

        End If


        tdCarrier.Style.Add("display", "none")
        tdNumCarrier.Style.Add("display", "")

        tdAgency.Style.Add("display", "none")
        tdNumAgency.Style.Add("display", "")

        tdAgent.Style.Add("display", "none")
        tdNumAgent.Style.Add("display", "")

        tdRegAgent.Style.Add("display", "none")
        tdNumRegAgent.Style.Add("display", "")


        tdRefBy.Style.Add("display", "none")
        tdNumRefBy.Style.Add("display", "")


        hfRowSelect.Value = ""
        hfCommPlnId.Value = ""
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    Protected Sub rcbCommGrp_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        btnselect_Click(btnselect, New System.EventArgs)
    End Sub

    Protected Sub rcbCommGrpItemTemp_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        btnselect_Click(btnselect, New System.EventArgs)
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgPlans.MasterTableView.GetColumn("COMM_PLAN_TYPES.COMM_PLAN_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlans.MasterTableView.GetColumn("POLICY_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlans.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlans.MasterTableView.GetColumn("RENEWAL_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlans.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlans.MasterTableView.GetColumn("PROJ_PREMIUM_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlans.MasterTableView.GetColumn("PROJ_HEADCOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlans.MasterTableView.GetColumn("PROJ_COMM_PERCENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlans.MasterTableView.GetColumn("PROJ_COMM_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo

        If Request("Context") = "View" Then
            Dim rwAttachment As RadWindow = TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow)
            Dim rgAttachment As RadGrid = TryCast(rwAttachment.Controls(0).FindControl("rgAttachment"), RadGrid)
            rgAttachment.MasterTableView.GetColumn("AttachmtDeleteColumn").HeaderStyle.Width = 0
            rgAttachment.MasterTableView.GetColumn("EditAttachCommandColumn").HeaderStyle.Width = 0
            Dim cmdItem As GridCommandItem = DirectCast(rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub CommGrpClearFilter(ByVal filtergrid As RadGrid)
        For Each CommCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf CommCol Is GridTemplateColumn Then
                Dim CommClumn As GridTemplateColumn = TryCast(CommCol, GridTemplateColumn)
                CommClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub imgAddNew_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        hfCommGrpID.Value = ""
        edsCommGrps.WhereParameters("comm_grp_id").DefaultValue = 0
        rgCoomGrps.MasterTableView.IsItemInserted = True
        rgCoomGrps.MasterTableView.InsertItem()
        rgCoomGrps.MasterTableView.GetItems(GridItemType.NoRecordsItem)(0).Display = False
        rgPlans.DataBind()


        Dim rcbCarrier As RadComboBox = TryCast(ucParCarrier.FindControl("rcbParties"), RadComboBox)
        Dim rcbAgency As RadComboBox = TryCast(ucParAgency.FindControl("rcbParties"), RadComboBox)
        Dim rcbAgent As RadComboBox = TryCast(ucParAgent.FindControl("rcbParties"), RadComboBox)
        Dim rcbRegAgent As RadComboBox = TryCast(ucParRegAgent.FindControl("rcbParties"), RadComboBox)
        Dim rcbReffBy As RadComboBox = TryCast(ucParRefBy.FindControl("rcbParties"), RadComboBox)


        rcbCarrier.Text = ""
        rtbCarrier.Text = ""
        rtbNumCarrier.Text = ""
        rcbAgency.Text = ""
        rtbAgency.Text = ""
        rtbNumAgency.Text = ""
        rcbAgent.Text = ""
        rtbAgent.Text = ""
        rtbNumAgent.Text = ""
        rcbRegAgent.Text = ""
        rtbRegAgent.Text = ""
        rtbNumRegAgent.Text = ""
        rcbReffBy.Text = ""
        rtbRefBy.Text = ""
        rtbNumRefBy.Text = ""


    End Sub

    Protected Sub edsCommGrps_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCommGrps.Inserting
        If e.Exception Is Nothing Then
            DirectCast(e.Entity, CommissionModel.COMM_GROUPS).NAME = TryCast(rgCoomGrps.MasterTableView.GetInsertItem().FindControl("rtbGrpName"), RadTextBox).Text.ToUpper
            DirectCast(e.Entity, CommissionModel.COMM_GROUPS).STATE = TryCast(rgCoomGrps.MasterTableView.GetInsertItem().FindControl("rtbState"), RadTextBox).Text.ToUpper
        End If
    End Sub

    Protected Sub edsCommGrps_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCommGrps.Updating
        If e.Exception Is Nothing Then
            DirectCast(e.Entity, CommissionModel.COMM_GROUPS).NAME = CommGrpName.ToUpper
            DirectCast(e.Entity, CommissionModel.COMM_GROUPS).STATE = State.ToUpper
        End If
    End Sub

    Protected Sub edsCommGrps_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCommGrps.Inserted, edsCommGrps.Updated
        If e.Exception Is Nothing Then
            hfCommGrpID.Value = DirectCast(e.Entity, CommissionModel.COMM_GROUPS).COMM_GRP_ID
            hfCommgrpName.Value = DirectCast(e.Entity, CommissionModel.COMM_GROUPS).NAME
        End If

    End Sub

    Protected Sub edsCommGrps_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCommGrps.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        e.DataSource.Where += "it.COMM_GRP_ID=" & If(hfCommGrpID.Value = "", "0", hfCommGrpID.Value)
    End Sub

    '' Updated By Vignesh Babu.S.S on 04-14-2017
    Protected Sub edsCommPlans_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCommPlans.Inserting, edsCommPlans.Updating

        If TryCast(rgPlans.MasterTableView.GetItems(GridItemType.EditItem)(0).FindControl("rcbCommPlnTypes"), RadComboBox).SelectedValue <> "" Then
            DirectCast(e.Entity, CommissionModel.COMM_PLANS).COMM_PLN_TYP_ID = TryCast(rgPlans.MasterTableView.GetItems(GridItemType.EditItem)(0).FindControl("rcbCommPlnTypes"), RadComboBox).SelectedValue
        End If

        If hfCarId.Value <> "" Then
            DirectCast(e.Entity, CommissionModel.COMM_PLANS).CARRIER_PTY_ID = hfCarId.Value
        End If

        If hfCarAgency.Value <> "" Then
            DirectCast(e.Entity, CommissionModel.COMM_PLANS).AGENCY_PTY_ID = hfCarAgency.Value
        End If

        If hfCarAgent.Value <> "" Then
            DirectCast(e.Entity, CommissionModel.COMM_PLANS).AGENT_PTY_ID = hfCarAgent.Value
        End If


        If hfRegAgent.Value <> "" Then
            DirectCast(e.Entity, CommissionModel.COMM_PLANS).REGISTERED_AGENT_PTY_ID = hfRegAgent.Value
        End If

        If hfCommGrpID.Value <> "" Then
            DirectCast(e.Entity, CommissionModel.COMM_PLANS).COMM_GRP_ID = hfCommGrpID.Value
        End If

        If hfReffBy.Value <> "" Then
            DirectCast(e.Entity, CommissionModel.COMM_PLANS).REFERRED_BY_PTY_ID = hfReffBy.Value
        End If

        DirectCast(e.Entity, CommissionModel.COMM_PLANS).COMM_CALC_METHOD = "PREMIUM"
    End Sub


    Protected Sub edsCommPlans_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCommPlans.Inserted, edsCommPlans.Updated
        If e.Exception Is Nothing Then
            CommPlanId = DirectCast(e.Entity, CommissionModel.COMM_PLANS).COMM_PLN_ID
        End If
    End Sub

    Protected Sub edsCommPlans_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCommPlans.Selecting

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgPlans.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgPlans, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += "it.COMM_GRP_ID = " & If(hfCommGrpID.Value = "", "0", hfCommGrpID.Value)
    End Sub

    Protected Sub rgPlans_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlans.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                CommPlanId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("COMM_PLN_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            CommPlanId = ""
        End If

        If e.CommandName = "Filter" Then
            If TryCast(rgPlans.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFilterEffDate"), RadDatePicker).SelectedDate IsNot Nothing Then
                FiltEffDate = DirectCast(rgPlans.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFilterEffDate"), RadDatePicker).SelectedDate
            Else
                FiltEffDate = ""
            End If


            If TryCast(rgPlans.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFiltRenewDate"), RadDatePicker).SelectedDate IsNot Nothing Then
                FiltRenewDate = DirectCast(rgPlans.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFiltRenewDate"), RadDatePicker).SelectedDate
            Else
                FiltRenewDate = ""
            End If

            If TryCast(rgPlans.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFiltTermDate"), RadDatePicker).SelectedDate IsNot Nothing Then
                FiltTermDate = DirectCast(rgPlans.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFiltTermDate"), RadDatePicker).SelectedDate
            Else
                FiltTermDate = ""
            End If

        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            tdCarrier.Style.Add("display", "")
            tdNumCarrier.Style.Add("display", "none")

            tdAgency.Style.Add("display", "")
            tdNumAgency.Style.Add("display", "none")

            tdAgent.Style.Add("display", "")
            tdNumAgent.Style.Add("display", "none")

            tdRegAgent.Style.Add("display", "")
            tdNumRegAgent.Style.Add("display", "none")


            tdRefBy.Style.Add("display", "")
            tdNumRefBy.Style.Add("display", "none")
            rgPlans.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If e.CommandName = "Edit" Then
            rgPlans.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPlans.ClientSettings.Selecting.AllowRowSelect = True
        End If

        '' Added by shabitha to Check Insert Condition

        If e.CommandName = "InitInsert" Then
            hfInitInsert.Value = "InitInsert"
        Else
            hfInitInsert.Value = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgPlans.AllowFilteringByColumn = True
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlanShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlanShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPlans.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPlans.AllowFilteringByColumn = False
            CommGrpClearFilter(rgPlans)
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlanShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlanShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgPlans.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            CommGrpClearFilter(rgPlans)
            rgPlans.Rebind()
            rgPlans.AllowFilteringByColumn = True
        End If


        Dim rcbCarrier As RadComboBox = TryCast(ucParCarrier.FindControl("rcbParties"), RadComboBox)
        Dim rcbAgency As RadComboBox = TryCast(ucParAgency.FindControl("rcbParties"), RadComboBox)
        Dim rcbAgent As RadComboBox = TryCast(ucParAgent.FindControl("rcbParties"), RadComboBox)
        Dim rcbRegAgent As RadComboBox = TryCast(ucParRegAgent.FindControl("rcbParties"), RadComboBox)
        Dim rcbReffBy As RadComboBox = TryCast(ucParRefBy.FindControl("rcbParties"), RadComboBox)



        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
        End If

        If e.CommandName = "InitInsert" Then
            hfAssign.Value = "Yes"
            CommGrpClearFilter(rgPlans)
            rgPlans.AllowFilteringByColumn = False
            rgPlans.MasterTableView.ClearSelectedItems()
            rgPlans.Rebind()
            rcbCarrier.Text = ""
            rcbCarrier.SelectedValue = ""
            rtbCarrier.Text = ""
            rcbAgency.Text = ""
            rcbAgency.SelectedValue = ""
            rtbAgency.Text = ""
            rcbAgent.Text = ""
            rcbAgent.SelectedValue = ""
            rtbAgent.Text = ""
            rcbRegAgent.Text = ""
            rcbRegAgent.SelectedValue = ""
            rtbRegAgent.Text = ""
            rcbReffBy.Text = ""
            rcbReffBy.SelectedValue = ""
            rtbRefBy.Text = ""
        End If

    End Sub


    Protected Sub rgPlans_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPlans.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            
           
            ''To hide edit and delete button  while editing
            If rgPlans.EditIndexes.Count > 0 Or rgPlans.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("CommPlanEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("CommDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If




            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkPlanCmdItmTxt"), LinkButton).Text = " Edit Plan Type : " + DataBinder.Eval(e.Item.DataItem, "COMM_PLAN_TYPES.COMM_PLN_TYP_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPlanShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPlanClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPlanCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkPlanCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")

            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPlanShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPlanClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkPlanCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkPlanCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If




            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPlans.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbCommPlnTypes As RadComboBox = TryCast(editItem("COMM_PLAN_TYPES.COMM_PLAN_TYP_CODE").FindControl("rcbCommPlnTypes"), RadComboBox)
                rcbCommPlnTypes.Focus()
                Dim rntbProjPreAmnt As RadNumericTextBox = TryCast(editItem("PROJ_PREMIUM_AMOUNT").FindControl("rntbProjPreAmnt"), RadNumericTextBox)
                Dim rntbProjHeadCount As RadNumericTextBox = TryCast(editItem("PROJ_HEADCOUNT").FindControl("rntbProjHeadCount"), RadNumericTextBox)
                Dim rntbProjCommPercent As RadNumericTextBox = TryCast(editItem("PROJ_COMM_PERCENT").FindControl("rntbProjCommPercent"), RadNumericTextBox)
                Dim rntbProjCommAmnt As RadNumericTextBox = TryCast(editItem("PROJ_COMM_AMOUNT").FindControl("rntbProjCommAmnt"), RadNumericTextBox)
                rntbProjPreAmnt.Value = "0.00"
                rntbProjHeadCount.Value = "0"
                rntbProjCommPercent.Value = "0.00"
                rntbProjCommAmnt.Value = "0.00"
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 22
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 23
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            '' ///     Added By Shabitha  for  F4 Option       ///    ''

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPlans.MasterTableView.IsItemInserted Then



                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("COMM_PLAN_TYPES.COMM_PLAN_TYP_CODE").FindControl("rcbCommPlnTypes"), RadComboBox).SelectedValue = l_comm_pln_type_id
                TryCast(item("COMM_PLAN_TYPES.COMM_PLAN_TYP_CODE").FindControl("rcbCommPlnTypes"), RadComboBox).Text = PlanType
                If PolicyNumber <> "" Then
                    TryCast(item("POLICY_NUMBER").FindControl("rtbPolicyNo"), RadTextBox).Text = PolicyNumber
                End If
                If EffDate <> "" Then
                    TryCast(item("EFFECTIVE_DATE").FindControl("rdpEffDate"), RadDatePicker).SelectedDate = EffDate
                End If

                If RenewDate <> "" Then
                    TryCast(item("RENEWAL_DATE").FindControl("rdpRenewDate"), RadDatePicker).SelectedDate = RenewDate
                End If

                If TermDate <> "" Then
                    TryCast(item("TERMINATION_DATE").FindControl("rdpTermDate"), RadDatePicker).SelectedDate = TermDate
                End If

                TryCast(item("PRODUCT_TYPE").FindControl("rcbProdType"), RadComboBox).SelectedValue = ProductType
                TryCast(item("GROUP_TYPE").FindControl("rcbGrpType"), RadComboBox).SelectedValue = GroupType

                TryCast(item("PROJ_PREMIUM_AMOUNT").FindControl("rntbProjPreAmnt"), RadNumericTextBox).Value = proj_pre_amt
                TryCast(item("PROJ_HEADCOUNT").FindControl("rntbProjHeadCount"), RadNumericTextBox).Value = ProjHeadCount
                TryCast(item("PROJ_COMM_PERCENT").FindControl("rntbProjCommPercent"), RadNumericTextBox).Value = ProjComm
                TryCast(item("PROJ_COMM_AMOUNT").FindControl("rntbProjCommAmnt"), RadNumericTextBox).Value = ProjCommAmt

            End If



        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPlans.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rcbCommPlnTypes As RadComboBox = TryCast(editItem("COMM_PLAN_TYPES.COMM_PLAN_TYP_CODE").FindControl("rcbCommPlnTypes"), RadComboBox)
            rcbCommPlnTypes.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 22
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 23
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If TypeOf e.Item Is GridFilteringItem Then
            If FiltEffDate <> "" Then
                DirectCast(rgPlans.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFilterEffDate"), RadDatePicker).SelectedDate = FiltEffDate
            End If
            If FiltRenewDate <> "" Then
                DirectCast(rgPlans.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFiltRenewDate"), RadDatePicker).SelectedDate = FiltRenewDate
            End If

            If FiltTermDate <> "" Then
                DirectCast(rgPlans.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFiltTermDate"), RadDatePicker).SelectedDate = FiltTermDate
            End If
        End If


    End Sub

    Protected Sub rgPlans_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPlans.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlans_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPlans.ItemInserted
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

    Protected Sub rgPlans_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPlans.ItemUpdated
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

    Protected Sub rgPlans_PreRender(sender As Object, e As System.EventArgs) Handles rgPlans.PreRender
        If CommPlanId = "" Then
            If rgPlans.Items.Count > 0 And rgPlans.EditIndexes.Count = 0 And Not rgPlans.MasterTableView.IsItemInserted And rgPlans.SelectedIndexes.Count = 0 Then
                rgPlans.Items(0).Selected = True
                rgPlans.SelectedIndexes.Add(0)

            End If
        Else
            If rgPlans.MasterTableView.FindItemByKeyValue("COMM_PLN_ID", Convert.ToInt32(CommPlanId)) IsNot Nothing Then
                rgPlans.MasterTableView.FindItemByKeyValue("COMM_PLN_ID", Convert.ToInt32(CommPlanId)).Selected = True

            End If
        End If


        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("lnkPlanCmdItmTxt"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("imgHotKeys"), ImageButton).Visible = False
        End If


        Dim rcbCarrier As RadComboBox = TryCast(ucParCarrier.FindControl("rcbParties"), RadComboBox)
        Dim rcbAgency As RadComboBox = TryCast(ucParAgency.FindControl("rcbParties"), RadComboBox)
        Dim rcbAgent As RadComboBox = TryCast(ucParAgent.FindControl("rcbParties"), RadComboBox)
        Dim rcbRegAgent As RadComboBox = TryCast(ucParRegAgent.FindControl("rcbParties"), RadComboBox)
        Dim rcbReffBy As RadComboBox = TryCast(ucParRefBy.FindControl("rcbParties"), RadComboBox)

        If rgPlans.SelectedIndexes.Count = 0 Then
            rcbCarrier.Text = ""
            rcbCarrier.SelectedValue = ""
            rtbCarrier.Text = ""
            rtbNumCarrier.Text = ""

            rcbAgency.Text = ""
            rcbAgency.SelectedValue = ""
            rtbAgency.Text = ""
            rtbNumAgency.Text = ""

            rtbNumAgent.Text = ""
            rtbNumRegAgent.Text = ""

            rcbAgent.Text = ""
            rcbAgent.SelectedValue = ""
            rtbAgent.Text = ""
            rtbAgent.Text = ""

            rcbRegAgent.Text = ""
            rcbRegAgent.SelectedValue = ""
            rtbRegAgent.Text = ""
            rtbRegAgent.Text = ""

            rcbReffBy.Text = ""
            rcbReffBy.SelectedValue = ""
            rtbRefBy.Text = ""

        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgPlans.AllowFilteringByColumn Then
                TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlanShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlanShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgPlans.AllowFilteringByColumn Then
                TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlanShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlanShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlanClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub btnselect_Click(sender As Object, e As System.EventArgs) Handles btnselect.Click
        Try
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            cmd.Connection = con
            cmd.CommandText = " SELECT " & _
                                          " cg.comm_grp_id " & _
                                       " , g.grp_num ECSGrpNum " & _
                                        ", g.name ECSGrpName  " & _
                                          ", cg.name CommName  " & _
                               " FROM " & _
                                        " comm_groups cg " & _
                                        " LEFT JOIN groups g ON(g.grp_id = cg.grp_id)" & _
                              " WHERE " & _
                                        " cg.comm_grp_id=" & hfCommGrpID.Value

            con.Open()
            sdr = cmd.ExecuteReader()
            sdr.Read()
            If sdr.HasRows Then
                hfCommgrpName.Value = sdr("CommName").ToString
                hfECSGrpName.Value = sdr("ECSGrpName").ToString
                hfECSGrpNum.Value = sdr("ECSGrpNum").ToString
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))

        Finally
            cmd.Dispose()
            con.Close()
        End Try

        rgCoomGrps.Rebind()
        rgPlans.Rebind()

        TryCast(TryCast(rgCoomGrps.MasterTableView.Items(0).FindControl("ucCommGroupForGridEdit"), UserControl).FindControl("rcbCommGroups"), RadComboBox).Text = hfCommgrpName.Value
        TryCast(TryCast(rgCoomGrps.MasterTableView.Items(0).FindControl("ucCommGroupForGridEdit"), UserControl).FindControl("rcbCommGroups"), RadComboBox).SelectedValue = hfCommGrpID.Value
    End Sub
    ' commented by Nandhinidevi on (25-oct-2016)
    'Protected Sub btnAttachment_Click(sender As Object, e As System.EventArgs) Handles btnAttachment.Click
    '    TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow).VisibleOnPageLoad = True
    '    Dim WindowTitle As String = String.Format("Attachments - Group Name: {0}", hfCommgrpName.Value)
    '    TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow).Title = WindowTitle
    '    If Request("Context") = "View" Then
    '        Dim rgAttachment As RadGrid = TryCast(ucClientAttachments.FindControl("rwAttachment").Controls(0).FindControl("rgAttachment"), RadGrid)
    '        rgAttachment.MasterTableView.GetColumn("AttachmtDeleteColumn").Display = False
    '        Dim cmdItem As GridCommandItem = TryCast(rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
    '        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
    '        DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Visible = False
    '    End If
    'End Sub

    Protected Sub rgCoomGrps_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCoomGrps.ItemCommand
        If e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
        End If

        If e.CommandName = "Update" Then
            CommGrpName = TryCast(e.Item.FindControl("rtbGrpName"), RadTextBox).Text
            State = TryCast(e.Item.FindControl("rtbState"), RadTextBox).Text
        End If
    End Sub

    Protected Sub rgCoomGrps_ItemCreated(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgCoomGrps.ItemCreated
        If TypeOf e.Item Is GridNoRecordsItem Then
            Dim NoRecordsItem As GridNoRecordsItem = TryCast(e.Item, GridNoRecordsItem)
            rcbCommGrp = TryCast(TryCast(NoRecordsItem.FindControl("ucCommGroupForGrid"), UserControl).FindControl("rcbCommGroups"), RadComboBox)
            rcbCommGrp.OnClientSelectedIndexChanged = "rcbCommGrpNoRecord_OnClientSelectedIndexChanged"
            rcbCommGrp.AutoPostBack = True
            AddHandler rcbCommGrp.SelectedIndexChanged, AddressOf rcbCommGrp_SelectedIndexChanged
        End If
    End Sub

    Protected Sub rgCoomGrps_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgCoomGrps.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            If TypeOf e.Item Is GridDataItem And Not rgCoomGrps.MasterTableView.IsItemInserted And e.Item.IsInEditMode = False Then
                rcbCommGrp = TryCast(TryCast(dataItem("NAME").FindControl("ucCommGroupForGridEdit"), UserControl).FindControl("rcbCommGroups"), RadComboBox)
                rcbCommGrp.OnClientSelectedIndexChanged = "rcbCommGrp_OnClientSelectedIndexChanged"
                AddHandler rcbCommGrp.SelectedIndexChanged, AddressOf rcbCommGrpItemTemp_SelectedIndexChanged
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCoomGrps.MasterTableView.IsItemInserted Then
                gridEditedItem = DirectCast(e.Item, GridEditableItem)
                TryCast(gridEditedItem("NAME").FindControl("rtbGrpName"), RadTextBox).Focus()
                TryCast(gridEditedItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(gridEditedItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(gridEditedItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If



            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCoomGrps.MasterTableView.IsItemInserted Then
                gridEditedItem = DirectCast(e.Item, GridEditableItem)
                TryCast(gridEditedItem("NAME").FindControl("rtbGrpName"), RadTextBox).Focus()
                TryCast(gridEditedItem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(gridEditedItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(gridEditedItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgCoomGrps_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCoomGrps.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCoomGrps_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCoomGrps.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
        rgCoomGrps.MasterTableView.GetItems(GridItemType.NoRecordsItem)(0).Visible = False
    End Sub

    Protected Sub rgCoomGrps_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCoomGrps.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
            rgCoomGrps.MasterTableView.GetItems(GridItemType.NoRecordsItem)(0).Visible = False
        End If
    End Sub

    Protected Sub rgCoomGrps_PreRender(sender As Object, e As System.EventArgs) Handles rgCoomGrps.PreRender
        If rgCoomGrps.MasterTableView.Items.Count > 0 AndAlso rgCoomGrps.EditIndexes.Count = 0 Then
            rcbCommGrp = TryCast(TryCast(rgCoomGrps.MasterTableView.Items(0).FindControl("ucCommGroupForGridEdit"), UserControl).FindControl("rcbCommGroups"), RadComboBox)
            rcbCommGrp.Text = hfCommgrpName.Value
            rcbCommGrp.Width = 250
        End If
    End Sub

    '' Added By Vignesh Babu.S.S on 04-14-2017
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCommPlnTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        If context("matchStr").ToString <> "" Then
            matchStr = " AND comm_pln_typ_code LIKE '" + context("matchStr").ToString.ToUpper & "%'"
        Else
            matchStr = ""
        End If

        query = " SELECT                    " & _
                "   cpt.comm_pln_typ_id     " & _
                "   , cpt.comm_pln_typ_code " & _
                "   , cpt.comm_pln_typ_desc " & _
                " FROM                      " & _
                "   comm_plan_types cpt     " & _
                " WHERE                     " & _
                "   1=1 " & matchStr

        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daCPT As New OracleDataAdapter(cmd)
        Dim dtCPT As New DataTable()

        Try
            con.Open()
            daCPT.Fill(dtCPT)

            For Each dtRow As DataRow In dtCPT.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("comm_pln_typ_code").ToString()
                itemData.Value = dtRow("comm_pln_typ_id").ToString()
                itemData.Attributes("comm_pln_typ_desc") = dtRow("comm_pln_typ_desc").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()

        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtCPT.Dispose()
            daCPT.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbF4Option_Click(sender As Object, e As System.EventArgs) Handles rbF4Option.Click
        Dim seletedItems As GridDataItem = rgPlans.MasterTableView.GetSelectedItems(0)

        l_comm_pln_id = seletedItems.GetDataKeyValue("COMM_PLN_ID")
        l_comm_pln_type_id = seletedItems.GetDataKeyValue("COMM_PLN_TYP_ID").ToString
        PlanType = TryCast(seletedItems.FindControl("lblCommPlanType"), Label).Text
        PolicyNumber = TryCast(seletedItems.FindControl("lblPolicyNo"), Label).Text
        EffDate = TryCast(seletedItems.FindControl("lblEffDate"), Label).Text
        RenewDate = TryCast(seletedItems.FindControl("lblRenewDate"), Label).Text
        TermDate = TryCast(seletedItems.FindControl("lblTermDate"), Label).Text
        ProductType = TryCast(seletedItems.FindControl("lblProdType"), Label).Text
        GroupType = TryCast(seletedItems.FindControl("lblGrpType"), Label).Text
        proj_pre_amt = TryCast(seletedItems.FindControl("lblProjPreAmnt"), Label).Text
        ProjHeadCount = TryCast(seletedItems.FindControl("lblProjHeadCount"), Label).Text
        ProjComm = TryCast(seletedItems.FindControl("lblProjCommPer"), Label).Text
        ProjCommAmt = TryCast(seletedItems.FindControl("lblProjCommAmnt"), Label).Text
        hfCommPlnId.Value = seletedItems.GetDataKeyValue("COMM_PLN_ID")
        rgPlans.Items(0).FireCommandEvent("InitInsert", String.Empty)

    End Sub

    Protected Sub rbF6Option_Click(sender As Object, e As System.EventArgs) Handles rbF6Option.Click
        rgPlans.Items(0).FireCommandEvent("InitInsert", String.Empty)
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCommPlans(ByVal Comm_pln_id As String) As Hashtable
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim drCommPlans As OracleDataReader
        Dim query As String = ""
        Dim result As New Hashtable



        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " SELECT " & _
                                " cp.comm_pln_id " & _
                                " , cp.registered_agent_pty_id  regAgentid" & _
                                " , cp.referred_by_pty_id  refPtyid " & _
                                " , cp.carrier_pty_id  CarPtyid " & _
                                " , cp.agent_pty_id  AgentPtyid " & _
                                " , cp.agency_pty_id  AgencyPtyid " & _
                                " , reg_pty.pty_num RegAgNum " & _
                                " , reg_pty.name RegAgName " & _
                                " , ref_pty.pty_num RefAgNum " & _
                                " , ref_pty.name RefAgName " & _
                                " , carr_pty.pty_num carPtyNum " & _
                                " , carr_pty.name  carPtyName " & _
                                " , agent_pty.pty_num  agentPtyNum " & _
                                " , agent_pty.name agentPtyName " & _
                                " , agency_pty.pty_num agencyPtyNum " & _
                                " , agency_pty.name agencyPtyName " & _
                    " FROM " & _
                                " comm_plans cp " & _
                                " JOIN parties reg_pty ON ( reg_pty.pty_id = cp.registered_agent_pty_id ) " & _
                                " LEFT JOIN parties ref_pty ON ( ref_pty.pty_ID = cp.referred_by_pty_id ) " & _
                                " JOIN parties carr_pty ON ( carr_pty.pty_id = cp.carrier_pty_id ) " & _
                                " JOIN parties agent_pty ON ( agent_pty.pty_id = cp.agent_pty_id) " & _
                                " JOIN parties agency_pty ON ( agency_pty.pty_id = cp.agency_pty_id ) " & _
                    " WHERE " & _
                                " cp.comm_pln_id=" & Comm_pln_id

            con.Open()
            cmd = New OracleCommand(query, con)
            drCommPlans = cmd.ExecuteReader




            If drCommPlans.HasRows Then
                drCommPlans.Read()

                result.Add("carPtyNum", drCommPlans("carPtyNum").ToString)
                result.Add("CarPtyid", drCommPlans("CarPtyid").ToString)
                result.Add("carPtyName", drCommPlans("carPtyName").ToString)


                result.Add("agencyPtyNum", drCommPlans("agencyPtyNum").ToString)
                result.Add("AgencyPtyid", drCommPlans("AgencyPtyid").ToString)
                result.Add("agencyPtyName", drCommPlans("agencyPtyName").ToString)

                result.Add("agentPtyNum", drCommPlans("agentPtyNum").ToString)
                result.Add("AgentPtyid", drCommPlans("AgentPtyid").ToString)
                result.Add("agentPtyName", drCommPlans("agentPtyName").ToString)

                result.Add("RegAgNum", drCommPlans("RegAgNum").ToString)
                result.Add("regAgentid", drCommPlans("regAgentid").ToString)
                result.Add("RegAgName", drCommPlans("RegAgName").ToString)
                result.Add("ErrMsg", "SUCCESS")

                result.Add("RefAgNum", drCommPlans("RefAgNum").ToString)
                result.Add("refPtyid", drCommPlans("refPtyid").ToString)
                result.Add("RefAgName", drCommPlans("RefAgName").ToString)
            End If

            drCommPlans.Close()
        Catch ex As Exception
            result.Add("ErrMsg", ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    '' //////////  F8 Option   /////////////////////''

    Protected Sub rbF8Option_Click(sender As Object, e As System.EventArgs) Handles rbF8Option.Click
        If rgPlans.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            Dim rcbProductType = DirectCast(rgPlans.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbFilProdType"), RadComboBox).SelectedValue
            Dim rcbGrpType = DirectCast(rgPlans.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbFilGrpType"), RadComboBox).SelectedValue
            Dim rdpFiltEffdate = DirectCast(rgPlans.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFilterEffDate"), RadDatePicker).SelectedDate
            Dim rdpFiltTermDate = DirectCast(rgPlans.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFiltTermDate"), RadDatePicker).SelectedDate
            Dim rdpFiltRenewdate = DirectCast(rgPlans.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFiltRenewDate"), RadDatePicker).SelectedDate



            If rcbProductType = "All" Then
                rgPlans.MasterTableView.GetColumn("PRODUCT_TYPE").CurrentFilterFunction = GridKnownFunction.NoFilter
            Else
                rgPlans.MasterTableView.GetColumn("PRODUCT_TYPE").CurrentFilterValue = rcbProductType
                rgPlans.MasterTableView.GetColumn("PRODUCT_TYPE").CurrentFilterFunction = GridKnownFunction.EqualTo
            End If

            If rcbGrpType = "All" Then
                rgPlans.MasterTableView.GetColumn("GROUP_TYPE").CurrentFilterFunction = GridKnownFunction.NoFilter
            Else
                rgPlans.MasterTableView.GetColumn("GROUP_TYPE").CurrentFilterValue = rcbGrpType
                rgPlans.MasterTableView.GetColumn("GROUP_TYPE").CurrentFilterFunction = GridKnownFunction.EqualTo
            End If

            If rdpFiltEffdate IsNot Nothing Then
                rgPlans.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = rdpFiltEffdate
                rgPlans.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
            Else
                rgPlans.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = ""
                rgPlans.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = GridKnownFunction.NoFilter

            End If

            If rdpFiltRenewdate IsNot Nothing Then
                rgPlans.MasterTableView.GetColumn("RENEWAL_DATE").CurrentFilterValue = rdpFiltRenewdate
                rgPlans.MasterTableView.GetColumn("RENEWAL_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
            Else
                rgPlans.MasterTableView.GetColumn("RENEWAL_DATE").CurrentFilterValue = ""
                rgPlans.MasterTableView.GetColumn("RENEWAL_DATE").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If

            If rdpFiltTermDate IsNot Nothing Then
                rgPlans.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = rdpFiltTermDate
                rgPlans.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
            Else
                rgPlans.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = ""
                rgPlans.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If

       

            For Each item As GridFilteringItem In rgPlans.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
        hfFilterdate.Value = "NO"
    End Sub



End Class