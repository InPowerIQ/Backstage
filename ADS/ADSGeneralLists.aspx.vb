'========================================================================
' Purpose : ADS General Lists
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
''   Revathy       03-Mar-15      Initial 
''   Uma           30-09-15       Ajax settings for individual tab, Text & Filter control width changes, Req Field Validator Display Changes
''   Palani        02-Oct-15      Added New Models(ADSGenListSportsOnSetModel,ADSGenListLevelsParentGuarModel)  for performance issue and fixed enter key problem.
''
''  Manimaran.M    09-10-2015     To add Upload Function    
''
''  Revathy.p      11-02-15       Changes for Upper Case,Small case characters 
''
''  Revathy.p      11-12-2015     Fixed the Sports Parent Grid Filter.
''
'' Manimaran.M     25-Jan-2015    To Removed unwanted Code
''
'' Surendar.R      13-Sep-2016    To add style sheet 
''
'' Shankari.M      09-28-2016     To add the new column in Severities tab 
''
'' Poorna K        24-Oct-2016    To add a new Tab Concussion
''
'' Priyanka C.S.   19-JUN-2017    To add a new Tab Nutrition Visit Reason
''
'' Vikehthasri N.R 24-AUG-2017    To make the DESCRIPTION column as Noneditable in concussion tab(Added EditItemTemplate and InsertItemTemplate)  
''
'' Bilal,Sruthi,    08-Oct-2018   To add a new Tab Team Event Types.
''     Rubina 
''
'' Naveen,Pavithra  08-Oct-2018   To add a new Tab Team Event Contexts.
''
'' Pavithra D       03-Mar-2019   Added new tab - Transport Setup
'' 
'' Naveen K         04-Apr-2019    Default 'Y' is sent for attendance_req_flag in TeamEventTypes tab. 

'' ArunPrasad
''  , Gayathiri     19-Apr-2019    Added new tab Injury Progress and Treatment Medical Codes.
''  
'' Yohapriyadharshni S   13-May-2019    Added new column(Travel ?) in Team Event Types and Team event Context Tab's.
''
'' Muralidharan N        13-May-2019    Added new column(Show Seat Allocation ?) in Transport Setup Tab.
''
'' Sruthi G              25-MAr-2020    cloud migration
''
'' Rubina A              22-Jul-2020    Added Code and Position Category columns in Position grid in Sports tab.
''
'' GnanaJothi S,         17-Feb-2021    Added new column(Covid-19?) in Team Event Types and Team Event Contexts
'' Azhagu 
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Web.Configuration
Imports System.IO
Imports System.Drawing
Imports System.Collections.Generic

Partial Class ADS_ADSGeneralLists

    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim SportKey, PosKey, PositionKey, Scholarship, Severtiy, Actions, Mechanisms, Onset, Levels As String
    Dim Activity, Season, Environment, Surface, ESurface, Relation, Concussion, Event_Type_ID, Team_cont_event_typ_id, TeamEventContext, ContextRoles, TeamEventContextTypes, Tran_set_hdr_id, TransportSetupDtl, injProgress, TreatmentMedicalCodes As String
    Dim fname As String
    Dim trmt_med_cod_id As String
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load


        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsStudentSports.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSGenListSportsOnSetModel")
        edsSportsPosition.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSGenListSportsOnSetModel")
        edsTrainerTypes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSGenListSportsOnSetModel")
        edsScholarships.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSGenListSportsOnSetModel")
        edsSeverities.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSGenListSportsOnSetModel")
        edsActions.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSGenListSportsOnSetModel")
        edsEventSurfaces.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSGenListLevelsParentGuarModel")
        edsSurfaces.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSGenListLevelsParentGuarModel")
        edsMechanisms.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSGenListSportsOnSetModel")
        edsLevels.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSGenListLevelsParentGuarModel")
        edsActivities.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSGenListLevelsParentGuarModel")
        edsRelationCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSGenListLevelsParentGuarModel")
        edsSeasons.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSGenListLevelsParentGuarModel")
        edsOnSet.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSGenListSportsOnSetModel")
        edsEnvironments.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSGenListLevelsParentGuarModel")
        edsConcussion.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSGenListSportsOnSetModel")
        SDSNutritionVisitReasons.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsTeamEventContext.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsContextRoles.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsPortRoleCombo.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsTeamEventContextTypes.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        SDSTeamEventTypes.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        SDSTeamEventTypesContext.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsTeamEvntConTypCombo.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        SDSTeamContextEventCombo.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsInjProgress.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsTreatmentMedicalCodes.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsPositionCategory.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        hfSaveChanges.Value = ""
        If hfTransportSetup.Value <> "" Then
            rwucFlight.Visible = True
            rwucFlight.VisibleOnPageLoad = True
            rwucFlight.Title = hfTransportName.Value
        Else
            rwucFlight.VisibleOnPageLoad = False
        End If

    End Sub

    Protected Sub rgSports_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSports.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgSports.EditIndexes.Count > 0 Or rgSports.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                Dim InitInsertButton As LinkButton = DirectCast(cmdItem.FindControl("lnkAddSports"), LinkButton)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                InitInsertButton.OnClientClick = "return false"
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddSports"), LinkButton).Text = "Edit Sports : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False

            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkInsbtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSports.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbSports As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbSports"), RadTextBox)
                    rtbSports.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSports.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbSports As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbSports"), RadTextBox)
                    rtbSports.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If
    End Sub

    Protected Sub rgSports_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSports.ItemCommand

        Dim cbDatalysRept As CheckBox = DirectCast(e.Item.FindControl("cbDatalysRept"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsStudentSports.InsertParameters("DATALYS_REPORTING_FLAG").DefaultValue = IIf(cbDatalysRept.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsStudentSports.UpdateParameters("DATALYS_REPORTING_FLAG").DefaultValue = IIf(cbDatalysRept.Checked = True, "Y", "N")
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChanges.Value = "Sport"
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

        If e.CommandName = "RowClick" Then
            SportKey = ""
            rgPositions.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                SportKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SPORT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            SportKey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgSports.AllowFilteringByColumn = True
            ClearFilterExpression(rgSports)
            rgSports.Rebind()
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgSports.AllowFilteringByColumn = False
            rgSports.Rebind()
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgSports)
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

    Protected Sub rgSports_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSports.PreRender

        If SportKey = "" Then
            If rgSports.MasterTableView.Items.Count <> 0 And rgSports.SelectedIndexes.Count = 0 And rgSports.EditIndexes.Count = 0 And Not rgSports.MasterTableView.IsItemInserted Then
                rgSports.SelectedIndexes.Add(0)
                rgSports.MasterTableView.Items(0).Selected = True
                rgSports.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgSports.MasterTableView.FindItemByKeyValue("SPORT_ID", Convert.ToInt32(SportKey)) IsNot Nothing Then
                rgSports.MasterTableView.FindItemByKeyValue("SPORT_ID", Convert.ToInt32(SportKey)).Selected = True
            End If
        End If

        If rgSports.SelectedIndexes.Count = 0 Then
            rgPositions.Rebind()
        End If

        If rgSports.EditItems.Count <> 0 Then
            rgSports.SelectedIndexes.Add(rgSports.EditItems.Item(0).ItemIndex)
            rgSports.MasterTableView.Items(rgSports.EditItems.Item(0).ItemIndex).Selected = True
            rgSports.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgSports.AllowFilteringByColumn Then
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSports.AllowFilteringByColumn Then
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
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

    Protected Sub rgPositions_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPositions.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgPositions.AllowFilteringByColumn = True
            ClearFilterExpression(rgSports)
            rgPositions.Rebind()
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPosShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPosShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgPositions.AllowFilteringByColumn = False
            rgPositions.Rebind()
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPosShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPosShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgSports)
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChanges.Value = "Position"
            rgPositions.ClientSettings.Selecting.AllowRowSelect = False
            rgPositions.Rebind()
        Else
            rgPositions.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgPositions.AllowFilteringByColumn = False
            ClearFilterExpression(rgPositions)
            rgPositions.MasterTableView.ClearSelectedItems()
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PositionKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SPORT_POS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PositionKey = ""
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgPositions)
            rgPositions.AllowFilteringByColumn = False
            ClearFilterExpression(rgPositions)
            rgPositions.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "PerformInsert" Then
            edsSportsPosition.InsertParameters("POS_CAT_ID").DefaultValue = TryCast(e.Item.FindControl("rcbPositionCategory"), RadComboBox).SelectedValue.ToString
        End If
        If e.CommandName = "Update" Then
            edsSportsPosition.UpdateParameters("POS_CAT_ID").DefaultValue = TryCast(e.Item.FindControl("rcbPositionCategory"), RadComboBox).SelectedValue.ToString
        End If

    End Sub

    Protected Sub rgPositions_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPositions.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgPositions.EditIndexes.Count > 0 Or rgPositions.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                Dim InitInsertButton As LinkButton = DirectCast(cmdItem.FindControl("lnkAddPositions"), LinkButton)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                InitInsertButton.OnClientClick = "return false"
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddPositions"), LinkButton).Text = "Edit Position : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPosShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPosClearFilter"), LinkButton).Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkInsbtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkPosShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPosClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPositions.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbPositions As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbPositions"), RadTextBox)
                    rtbPositions.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPositions.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbPositionsCode As RadTextBox = TryCast(edititem("SPORT_POS_CODE").FindControl("rtbPositionsCode"), RadTextBox)
                    rtbPositionsCode.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPositions.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbPositionCategory As RadComboBox = TryCast(edititem("POSITION_CATEGORIES.DESCRIPTION").FindControl("rcbPositionCategory"), RadComboBox)
                    rcbPositionCategory.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPositions.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbPositions As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbPositions"), RadTextBox)
                    rtbPositions.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPositions.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbPositionsCode As RadTextBox = TryCast(edititem("SPORT_POS_CODE").FindControl("rtbPositionsCode"), RadTextBox)
                    rtbPositionsCode.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPositions.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbPositionCategory As RadComboBox = TryCast(edititem("POSITION_CATEGORIES.DESCRIPTION").FindControl("rcbPositionCategory"), RadComboBox)
                    If edititem.DataItem.POSITION_CATEGORIES IsNot Nothing Then
                        rcbPositionCategory.SelectedValue = edititem.DataItem.POSITION_CATEGORIES.POS_CAT_ID
                        rcbPositionCategory.Text = edititem.DataItem.POSITION_CATEGORIES.DESCRIPTION
                    Else
                        rcbPositionCategory.SelectedValue = ""
                        rcbPositionCategory.Text = ""
                    End If
                    rcbPositionCategory.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub edsSportsPosition_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSportsPosition.Inserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            PositionKey = DirectCast(e.Entity, ADSGenListSportOnsetModel.SPORTS_POSITIONS).SPORT_POS_ID
        End If
    End Sub

    Protected Sub edsSportsPosition_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSportsPosition.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.SPORT_ID = " & If(rgSports.SelectedValue Is Nothing, "0", rgSports.SelectedValue)

        If rgPositions.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPositions, e.DataSource.Where).ToUpper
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

    Protected Sub rgTrainerTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTrainerTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PosKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ATH_TRAIN_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PosKey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgTrainerTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgTrainerTypes)
            rgTrainerTypes.Rebind()
            TryCast(rgTrainerTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTranShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTrainerTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTranShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgTrainerTypes.AllowFilteringByColumn = False
            rgTrainerTypes.Rebind()
            TryCast(rgTrainerTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTranShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTrainerTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTranShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTrainerTypes)
        End If


        If e.CommandName = "InitInsert" Then
            rgTrainerTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgTrainerTypes)
            rgTrainerTypes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgTrainerTypes.ClientSettings.Selecting.AllowRowSelect = False
            rgTrainerTypes.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgTrainerTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgTrainerTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTrainerTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgTrainerTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgTrainerTypes.EditIndexes.Count > 0 Or rgTrainerTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTranClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTranShowHideFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkTrainerTypes"), LinkButton)
                lnkinsBtn.Text = "Edit Trainer Type : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTranShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTranClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkTrainerTypes"), LinkButton)
                lnkinsBtn.Text = "Add Trainer Type"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTrainerTypes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbtrainerType As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbtrainerType"), RadTextBox)
                    rtbtrainerType.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTrainerTypes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbtrainerType As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbtrainerType"), RadTextBox)
                    rtbtrainerType.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If
    End Sub

    Protected Sub rgTrainerTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTrainerTypes.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTrainerTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTrainerTypes.ItemInserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTrainerTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTrainerTypes.ItemUpdated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgScholarship_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgScholarship.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Scholarship = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SCHLOR_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Scholarship = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgScholarship.AllowFilteringByColumn = True
            ClearFilterExpression(rgScholarship)
            rgScholarship.Rebind()
            TryCast(rgScholarship.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgScholarship.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgScholarship.AllowFilteringByColumn = False
            rgScholarship.Rebind()
            TryCast(rgScholarship.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgScholarship.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgScholarship)
        End If

        If e.CommandName = "InitInsert" Then
            rgScholarship.AllowFilteringByColumn = False
            ClearFilterExpression(rgScholarship)
            rgScholarship.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgScholarship.ClientSettings.Selecting.AllowRowSelect = False
            rgScholarship.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgScholarship.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgScholarship_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgScholarship.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgScholarship.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgScholarship.EditIndexes.Count > 0 Or rgScholarship.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSchShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSchClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkScholarship"), LinkButton)
                lnkinsBtn.Text = "Edit Scholarship : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If


            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSchShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSchClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkScholarship"), LinkButton)
                lnkinsBtn.Text = "Add Scholarship"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgScholarship.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbScholarship As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbScholarship"), RadTextBox)
                    rtbScholarship.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgScholarship.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbScholarship As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbScholarship"), RadTextBox)
                    rtbScholarship.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If

    End Sub

    Protected Sub rgScholarship_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgScholarship.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgScholarship_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgScholarship.ItemInserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgScholarship_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgScholarship.ItemUpdated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSeverities_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSeverities.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Severtiy = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INJ_SEVERITY_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Severtiy = ""
        End If
        '' Command added by Shankari on 09-28-2016
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbSevDisFlg As CheckBox = DirectCast(e.Item.FindControl("cbSevDispFlag"), CheckBox)
            Dim cbSevRepFlg As CheckBox = DirectCast(e.Item.FindControl("cbSevReportFlag"), CheckBox)
            If e.CommandName = "PerformInsert" Then
                edsSeverities.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbSevDisFlg.Checked, "Y", "N")
                edsSeverities.InsertParameters("REPORTING_FLAG").DefaultValue = IIf(cbSevRepFlg.Checked, "Y", "N")
            ElseIf e.CommandName = "Update" Then
                edsSeverities.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbSevDisFlg.Checked, "Y", "N")
                edsSeverities.UpdateParameters("REPORTING_FLAG").DefaultValue = IIf(cbSevRepFlg.Checked, "Y", "N")
            End If

        End If
        If e.CommandName = "ShowFilter" Then
            rgSeverities.AllowFilteringByColumn = True
            ClearFilterExpression(rgSeverities)
            rgSeverities.Rebind()
            TryCast(rgSeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeverityShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeverityShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgSeverities.AllowFilteringByColumn = False
            rgSeverities.Rebind()
            TryCast(rgSeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeverityShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeverityShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgSeverities)
        End If

        If e.CommandName = "InitInsert" Then
            rgSeverities.AllowFilteringByColumn = False
            ClearFilterExpression(rgSeverities)
            rgSeverities.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgSeverities.ClientSettings.Selecting.AllowRowSelect = False
            rgSeverities.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgSeverities.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgSeverities_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSeverities.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgSeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgSeverities.EditIndexes.Count > 0 Or rgSeverities.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSeverityShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSeverityClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkInjurySeverity"), LinkButton)
                lnkinsBtn.Text = "Edit Injury Severity : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSeverityShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSeverityClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkInjurySeverity"), LinkButton)
                lnkinsBtn.Text = "Add Severities"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSeverities.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbSeverities As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbSeverities"), RadTextBox)
                    rtbSeverities.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSeverities.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbSeverities As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbSeverities"), RadTextBox)
                    rtbSeverities.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If
    End Sub

    Protected Sub rgSeverities_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSeverities.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSeverities_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSeverities.ItemInserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSeverities_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSeverities.ItemUpdated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgActions_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgActions.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Actions = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INJ_ACTION_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Actions = ""
        End If


        If e.CommandName = "ShowFilter" Then
            rgActions.AllowFilteringByColumn = True
            ClearFilterExpression(rgActions)
            rgActions.Rebind()
            TryCast(rgActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActionShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActionShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgActions.AllowFilteringByColumn = False
            rgActions.Rebind()
            TryCast(rgActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActionShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActionShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgActions)
        End If

        If e.CommandName = "InitInsert" Then
            rgActions.AllowFilteringByColumn = False
            ClearFilterExpression(rgActions)
            rgActions.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgActions.ClientSettings.Selecting.AllowRowSelect = False
            rgActions.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgActions.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgActions_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgActions.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgActions.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgActions.EditIndexes.Count > 0 Or rgActions.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkActionShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkActionClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAction"), LinkButton)
                lnkinsBtn.Text = "Edit Actions : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkActionShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkActionClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAction"), LinkButton)
                lnkinsBtn.Text = "Add Action"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgActions.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbActions As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbActions"), RadTextBox)
                    rtbActions.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgActions.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbActions As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbActions"), RadTextBox)
                    rtbActions.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If
    End Sub

    Protected Sub rgActions_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgActions.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgActions_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgActions.ItemInserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgActions_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgActions.ItemUpdated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgMechanisms_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMechanisms.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Mechanisms = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("MECHANISM_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Mechanisms = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgMechanisms.AllowFilteringByColumn = True
            ClearFilterExpression(rgMechanisms)
            rgMechanisms.Rebind()
            TryCast(rgMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMechanismShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMechanismShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgMechanisms.AllowFilteringByColumn = False
            rgMechanisms.Rebind()
            TryCast(rgMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMechanismShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMechanismShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgMechanisms)
        End If

        If e.CommandName = "InitInsert" Then
            rgMechanisms.AllowFilteringByColumn = False
            ClearFilterExpression(rgMechanisms)
            rgMechanisms.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgMechanisms.ClientSettings.Selecting.AllowRowSelect = False
            rgMechanisms.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgMechanisms.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgMechanisms_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgMechanisms.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgMechanisms.EditIndexes.Count > 0 Or rgMechanisms.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkMechanismShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkMechanismClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkMechanism"), LinkButton)
                lnkinsBtn.Text = "Edit Mechanisms: " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkMechanismShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkMechanismClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkMechanism"), LinkButton)
                lnkinsBtn.Text = "Add Mechanism"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgMechanisms.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbMechanisms As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbMechanisms"), RadTextBox)
                    rtbMechanisms.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgMechanisms.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbMechanisms As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbMechanisms"), RadTextBox)
                    rtbMechanisms.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If
    End Sub

    Protected Sub rgMechanisms_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgMechanisms.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgMechanisms_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgMechanisms.ItemInserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgMechanisms_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgMechanisms.ItemUpdated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgOnSet_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgOnSet.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Onset = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ONSET_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Onset = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgOnSet.AllowFilteringByColumn = True
            ClearFilterExpression(rgOnSet)
            rgOnSet.Rebind()
            TryCast(rgOnSet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnSetShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOnSet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnSetShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgOnSet.AllowFilteringByColumn = False
            rgOnSet.Rebind()
            TryCast(rgOnSet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnSetShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOnSet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnSetShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgOnSet)
        End If

        If e.CommandName = "InitInsert" Then
            rgOnSet.AllowFilteringByColumn = False
            ClearFilterExpression(rgOnSet)
            rgOnSet.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgOnSet.ClientSettings.Selecting.AllowRowSelect = False
            rgOnSet.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgOnSet.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgOnset_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgOnSet.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgOnSet.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgOnSet.EditIndexes.Count > 0 Or rgOnSet.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkOnSetShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkOnSetClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkOnSet"), LinkButton)
                lnkinsBtn.Text = "Edit OnSet : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkOnSetShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkOnSetClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkOnSet"), LinkButton)
                lnkinsBtn.Text = "Add OnSet"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If


            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgOnSet.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbOnset As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbOnset"), RadTextBox)
                    rtbOnset.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgOnSet.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbOnset As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbOnset"), RadTextBox)
                    rtbOnset.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If
    End Sub

    Protected Sub rgOnSet_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgOnSet.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgOnSet_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgOnSet.ItemInserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgOnSet_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgOnSet.ItemUpdated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgLevels_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgLevels.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Levels = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("LEVEL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Levels = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgLevels.AllowFilteringByColumn = True
            ClearFilterExpression(rgLevels)
            rgLevels.Rebind()
            TryCast(rgLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLevelShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLevelShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgLevels.AllowFilteringByColumn = False
            rgLevels.Rebind()
            TryCast(rgLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLevelShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLevelShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgLevels)
        End If

        If e.CommandName = "InitInsert" Then
            rgLevels.AllowFilteringByColumn = False
            ClearFilterExpression(rgLevels)
            rgLevels.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgLevels.ClientSettings.Selecting.AllowRowSelect = False
            rgLevels.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgLevels.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgLevels_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgLevels.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgLevels.EditIndexes.Count > 0 Or rgLevels.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkLevelShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkLevelClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkLevel"), LinkButton)
                lnkinsBtn.Text = "Edit Levels : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkLevelShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkLevelClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkLevel"), LinkButton)
                lnkinsBtn.Text = "Add Level"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgLevels.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbLevels As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbLevels"), RadTextBox)
                    rtbLevels.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgLevels.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbLevels As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbLevels"), RadTextBox)
                    rtbLevels.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If
    End Sub

    Protected Sub rgLevels_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgLevels.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgLevels_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgLevels.ItemInserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgLevels_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgLevels.ItemUpdated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgActivities_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgActivities.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Activity = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACTIVITY_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Activity = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgActivities.AllowFilteringByColumn = True
            ClearFilterExpression(rgActivities)
            rgActivities.Rebind()
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActivitiesShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActivitiesShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgActivities.AllowFilteringByColumn = False
            rgActivities.Rebind()
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActivitiesShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActivitiesShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgActivities)
        End If

        If e.CommandName = "InitInsert" Then
            rgActivities.AllowFilteringByColumn = False
            ClearFilterExpression(rgActivities)
            rgActivities.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgActivities.ClientSettings.Selecting.AllowRowSelect = False
            rgActivities.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgActivities.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgActivities_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgActivities.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgActivities.EditIndexes.Count > 0 Or rgActivities.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkActivitiesShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkActivitiesClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkActivities"), LinkButton)
                lnkinsBtn.Text = "Edit Activities : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkActivitiesShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkActivitiesClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkActivities"), LinkButton)
                lnkinsBtn.Text = "Add Activities"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgActivities.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbActivities As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbActivities"), RadTextBox)
                    rtbActivities.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgActivities.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbActivities As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbActivities"), RadTextBox)
                    rtbActivities.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If
    End Sub

    Protected Sub rgActivities_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgActivities.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgActivities_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgActivities.ItemInserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgActivities_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgActivities.ItemUpdated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSeasons_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSeasons.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Season = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SPORT_SEASON_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Season = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgSeasons.AllowFilteringByColumn = True
            ClearFilterExpression(rgSeasons)
            rgSeasons.Rebind()
            TryCast(rgSeasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeasonsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSeasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeasonsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgSeasons.AllowFilteringByColumn = False
            rgSeasons.Rebind()
            TryCast(rgSeasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeasonsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSeasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeasonsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgSeasons)
        End If

        If e.CommandName = "InitInsert" Then
            rgSeasons.AllowFilteringByColumn = False
            ClearFilterExpression(rgSeasons)
            rgSeasons.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgSeasons.ClientSettings.Selecting.AllowRowSelect = False
            rgSeasons.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgSeasons.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub


    Protected Sub rgSeasons_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSeasons.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgSeasons.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgSeasons.EditIndexes.Count > 0 Or rgSeasons.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSeasonsShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSeasonsClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkSeasons"), LinkButton)
                lnkinsBtn.Text = "Edit Seasons: " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSeasonsShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSeasonsClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkSeasons"), LinkButton)
                lnkinsBtn.Text = "Add Season"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSeasons.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbSeasons As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbSeasons"), RadTextBox)
                    rtbSeasons.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSeasons.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbSeasons As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbSeasons"), RadTextBox)
                    rtbSeasons.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If
    End Sub


    Protected Sub rgSeasons_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSeasons.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSeasons_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSeasons.ItemInserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSeasons_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSeasons.ItemUpdated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEnvironments_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEnvironments.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Environment = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SPORT_ENVIRON_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Environment = ""
        End If


        If e.CommandName = "ShowFilter" Then
            rgEnvironments.AllowFilteringByColumn = True
            ClearFilterExpression(rgEnvironments)
            rgEnvironments.Rebind()
            TryCast(rgEnvironments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEnvironmentShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEnvironments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEnvironmentShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgEnvironments.AllowFilteringByColumn = False
            rgEnvironments.Rebind()
            TryCast(rgEnvironments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEnvironmentShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEnvironments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEnvironmentShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgEnvironments)
        End If

        If e.CommandName = "InitInsert" Then
            rgEnvironments.AllowFilteringByColumn = False
            ClearFilterExpression(rgEnvironments)
            rgEnvironments.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgEnvironments.ClientSettings.Selecting.AllowRowSelect = False
            rgEnvironments.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgEnvironments.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgEnvironments_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEnvironments.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgEnvironments.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgEnvironments.EditIndexes.Count > 0 Or rgEnvironments.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkEnvironmentShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkEnvironmentClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkEnvironment"), LinkButton)
                lnkinsBtn.Text = "Edit Environments : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkEnvironmentShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkEnvironmentClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkEnvironment"), LinkButton)
                lnkinsBtn.Text = "Add Environment"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEnvironments.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbEnvironments As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbEnvironments"), RadTextBox)
                    rtbEnvironments.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEnvironments.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbEnvironments As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbEnvironments"), RadTextBox)
                    rtbEnvironments.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If
    End Sub

    Protected Sub rgEnvironments_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEnvironments.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEnvironments_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEnvironments.ItemInserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEnvironments_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEnvironments.ItemUpdated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSurfaces_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSurfaces.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Surface = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GROUND_SURFACE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Surface = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgSurfaces.AllowFilteringByColumn = True
            ClearFilterExpression(rgSurfaces)
            rgSurfaces.Rebind()
            TryCast(rgSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSurfaceShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSurfaceShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgSurfaces.AllowFilteringByColumn = False
            rgSurfaces.Rebind()
            TryCast(rgSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSurfaceShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSurfaceShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgSurfaces)
        End If

        If e.CommandName = "InitInsert" Then
            rgSurfaces.AllowFilteringByColumn = False
            ClearFilterExpression(rgSurfaces)
            rgSurfaces.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgSurfaces.ClientSettings.Selecting.AllowRowSelect = False
            rgSurfaces.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgSurfaces.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgSurfaces_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSurfaces.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgSurfaces.EditIndexes.Count > 0 Or rgSurfaces.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSurfaceShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSurfaceClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkSurface"), LinkButton)
                lnkinsBtn.Text = "Edit Surfaces : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSurfaceShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSurfaceClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkSurface"), LinkButton)
                lnkinsBtn.Text = "Add Surface"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSurfaces.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbSurfaces As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbSurfaces"), RadTextBox)
                    rtbSurfaces.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSurfaces.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbSurfaces As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbSurfaces"), RadTextBox)
                    rtbSurfaces.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If
    End Sub

    Protected Sub rgSurfaces_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSurfaces.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSurfaces_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSurfaces.ItemInserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSurfaces_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSurfaces.ItemUpdated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEventSurfaces_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEventSurfaces.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgEventSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgEventSurfaces.EditIndexes.Count > 0 Or rgEventSurfaces.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkEvenSurfaceShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkEvenSurfaceClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkEvenSurface"), LinkButton)
                lnkinsBtn.Text = "Edit Event Surfaces : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkEvenSurfaceShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkEvenSurfaceClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkEvenSurface"), LinkButton)
                lnkinsBtn.Text = "Add Event Surface"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEventSurfaces.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbEDispSeq As RadTextBox = TryCast(edititem("DISPLAY_SEQ").FindControl("rtbEDispSeq"), RadTextBox)
                    rtbEDispSeq.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEventSurfaces.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbEDispSeq As RadTextBox = TryCast(edititem("DISPLAY_SEQ").FindControl("rtbEDispSeq"), RadTextBox)
                    rtbEDispSeq.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If
    End Sub

    Protected Sub rgEventSurfaces_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEventSurfaces.ItemCommand
        Dim cbDatalysRept As CheckBox = DirectCast(e.Item.FindControl("cbDatalysRept"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsEventSurfaces.InsertParameters("DATALYS_REPORTING_FLAG").DefaultValue = IIf(cbDatalysRept.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsEventSurfaces.UpdateParameters("DATALYS_REPORTING_FLAG").DefaultValue = IIf(cbDatalysRept.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ESurface = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SPORT_EVENT_SUR_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ESurface = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgEventSurfaces.AllowFilteringByColumn = True
            ClearFilterExpression(rgEventSurfaces)
            rgEventSurfaces.Rebind()
            TryCast(rgEventSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEvenSurfaceShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEventSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEvenSurfaceShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgEventSurfaces.AllowFilteringByColumn = False
            rgEventSurfaces.Rebind()
            TryCast(rgEventSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEvenSurfaceShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEventSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEvenSurfaceShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgEventSurfaces)
        End If

        If e.CommandName = "InitInsert" Then
            rgEventSurfaces.AllowFilteringByColumn = False
            ClearFilterExpression(rgEventSurfaces)
            rgEventSurfaces.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgEventSurfaces.ClientSettings.Selecting.AllowRowSelect = False
            rgEventSurfaces.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgEventSurfaces.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgEventSurfaces_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEventSurfaces.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEventSurfaces_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEventSurfaces.ItemInserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEventSurfaces_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEventSurfaces.ItemUpdated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgrelations_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgrelations.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgrelations.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgrelations.EditIndexes.Count > 0 Or rgrelations.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkParRelationShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkParRelationClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkParRelation"), LinkButton)
                lnkinsBtn.Text = "Edit Parent Guardian Relationship : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkParRelationShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkParRelationClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkParRelation"), LinkButton)
                lnkinsBtn.Text = "Add Relation"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")

            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgrelations.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbRelationCode As RadTextBox = TryCast(edititem("RELATION_CODE").FindControl("rtbRelationCode"), RadTextBox)
                    rtbRelationCode.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgrelations.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbRelationCode As RadTextBox = TryCast(edititem("RELATION_CODE").FindControl("rtbRelationCode"), RadTextBox)
                    rtbRelationCode.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If
    End Sub

    Protected Sub rgrelations_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgrelations.ItemCommand
        Dim cbDuplicate As CheckBox = DirectCast(e.Item.FindControl("cbDuplicate"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsRelationCodes.InsertParameters("ALLOW_DUPLICATE_FLAG").DefaultValue = IIf(cbDuplicate.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsRelationCodes.UpdateParameters("ALLOW_DUPLICATE_FLAG").DefaultValue = IIf(cbDuplicate.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Relation = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PAR_GUA_REL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Relation = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgrelations.AllowFilteringByColumn = True
            ClearFilterExpression(rgrelations)
            rgrelations.Rebind()
            TryCast(rgrelations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkParRelationShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgrelations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkParRelationShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgrelations.AllowFilteringByColumn = False
            rgrelations.Rebind()
            TryCast(rgrelations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkParRelationShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgrelations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkParRelationShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgrelations)
        End If

        If e.CommandName = "InitInsert" Then
            rgrelations.AllowFilteringByColumn = False
            ClearFilterExpression(rgrelations)
            rgrelations.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgrelations.ClientSettings.Selecting.AllowRowSelect = False
            rgrelations.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgrelations.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgrelations_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgrelations.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgrelations_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgrelations.ItemInserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgrelations_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgrelations.ItemUpdated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPositions_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPositions.PreRender
        If rgPositions.AllowFilteringByColumn Then
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPosShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPosShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPositions.AllowFilteringByColumn Then
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPosShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPosShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPosClearFilter"), LinkButton).Visible = False
        End If

        If PositionKey = "" Then
            If rgPositions.MasterTableView.Items.Count <> 0 And rgPositions.SelectedIndexes.Count = 0 And rgPositions.EditIndexes.Count = 0 And Not rgPositions.MasterTableView.IsItemInserted Then
                rgPositions.SelectedIndexes.Add(0)
                rgPositions.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgPositions.MasterTableView.FindItemByKeyValue("SPORT_POS_ID", Convert.ToInt32(PositionKey)) IsNot Nothing Then
                rgPositions.MasterTableView.FindItemByKeyValue("SPORT_POS_ID", Convert.ToInt32(PositionKey)).Selected = True
            End If
        End If
    End Sub

    Protected Sub edsStudentSports_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsStudentSports.Selecting
        If rgSports.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgSports, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsStudentSports_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsStudentSports.Inserted, edsStudentSports.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            SportKey = DirectCast(e.Entity, ADSGenListSportOnsetModel.STUDENT_SPORTS).SPORT_ID
        End If
    End Sub

    Protected Sub edsTrainerTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTrainerTypes.Selecting
        If rgTrainerTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgTrainerTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsTrainerTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTrainerTypes.Inserted, edsTrainerTypes.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            PosKey = DirectCast(e.Entity, ADSGenListSportOnsetModel.TRAINER_TYPES).ATH_TRAIN_TYP_ID
        End If
    End Sub

    Protected Sub rgTrainerTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTrainerTypes.PreRender
        If PosKey = "" Then
            If rgTrainerTypes.MasterTableView.Items.Count <> 0 And rgTrainerTypes.SelectedIndexes.Count = 0 And rgTrainerTypes.EditIndexes.Count = 0 And Not rgTrainerTypes.MasterTableView.IsItemInserted Then
                rgTrainerTypes.SelectedIndexes.Add(0)
                rgTrainerTypes.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgTrainerTypes.MasterTableView.FindItemByKeyValue("ATH_TRAIN_TYP_ID", Convert.ToInt32(PosKey)) IsNot Nothing Then
                rgTrainerTypes.MasterTableView.FindItemByKeyValue("ATH_TRAIN_TYP_ID", Convert.ToInt32(PosKey)).Selected = True
            End If
        End If

        If rgTrainerTypes.EditIndexes.Count > 0 Then
            rgTrainerTypes.EditItems(0).Selected = True
        End If


        If rgTrainerTypes.AllowFilteringByColumn Then
            TryCast(rgTrainerTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTranShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTrainerTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTranShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTrainerTypes.AllowFilteringByColumn Then
            TryCast(rgTrainerTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTranShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTrainerTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTranShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTrainerTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTranClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub edsScholarships_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsScholarships.Selecting
        If rgScholarship.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgScholarship, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsScholarships_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsScholarships.Inserted, edsScholarships.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Scholarship = DirectCast(e.Entity, ADSGenListSportOnsetModel.SCHOLARSHIPS).SCHLOR_ID
        End If
    End Sub

    Protected Sub rgScholarship_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgScholarship.PreRender
        If Scholarship = "" Then
            If rgScholarship.MasterTableView.Items.Count <> 0 And rgScholarship.SelectedIndexes.Count = 0 And rgScholarship.EditIndexes.Count = 0 And Not rgScholarship.MasterTableView.IsItemInserted Then
                rgScholarship.SelectedIndexes.Add(0)
                rgScholarship.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgScholarship.MasterTableView.FindItemByKeyValue("SCHLOR_ID", Convert.ToInt32(Scholarship)) IsNot Nothing Then
                rgScholarship.MasterTableView.FindItemByKeyValue("SCHLOR_ID", Convert.ToInt32(Scholarship)).Selected = True
            End If
        End If

        If rgScholarship.EditIndexes.Count > 0 Then
            rgScholarship.EditItems(0).Selected = True
        End If

        If rgScholarship.AllowFilteringByColumn Then
            TryCast(rgScholarship.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgScholarship.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgScholarship.AllowFilteringByColumn Then
            TryCast(rgScholarship.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgScholarship.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgScholarship.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsSeverities_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSeverities.Selecting
        If rgSeverities.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgSeverities, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsSeverities_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSeverities.Inserted, edsSeverities.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Severtiy = DirectCast(e.Entity, ADSGenListSportOnsetModel.INJURY_SEVERITIES).INJ_SEVERITY_ID
        End If
    End Sub

    Protected Sub rgSeverities_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSeverities.PreRender
        If Severtiy = "" Then
            If rgSeverities.MasterTableView.Items.Count <> 0 And rgSeverities.SelectedIndexes.Count = 0 And rgSeverities.EditIndexes.Count = 0 And Not rgSeverities.MasterTableView.IsItemInserted Then
                rgSeverities.SelectedIndexes.Add(0)
                rgSeverities.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgSeverities.MasterTableView.FindItemByKeyValue("INJ_SEVERITY_ID", Convert.ToInt32(Severtiy)) IsNot Nothing Then
                rgSeverities.MasterTableView.FindItemByKeyValue("INJ_SEVERITY_ID", Convert.ToInt32(Severtiy)).Selected = True
            End If
        End If

        If rgSeverities.EditIndexes.Count > 0 Then
            rgSeverities.EditItems(0).Selected = True
        End If

        If rgSeverities.AllowFilteringByColumn Then
            TryCast(rgSeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeverityShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeverityShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSeverities.AllowFilteringByColumn Then
            TryCast(rgSeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeverityShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeverityShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeverityClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsActions_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsActions.Selecting
        If rgActions.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgActions, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsActions_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsActions.Inserted, edsActions.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Actions = DirectCast(e.Entity, ADSGenListSportOnsetModel.INJURY_ACTIONS).INJ_ACTION_ID
        End If
    End Sub

    Protected Sub rgActions_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgActions.PreRender
        If Actions = "" Then
            If rgActions.MasterTableView.Items.Count <> 0 And rgActions.SelectedIndexes.Count = 0 And rgActions.EditIndexes.Count = 0 And Not rgActions.MasterTableView.IsItemInserted Then
                rgActions.SelectedIndexes.Add(0)
                rgActions.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgActions.MasterTableView.FindItemByKeyValue("INJ_ACTION_ID", Convert.ToInt32(Actions)) IsNot Nothing Then
                rgActions.MasterTableView.FindItemByKeyValue("INJ_ACTION_ID", Convert.ToInt32(Actions)).Selected = True
            End If
        End If

        If rgActions.EditIndexes.Count > 0 Then
            rgActions.EditItems(0).Selected = True
        End If

        If rgActions.AllowFilteringByColumn Then
            TryCast(rgActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActionShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActionShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgActions.AllowFilteringByColumn Then
            TryCast(rgActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActionShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActionShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActionClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsMechanisms_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsMechanisms.Selecting
        If rgMechanisms.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgMechanisms, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsMechanisms_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsMechanisms.Inserted, edsMechanisms.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Mechanisms = DirectCast(e.Entity, ADSGenListSportOnsetModel.INJURY_MECHANISMS).MECHANISM_ID
        End If
    End Sub

    Protected Sub rgMechanisms_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgMechanisms.PreRender
        If Mechanisms = "" Then
            If rgMechanisms.MasterTableView.Items.Count <> 0 And rgMechanisms.SelectedIndexes.Count = 0 And rgMechanisms.EditIndexes.Count = 0 And Not rgMechanisms.MasterTableView.IsItemInserted Then
                rgMechanisms.SelectedIndexes.Add(0)
                rgMechanisms.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgMechanisms.MasterTableView.FindItemByKeyValue("MECHANISM_ID", Convert.ToInt32(Mechanisms)) IsNot Nothing Then
                rgMechanisms.MasterTableView.FindItemByKeyValue("MECHANISM_ID", Convert.ToInt32(Mechanisms)).Selected = True
            End If
        End If

        If rgMechanisms.EditIndexes.Count > 0 Then
            rgMechanisms.EditItems(0).Selected = True
        End If

        If rgMechanisms.AllowFilteringByColumn Then
            TryCast(rgMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMechanismShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMechanismShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgMechanisms.AllowFilteringByColumn Then
            TryCast(rgMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMechanismShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMechanismShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMechanismClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsOnSet_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsOnSet.Selecting
        If rgOnSet.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgOnSet, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsOnSet_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsOnSet.Inserted, edsOnSet.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Onset = DirectCast(e.Entity, ADSGenListSportOnsetModel.INJURY_ONSET).ONSET_ID
        End If
    End Sub

    Protected Sub rgOnSet_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgOnSet.PreRender
        If Onset = "" Then
            If rgOnSet.MasterTableView.Items.Count <> 0 And rgOnSet.SelectedIndexes.Count = 0 And rgOnSet.EditIndexes.Count = 0 And Not rgOnSet.MasterTableView.IsItemInserted Then
                rgOnSet.SelectedIndexes.Add(0)
                rgOnSet.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgOnSet.MasterTableView.FindItemByKeyValue("ONSET_ID", Convert.ToInt32(Onset)) IsNot Nothing Then
                rgOnSet.MasterTableView.FindItemByKeyValue("ONSET_ID", Convert.ToInt32(Onset)).Selected = True
            End If
        End If

        If rgOnSet.EditIndexes.Count > 0 Then
            rgOnSet.EditItems(0).Selected = True
        End If

        If rgOnSet.AllowFilteringByColumn Then
            TryCast(rgOnSet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnSetShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOnSet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnSetShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgOnSet.AllowFilteringByColumn Then
            TryCast(rgOnSet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnSetShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgOnSet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnSetShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOnSet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnSetClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsLevels_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsLevels.Selecting
        If rgLevels.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgLevels, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsLevels_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsLevels.Inserted, edsLevels.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Levels = DirectCast(e.Entity, ADSGenListLevelParentGuardModel.ATHLETE_LEVELS).LEVEL_ID
        End If
    End Sub

    Protected Sub rgLevels_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgLevels.PreRender
        If Levels = "" Then
            If rgLevels.MasterTableView.Items.Count <> 0 And rgLevels.SelectedIndexes.Count = 0 And rgLevels.EditIndexes.Count = 0 And Not rgLevels.MasterTableView.IsItemInserted Then
                rgLevels.SelectedIndexes.Add(0)
                rgLevels.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgLevels.MasterTableView.FindItemByKeyValue("LEVEL_ID", Convert.ToInt32(Levels)) IsNot Nothing Then
                rgLevels.MasterTableView.FindItemByKeyValue("LEVEL_ID", Convert.ToInt32(Levels)).Selected = True
            End If
        End If

        If rgLevels.EditIndexes.Count > 0 Then
            rgLevels.EditItems(0).Selected = True
        End If

        If rgLevels.AllowFilteringByColumn Then
            TryCast(rgLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLevelShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLevelShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgLevels.AllowFilteringByColumn Then
            TryCast(rgLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLevelShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLevelShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLevelClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsActivities_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsActivities.Selecting
        If rgActivities.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgActivities, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsActivities_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsActivities.Inserted, edsActivities.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Activity = DirectCast(e.Entity, ADSGenListLevelParentGuardModel.SPORTS_ACTIVITIES).ACTIVITY_ID
        End If
    End Sub

    Protected Sub rgActivities_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgActivities.PreRender
        If Activity = "" Then
            If rgActivities.MasterTableView.Items.Count <> 0 And rgActivities.SelectedIndexes.Count = 0 And rgActivities.EditIndexes.Count = 0 And Not rgActivities.MasterTableView.IsItemInserted Then
                rgActivities.SelectedIndexes.Add(0)
                rgActivities.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgActivities.MasterTableView.FindItemByKeyValue("ACTIVITY_ID", Convert.ToInt32(Activity)) IsNot Nothing Then
                rgActivities.MasterTableView.FindItemByKeyValue("ACTIVITY_ID", Convert.ToInt32(Activity)).Selected = True
            End If
        End If

        If rgActivities.EditIndexes.Count > 0 Then
            rgActivities.EditItems(0).Selected = True
        End If

        If rgActivities.AllowFilteringByColumn Then
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActivitiesShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActivitiesShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgActivities.AllowFilteringByColumn Then
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActivitiesShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActivitiesShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkActivitiesClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsSeasons_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSeasons.Selecting
        If rgSeasons.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgSeasons, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsSeasons_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSeasons.Inserted, edsSeasons.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Season = DirectCast(e.Entity, ADSGenListLevelParentGuardModel.SPORTS_SEASONS).SPORT_SEASON_ID
        End If
    End Sub

    Protected Sub rgSeasons_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSeasons.PreRender
        If Season = "" Then
            If rgSeasons.MasterTableView.Items.Count <> 0 And rgSeasons.SelectedIndexes.Count = 0 And rgSeasons.EditIndexes.Count = 0 And Not rgSeasons.MasterTableView.IsItemInserted Then
                rgSeasons.SelectedIndexes.Add(0)
                rgSeasons.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgSeasons.MasterTableView.FindItemByKeyValue("SPORT_SEASON_ID", Convert.ToInt32(Season)) IsNot Nothing Then
                rgSeasons.MasterTableView.FindItemByKeyValue("SPORT_SEASON_ID", Convert.ToInt32(Season)).Selected = True
            End If
        End If

        If rgSeasons.EditIndexes.Count > 0 Then
            rgSeasons.EditItems(0).Selected = True
        End If

        If rgSeasons.AllowFilteringByColumn Then
            TryCast(rgSeasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeasonsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSeasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeasonsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSeasons.AllowFilteringByColumn Then
            TryCast(rgSeasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeasonsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSeasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeasonsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSeasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSeasonsClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsEnvironments_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEnvironments.Selecting
        If rgEnvironments.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgEnvironments, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsEnvironments_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEnvironments.Inserted, edsEnvironments.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Environment = DirectCast(e.Entity, ADSGenListLevelParentGuardModel.SPORTS_ENVIRONMENTS).SPORT_ENVIRON_ID
        End If
    End Sub

    Protected Sub rgEnvironments_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEnvironments.PreRender
        If Environment = "" Then
            If rgEnvironments.MasterTableView.Items.Count <> 0 And rgEnvironments.SelectedIndexes.Count = 0 And rgEnvironments.EditIndexes.Count = 0 And Not rgEnvironments.MasterTableView.IsItemInserted Then
                rgEnvironments.SelectedIndexes.Add(0)
                rgEnvironments.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgEnvironments.MasterTableView.FindItemByKeyValue("SPORT_ENVIRON_ID", Convert.ToInt32(Environment)) IsNot Nothing Then
                rgEnvironments.MasterTableView.FindItemByKeyValue("SPORT_ENVIRON_ID", Convert.ToInt32(Environment)).Selected = True
            End If
        End If

        If rgEnvironments.EditIndexes.Count > 0 Then
            rgEnvironments.EditItems(0).Selected = True
        End If

        If rgEnvironments.AllowFilteringByColumn Then
            TryCast(rgEnvironments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEnvironmentShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEnvironments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEnvironmentShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEnvironments.AllowFilteringByColumn Then
            TryCast(rgEnvironments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEnvironmentShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEnvironments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEnvironmentShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEnvironments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEnvironmentClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsSurfaces_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSurfaces.Selecting
        If rgSurfaces.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgSurfaces, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsSurfaces_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSurfaces.Inserted, edsSurfaces.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Surface = DirectCast(e.Entity, ADSGenListLevelParentGuardModel.GROUND_SURFACES).GROUND_SURFACE_ID
        End If
    End Sub

    Protected Sub rgSurfaces_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSurfaces.PreRender
        If Surface = "" Then
            If rgSurfaces.MasterTableView.Items.Count <> 0 And rgSurfaces.SelectedIndexes.Count = 0 And rgSurfaces.EditIndexes.Count = 0 And Not rgSurfaces.MasterTableView.IsItemInserted Then
                rgSurfaces.SelectedIndexes.Add(0)
                rgSurfaces.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgSurfaces.MasterTableView.FindItemByKeyValue("GROUND_SURFACE_ID", Convert.ToInt32(Surface)) IsNot Nothing Then
                rgSurfaces.MasterTableView.FindItemByKeyValue("GROUND_SURFACE_ID", Convert.ToInt32(Surface)).Selected = True
            End If
        End If

        If rgSurfaces.EditIndexes.Count > 0 Then
            rgSurfaces.EditItems(0).Selected = True
        End If

        If rgSurfaces.AllowFilteringByColumn Then
            TryCast(rgSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSurfaceShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSurfaceShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSurfaces.AllowFilteringByColumn Then
            TryCast(rgSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSurfaceShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSurfaceShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSurfaceClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsEventSurfaces_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEventSurfaces.Selecting
        If rgEventSurfaces.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgEventSurfaces, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsEventSurfaces_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEventSurfaces.Inserted, edsEventSurfaces.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            ESurface = DirectCast(e.Entity, ADSGenListLevelParentGuardModel.SPORT_EVENT_SURFACES).SPORT_EVENT_SUR_ID
        End If
    End Sub

    Protected Sub rgEventSurfaces_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEventSurfaces.PreRender
        If ESurface = "" Then
            If rgEventSurfaces.MasterTableView.Items.Count <> 0 And rgEventSurfaces.SelectedIndexes.Count = 0 And rgEventSurfaces.EditIndexes.Count = 0 And Not rgEventSurfaces.MasterTableView.IsItemInserted Then
                rgEventSurfaces.SelectedIndexes.Add(0)
                rgEventSurfaces.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgEventSurfaces.MasterTableView.FindItemByKeyValue("SPORT_EVENT_SUR_ID", Convert.ToInt32(ESurface)) IsNot Nothing Then
                rgEventSurfaces.MasterTableView.FindItemByKeyValue("SPORT_EVENT_SUR_ID", Convert.ToInt32(ESurface)).Selected = True
            End If
        End If

        If rgEventSurfaces.EditIndexes.Count > 0 Then
            rgEventSurfaces.EditItems(0).Selected = True
        End If

        If rgEventSurfaces.AllowFilteringByColumn Then
            TryCast(rgEventSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEvenSurfaceShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEventSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEvenSurfaceShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEventSurfaces.AllowFilteringByColumn Then
            TryCast(rgEventSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEvenSurfaceShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEventSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEvenSurfaceShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEventSurfaces.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEvenSurfaceClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsRelationCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRelationCodes.Selecting
        If rgrelations.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgrelations, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsRelationCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRelationCodes.Inserted, edsRelationCodes.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Relation = DirectCast(e.Entity, ADSGenListLevelParentGuardModel.PARENT_GUARD_RELATIONS).PAR_GUA_REL_ID
        End If
    End Sub

    Protected Sub rgrelations_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgrelations.PreRender
        If Relation = "" Then
            If rgrelations.MasterTableView.Items.Count <> 0 And rgrelations.SelectedIndexes.Count = 0 And rgrelations.EditIndexes.Count = 0 And Not rgrelations.MasterTableView.IsItemInserted Then
                rgrelations.SelectedIndexes.Add(0)
                rgrelations.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgrelations.MasterTableView.FindItemByKeyValue("PAR_GUA_REL_ID", Convert.ToInt32(Relation)) IsNot Nothing Then
                rgrelations.MasterTableView.FindItemByKeyValue("PAR_GUA_REL_ID", Convert.ToInt32(Relation)).Selected = True
            End If
        End If

        If rgrelations.EditIndexes.Count > 0 Then
            rgrelations.EditItems(0).Selected = True
        End If

        If rgrelations.AllowFilteringByColumn Then
            TryCast(rgrelations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkParRelationShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgrelations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkParRelationShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgrelations.AllowFilteringByColumn Then
            TryCast(rgrelations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkParRelationShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgrelations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkParRelationShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgrelations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkParRelationClearFilter"), LinkButton).Visible = False
        End If
    End Sub



    Protected Sub rtsGeneralList_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsGeneralList.TabClick

        If rtsGeneralList.SelectedIndex = 1 Then
            rgTrainerTypes.DataSourceID = "edsTrainerTypes"
            rgTrainerTypes.Rebind()

        ElseIf rtsGeneralList.SelectedIndex = 2 Then
            rgScholarship.DataSourceID = "edsScholarships"
            rgScholarship.Rebind()

        ElseIf rtsGeneralList.SelectedIndex = 3 Then
            rgSeverities.DataSourceID = "edsSeverities"
            rgSeverities.Rebind()

        ElseIf rtsGeneralList.SelectedIndex = 4 Then
            rgActions.DataSourceID = "edsActions"
            rgActions.Rebind()

        ElseIf rtsGeneralList.SelectedIndex = 5 Then
            rgMechanisms.DataSourceID = "edsMechanisms"
            rgMechanisms.Rebind()

        ElseIf rtsGeneralList.SelectedIndex = 6 Then
            rgOnSet.DataSourceID = "edsOnSet"
            rgOnSet.Rebind()

        ElseIf rtsGeneralList.SelectedIndex = 7 Then
            rgLevels.DataSourceID = "edsLevels"
            rgLevels.Rebind()

        ElseIf rtsGeneralList.SelectedIndex = 8 Then
            rgActivities.DataSourceID = "edsActivities"
            rgActivities.Rebind()

        ElseIf rtsGeneralList.SelectedIndex = 9 Then
            rgSeasons.DataSourceID = "edsSeasons"
            rgSeasons.Rebind()

        ElseIf rtsGeneralList.SelectedIndex = 10 Then
            rgEnvironments.DataSourceID = "edsEnvironments"
            rgEnvironments.Rebind()

        ElseIf rtsGeneralList.SelectedIndex = 11 Then
            rgSurfaces.DataSourceID = "edsSurfaces"
            rgSurfaces.Rebind()

        ElseIf rtsGeneralList.SelectedIndex = 12 Then
            rgEventSurfaces.DataSourceID = "edsEventSurfaces"
            rgEventSurfaces.Rebind()

        ElseIf rtsGeneralList.SelectedIndex = 13 Then
            rgrelations.DataSourceID = "edsRelationCodes"
            rgrelations.Rebind()

        ElseIf rtsGeneralList.SelectedIndex = 14 Then
            rgConcussion.DataSourceID = "edsConcussion"
            rgConcussion.Rebind()
        ElseIf rtsGeneralList.SelectedIndex = 15 Then
            rgNutritionVisitReasons.DataSourceID = "SDSNutritionVisitReasons"
            rgNutritionVisitReasons.Rebind()
        ElseIf rtsGeneralList.SelectedIndex = 16 Then
            rgTeamEventContext.DataSourceID = "sdsTeamEventContext"
            rgTeamEventContext.Rebind()
            rgTeamEventContextRoles.DataSourceID = "sdsContextRoles"
            rgTeamEventContextRoles.Rebind()
            rgTeamEventContextTypes.DataSourceID = "sdsTeamEventContextTypes"
            rgTeamEventContextTypes.Rebind()
        ElseIf rtsGeneralList.SelectedIndex = 17 Then
            rgTeamEventTypes.DataSourceID = "SDSTeamEventTypes"
            rgTeamEventTypes.Rebind()
            rgTeamEventTypesContext.DataSourceID = "SDSTeamEventTypesContext"
            rgTeamEventTypesContext.Rebind()
        End If

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgSports.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgSports.MasterTableView.GetColumn("DATALYS_REPORTING_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgSports.MasterTableView.GetColumn("DATALYS_SPORT_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgPositions.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgPositions.MasterTableView.GetColumn("SPORT_POS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgPositions.MasterTableView.GetColumn("POSITION_CATEGORIES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgTrainerTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgScholarship.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgSeverities.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgActions.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgMechanisms.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgOnSet.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgLevels.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgActivities.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgSeasons.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgEnvironments.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgSurfaces.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgEventSurfaces.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgEventSurfaces.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgEventSurfaces.MasterTableView.GetColumn("DATALYS_REPORTING_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgEventSurfaces.MasterTableView.GetColumn("DATALYS_SURFACE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgrelations.MasterTableView.GetColumn("RELATION_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgrelations.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgrelations.MasterTableView.GetColumn("ALLOW_DUPLICATE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgConcussion.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgConcussion.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgConcussion.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        If rgNutritionVisitReasons.MasterTableView.GetColumn("DX_CODE").CurrentFilterValue = "" Then
            rgNutritionVisitReasons.MasterTableView.GetColumn("DX_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgNutritionVisitReasons.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgNutritionVisitReasons.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        rgTeamEventContext.MasterTableView.GetColumn("context_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTeamEventContext.MasterTableView.GetColumn("description").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgTeamEventContextRoles.MasterTableView.GetColumn("port_role").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTeamEventContextRoles.MasterTableView.GetColumn("description").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgTeamEventContextTypes.MasterTableView.GetColumn("event_type_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTeamEventContextTypes.MasterTableView.GetColumn("description").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTeamEventContextTypes.MasterTableView.GetColumn("display_flag").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTeamEventContextTypes.MasterTableView.GetColumn("travel_flag").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTeamEventContextTypes.MasterTableView.GetColumn("covid_19_flag").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTeamEventContextTypes.MasterTableView.GetColumn("default_duration").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo

        rgTeamEventTypes.MasterTableView.GetColumn("event_type_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTeamEventTypes.MasterTableView.GetColumn("description").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTeamEventTypes.MasterTableView.GetColumn("display_flag").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTeamEventTypes.MasterTableView.GetColumn("travel_flag").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTeamEventTypes.MasterTableView.GetColumn("covid_19_flag").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTeamEventTypes.MasterTableView.GetColumn("default_duration").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo

        rgTeamEventTypesContext.MasterTableView.GetColumn("context_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTeamEventTypesContext.MasterTableView.GetColumn("description").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTeamEventTypesContext.MasterTableView.GetColumn("attendance_req_flag").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rgConcussion_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgConcussion.ItemCommand
        Dim cbConcDispFlag As CheckBox = DirectCast(e.Item.FindControl("cbConcDispFlag"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsConcussion.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbConcDispFlag.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsConcussion.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbConcDispFlag.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Concussion = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CON_SYM_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Concussion = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgConcussion.AllowFilteringByColumn = True
            ClearFilterExpression(rgConcussion)
            rgConcussion.Rebind()
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConcussionShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConcussionShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgConcussion.AllowFilteringByColumn = False
            rgConcussion.Rebind()
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConcussionShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConcussionShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgConcussion)
        End If

        If e.CommandName = "InitInsert" Then
            rgConcussion.AllowFilteringByColumn = False
            ClearFilterExpression(rgConcussion)
            rgConcussion.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgConcussion.ClientSettings.Selecting.AllowRowSelect = False
            rgConcussion.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgConcussion.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgConcussion_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgConcussion.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgConcussion.EditIndexes.Count > 0 Or rgConcussion.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkConcussionShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkConcussionClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkConcussion"), LinkButton)
                lnkinsBtn.Text = "Edit Concussion Symptoms Questions : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkConcussionShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkConcussionClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkConcussion"), LinkButton)
                lnkinsBtn.Text = "Add Concussion Symptoms Questions"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgConcussion.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbDescription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDescription"), RadTextBox)
                    rtbDescription.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgConcussion.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbdisplayseq As RadTextBox = TryCast(edititem("DISPLAY_SEQ").FindControl("rtbdisplayseq"), RadTextBox)
                    rtbdisplayseq.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgConcussion_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgConcussion.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgConcussion_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgConcussion.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgConcussion_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgConcussion.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgConcussion_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgConcussion.PreRender
        If Concussion = "" Then
            If rgConcussion.MasterTableView.Items.Count <> 0 And rgConcussion.SelectedIndexes.Count = 0 And rgConcussion.EditIndexes.Count = 0 And Not rgConcussion.MasterTableView.IsItemInserted Then
                rgConcussion.SelectedIndexes.Add(0)
                rgConcussion.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgConcussion.MasterTableView.FindItemByKeyValue("CON_SYM_ID", Convert.ToInt32(Concussion)) IsNot Nothing Then
                rgConcussion.MasterTableView.FindItemByKeyValue("CON_SYM_ID", Convert.ToInt32(Concussion)).Selected = True
            End If
        End If

        If rgConcussion.EditIndexes.Count > 0 Then
            rgConcussion.EditItems(0).Selected = True
        End If

        If rgConcussion.AllowFilteringByColumn Then
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConcussionShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConcussionShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgConcussion.AllowFilteringByColumn Then
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConcussionShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConcussionShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConcussionClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    Protected Sub rgNutritionVisitReasons_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgNutritionVisitReasons.ItemCommand

        Dim rgNutritionVisitReasons As RadGrid = TryCast(sender, RadGrid)
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            'rgNutritionVisitReasons.Rebind()
            If e.CommandName = "InitInsert" Then
                rgNutritionVisitReasons.MasterTableView.InsertItemPageIndexAction = GridInsertItemPageIndexAction.ShowItemOnFirstPage
            End If
        End If
        Dim NUTRI_VIS_REASON_ID, DESCRIPTION, DX_CODE, PORT_SESSION_ID, MODE, MESSGAE As String
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            If e.CommandName = "PerformInsert" Then
                NUTRI_VIS_REASON_ID = ""
                MODE = "INSERT"
            Else
                NUTRI_VIS_REASON_ID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("NUTRI_VIS_REASON_ID").ToString

                If e.CommandName = "Update" Then
                    MODE = "UPDATE"
                Else
                    MODE = "DELETE"
                    TryCast(sender, RadGrid).EditIndexes.Clear()
                End If
            End If

            If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
                DESCRIPTION = TryCast(edititem.FindControl("rtbDescription"), RadTextBox).Text
                DX_CODE = TryCast(edititem.FindControl("rtbDxCode"), RadTextBox).Text
                Insert_Update_Delete_NutritionVisitReasons(NUTRI_VIS_REASON_ID, DESCRIPTION, DX_CODE, PORT_SESSION_ID, MODE)
            Else
                DESCRIPTION = ""
                DX_CODE = ""
                Insert_Update_Delete_NutritionVisitReasons(NUTRI_VIS_REASON_ID, DESCRIPTION, DX_CODE, PORT_SESSION_ID, MODE)
            End If
        ElseIf e.CommandName = "Edit" Then
            Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
            If TypeOf e.Item Is GridDataItem Then
                Dim lblDxCode As Label = TryCast(item.FindControl("lblDxCode"), Label)
                fname = lblDxCode.Text
            End If
        End If
        If e.CommandName = "ShowFilter" Then
            rgNutritionVisitReasons.AllowFilteringByColumn = True
            ClearFilterExpression(rgNutritionVisitReasons)
            rgNutritionVisitReasons.Rebind()
            TryCast(rgNutritionVisitReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgNutritionVisitReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutShowFilter"), LinkButton).CommandName = "Remove Filter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgNutritionVisitReasons.AllowFilteringByColumn = False
            rgNutritionVisitReasons.Rebind()
            TryCast(rgNutritionVisitReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgNutritionVisitReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgNutritionVisitReasons)
        End If

    End Sub
    Protected Sub rgNutritionVisitReasons_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgNutritionVisitReasons.ItemDataBound
        Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgNutritionVisitReasons As RadGrid = TryCast(sender, RadGrid)
        Dim cmdItem As GridCommandItem = DirectCast(rgNutritionVisitReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            item = TryCast(e.Item, GridDataItem)
            rgNutritionVisitReasons = TryCast(sender, RadGrid)
            cmdItem = DirectCast(rgNutritionVisitReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.Item.IsInEditMode Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkNutInsert"), LinkButton)
                lnkinsBtn.Text = "Edit Nutrition Visit Reason :" + fname
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "none")
            Else
                TryCast(item("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete the {0} details?');", TryCast(item.FindControl("lblDxCode"), Label).Text)
            End If
            Dim imgEdit As ImageButton = TryCast(item("EditCommandColumn").Controls(0), ImageButton)
            If imgEdit.CommandName = "Edit" And rgNutritionVisitReasons.EditIndexes.Count > 0 Then
                imgEdit.OnClientClick = String.Format("return confirm('Do you want to close without save ?');")
            End If
            If imgEdit.CommandName = "Update" And rgNutritionVisitReasons.EditIndexes.Count > 0 And rgNutritionVisitReasons.MasterTableView.IsItemInserted Then
                rgNutritionVisitReasons.MasterTableView.IsItemInserted = False
            End If
            If rgNutritionVisitReasons.EditIndexes.Count > 0 Or rgNutritionVisitReasons.MasterTableView.IsItemInserted Then
                Dim ImageButton As ImageButton = DirectCast(e.Item.FindControl("btnDelete"), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(item("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            If e.Item.OwnerTableView.IsItemInserted Then
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkNutInsert"), LinkButton)
                lnkinsBtn.Text = "Add Nutrition Visit Reason"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "none")
                If imgEdit.CommandName = "Update" And rgNutritionVisitReasons.EditIndexes.Count > 0 And rgNutritionVisitReasons.MasterTableView.IsItemInserted Then
                    rgNutritionVisitReasons.MasterTableView.IsItemInserted = False
                    If e.Item.IsInEditMode Then
                        DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                        Dim lnkinsBtnn As LinkButton = DirectCast(cmdItem.FindControl("lnkNutInsert"), LinkButton)
                        lnkinsBtnn.Text = "Edit Nutrition Visit Reason :"
                        lnkinsBtnn.Style.Add("Cursor", "none")
                    End If
                End If
            End If
        End If
    End Sub
    Protected Sub rgNutritionVisitReasons_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgNutritionVisitReasons.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgNutritionVisitReasons.AllowFilteringByColumn Then
                TryCast(rgNutritionVisitReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgNutritionVisitReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgNutritionVisitReasons.AllowFilteringByColumn Then
                TryCast(rgNutritionVisitReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgNutritionVisitReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgNutritionVisitReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub
    Protected Sub Insert_Update_Delete_NutritionVisitReasons(ByVal NUTRI_VIS_REASON_ID As String, ByVal DESCRIPTION As String, ByVal DX_CODE As String, ByVal PORT_SESSION_ID As String, ByVal MODE As String)
        Try
            Dim NutVisitId As New OracleParameter
            Dim ErrMsg As OracleParameter
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand("NUTRITION_PKG.MNG_NUTRI_VIS_REASON", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            NutVisitId = New OracleParameter("P_NUTRI_VIS_REASON_ID", OracleType.Number, 10)
            NutVisitId.Direction = ParameterDirection.InputOutput
            If MODE = "UPDATE" Or MODE = "DELETE" Then
                NutVisitId.Value = NUTRI_VIS_REASON_ID
            Else
                NutVisitId.Value = DBNull.Value
            End If
            cmd.Parameters.Add(NutVisitId)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 50).Value = DESCRIPTION
            cmd.Parameters.Add("P_DX_CODE", OracleType.VarChar, 10).Value = DX_CODE
            cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.Number, 10).Value = DBNull.Value
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = MODE
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                rampGeneralLists.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            Else
                ErrMsg.Value = ""
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in saving Nutrition Visit Reason")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    ''Team Event Context - Start
    Protected Sub rgTeamEventContext_PreRender(ByVal sender As Object, ByVal e As EventArgs) Handles rgTeamEventContext.PreRender
        If TeamEventContext = "" Then
            If rgTeamEventContext.MasterTableView.Items.Count <> 0 And rgTeamEventContext.SelectedIndexes.Count = 0 And Not rgTeamEventContext.MasterTableView.IsItemInserted Then
                rgTeamEventContext.SelectedIndexes.Add(0)
                rgTeamEventContext.MasterTableView.Items(0).Selected = True
                rgTeamEventContext.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgTeamEventContext.MasterTableView.FindItemByKeyValue("TEAM_EVENT_CONT_ID", Convert.ToDecimal(TeamEventContext)) IsNot Nothing Then
                rgTeamEventContext.MasterTableView.FindItemByKeyValue("TEAM_EVENT_CONT_ID", Convert.ToDecimal(TeamEventContext)).Selected = True
                rgTeamEventContext.MasterTableView.FindItemByKeyValue("TEAM_EVENT_CONT_ID", Convert.ToDecimal(TeamEventContext)).FireCommandEvent("RowClick", "")
            End If
        End If
        If rgTeamEventContext.MasterTableView.IsItemInserted Or rgTeamEventContext.MasterTableView.Items.Count = 0 Then
            rgTeamEventContextRoles.Rebind()
            rgTeamEventContextTypes.Rebind()
        End If

        If rgTeamEventContext.EditItems.Count <> 0 Then
            rgTeamEventContext.SelectedIndexes.Add(rgTeamEventContext.EditItems.Item(0).ItemIndex)
            rgTeamEventContext.MasterTableView.Items(rgTeamEventContext.EditItems.Item(0).ItemIndex).Selected = True
            rgTeamEventContext.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgTeamEventContext.AllowFilteringByColumn Then
                TryCast(rgTeamEventContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnktmevntcontShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgTeamEventContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnktmevntcontShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgTeamEventContext.AllowFilteringByColumn Then
                TryCast(rgTeamEventContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnktmevntcontShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgTeamEventContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnktmevntcontShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgTeamEventContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnktmevntcontClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgTeamEventContext_ItemDataBound(ByVal sender As Object, ByVal e As GridItemEventArgs) Handles rgTeamEventContext.ItemDataBound
        Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgTeamEventContext As RadGrid = TryCast(sender, RadGrid)
        Dim cmdItem As GridCommandItem = DirectCast(rgTeamEventContext.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            item = TryCast(e.Item, GridDataItem)
            rgTeamEventContext = TryCast(sender, RadGrid)
            cmdItem = DirectCast(rgTeamEventContext.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.Item.IsInEditMode Then
                DirectCast(cmdItem.FindControl("imgAddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkTmEvntContInsert"), LinkButton)
                lnkinsBtn.Text = "Edit Context : " + DataBinder.Eval(e.Item.DataItem, "context_code").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "none")
            Else
                TryCast(item("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Team Event Contexts - {0} ?');", TryCast(item.FindControl("lblContextCode"), Label).Text)
            End If
            Dim imgEdit As ImageButton = TryCast(item("EditCommandColumn").Controls(0), ImageButton)
            If imgEdit.CommandName = "Edit" And rgTeamEventContext.EditIndexes.Count > 0 Then
                imgEdit.OnClientClick = String.Format("return confirm('Do you want to close without save ?');")
            End If
            If imgEdit.CommandName = "Update" And rgTeamEventContext.EditIndexes.Count > 0 And rgTeamEventContext.MasterTableView.IsItemInserted Then
                rgTeamEventContext.MasterTableView.IsItemInserted = False
            End If
            If rgTeamEventContext.EditIndexes.Count > 0 Or rgTeamEventContext.MasterTableView.IsItemInserted Then
                Dim ImageButton As ImageButton = DirectCast(e.Item.FindControl("btnDelete"), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(item("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            If rgTeamEventContext.EditIndexes.Count > 0 And e.Item.IsInEditMode Then
                Dim ApptColor As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("color_code").ToString
                TryCast(e.Item.FindControl("rcpTeamEventContextColor"), RadColorPicker).SelectedColor = ColorTranslator.FromHtml(ApptColor)
            End If

            ' Setting color to the background-color for label
            If Not TryCast(e.Item.FindControl("lblcolorcode"), Label) Is Nothing Then
                Dim ApptColor As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("color_code").ToString
                TryCast(e.Item.FindControl("lblcolorcode"), Label).Style.Add("Background-color", ApptColor)
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkTmEvntContInsert"), LinkButton)
                lnkinsBtn.Text = "Add Contexts"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "none")
                If imgEdit.CommandName = "Update" And rgTeamEventContext.EditIndexes.Count > 0 And rgTeamEventContext.MasterTableView.IsItemInserted Then
                    rgTeamEventContext.MasterTableView.IsItemInserted = False
                    If e.Item.IsInEditMode Then
                        DirectCast(cmdItem.FindControl("imgAddNewRecordButton"), Button).Visible = False
                        Dim lnkinsBtnn As LinkButton = DirectCast(cmdItem.FindControl("lnkTmEvntContInsert"), LinkButton)
                        lnkinsBtnn.Text = "Edit Context : " + DataBinder.Eval(e.Item.DataItem, "context_code").ToString
                        lnkinsBtnn.Style.Add("Cursor", "none")
                    End If
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTeamEventContext.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbContextCode As RadTextBox = TryCast(edititem("context_code").FindControl("rtbContextCode"), RadTextBox)
                    rtbContextCode.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTeamEventContext.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim lblCode As Label = TryCast(edititem("context_code").FindControl("lblCode"), Label)
                    Dim rtbDescription As RadTextBox = TryCast(edititem("Description").FindControl("rtbDescription"), RadTextBox)
                    rtbDescription.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub


    Protected Sub rgTeamEventContext_ItemCommand(ByVal sender As Object, ByVal e As GridCommandEventArgs) Handles rgTeamEventContext.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                TeamEventContext = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("TEAM_EVENT_CONT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            TeamEventContext = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgTeamEventContext.MasterTableView.ClearSelectedItems()
            rgTeamEventContext.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "TeamEventContexts"
        End If

        If e.CommandName = "ShowFilter" Then
            rgTeamEventContext.AllowFilteringByColumn = True
            ClearFilterExpression(rgTeamEventContext)
            rgTeamEventContext.Rebind()
            TryCast(rgTeamEventContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgTeamEventContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTeamEventContext.AllowFilteringByColumn = False
            rgTeamEventContext.Rebind()
            TryCast(rgTeamEventContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTeamEventContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTeamEventContext)
            '' While initinsert filter need to off
        ElseIf e.CommandName = "InitInsert" Then
            rgTeamEventContext.AllowFilteringByColumn = False
            ClearFilterExpression(rgTeamEventContext)
            rgTeamEventContext.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "RowClick" Then
            TeamEventContext = ""
            rgTeamEventContextRoles.Rebind()
            rgTeamEventContextTypes.Rebind()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_context_code As String = ""
            Dim l_description As String = ""
            Dim l_color_code As String = ""
            Dim l_team_event_cont_id As String = ""
            Dim l_mode As String = ""
            Dim rcpTeamEventContextColor As RadColorPicker = TryCast(e.Item.FindControl("rcpTeamEventContextColor"), RadColorPicker)

            If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
                rgTeamEventContext.ClientSettings.Selecting.AllowRowSelect = False
                rgTeamEventContext.ClientSettings.EnablePostBackOnRowClick = False
            Else
                rgTeamEventContext.ClientSettings.Selecting.AllowRowSelect = True
                rgTeamEventContext.ClientSettings.EnablePostBackOnRowClick = True
            End If
            If e.CommandName = "PerformInsert" Then
                l_context_code = TryCast(e.Item.FindControl("rtbcontextcode"), RadTextBox).Text
                l_description = TryCast(e.Item.FindControl("rtbDescription"), RadTextBox).Text
                l_color_code = ColorTranslator.ToHtml(rcpTeamEventContextColor.SelectedColor)
                l_team_event_cont_id = ""
                l_mode = "INSERT"

            ElseIf e.CommandName = "Update" Then
                l_context_code = TryCast(e.Item.FindControl("lblCode"), Label).Text
                l_description = TryCast(e.Item.FindControl("rtbDescription"), RadTextBox).Text
                l_color_code = ColorTranslator.ToHtml(rcpTeamEventContextColor.SelectedColor)
                l_team_event_cont_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("TEAM_EVENT_CONT_ID").ToString
                l_mode = "UPDATE"
            Else
                l_context_code = ""
                l_description = ""
                l_color_code = ""
                l_team_event_cont_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("TEAM_EVENT_CONT_ID").ToString
                l_mode = "DELETE"
            End If
            TeamEventContext_Insert_Update(l_context_code, l_description, l_team_event_cont_id, l_color_code, l_mode)
        End If
    End Sub
    Protected Sub TeamEventContext_Insert_Update(ByVal l_context_code As String, ByVal l_description As String, ByVal l_team_event_cont_id As String, ByVal l_color_code As String, ByVal l_mode As String)
        Dim errMsg, Teameventcontextid As New OracleParameter
        Dim query As String = ""
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            query = "DECLARE " &
                         " l_err_point	NUMBER := 0 ; " &
                    " BEGIN " &
                         " If :P_MODE = 'INSERT' THEN " &
                            " l_err_point := 1 ; " &
                             " INSERT INTO team_event_contexts( " &
                                        " context_code " &
                                        " , description " &
                                        " , color_code " &
                             " ) " &
                             " VALUES( " &
                                     " 	:P_CONTEXT_CODE	 " &
                                     " 	, :P_DESCRIPTION " &
                                     " , :P_COLOR_CODE " &
                                    " ) " &
                             " RETURNING team_event_cont_id INTO :P_TEAM_EVENT_CONT_ID ; " &
                        " ELSIF :P_MODE = 'UPDATE' THEN " &
                             " l_err_point := 2 ;" &
                             " 	UPDATE " &
                                     " team_event_contexts " &
                             " 	SET " &
                                     "  description		= :P_DESCRIPTION " &
                                     " , color_code         = :P_COLOR_CODE " &
                             " 	WHERE " &
                                     " team_event_cont_id = :P_TEAM_EVENT_CONT_ID ; " &
                            " ELSIF :P_MODE = 'DELETE' THEN " &
                                 " l_err_point := 3 ; " &
                                        " 	DELETE FROM team_event_contexts WHERE  team_event_cont_id = :P_TEAM_EVENT_CONT_ID ;" &
                            " End IF ; " &
                                        "	:P_MESSAGE:= 'SUCCESS' ;" &
                            " EXCEPTION " &
                            " WHEN OTHERS THEN " &
                                    " 		:P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE TEAM_EVENT_CONTEXTS  ' || SQLERRM ; " &
                            " 	ROLLBACK ; " &
                               " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            Teameventcontextid = New OracleParameter("P_TEAM_EVENT_CONT_ID", OracleType.Number, 10)
            Teameventcontextid.Direction = ParameterDirection.InputOutput
            If l_team_event_cont_id = "" Then
                Teameventcontextid.Value = DBNull.Value
            Else
                Teameventcontextid.Value = l_team_event_cont_id
            End If
            cmd.Parameters.Add(Teameventcontextid)
            cmd.Parameters.Add("P_CONTEXT_CODE", OracleType.VarChar, 20).Value = l_context_code
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = l_description
            cmd.Parameters.Add("P_COLOR_CODE", OracleType.VarChar, 10).Value = l_color_code
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_mode
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If l_mode = "INSERT" Or l_mode = "UPDATE" Then
                    TeamEventContext = Teameventcontextid.Value.ToString
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub


    Protected Sub rgTeamEventContextRoles_PreRender(ByVal sender As Object, ByVal e As EventArgs) Handles rgTeamEventContextRoles.PreRender
        If ContextRoles = "" Then
            If rgTeamEventContextRoles.MasterTableView.Items.Count <> 0 And rgTeamEventContextRoles.SelectedIndexes.Count = 0 And rgTeamEventContextRoles.EditIndexes.Count = 0 And Not rgTeamEventContextRoles.MasterTableView.IsItemInserted Then
                rgTeamEventContextRoles.SelectedIndexes.Add(0)
                rgTeamEventContextRoles.Items(0).Selected = True
            End If
        Else
            If rgTeamEventContextRoles.MasterTableView.FindItemByKeyValue("team_event_cont_role_id", Convert.ToDecimal(ContextRoles)) IsNot Nothing Then
                rgTeamEventContextRoles.MasterTableView.FindItemByKeyValue("team_event_cont_role_id", Convert.ToDecimal(ContextRoles)).Selected = True
            End If
        End If


        If rgTeamEventContextRoles.AllowFilteringByColumn Then
            TryCast(rgTeamEventContextRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContRoleShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTeamEventContextRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContRoleShowFilter"), LinkButton).CommandName = "RemoveFilter"
            TryCast(rgTeamEventContextRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContRoleClearFilter"), LinkButton).Visible = True
        ElseIf Not rgTeamEventContextRoles.AllowFilteringByColumn Then
            TryCast(rgTeamEventContextRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContRoleShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTeamEventContextRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContRoleShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTeamEventContextRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContRoleClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub rgTeamEventContextRoles_ItemDataBound(ByVal sender As Object, ByVal e As GridItemEventArgs) Handles rgTeamEventContextRoles.ItemDataBound
        Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgTeamEventContextRoles As RadGrid = TryCast(sender, RadGrid)
        Dim cmdItem As GridCommandItem = DirectCast(rgTeamEventContextRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            item = TryCast(e.Item, GridDataItem)
            rgTeamEventContextRoles = TryCast(sender, RadGrid)
            cmdItem = DirectCast(rgTeamEventContextRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.Item.IsInEditMode Then
                DirectCast(cmdItem.FindControl("imgAddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkTmEvntContRoleInsert"), LinkButton)
                lnkinsBtn.Text = "Edit Role : " + DataBinder.Eval(e.Item.DataItem, "port_role").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "none")

            Else
                TryCast(item("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete the Team Event Context Role - {0}?');", TryCast(item.FindControl("lblportrole"), Label).Text)
            End If
            Dim imgEdit As ImageButton = TryCast(item("EditCommandColumn").Controls(0), ImageButton)
            If imgEdit.CommandName = "Edit" And rgTeamEventContextRoles.EditIndexes.Count > 0 Then
                imgEdit.OnClientClick = String.Format("return confirm('Do you want to close without save?');")
            End If
            If imgEdit.CommandName = "Update" And rgTeamEventContextRoles.EditIndexes.Count > 0 And rgTeamEventContextRoles.MasterTableView.IsItemInserted Then
                rgTeamEventContextRoles.MasterTableView.IsItemInserted = False
            End If
            If rgTeamEventContextRoles.EditIndexes.Count > 0 Or rgTeamEventContextRoles.MasterTableView.IsItemInserted Then
                Dim ImageButton As ImageButton = DirectCast(e.Item.FindControl("btnDelete"), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(item("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            If e.Item.OwnerTableView.IsItemInserted Then
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkTmEvntContRoleInsert"), LinkButton)
                lnkinsBtn.Text = "Add Roles"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "none")
                If imgEdit.CommandName = "Update" And rgTeamEventContextRoles.EditIndexes.Count > 0 And rgTeamEventContextRoles.MasterTableView.IsItemInserted Then
                    rgTeamEventContextRoles.MasterTableView.IsItemInserted = False
                    If e.Item.IsInEditMode Then
                        DirectCast(cmdItem.FindControl("imgAddNewRecordButton"), Button).Visible = False
                        Dim lnkinsBtnn As LinkButton = DirectCast(cmdItem.FindControl("lnkTmEvntContRoleInsert"), LinkButton)
                        lnkinsBtnn.Text = "Edit Roles :"
                        lnkinsBtnn.Style.Add("Cursor", "none")
                    End If
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTeamEventContextRoles.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbPortalroles As RadComboBox = TryCast(edititem("port_role").FindControl("rcbPortalroles"), RadComboBox)
                    rcbPortalroles.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTeamEventContextRoles.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbPortalroles As RadComboBox = TryCast(edititem("port_role").FindControl("rcbPortalroles"), RadComboBox)
                    rcbPortalroles.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

        End If
    End Sub

    Protected Sub rgTeamEventContextRoles_ItemCommand(ByVal sender As Object, ByVal e As GridCommandEventArgs) Handles rgTeamEventContextRoles.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ContextRoles = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("team_event_cont_role_id").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ContextRoles = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgTeamEventContextRoles.MasterTableView.ClearSelectedItems()
            rgTeamEventContextRoles.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "TeamEventContextRoles"
        End If

        If e.CommandName = "ShowFilter" Then
            rgTeamEventContextRoles.AllowFilteringByColumn = True
            ClearFilterExpression(rgTeamEventContextRoles)
            rgTeamEventContextRoles.Rebind()
            TryCast(rgTeamEventContextRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContRoleShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgTeamEventContextRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContRoleShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTeamEventContextRoles.AllowFilteringByColumn = False
            rgTeamEventContextRoles.Rebind()
            TryCast(rgTeamEventContextRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContRoleShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTeamEventContextRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContRoleShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTeamEventContextRoles)
        ElseIf e.CommandName = "InitInsert" Then
            rgTeamEventContextRoles.AllowFilteringByColumn = False
            ClearFilterExpression(rgTeamEventContextRoles)
            rgTeamEventContextRoles.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Then
            sdsPortRoleCombo.SelectParameters.Item("P_PORT_ROLE_ID").DefaultValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("port_role_id").ToString
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_port_role_id As String = ""
            Dim l_team_event_cont_id As String = ""
            Dim l_team_event_cont_role_id As String = ""
            Dim l_mode As String = ""

            If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
                rgTeamEventContext.ClientSettings.Selecting.AllowRowSelect = False
                rgTeamEventContext.ClientSettings.EnablePostBackOnRowClick = False
            Else
                rgTeamEventContext.ClientSettings.Selecting.AllowRowSelect = True
                rgTeamEventContext.ClientSettings.EnablePostBackOnRowClick = True
            End If

            If e.CommandName = "PerformInsert" Then
                l_port_role_id = TryCast(e.Item.FindControl("rcbPortalroles"), RadComboBox).SelectedValue
                l_team_event_cont_id = rgTeamEventContext.MasterTableView.GetSelectedItems(0).GetDataKeyValue("TEAM_EVENT_CONT_ID").ToString
                l_team_event_cont_role_id = ""
                l_mode = "INSERT"

            ElseIf e.CommandName = "Update" Then
                l_port_role_id = TryCast(e.Item.FindControl("rcbPortalroles"), RadComboBox).SelectedValue
                l_team_event_cont_id = rgTeamEventContext.MasterTableView.GetSelectedItems(0).GetDataKeyValue("TEAM_EVENT_CONT_ID").ToString
                l_team_event_cont_role_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("team_event_cont_role_id").ToString
                l_mode = "UPDATE"
            Else
                l_port_role_id = ""
                l_team_event_cont_id = rgTeamEventContext.MasterTableView.GetSelectedItems(0).GetDataKeyValue("TEAM_EVENT_CONT_ID").ToString
                l_team_event_cont_role_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("team_event_cont_role_id").ToString
                l_mode = "DELETE"
            End If
            TeamEventContextRoles_Insert_Update(l_port_role_id, l_team_event_cont_role_id, l_team_event_cont_id, l_mode)
        End If
    End Sub

    Protected Sub TeamEventContextRoles_Insert_Update(ByVal l_port_role_id As String, ByVal l_team_event_cont_role_id As String, ByVal l_team_event_cont_id As String, ByVal l_mode As String)
        Dim errMsg, Teameventcontextroleid As New OracleParameter
        Dim query As String = ""
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            query = " DECLARE " &
                            "l_err_point		NUMBER  := 0 ; " &
                     " BEGIN " &
                            " If  :P_MODE = 'INSERT' THEN " &
                                " l_err_point := 1 ;" &
                                        " INSERT INTO " &
                                             " team_event_context_roles( " &
                                             " port_role_id " &
                                              ", team_event_cont_id " &
                                            ") " &
                                        " VALUES( " &
                                                " :P_PORT_ROLE_ID " &
                                                ", :P_TEAM_EVENT_CONT_ID " &
                                            " ) " &
                                        " RETURNING " &
                                                " team_event_cont_role_id " &
                                        " INTO " &
                                                ":P_TEAM_EVENT_CONT_ROLE_ID ; " &
                            " ELSIF :P_MODE = 'UPDATE' THEN " &
                                   " l_err_point := 2 ; " &
                                        " UPDATE " &
                                                " team_event_context_roles " &
                                          " SET " &
                                                " port_role_id = :P_PORT_ROLE_ID " &
                                                ", team_event_cont_id =  :P_TEAM_EVENT_CONT_ID " &
                                          " WHERE " &
                                                " team_event_cont_role_id = :P_TEAM_EVENT_CONT_ROLE_ID ; " &
                            "   ELSIF :P_MODE = 'DELETE' THEN " &
                                        " l_err_point := 3 ; " &
                                                " DELETE FROM  " &
                                                    " team_event_context_roles " &
                                                " WHERE " &
                                                     " team_event_cont_role_id = :P_TEAM_EVENT_CONT_ROLE_ID ; " &
                            " END IF ; " &
                                        ":P_MESSAGE := 'SUCCESS' ;" &
                            " EXCEPTION " &
                                    " WHEN OTHERS THEN " &
                                        ":P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE TEAM_EVENT_CONTEXT_ROLES-  ' || SQLERRM ; " &
                                        " ROLLBACK ; " &
                            "END ;"


            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            Teameventcontextroleid = New OracleParameter("P_TEAM_EVENT_CONT_ROLE_ID", OracleType.Number, 10)
            Teameventcontextroleid.Direction = ParameterDirection.InputOutput
            If l_team_event_cont_role_id = "" Then
                Teameventcontextroleid.Value = DBNull.Value
            Else
                Teameventcontextroleid.Value = l_team_event_cont_role_id
            End If
            cmd.Parameters.Add(Teameventcontextroleid)
            cmd.Parameters.Add("P_PORT_ROLE_ID", OracleType.Number, 10).Value = IIf(l_port_role_id = "", DBNull.Value, l_port_role_id)
            cmd.Parameters.Add("P_TEAM_EVENT_CONT_ID", OracleType.Number, 10).Value = l_team_event_cont_id
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_mode
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If l_mode = "INSERT" Or l_mode = "UPDATE" Then
                    TeamEventContext = Teameventcontextroleid.Value.ToString
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()

        End Try
    End Sub


    Protected Sub rgTeamEventContextTypes_PreRender(ByVal sender As Object, ByVal e As EventArgs) Handles rgTeamEventContextTypes.PreRender

        If TeamEventContextTypes = "" Then
            If rgTeamEventContextTypes.MasterTableView.Items.Count <> 0 And rgTeamEventContextTypes.SelectedIndexes.Count = 0 And rgTeamEventContextTypes.EditIndexes.Count = 0 And Not rgTeamEventContextTypes.MasterTableView.IsItemInserted Then
                rgTeamEventContextTypes.SelectedIndexes.Add(0)
                rgTeamEventContextTypes.Items(0).Selected = True
            End If
        Else
            If rgTeamEventContextTypes.MasterTableView.FindItemByKeyValue("team_cont_event_typ_id", Convert.ToDecimal(TeamEventContextTypes)) IsNot Nothing Then
                rgTeamEventContextTypes.MasterTableView.FindItemByKeyValue("team_cont_event_typ_id", Convert.ToDecimal(TeamEventContextTypes)).Selected = True
            End If
        End If
        If rgTeamEventContextTypes.AllowFilteringByColumn Then
            TryCast(rgTeamEventContextTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContTypShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTeamEventContextTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContTypShowFilter"), LinkButton).CommandName = "RemoveFilter"
            TryCast(rgTeamEventContextTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContTypClearFilter"), LinkButton).Visible = True
        ElseIf Not rgTeamEventContextTypes.AllowFilteringByColumn Then
            TryCast(rgTeamEventContextTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContTypShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTeamEventContextTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContTypShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTeamEventContextTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContTypClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgTeamEventContextTypes_ItemDataBound(ByVal sender As Object, ByVal e As GridItemEventArgs) Handles rgTeamEventContextTypes.ItemDataBound
        Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgTeamEventContextTypes As RadGrid = TryCast(sender, RadGrid)
        Dim cmdItem As GridCommandItem = DirectCast(rgTeamEventContextTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            item = TryCast(e.Item, GridDataItem)
            rgTeamEventContextTypes = TryCast(sender, RadGrid)
            cmdItem = DirectCast(rgTeamEventContextTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.Item.IsInEditMode Then
                DirectCast(cmdItem.FindControl("imgAddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkTmEvntContTypInsert"), LinkButton)
                lnkinsBtn.Text = "Edit Event Type : " + DataBinder.Eval(e.Item.DataItem, "event_type_code").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "none")
            Else
                TryCast(item("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete the Team Event Context Type - {0}?');", TryCast(item.FindControl("lblEventContextCode"), Label).Text)
            End If
            Dim imgEdit As ImageButton = TryCast(item("EditCommandColumn").Controls(0), ImageButton)
            If imgEdit.CommandName = "Edit" And rgTeamEventContextTypes.EditIndexes.Count > 0 Then
                imgEdit.OnClientClick = String.Format("return confirm('Do you want to close without save?');")
            End If
            If imgEdit.CommandName = "Update" And rgTeamEventContextTypes.EditIndexes.Count > 0 And rgTeamEventContextTypes.MasterTableView.IsItemInserted Then
                rgTeamEventContextTypes.MasterTableView.IsItemInserted = False
            End If
            If rgTeamEventContextTypes.EditIndexes.Count > 0 Or rgTeamEventContextTypes.MasterTableView.IsItemInserted Then
                Dim ImageButton As ImageButton = DirectCast(e.Item.FindControl("btnDelete"), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(item("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            ' Setting color to the background-color for label
            If Not TryCast(e.Item.FindControl("lblConcolorcode"), Label) Is Nothing Then
                Dim ApptColor As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("color_code").ToString
                TryCast(e.Item.FindControl("lblConcolorcode"), Label).Style.Add("Background-color", ApptColor)
            End If
            If e.Item.OwnerTableView.IsItemInserted Then
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkTmEvntContTypInsert"), LinkButton)
                lnkinsBtn.Text = "Add Event Types"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "none")
                If imgEdit.CommandName = "Update" And rgTeamEventContextTypes.EditIndexes.Count > 0 And rgTeamEventContextTypes.MasterTableView.IsItemInserted Then
                    rgTeamEventContextTypes.MasterTableView.IsItemInserted = False
                    If e.Item.IsInEditMode Then
                        DirectCast(cmdItem.FindControl("imgAddNewRecordButton"), Button).Visible = False
                        Dim lnkinsBtnn As LinkButton = DirectCast(cmdItem.FindControl("lnkTmEvntContTypInsert"), LinkButton)
                        lnkinsBtnn.Text = "Edit Event Types :"
                        lnkinsBtnn.Style.Add("Cursor", "none")
                    End If
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTeamEventContextTypes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbTmEvntContTypCode As RadComboBox = TryCast(edititem("event_type_code").FindControl("rcbTmEvntContTypCode"), RadComboBox)
                    rcbTmEvntContTypCode.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTeamEventContextTypes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbTmEvntContTypCode As RadComboBox = TryCast(edititem("event_type_code").FindControl("rcbTmEvntContTypCode"), RadComboBox)
                    rcbTmEvntContTypCode.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

        End If
    End Sub

    Protected Sub rgTeamEventContextTypes_ItemCommand(ByVal sender As Object, ByVal e As GridCommandEventArgs) Handles rgTeamEventContextTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                TeamEventContextTypes = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("team_cont_event_typ_id").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            TeamEventContextTypes = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgTeamEventContextTypes.MasterTableView.ClearSelectedItems()
            rgTeamEventContextTypes.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "TeamEventContextTypes"
        End If


        If e.CommandName = "ShowFilter" Then
            rgTeamEventContextTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgTeamEventContextTypes)
            rgTeamEventContextTypes.Rebind()
            TryCast(rgTeamEventContextTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContTypShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgTeamEventContextTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContTypShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTeamEventContextTypes.AllowFilteringByColumn = False
            rgTeamEventContextTypes.Rebind()
            TryCast(rgTeamEventContextTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContTypShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTeamEventContextTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntContTypShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTeamEventContextTypes)
        ElseIf e.CommandName = "InitInsert" Then
            rgTeamEventContextTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgTeamEventContextTypes)
            rgTeamEventContextTypes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Then
            sdsTeamEvntConTypCombo.SelectParameters.Item("P_TEAM_EVENT_TYP_ID").DefaultValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("team_event_typ_id").ToString
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_team_event_typ_id As String = ""
            Dim l_team_cont_event_typ_id As String = ""
            Dim l_team_event_cont_id As String = ""
            Dim l_mode As String = ""

            If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
                rgTeamEventContext.ClientSettings.Selecting.AllowRowSelect = False
                rgTeamEventContext.ClientSettings.EnablePostBackOnRowClick = False
            Else
                rgTeamEventContext.ClientSettings.Selecting.AllowRowSelect = True
                rgTeamEventContext.ClientSettings.EnablePostBackOnRowClick = True
            End If

            If e.CommandName = "PerformInsert" Then
                l_team_event_typ_id = TryCast(e.Item.FindControl("rcbTmEvntContTypCode"), RadComboBox).SelectedValue
                l_team_event_cont_id = rgTeamEventContext.MasterTableView.GetSelectedItems(0).GetDataKeyValue("TEAM_EVENT_CONT_ID").ToString
                l_team_cont_event_typ_id = ""
                l_mode = "INSERT"

            ElseIf e.CommandName = "Update" Then
                l_team_event_typ_id = TryCast(e.Item.FindControl("rcbTmEvntContTypCode"), RadComboBox).SelectedValue
                l_team_event_cont_id = rgTeamEventContext.MasterTableView.GetSelectedItems(0).GetDataKeyValue("TEAM_EVENT_CONT_ID").ToString
                l_team_cont_event_typ_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("team_cont_event_typ_id").ToString
                l_mode = "UPDATE"
            Else
                l_team_event_typ_id = ""
                l_team_event_cont_id = rgTeamEventContext.MasterTableView.GetSelectedItems(0).GetDataKeyValue("TEAM_EVENT_CONT_ID").ToString
                l_team_cont_event_typ_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("team_cont_event_typ_id").ToString
                l_mode = "DELETE"
            End If
            TeamEventContextTypes_Insert_Update(l_team_event_cont_id, l_team_cont_event_typ_id, l_team_event_typ_id, l_mode)
        End If
    End Sub

    Protected Sub TeamEventContextTypes_Insert_Update(ByVal l_team_event_cont_id As String, ByVal l_team_cont_event_typ_id As String, ByVal l_team_event_typ_id As String, ByVal l_mode As String)
        Dim errMsg, Teameventcontexttypeid As New OracleParameter
        Dim query As String = ""
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            query = " DECLARE " &
                                               "  l_err_point     NUMBER:=0 ; " &
                                            " BEGIN " &
                                                    " If :P_MODE = 'INSERT' THEN " &
                                                   "  l_err_point := 1 ; " &
                                                   "  INSERT INTO " &
                                                           "  team_context_event_types( " &
                                                           "       team_event_cont_id " &
                                                           "    , team_event_typ_id " &
                                                       " ) " &
                                                       "  VALUES( " &
                                                         "    :P_TEAM_EVENT_CONT_ID " &
                                                        "     , :P_TEAM_EVENT_TYP_ID " &
                                                         "                ) " &
                                                     "    RETURNING  " &
                                                                                     "   team_cont_event_typ_id " &
                                                         "   INTO " &
                                                                                     "  :P_TEAM_CONT_EVENT_TYP_ID ; " &
                                             "    ELSIF :P_MODE = 'UPDATE' THEN " &
                                                  "   l_err_point := 2 ; " &
                                                     "    UPDATE " &
                                                               "  team_context_event_types " &
                                                         " SET" &
                                                            "   team_event_cont_id = :P_TEAM_EVENT_CONT_ID " &
                                                            "   , team_event_typ_id = :P_TEAM_EVENT_TYP_ID " &
                                                        " WHERE " &
                                                                         "   team_cont_event_typ_id = :P_TEAM_CONT_EVENT_TYP_ID ;  " &
                                               "  ELSIF :P_MODE = 'DELETE' THEN " &
                                              "       l_err_point := 3 ; " &
                                                   "      DELETE From team_context_event_types Where team_cont_event_typ_id = :P_TEAM_CONT_EVENT_TYP_ID ; " &
                                           "      END IF ; " &
                                             "    :P_MESSAGE :=  'SUCCESS' ; " &
                                           "  EXCEPTION " &
                                             "    WHEN OTHERS THEN " &
                                               "      :P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE TEAM_CONTEXT_EVENT_TYPES - ' || SQLERRM ;		 " &
                                                "    ROLLBACK ; " &
                                        "    END ; "


            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            Teameventcontexttypeid = New OracleParameter("P_TEAM_CONT_EVENT_TYP_ID", OracleType.Number, 10)
            Teameventcontexttypeid.Direction = ParameterDirection.InputOutput
            If l_team_cont_event_typ_id = "" Then
                Teameventcontexttypeid.Value = DBNull.Value
            Else
                Teameventcontexttypeid.Value = l_team_cont_event_typ_id
            End If
            cmd.Parameters.Add(Teameventcontexttypeid)
            cmd.Parameters.Add("P_TEAM_EVENT_TYP_ID", OracleType.Number, 10).Value = IIf(l_team_event_typ_id = "", DBNull.Value, l_team_event_typ_id)
            cmd.Parameters.Add("P_TEAM_EVENT_CONT_ID", OracleType.Number, 10).Value = l_team_event_cont_id
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_mode
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If l_mode = "INSERT" Or l_mode = "UPDATE" Then
                    TeamEventContextTypes = Teameventcontexttypeid.Value.ToString
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()

        End Try
    End Sub
    '' To display the color Code inside the Combo box
    Protected Sub rcbTmEvntContTypCode_ItemDataBound(ByVal sender As Object, ByVal e As RadComboBoxItemEventArgs)
        If Not TryCast(e.Item.FindControl("lblItemConcolorcode"), Label) Is Nothing Then
            TryCast(e.Item.FindControl("lblItemConcolorcode"), Label).Style.Add("Background-color", e.Item.DataItem.Row.ItemArray(3))
        End If
    End Sub


    ''Team Event Context - End

    ''Team Event Types Tab - Start
    Private Sub rgTeamEventTypes_PreRender(ByVal sender As Object, ByVal e As EventArgs) Handles rgTeamEventTypes.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            ''To show hide filter when show filter is clicked and to set the visibility of clear filter. 
            If rgTeamEventTypes.AllowFilteringByColumn Then
                TryCast(rgTeamEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgTeamEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgTeamEventTypes.AllowFilteringByColumn Then
                TryCast(rgTeamEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgTeamEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgTeamEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypClearFilter"), LinkButton).Visible = False
            End If
        End If
        ''To select the row when the edit button is clicked on
        If Event_Type_ID = "" Then
            If rgTeamEventTypes.MasterTableView.Items.Count <> 0 And rgTeamEventTypes.SelectedIndexes.Count = 0 And rgTeamEventTypes.EditIndexes.Count = 0 And Not rgTeamEventTypes.MasterTableView.IsItemInserted Then
                rgTeamEventTypes.SelectedIndexes.Add(0)
                rgTeamEventTypes.Items(0).Selected = True
                rgTeamEventTypes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgTeamEventTypes.MasterTableView.FindItemByKeyValue("team_event_typ_id", Convert.ToDecimal(Event_Type_ID)) IsNot Nothing Then
                rgTeamEventTypes.MasterTableView.FindItemByKeyValue("team_event_typ_id", Convert.ToDecimal(Event_Type_ID)).Selected = True
                rgTeamEventTypes.MasterTableView.FindItemByKeyValue("team_event_typ_id", Convert.ToDecimal(Event_Type_ID)).FireCommandEvent("RowClick", "")
            End If
        End If
        ''Binds the datas  
        If rgTeamEventTypes.MasterTableView.IsItemInserted Or rgTeamEventTypes.MasterTableView.Items.Count = 0 Then
            rgTeamEventTypesContext.Rebind()
        End If

        If rgTeamEventTypes.EditIndexes.Count = 1 Or rgTeamEventTypes.MasterTableView.IsItemInserted Then
            rgTeamEventTypes.ClientSettings.Selecting.AllowRowSelect = False
            rgTeamEventTypes.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgTeamEventTypes.ClientSettings.Selecting.AllowRowSelect = True
            rgTeamEventTypes.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If rgTeamEventTypes.EditItems.Count <> 0 Then
            rgTeamEventTypes.SelectedIndexes.Add(rgTeamEventTypes.EditItems.Item(0).ItemIndex)
            rgTeamEventTypes.MasterTableView.Items(rgTeamEventTypes.EditItems.Item(0).ItemIndex).Selected = True
            rgTeamEventTypes.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If
    End Sub
    Private Sub rgTeamEventTypes_ItemDataBound(ByVal sender As Object, ByVal e As GridItemEventArgs) Handles rgTeamEventTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim rgTeamEventTypes As RadGrid = TryCast(sender, RadGrid)
            Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgTeamEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            ''To hide edit and delete button while inserting and editing
            If rgTeamEventTypes.EditIndexes.Count > 0 Or rgTeamEventTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditTeamEventTypes").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteTeamEventTypes").Controls(0), ImageButton).Visible = False
                End If
            End If

            item = TryCast(e.Item, GridDataItem)
            rgTeamEventTypes = TryCast(sender, RadGrid)
            cmdItem = DirectCast(rgTeamEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ' Setting appointment color to the background-color for label
            If Not TryCast(e.Item.FindControl("lblcolorcode"), Label) Is Nothing Then
                Dim EventColor As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("color_code").ToString
                TryCast(e.Item.FindControl("lblcolorcode"), Label).Style.Add("Background-color", EventColor)
            End If

            '' hide add button and filters while editing
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTmEvntTypShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTmEvntTypClearFilter"), LinkButton).Visible = False
                Dim lnkinsertBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkEvntTypInsert"), LinkButton)
                lnkinsertBtn.Text = "Edit Team Event Types : " + DataBinder.Eval(e.Item.DataItem, "event_type_code").ToString
                lnkinsertBtn.OnClientClick = "return false"
                lnkinsertBtn.Style.Add("Cursor", "default")
                If rgTeamEventTypes.EditIndexes.Count > 0 And e.Item.IsInEditMode Then
                    Dim EventColor As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("color_code").ToString
                    TryCast(e.Item.FindControl("rcpEventColor"), RadColorPicker).SelectedColor = ColorTranslator.FromHtml(EventColor)
                End If
            End If
            ''hide add button and filters while inserting
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTmEvntTypShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTmEvntTypClearFilter"), LinkButton).Visible = False
                Dim lnkinsertBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkEvntTypInsert"), LinkButton)
                lnkinsertBtn.Text = "Add Team Event Types"
                lnkinsertBtn.OnClientClick = "return false"
                lnkinsertBtn.Style.Add("Cursor", "default")
            End If
            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTeamEventTypes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbEventTypeCode As RadTextBox = TryCast(edititem("event_type_code").FindControl("rtbEventTypeCode"), RadTextBox)
                rtbEventTypeCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            ''For Tab Key while Editing and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTeamEventTypes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbEventTypeCode As RadTextBox = TryCast(edititem("event_type_code").FindControl("rtbEventTypeCode"), RadTextBox)
                rtbEventTypeCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub
    Protected Sub rgTeamEventTypes_ItemCommand(ByVal sender As Object, ByVal e As GridCommandEventArgs) Handles rgTeamEventTypes.ItemCommand
        If e.CommandName = "RowClick" Then
            Event_Type_ID = ""
            rgTeamEventTypesContext.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgTeamEventTypes.MasterTableView.ClearSelectedItems()
            rgTeamEventTypesContext.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Event_Type_ID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("team_event_typ_id").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Event_Type_ID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "TeamEventTypes"

        End If
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_event_type_code As String = ""
            Dim l_description As String = ""
            Dim l_color_code As String = ""
            Dim l_display_flag As String = ""
            Dim l_travel_flag As String = ""
            Dim l_default_duration As String = ""
            Dim l_EventTypeid As String = ""
            Dim l_mode As String = ""
            Dim l_covid19_flag As String = ""
            Dim rcpEventColor As RadColorPicker = TryCast(e.Item.FindControl("rcpEventColor"), RadColorPicker)
            Dim cbdisplayflag As CheckBox = DirectCast(e.Item.FindControl("cbdisplayflag"), CheckBox)
            Dim cbtravelflag As CheckBox = DirectCast(e.Item.FindControl("cbtravelflag"), CheckBox)
            Dim cbCovidflag As CheckBox = DirectCast(e.Item.FindControl("cbCovidflag"), CheckBox)
            ''Not to select other rows when insert or edit operation is performed in a particular row
            If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
                rgTeamEventTypes.ClientSettings.Selecting.AllowRowSelect = False
                rgTeamEventTypes.ClientSettings.EnablePostBackOnRowClick = False
            Else
                rgTeamEventTypes.ClientSettings.Selecting.AllowRowSelect = True
                rgTeamEventTypes.ClientSettings.EnablePostBackOnRowClick = True
            End If

            '' To perform Insert
            If e.CommandName = "PerformInsert" Then
                l_event_type_code = TryCast(e.Item.FindControl("rtbEventTypeCode"), RadTextBox).Text
                l_description = TryCast(e.Item.FindControl("rtbDescription"), RadTextBox).Text
                l_color_code = ColorTranslator.ToHtml(rcpEventColor.SelectedColor)
                l_display_flag = IIf(cbdisplayflag.Checked = True, "Y", "N")
                l_travel_flag = IIf(cbtravelflag.Checked = True, "Y", "N")
                l_covid19_flag = IIf(cbCovidflag.Checked = True, "Y", "N")
                l_default_duration = TryCast(e.Item.FindControl("rcbDefaultDuration"), RadComboBox).SelectedValue
                l_EventTypeid = ""
                l_mode = "INSERT"

                '' To perform Update
            ElseIf e.CommandName = "Update" Then
                l_event_type_code = TryCast(e.Item.FindControl("rtbEventTypeCode"), RadTextBox).Text
                l_description = TryCast(e.Item.FindControl("rtbDescription"), RadTextBox).Text
                l_color_code = ColorTranslator.ToHtml(rcpEventColor.SelectedColor)
                l_display_flag = IIf(cbdisplayflag.Checked = True, "Y", "N")
                l_travel_flag = IIf(cbtravelflag.Checked = True, "Y", "N")
                l_covid19_flag = IIf(cbCovidflag.Checked = True, "Y", "N")
                l_default_duration = TryCast(e.Item.FindControl("rcbDefaultDuration"), RadComboBox).SelectedValue
                l_EventTypeid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("team_event_typ_id").ToString
                l_mode = "UPDATE"

            Else
                l_event_type_code = ""
                l_description = ""
                l_color_code = ""
                l_display_flag = ""
                l_travel_flag = ""
                l_covid19_flag = ""
                l_default_duration = 0
                l_EventTypeid = Convert.ToInt32(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("team_event_typ_id").ToString)
                l_mode = "DELETE"
            End If
            EventTypes_Insert_Update_Delete(l_event_type_code, l_description, l_color_code, l_display_flag, l_travel_flag, l_covid19_flag, l_default_duration, l_EventTypeid, l_mode)
        End If

        '' To perform Show Filter
        If e.CommandName = "ShowFilter" Then
            rgTeamEventTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgTeamEventTypes)
            rgTeamEventTypes.Rebind()
            TryCast(rgTeamEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTeamEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypShowFilter"), LinkButton).CommandName = "RemoveFilter"

            '' To perform Remove filter
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTeamEventTypes.AllowFilteringByColumn = False
            rgTeamEventTypes.Rebind()
            TryCast(rgTeamEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTeamEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypShowFilter"), LinkButton).CommandName = "ShowFilter"

            '' To perform Clear filter
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTeamEventTypes)
        End If

    End Sub
    Protected Sub EventTypes_Insert_Update_Delete(ByVal l_event_type_code As String, ByVal l_description As String, ByVal l_color_code As String, ByVal l_display_flag As String, ByVal l_travel_flag As String, ByVal l_covid19_flag As String, ByVal l_default_duration As String, ByVal l_EventTypeid As String, ByVal l_mode As String)
        Dim errMsg, EventTypeid As New OracleParameter
        Dim query As String = ""
        Try

            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            query = " DECLARE " &
                    " l_err_point NUMBER := 0 ; " &
                             " BEGIN " &
                   " If :P_MODE = 'INSERT'  THEN " &
                        " l_err_point := 1 ; " &
                        " INSERT INTO team_event_types( " &
                            " event_type_code " &
                            " ,description " &
                            " ,color_code " &
                            " ,display_flag " &
                            " ,travel_flag " &
                            " ,default_duration " &
                            " ,covid_19_flag " &
                        " ) " &
                        " VALUES( " &
                                  " :P_event_type_code " &
                                  " , :P_description " &
                                  " , :P_color_code " &
                                  " , :P_display_flag " &
                                  " , :P_travel_flag " &
                                  " , :P_default_duration " &
                                  " , :P_covid_flag " &
                                  " ) " &
                            " RETURNING team_event_typ_id INTO :P_TEAM_EVENT_TYP_ID ; " &
                        " ELSIF :P_MODE = 'UPDATE' THEN " &
                            " l_err_point := 2 ; " &
                            " UPDATE " &
                                 " team_event_types " &
                            " SET " &
                                  " event_type_code   = :P_event_type_code " &
                                  " ,description      = :P_description " &
                                  " ,color_code       = :P_color_code " &
                                  " ,display_flag     = :P_display_flag " &
                                  " ,travel_flag      = :P_travel_flag " &
                                  " ,default_duration = :P_default_duration " &
                                  " ,covid_19_flag    = :P_covid_flag" &
                            " WHERE " &
                                  " team_event_typ_id = :P_TEAM_EVENT_TYP_ID ; " &
                        "ELSIF :P_MODE = 'DELETE' THEN " &
                            " l_err_point := 3 ; " &
                            " DELETE FROM team_event_types WHERE team_event_typ_id = :P_TEAM_EVENT_TYP_ID ; " &
                        " END IF ; " &
                         " :P_MESSAGE := 'SUCCESS' ; " &
                      " EXCEPTION " &
                            " WHEN OTHERS THEN " &
                        " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE TEAM_EVENT_TYPES-  ' || SQLERRM ; " &
                        " ROLLBACK ; " &
                     " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            EventTypeid = New OracleParameter("P_TEAM_EVENT_TYP_ID", OracleType.Number, 10)
            EventTypeid.Direction = ParameterDirection.InputOutput
            If l_EventTypeid = "" Then
                EventTypeid.Value = DBNull.Value
            Else
                EventTypeid.Value = l_EventTypeid
            End If
            ''Assigning the values from the parameters in the query.
            cmd.Parameters.Add(EventTypeid)
            cmd.Parameters.Add("P_event_type_code", OracleType.VarChar, 20).Value = l_event_type_code
            cmd.Parameters.Add("P_description", OracleType.VarChar, 60).Value = l_description
            cmd.Parameters.Add("P_color_code", OracleType.VarChar, 10).Value = l_color_code
            cmd.Parameters.Add("P_display_flag", OracleType.VarChar, 1).Value = l_display_flag
            cmd.Parameters.Add("P_travel_flag", OracleType.VarChar, 1).Value = l_travel_flag
            cmd.Parameters.Add("P_default_duration", OracleType.Number, 3).Value = l_default_duration
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_mode
            cmd.Parameters.Add("P_covid_flag", OracleType.VarChar, 1).Value = l_covid19_flag
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If l_mode = "INSERT" Or l_mode = "UPDATE" Then
                    Event_Type_ID = EventTypeid.Value.ToString
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rgTeamEventTypesContext_PreRender(ByVal sender As Object, ByVal e As EventArgs) Handles rgTeamEventTypesContext.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgTeamEventTypesContext.AllowFilteringByColumn Then
                TryCast(rgTeamEventTypesContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypContShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgTeamEventTypesContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypContShowFilter"), LinkButton).CommandName = "RemoveFilter"
                TryCast(rgTeamEventTypesContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypContClearFilter"), LinkButton).Visible = True
            ElseIf Not rgTeamEventTypesContext.AllowFilteringByColumn Then
                TryCast(rgTeamEventTypesContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypContShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgTeamEventTypesContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypContShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgTeamEventTypesContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypContClearFilter"), LinkButton).Visible = False
            End If
        End If
        If Team_cont_event_typ_id = "" Then
            If rgTeamEventTypesContext.MasterTableView.Items.Count <> 0 And rgTeamEventTypesContext.SelectedIndexes.Count = 0 And rgTeamEventTypesContext.EditIndexes.Count = 0 And Not rgTeamEventTypesContext.MasterTableView.IsItemInserted Then
                rgTeamEventTypesContext.SelectedIndexes.Add(0)
                rgTeamEventTypesContext.Items(0).Selected = True
            End If
        Else
            If rgTeamEventTypesContext.MasterTableView.FindItemByKeyValue("team_cont_event_typ_id", Convert.ToDecimal(Team_cont_event_typ_id)) IsNot Nothing Then
                rgTeamEventTypesContext.MasterTableView.FindItemByKeyValue("team_cont_event_typ_id", Convert.ToDecimal(Team_cont_event_typ_id)).Selected = True
            End If
        End If
        If rgTeamEventTypesContext.MasterTableView.IsItemInserted Or rgTeamEventTypes.MasterTableView.Items.Count = 0 Then
            rgTeamEventTypesContext.Rebind()
        End If

        If rgTeamEventTypesContext.EditIndexes.Count = 1 Or rgTeamEventTypesContext.MasterTableView.IsItemInserted Then
            rgTeamEventTypesContext.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgTeamEventTypesContext.ClientSettings.Selecting.AllowRowSelect = True
            rgTeamEventTypesContext.ClientSettings.EnablePostBackOnRowClick = False

        End If
    End Sub
    Protected Sub rgTeamEventTypesContext_ItemCommand(ByVal sender As Object, ByVal e As GridCommandEventArgs) Handles rgTeamEventTypesContext.ItemCommand
        If e.CommandName = "RowClick" Then
            Team_cont_event_typ_id = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Team_cont_event_typ_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("team_cont_event_typ_id").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            Team_cont_event_typ_id = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "TeamEventTypesContext"
            rgTeamEventTypesContext.ClientSettings.Selecting.AllowRowSelect = False

        Else
            rgTeamEventTypesContext.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Then
            SDSTeamContextEventCombo.SelectParameters.Item("P_TEAM_EVENT_CONT_ID").DefaultValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("team_event_cont_id").ToString
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_team_event_cont_id As String = ""
            Dim l_team_event_typ_id As String = ""
            Dim l_attendance_req_flag As String = ""
            Dim l_team_cont_event_typ_id As String = ""
            Dim l_mode As String = ""
            'Dim cbAttendanceReqFlag As CheckBox = DirectCast(e.Item.FindControl("cbAttendanceReqFlag"), CheckBox)
            If e.CommandName = "PerformInsert" Then
                l_team_event_cont_id = TryCast(e.Item.FindControl("rcbCode"), RadComboBox).SelectedValue
                l_team_event_typ_id = rgTeamEventTypes.MasterTableView.GetSelectedItems(0).GetDataKeyValue("team_event_typ_id")
                l_attendance_req_flag = "Y"
                l_team_cont_event_typ_id = ""
                l_mode = "INSERT"

            ElseIf e.CommandName = "Update" Then
                l_team_event_cont_id = TryCast(e.Item.FindControl("rcbCode"), RadComboBox).SelectedValue
                l_team_event_typ_id = rgTeamEventTypes.MasterTableView.GetSelectedItems(0).GetDataKeyValue("team_event_typ_id")
                l_attendance_req_flag = "Y"
                l_team_cont_event_typ_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("team_cont_event_typ_id").ToString
                l_mode = "UPDATE"

            Else
                l_team_event_cont_id = ""
                l_team_event_typ_id = ""
                l_attendance_req_flag = ""
                l_team_cont_event_typ_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("team_cont_event_typ_id").ToString
                l_mode = "DELETE"
            End If
            EventTypesContext_Insert_Update_Delete(l_team_event_cont_id, l_team_event_typ_id, l_attendance_req_flag, l_team_cont_event_typ_id, l_mode)
        End If

        If e.CommandName = "ShowFilter" Then
            rgTeamEventTypesContext.AllowFilteringByColumn = True
            ClearFilterExpression(rgTeamEventTypesContext)
            rgTeamEventTypesContext.Rebind()
            TryCast(rgTeamEventTypesContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypContShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgTeamEventTypesContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypContShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgTeamEventTypesContext.AllowFilteringByColumn = False
            rgTeamEventTypesContext.Rebind()
            TryCast(rgTeamEventTypesContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypContShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTeamEventTypesContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmEvntTypContShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTeamEventTypesContext)
        End If

    End Sub
    Private Sub rgTeamEventTypesContext_ItemDataBound(ByVal sender As Object, ByVal e As GridItemEventArgs) Handles rgTeamEventTypesContext.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim rgTeamEventTypesContext As RadGrid = TryCast(sender, RadGrid)
            Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgTeamEventTypesContext.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            ''To hide edit and delete button while editing
            If rgTeamEventTypesContext.EditIndexes.Count > 0 Or rgTeamEventTypesContext.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditTeamEventTypesContext").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteTeamEventTypesContext").Controls(0), ImageButton).Visible = False
                End If
            End If

            item = TryCast(e.Item, GridDataItem)
            rgTeamEventTypesContext = TryCast(sender, RadGrid)
            cmdItem = DirectCast(rgTeamEventTypesContext.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTmEvntTypContShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTmEvntTypContClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkTmEvntTypContInsert"), LinkButton)
                lnkinsBtn.Text = "Edit Contexts : " + DataBinder.Eval(e.Item.DataItem, "context_code").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTmEvntTypContShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTmEvntTypContClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkTmEvntTypContInsert"), LinkButton)
                lnkinsBtn.Text = "Add Contexts"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTeamEventTypesContext.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbCode As RadComboBox = TryCast(edititem("context_code").FindControl("rcbCode"), RadComboBox)
                rcbCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTeamEventTypesContext.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbCode As RadComboBox = TryCast(edititem("context_code").FindControl("rcbCode"), RadComboBox)
                rcbCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub EventTypesContext_Insert_Update_Delete(ByVal l_team_event_cont_id As String, ByVal l_team_event_typ_id As String, ByVal l_attendance_req_flag As String, ByVal l_team_cont_event_typ_id As String, ByVal l_mode As String)
        Dim errMsg, teamContEventTypId As New OracleParameter
        Dim query As String = ""
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            query = " DECLARE " &
                    " l_err_point NUMBER := 0 ; " &
                             " BEGIN " &
                            " If :P_MODE = 'INSERT'  THEN " &
                            " l_err_point := 1 ; " &
                                    " INSERT INTO team_context_event_types( " &
                                        " team_event_cont_id " &
                                        " ,team_event_typ_id " &
                                        " ,attendance_req_flag " &
                                    " ) " &
                                    " VALUES( " &
                                              " :P_TEAM_EVENT_CONT_ID " &
                                              " , :P_TEAM_EVENT_TYP_ID " &
                                              " , :P_ATTENDANCE_REQ_FLAG " &
                                              " ) " &
                                " RETURNING team_cont_event_typ_id INTO :P_TEAM_CONT_EVENT_TYP_ID ; " &
                            " ELSIF :P_MODE = 'UPDATE' THEN " &
                                   " l_err_point := 2 ; " &
                                        " UPDATE " &
                                             " team_context_event_types " &
                                        " SET " &
                                                " team_event_cont_id   = :P_TEAM_EVENT_CONT_ID " &
                                                " ,team_event_typ_id = :P_TEAM_EVENT_TYP_ID " &
                                                " ,attendance_req_flag = :P_ATTENDANCE_REQ_FLAG " &
                                        " WHERE " &
                                              " team_cont_event_typ_id = :P_TEAM_CONT_EVENT_TYP_ID ; " &
                            "ELSIF :P_MODE = 'DELETE' THEN " &
                                " l_err_point := 3 ; " &
                                    " DELETE FROM team_context_event_types WHERE team_cont_event_typ_id = :P_TEAM_CONT_EVENT_TYP_ID ; " &
                          " END IF ; " &
                                     " :P_MESSAGE := 'SUCCESS' ; " &
                          " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                            " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE TEAM_CONTEXT_EVENT_TYPES-  ' || SQLERRM ; " &
                            " ROLLBACK ; " &
                         " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            teamContEventTypId = New OracleParameter("P_TEAM_CONT_EVENT_TYP_ID", OracleType.Number, 10)
            teamContEventTypId.Direction = ParameterDirection.InputOutput
            If l_team_cont_event_typ_id = "" Then
                teamContEventTypId.Value = DBNull.Value
            Else
                teamContEventTypId.Value = l_team_cont_event_typ_id
            End If
            cmd.Parameters.Add(teamContEventTypId)
            cmd.Parameters.Add("P_TEAM_EVENT_CONT_ID", OracleType.Number, 10).Value = IIf(l_team_event_cont_id = "", DBNull.Value, l_team_event_cont_id)
            cmd.Parameters.Add("P_TEAM_EVENT_TYP_ID", OracleType.Number, 10).Value = IIf(l_team_event_typ_id = "", DBNull.Value, l_team_event_typ_id)
            cmd.Parameters.Add("P_ATTENDANCE_REQ_FLAG", OracleType.VarChar, 1).Value = l_attendance_req_flag
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_mode
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If l_mode = "INSERT" Or l_mode = "UPDATE" Then
                    Team_cont_event_typ_id = teamContEventTypId.Value.ToString
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    ''Team Event Types Tab - End

    ''Transport Setup - Start

    Protected Sub lnkPreviewSeats_Click(ByVal sender As Object, ByVal e As EventArgs)
        TryCast(ucFlight.FindControl("hfTranSetHdrId"), HiddenField).Value = hftranSetHdrIdToSelect.Value
        ucFlight.BindFlight()
        rwucFlight.Title = hfTransportName.Value
        rwucFlight.VisibleOnPageLoad = True
        rwucFlight.Visible = True
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTransportHdrs(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of TransportSetupHeader)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query, filterExpressionVal As String
        Dim l_TransportSetup As TransportSetupHeader
        Dim TransportSetupList As New System.Collections.Generic.List(Of TransportSetupHeader)
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_TransportSetup = New TransportSetupHeader
            l_TransportSetup.ErrMsg = "Session Expired"
            TransportSetupList.Add(l_TransportSetup)
            Return TransportSetupList
        End If


        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "transport_name" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(transport_name)"
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " transport_name ", sortExpression)

        Try
            query = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                       " FROM ( " &
                                                " SELECT " &
                                                    "  tran_set_hdr_id " &
                                                    " , transport_type " &
                                                    " , transport_name	" &
                                                    " , show_seat_allocation_flag " &
                                                " FROM " &
                                                    " transport_setup_hdrs   " &
                                                " ORDER BY " &
                                                    " transport_name " &
                                                  " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_TransportSetup = New TransportSetupHeader
                l_TransportSetup.tran_set_hdr_id = dr("tran_set_hdr_id").ToString
                l_TransportSetup.transport_type = dr("transport_type").ToString
                l_TransportSetup.transport_name = dr("transport_name").ToString
                l_TransportSetup.show_seat_allocation_flag = dr("show_seat_allocation_flag").ToString
                l_TransportSetup.RowCount = dr("rows_count")
                l_TransportSetup.ErrMsg = "SUCCESS"
                TransportSetupList.Add(l_TransportSetup)
            Next
        Catch ex As Exception
            l_TransportSetup = New TransportSetupHeader
            l_TransportSetup.ErrMsg = ex.Message.ToString.Replace("""", "'")
            TransportSetupList.Add(l_TransportSetup)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return TransportSetupList
    End Function

    Public Class TransportSetupHeader
        Private _transport_type As String
        Private _tran_set_hdr_id As String
        Private _transport_name As String
        Private _show_seat_allocation_flag As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property transport_type() As String
            Get
                Return Me._transport_type
            End Get
            Set(ByVal value As String)
                If Me._transport_type <> value Then
                    Me._transport_type = value
                End If
            End Set
        End Property
        Public Property tran_set_hdr_id() As String
            Get
                Return Me._tran_set_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._tran_set_hdr_id <> value Then
                    Me._tran_set_hdr_id = value
                End If
            End Set
        End Property
        Public Property transport_name() As String
            Get
                Return Me._transport_name
            End Get
            Set(ByVal value As String)
                If Me._transport_name <> value Then
                    Me._transport_name = value
                End If
            End Set
        End Property
        Public Property show_seat_allocation_flag() As String
            Get
                Return Me._show_seat_allocation_flag
            End Get
            Set(ByVal value As String)
                If Me._show_seat_allocation_flag <> value Then
                    Me._show_seat_allocation_flag = value
                End If
            End Set
        End Property
        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageTransportHdrs(ByVal mode As String, ByVal transport_name As String, ByVal transport_type As String, ByVal show_seat_allocation As String, ByVal transethdrid As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"
        Dim tran_set_hdr_id, ErrMsg As New OracleParameter
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("ADS_TEAM_EVENT_PKG.MNG_TRAN_SETUP_HDRS", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_TRANSPORT_NAME", OracleType.VarChar, 50).Value = transport_name
            cmd.Parameters.Add("P_TRANSPORT_TYPE", OracleType.VarChar, 10).Value = transport_type
            cmd.Parameters.Add("P_SHOW_SEAT_ALLOCATION_FLAG", OracleType.VarChar, 1).Value = show_seat_allocation
            cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.Number, 10).Value = HttpContext.Current.Session("session_id")
            tran_set_hdr_id = New OracleParameter("P_TRAN_SET_HDR_ID", OracleType.Number, 10)
            tran_set_hdr_id.Direction = ParameterDirection.InputOutput
            tran_set_hdr_id.Value = IIf(transethdrid <> "", transethdrid, DBNull.Value)
            cmd.Parameters.Add(tran_set_hdr_id)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + tran_set_hdr_id.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTransportDtls(ByVal tran_set_hdr_id As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of TransSetupInfo)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daTransSetup As New OracleDataAdapter
        Dim dsTransSetup As New DataSet()
        Dim l_sortExpression As String
        Dim TransSetupDtlList As New System.Collections.Generic.List(Of TransSetupInfo)
        Dim query, filterExpressionVal As String
        Dim l_TransSetup As New TransSetupInfo
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_TransSetup = New TransSetupInfo
            l_TransSetup.ErrMsg = "Session Expired"
            TransSetupDtlList.Add(l_TransSetup)
            Return TransSetupDtlList
        End If

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ",tran_set_dtl_id"
        Else
            l_sortExpression = " ORDER BY row_seq,tran_set_dtl_id" & ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        Try
            query = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                       " FROM ( " &
                                                " SELECT " &
                                                    "  tran_set_dtl_id " &
                                                    " , tran_set_hdr_id " &
                                                    " , row_seq	" &
                                                    " , allow_flag " &
                                                    " , image_type " &
                                                    " , seat_row " &
                                                    " , seat_col " &
                                                    " , image_width " &
                                                    " , image_height     " &
                                                    " , padding_left     " &
                                                    " , padding_right     " &
                                                    " , padding_top     " &
                                                    " , padding_bottom     " &
                                                    " , section     " &
                                                    " , external_left_image     " &
                                                    " , external_right_image     " &
                                                    " , external_image_width     " &
                                                    " , external_image_height     " &
                                                    " , show_in_report_flag     " &
                                                    " , show_in_screen_flag     " &
                                                     " , sort_seq    " &
                                                " FROM " &
                                                    " transport_setup_details   " &
                                                " WHERE " &
                                                    " tran_set_hdr_id = " & tran_set_hdr_id &
                                                " ORDER BY " &
                                                        " row_seq, tran_set_dtl_id " &
                                                  " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            con.Open()
            cmd = New OracleCommand(query, con)
            daTransSetup.SelectCommand = cmd
            daTransSetup.Fill(dsTransSetup)

            For Each drTranssetup As DataRow In dsTransSetup.Tables(0).Rows
                l_TransSetup = New TransSetupInfo
                l_TransSetup.row_seq = drTranssetup("row_seq").ToString
                l_TransSetup.allow_flag = drTranssetup("allow_flag").ToString
                l_TransSetup.image_type = drTranssetup("image_type").ToString
                l_TransSetup.seat_row = drTranssetup("seat_row").ToString
                l_TransSetup.seat_col = drTranssetup("seat_col").ToString
                l_TransSetup.image_width = drTranssetup("image_width").ToString
                l_TransSetup.image_height = drTranssetup("image_height").ToString
                l_TransSetup.padding_left = drTranssetup("padding_left").ToString
                l_TransSetup.padding_right = drTranssetup("padding_right").ToString
                l_TransSetup.padding_top = drTranssetup("padding_top").ToString
                l_TransSetup.padding_bottom = drTranssetup("padding_bottom").ToString
                l_TransSetup.section = drTranssetup("section").ToString
                l_TransSetup.external_left_image = drTranssetup("external_left_image").ToString
                l_TransSetup.external_right_image = drTranssetup("external_right_image").ToString
                l_TransSetup.external_image_width = drTranssetup("external_image_width").ToString
                l_TransSetup.external_image_height = drTranssetup("external_image_height").ToString
                l_TransSetup.show_in_report_flag = drTranssetup("show_in_report_flag").ToString
                l_TransSetup.show_in_screen_flag = drTranssetup("show_in_screen_flag").ToString
                l_TransSetup.sort_seq = drTranssetup("sort_seq").ToString
                l_TransSetup.RowCount = drTranssetup("rows_count")
                l_TransSetup.tran_set_hdr_id = drTranssetup("tran_set_hdr_id").ToString
                l_TransSetup.tran_set_dtl_id = drTranssetup("tran_set_dtl_id").ToString

                If drTranssetup("seat_row").ToString <> "" Then
                    l_TransSetup.seat_row = drTranssetup("seat_row").ToString
                Else
                    l_TransSetup.seat_row = " "
                End If
                If drTranssetup("seat_col").ToString <> "" Then
                    l_TransSetup.seat_col = drTranssetup("seat_col").ToString
                Else
                    l_TransSetup.seat_col = " "
                End If
                If drTranssetup("external_left_image").ToString <> "" Then
                    l_TransSetup.external_left_image = drTranssetup("external_left_image").ToString
                Else
                    l_TransSetup.external_left_image = " "
                End If
                If drTranssetup("external_right_image").ToString <> "" Then
                    l_TransSetup.external_right_image = drTranssetup("external_right_image").ToString
                Else
                    l_TransSetup.external_right_image = " "
                End If
                If drTranssetup("external_image_width").ToString <> "" Then
                    l_TransSetup.external_image_width = drTranssetup("external_image_width").ToString
                Else
                    l_TransSetup.external_image_width = " "
                End If
                If drTranssetup("external_image_height").ToString <> "" Then
                    l_TransSetup.external_image_height = drTranssetup("external_image_height").ToString
                Else
                    l_TransSetup.external_image_height = " "
                End If
                If drTranssetup("sort_seq").ToString <> "" Then
                    l_TransSetup.sort_seq = drTranssetup("sort_seq").ToString
                Else
                    l_TransSetup.sort_seq = " "
                End If
                l_TransSetup.ErrMsg = "SUCCESS"
                TransSetupDtlList.Add(l_TransSetup)
            Next

        Catch ex As Exception
            l_TransSetup = New TransSetupInfo
            l_TransSetup.ErrMsg = ex.Message.ToString.Replace("""", "'")
            TransSetupDtlList.Add(l_TransSetup)
        Finally
            dsTransSetup.Clear()
            daTransSetup.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return TransSetupDtlList
    End Function

    Public Class TransSetupInfo

        Private _row_seq As String
        Private _allow_flag As String
        Private _image_type As String
        Private _seat_row As String
        Private _seat_col As String
        Private _image_width As String
        Private _image_height As String
        Private _padding_left As String
        Private _padding_right As String
        Private _padding_top As String
        Private _padding_bottom As String
        Private _section As String
        Private _external_left_image As String
        Private _external_right_image As String
        Private _external_image_width As String
        Private _external_image_height As String
        Private _show_in_report_flag As String
        Private _show_in_screen_flag As String
        Private _sort_seq As String
        Private _ErrMsg As String
        Private _RowCount As String
        Private _tran_set_hdr_id As String
        Private _tran_set_dtl_id As String


        Public Property row_seq() As String
            Get
                Return Me._row_seq
            End Get
            Set(ByVal value As String)
                If Me._row_seq <> value Then
                    Me._row_seq = value
                End If
            End Set
        End Property

        Public Property allow_flag() As String
            Get
                Return Me._allow_flag
            End Get
            Set(ByVal value As String)
                If Me._allow_flag <> value Then
                    Me._allow_flag = value
                End If
            End Set
        End Property


        Public Property image_type() As String
            Get
                Return Me._image_type
            End Get
            Set(ByVal value As String)
                If Me._image_type <> value Then
                    Me._image_type = value
                End If
            End Set
        End Property

        Public Property seat_row() As String
            Get
                Return Me._seat_row
            End Get
            Set(ByVal value As String)
                If Me._seat_row <> value Then
                    Me._seat_row = value
                End If
            End Set
        End Property

        Public Property seat_col() As String
            Get
                Return Me._seat_col
            End Get
            Set(ByVal value As String)
                If Me._seat_col <> value Then
                    Me._seat_col = value
                End If
            End Set
        End Property

        Public Property image_width() As String
            Get
                Return Me._image_width
            End Get
            Set(ByVal value As String)
                If Me._image_width <> value Then
                    Me._image_width = value
                End If
            End Set
        End Property
        Public Property image_height() As String
            Get
                Return Me._image_height
            End Get
            Set(ByVal value As String)
                If Me._image_height <> value Then
                    Me._image_height = value
                End If
            End Set
        End Property


        Public Property padding_left() As String
            Get
                Return Me._padding_left
            End Get
            Set(ByVal value As String)
                If Me._padding_left <> value Then
                    Me._padding_left = value
                End If
            End Set
        End Property

        Public Property padding_right() As String
            Get
                Return Me._padding_right
            End Get
            Set(ByVal value As String)
                If Me._padding_right <> value Then
                    Me._padding_right = value
                End If
            End Set
        End Property

        Public Property padding_top() As String
            Get
                Return Me._padding_top
            End Get
            Set(ByVal value As String)
                If Me._padding_top <> value Then
                    Me._padding_top = value
                End If
            End Set
        End Property

        Public Property padding_bottom() As String
            Get
                Return Me._padding_bottom
            End Get
            Set(ByVal value As String)
                If Me._padding_bottom <> value Then
                    Me._padding_bottom = value
                End If
            End Set
        End Property

        Public Property section() As String
            Get
                Return Me._section
            End Get
            Set(ByVal value As String)
                If Me._section <> value Then
                    Me._section = value
                End If
            End Set
        End Property

        Public Property external_left_image() As String
            Get
                Return Me._external_left_image
            End Get
            Set(ByVal value As String)
                If Me._external_left_image <> value Then
                    Me._external_left_image = value
                End If
            End Set
        End Property

        Public Property external_right_image() As String
            Get
                Return Me._external_right_image
            End Get
            Set(ByVal value As String)
                If Me._external_right_image <> value Then
                    Me._external_right_image = value
                End If
            End Set
        End Property

        Public Property external_image_width() As String
            Get
                Return Me._external_image_width
            End Get
            Set(ByVal value As String)
                If Me._external_image_width <> value Then
                    Me._external_image_width = value
                End If
            End Set
        End Property

        Public Property external_image_height() As String
            Get
                Return Me._external_image_height
            End Get
            Set(ByVal value As String)
                If Me._external_image_height <> value Then
                    Me._external_image_height = value
                End If
            End Set
        End Property

        Public Property show_in_report_flag() As String
            Get
                Return Me._show_in_report_flag
            End Get
            Set(ByVal value As String)
                If Me._show_in_report_flag <> value Then
                    Me._show_in_report_flag = value
                End If
            End Set
        End Property

        Public Property show_in_screen_flag() As String
            Get
                Return Me._show_in_screen_flag
            End Get
            Set(ByVal value As String)
                If Me._show_in_screen_flag <> value Then
                    Me._show_in_screen_flag = value
                End If
            End Set
        End Property

        Public Property sort_seq() As String
            Get
                Return Me._sort_seq
            End Get
            Set(ByVal value As String)
                If Me._sort_seq <> value Then
                    Me._sort_seq = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property tran_set_hdr_id() As String
            Get
                Return Me._tran_set_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._tran_set_hdr_id <> value Then
                    Me._tran_set_hdr_id = value
                End If
            End Set
        End Property

        Public Property tran_set_dtl_id() As String
            Get
                Return Me._tran_set_dtl_id
            End Get
            Set(ByVal value As String)
                If Me._tran_set_dtl_id <> value Then
                    Me._tran_set_dtl_id = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageTransportDtls(ByVal TransSetupXML As String) As String
        If HttpContext.Current.Session("userName") Is Nothing Then
            Return "Session Expired"
        End If

        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result As String = "SUCCESS|"

        Try

            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = trans
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(TransSetupXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            cmd = New OracleCommand("ads_team_event_pkg.mng_trans_set_dtls", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_TEAM_TRANS_SET_DTL_XML", OracleType.Clob).Value = IIf(templob Is Nothing, DBNull.Value, templob)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()

            result = String.Format("{0}", ErrMsg.Value.ToString.Trim)
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result

    End Function

    ''Transport Setup - End
    '' Injury Progress Tab - Begin

    Protected Sub rgInjProgress_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInjProgress.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                injProgress = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("inj_pro_id").ToString
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgInjProgress.AllowFilteringByColumn = True
            ClearFilterExpression(rgInjProgress)
            rgInjProgress.Rebind()
            TryCast(rgInjProgress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjProgressShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgInjProgress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjProgressShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgInjProgress.AllowFilteringByColumn = False
            rgInjProgress.Rebind()
            TryCast(rgInjProgress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjProgressShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgInjProgress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjProgressShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgInjProgress)
        End If

        If e.CommandName = "Sort" Then
            rgInjProgress.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgInjProgress.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgInjProgress.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgInjProgress.AllowFilteringByColumn = False
            ClearFilterExpression(rgInjProgress)
            rgInjProgress.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_injProgId As String = ""
            Dim l_injProgDesc As String = ""
            Dim l_dispSeq As String = ""
            Dim l_dispFlag As String = ""
            Dim l_mode As String = ""
            Dim cbDispFlag As CheckBox = DirectCast(e.Item.FindControl("cbdisplayflag"), CheckBox)

            If e.CommandName = "PerformInsert" Then
                l_injProgDesc = TryCast(e.Item.FindControl("rtbInjProgDesc"), RadTextBox).Text
                l_dispSeq = TryCast(e.Item.FindControl("rntbInjProgSeq"), RadNumericTextBox).Text
                l_dispFlag = IIf(cbDispFlag.Checked = True, "Y", "N")
                l_injProgId = ""
                l_mode = "INSERT"
            ElseIf e.CommandName = "Update" Then
                l_injProgDesc = TryCast(e.Item.FindControl("rtbInjProgDesc"), RadTextBox).Text
                l_dispSeq = TryCast(e.Item.FindControl("rntbInjProgSeq"), RadNumericTextBox).Text
                l_dispFlag = IIf(cbDispFlag.Checked = True, "Y", "N")
                l_injProgId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("inj_pro_id").ToString
                l_mode = "UPDATE"
            Else
                l_injProgDesc = ""
                l_dispFlag = ""
                l_dispSeq = ""
                l_injProgId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("inj_pro_id").ToString
                l_mode = "DELETE"
            End If
            InjuryProgress_Insert_Update(l_injProgId, l_injProgDesc, l_dispSeq, l_dispFlag, l_mode)
        End If

    End Sub

    Protected Sub rgInjProgress_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInjProgress.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgInjProgress As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgInjProgress.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            Dim imgEdit As ImageButton = TryCast(dataItem("EditInjProg").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("DeleteInjProg").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewInjProgdButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkInjProgressInsert"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkInjProgressShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkInjProgressClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkInjProgressInsert"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkInjProgressInsert"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewInjProgdButton"), ImageButton).Visible = False
                Dim lnkInjProgressInsert As LinkButton = DirectCast(cmdItem.FindControl("lnkInjProgressInsert"), LinkButton)
                lnkInjProgressInsert.Text = "Edit Injury Progress : " + DataBinder.Eval(e.Item.DataItem, "inj_prog_description").ToString
                lnkInjProgressInsert.OnClientClick = "return false"
                lnkInjProgressInsert.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkInjProgressClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkInjProgressShowFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgInjProgress.MasterTableView.IsItemInserted Then
                Dim Item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(Item.FindControl("rtbInjProgDesc"), RadTextBox).Focus()
                TryCast(Item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(Item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(Item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            'For Tab key Purpose while updating
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgInjProgress.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbInjProgDesc"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If rgInjProgress.EditIndexes.Count > 0 Or rgInjProgress.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    btnDelete.Visible = False
                End If
            End If
        End If

    End Sub

    Protected Sub InjuryProgress_Insert_Update(ByVal l_injProgId As String, ByVal l_injProgDesc As String, ByVal l_dispSeq As String, ByVal l_dispFlag As String, ByVal l_mode As String)
        Dim errMsg, injProgId As New OracleParameter
        Dim query As String = ""
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            query = " DECLARE  " &
                           " l_err_point NUMBER := 0 ;  " &
                        " BEGIN  " &
                            " IF :P_MODE = 'INSERT' THEN  " &
                                    " l_err_point := 1 ;  " &
                                        " INSERT INTO injury_progress  " &
                                        " (  " &
                                                " description  " &
                                                " , display_flag  " &
                                                " , display_sequence  " &
                                        " )  " &
                                        " VALUES  " &
                                        " (  " &
                                                " :P_DESCRIPTION  " &
                                                " , :P_DISPLAY_FLAG  " &
                                                " , :P_DISPLAY_SEQUENCE  " &
                                        " )  " &
                            " RETURNING INJ_PRO_ID INTO :P_INJ_PRO_ID ;  " &
                    " ELSIF :P_MODE = 'UPDATE' THEN  " &
                            " l_err_point := 2 ;  " &
                                " UPDATE  " &
                                        " injury_progress  " &
                                " SET  " &
                                        " description      = :P_DESCRIPTION  " &
                                        " , display_flag     = :P_DISPLAY_FLAG  " &
                                        " , display_sequence = :P_DISPLAY_SEQUENCE  " &
                                " WHERE  " &
                                        " inj_pro_id = :P_INJ_PRO_ID ;  " &
                    " ELSIF :P_MODE = 'DELETE' THEN  " &
                            " l_err_point := 3 ;  " &
                                        " DELETE FROM injury_progress WHERE inj_pro_id = :P_INJ_PRO_ID ;  " &
                    " END IF ;  " &
                            " :P_MESSAGE := 'SUCCESS' ;  " &
                    " EXCEPTION  " &
                        " WHEN OTHERS THEN  " &
                                " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE INJURY PROGRESS-  ' || SQLERRM ;  " &
                    " ROLLBACK ;  " &
        " END ;  "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            injProgId = New OracleParameter("P_INJ_PRO_ID", OracleType.Number, 10)
            injProgId.Direction = ParameterDirection.InputOutput
            If l_injProgId = "" Then
                injProgId.Value = DBNull.Value
            Else
                injProgId.Value = l_injProgId
            End If
            cmd.Parameters.Add(injProgId)

            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 255).Value = l_injProgDesc
            cmd.Parameters.Add("P_DISPLAY_SEQUENCE", OracleType.Number, 3).Value = IIf(l_dispSeq = "", DBNull.Value, l_dispSeq)
            cmd.Parameters.Add("P_DISPLAY_FLAG", OracleType.VarChar, 1).Value = l_dispFlag
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_mode
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If l_mode = "INSERT" Or l_mode = "UPDATE" Then
                    injProgress = injProgId.Value.ToString
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()

        End Try
    End Sub

    Protected Sub rgInjProgress_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInjProgress.PreRender

        If injProgress = "" Then
            If rgInjProgress.Items.Count > 0 And rgInjProgress.EditIndexes.Count = 0 And Not rgInjProgress.MasterTableView.IsItemInserted And rgInjProgress.SelectedIndexes.Count = 0 Then
                rgInjProgress.Items(0).Selected = True
                rgInjProgress.SelectedIndexes.Add(0)
            End If
        Else
            If rgInjProgress.MasterTableView.FindItemByKeyValue("inj_pro_id", Convert.ToDecimal(injProgress)) IsNot Nothing Then
                rgInjProgress.MasterTableView.FindItemByKeyValue("inj_pro_id", Convert.ToDecimal(injProgress)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgInjProgress.AllowFilteringByColumn Then
                TryCast(rgInjProgress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjProgressShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgInjProgress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjProgressShowFilter"), LinkButton).CommandName = "RemoveFilter"
                TryCast(rgInjProgress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjProgressClearFilter"), LinkButton).Visible = True
            ElseIf Not rgInjProgress.AllowFilteringByColumn Then
                TryCast(rgInjProgress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjProgressShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgInjProgress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjProgressShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgInjProgress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjProgressClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub
    '' Injury Progress Tab - End

    '' Treatment Medical Codes Tab - Begin

    Protected Sub rgTreatmentMedicalCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTreatmentMedicalCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgTreatmentMedicalCodes As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgTreatmentMedicalCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkTrmntShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTrmntFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTreatmentMedicalCodes"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkTreatmentMedicalCodes"), LinkButton).Style.Add("Cursor", "default")
            End If


            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkTreatmentMedicalCodes As LinkButton = DirectCast(cmdItem.FindControl("lnkTreatmentMedicalCodes"), LinkButton)
                lnkTreatmentMedicalCodes.Text = "Edit Treatment Medical Code :  " + DataBinder.Eval(e.Item.DataItem, "cptCode".ToString)
                lnkTreatmentMedicalCodes.OnClientClick = "return false"
                lnkTreatmentMedicalCodes.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkTrmntFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTrmntShowFilter"), LinkButton).Visible = False

            Else
                btnDelete.OnClientClick = String.Format("return confirm('Are you sure you want to delete this Treatment Medical Code - {0}?');", TryCast(dataItem.FindControl("lblCPTCode"), Label).Text)
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTreatmentMedicalCodes.MasterTableView.IsItemInserted Then
                Dim Item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(Item.FindControl("rtbCPTCode"), RadTextBox).Focus()
                TryCast(Item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(Item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(Item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            'For Tab key Purpose while updating
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTreatmentMedicalCodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCPTCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If rgTreatmentMedicalCodes.EditIndexes.Count > 0 Or rgTreatmentMedicalCodes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    btnDelete.Visible = False
                End If
            End If
        End If
    End Sub

    Protected Sub rgTreatmentMedicalCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTreatmentMedicalCodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                trmt_med_cod_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("trmtMedCodeId").ToString
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgTreatmentMedicalCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgTreatmentMedicalCodes)
            rgTreatmentMedicalCodes.Rebind()
            TryCast(rgTreatmentMedicalCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmntShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgTreatmentMedicalCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmntShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgTreatmentMedicalCodes.AllowFilteringByColumn = False
            rgTreatmentMedicalCodes.Rebind()
            TryCast(rgTreatmentMedicalCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmntShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTreatmentMedicalCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmntShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTreatmentMedicalCodes)
        End If

        If e.CommandName = "Sort" Then
            rgTreatmentMedicalCodes.Rebind()
        End If

        ''Not to select other rows when insert or edit operation is performed in a particular row
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgTreatmentMedicalCodes.ClientSettings.Selecting.AllowRowSelect = False

        Else
            rgTreatmentMedicalCodes.ClientSettings.Selecting.AllowRowSelect = True

        End If
        If e.CommandName = "InitInsert" Then
            rgTreatmentMedicalCodes.AllowFilteringByColumn = False
            ClearFilterExpression(rgTreatmentMedicalCodes)
            rgTreatmentMedicalCodes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_cpt_code As String = ""
            Dim l_description As String = ""
            Dim l_treatment_based As String = ""
            Dim l_trmt_med_cod_id As String = ""
            Dim l_mode As String = ""
            If e.CommandName = "PerformInsert" Then
                l_cpt_code = TryCast(e.Item.FindControl("rtbCPTCode"), RadTextBox).Text
                l_description = TryCast(e.Item.FindControl("rtbDescription"), RadTextBox).Text
                l_treatment_based = TryCast(e.Item.FindControl("rcbETTreatmentBase"), RadComboBox).SelectedValue
                l_trmt_med_cod_id = ""
                l_mode = "INSERT"
            ElseIf e.CommandName = "Update" Then
                l_cpt_code = TryCast(e.Item.FindControl("rtbCPTCode"), RadTextBox).Text
                l_description = TryCast(e.Item.FindControl("rtbDescription"), RadTextBox).Text
                l_treatment_based = TryCast(e.Item.FindControl("rcbETTreatmentBase"), RadComboBox).SelectedValue
                l_trmt_med_cod_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("trmtMedCodeId").ToString
                l_mode = "UPDATE"
            Else
                l_cpt_code = ""
                l_description = ""
                l_treatment_based = ""
                l_trmt_med_cod_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("trmtMedCodeId").ToString
                l_mode = "DELETE"
            End If
            TreatmentMedicalCodes_Insert_Update_Delete(l_trmt_med_cod_id, l_cpt_code, l_description, l_treatment_based, l_mode)
        End If
    End Sub

    Protected Sub TreatmentMedicalCodes_Insert_Update_Delete(ByVal l_trmt_med_cod_id As String, ByVal l_cpt_code As String, ByVal l_description As String, ByVal l_treatment_based As String, ByVal l_mode As String)
        Dim errMsg, TrmtMedCodId As New OracleParameter
        Dim query As String = ""
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            query = " DECLARE " &
                            " l_err_point NUMBER := 0 ; " &
                     " BEGIN  " &
                         " IF :P_MODE = 'INSERT' THEN " &
                                 " l_err_point := 1 ; " &
                                     " INSERT INTO treatment_medical_codes " &
                                     " ( " &
                                         " cpt_code                        " &
                                         " , description " &
                                         " , treatment_based " &
                                     " ) " &
                                     " VALUES " &
                                     " ( " &
                                        " :P_CPT_CODE " &
                                        " , :P_DESCRIPTION " &
                                        ", :P_TREATMENT_BASED " &
                                     " ) " &
                                     " RETURNING TRMT_MED_COD_ID INTO :P_TRMT_MED_COD_ID ; " &
                            " ELSIF :P_MODE = 'UPDATE' THEN " &
                                     " l_err_point := 2 ; " &
                                         " UPDATE " &
                                             " treatment_medical_codes " &
                                         " SET " &
                                             " cpt_code = :P_CPT_CODE " &
                                             " , description = :P_DESCRIPTION " &
                                             " , treatment_based =  :P_TREATMENT_BASED " &
                                         " WHERE " &
                                             " trmt_med_cod_id = :P_TRMT_MED_COD_ID ; " &
                            " ELSIF :P_MODE = 'DELETE' THEN " &
                                     " l_err_point := 3 ; " &
                                         "DELETE FROM treatment_medical_codes WHERE trmt_med_cod_id = :P_TRMT_MED_COD_ID ; " &
                            " END IF ; " &
                    " :P_MESSAGE := 'SUCCESS' ; " &
                " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                        " :P_MESSAGE := ' ERROR '|| l_err_point || 'IN MANAGE TREATMENT MEDICAL CODES- ' || SQLERRM ; " &
                        " ROLLBACK ; " &
                " END ; "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            TrmtMedCodId = New OracleParameter("P_TRMT_MED_COD_ID", OracleType.Number, 10)
            TrmtMedCodId.Direction = ParameterDirection.InputOutput
            If l_trmt_med_cod_id = "" Then
                TrmtMedCodId.Value = DBNull.Value
            Else
                TrmtMedCodId.Value = l_trmt_med_cod_id
            End If
            cmd.Parameters.Add(TrmtMedCodId)
            cmd.Parameters.Add("P_CPT_CODE", OracleType.VarChar, 10).Value = l_cpt_code
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 255).Value = l_description.ToUpper
            cmd.Parameters.Add("P_TREATMENT_BASED", OracleType.VarChar, 10).Value = l_treatment_based
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_mode
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If l_mode = "INSERT" Or l_mode = "UPDATE" Then
                    trmt_med_cod_id = TrmtMedCodId.Value.ToString
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub


    Protected Sub rgTreatmentMedicalCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTreatmentMedicalCodes.PreRender

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If trmt_med_cod_id = "" Then
                If rgTreatmentMedicalCodes.Items.Count > 0 And rgTreatmentMedicalCodes.EditIndexes.Count = 0 And Not rgTreatmentMedicalCodes.MasterTableView.IsItemInserted And rgTreatmentMedicalCodes.SelectedIndexes.Count = 0 Then
                    rgTreatmentMedicalCodes.Items(0).Selected = True
                    rgTreatmentMedicalCodes.SelectedIndexes.Add(0)
                End If
            Else
                If rgTreatmentMedicalCodes.MasterTableView.FindItemByKeyValue("trmtMedCodeId", Convert.ToDecimal(trmt_med_cod_id)) IsNot Nothing Then
                    rgTreatmentMedicalCodes.MasterTableView.FindItemByKeyValue("trmtMedCodeId", Convert.ToDecimal(trmt_med_cod_id)).Selected = True
                End If
            End If

            If rgTreatmentMedicalCodes.AllowFilteringByColumn Then
                TryCast(rgTreatmentMedicalCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmntShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgTreatmentMedicalCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmntShowFilter"), LinkButton).CommandName = "RemoveFilter"
                TryCast(rgTreatmentMedicalCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmntFilter"), LinkButton).Visible = True
            ElseIf Not rgTreatmentMedicalCodes.AllowFilteringByColumn Then
                TryCast(rgTreatmentMedicalCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmntShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgTreatmentMedicalCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmntShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgTreatmentMedicalCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmntFilter"), LinkButton).Visible = False

            End If

        End If
    End Sub
End Class


