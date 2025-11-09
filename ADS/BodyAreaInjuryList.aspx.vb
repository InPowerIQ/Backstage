
'================================================================================================================================
' Purpose : To set up Body Area, Body Part, Injuries and Injury Site in system level  

' Who             When           What
''--------        -------        -------
''Jeyashree       30-Apr-15      Intial
''
''Jeyashree       20-Aug-15      Added exclude_eval_flag in injuries and injury sites
''
''Manimaran.M     09-10-2015     To add Upload Function   
''
''Revathy         10-Oct-15      Added a validation to Disable Injury,Icd Codes.
''
''Karthik         02-Nov-15      Done changes for case sensitivity in entity grid filter, commanditemtemplate alignment.
''
''Revathy         12-Nov-15      Done Changes on InjurySite Tab Validation.
''
''Revathy         17-Nov-15      Made Changes For Sorting.
''
''Manimaran       02-Feb-16      Change align from left to right for Req.Char column
''
''R.MANOHARAN     24-Aug-16      To restrict max 1 character in following columns in rgInjuries, rgInjurySite
''                                  LATERALITY_RIGHT, LATERALITY_LEFT, BILATERAL, LATERALITY_UNSPECIFIED, ENC_INITIAL_DEF, ENC_SUBSEQUENT_DEF  
''
''Surendar.R      13-Sep-16      To add style sheet 
''
''Malathy         24-Nov-2016    Change the restriction of edit for injury and injury site grids
''
''R.MANOHARAN     16-DEV-2016    Remove the restriction of change description for injury and injury site
''
''================================================================================================================================
' Grid used
' rgBodyArea            - EntityDataSource - edsBodyArea
' rgBodyPart            - EntityDataSource - edsBodyPart
' rgInjuries            - EntityDataSource - edsInjuries
' rgInjurySite          - EntityDataSource - edsInjurySite
' rgInjEncounter        - EntityDataSource - edsInjEncStatus
' rgInjSiteEncStatus    - EntityDataSource - edsInjSiteEncStatus
'
' Combo Box
' rcbAddEncounterStatus - EntityDataSource - edsAddEncounterStatus
'
''
''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class ADS_BodyAreaInjuryList
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim BAkey, BPKey, InjKey, InjSiteKey As String
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim drBodyInjury, drBodyInjurySite As OracleDataReader
    ' Dim l_InjuryCount, l_InjurySiteCount As Integer
    Dim l_InjuryQuery, l_InjurySiteQuery, Inj_Enc_Statuskey, Inj_Site_Enc_Statuskey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        edsBodyArea.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSBodyArea")
        edsBodyPart.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSBodyArea")
        edsInjuries.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSBodyArea")
        edsInjurySite.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSBodyArea")
        edsAddEncounterStatus.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSBodyArea")
        edsInjEncStatus.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSBodyArea")
        edsInjSiteEncStatus.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSBodyArea")
        hfSaveChanges.Value = ""


        If Request("Context") = "View" Then
            rgBodyArea.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            rgBodyArea.MasterTableView.GetColumn("DeleteColumn").Visible = False
            rgBodyPart.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            rgBodyPart.MasterTableView.GetColumn("DeleteColumn").Visible = False
            rgInjuries.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            rgInjuries.MasterTableView.GetColumn("DeleteColumn").Visible = False
            rgInjurySite.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            rgInjurySite.MasterTableView.GetColumn("DeleteColumn").Visible = False
            rgInjEncounter.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            rgInjEncounter.MasterTableView.GetColumn("DeleteColumn").Visible = False
            rgInjSiteEncStatus.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            rgInjSiteEncStatus.MasterTableView.GetColumn("DeleteColumn").Visible = False
            rgInjEncounter.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
            rgInjSiteEncStatus.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
        End If

        rwInjEncounter.VisibleOnPageLoad = False
        rwInjSiteEnc.VisibleOnPageLoad = False
    End Sub

    Protected Sub rgBodyArea_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBodyArea.ItemCommand
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbAreaDisplayFlag As CheckBox = DirectCast(e.Item.FindControl("cbAreaDisplayFlag"), CheckBox)
            Dim cbAreaReportingFlag As CheckBox = DirectCast(e.Item.FindControl("cbAreaReportingFlag"), CheckBox)

            edsBodyArea.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbAreaDisplayFlag.Checked, "Y", "N")
            edsBodyArea.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbAreaDisplayFlag.Checked, "Y", "N")

            edsBodyArea.InsertParameters("REPORT_TO_DATALYS_FLAG").DefaultValue = IIf(cbAreaReportingFlag.Checked, "Y", "N")
            edsBodyArea.UpdateParameters("REPORT_TO_DATALYS_FLAG").DefaultValue = IIf(cbAreaReportingFlag.Checked, "Y", "N")
        ElseIf e.CommandName = "ShowFilter" Then
            rgBodyArea.AllowFilteringByColumn = True
            ClearFilterExpression(rgBodyArea)
            rgBodyArea.Rebind()
            TryCast(rgBodyArea.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBodyArea.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgBodyArea.AllowFilteringByColumn = False
            rgBodyArea.Rebind()
            TryCast(rgBodyArea.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBodyArea.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        End If

        If e.CommandName = "RowClick" Then
            BPKey = ""
            rgBodyPart.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgBodyArea.AllowFilteringByColumn = False
            ClearFilterExpression(rgBodyArea)
            rgBodyArea.MasterTableView.ClearSelectedItems()
            rgBodyPart.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "Area"
            rgBodyArea.ClientSettings.Selecting.AllowRowSelect = False
            rgBodyArea.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgBodyArea.ClientSettings.Selecting.AllowRowSelect = True
            rgBodyArea.ClientSettings.EnablePostBackOnRowClick = True
        End If
        If e.CommandName = "RebindGrid" Then
            rgBodyArea.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                BAkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("BODY_AREA_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            BAkey = ""
        End If
    End Sub

    Protected Sub rgBodyArea_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBodyArea.ItemDataBound
        If e.Item.ItemType = GridItemType.CommandItem Then
            If hfAreaLnk.Value = "Yes" Then
                DirectCast(e.Item.FindControl("lnkAreaFilter"), LinkButton).Text = "Show Filter"
            ElseIf hfAreaLnk.Value = "No" Then
                DirectCast(e.Item.FindControl("lnkAreaFilter"), LinkButton).Text = "Hide Filter"
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgBodyArea.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then

                Dim cmdItem As GridCommandItem = DirectCast(rgBodyArea.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                'hide edit and delete imagebutton while editing
                If rgBodyArea.EditIndexes.Count > 0 Or rgBodyArea.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataItem("DeleteColumn").Controls(0), ImageButton).Visible = False
                    End If
                End If

                ' hide add new record button and show edit Alt keys imagebutton.
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                    lnkAddBtn.Text = "Edit Body Area: " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                    lnkAddBtn.OnClientClick = "return false"
                    lnkAddBtn.Style.Add("Cursor", "default")
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                    lnkShowHideFilter.Visible = False
                    Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                    lnkClearFilter.Visible = False
                End If

                ' hide add new record button and show add Alt Keys imagebutton.
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                    lnkAddBtn.OnClientClick = "return false"
                    lnkAddBtn.Style.Add("Cursor", "default")
                    DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                End If
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBodyArea.MasterTableView.IsItemInserted Then
            Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim cbAreaDisplayFlag As CheckBox = TryCast(edititem("DISPLAY_FLAG").FindControl("cbAreaDisplayFlag"), CheckBox)
            cbAreaDisplayFlag.Focus()
            TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
            TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
            TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBodyArea.MasterTableView.IsItemInserted Then
            Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim cbAreaDisplayFlag As CheckBox = TryCast(edititem("DISPLAY_FLAG").FindControl("cbAreaDisplayFlag"), CheckBox)
            cbAreaDisplayFlag.Focus()
            TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
            TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
            TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If Request("Context") = "View" Then
            If TypeOf e.Item Is GridCommandItem Then
                BindViewPage(rgBodyArea, "Body Area")
            End If
        End If
    End Sub

    Protected Sub rgBodyArea_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBodyArea.PreRender
        If rgBodyArea.AllowFilteringByColumn Then
            TryCast(rgBodyArea.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBodyArea.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgBodyArea.AllowFilteringByColumn Then
            TryCast(rgBodyArea.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgBodyArea.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBodyArea.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If BAkey = "" Then
            If rgBodyArea.Items.Count > 0 And rgBodyArea.EditIndexes.Count = 0 And Not rgBodyArea.MasterTableView.IsItemInserted And rgBodyArea.SelectedIndexes.Count = 0 Then
                rgBodyArea.Items(0).Selected = True
                rgBodyArea.SelectedIndexes.Add(0)
                rgBodyArea.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgBodyArea.MasterTableView.FindItemByKeyValue("BODY_AREA_ID", Convert.ToInt32(BAkey)) IsNot Nothing Then
                rgBodyArea.MasterTableView.FindItemByKeyValue("BODY_AREA_ID", Convert.ToInt32(BAkey)).Selected = True
            End If
        End If

        If rgBodyArea.EditIndexes.Count > 0 Then
            rgBodyArea.EditItems(0).Selected = True
            rgBodyArea.EditItems(0).FireCommandEvent("RowClick", "")
        End If

        If rgBodyArea.Items.Count = 0 Then
            rgBodyArea.MasterTableView.ClearSelectedItems()
            rgBodyPart.Rebind()
        End If
    End Sub

    Protected Sub rgBodyPart_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBodyPart.ItemCommand
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbAreaDisplayFlag As CheckBox = DirectCast(e.Item.FindControl("cbAreaDisplayFlag"), CheckBox)
            Dim cbAreaReportingFlag As CheckBox = DirectCast(e.Item.FindControl("cbAreaReportingFlag"), CheckBox)

            edsBodyPart.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbAreaDisplayFlag.Checked, "Y", "N")
            edsBodyPart.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbAreaDisplayFlag.Checked, "Y", "N")

            edsBodyPart.InsertParameters("REPORT_TO_DATALYS_FLAG").DefaultValue = IIf(cbAreaReportingFlag.Checked, "Y", "N")
            edsBodyPart.UpdateParameters("REPORT_TO_DATALYS_FLAG").DefaultValue = IIf(cbAreaReportingFlag.Checked, "Y", "N")
        ElseIf e.CommandName = "ShowFilter" Then
            rgBodyPart.AllowFilteringByColumn = True
            ClearFilterExpression(rgBodyPart)
            rgBodyPart.Rebind()
            TryCast(rgBodyPart.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBodyPart.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgBodyPart.AllowFilteringByColumn = False
            rgBodyPart.Rebind()
            TryCast(rgBodyPart.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBodyPart.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        End If

        If e.CommandName = "RowClick" Then
            InjKey = ""
            rgInjuries.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgBodyPart.AllowFilteringByColumn = False
            ClearFilterExpression(rgBodyPart)
            rgBodyPart.MasterTableView.ClearSelectedItems()
            rgInjuries.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "Part"
            rgBodyPart.ClientSettings.Selecting.AllowRowSelect = False
            rgBodyPart.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgBodyPart.ClientSettings.Selecting.AllowRowSelect = True
            rgBodyPart.ClientSettings.EnablePostBackOnRowClick = True
        End If
        If e.CommandName = "RebindGrid" Then
            rgBodyPart.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                BPKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("BODY_PART_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            BPKey = ""
        End If

    End Sub

    Protected Sub rgBodyPart_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBodyPart.ItemDataBound
        If e.Item.ItemType = GridItemType.CommandItem Then
            If hfPartLnk.Value = "Yes" Then
                DirectCast(e.Item.FindControl("lnkPartFilter"), LinkButton).Text = "Show Filter"
            ElseIf hfPartLnk.Value = "No" Then
                DirectCast(e.Item.FindControl("lnkPartFilter"), LinkButton).Text = "Hide Filter"
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgBodyPart.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then

                Dim cmdItem As GridCommandItem = DirectCast(rgBodyPart.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                'hide edit and delete imagebutton while editing
                If rgBodyPart.EditIndexes.Count > 0 Or rgBodyPart.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataItem("DeleteColumn").Controls(0), ImageButton).Visible = False
                    End If
                End If

                ' hide add new record button and show edit Alt keys imagebutton.
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                    lnkAddBtn.Text = "Edit Body Part: " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                    lnkAddBtn.OnClientClick = "return false"
                    lnkAddBtn.Style.Add("Cursor", "default")
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                    lnkShowHideFilter.Visible = False
                    Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                    lnkClearFilter.Visible = False
                End If

                ' hide add new record button and show add Alt Keys imagebutton.
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                    lnkAddBtn.OnClientClick = "return false"
                    lnkAddBtn.Style.Add("Cursor", "default")
                    DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                End If
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBodyPart.MasterTableView.IsItemInserted Then
            Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim cbAreaDisplayFlag As CheckBox = TryCast(edititem("DISPLAY_FLAG").FindControl("cbAreaDisplayFlag"), CheckBox)
            cbAreaDisplayFlag.Focus()
            TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
            TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
            TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBodyPart.MasterTableView.IsItemInserted Then
            Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim cbAreaDisplayFlag As CheckBox = TryCast(edititem("DISPLAY_FLAG").FindControl("cbAreaDisplayFlag"), CheckBox)
            cbAreaDisplayFlag.Focus()
            TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
            TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
            TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If Request("Context") = "View" Then
            If TypeOf e.Item Is GridCommandItem Then
                BindViewPage(rgBodyPart, "Body Part")
            End If
        End If
    End Sub

    Protected Sub rgBodyPart_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBodyPart.PreRender
        If rgBodyPart.AllowFilteringByColumn Then
            TryCast(rgBodyPart.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBodyPart.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgBodyPart.AllowFilteringByColumn Then
            TryCast(rgBodyPart.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgBodyPart.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBodyPart.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If BPKey = "" Then
            If rgBodyPart.Items.Count > 0 And rgBodyPart.EditIndexes.Count = 0 And Not rgBodyPart.MasterTableView.IsItemInserted And rgBodyPart.SelectedIndexes.Count = 0 Then
                rgBodyPart.Items(0).Selected = True
                rgBodyPart.SelectedIndexes.Add(0)
                rgBodyPart.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgBodyPart.MasterTableView.FindItemByKeyValue("BODY_PART_ID", Convert.ToInt32(BPKey)) IsNot Nothing Then
                rgBodyPart.MasterTableView.FindItemByKeyValue("BODY_PART_ID", Convert.ToInt32(BPKey)).Selected = True
            End If
        End If

        If rgBodyPart.EditIndexes.Count > 0 Then
            rgBodyPart.EditItems(0).Selected = True
            rgBodyPart.EditItems(0).FireCommandEvent("RowClick", "")
        End If

        If rgBodyPart.Items.Count = 0 Then
            rgBodyPart.MasterTableView.ClearSelectedItems()
            rgInjuries.Rebind()
        End If
    End Sub

    Protected Sub rgInjuries_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInjuries.ItemCommand
        '' Commented by malathy on 11-24-2016 - To allow edit these feilds


        'Dim rtbEInjICDCode As RadTextBox = DirectCast(e.Item.FindControl("rtbEInjICDCode"), RadTextBox)
        'Dim rtbEInjury As RadTextBox = DirectCast(e.Item.FindControl("rtbEInjury"), RadTextBox)                ' Commented by Mano on 16-Dec-2016
        'Dim rtbInjBase10Code As RadTextBox = DirectCast(e.Item.FindControl("rtbInjBase10Code"), RadTextBox)
        'Dim rtbEInjLatRight As RadTextBox = DirectCast(e.Item.FindControl("rtbEInjLatRight"), RadTextBox)
        'Dim rtbEInjLatLeft As RadTextBox = DirectCast(e.Item.FindControl("rtbEInjLatLeft"), RadTextBox)
        'Dim rtbEInjBilateral As RadTextBox = DirectCast(e.Item.FindControl("rtbEInjBilateral"), RadTextBox)
        'Dim rtbEInjLatUnspec As RadTextBox = DirectCast(e.Item.FindControl("rtbEInjLatUnspec"), RadTextBox)
        'Dim rtbEInjEncInitial As RadTextBox = DirectCast(e.Item.FindControl("rtbEInjEncInitial"), RadTextBox)
        'Dim rtbEInjEncSubDef As RadTextBox = DirectCast(e.Item.FindControl("rtbEInjEncSubDef"), RadTextBox)
        'Dim rntbEInjICD10ReqChar As RadNumericTextBox = DirectCast(e.Item.FindControl("rtbEInjICD10ReqChar"), RadNumericTextBox)

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbInjDisplayFlag As CheckBox = DirectCast(e.Item.FindControl("cbInjDisplayFlag"), CheckBox)
            Dim cbInjBillableFlag As CheckBox = DirectCast(e.Item.FindControl("cbInjBillableFlag"), CheckBox)
            Dim cbInjDatalysFlag As CheckBox = DirectCast(e.Item.FindControl("cbInjDatalysFlag"), CheckBox)
            Dim cbInjGathConcFlag As CheckBox = DirectCast(e.Item.FindControl("cbInjGathConcFlag"), CheckBox)
            Dim cbInjExEvalFlag As CheckBox = DirectCast(e.Item.FindControl("cbInjExEvalFlag"), CheckBox)


            edsInjuries.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbInjDisplayFlag.Checked, "Y", "N")
            edsInjuries.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbInjDisplayFlag.Checked, "Y", "N")

            edsInjuries.InsertParameters("REPORT_TO_DATALYS_FLAG").DefaultValue = IIf(cbInjDatalysFlag.Checked, "Y", "N")
            edsInjuries.UpdateParameters("REPORT_TO_DATALYS_FLAG").DefaultValue = IIf(cbInjBillableFlag.Checked, "Y", "N")

            edsInjuries.InsertParameters("BILLABLE_FLAG").DefaultValue = IIf(cbInjBillableFlag.Checked, "Y", "N")
            edsInjuries.UpdateParameters("BILLABLE_FLAG").DefaultValue = IIf(cbInjBillableFlag.Checked, "Y", "N")

            edsInjuries.InsertParameters("GATHER_CONCUSSION_INFO_FLAG").DefaultValue = IIf(cbInjGathConcFlag.Checked, "Y", "N")
            edsInjuries.UpdateParameters("GATHER_CONCUSSION_INFO_FLAG").DefaultValue = IIf(cbInjGathConcFlag.Checked, "Y", "N")

            ' Added by Jeyashree on 20-Aug-2015
            edsInjuries.InsertParameters("EXCLUDE_EVAL_FLAG").DefaultValue = IIf(cbInjExEvalFlag.Checked, "Y", "N")
            edsInjuries.UpdateParameters("EXCLUDE_EVAL_FLAG").DefaultValue = IIf(cbInjExEvalFlag.Checked, "Y", "N")
        ElseIf e.CommandName = "ShowFilter" Then
            rgInjuries.AllowFilteringByColumn = True
            ClearFilterExpression(rgInjuries)
            rgInjuries.Rebind()
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgInjuries.AllowFilteringByColumn = False
            rgInjuries.Rebind()
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        End If

        If e.CommandName = "RowClick" Then
            InjSiteKey = ""
            rgInjurySite.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "Injury"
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
            rgInjurySite.Rebind()
        End If

        If e.CommandName = "RebindGrid" Then
            rgInjuries.Rebind()
        End If

        If e.CommandName = "ViewEncounter" Then
            rwInjEncounter.Title = "ICD-10 7th Character for Injury - " + e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DESCRIPTION").ToString
            rwInjEncounter.Visible = True
            rwInjEncounter.VisibleOnPageLoad = True
            hfInjId.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INJ_ID").ToString
            rgInjEncounter.Rebind()
        Else
            rwInjEncounter.Visible = False
            rwInjEncounter.VisibleOnPageLoad = False
        End If
        rwInjSiteEnc.Visible = False
        rwInjSiteEnc.VisibleOnPageLoad = False

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                InjKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INJ_ID").ToString

                ' Commented by Mano on 16-Dec-2016

                'Try
                '    con.Open()

                '    l_InjuryQuery = " SELECT " & _
                '                                          "count(*)  count" & _
                '                              " FROM " & _
                '                                        " injury_details id " & _
                '                              " WHERE " & _
                '                                        "id.INJ_ID =" & e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INJ_ID").ToString

                '    cmd = con.CreateCommand
                '    cmd.CommandText = l_InjuryQuery
                '    drBodyInjury = cmd.ExecuteReader

                '    If drBodyInjury.HasRows Then
                '        drBodyInjury.Read()
                '        l_InjuryCount = drBodyInjury("count").ToString
                '        drBodyInjury.Close()
                '    End If

                '    drBodyInjury.Dispose()
                'Catch ex As Exception
                '    RadAjaxManager.GetCurrent(Me.Page).Alert("Problem getting Injury details count. Please contact Administrator.")
                'Finally
                '    cmd.Dispose()
                '    con.Close()
                'End Try

                'If l_InjuryCount <> 0 Then
                'If Not rtbEInjICDCode Is Nothing Then
                '    If rtbEInjICDCode.Text <> "" Then
                '        rtbEInjICDCode.Enabled = False
                '    End If
                'End If

                'If Not rtbEInjury Is Nothing Then
                '    If rtbEInjury.Text <> "" Then
                '        rtbEInjury.Enabled = False
                '    End If
                'End If

                'If Not rtbEInjLatRight Is Nothing Then
                '    If rtbEInjLatRight.Text <> "" Then
                '        rtbEInjLatRight.Enabled = False
                '    End If
                'End If

                'If Not rtbInjBase10Code Is Nothing Then
                '    If rtbInjBase10Code.Text <> "" Then
                '        rtbInjBase10Code.Enabled = False
                '    End If
                'End If


                'If Not rntbEInjICD10ReqChar Is Nothing Then
                '    If rntbEInjICD10ReqChar.Text <> "" Then
                '        rntbEInjICD10ReqChar.Enabled = False
                '    End If
                'End If

                'If Not rtbEInjEncSubDef Is Nothing Then
                '    If rtbEInjEncSubDef.Text <> "" Then
                '        rtbEInjEncSubDef.Enabled = False
                '    End If
                'End If

                'If Not rtbEInjEncInitial Is Nothing Then
                '    If rtbEInjEncInitial.Text <> "" Then
                '        rtbEInjEncInitial.Enabled = False
                '    End If
                'End If

                'If Not rtbEInjLatUnspec Is Nothing Then
                '    If rtbEInjLatUnspec.Text <> "" Then
                '        rtbEInjLatUnspec.Enabled = False
                '    End If
                'End If

                'If Not rtbEInjLatLeft Is Nothing Then
                '    If rtbEInjLatLeft.Text <> "" Then
                '        rtbEInjLatLeft.Enabled = False
                '    End If
                'End If

                'If Not rtbEInjBilateral Is Nothing Then
                '    If rtbEInjBilateral.Text <> "" Then
                '        rtbEInjBilateral.Enabled = False
                '    End If
                'End If

                'End If
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            InjKey = ""
        End If
    End Sub

    Protected Sub rgInjuries_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInjuries.ItemDataBound
        If e.Item.ItemType = GridItemType.CommandItem Then
            If hfInjuriesLnk.Value = "Yes" Then
                DirectCast(e.Item.FindControl("lnkInjFilter"), LinkButton).Text = "Show Filter"
            ElseIf hfInjuriesLnk.Value = "No" Then
                DirectCast(e.Item.FindControl("lnkInjFilter"), LinkButton).Text = "Hide Filter"
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then

                Dim cmdItem As GridCommandItem = DirectCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                'hide edit and delete imagebutton while editing
                If rgInjuries.EditIndexes.Count > 0 Or rgInjuries.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataItem("DeleteColumn").Controls(0), ImageButton).Visible = False
                    End If
                End If

                ' hide add new record button and show edit Alt keys imagebutton.
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                    lnkAddBtn.Text = "Edit Injury: " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                    lnkAddBtn.OnClientClick = "return false"
                    lnkAddBtn.Style.Add("Cursor", "default")
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                    lnkShowHideFilter.Visible = False
                    Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                    lnkClearFilter.Visible = False
                End If

                ' hide add new record button and show add Alt Keys imagebutton.
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                    lnkAddBtn.OnClientClick = "return false"
                    lnkAddBtn.Style.Add("Cursor", "default")
                    DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                End If
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgInjuries.MasterTableView.IsItemInserted Then
            Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim cbInjDisplayFlag As CheckBox = TryCast(edititem("DISPLAY_FLAG").FindControl("cbInjDisplayFlag"), CheckBox)
            cbInjDisplayFlag.Focus()
            TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 19
            TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 20
            TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgInjuries.MasterTableView.IsItemInserted Then
            Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim cbInjDisplayFlag As CheckBox = TryCast(edititem("DISPLAY_FLAG").FindControl("cbInjDisplayFlag"), CheckBox)
            cbInjDisplayFlag.Focus()
            TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 19
            TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 20
            TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If Request("Context") = "View" Then
            If TypeOf e.Item Is GridCommandItem Then
                BindViewPage(rgInjuries, "Injury")
            End If
        End If
    End Sub

    Protected Sub rgInjuries_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInjuries.PreRender
        If rgInjuries.AllowFilteringByColumn Then
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgInjuries.AllowFilteringByColumn Then
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInjuries.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
        If InjKey = "" Then
            If rgInjuries.Items.Count > 0 And rgInjuries.EditIndexes.Count = 0 And Not rgInjuries.MasterTableView.IsItemInserted And rgInjuries.SelectedIndexes.Count = 0 Then
                rgInjuries.Items(0).Selected = True
                rgInjuries.SelectedIndexes.Add(0)
                rgInjuries.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgInjuries.MasterTableView.FindItemByKeyValue("INJ_ID", Convert.ToInt32(InjKey)) IsNot Nothing Then
                rgInjuries.MasterTableView.FindItemByKeyValue("INJ_ID", Convert.ToInt32(InjKey)).Selected = True
            End If
        End If

        If rgInjuries.EditIndexes.Count > 0 Then
            rgInjuries.EditItems(0).Selected = True
            rgInjuries.EditItems(0).FireCommandEvent("RowClick", "")
        End If

        If rgInjuries.Items.Count = 0 Then
            rgInjuries.MasterTableView.ClearSelectedItems()
            rgInjurySite.Rebind()
        End If
    End Sub
    Protected Sub lnkEncounter_OnClick(ByVal sender As Object, ByVal args As Object)
        Dim lnkEncounter As LinkButton = TryCast(sender, LinkButton)
        Dim dataItem As GridDataItem = TryCast(lnkEncounter.NamingContainer, GridDataItem)
        dataItem.Selected = True
        rgInjurySite.Rebind()
    End Sub
    Protected Sub lnkInjSiteEncounter_OnClick(ByVal sender As Object, ByVal args As Object)
        Dim lnkInjSiteEncounter As LinkButton = TryCast(sender, LinkButton)
        Dim dataItem As GridDataItem = TryCast(lnkInjSiteEncounter.NamingContainer, GridDataItem)
        dataItem.Selected = True
    End Sub

    Protected Sub rgInjurySite_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInjurySite.ItemCommand
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbInjDisplayFlag As CheckBox = DirectCast(e.Item.FindControl("cbInjDisplayFlag"), CheckBox)
            Dim cbInjBillableFlag As CheckBox = DirectCast(e.Item.FindControl("cbInjBillableFlag"), CheckBox)
            Dim cbInjDatalysFlag As CheckBox = DirectCast(e.Item.FindControl("cbInjDatalysFlag"), CheckBox)
            Dim cbInjGathConcFlag As CheckBox = DirectCast(e.Item.FindControl("cbInjGathConcFlag"), CheckBox)
            Dim cbInjExEvalFlag As CheckBox = DirectCast(e.Item.FindControl("cbInjExEvalFlag"), CheckBox)

            edsInjurySite.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbInjDisplayFlag.Checked, "Y", "N")
            edsInjurySite.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbInjDisplayFlag.Checked, "Y", "N")

            edsInjurySite.InsertParameters("REPORT_TO_DATALYS_FLAG").DefaultValue = IIf(cbInjDatalysFlag.Checked, "Y", "N")
            edsInjurySite.UpdateParameters("REPORT_TO_DATALYS_FLAG").DefaultValue = IIf(cbInjDatalysFlag.Checked, "Y", "N")

            edsInjurySite.InsertParameters("BILLABLE_FLAG").DefaultValue = IIf(cbInjBillableFlag.Checked, "Y", "N")
            edsInjurySite.UpdateParameters("BILLABLE_FLAG").DefaultValue = IIf(cbInjBillableFlag.Checked, "Y", "N")

            edsInjurySite.InsertParameters("GATHER_CONCUSSION_INFO_FLAG").DefaultValue = IIf(cbInjBillableFlag.Checked, "Y", "N")
            edsInjurySite.UpdateParameters("GATHER_CONCUSSION_INFO_FLAG").DefaultValue = IIf(cbInjGathConcFlag.Checked, "Y", "N")

            ' Added by Jeyashree on 20-Aug-2015
            edsInjurySite.InsertParameters("EXCLUDE_EVAL_FLAG").DefaultValue = IIf(cbInjExEvalFlag.Checked, "Y", "N")
            edsInjurySite.UpdateParameters("EXCLUDE_EVAL_FLAG").DefaultValue = IIf(cbInjExEvalFlag.Checked, "Y", "N")
        ElseIf e.CommandName = "ShowFilter" Then
            rgInjurySite.AllowFilteringByColumn = True
            ClearFilterExpression(rgInjurySite)
            rgInjurySite.Rebind()
            TryCast(rgInjurySite.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInjurySite.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgInjurySite.AllowFilteringByColumn = False
            rgInjurySite.Rebind()
            TryCast(rgInjurySite.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInjurySite.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChanges.Value = "Site"
        End If

        If e.CommandName = "InitInsert" Then
            rgInjurySite.AllowFilteringByColumn = False
            ClearFilterExpression(rgInjurySite)
        End If

        If e.CommandName = "RebindGrid" Then
            rgInjurySite.Rebind()
        End If

        If e.CommandName = "ViewEncounter" Then
            rwInjSiteEnc.Title = "ICD-10 7th Character for Injury Site - " + e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DESCRIPTION").ToString
            rwInjSiteEnc.Visible = True
            rwInjSiteEnc.VisibleOnPageLoad = True
            hfInjsiteID.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INJ_SITE_ID").ToString
            rgInjSiteEncStatus.Rebind()
        Else
            rwInjSiteEnc.Visible = False
            rwInjSiteEnc.VisibleOnPageLoad = False
        End If
        rwInjEncounter.Visible = False
        rwInjEncounter.VisibleOnPageLoad = False

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                InjSiteKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INJ_SITE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "Delete" Then
            InjSiteKey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgInjurySite.ClientSettings.Selecting.AllowRowSelect = False
            rgInjurySite.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgInjurySite.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgInjurySite_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInjurySite.ItemDataBound
        'Dim rtbEInjICDCode As RadTextBox = DirectCast(e.Item.FindControl("rtbEInjICDCode"), RadTextBox)
        'Dim rtbEInjury As RadTextBox = DirectCast(e.Item.FindControl("rtbEInjury"), RadTextBox)      '' Commented by Mano on 16-Dec-2016
        'Dim rtbInjBase10Code As RadTextBox = DirectCast(e.Item.FindControl("rtbInjBase10Code"), RadTextBox)
        'Dim rtbEInjLatRight As RadTextBox = DirectCast(e.Item.FindControl("rtbEInjLatRight"), RadTextBox)
        'Dim rtbEInjLatLeft As RadTextBox = DirectCast(e.Item.FindControl("rtbEInjLatLeft"), RadTextBox)
        'Dim rtbEInjBilateral As RadTextBox = DirectCast(e.Item.FindControl("rtbEInjBilateral"), RadTextBox)
        'Dim rtbEInjLatUnspec As RadTextBox = DirectCast(e.Item.FindControl("rtbEInjLatUnspec"), RadTextBox)
        'Dim rtbEInjEncInitial As RadTextBox = DirectCast(e.Item.FindControl("rtbEInjEncInitial"), RadTextBox)
        'Dim rtbEInjEncSubDef As RadTextBox = DirectCast(e.Item.FindControl("rtbEInjEncSubDef"), RadTextBox)
        'Dim rntbEInjICD10ReqChar As RadNumericTextBox = DirectCast(e.Item.FindControl("rntbEInjICD10ReqChar"), RadNumericTextBox)
        If e.Item.ItemType = GridItemType.CommandItem Then
            If hfInjSiteLnk.Value = "Yes" Then
                DirectCast(e.Item.FindControl("lnkInjSiteFilter"), LinkButton).Text = "Show Filter"
            ElseIf hfInjSiteLnk.Value = "No" Then
                DirectCast(e.Item.FindControl("lnkInjSiteFilter"), LinkButton).Text = "Hide Filter"
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgInjurySite.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then

                Dim cmdItem As GridCommandItem = DirectCast(rgInjurySite.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                'hide edit and delete imagebutton while editing
                If rgInjurySite.EditIndexes.Count > 0 Or rgInjurySite.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataItem("DeleteColumn").Controls(0), ImageButton).Visible = False
                    End If
                End If

                ' hide add new record button and show edit Alt keys imagebutton.
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                    lnkAddBtn.Text = "Edit Injury Site: " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                    lnkAddBtn.OnClientClick = "return false"
                    lnkAddBtn.Style.Add("Cursor", "default")
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                    lnkShowHideFilter.Visible = False
                    Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                    lnkClearFilter.Visible = False
                End If

                ' hide add new record button and show add Alt Keys imagebutton.
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                    lnkAddBtn.OnClientClick = "return false"
                    lnkAddBtn.Style.Add("Cursor", "default")
                    DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                End If
            End If
        End If

        If rgInjurySite.MasterTableView.Items.Count <> 0 And rgInjurySite.MasterTableView.IsItemInserted <> True Then
            If rgInjurySite.SelectedIndexes.Count = 0 And rgInjurySite.EditIndexes.Count = 0 Then
                rgInjurySite.SelectedIndexes.Add(0)
                rgInjurySite.MasterTableView.Items(0).Selected = True
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgInjurySite.MasterTableView.IsItemInserted Then
            Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim cbInjDisplayFlag As CheckBox = TryCast(edititem("DISPLAY_FLAG").FindControl("cbInjDisplayFlag"), CheckBox)
            cbInjDisplayFlag.Focus()
            TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 19
            TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 20
            TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgInjurySite.MasterTableView.IsItemInserted Then
            Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim cbInjDisplayFlag As CheckBox = TryCast(edititem("DISPLAY_FLAG").FindControl("cbInjDisplayFlag"), CheckBox)
            cbInjDisplayFlag.Focus()
            TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 19
            TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 20
            TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        ' Commented by Mano on 16-Dec-2016

        'If TypeOf e.Item Is GridEditableItem Then
        '    If e.Item.IsInEditMode Then
        '        If e.Item.ItemIndex <> -1 Then
        'Try
        '    con.Open()

        '    l_InjurySiteQuery = " SELECT " & _
        '                                          "count(*)  count" & _
        '                              " FROM " & _
        '                                        " injury_details id " & _
        '                              " WHERE " & _
        '                                        "id.INJ_SITE_ID =" & e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INJ_SITE_ID").ToString

        '    cmd = con.CreateCommand
        '    cmd.CommandText = l_InjurySiteQuery
        '    drBodyInjurySite = cmd.ExecuteReader

        '    If drBodyInjurySite.HasRows Then
        '        drBodyInjurySite.Read()
        '        l_InjurySiteCount = drBodyInjurySite("count").ToString
        '        drBodyInjurySite.Close()
        '    End If

        '    drBodyInjurySite.Dispose()
        'Catch ex As Exception
        '    RadAjaxManager.GetCurrent(Me.Page).Alert("Problem getting Injury details count. Please contact Administrator.")
        'Finally
        '    cmd.Dispose()
        '    con.Close()
        'End Try

        'If l_InjurySiteCount <> "0" Then

        'If Not rtbEInjICDCode Is Nothing Then
        '    If rtbEInjICDCode.Text <> "" Then
        '        rtbEInjICDCode.Enabled = False
        '    End If
        'End If

        'If Not rtbEInjury Is Nothing Then
        '    If rtbEInjury.Text <> "" Then
        '        rtbEInjury.Enabled = False
        '    End If
        'End If

        'If Not rtbInjBase10Code Is Nothing Then
        '    If rtbInjBase10Code.Text <> "" Then
        '        rtbInjBase10Code.Enabled = False
        '    End If
        'End If

        'If Not rtbEInjLatRight Is Nothing Then
        '    If rtbEInjLatRight.Text <> "" Then
        '        rtbEInjLatRight.Enabled = False
        '    End If
        'End If

        'If Not rtbEInjLatLeft Is Nothing Then
        '    If rtbEInjLatLeft.Text <> "" Then
        '        rtbEInjLatLeft.Enabled = False
        '    End If
        'End If

        'If Not rtbEInjLatLeft Is Nothing Then
        '    If rtbEInjLatLeft.Text <> "" Then
        '        rtbEInjLatLeft.Enabled = False
        '    End If
        'End If

        'If Not rtbEInjBilateral Is Nothing Then
        '    If rtbEInjBilateral.Text <> "" Then
        '        rtbEInjBilateral.Enabled = False
        '    End If
        'End If

        'If Not rtbEInjLatUnspec Is Nothing Then
        '    If rtbEInjLatUnspec.Text <> "" Then
        '        rtbEInjLatUnspec.Enabled = False
        '    End If
        'End If


        'If Not rtbEInjEncInitial Is Nothing Then
        '    If rtbEInjEncInitial.Text <> "" Then
        '        rtbEInjEncInitial.Enabled = False
        '    End If
        'End If


        'If Not rtbEInjEncSubDef Is Nothing Then
        '    If rtbEInjEncSubDef.Text <> "" Then
        '        rtbEInjEncSubDef.Enabled = False
        '    End If
        'End If

        'If Not rntbEInjICD10ReqChar Is Nothing Then
        '    If rntbEInjICD10ReqChar.Text <> "" Then
        '        rntbEInjICD10ReqChar.Enabled = False
        '    End If
        'End If

        'End If
        '        End If
        '    End If
        'End If

        If Request("Context") = "View" Then
            If TypeOf e.Item Is GridCommandItem Then
                BindViewPage(rgInjurySite, "Injury Site")
            End If
        End If
    End Sub

    Protected Sub rgInjurySite_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInjurySite.PreRender
        If rgInjurySite.AllowFilteringByColumn Then
            TryCast(rgInjurySite.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInjurySite.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgInjurySite.AllowFilteringByColumn Then
            TryCast(rgInjurySite.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgInjurySite.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInjurySite.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If InjSiteKey <> "" Then
            If rgInjurySite.MasterTableView.FindItemByKeyValue("INJ_SITE_ID", Convert.ToInt32(InjSiteKey)) IsNot Nothing Then
                rgInjurySite.MasterTableView.FindItemByKeyValue("INJ_SITE_ID", Convert.ToInt32(InjSiteKey)).Selected = True
            End If
        End If

    End Sub

    Protected Sub rgBodyArea_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBodyArea.ItemDeleted, rgBodyPart.ItemDeleted, rgInjuries.ItemDeleted, rgInjurySite.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBodyArea_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBodyArea.ItemInserted, rgBodyPart.ItemInserted, rgInjuries.ItemInserted, rgInjurySite.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBodyArea_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBodyArea.ItemUpdated, rgBodyPart.ItemUpdated, rgInjuries.ItemUpdated, rgInjurySite.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsBodyArea_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBodyArea.Selecting
        If rgBodyArea.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgBodyArea, e.DataSource.Where).ToUpper
        End If

        If Not cbShowAll.Checked Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it.DISPLAY_FLAG = 'Y'"
        End If
    End Sub

    Protected Sub edsBodyPart_Selected(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsBodyPart.Selected
        edsBodyPart.Where = ""
    End Sub

    Protected Sub edsBodyPart_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBodyPart.Selecting
        If rgBodyPart.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgBodyPart, e.DataSource.Where).ToUpper
        End If

        If Not Page.IsPostBack Then
            If rgBodyArea.SelectedValue IsNot Nothing Then
                If e.DataSource.Where <> String.Empty Then
                    e.DataSource.Where += " AND "
                End If

                If Not cbShowAll.Checked Then
                    e.DataSource.Where += String.Format(" it.BODY_AREA_ID = {0} AND it.DISPLAY_FLAG = 'Y'", If(rgBodyArea.SelectedValue Is Nothing, "0", rgBodyArea.SelectedValue))
                Else
                    e.DataSource.Where += String.Format(" it.BODY_AREA_ID = {0}", If(rgBodyArea.SelectedValue Is Nothing, "0", rgBodyArea.SelectedValue))
                End If
            Else
                e.DataSource.Where = "it.BODY_AREA_ID = 0"
            End If
        Else
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            If Not cbShowAll.Checked Then
                e.DataSource.Where += String.Format(" it.BODY_AREA_ID = {0} AND it.DISPLAY_FLAG = 'Y'", If(rgBodyArea.SelectedValue Is Nothing, "0", rgBodyArea.SelectedValue))
            Else
                e.DataSource.Where += String.Format(" it.BODY_AREA_ID = {0}", If(rgBodyArea.SelectedValue Is Nothing, "0", rgBodyArea.SelectedValue))
            End If
        End If
    End Sub

    Protected Sub edsInjuries_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsInjuries.Inserting
        Dim l_Injury = TryCast(e.Entity, ADSBodyAreas.INJURIES)
        If l_Injury IsNot Nothing Then
            If l_Injury.BASE_ICD10_CODE IsNot Nothing Then
                l_Injury.BASE_ICD10_CODE = l_Injury.BASE_ICD10_CODE.Trim.ToUpper
            End If
            If l_Injury.LATERALITY_RIGHT IsNot Nothing Then
                l_Injury.LATERALITY_RIGHT = l_Injury.LATERALITY_RIGHT.Trim.ToUpper
            End If
            If l_Injury.LATERALITY_LEFT IsNot Nothing Then
                l_Injury.LATERALITY_LEFT = l_Injury.LATERALITY_LEFT.Trim.ToUpper
            End If
            If l_Injury.BILATERAL IsNot Nothing Then
                l_Injury.BILATERAL = l_Injury.BILATERAL.Trim.ToUpper
            End If
            If l_Injury.LATERALITY_UNSPECIFIED IsNot Nothing Then
                l_Injury.LATERALITY_UNSPECIFIED = l_Injury.LATERALITY_UNSPECIFIED.Trim.ToUpper
            End If
            If l_Injury.ENC_INITIAL_DEF IsNot Nothing Then
                l_Injury.ENC_INITIAL_DEF = l_Injury.ENC_INITIAL_DEF.Trim.ToUpper
            End If
            If l_Injury.ENC_SUBSEQUENT_DEF IsNot Nothing Then
                l_Injury.ENC_SUBSEQUENT_DEF = l_Injury.ENC_SUBSEQUENT_DEF.Trim.ToUpper
            End If
            If l_Injury.DATALYS_CODE IsNot Nothing Then
                l_Injury.DATALYS_CODE = l_Injury.DATALYS_CODE.Trim.ToUpper
            End If
            If l_Injury.DATALYS_COMPLETION_CODE IsNot Nothing Then
                l_Injury.DATALYS_COMPLETION_CODE = l_Injury.DATALYS_COMPLETION_CODE.Trim.ToUpper
            End If
            If l_Injury.DATALYS_BODY_STRUCTURE_CODE IsNot Nothing Then
                l_Injury.DATALYS_BODY_STRUCTURE_CODE = l_Injury.DATALYS_BODY_STRUCTURE_CODE.Trim.ToUpper
            End If
        End If
    End Sub

    Protected Sub edsInjuries_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsInjuries.Updating
        Dim l_Injury = TryCast(e.Entity, ADSBodyAreas.INJURIES)
        If l_Injury IsNot Nothing Then
            If l_Injury.BASE_ICD10_CODE IsNot Nothing Then
                l_Injury.BASE_ICD10_CODE = l_Injury.BASE_ICD10_CODE.Trim.ToUpper
            End If
            If l_Injury.LATERALITY_RIGHT IsNot Nothing Then
                l_Injury.LATERALITY_RIGHT = l_Injury.LATERALITY_RIGHT.Trim.ToUpper
            End If
            If l_Injury.LATERALITY_LEFT IsNot Nothing Then
                l_Injury.LATERALITY_LEFT = l_Injury.LATERALITY_LEFT.Trim.ToUpper
            End If
            If l_Injury.BILATERAL IsNot Nothing Then
                l_Injury.BILATERAL = l_Injury.BILATERAL.Trim.ToUpper
            End If
            If l_Injury.LATERALITY_UNSPECIFIED IsNot Nothing Then
                l_Injury.LATERALITY_UNSPECIFIED = l_Injury.LATERALITY_UNSPECIFIED.Trim.ToUpper
            End If
            If l_Injury.ENC_INITIAL_DEF IsNot Nothing Then
                l_Injury.ENC_INITIAL_DEF = l_Injury.ENC_INITIAL_DEF.Trim.ToUpper
            End If
            If l_Injury.ENC_SUBSEQUENT_DEF IsNot Nothing Then
                l_Injury.ENC_SUBSEQUENT_DEF = l_Injury.ENC_SUBSEQUENT_DEF.Trim.ToUpper
            End If
            If l_Injury.DATALYS_CODE IsNot Nothing Then
                l_Injury.DATALYS_CODE = l_Injury.DATALYS_CODE.Trim.ToUpper
            End If
            If l_Injury.DATALYS_COMPLETION_CODE IsNot Nothing Then
                l_Injury.DATALYS_COMPLETION_CODE = l_Injury.DATALYS_COMPLETION_CODE.Trim.ToUpper
            End If
            If l_Injury.DATALYS_BODY_STRUCTURE_CODE IsNot Nothing Then
                l_Injury.DATALYS_BODY_STRUCTURE_CODE = l_Injury.DATALYS_BODY_STRUCTURE_CODE.Trim.ToUpper
            End If
        End If
    End Sub

    Protected Sub edsInjuries_Selected(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsInjuries.Selected
        edsInjuries.Where = ""
    End Sub

    Protected Sub edsInjuries_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsInjuries.Selecting
        If rgInjuries.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgInjuries, e.DataSource.Where).ToUpper
        End If

        If Not Page.IsPostBack Then
            If rgBodyPart.SelectedValue IsNot Nothing Then
                If e.DataSource.Where <> String.Empty Then
                    e.DataSource.Where += " AND "
                End If

                If Not cbShowAll.Checked Then
                    e.DataSource.Where += String.Format(" it.BODY_PART_ID = {0} AND it.DISPLAY_FLAG = 'Y'", If(rgBodyPart.SelectedValue Is Nothing, "0", rgBodyPart.SelectedValue))
                Else
                    e.DataSource.Where += String.Format(" it.BODY_PART_ID = {0}", If(rgBodyPart.SelectedValue Is Nothing, "0", rgBodyPart.SelectedValue))
                End If
            Else
                e.DataSource.Where = "it.BODY_PART_ID = 0"
            End If
        Else
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If

            If Not cbShowAll.Checked Then
                e.DataSource.Where += String.Format(" it.BODY_PART_ID = {0} AND it.DISPLAY_FLAG = 'Y'", If(rgBodyPart.SelectedValue Is Nothing, "0", rgBodyPart.SelectedValue))
            Else
                e.DataSource.Where += String.Format(" it.BODY_PART_ID = {0}", If(rgBodyPart.SelectedValue Is Nothing, "0", rgBodyPart.SelectedValue))
            End If
        End If

    End Sub

    Protected Sub edsInjurySite_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsInjurySite.Inserting
        Dim l_InjurySite = TryCast(e.Entity, ADSBodyAreas.INJURY_SITES)
        If l_InjurySite IsNot Nothing Then
            If l_InjurySite.BASE_ICD10_CODE IsNot Nothing Then
                l_InjurySite.BASE_ICD10_CODE = l_InjurySite.BASE_ICD10_CODE.Trim.ToUpper
            End If
            If l_InjurySite.LATERALITY_RIGHT IsNot Nothing Then
                l_InjurySite.LATERALITY_RIGHT = l_InjurySite.LATERALITY_RIGHT.Trim.ToUpper
            End If
            If l_InjurySite.LATERALITY_LEFT IsNot Nothing Then
                l_InjurySite.LATERALITY_LEFT = l_InjurySite.LATERALITY_LEFT.Trim.ToUpper
            End If
            If l_InjurySite.BILATERAL IsNot Nothing Then
                l_InjurySite.BILATERAL = l_InjurySite.BILATERAL.Trim.ToUpper
            End If
            If l_InjurySite.LATERALITY_UNSPECIFIED IsNot Nothing Then
                l_InjurySite.LATERALITY_UNSPECIFIED = l_InjurySite.LATERALITY_UNSPECIFIED.Trim.ToUpper
            End If
            If l_InjurySite.ENC_INITIAL_DEF IsNot Nothing Then
                l_InjurySite.ENC_INITIAL_DEF = l_InjurySite.ENC_INITIAL_DEF.Trim.ToUpper
            End If
            If l_InjurySite.ENC_SUBSEQUENT_DEF IsNot Nothing Then
                l_InjurySite.ENC_SUBSEQUENT_DEF = l_InjurySite.ENC_SUBSEQUENT_DEF.Trim.ToUpper
            End If
            If l_InjurySite.DATALYS_CODE IsNot Nothing Then
                l_InjurySite.DATALYS_CODE = l_InjurySite.DATALYS_CODE.Trim.ToUpper
            End If
            If l_InjurySite.DATALYS_COMPLETION_CODE IsNot Nothing Then
                l_InjurySite.DATALYS_COMPLETION_CODE = l_InjurySite.DATALYS_COMPLETION_CODE.Trim.ToUpper
            End If
            If l_InjurySite.DATALYS_BODY_STRUCTURE_CODE IsNot Nothing Then
                l_InjurySite.DATALYS_BODY_STRUCTURE_CODE = l_InjurySite.DATALYS_BODY_STRUCTURE_CODE.Trim.ToUpper
            End If
        End If
    End Sub

    Protected Sub edsInjurySite_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsInjurySite.Updating
        Dim l_InjurySite = TryCast(e.Entity, ADSBodyAreas.INJURY_SITES)
        If l_InjurySite IsNot Nothing Then
            If l_InjurySite.BASE_ICD10_CODE IsNot Nothing Then
                l_InjurySite.BASE_ICD10_CODE = l_InjurySite.BASE_ICD10_CODE.Trim.ToUpper
            End If
            If l_InjurySite.LATERALITY_RIGHT IsNot Nothing Then
                l_InjurySite.LATERALITY_RIGHT = l_InjurySite.LATERALITY_RIGHT.Trim.ToUpper
            End If
            If l_InjurySite.LATERALITY_LEFT IsNot Nothing Then
                l_InjurySite.LATERALITY_LEFT = l_InjurySite.LATERALITY_LEFT.Trim.ToUpper
            End If
            If l_InjurySite.BILATERAL IsNot Nothing Then
                l_InjurySite.BILATERAL = l_InjurySite.BILATERAL.Trim.ToUpper
            End If
            If l_InjurySite.LATERALITY_UNSPECIFIED IsNot Nothing Then
                l_InjurySite.LATERALITY_UNSPECIFIED = l_InjurySite.LATERALITY_UNSPECIFIED.Trim.ToUpper
            End If
            If l_InjurySite.ENC_INITIAL_DEF IsNot Nothing Then
                l_InjurySite.ENC_INITIAL_DEF = l_InjurySite.ENC_INITIAL_DEF.Trim.ToUpper
            End If
            If l_InjurySite.ENC_SUBSEQUENT_DEF IsNot Nothing Then
                l_InjurySite.ENC_SUBSEQUENT_DEF = l_InjurySite.ENC_SUBSEQUENT_DEF.Trim.ToUpper
            End If
            If l_InjurySite.DATALYS_CODE IsNot Nothing Then
                l_InjurySite.DATALYS_CODE = l_InjurySite.DATALYS_CODE.Trim.ToUpper
            End If
            If l_InjurySite.DATALYS_COMPLETION_CODE IsNot Nothing Then
                l_InjurySite.DATALYS_COMPLETION_CODE = l_InjurySite.DATALYS_COMPLETION_CODE.Trim.ToUpper
            End If
            If l_InjurySite.DATALYS_BODY_STRUCTURE_CODE IsNot Nothing Then
                l_InjurySite.DATALYS_BODY_STRUCTURE_CODE = l_InjurySite.DATALYS_BODY_STRUCTURE_CODE.Trim.ToUpper
            End If
        End If
    End Sub

    Protected Sub edsInjurySite_Selected(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsInjurySite.Selected
        edsInjurySite.Where = ""
    End Sub

    Protected Sub edsInjurySite_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsInjurySite.Selecting
        If rgInjurySite.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgInjurySite, e.DataSource.Where).ToUpper
        End If

        If Not Page.IsPostBack Then
            If rgInjuries.SelectedValue IsNot Nothing Then
                If e.DataSource.Where <> String.Empty Then
                    e.DataSource.Where += " AND "
                End If
                If Not cbShowAll.Checked Then
                    e.DataSource.Where += String.Format(" it.INJ_ID = {0} AND it.DISPLAY_FLAG = 'Y'", rgInjuries.SelectedValue)
                Else
                    e.DataSource.Where += String.Format(" it.INJ_ID = {0}", rgInjuries.SelectedValue)
                End If
            Else
                e.DataSource.Where = "it.INJ_ID = 0"
            End If
        Else
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            If Not cbShowAll.Checked Then
                e.DataSource.Where += String.Format(" it.INJ_ID = {0} AND it.DISPLAY_FLAG = 'Y'", If(rgInjuries.SelectedValue Is Nothing, "0", rgInjuries.SelectedValue))
            Else
                e.DataSource.Where += String.Format(" it.INJ_ID = {0}", If(rgInjuries.SelectedValue Is Nothing, "0", rgInjuries.SelectedValue))
            End If
        End If
    End Sub

    Protected Sub cbShowAll_CheckedChanged(ByVal sender As Object, ByVal e As System.EventArgs) Handles cbShowAll.CheckedChanged
        ClearFilterExpression(rgBodyArea)
        ClearFilterExpression(rgBodyPart)
        ClearFilterExpression(rgInjuries)
        ClearFilterExpression(rgInjurySite)
        rgBodyArea.Rebind()
    End Sub

    Protected Sub rgInjEncounter_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInjEncounter.ItemCommand
        If e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Inj_Enc_Statuskey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INJ_ENC_STA_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "Delete" Then
            Inj_Enc_Statuskey = ""
        End If
        If e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgInjEncounter.ClientSettings.Selecting.AllowRowSelect = False
            rgInjEncounter.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgInjEncounter.ClientSettings.Selecting.AllowRowSelect = True
        End If

        rwInjEncounter.VisibleOnPageLoad = True
    End Sub

    Protected Sub rgInjEncounter_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInjEncounter.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            If rgInjEncounter.EditIndexes.Count > 0 Or rgInjEncounter.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.OwnerTableView.IsItemInserted = False And e.Item.IsInEditMode = False Then
                rgInjEncounter.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                Dim cmdItem As GridCommandItem = DirectCast(rgInjEncounter.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                rgInjEncounter.MasterTableView.GetColumn("EditCommandColumn").Visible = True
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add ICD-10 7th Character"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgInjEncounter.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbAddEncounterStatus As RadComboBox = TryCast(edititem("ADDL_ENCOUNTER_STATUSES.ENC_STA_CODE").FindControl("rcbAddEncounterStatus"), RadComboBox)
                rcbAddEncounterStatus.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgInjSiteEncStatus_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInjSiteEncStatus.ItemCommand
        If e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Inj_Site_Enc_Statuskey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INJ_SITE_ENC_STA_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "Delete" Then
            Inj_Site_Enc_Statuskey = ""
        End If

        If e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgInjSiteEncStatus.ClientSettings.Selecting.AllowRowSelect = False
            rgInjSiteEncStatus.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgInjSiteEncStatus.ClientSettings.Selecting.AllowRowSelect = True
        End If
        rwInjSiteEnc.VisibleOnPageLoad = True
    End Sub

    Protected Sub rgInjSiteEncStatus_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInjSiteEncStatus.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            If rgInjSiteEncStatus.EditIndexes.Count > 0 Or rgInjSiteEncStatus.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.OwnerTableView.IsItemInserted = False And e.Item.IsInEditMode = False Then
                rgInjSiteEncStatus.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                Dim cmdItem As GridCommandItem = DirectCast(rgInjEncounter.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                rgInjSiteEncStatus.MasterTableView.GetColumn("EditCommandColumn").Visible = True
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add ICD-10 7th Character"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgInjSiteEncStatus.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbAddEncounterStatus As RadComboBox = TryCast(edititem("ADDL_ENCOUNTER_STATUSES.ENC_STA_CODE").FindControl("rcbAddEncounterStatus"), RadComboBox)
                rcbAddEncounterStatus.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgBodyArea.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgBodyArea.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgBodyArea.MasterTableView.GetColumn("REPORT_TO_DATALYS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgBodyArea.MasterTableView.GetColumn("DATALYS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgBodyPart.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgBodyPart.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgBodyPart.MasterTableView.GetColumn("REPORT_TO_DATALYS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgBodyPart.MasterTableView.GetColumn("DATALYS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgInjuries.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("BILLABLE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("ICD_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("BASE_ICD10_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("LATERALITY_RIGHT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("LATERALITY_LEFT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("BILATERAL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("LATERALITY_UNSPECIFIED").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("ENC_INITIAL_DEF").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("ENC_SUBSEQUENT_DEF").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("ICD10_CHAR_REQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgInjuries.MasterTableView.GetColumn("REPORT_TO_DATALYS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("DATALYS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("DATALYS_COMPLETION_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("DATALYS_BODY_STRUCTURE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("GATHER_CONCUSSION_INFO_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuries.MasterTableView.GetColumn("EXCLUDE_EVAL_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgInjurySite.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjurySite.MasterTableView.GetColumn("BILLABLE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjurySite.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjurySite.MasterTableView.GetColumn("ICD_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjurySite.MasterTableView.GetColumn("BASE_ICD10_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjurySite.MasterTableView.GetColumn("LATERALITY_RIGHT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjurySite.MasterTableView.GetColumn("LATERALITY_LEFT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjurySite.MasterTableView.GetColumn("BILATERAL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjurySite.MasterTableView.GetColumn("LATERALITY_UNSPECIFIED").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjurySite.MasterTableView.GetColumn("ENC_INITIAL_DEF").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjurySite.MasterTableView.GetColumn("ENC_SUBSEQUENT_DEF").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjurySite.MasterTableView.GetColumn("ICD10_CHAR_REQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgInjurySite.MasterTableView.GetColumn("REPORT_TO_DATALYS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjurySite.MasterTableView.GetColumn("DATALYS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjurySite.MasterTableView.GetColumn("DATALYS_COMPLETION_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjurySite.MasterTableView.GetColumn("DATALYS_BODY_STRUCTURE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjurySite.MasterTableView.GetColumn("GATHER_CONCUSSION_INFO_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjurySite.MasterTableView.GetColumn("EXCLUDE_EVAL_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False

        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub edsBA_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBodyArea.Inserted, edsBodyArea.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramBodyAreaInjury.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                ramBodyAreaInjury.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            BAkey = DirectCast(e.Entity, ADSBodyAreas.BODY_AREAS).BODY_AREA_ID
        End If

    End Sub
    Protected Sub edsBP_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBodyPart.Inserted, edsBodyPart.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramBodyAreaInjury.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                ramBodyAreaInjury.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            BPKey = DirectCast(e.Entity, ADSBodyAreas.BODY_PARTS).BODY_PART_ID
        End If

    End Sub
    Protected Sub edsInj_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInjuries.Inserted, edsInjuries.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramBodyAreaInjury.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                ramBodyAreaInjury.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            InjKey = DirectCast(e.Entity, ADSBodyAreas.INJURIES).INJ_ID
        End If

    End Sub
    Protected Sub edsInjSite_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInjurySite.Inserted, edsInjurySite.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramBodyAreaInjury.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                ramBodyAreaInjury.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            InjSiteKey = DirectCast(e.Entity, ADSBodyAreas.INJURY_SITES).INJ_SITE_ID
        End If

    End Sub

    Protected Sub rgInjEncounter_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInjEncounter.PreRender
        If Inj_Enc_Statuskey = "" Then
            If rgInjEncounter.Items.Count > 0 And rgInjEncounter.EditIndexes.Count = 0 And Not rgInjEncounter.MasterTableView.IsItemInserted And rgInjEncounter.SelectedIndexes.Count = 0 Then
                rgInjEncounter.Items(0).Selected = True
            End If
        Else
            If rgInjEncounter.MasterTableView.FindItemByKeyValue("INJ_ENC_STA_ID", Convert.ToInt32(Inj_Enc_Statuskey)) IsNot Nothing Then
                rgInjEncounter.MasterTableView.FindItemByKeyValue("INJ_ENC_STA_ID", Convert.ToInt32(Inj_Enc_Statuskey)).Selected = True
            End If
        End If
    End Sub

    Protected Sub rgInjSiteEncStatus_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInjSiteEncStatus.PreRender
        If Inj_Site_Enc_Statuskey = "" Then
            If rgInjSiteEncStatus.Items.Count > 0 And rgInjSiteEncStatus.EditIndexes.Count = 0 And Not rgInjSiteEncStatus.MasterTableView.IsItemInserted And rgInjSiteEncStatus.SelectedIndexes.Count = 0 Then
                rgInjSiteEncStatus.Items(0).Selected = True
            End If
        Else
            If rgInjSiteEncStatus.MasterTableView.FindItemByKeyValue("INJ_SITE_ENC_STA_ID", Convert.ToInt32(Inj_Site_Enc_Statuskey)) IsNot Nothing Then
                rgInjSiteEncStatus.MasterTableView.FindItemByKeyValue("INJ_SITE_ENC_STA_ID", Convert.ToInt32(Inj_Site_Enc_Statuskey)).Selected = True
            End If
        End If

    End Sub

    Protected Sub edsInjEncStatus_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInjEncStatus.Inserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramBodyAreaInjury.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                ramBodyAreaInjury.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Inj_Enc_Statuskey = DirectCast(e.Entity, ADSBodyAreas.INJ_ENC_STATUSES).INJ_ENC_STA_ID
        End If
    End Sub

    Protected Sub edsInjSiteEncStatus_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInjSiteEncStatus.Inserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramBodyAreaInjury.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                ramBodyAreaInjury.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Inj_Site_Enc_Statuskey = DirectCast(e.Entity, ADSBodyAreas.INJ_SITE_ENC_STATUSES).INJ_SITE_ENC_STA_ID
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
