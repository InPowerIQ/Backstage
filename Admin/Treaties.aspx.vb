'========================================================================
' Purpose : Treaties
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
''   Saranya       02-Sep-14      Initial 
''=======================================================================
'' Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''  Uma              06-Aug-15     Functionalities & Alignments
''
''  Santhi           02-Dec-16     Restrict Add, Edit, Delete for View Treaties Page.
''
''  Freeda.S.N       03-Jan-16     Changed ucAttachment to ucClientAttachments  
''
'' Dhamu            28-Mar-2018     Fixed CC not showing 
''
'' Dhamu            28-Mar-2018    To Show CC Card Bank Name instead of card number
''
'' Balkis           20-Sep-2019    Set empty message for bank account dropdown. Commented code inside 'rcbBankCC_OnClientDropDownOpening'.
''
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Web.Configuration
Partial Class Admin_Treaties
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsBankAcc.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        edsBankCC.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        edsFeeType.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        edsInterfaceAcc.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        edsParties.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        edsTreaties.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        edsTreaties1.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        edsTreatiesTiers.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        edsTreatyDetails.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        edsTreatyFeeTypes.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")

        sdsPartyNum.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        If Request("Context") = "View" Then
            imgAttachment.Visible = False
            rgTreaties.MasterTableView.Columns.FindByUniqueName("TreatiesEdit").Visible = False
            rgTreaties.MasterTableView.Columns.FindByUniqueName("TreatiesDelete").Visible = False
            rgTiers.MasterTableView.Columns.FindByUniqueName("TiersEdit").Visible = False
            rgTiers.MasterTableView.Columns.FindByUniqueName("TiersDelete").Visible = False
            rgPercentage.MasterTableView.Columns.FindByUniqueName("PercentageEdit").Visible = False
            rgPercentage.MasterTableView.Columns.FindByUniqueName("PercentageDelete").Visible = False
        End If
    End Sub

    'Protected Sub btnAttach_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnAttach.Click
    '    TryCast(ucAttachment.FindControl("rwAttachment"), RadWindow).VisibleOnPageLoad = True
    'End Sub

    Protected Sub rgTreaties_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTreaties.ItemCommand
        If e.CommandName = "RowClick" Then
            rgTieredFees.Rebind()
            rgTiers.Rebind()
            rgPercentage.Rebind()
        ElseIf e.CommandName = "InitInsert" Or e.CommandName = "Update" Then
            rgTreaties.MasterTableView.ClearSelectedItems()
            rgTreaties.ClientSettings.Selecting.AllowRowSelect = False
            rgTreaties.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgTreaties.ClientSettings.Selecting.AllowRowSelect = True
            rgTreaties.ClientSettings.EnablePostBackOnRowClick = True
        End If
        If e.CommandName = "InitInsert" Then
            hftryid.Value = ""
        End If
    End Sub

    Protected Sub rgTreaties_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTreaties.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgTreaties.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                Dim cmdItem As GridCommandItem = DirectCast(rgTreaties.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                ' hide add new record button and show edit Treaties imagebutton.
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Treaties : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                End If

                ' hide add new record button and show add Treaties imagebutton.
                If e.Item.OwnerTableView.IsItemInserted Then
                    Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                    DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Add Treaties"
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Style.Add("Cursor", "default")
                End If
            End If
        End If
    End Sub

    Protected Sub rgTreaties_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTreaties.PreRender
        If rgTreaties.MasterTableView.Items.Count <> 0 And rgTreaties.MasterTableView.IsItemInserted <> True Then
            If rgTreaties.SelectedIndexes.Count = 0 Then
                rgTreaties.SelectedIndexes.Add(0)
                rgTreaties.MasterTableView.Items(0).Selected = True
                rgTreaties.Items(0).FireCommandEvent("RowClick", "")
            End If
        End If

        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = DirectCast(rgTreaties.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
            Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
            lnkinsBtn.Text = "Treaties"
            lnkinsBtn.OnClientClick = "return false"
            lnkinsBtn.Style.Add("Cursor", "default")
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgTieredFees_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTieredFees.ItemCommand

        Dim cmdItem As GridCommandItem = DirectCast(rgTieredFees.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgTieredFees.AllowFilteringByColumn = True
            ClearFilterExpression(rgTieredFees)
            rgTieredFees.Rebind()
            TryCast(rgTieredFees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgTieredFees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTieredFees.AllowFilteringByColumn = False
            rgTieredFees.Rebind()
            TryCast(rgTieredFees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTieredFees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTieredFees)
        End If

        If e.CommandName = "RowClick" Then
            rgTiers.Rebind()
        ElseIf e.CommandName = "InitInsert" Or e.CommandName = "Update" Then
            rgTieredFees.MasterTableView.ClearSelectedItems()
            rgTieredFees.ClientSettings.Selecting.AllowRowSelect = False
            rgTieredFees.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgTieredFees.ClientSettings.Selecting.AllowRowSelect = True
            rgTieredFees.ClientSettings.EnablePostBackOnRowClick = True
        End If


        If e.CommandName = "InitInsert" Then
            rgTieredFees.MasterTableView.GetColumn("TreatiesFeeEdit").Visible = True
        End If
        If e.CommandName = "PerformInsert" Then

            Dim eitem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim rcbFeeCode As RadComboBox = TryCast(eitem.FindControl("rcbFeeCode"), RadComboBox)
            edsTreatyFeeTypes.InsertParameters("TRY_ID").DefaultValue = rcbFeeCode.SelectedValue
        End If
    End Sub
    Protected Sub rgTieredFees_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTieredFees.ItemDataBound

        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(e.Item.FindControl("rcbFeeCode"), RadComboBox).Text = DataBinder.Eval(e.Item.DataItem, "FEE_TYPES.FEE_CODE").ToString
            End If
        End If
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgTieredFees.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            TryCast(dataItem("TreatiesFeeEdit").Controls(0), ImageButton).Visible = False

            ' hide add new record button and show add Treaties imagebutton.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                TryCast(dataItem("TreatiesFeeEdit").Controls(0), ImageButton).Visible = True
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                '' rgTieredFees.MasterTableView.GetColumn("TreatiesFeeEdit").Visible = False
            End If

        End If

    End Sub

    Protected Sub rgTiers_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTiers.ItemCommand
        If e.CommandName = "RowClick" Then
            rgPercentage.Rebind()
        ElseIf e.CommandName = "InitInsert" Or e.CommandName = "Update" Then
            rgTiers.MasterTableView.ClearSelectedItems()
            rgTiers.ClientSettings.Selecting.AllowRowSelect = False
            rgTiers.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgTiers.ClientSettings.Selecting.AllowRowSelect = True
            rgTiers.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "InitInsert" Then
            rgTiers.MasterTableView.GetColumn("TiersEdit").Display = True
        End If

        Dim cmdItem As GridCommandItem = DirectCast(rgTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgTiers.AllowFilteringByColumn = True
            ClearFilterExpression(rgTiers)
            rgTiers.Rebind()
            TryCast(rgTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTiers.AllowFilteringByColumn = False
            rgTiers.Rebind()
            TryCast(rgTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTiers)
        End If
    End Sub

    Protected Sub rgTiers_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTiers.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgTiers.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then

                Dim cmdItem As GridCommandItem = DirectCast(rgTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                'hide edit and delete imagebutton while editing
                If rgTiers.EditIndexes.Count > 0 Or rgTiers.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataItem("TiersEdit").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataItem("TiersDelete").Controls(0), ImageButton).Visible = False
                    End If
                    DirectCast(cmdItem.FindControl("lnkAddTiers"), LinkButton).Style.Add("Cursor", "default")
                End If

                ' hide add new record button and show edit Treaties imagebutton.
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmdItem.FindControl("lnkAddTiers"), LinkButton).Text = "Edit  Tiers: "
                    ''  DataBinder.Eval(e.Item.DataItem, "OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS.NAME").ToString()
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                End If

                ' hide add new record button and show add Treaties imagebutton.
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddTiers"), LinkButton)
                    DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")

                End If
            End If
        End If

    End Sub

    Protected Sub rgPercentage_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPercentage.ItemCommand
        If e.CommandName = "RowClick" Then

        ElseIf e.CommandName = "InitInsert" Or e.CommandName = "Update" Then
            rgPercentage.MasterTableView.ClearSelectedItems()
            rgPercentage.ClientSettings.Selecting.AllowRowSelect = False
            rgPercentage.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgPercentage.ClientSettings.Selecting.AllowRowSelect = True
            rgPercentage.ClientSettings.EnablePostBackOnRowClick = True
        End If

        Dim cmdItem As GridCommandItem = DirectCast(rgPercentage.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgPercentage.AllowFilteringByColumn = True
            ClearFilterExpression(rgPercentage)
            rgPercentage.Rebind()
            TryCast(rgPercentage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPercentage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPercentage.AllowFilteringByColumn = False
            rgPercentage.Rebind()
            TryCast(rgPercentage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPercentage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPercentage)
        End If
    End Sub

    Protected Sub rgPercentage_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPercentage.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgPercentage.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then

                Dim cmdItem As GridCommandItem = DirectCast(rgPercentage.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                'hide edit and delete imagebutton while editing
                If rgPercentage.EditIndexes.Count > 0 Or rgTiers.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataItem("PercentageEdit").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataItem("PercentageDelete").Controls(0), ImageButton).Visible = False
                    End If
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                End If

                ' hide add new record button and show edit Treaties imagebutton.
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit  Percentage: "
                    ''  DataBinder.Eval(e.Item.DataItem, "OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS.NAME").ToString()
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkShowPerctFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkPerctClearFilter"), LinkButton).Visible = False
                End If

                ' hide add new record button and show add Treaties imagebutton.
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                    DirectCast(cmdItem.FindControl("lnkShowPerctFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkPerctClearFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")

                End If
            End If
        End If
    End Sub

    Protected Sub edsTreaties_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTreaties.Inserted
        If e.Exception Is Nothing Then
            hftryid.Value = TryCast(e.Entity, TreatiesModel.TREATIES).TRY_ID
        End If
    End Sub

    Protected Sub edsTreaties_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTreaties.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.TRY_ID=" & If(hftryid.Value = "", "0", hftryid.Value)
    End Sub


    Protected Sub edsTreatyFeeTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTreatyFeeTypes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.TRY_ID=" & If(rgTreaties.SelectedValue Is Nothing, "0", rgTreaties.SelectedValue)
    End Sub

    Protected Sub rgTieredFees_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTieredFees.PreRender
        If rgTieredFees.MasterTableView.Items.Count <> 0 And rgTiers.MasterTableView.IsItemInserted <> True Then
            If rgTieredFees.SelectedIndexes.Count = 0 Then
                rgTieredFees.SelectedIndexes.Add(0)
                rgTieredFees.MasterTableView.Items(0).Selected = True
                rgTieredFees.Items(0).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgTieredFees.AllowFilteringByColumn Then
            TryCast(rgTieredFees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTieredFees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTieredFees.AllowFilteringByColumn Then
            TryCast(rgTieredFees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTieredFees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTieredFees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgTieredFees.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddTierdFee"), LinkButton).Text = "Tiered Fees"
            TryCast(cmdItem.FindControl("lnkAddTierdFee"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddTierdFee"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgTiers_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTiers.PreRender
        If rgTiers.MasterTableView.Items.Count <> 0 And rgTiers.MasterTableView.IsItemInserted <> True Then
            If rgTiers.SelectedIndexes.Count = 0 Then
                rgTiers.SelectedIndexes.Add(0)
                rgTiers.MasterTableView.Items(0).Selected = True
                rgTiers.Items(0).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgTiers.AllowFilteringByColumn Then
            TryCast(rgTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTiers.AllowFilteringByColumn Then
            TryCast(rgTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddTiers"), LinkButton).Text = "Tiers"
            TryCast(cmdItem.FindControl("lnkAddTiers"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddTiers"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgPercentage_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPercentage.PreRender
        If rgPercentage.MasterTableView.Items.Count <> 0 And rgPercentage.MasterTableView.IsItemInserted <> True Then
            If rgPercentage.SelectedIndexes.Count = 0 Then
                rgPercentage.SelectedIndexes.Add(0)
                rgPercentage.MasterTableView.Items(0).Selected = True
            End If
        End If

        If rgPercentage.AllowFilteringByColumn Then
            TryCast(rgPercentage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowPerctFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPercentage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowPerctFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPercentage.AllowFilteringByColumn Then
            TryCast(rgPercentage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowPerctFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPercentage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowPerctFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPercentage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerctClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgPercentage.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Percentage"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    'Protected Sub edsTreatyDetails_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTreatyDetails.Selecting
    '    If e.DataSource.Where <> String.Empty Then
    '        e.DataSource.Where += " AND "
    '    End If
    '    e.DataSource.Where += "it.TRY_TIR_ID=" & If(rgTiers.SelectedValue Is Nothing, "0", rgTiers.SelectedValue)
    'End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroupNum(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim matchstr As String = ""
        Dim query As String = ""


        If context("matchStr") <> "" Then
            matchstr = context("matchStr").ToString.ToUpper.Replace("'", "''")
        End If

        If matchstr <> "" Then
            query = "Select" & _
                             " grp_id " & _
                             " ,grp_num " & _
                             " , name " & _
                    " FROM " & _
                             " groups " & _
                    " WHERE " & _
                            " grp_id IN " & _
                            "(" & _
                                    " SELECT " & _
                                            " grp_id " & _
                                     " FROM " & _
                                            " CARRIER_PREMIUM_PAYMENTS" & _
                              " ) " & _
                                " AND " & _
                              " ( " & _
                                  " UPPER(GRP_NUM) LIKE '%" & context("matchStr") & "%') "


            Dim conPty As New OracleConnection
            Dim cmdPty As New OracleCommand(query, conPty)
            Dim dataAdapter As New OracleDataAdapter(cmdPty)
            Dim dataTable As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of RadComboBoxItem)
                conPty.Open()
                dataAdapter.Fill(dataTable)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dataTable.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()

            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dataTable.Dispose()
                dataAdapter.Dispose()
                cmdPty.Dispose()
                conPty.Close()
            End Try
        End If
        Return comboData

    End Function


    Protected Sub edsTreatiesTiers_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTreatiesTiers.Inserting

    End Sub

    Private Sub edsTreaties_Selected(sender As Object, e As EntityDataSourceSelectedEventArgs) Handles edsTreaties.Selected

    End Sub
End Class
