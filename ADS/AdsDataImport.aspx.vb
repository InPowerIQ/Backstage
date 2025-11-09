'=====================================================================================
'' Purpose : To Download Student details 

''   Who                    When                What  
'' ----------            -----------           -------
''  Revathy.P             06-07-2015           Initial
''
''  Revathy.p             09-11-2015          Fixed The Enter key Problem
''
''  Revathy.p             09-14-2015          Made Changes for Tab index DatePicker issue.
''
''  Revathy.p             10-05-2015           Make Change of Show / Hide Filter For single grid.
''
''  Manimaran.M           10-09-2015          To add Upload Function    
''
''  Ramsekar.K            12-02-2015          In Date Field, Dont show time. Set required field validator message. Set Tooltip and Caption Changes.
''
''  Manimaran.M           07-Mar-2016         Revisit Page.Change upper case in Players,Injuries and Treatments Tab
''
''  Surendar.R            13-Sep-2016         To add style sheet 
'=====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Web.Services

Partial Class ADS_AdsDataImport
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim sdr As OracleDataReader
    Dim BatchKey, Sportcode, PosCode, Classify, Players, Injuries, Treatment As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsInterfaces.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSDataImportModel")
        edsSports.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSDataImportModel")
        edsPositions.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSDataImportModel")
        edsClassification.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSDataImportModel")
        edsPlayerInterface.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSDataImportModel")
        edsStudClass.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSDataImportModel")
        edsInjury.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSDataImportModel")
        edsTreatment.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSDataImportModel")
        edsPositionsDesc.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSDataImportModel")
        edsSportPositions.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSDataImportModel")

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGridgrp.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "GroupSelectedIndexChange"
        TryCast(ucGroupForGridgrp.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        AddHandler rcbGroup.SelectedIndexChanged, AddressOf rcbAddGroup_SelectedIndexChanged
        rcbGroup.AutoPostBack = True
        hfRowSelect.Value = ""
    End Sub

    Protected Sub btnGrpSelect_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnGrpSelect.Click
        Try
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            cmd.Connection = con
            cmd.CommandText = " SELECT " & _
                                          " g.grp_id " & _
                                       "  , g.grp_num  " & _
                                        ", g.name  " & _
                                        ", g.amd_office_key " & _
                              " FROM " & _
                                        " groups g " & _
                              " WHERE " & _
                                        "g.grp_id=" & hfGroupId.Value
            con.Open()
            sdr = cmd.ExecuteReader()
            sdr.Read()
            Dim rtbName As RadTextBox = DirectCast(rpbGroups.FindItemByValue("rpiGroups").FindControl("rtbName"), RadTextBox)
            Dim rcbGrpNum As RadComboBox = DirectCast(rpbGroups.Items(0).FindControl("ucGroupForGridGrp").FindControl("rcbGroup"), RadComboBox)

            rcbGrpNum.Text = sdr("grp_num").ToString
            rtbName.Text = sdr("name").ToString
            rgBatches.Rebind()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in getting Group")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rcbAddGroup_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        Dim rcbGroup As RadComboBox = TryCast(sender, RadComboBox)
        If sender.SelectedValue <> "" Then
            rgBatches.Rebind()
        Else
            rtbName.Text = ""
            hfGroupId.Value = ""
            rgBatches.Rebind()
            rgSports.Rebind()
            rgPositions.Rebind()
            rgClassification.Rebind()
            rgPlayers.Rebind()
            rgInjuries.Rebind()
            rgTreatments.Rebind()
        End If
    End Sub

    Protected Sub rgBatches_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBatches.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgBatches.EditIndexes.Count > 0 Or rgBatches.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linInsbtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBatch"), LinkButton)
                linInsbtn.Text = "Edit Batch : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                linInsbtn.OnClientClick = "return false"
                linInsbtn.Style.Add("cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkInsbtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBatch"), LinkButton)
                linkInsbtn.Text = "Add Batch"
                linkInsbtn.OnClientClick = "return false"
                linkInsbtn.Style.Add("cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBatches.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rdpHireDate As RadDatePicker = TryCast(edititem("ADS_BCH_DATE").FindControl("rdpHireDate"), RadDatePicker)
                rdpHireDate.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBatches.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rdpHireDate As RadDatePicker = TryCast(edititem("ADS_BCH_DATE").FindControl("rdpHireDate"), RadDatePicker)
                rdpHireDate.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub rgBatches_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBatches.PreRender
        If BatchKey = "" Then
            If rgBatches.MasterTableView.Items.Count <> 0 And rgBatches.SelectedIndexes.Count = 0 And rgBatches.EditIndexes.Count = 0 And Not rgBatches.MasterTableView.IsItemInserted Then
                rgBatches.SelectedIndexes.Add(0)
                rgBatches.MasterTableView.Items(0).Selected = True
                rgBatches.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
                rgSports.Rebind()
                rgClassification.Rebind()
                rgPlayers.Rebind()
                rgTreatments.Rebind()
                rgInjuries.Rebind()
                rgPositions.Rebind()
            End If
        Else
            If rgBatches.MasterTableView.FindItemByKeyValue("ADS_BCH_ID", Convert.ToInt32(BatchKey)) IsNot Nothing Then
                rgBatches.MasterTableView.FindItemByKeyValue("ADS_BCH_ID", Convert.ToInt32(BatchKey)).Selected = True
            End If
        End If

        If rgBatches.EditItems.Count <> 0 Then
            rgBatches.SelectedIndexes.Add(rgBatches.EditItems.Item(0).ItemIndex)
            rgBatches.MasterTableView.Items(rgBatches.EditItems.Item(0).ItemIndex).Selected = True
            rgSports.Rebind()
            rgClassification.Rebind()
            rgPlayers.Rebind()
            rgTreatments.Rebind()
            rgInjuries.Rebind()
            rgPositions.Rebind()
        End If

        If rgBatches.MasterTableView.IsItemInserted Then
            rgSports.Rebind()
            rgClassification.Rebind()
            rgPlayers.Rebind()
            rgTreatments.Rebind()
            rgInjuries.Rebind()
            rgPositions.Rebind()
        End If

        If rgBatches.Items.Count = 0 Then
            rgBatches.MasterTableView.ClearSelectedItems()
            rgSports.Rebind()
            rgPositions.Rebind()
            rgClassification.Rebind()
            rgPlayers.Rebind()
            rgInjuries.Rebind()
            rgTreatments.Rebind()
        End If
    End Sub

    Protected Sub rgBatches_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBatches.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "Yes"
            rgBatches.ClientSettings.Selecting.AllowRowSelect = False
            rgBatches.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgBatches.ClientSettings.Selecting.AllowRowSelect = True
            rgBatches.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "RowClick" Then
            BatchKey = ""
            rgSports.Rebind()
            rgClassification.Rebind()
            rgPlayers.Rebind()
            rgTreatments.Rebind()
            rgInjuries.Rebind()
            rgPositions.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                BatchKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADS_BCH_ID").ToString
            End If
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "RebindGrid" Or e.CommandName = "Delete" Then
            BatchKey = ""
        End If

        If e.CommandName = "RebindGrid" Then
            rgBatches.Rebind()
        End If

    End Sub

    Protected Sub rgSports_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSports.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgSports.EditIndexes.Count > 0 Or rgSports.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSportClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSportShowHideFilter"), LinkButton).Visible = False

                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddSports"), LinkButton)
                lnkinsBtn.Text = "Edit Sport : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSportShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSportClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddSports"), LinkButton)
                lnkinsBtn.Text = "Add Sport"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSports.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbSportCode As RadTextBox = TryCast(edititem("SPORT_CODE").FindControl("rtbSportCode"), RadTextBox)
                    rtbSportCode.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSports.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbAthTraType As RadComboBox = TryCast(edititem("STUDENT_SPORTS.DESCRIPTION").FindControl("rcbAthTraType"), RadComboBox)
                    rcbAthTraType.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgSports_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSports.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgSports.AllowFilteringByColumn = True
            ClearFilterExpression(rgSports)
            rgSports.Rebind()
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSports.AllowFilteringByColumn = False
            rgSports.Rebind()
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgSports)
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
            rgSports.ClientSettings.Selecting.AllowRowSelect = False
            rgSports.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgSports.ClientSettings.Selecting.AllowRowSelect = True
            rgSports.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "InitInsert" Then
            rgSports.AllowFilteringByColumn = False
            ClearFilterExpression(rgSports)
            rgSports.MasterTableView.ClearSelectedItems()
            rgPositions.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Sportcode = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SPORT_LOOK_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Sportcode = ""
        End If

        If e.CommandName = "RowClick" Then
            rgPositions.Rebind()
            Sportcode = ""
        End If

    End Sub

    Protected Sub rgSports_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSports.PreRender
        If Sportcode = "" Then
            If rgSports.MasterTableView.Items.Count <> 0 And rgSports.SelectedIndexes.Count = 0 And rgSports.EditIndexes.Count = 0 And Not rgSports.MasterTableView.IsItemInserted Then
                rgSports.SelectedIndexes.Add(0)
                rgSports.MasterTableView.Items(0).Selected = True
                rgSports.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgSports.MasterTableView.FindItemByKeyValue("SPORT_LOOK_ID", Convert.ToInt32(Sportcode)) IsNot Nothing Then
                rgSports.MasterTableView.FindItemByKeyValue("SPORT_LOOK_ID", Convert.ToInt32(Sportcode)).Selected = True
            End If
        End If

        If rgSports.EditIndexes.Count > 0 Then
            rgSports.EditItems(0).Selected = True
            rgSports.EditItems(0).FireCommandEvent("RowClick", "")
        End If

        If rgSports.Items.Count = 0 Then
            rgSports.MasterTableView.ClearSelectedItems()
            rgPositions.Rebind()
        End If

        If rgSports.AllowFilteringByColumn Then
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSports.AllowFilteringByColumn Then
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub rgPositions_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPositions.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgPositions.EditIndexes.Count > 0 Or rgPositions.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddPositions"), LinkButton)
                lnkinsBtn.Text = "Edit Positions : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkPositionsClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPositionsShowHideFilter"), LinkButton).Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPositionsClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPositionsShowHideFilter"), LinkButton).Visible = False

                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddPositions"), LinkButton)
                lnkinsBtn.Text = "Add Positions"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBatches.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbPosition As RadTextBox = TryCast(edititem("POSITION_CODE").FindControl("rtbPosition"), RadTextBox)
                rtbPosition.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub rgPositions_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPositions.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgPositions.AllowFilteringByColumn = True
            ClearFilterExpression(rgPositions)
            rgPositions.Rebind()
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPositionsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPositionsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPositions.AllowFilteringByColumn = False
            rgPositions.Rebind()
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPositionsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPositionsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPositions)
        End If
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
            rgPositions.ClientSettings.Selecting.AllowRowSelect = False
            rgPositions.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgPositions.ClientSettings.Selecting.AllowRowSelect = True
            rgPositions.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.Item.ItemIndex <> -1 Then
            hfSportId.Value = rgSports.MasterTableView.DataKeyValues(rgSports.SelectedItems(0).ItemIndex)("SPORT_ID")
        End If

        If e.Item.ItemIndex <> -1 Then
            hfSportCode.Value = rgSports.MasterTableView.DataKeyValues(rgSports.SelectedItems(0).ItemIndex)("SPORT_CODE")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PosCode = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SPORT_POS_LOOK_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PosCode = ""
        End If
    End Sub

    Protected Sub rgPositions_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPositions.PreRender
        If rgPositions.AllowFilteringByColumn Then
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPositionsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPositionsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPositions.AllowFilteringByColumn Then
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPositionsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPositionsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPositionsClearFilter"), LinkButton).Visible = False
        End If

        If PosCode = "" Then
            If rgPositions.MasterTableView.Items.Count <> 0 And rgPositions.SelectedIndexes.Count = 0 And rgPositions.EditIndexes.Count = 0 And Not rgPositions.MasterTableView.IsItemInserted Then
                rgPositions.SelectedIndexes.Add(0)
                rgPositions.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgPositions.MasterTableView.FindItemByKeyValue("SPORT_POS_LOOK_ID", Convert.ToInt32(PosCode)) IsNot Nothing Then
                rgPositions.MasterTableView.FindItemByKeyValue("SPORT_POS_LOOK_ID", Convert.ToInt32(PosCode)).Selected = True
            End If
        End If

    End Sub

    Protected Sub rgTreatments_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTreatments.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgTreatments.AllowFilteringByColumn = True
            ClearFilterExpression(rgTreatments)
            rgTreatments.Rebind()
            TryCast(rgTreatments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTreatmentsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTreatments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTreatmentsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTreatments.AllowFilteringByColumn = False
            rgTreatments.Rebind()
            TryCast(rgTreatments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTreatmentsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTreatments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTreatmentsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTreatments)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Treatment = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("TREAT_INT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Treatment = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
        End If

        If e.CommandName = "InitInsert" Then
            rgTreatments.AllowFilteringByColumn = False
            ClearFilterExpression(rgTreatments)
            rgTreatments.MasterTableView.ClearSelectedItems()
            rgTreatments.Rebind()
        End If
    End Sub

    Protected Sub rgTreatments_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTreatments.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgTreatments.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgTreatments.EditIndexes.Count > 0 Or rgTreatments.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTreatmentsClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTreatmentsShowHideFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddTreatment"), LinkButton)
                lnkinsBtn.Text = "Edit Treatment : " + DataBinder.Eval(e.Item.DataItem, "EPISODE_NUM").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTreatmentsClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTreatmentsShowHideFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddTreatment"), LinkButton)
                lnkinsBtn.Text = "Add Treatment"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTreatments.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbEpisodeNum As RadTextBox = TryCast(edititem("EPISODE_NUM").FindControl("rtbEpisodeNum"), RadTextBox)
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 10
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 11
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTreatments.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbEpisodeNum As RadTextBox = TryCast(edititem("EPISODE_NUM").FindControl("rtbEpisodeNum"), RadTextBox)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 10
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 11
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgTreatments_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTreatments.PreRender
        If rgTreatments.AllowFilteringByColumn Then
            TryCast(rgTreatments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTreatmentsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTreatments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTreatmentsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTreatments.AllowFilteringByColumn Then
            TryCast(rgTreatments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTreatmentsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTreatments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTreatmentsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTreatments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTreatmentsClearFilter"), LinkButton).Visible = False
        End If

        If Treatment = "" Then
            If rgTreatments.MasterTableView.Items.Count <> 0 And rgTreatments.SelectedIndexes.Count = 0 And rgTreatments.EditIndexes.Count = 0 And Not rgTreatments.MasterTableView.IsItemInserted Then
                rgTreatments.SelectedIndexes.Add(0)
                rgTreatments.MasterTableView.Items(0).Selected = True
            End If
        Else
            rgTreatments.AllowPaging = False
            rgTreatments.Rebind()
            If rgTreatments.MasterTableView.FindItemByKeyValue("TREAT_INT_ID", Convert.ToInt32(Treatment)) IsNot Nothing Then
                rgTreatments.MasterTableView.CurrentPageIndex = Convert.ToInt32(rgTreatments.MasterTableView.FindItemByKeyValue("TREAT_INT_ID", Convert.ToInt32(Treatment)).ItemIndex) \ rgTreatments.PageSize
                rgTreatments.AllowPaging = True
                rgTreatments.Rebind()
                rgTreatments.MasterTableView.FindItemByKeyValue("TREAT_INT_ID", Convert.ToInt32(Treatment)).Selected = True
                rgTreatments.MasterTableView.FindItemByKeyValue("TREAT_INT_ID", Convert.ToInt32(Treatment)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgTreatments.EditIndexes.Count = 1 Or rgTreatments.MasterTableView.IsItemInserted Then
            rgTreatments.ClientSettings.Selecting.AllowRowSelect = False
            rgTreatments.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgTreatments.ClientSettings.Selecting.AllowRowSelect = True
            rgTreatments.ClientSettings.EnablePostBackOnRowClick = False
        End If
    End Sub

    Protected Sub rgClassification_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgClassification.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgClassification.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgClassification.EditIndexes.Count > 0 Or rgClassification.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddClassify"), LinkButton)
                    lnkinsBtn.Text = "Edit Classification : " + DataBinder.Eval(e.Item.DataItem, "CLASS_CODE").ToString
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkClassifyShowHideFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkClassifyClearFilter"), LinkButton).Visible = False
                    lnkinsBtn.OnClientClick = "return false"
                    lnkinsBtn.Style.Add("Cursor", "default")
                End If
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClassifyShowHideFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddClassify"), LinkButton)
                lnkinsBtn.Text = "Add Classification"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgClassification.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbClassCode As RadTextBox = TryCast(edititem("CLASS_CODE").FindControl("rtbClassCode"), RadTextBox)
                rtbClassCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgClassification.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbAthClassType As RadComboBox = TryCast(edititem("STUDENT_CLASSIFICATIONS.DESCRIPTION").FindControl("rcbAthClassType"), RadComboBox)
                rcbAthClassType.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub rgClassification_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgClassification.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgClassification.AllowFilteringByColumn = True
            ClearFilterExpression(rgClassification)
            rgClassification.Rebind()
            TryCast(rgClassification.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClassifyShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgClassification.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClassifyShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgClassification.AllowFilteringByColumn = False
            rgClassification.Rebind()
            TryCast(rgClassification.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClassifyShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgClassification.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClassifyShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgClassification)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Classify = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLASS_LOOK_ID").ToString
            End If
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
            rgClassification.ClientSettings.Selecting.AllowRowSelect = False
            rgClassification.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgClassification.ClientSettings.Selecting.AllowRowSelect = True
            rgClassification.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Classify = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgClassification.AllowFilteringByColumn = False
            ClearFilterExpression(rgClassification)
            rgClassification.MasterTableView.ClearSelectedItems()
            rgClassification.Rebind()
        End If
    End Sub

    Protected Sub rgClassification_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgClassification.PreRender
        If rgClassification.AllowFilteringByColumn Then
            TryCast(rgClassification.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClassifyShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgClassification.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClassifyShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgClassification.AllowFilteringByColumn Then
            TryCast(rgClassification.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClassifyShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgClassification.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClassifyShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgClassification.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClassifyClearFilter"), LinkButton).Visible = False
        End If

        If Classify = "" Then
            If rgClassification.MasterTableView.Items.Count <> 0 And rgClassification.SelectedIndexes.Count = 0 And rgClassification.EditIndexes.Count = 0 And Not rgClassification.MasterTableView.IsItemInserted Then
                rgClassification.SelectedIndexes.Add(0)
                rgClassification.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgClassification.MasterTableView.FindItemByKeyValue("CLASS_LOOK_ID", Convert.ToInt32(Classify)) IsNot Nothing Then
                rgClassification.MasterTableView.FindItemByKeyValue("CLASS_LOOK_ID", Convert.ToInt32(Classify)).Selected = True
            End If
        End If

        If rgClassification.EditIndexes.Count = 1 Or rgClassification.MasterTableView.IsItemInserted Then
            rgClassification.ClientSettings.Selecting.AllowRowSelect = False
            rgClassification.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgClassification.ClientSettings.Selecting.AllowRowSelect = True
            rgClassification.ClientSettings.EnablePostBackOnRowClick = False
        End If

    End Sub

    Protected Sub rgPlayers_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPlayers.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPlayers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgPlayers.EditIndexes.Count > 0 Or rgPlayers.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddPlayers"), LinkButton)
                lnkinsBtn.Text = "Edit Player : " + DataBinder.Eval(e.Item.DataItem, "PLAYER_ID").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPlayersClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPlayersShowHideFilter"), LinkButton).Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPlayersClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPlayersShowHideFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddPlayers"), LinkButton)
                lnkinsBtn.Text = "Add Player"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPlayers.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbPlayerId As RadTextBox = TryCast(edititem("PLAYER_ID").FindControl("rtbPlayerId"), RadTextBox)
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 49
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 50
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPlayers.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbPlayerId As RadTextBox = TryCast(edititem("PLAYER_ID").FindControl("rtbPlayerId"), RadTextBox)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 49
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 50
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgPlayers_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlayers.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgPlayers.AllowFilteringByColumn = True
            ClearFilterExpression(rgPlayers)
            rgPlayers.Rebind()
            TryCast(rgPlayers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayersShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlayers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayersShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPlayers.AllowFilteringByColumn = False
            rgPlayers.Rebind()
            TryCast(rgPlayers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayersShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlayers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayersShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPlayers)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Players = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PLAY_INT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Players = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
            rgPlayers.ClientSettings.Selecting.AllowRowSelect = False
            rgPlayers.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgPlayers.ClientSettings.Selecting.AllowRowSelect = True
            rgPlayers.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "InitInsert" Then
            rgPlayers.AllowFilteringByColumn = False
            ClearFilterExpression(rgPlayers)
            rgPlayers.MasterTableView.ClearSelectedItems()
            rgPlayers.Rebind()
        End If
    End Sub

    Protected Sub rgPlayers_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlayers.PreRender
        If rgPlayers.AllowFilteringByColumn Then
            TryCast(rgPlayers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayersShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlayers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayersShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPlayers.AllowFilteringByColumn Then
            TryCast(rgPlayers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayersShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPlayers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayersShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlayers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayersClearFilter"), LinkButton).Visible = False
        End If

        If Players = "" Then
            If rgPlayers.MasterTableView.Items.Count <> 0 And rgPlayers.SelectedIndexes.Count = 0 And rgPlayers.EditIndexes.Count = 0 And Not rgPlayers.MasterTableView.IsItemInserted Then
                rgPlayers.SelectedIndexes.Add(0)
                rgPlayers.MasterTableView.Items(0).Selected = True
            End If
        Else
            rgPlayers.AllowPaging = False
            rgPlayers.Rebind()
            If rgPlayers.MasterTableView.FindItemByKeyValue("PLAY_INT_ID", Convert.ToInt32(Players)) IsNot Nothing Then
                rgPlayers.MasterTableView.CurrentPageIndex = Convert.ToInt32(rgPlayers.MasterTableView.FindItemByKeyValue("PLAY_INT_ID", Convert.ToInt32(Players)).ItemIndex) \ rgPlayers.PageSize
                rgPlayers.AllowPaging = True
                rgPlayers.Rebind()
                rgPlayers.MasterTableView.FindItemByKeyValue("PLAY_INT_ID", Convert.ToInt32(Players)).Selected = True
                rgPlayers.MasterTableView.FindItemByKeyValue("PLAY_INT_ID", Convert.ToInt32(Players)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgPlayers.EditIndexes.Count > 0 Then
            rgPlayers.EditItems(0).Selected = True
        End If

        If rgPlayers.EditIndexes.Count = 1 Or rgPlayers.MasterTableView.IsItemInserted Then
            rgPlayers.ClientSettings.Selecting.AllowRowSelect = False
            rgPlayers.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgPlayers.ClientSettings.Selecting.AllowRowSelect = True
            rgPlayers.ClientSettings.EnablePostBackOnRowClick = False
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each DataImportCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf DataImportCol Is GridTemplateColumn Then
                Dim DataImportClmn As GridTemplateColumn = TryCast(DataImportCol, GridTemplateColumn)
                DataImportClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgInjuries_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInjuries.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgInjuries.EditIndexes.Count > 0 Or rgInjuries.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkInjuriesClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkInjuriesShowHideFilter"), LinkButton).Visible = False

                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddInjuries"), LinkButton)
                lnkinsBtn.Text = "Edit Injury : " + DataBinder.Eval(e.Item.DataItem, "PLAYER_ID").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddInjuries"), LinkButton)
                lnkinsBtn.Text = "Add Injury"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgInjuries.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbInjuryPlayer As RadTextBox = TryCast(edititem("PLAYER_ID").FindControl("rtbInjuryPlayer"), RadTextBox)
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 27
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 28
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgInjuries.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbInjuryPlayer As RadTextBox = TryCast(edititem("PLAYER_ID").FindControl("rtbInjuryPlayer"), RadTextBox)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 27
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 28
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgInjuries_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInjuries.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgInjuries.AllowFilteringByColumn = True
            ClearFilterExpression(rgInjuries)
            rgInjuries.Rebind()
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuriesShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuriesShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgInjuries.AllowFilteringByColumn = False
            rgInjuries.Rebind()
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuriesShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuriesShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgInjuries)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Injuries = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INJ_INT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Injuries = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
            rgInjuries.ClientSettings.Selecting.AllowRowSelect = False
            rgInjuries.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgInjuries.ClientSettings.Selecting.AllowRowSelect = True
            rgInjuries.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "InitInsert" Then
            rgInjuries.AllowFilteringByColumn = False
            ClearFilterExpression(rgInjuries)
            rgInjuries.MasterTableView.ClearSelectedItems()
            rgInjuries.Rebind()
        End If
    End Sub

    Protected Sub rgInjuries_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInjuries.PreRender
        If rgInjuries.AllowFilteringByColumn Then
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuriesShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuriesShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgInjuries.AllowFilteringByColumn Then
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuriesShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuriesShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuriesClearFilter"), LinkButton).Visible = False
        End If

        If Injuries = "" Then
            If rgInjuries.MasterTableView.Items.Count <> 0 And rgInjuries.SelectedIndexes.Count = 0 And rgInjuries.EditIndexes.Count = 0 And Not rgInjuries.MasterTableView.IsItemInserted Then
                rgInjuries.SelectedIndexes.Add(0)
                rgInjuries.MasterTableView.Items(0).Selected = True
            End If
        Else
            rgInjuries.AllowPaging = False
            rgInjuries.Rebind()
            If rgInjuries.MasterTableView.FindItemByKeyValue("INJ_INT_ID", Convert.ToInt32(Injuries)) IsNot Nothing Then
                rgInjuries.MasterTableView.CurrentPageIndex = Convert.ToInt32(rgInjuries.MasterTableView.FindItemByKeyValue("INJ_INT_ID", Convert.ToInt32(Injuries)).ItemIndex) \ rgInjuries.PageSize
                rgInjuries.AllowPaging = True
                rgInjuries.Rebind()
                rgInjuries.MasterTableView.FindItemByKeyValue("INJ_INT_ID", Convert.ToInt32(Injuries)).Selected = True
                rgInjuries.MasterTableView.FindItemByKeyValue("INJ_INT_ID", Convert.ToInt32(Injuries)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgInjuries.EditIndexes.Count > 0 Then
            rgInjuries.EditItems(0).Selected = True
        End If

        If rgInjuries.EditIndexes.Count = 1 Or rgInjuries.MasterTableView.IsItemInserted Then
            rgInjuries.ClientSettings.Selecting.AllowRowSelect = False
            rgInjuries.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgInjuries.ClientSettings.Selecting.AllowRowSelect = True
            rgInjuries.ClientSettings.EnablePostBackOnRowClick = False
        End If
    End Sub

    Protected Sub rgBatches_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBatches.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBatches_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBatches.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBatches_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBatches.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSports_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSports.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSports_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSports.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSports_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSports.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPositions_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPositions.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPositions_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPositions.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPositions_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPositions.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgClassification_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgClassification.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgClassification_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgClassification.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgClassification_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgClassification.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlayers_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPlayers.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlayers_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPlayers.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlayers_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPlayers.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTreatments_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTreatments.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTreatments_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTreatments.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTreatments_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTreatments.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInjuries_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgInjuries.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInjuries_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgInjuries.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInjuries_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgInjuries.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsInterfaces_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInterfaces.Inserted, edsInterfaces.Updated
        If e.Exception Is Nothing Then
            BatchKey = DirectCast(e.Entity, ADSDataImport.ADS_INTERFACE_BATCHES).ADS_BCH_ID
        End If
    End Sub

    Protected Sub edsInterfaces_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsInterfaces.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)

        If rgBatches.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgBatches, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsSports_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSports.Inserted, edsSports.Updated
        If e.Exception Is Nothing Then
            Sportcode = DirectCast(e.Entity, ADSDataImport.SPORT_LOOKUP).SPORT_LOOK_ID
        End If
    End Sub

    Protected Sub edsSports_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSports.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.ADS_BCH_ID =" & If(rgBatches.SelectedValue Is Nothing, "0", rgBatches.SelectedValue)

        If rgSports.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgSports, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsPositions_Selected(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsPositions.Selected
        edsPositions.Where = ""
    End Sub

    Protected Sub edsPositions_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPositions.Inserted, edsPositions.Updated
        If e.Exception Is Nothing Then
            PosCode = DirectCast(e.Entity, ADSDataImport.POSITION_LOOKUP).SPORT_POS_LOOK_ID
        End If
    End Sub

    Protected Sub edsPositions_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPositions.Selecting

        If rgSports.SelectedValue IsNot Nothing Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If

            e.DataSource.Where += String.Format(" it.ADS_BCH_ID = {0} AND it.SPORT_CODE = '{1}'", If(rgBatches.SelectedValue Is Nothing, "0", rgBatches.SelectedValue), If(rgSports.MasterTableView.DataKeyValues(rgSports.SelectedItems(0).ItemIndex)("SPORT_CODE") Is Nothing, "0", rgSports.MasterTableView.DataKeyValues(rgSports.SelectedItems(0).ItemIndex)("SPORT_CODE")))
        Else
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += String.Format(" it.ADS_BCH_ID = {0} AND it.SPORT_CODE = '{1}'", If(rgBatches.SelectedValue Is Nothing, "0", rgBatches.SelectedValue), If(hfSportCode.Value = "", "0", hfSportCode.Value))

        End If

        If rgPositions.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgPositions, e.DataSource.Where).ToUpper
        End If

    End Sub

    Protected Sub edsClassification_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClassification.Inserted, edsClassification.Updated
        If e.Exception Is Nothing Then
            Classify = DirectCast(e.Entity, ADSDataImport.CLASSIFICATION_LOOKUP).CLASS_LOOK_ID
        End If
    End Sub

    Protected Sub edsClassification_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClassification.Selecting

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.ADS_BCH_ID =" & If(rgBatches.SelectedValue Is Nothing, "0", rgBatches.SelectedValue)

        If rgClassification.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgClassification, e.DataSource.Where).ToUpper
        End If
      
    End Sub

    Protected Sub edsTreatment_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTreatment.Inserting
        Dim l_Treatment = TryCast(e.Entity, ADSDataImport.TREATMENT_INTERFACE)
        If l_Treatment.TREATMENT IsNot Nothing Then
            l_Treatment.TREATMENT = l_Treatment.TREATMENT.Trim.ToUpper
        End If
        If l_Treatment.COMMENTS IsNot Nothing Then
            l_Treatment.COMMENTS = l_Treatment.COMMENTS.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsTreatment_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTreatment.Inserted, edsTreatment.Updated
        If e.Exception Is Nothing Then
            Treatment = DirectCast(e.Entity, ADSDataImport.TREATMENT_INTERFACE).TREAT_INT_ID
        End If
    End Sub

    Protected Sub edsTreatment_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTreatment.Updating
        Dim l_Treatment = TryCast(e.Entity, ADSDataImport.TREATMENT_INTERFACE)
        If l_Treatment.TREATMENT IsNot Nothing Then
            l_Treatment.TREATMENT = l_Treatment.TREATMENT.Trim.ToUpper
        End If
        If l_Treatment.COMMENTS IsNot Nothing Then
            l_Treatment.COMMENTS = l_Treatment.COMMENTS.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsTreatment_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTreatment.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.ADS_BCH_ID =" & If(rgBatches.SelectedValue Is Nothing, "0", rgBatches.SelectedValue)

        If rgTreatments.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgTreatments, e.DataSource.Where).ToUpper
        End If

    End Sub

    Protected Sub edsInjury_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsInjury.Inserting
        Dim l_Injury = TryCast(e.Entity, ADSDataImport.INJURY_INTERFACE)
        If l_Injury IsNot Nothing Then
            If l_Injury.EPISODE_NUM IsNot Nothing Then
                l_Injury.EPISODE_NUM = l_Injury.EPISODE_NUM.Trim.ToUpper
            End If
            If l_Injury.INJURY_TYPE IsNot Nothing Then
                l_Injury.INJURY_TYPE = l_Injury.INJURY_TYPE.Trim.ToUpper
            End If
            If l_Injury.BODY_PART IsNot Nothing Then
                l_Injury.BODY_PART = l_Injury.BODY_PART.Trim.ToUpper
            End If
            If l_Injury.EXTREMITY IsNot Nothing Then
                l_Injury.EXTREMITY = l_Injury.EXTREMITY.Trim.ToUpper
            End If
            If l_Injury.STRUCTURE_1 IsNot Nothing Then
                l_Injury.STRUCTURE_1 = l_Injury.STRUCTURE_1.Trim.ToUpper
            End If
            If l_Injury.STRUCTURE_2 IsNot Nothing Then
                l_Injury.STRUCTURE_2 = l_Injury.STRUCTURE_2.Trim.ToUpper
            End If
            If l_Injury.STRUCTURE_3 IsNot Nothing Then
                l_Injury.STRUCTURE_3 = l_Injury.STRUCTURE_3.Trim.ToUpper
            End If
            If l_Injury.STRUCTURE_4 IsNot Nothing Then
                l_Injury.STRUCTURE_4 = l_Injury.STRUCTURE_4.Trim.ToUpper
            End If
            If l_Injury.STRUCTURE_5 IsNot Nothing Then
                l_Injury.STRUCTURE_5 = l_Injury.STRUCTURE_5.Trim.ToUpper
            End If
            If l_Injury.SEVERITY IsNot Nothing Then
                l_Injury.SEVERITY = l_Injury.SEVERITY.Trim.ToUpper
            End If
            If l_Injury.INJURY_LOCATION IsNot Nothing Then
                l_Injury.INJURY_LOCATION = l_Injury.INJURY_LOCATION.Trim.ToUpper
            End If
            If l_Injury.SPORT_CODE IsNot Nothing Then
                l_Injury.SPORT_CODE = l_Injury.SPORT_CODE.Trim.ToUpper
            End If
            If l_Injury.POS_CODE IsNot Nothing Then
                l_Injury.POS_CODE = l_Injury.POS_CODE.Trim.ToUpper
            End If
            If l_Injury.SURGERY_FLAG IsNot Nothing Then
                l_Injury.SURGERY_FLAG = l_Injury.SURGERY_FLAG.Trim.ToUpper
            End If
            If l_Injury.STATUS IsNot Nothing Then
                l_Injury.STATUS = l_Injury.STATUS.Trim.ToUpper
            End If
        End If
    End Sub

    Protected Sub edsInjury_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInjury.Inserted, edsInjury.Updated
        If e.Exception Is Nothing Then
            Injuries = DirectCast(e.Entity, ADSDataImport.INJURY_INTERFACE).INJ_INT_ID
        End If
    End Sub

    Protected Sub edsInjury_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsInjury.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgInjuries.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgInjuries, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += " it.ADS_BCH_ID =" & If(rgBatches.SelectedValue Is Nothing, "0", rgBatches.SelectedValue)
    End Sub

    Protected Sub edsPositionsDesc_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPositionsDesc.Selecting

        If rgSports.SelectedValue IsNot Nothing Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += " it.SPORT_ID =" & If(rgSports.MasterTableView.DataKeyValues(rgSports.SelectedItems(0).ItemIndex)("SPORT_ID") Is Nothing, "0", rgSports.MasterTableView.DataKeyValues(rgSports.SelectedItems(0).ItemIndex)("SPORT_ID"))
        Else
            e.DataSource.Where += " it.SPORT_ID =" & If(hfSportId.Value = "", "0", hfSportId.Value)
        End If

    End Sub

    Protected Sub edsPlayerInterface_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPlayerInterface.Inserting
        Dim l_Player = TryCast(e.Entity, ADSDataImport.PLAYER_INTERFACE)
        If l_Player IsNot Nothing Then
            If l_Player.SPORT_CODE IsNot Nothing Then
                l_Player.SPORT_CODE = l_Player.SPORT_CODE.Trim.ToUpper
            End If
            If l_Player.POSITION_CODE IsNot Nothing Then
                l_Player.POSITION_CODE = l_Player.POSITION_CODE.Trim.ToUpper
            End If
            If l_Player.JERSEY_NUMBER IsNot Nothing Then
                l_Player.JERSEY_NUMBER = l_Player.JERSEY_NUMBER.Trim.ToUpper
            End If
            If l_Player.SSN IsNot Nothing Then
                l_Player.SSN = l_Player.SSN.Trim.ToUpper
            End If
            If l_Player.GENDER IsNot Nothing Then
                l_Player.GENDER = l_Player.GENDER.Trim.ToUpper
            End If
            If l_Player.ADDRESS IsNot Nothing Then
                l_Player.ADDRESS = l_Player.ADDRESS.Trim.ToUpper
            End If
            If l_Player.CITY IsNot Nothing Then
                l_Player.CITY = l_Player.CITY.Trim.ToUpper
            End If
            If l_Player.ZIP IsNot Nothing Then
                l_Player.ZIP = l_Player.ZIP.Trim.ToUpper
            End If
            If l_Player.STATE IsNot Nothing Then
                l_Player.STATE = l_Player.STATE.Trim.ToUpper
            End If
            If l_Player.COUNTRY IsNot Nothing Then
                l_Player.COUNTRY = l_Player.COUNTRY.Trim.ToUpper
            End If
            If l_Player.PHONE IsNot Nothing Then
                l_Player.PHONE = l_Player.PHONE.Trim.ToUpper
            End If
            If l_Player.EMAIL IsNot Nothing Then
                l_Player.EMAIL = l_Player.EMAIL.Trim.ToUpper
            End If
            If l_Player.CELL IsNot Nothing Then
                l_Player.CELL = l_Player.CELL.Trim.ToUpper
            End If
            If l_Player.STATUS_CODE IsNot Nothing Then
                l_Player.STATUS_CODE = l_Player.STATUS_CODE.Trim.ToUpper
            End If
            If l_Player.RED_SHIRT_YEAR IsNot Nothing Then
                l_Player.RED_SHIRT_YEAR = l_Player.RED_SHIRT_YEAR.Trim.ToUpper
            End If
            If l_Player.ENTRY_YEAR IsNot Nothing Then
                l_Player.ENTRY_YEAR = l_Player.ENTRY_YEAR.Trim.ToUpper
            End If
            If l_Player.ENTRY_CLASS IsNot Nothing Then
                l_Player.ENTRY_CLASS = l_Player.ENTRY_CLASS.Trim.ToUpper
            End If
            If l_Player.NOTES IsNot Nothing Then
                l_Player.NOTES = l_Player.NOTES.Trim.ToUpper
            End If
            If l_Player.PRI_EMERGENCY_CONTACT IsNot Nothing Then
                l_Player.PRI_EMERGENCY_CONTACT = l_Player.PRI_EMERGENCY_CONTACT.Trim.ToUpper
            End If
            If l_Player.PRI_CONTACT_RELATIONSHIP IsNot Nothing Then
                l_Player.PRI_CONTACT_RELATIONSHIP = l_Player.PRI_CONTACT_RELATIONSHIP.Trim.ToUpper
            End If
            If l_Player.PRI_CONTACT_WORK_PHONE IsNot Nothing Then
                l_Player.PRI_CONTACT_WORK_PHONE = l_Player.PRI_CONTACT_WORK_PHONE.Trim.ToUpper
            End If
            If l_Player.PRI_CONTACT_HOME_PHONE IsNot Nothing Then
                l_Player.PRI_CONTACT_HOME_PHONE = l_Player.PRI_CONTACT_HOME_PHONE.Trim.ToUpper
            End If
            If l_Player.PRI_CONTACT_CELL_PHONE IsNot Nothing Then
                l_Player.PRI_CONTACT_CELL_PHONE = l_Player.PRI_CONTACT_CELL_PHONE.Trim.ToUpper
            End If
            If l_Player.SEC_EMERGENCY_CONTACT IsNot Nothing Then
                l_Player.SEC_EMERGENCY_CONTACT = l_Player.SEC_EMERGENCY_CONTACT.Trim.ToUpper
            End If
            If l_Player.SEC_CONTACT_RELATIONSHIP IsNot Nothing Then
                l_Player.SEC_CONTACT_RELATIONSHIP = l_Player.SEC_CONTACT_RELATIONSHIP.Trim.ToUpper
            End If
            If l_Player.SEC_CONTACT_WORK_PHONE IsNot Nothing Then
                l_Player.SEC_CONTACT_WORK_PHONE = l_Player.SEC_CONTACT_WORK_PHONE.Trim.ToUpper
            End If
            If l_Player.SEC_CONTACT_HOME_PHONE IsNot Nothing Then
                l_Player.SEC_CONTACT_HOME_PHONE = l_Player.SEC_CONTACT_HOME_PHONE.Trim.ToUpper
            End If
            If l_Player.SEC_CONTACT_CELL_PHONE IsNot Nothing Then
                l_Player.SEC_CONTACT_CELL_PHONE = l_Player.SEC_CONTACT_CELL_PHONE.Trim.ToUpper
            End If
            If l_Player.PRI_INS_COMPANY_NAME IsNot Nothing Then
                l_Player.PRI_INS_COMPANY_NAME = l_Player.PRI_INS_COMPANY_NAME.Trim.ToUpper
            End If
            If l_Player.PRI_INS_POLICY_NUMBER IsNot Nothing Then
                l_Player.PRI_INS_POLICY_NUMBER = l_Player.PRI_INS_POLICY_NUMBER.Trim.ToUpper
            End If
            If l_Player.PRI_INS_GROUP_NUMBER IsNot Nothing Then
                l_Player.PRI_INS_GROUP_NUMBER = l_Player.PRI_INS_GROUP_NUMBER.Trim.ToUpper
            End If
            If l_Player.PRI_INS_EMPLOYER IsNot Nothing Then
                l_Player.PRI_INS_EMPLOYER = l_Player.PRI_INS_EMPLOYER.Trim.ToUpper
            End If
            If l_Player.SEC_INS_COMPANY_NAME IsNot Nothing Then
                l_Player.SEC_INS_COMPANY_NAME = l_Player.SEC_INS_COMPANY_NAME.Trim.ToUpper
            End If
            If l_Player.SEC_INS_POLICY_NUMBER IsNot Nothing Then
                l_Player.SEC_INS_POLICY_NUMBER = l_Player.SEC_INS_POLICY_NUMBER.Trim.ToUpper
            End If
            If l_Player.SEC_INS_GROUP_NUMBER IsNot Nothing Then
                l_Player.SEC_INS_GROUP_NUMBER = l_Player.SEC_INS_GROUP_NUMBER.Trim.ToUpper
            End If
            If l_Player.SEC_INS_EMPLOYER IsNot Nothing Then
                l_Player.SEC_INS_EMPLOYER = l_Player.SEC_INS_EMPLOYER.Trim.ToUpper
            End If
        End If
    End Sub

    Protected Sub edsPlayerInterface_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPlayerInterface.Inserted, edsPlayerInterface.Updated
        If e.Exception Is Nothing Then
            Players = DirectCast(e.Entity, ADSDataImport.PLAYER_INTERFACE).PLAY_INT_ID
        End If
    End Sub

    Protected Sub edsPlayerInterface_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPlayerInterface.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.ADS_BCH_ID =" & If(rgBatches.SelectedValue Is Nothing, "0", rgBatches.SelectedValue)

        If rgPlayers.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgPlayers, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        rgSports.MasterTableView.GetColumn("SPORT_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgSports.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgSports.MasterTableView.GetColumn("STUDENT_SPORTS.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgPositions.MasterTableView.GetColumn("POSITION_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPositions.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPositions.MasterTableView.GetColumn("SPORTS_POSITIONS.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgClassification.MasterTableView.GetColumn("CLASS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgClassification.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgClassification.MasterTableView.GetColumn("STUDENT_CLASSIFICATIONS.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgPlayers.MasterTableView.GetColumn("PLAYER_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("LAST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("BIRTH_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlayers.MasterTableView.GetColumn("SPORT_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("POSITION_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("JERSEY_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("SSN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("GENDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("HEIGHT_FEET").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlayers.MasterTableView.GetColumn("HEIGHT_INCHES").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlayers.MasterTableView.GetColumn("WEIGHT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlayers.MasterTableView.GetColumn("ADDRESS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("COUNTRY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("EMAIL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("CELL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("STATUS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("RED_SHIRT_YEAR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("ENTRY_YEAR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("ENTRY_CLASS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("NOTES").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("PRI_EMERGENCY_CONTACT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("PRI_CONTACT_HOME_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("PRI_CONTACT_RELATIONSHIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("PRI_CONTACT_WORK_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("SEC_EMERGENCY_CONTACT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("PRI_CONTACT_CELL_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("SEC_CONTACT_RELATIONSHIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("SEC_CONTACT_WORK_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("SEC_CONTACT_HOME_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("SEC_CONTACT_CELL_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("PRI_INS_COMPANY_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("PRI_INS_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlayers.MasterTableView.GetColumn("PRI_INS_POLICY_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("PRI_INS_EXPIRATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlayers.MasterTableView.GetColumn("PRI_INS_GROUP_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("PRI_INS_EMPLOYER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("PRI_INS_BIRTH_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlayers.MasterTableView.GetColumn("SEC_INS_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlayers.MasterTableView.GetColumn("SEC_INS_EXPIRATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlayers.MasterTableView.GetColumn("SEC_INS_COMPANY_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("SEC_INS_EMPLOYER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("SEC_INS_POLICY_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("SEC_INS_GROUP_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayers.MasterTableView.GetColumn("SEC_INS_BIRTH_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo

        rgTreatments.MasterTableView.GetColumn("EPISODE_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTreatments.MasterTableView.GetColumn("TREATMENT_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTreatments.MasterTableView.GetColumn("TREATMENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTreatments.MasterTableView.GetColumn("DURATION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTreatments.MasterTableView.GetColumn("COMMENTS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTreatments.MasterTableView.GetColumn("TREATED_BY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTreatments.MasterTableView.GetColumn("TRAINER_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTreatments.MasterTableView.GetColumn("UNITS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo

        rgInjuries.MasterTableView.GetColumn("PLAYER_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("EPISODE_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("DISCOVERY_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgInjuries.MasterTableView.GetColumn("INJURY_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("BODY_PART").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("EXTREMITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("STRUCTURE_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("STRUCTURE_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("STRUCTURE_3").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("STRUCTURE_4").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("STRUCTURE_5").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("SEVERITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("INJURY_LOCATION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("CLOSED_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgInjuries.MasterTableView.GetColumn("SPORT_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("POS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("ONSET_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgInjuries.MasterTableView.GetColumn("SURGERY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("INJURY_TIME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgInjuries.MasterTableView.GetColumn("TEAM_STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("LEAGUE_STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("INJ_SEQUENCE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgInjuries.MasterTableView.GetColumn("INJURY_OCCURENCE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("CHRONIC_INJURY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("DATE_SENT_TO_LEAGUE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgInjuries.MasterTableView.GetColumn("EQUIVALENCE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

    End Sub
    
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub edsPlayerInterface_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPlayerInterface.Updating
        Dim l_Player = TryCast(e.Entity, ADSDataImport.PLAYER_INTERFACE)
        If l_Player IsNot Nothing Then
            If l_Player.SPORT_CODE IsNot Nothing Then
                l_Player.SPORT_CODE = l_Player.SPORT_CODE.Trim.ToUpper
            End If
            If l_Player.POSITION_CODE IsNot Nothing Then
                l_Player.POSITION_CODE = l_Player.POSITION_CODE.Trim.ToUpper
            End If
            If l_Player.JERSEY_NUMBER IsNot Nothing Then
                l_Player.JERSEY_NUMBER = l_Player.JERSEY_NUMBER.Trim.ToUpper
            End If
            If l_Player.SSN IsNot Nothing Then
                l_Player.SSN = l_Player.SSN.Trim.ToUpper
            End If
            If l_Player.GENDER IsNot Nothing Then
                l_Player.GENDER = l_Player.GENDER.Trim.ToUpper
            End If
            If l_Player.ADDRESS IsNot Nothing Then
                l_Player.ADDRESS = l_Player.ADDRESS.Trim.ToUpper
            End If
            If l_Player.CITY IsNot Nothing Then
                l_Player.CITY = l_Player.CITY.Trim.ToUpper
            End If
            If l_Player.ZIP IsNot Nothing Then
                l_Player.ZIP = l_Player.ZIP.Trim.ToUpper
            End If
            If l_Player.STATE IsNot Nothing Then
                l_Player.STATE = l_Player.STATE.Trim.ToUpper
            End If
            If l_Player.COUNTRY IsNot Nothing Then
                l_Player.COUNTRY = l_Player.COUNTRY.Trim.ToUpper
            End If
            If l_Player.PHONE IsNot Nothing Then
                l_Player.PHONE = l_Player.PHONE.Trim.ToUpper
            End If
            If l_Player.EMAIL IsNot Nothing Then
                l_Player.EMAIL = l_Player.EMAIL.Trim.ToUpper
            End If
            If l_Player.CELL IsNot Nothing Then
                l_Player.CELL = l_Player.CELL.Trim.ToUpper
            End If
            If l_Player.STATUS_CODE IsNot Nothing Then
                l_Player.STATUS_CODE = l_Player.STATUS_CODE.Trim.ToUpper
            End If
            If l_Player.RED_SHIRT_YEAR IsNot Nothing Then
                l_Player.RED_SHIRT_YEAR = l_Player.RED_SHIRT_YEAR.Trim.ToUpper
            End If
            If l_Player.ENTRY_YEAR IsNot Nothing Then
                l_Player.ENTRY_YEAR = l_Player.ENTRY_YEAR.Trim.ToUpper
            End If
            If l_Player.ENTRY_CLASS IsNot Nothing Then
                l_Player.ENTRY_CLASS = l_Player.ENTRY_CLASS.Trim.ToUpper
            End If
            If l_Player.NOTES IsNot Nothing Then
                l_Player.NOTES = l_Player.NOTES.Trim.ToUpper
            End If
            If l_Player.PRI_EMERGENCY_CONTACT IsNot Nothing Then
                l_Player.PRI_EMERGENCY_CONTACT = l_Player.PRI_EMERGENCY_CONTACT.Trim.ToUpper
            End If
            If l_Player.PRI_CONTACT_RELATIONSHIP IsNot Nothing Then
                l_Player.PRI_CONTACT_RELATIONSHIP = l_Player.PRI_CONTACT_RELATIONSHIP.Trim.ToUpper
            End If
            If l_Player.PRI_CONTACT_WORK_PHONE IsNot Nothing Then
                l_Player.PRI_CONTACT_WORK_PHONE = l_Player.PRI_CONTACT_WORK_PHONE.Trim.ToUpper
            End If
            If l_Player.PRI_CONTACT_HOME_PHONE IsNot Nothing Then
                l_Player.PRI_CONTACT_HOME_PHONE = l_Player.PRI_CONTACT_HOME_PHONE.Trim.ToUpper
            End If
            If l_Player.PRI_CONTACT_CELL_PHONE IsNot Nothing Then
                l_Player.PRI_CONTACT_CELL_PHONE = l_Player.PRI_CONTACT_CELL_PHONE.Trim.ToUpper
            End If
            If l_Player.SEC_EMERGENCY_CONTACT IsNot Nothing Then
                l_Player.SEC_EMERGENCY_CONTACT = l_Player.SEC_EMERGENCY_CONTACT.Trim.ToUpper
            End If
            If l_Player.SEC_CONTACT_RELATIONSHIP IsNot Nothing Then
                l_Player.SEC_CONTACT_RELATIONSHIP = l_Player.SEC_CONTACT_RELATIONSHIP.Trim.ToUpper
            End If
            If l_Player.SEC_CONTACT_WORK_PHONE IsNot Nothing Then
                l_Player.SEC_CONTACT_WORK_PHONE = l_Player.SEC_CONTACT_WORK_PHONE.Trim.ToUpper
            End If
            If l_Player.SEC_CONTACT_HOME_PHONE IsNot Nothing Then
                l_Player.SEC_CONTACT_HOME_PHONE = l_Player.SEC_CONTACT_HOME_PHONE.Trim.ToUpper
            End If
            If l_Player.SEC_CONTACT_CELL_PHONE IsNot Nothing Then
                l_Player.SEC_CONTACT_CELL_PHONE = l_Player.SEC_CONTACT_CELL_PHONE.Trim.ToUpper
            End If
            If l_Player.PRI_INS_COMPANY_NAME IsNot Nothing Then
                l_Player.PRI_INS_COMPANY_NAME = l_Player.PRI_INS_COMPANY_NAME.Trim.ToUpper
            End If
            If l_Player.PRI_INS_POLICY_NUMBER IsNot Nothing Then
                l_Player.PRI_INS_POLICY_NUMBER = l_Player.PRI_INS_POLICY_NUMBER.Trim.ToUpper
            End If
            If l_Player.PRI_INS_GROUP_NUMBER IsNot Nothing Then
                l_Player.PRI_INS_GROUP_NUMBER = l_Player.PRI_INS_GROUP_NUMBER.Trim.ToUpper
            End If
            If l_Player.PRI_INS_EMPLOYER IsNot Nothing Then
                l_Player.PRI_INS_EMPLOYER = l_Player.PRI_INS_EMPLOYER.Trim.ToUpper
            End If
            If l_Player.SEC_INS_COMPANY_NAME IsNot Nothing Then
                l_Player.SEC_INS_COMPANY_NAME = l_Player.SEC_INS_COMPANY_NAME.Trim.ToUpper
            End If
            If l_Player.SEC_INS_POLICY_NUMBER IsNot Nothing Then
                l_Player.SEC_INS_POLICY_NUMBER = l_Player.SEC_INS_POLICY_NUMBER.Trim.ToUpper
            End If
            If l_Player.SEC_INS_GROUP_NUMBER IsNot Nothing Then
                l_Player.SEC_INS_GROUP_NUMBER = l_Player.SEC_INS_GROUP_NUMBER.Trim.ToUpper
            End If
            If l_Player.SEC_INS_EMPLOYER IsNot Nothing Then
                l_Player.SEC_INS_EMPLOYER = l_Player.SEC_INS_EMPLOYER.Trim.ToUpper
            End If
        End If
    End Sub

    Protected Sub edsInjury_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsInjury.Updating
        Dim l_Injury = TryCast(e.Entity, ADSDataImport.INJURY_INTERFACE)
        If l_Injury IsNot Nothing Then
            If l_Injury.EPISODE_NUM IsNot Nothing Then
                l_Injury.EPISODE_NUM = l_Injury.EPISODE_NUM.Trim.ToUpper
            End If
            If l_Injury.INJURY_TYPE IsNot Nothing Then
                l_Injury.INJURY_TYPE = l_Injury.INJURY_TYPE.Trim.ToUpper
            End If
            If l_Injury.BODY_PART IsNot Nothing Then
                l_Injury.BODY_PART = l_Injury.BODY_PART.Trim.ToUpper
            End If
            If l_Injury.EXTREMITY IsNot Nothing Then
                l_Injury.EXTREMITY = l_Injury.EXTREMITY.Trim.ToUpper
            End If
            If l_Injury.STRUCTURE_1 IsNot Nothing Then
                l_Injury.STRUCTURE_1 = l_Injury.STRUCTURE_1.Trim.ToUpper
            End If
            If l_Injury.STRUCTURE_2 IsNot Nothing Then
                l_Injury.STRUCTURE_2 = l_Injury.STRUCTURE_2.Trim.ToUpper
            End If
            If l_Injury.STRUCTURE_3 IsNot Nothing Then
                l_Injury.STRUCTURE_3 = l_Injury.STRUCTURE_3.Trim.ToUpper
            End If
            If l_Injury.STRUCTURE_4 IsNot Nothing Then
                l_Injury.STRUCTURE_4 = l_Injury.STRUCTURE_4.Trim.ToUpper
            End If
            If l_Injury.STRUCTURE_5 IsNot Nothing Then
                l_Injury.STRUCTURE_5 = l_Injury.STRUCTURE_5.Trim.ToUpper
            End If
            If l_Injury.SEVERITY IsNot Nothing Then
                l_Injury.SEVERITY = l_Injury.SEVERITY.Trim.ToUpper
            End If
            If l_Injury.INJURY_LOCATION IsNot Nothing Then
                l_Injury.INJURY_LOCATION = l_Injury.INJURY_LOCATION.Trim.ToUpper
            End If
            If l_Injury.SPORT_CODE IsNot Nothing Then
                l_Injury.SPORT_CODE = l_Injury.SPORT_CODE.Trim.ToUpper
            End If
            If l_Injury.POS_CODE IsNot Nothing Then
                l_Injury.POS_CODE = l_Injury.POS_CODE.Trim.ToUpper
            End If
            If l_Injury.SURGERY_FLAG IsNot Nothing Then
                l_Injury.SURGERY_FLAG = l_Injury.SURGERY_FLAG.Trim.ToUpper
            End If
            If l_Injury.STATUS IsNot Nothing Then
                l_Injury.STATUS = l_Injury.STATUS.Trim.ToUpper
            End If
        End If
    End Sub
End Class
