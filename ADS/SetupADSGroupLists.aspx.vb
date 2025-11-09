'================================================================================================================================
' Purpose : To Setup ADS GroupLists.

'   Who             When           What
'' --------        -------        -------
''  Bala          18-Mar-15        Intial
''
''  Revathy        09-10-15         Made changes for enter key and show filter
''
''  Revathy        09-14-2015       Made Changes for Tab index DatePicker issue.
''
''  Uma          02-oct-2015        Assigned Datasource on Tabclick, row selecting, Grid Height Alignments Changes
'' ================================================================================================================================
'  Grid used
'  1. rgAthTrainer - EntityDataSource - edsAthTrainer
''
''  Manimaran.M                       09-10-2015          To add Upload Function    
''
''  Balkis                            02-Nov-2015         Fix Show/Hide filter Alignment, allow upper and lower cases in filters.
''
'' Manimaran.M                        20-NOV-2015         Fix filter problem while add
''
'' Manimaran.M                        18-Dec-2015         while click user access, portal users tab without select group,did not rebind these grids.
''
'' Dhamu                                13-Jan-2016         Allow to copy Doctor order template with in the group
''
'' Dhamu                                13-Jan-2016         modified parameter l_new_doc_order_temp_id instead of l_doc_order_temp_id to add doc_order_temp_details table
''
'' Bala.A                               04-Mar-2016         Revisit page.
''
'' Bala.A                               14-Mar-2016         Changed to DataKeyValue in lower case 
''
'' Surendar.R                           13-Sep-2016         To add style sheet
''
'' Poorna K                             11-16-2016          Changes made in DateFormat for Filter
''
'' Sridevi K R                          12-26-2016          Change to Client Attachments
''
'' Saranya R                            10-Mar-2017         Added Cerified_trainer_flag in rgAthTrainer grid
'' ,Poorna K                                                Added NPI_NUMBER in rgAthTrainer grid

'' Sowndarya AN                         19-Jun-2017         Added Nutrition Forms tab.
''
'' PRIYANKA C.S.                        30-Jun-2017         Added Nutritionist tab.
''
'' Shabitha S                           15-Sep-2017         Added New Column Softcare TIN Extension in Athletic Trainers Tab.
''
'' Shabitha S                           19-Sep-2017         Changed rad numeric text box to Rad Text Box to save Values like 02 in rgAthTrainer.
''
'' krishnamoorthy                       27-Sep-2017         Added New Column Certify in Nutritionist Tab.
''                                                          Changed Caption And Position Of Certify And Credential Column In Nutrition Tab.
''                                                          Changed Caption Of Display,Certified And Credentialed Column In Nutrition Tab.
''                                                          Fix Show/Hide Filter Alignment In Nutrition Forms Tab.
''
'' Priyanka C.S.                        31-Jan-2019         Fixed connectionstring issue.
''
'' Sruthi G                             21-June-2019        Fixed connection string.
''
'' Sruthi G                             27-MAr-2020         cloud migration
''
'' Roselin Monica J                     02-Dec-2020         Added display_flag column in Sports Locations tab
''
'' Ramsekar K,Yogesh
''  Monica V K,Haris                    13-Mar-2021         Added two new tabs Activate/InActivate Students and Default student Password.
''
'' Haris                                15-Mar-2021         Added a new report for rbPrintExcel in default student password tab and (Hidden the
''                                                          Activate/ InActivate Student Tab as per Ravi said)
''
'' Haris                                5-Apr-2021          To hide the Default Student Password tab 

'' Theepan Raj / Sibiyarasu S           08-Aug-2024          To add a grid (Missing Treatment) through window, insert a Body Part/Body Area from source grp to destination grp,
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class ADS_SetupADSGroupLists
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim DetailName As String
    Dim AthTrainerkey As String = ""
    Dim Sportykey As String = ""
    Dim BodyAreakey As String = ""
    Dim PlayStatuskey As String = ""
    Dim ReportPeriodkey As String = ""
    Dim AttTypKey As String = ""
    Dim MedProviderkey As String = ""
    Dim SportsLockey As String = ""
    Dim ProtectiveGears As String = ""
    Dim EventTypkey As String = ""
    Dim TrainingCatekey As String = ""
    Dim VirtualFilekey As String = ""
    Dim AdminDocskey As String = ""
    Dim TobeSignKey As String = ""
    Dim MedicalHiskey As String = ""
    Dim Allergykey As String = ""
    Dim ucPortalUsers, ucUserAccess As System.Web.UI.UserControl
    Dim Lname As String
    Dim wsBackstage As New wsBackStage
    Private l_ConnStr As Object

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        'TryCast(TryCast(ucSearchGroup.FindControl("rwFindGroup"), RadWindow).Controls(0).FindControl("rgFindGroup"), RadGrid).MasterTableView.GetColumn("TaxID").Display = False

        edsAthTrainer.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSAthTrainerPlayStatusModel")
        edsAthTrainerType.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSAthTrainerPlayStatusModel")
        edsSports.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSAthTrainerPlayStatusModel")
        edsStuSports.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSAthTrainerPlayStatusModel")
        edsGrpBodyAreas.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSAthTrainerPlayStatusModel")
        sdsBodyAreas.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        edsPlayStatus.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSAthTrainerPlayStatusModel")
        edsReportPeriods.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSGroupRepPeriodEventTypeModel")
        edsAttTypes.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSGroupRepPeriodEventTypeModel")
        edsAthleticDoctors.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSGroupRepPeriodEventTypeModel")
        edsSportLocations.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSGroupRepPeriodEventTypeModel")
        edsProtectiveGears.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSGroupRepPeriodEventTypeModel")
        edsEventTypes.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSGroupRepPeriodEventTypeModel")
        edsTrainCategory.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSTrainingCatDocOrderModel")
        edsStuVirtualFileSetup.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSTrainingCatDocOrderModel")
        edsAttachmentTypes.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSTrainingCatDocOrderModel")
        edsGrpCompDocs.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSTrainingCatDocOrderModel")
        edsCompDocRPeriods.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSTrainingCatDocOrderModel")
        edsAcademicPeriods.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSTrainingCatDocOrderModel")
        edsMedicalHis.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSTrainingCatDocOrderModel")
        edsFillDescription.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSTrainingCatDocOrderModel")
        edsAllergy.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSTrainingCatDocOrderModel")
        'edsDoctorOrderTemp.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSTrainingCatDocOrderModel")
        sdsDocOrderTemp.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsNutritionForms.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        SDSNutritionist.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsActiveSport.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsSportDesc.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsStudents.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        hfSaveChang.Value = ""
        TryCast(ucGroupForGridgrp.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim rcbGrp As RadComboBox = TryCast(ucGroupForGridgrp.FindControl("rcbGroup"), RadComboBox)
        rcbGrp.OnClientSelectedIndexChanged = "rcbGrp_SelectedIndexChanged"

        '' Copy Play Status Destination Group  events 
        TryCast(ucGroupForGridPlay.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim rcbGroupPlayStaus As RadComboBox = TryCast(ucGroupForGridPlay.FindControl("rcbGroup"), RadComboBox)
        rcbGroupPlayStaus.OnClientSelectedIndexChanged = "rcbGroupPlayStaus_SelectedIndexChanged"
        Dim Group As RadComboBox = TryCast(ucGroupForGridPlay.FindControl("rcbGroup"), RadComboBox)
        rcbGroupPlayStaus.OnClientDropDownClosed = "rcbGroupPlayStaus_OnClientDropDownClosed"

        '' Copy Doctor Order Template Destination Group  events 
        TryCast(ucGroupForGridDoctor.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim rcbGroupDocOrder As RadComboBox = TryCast(ucGroupForGridDoctor.FindControl("rcbGroup"), RadComboBox)
        rcbGroupDocOrder.OnClientSelectedIndexChanged = "rcbGroupDocOrder_SelectedIndexChanged"
        rcbGroupDocOrder.OnClientTextChange = "rcbGroupDocOrder_OnClientTextChange"

        AddHandler rcbGrp.SelectedIndexChanged, AddressOf rcbAddGroup_SelectedIndexChanged
        rcbGrp.AutoPostBack = True

        If Not Page.IsPostBack Then
            rtsADSGroupSetup_TabClick(rtsADSGroupSetup, New Telerik.Web.UI.RadTabStripEventArgs(rtsADSGroupSetup.SelectedTab))
        End If

        If rtsADSGroupSetup.SelectedTab.Text = "User Access" Then
            ucUserAccess = DirectCast(Page.LoadControl("~/Tools/ucUserAccess.ascx"), Web.UI.UserControl)
            If hfGroupId.Value <> "" Then
                TryCast(ucUserAccess.FindControl("hfGrpId"), HiddenField).Value = hfGroupId.Value
                TryCast(ucUserAccess.FindControl("hfApplicationName"), HiddenField).Value = hfAppName.Value
                TryCast(ucUserAccess.FindControl("hfBrowserHt"), HiddenField).Value = hfBrowHt.Value
                divUserAccess.Controls.Add(ucUserAccess)
                divPortalUser.Controls.Clear()
            Else
                TryCast(ucUserAccess.FindControl("hfGrpId"), HiddenField).Value = "0"
                TryCast(ucUserAccess.FindControl("hfApplicationName"), HiddenField).Value = "ADS"
                TryCast(ucUserAccess.FindControl("hfBrowserHt"), HiddenField).Value = hfBrowHt.Value
                divUserAccess.Controls.Add(ucUserAccess)
                divPortalUser.Controls.Clear()
            End If


        ElseIf rtsADSGroupSetup.SelectedTab.Text = "Portal Users" Then
            ucPortalUsers = DirectCast(Page.LoadControl("~/Tools/ucPortalUsers.ascx"), Web.UI.UserControl)
            If hfGroupId.Value <> "" Then
                TryCast(ucPortalUsers.FindControl("hfGrpId"), HiddenField).Value = hfGroupId.Value
                TryCast(ucPortalUsers.FindControl("hfApplicationName"), HiddenField).Value = hfAppName.Value
                TryCast(ucPortalUsers.FindControl("hfBrowserHt"), HiddenField).Value = hfBrowHt.Value
                divPortalUser.Controls.Add(ucPortalUsers)
                divUserAccess.Controls.Clear()
            Else
                TryCast(ucPortalUsers.FindControl("hfGrpId"), HiddenField).Value = "0"
                TryCast(ucPortalUsers.FindControl("hfApplicationName"), HiddenField).Value = "ADS"
                TryCast(ucPortalUsers.FindControl("hfBrowserHt"), HiddenField).Value = hfBrowHt.Value
                divPortalUser.Controls.Add(ucPortalUsers)
                divUserAccess.Controls.Clear()
            End If
        End If
    End Sub

    Protected Sub rtsADSGroupSetup_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsADSGroupSetup.TabClick
        If rtsADSGroupSetup.SelectedIndex = 0 Then
            rgAthTrainer.DataSourceID = "edsAthTrainer"
            rgAthTrainer.Rebind()

        ElseIf rtsADSGroupSetup.SelectedIndex = 1 Then
            rgSports.DataSourceID = "edsSports"
            rgSports.Rebind()

        ElseIf rtsADSGroupSetup.SelectedIndex = 2 Then
            rgBodyAreas.DataSourceID = "edsGrpBodyAreas"
            rgBodyAreas.Rebind()

        ElseIf rtsADSGroupSetup.SelectedIndex = 3 Then
            rgPlayStatus.DataSourceID = "edsPlayStatus"
            rgPlayStatus.Rebind()

        ElseIf rtsADSGroupSetup.SelectedIndex = 4 Then
            If hfGroupId.Value <> "" Then
                TryCast(ucUserAccess.FindControl("hfGrpId"), HiddenField).Value = hfGroupId.Value
                TryCast(ucUserAccess.FindControl("hfApplicationName"), HiddenField).Value = hfAppName.Value
                TryCast(ucUserAccess.FindControl("hfBrowserHt"), HiddenField).Value = hfBrowHt.Value
                TryCast(ucUserAccess.FindControl("rgUserAccess"), RadGrid).Rebind()
            Else
                TryCast(ucUserAccess.FindControl("hfGrpId"), HiddenField).Value = "0"
                TryCast(ucUserAccess.FindControl("hfApplicationName"), HiddenField).Value = "ADS"
                TryCast(ucUserAccess.FindControl("hfBrowserHt"), HiddenField).Value = hfBrowHt.Value
                TryCast(ucUserAccess.FindControl("rgUserAccess"), RadGrid).Rebind()

            End If

        ElseIf rtsADSGroupSetup.SelectedIndex = 5 Then
            If hfGroupId.Value <> "" Then
                TryCast(ucPortalUsers.FindControl("hfGrpId"), HiddenField).Value = hfGroupId.Value
                TryCast(ucPortalUsers.FindControl("hfApplicationName"), HiddenField).Value = hfAppName.Value
                TryCast(ucPortalUsers.FindControl("hfBrowserHt"), HiddenField).Value = hfBrowHt.Value
                TryCast(ucPortalUsers.FindControl("rgPortalUsers"), RadGrid).Rebind()
            Else
                TryCast(ucPortalUsers.FindControl("hfGrpId"), HiddenField).Value = "0"
                TryCast(ucPortalUsers.FindControl("hfApplicationName"), HiddenField).Value = "ADS"
                TryCast(ucPortalUsers.FindControl("hfBrowserHt"), HiddenField).Value = hfBrowHt.Value
                TryCast(ucPortalUsers.FindControl("rgPortalUsers"), RadGrid).Rebind()
            End If

        ElseIf rtsADSGroupSetup.SelectedIndex = 6 Then
            rgReportPeriods.DataSourceID = "edsReportPeriods"
            rgReportPeriods.Rebind()

        ElseIf rtsADSGroupSetup.SelectedIndex = 7 Then
            rgAttachmentTypes.DataSourceID = "edsAttTypes"
            rgAttachmentTypes.Rebind()

        ElseIf rtsADSGroupSetup.SelectedIndex = 8 Then
            rgMedProviders.DataSourceID = "edsAthleticDoctors"
            rgMedProviders.Rebind()

        ElseIf rtsADSGroupSetup.SelectedIndex = 9 Then
            rgSportsLoc.DataSourceID = "edsSportLocations"
            rgSportsLoc.Rebind()

        ElseIf rtsADSGroupSetup.SelectedIndex = 10 Then
            rgProtectiveGears.DataSourceID = "edsProtectiveGears"
            rgProtectiveGears.Rebind()

        ElseIf rtsADSGroupSetup.SelectedIndex = 11 Then
            rgEventTypes.DataSourceID = "edsEventTypes"
            rgEventTypes.Rebind()

        ElseIf rtsADSGroupSetup.SelectedIndex = 12 Then
            rgTrainCategories.DataSourceID = "edsTrainCategory"
            rgTrainCategories.Rebind()

        ElseIf rtsADSGroupSetup.SelectedIndex = 13 Then
            rgVirtualFiles.DataSourceID = "edsStuVirtualFileSetup"
            rgVirtualFiles.Rebind()

        ElseIf rtsADSGroupSetup.SelectedIndex = 14 Then
            rgAdminDocs.Rebind()

        ElseIf rtsADSGroupSetup.SelectedIndex = 15 Then
            rgMedicalHistory.DataSourceID = "edsMedicalHis"
            rgMedicalHistory.Rebind()

        ElseIf rtsADSGroupSetup.SelectedIndex = 16 Then
            rgAllergies.DataSourceID = "edsAllergy"
            rgAllergies.Rebind()

        ElseIf rtsADSGroupSetup.SelectedIndex = 17 Then
            If hfGroupId.Value = "" Then
                rgDoctorOrderTemplates.DataSource = ""
                rgDoctorOrderTemplates.DataSourceID = String.Empty
            Else
                rgDoctorOrderTemplates.DataSourceID = sdsDocOrderTemp.ID
            End If
            rgDoctorOrderTemplates.Rebind()
        ElseIf rtsADSGroupSetup.SelectedIndex = 18 Then
            rgNutritionForms.DataSourceID = "sdsNutritionForms"
        ElseIf rtsADSGroupSetup.SelectedIndex = 19 Then
            rgNutritionist.DataSourceID = "SDSNutritionist"
            rgNutritionist.Rebind()
        ElseIf rtsADSGroupSetup.SelectedIndex = 20 Then
            rcbActiveSport.Focus()
            rcbActiveSport.DataBind()
            hfSportID.Value = ""
            rcbActiveSport.ClearSelection()
            rcbActiveSport.Text = ""
            rgActiveStudents.MasterTableView.FilterExpression = ""
            ClearFilter(rgActiveStudents)
            rgActiveStudents.DataSource = ""
            rgActiveStudents.DataSourceID = String.Empty
            rgActiveStudents.Rebind()
        ElseIf rtsADSGroupSetup.SelectedIndex = 21 Then
            BindDefaultPassword()
            rcbSport.Text = ""
            rcbSport.ClearSelection()
            rtbPassword.Focus()
            rbPrintExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rcbAddGroup_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        Dim rcbGroup As RadComboBox = TryCast(sender, RadComboBox)
        If sender.SelectedValue <> "" Then
            rcbGroup.Focus()
            rgAthTrainer.Rebind()
            rtsADSGroupSetup_TabClick(rtsADSGroupSetup, New Telerik.Web.UI.RadTabStripEventArgs(rtsADSGroupSetup.SelectedTab))
        End If
    End Sub

    Protected Sub btnGrpSelect_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnGrpSelect.Click
        Dim sdr As OracleDataReader
        Dim rcbGrp As RadComboBox = TryCast(ucGroupForGridgrp.FindControl("rcbGroup"), RadComboBox)

        Try
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            cmd.Connection = con
            cmd.CommandText = " SELECT " &
                                          " g.grp_id " &
                                       "  , g.grp_num  " &
                                        ", g.name  " &
                                        ", g.amd_office_key " &
                              " FROM " &
                                        " groups g " &
                              " WHERE " &
                                        "g.grp_id=" & hfGroupId.Value
            con.Open()
            sdr = cmd.ExecuteReader()
            Dim rtbName As RadTextBox = DirectCast(rpbGroups.FindItemByValue("rpiGroups").FindControl("rtbName"), RadTextBox)
            Dim rcbGrpNum As RadComboBox = DirectCast(rpbGroups.Items(0).FindControl("ucGroupForGridGrp").FindControl("rcbGroup"), RadComboBox)
            If sdr.HasRows Then
                sdr.Read()
                rcbGrpNum.Text = sdr("grp_num").ToString
                rtbName.Text = sdr("name").ToString
                rgAthTrainer.Rebind()
                rtsADSGroupSetup_TabClick(rtsADSGroupSetup, New Telerik.Web.UI.RadTabStripEventArgs(rtsADSGroupSetup.SelectedTab))
                rcbGrp.ClearSelection()
                sdr.Close()
            End If
            sdr.Dispose()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in getting Group")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    '' Added Athletic Trainer Tab by Bala on 23-Feb-2016 - Begin
    Protected Sub edsAthTrainer_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAthTrainer.Inserted, edsAthTrainer.Updated
        If e.Exception Is Nothing Then
            AthTrainerkey = DirectCast(e.Entity, ADSAthTrainerPlayStatusModel.ATHLETIC_TRAINERS).ATH_TRAINER_ID
        End If
    End Sub

    Protected Sub edsAthTrainer_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAthTrainer.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)

        If rgAthTrainer.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgAthTrainer, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgAthTrainer_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAthTrainer.PreRender
        If AthTrainerkey = "" Then
            If rgAthTrainer.Items.Count > 0 And rgAthTrainer.EditIndexes.Count = 0 And Not rgAthTrainer.MasterTableView.IsItemInserted And rgAthTrainer.SelectedIndexes.Count = 0 Then
                rgAthTrainer.Items(0).Selected = True
                rgAthTrainer.SelectedIndexes.Add(0)
                rgAthTrainer.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgAthTrainer.MasterTableView.FindItemByKeyValue("ATH_TRAINER_ID", Convert.ToInt32(AthTrainerkey)) IsNot Nothing Then
                rgAthTrainer.MasterTableView.FindItemByKeyValue("ATH_TRAINER_ID", Convert.ToInt32(AthTrainerkey)).Selected = True
                rgAthTrainer.MasterTableView.FindItemByKeyValue("ATH_TRAINER_ID", Convert.ToInt32(AthTrainerkey)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgAthTrainer.AllowFilteringByColumn Then
            TryCast(rgAthTrainer.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAthTrainer.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAthTrainer.AllowFilteringByColumn Then
            TryCast(rgAthTrainer.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAthTrainer.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAthTrainer.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgAthTrainer_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAthTrainer.ItemCommand
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgAthTrainer As RadGrid = TryCast(sender, RadGrid)
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cbEDisp As CheckBox = DirectCast(e.Item.FindControl("cbEDisp"), CheckBox)
        Dim cbCertifiedAthFlag As CheckBox = DirectCast(e.Item.FindControl("cbCertifiedAthFlag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsAthTrainer.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbEDisp.Checked = True, "Y", "N")
            edsAthTrainer.InsertParameters("CERTIFIED_TRAINER_FLAG").DefaultValue = IIf(cbCertifiedAthFlag.Checked, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsAthTrainer.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbEDisp.Checked = True, "Y", "N")
            edsAthTrainer.UpdateParameters("CERTIFIED_TRAINER_FLAG").DefaultValue = IIf(cbCertifiedAthFlag.Checked, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgAthTrainer.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgAthTrainer.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Then
            Dim LastName As String = TryCast(dataItem.FindControl("lblLastName"), Label).Text
            Dim FirstName As String = TryCast(dataItem.FindControl("lblFirstName"), Label).Text
            DetailName = LastName & ", " & FirstName
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                AthTrainerkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ATH_TRAINER_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            AthTrainerkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgAthTrainer.AllowFilteringByColumn = True
            HCClearFilter(rgAthTrainer)
            rgAthTrainer.Rebind()
            TryCast(rgAthTrainer.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAthTrainer.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgAthTrainer.AllowFilteringByColumn = False
            rgAthTrainer.Rebind()
            TryCast(rgAthTrainer.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAthTrainer.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgAthTrainer)
        End If
        If e.CommandName = "InitInsert" Then
            rgAthTrainer.AllowFilteringByColumn = False
            HCClearFilter(rgAthTrainer)
            rgAthTrainer.MasterTableView.ClearSelectedItems()
            rgAthTrainer.Rebind()
        End If
    End Sub

    Protected Sub rgAthTrainer_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAthTrainer.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgAthTrainer As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgAthTrainer.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("AthTraEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("AthTraDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkAthleticShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAthleticClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddAthletic"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddAthletic"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddAthletic As LinkButton = DirectCast(cmdItem.FindControl("lnkAddAthletic"), LinkButton)
                lnkAddAthletic.Text = "Edit Athletic Trainers : " + DetailName
                lnkAddAthletic.OnClientClick = "return false"
                lnkAddAthletic.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAthleticClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAthleticShowHideFilter"), LinkButton).Visible = False
            End If

            If rgAthTrainer.EditIndexes.Count > 0 Or rgAthTrainer.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    btnDelete.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAthTrainer.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbFirstName As RadTextBox = TryCast(edititem("FIRST_NAME").FindControl("rtbFirstName"), RadTextBox)
                    rtbFirstName.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 8
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAthTrainer.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbFirstName As RadTextBox = TryCast(edititem("FIRST_NAME").FindControl("rtbFirstName"), RadTextBox)
                    rtbFirstName.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 7
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 8
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgAthTrainer_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAthTrainer.ItemInserted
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

    Protected Sub rgAthTrainer_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAthTrainer.ItemUpdated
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

    Protected Sub rgAthTrainer_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAthTrainer.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    '' Added Athletic Trainer Tab by Bala on 23-Feb-2016 - End
    '' Added Sports Tab by Bala on 23-Feb-2016 - Begin
    Protected Sub edsSports_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSports.Inserted
        If e.Exception Is Nothing Then
            Sportykey = DirectCast(e.Entity, ADSAthTrainerPlayStatusModel.GROUP_SPORTS).GRP_SPORT_ID
        End If
    End Sub

    Protected Sub edsSports_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSports.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)

        If rgSports.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgSports, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgSports_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSports.ItemCommand
        If e.CommandName = "InitInsert" Then
            rgSports.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgSports.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgSports.AllowFilteringByColumn = True
            HCClearFilter(rgSports)
            rgSports.Rebind()
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgSports.AllowFilteringByColumn = False
            rgSports.Rebind()
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgSports)
        End If
        If e.CommandName = "InitInsert" Then
            rgSports.AllowFilteringByColumn = False
            HCClearFilter(rgSports)
            rgSports.MasterTableView.ClearSelectedItems()
            rgSports.Rebind()
        End If
    End Sub

    Protected Sub rgSports_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSports.PreRender
        If Sportykey = "" Then
            If rgSports.Items.Count > 0 And rgSports.EditIndexes.Count = 0 And Not rgSports.MasterTableView.IsItemInserted And rgSports.SelectedIndexes.Count = 0 Then
                rgSports.Items(0).Selected = True
                rgSports.SelectedIndexes.Add(0)
                rgSports.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgSports.MasterTableView.FindItemByKeyValue("GRP_SPORT_ID", Convert.ToInt32(Sportykey)) IsNot Nothing Then
                rgSports.MasterTableView.FindItemByKeyValue("GRP_SPORT_ID", Convert.ToInt32(Sportykey)).Selected = True
                rgSports.MasterTableView.FindItemByKeyValue("GRP_SPORT_ID", Convert.ToInt32(Sportykey)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgSports.AllowFilteringByColumn Then
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSports.AllowFilteringByColumn Then
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSportsClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgSports_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSports.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgSports As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgSports.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("SportsEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("SportDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                rgSports.MasterTableView.GetColumn("SportsEditCmdClmn").Visible = True
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkSportsShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSportsClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddSports"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddSports"), LinkButton).Style.Add("Cursor", "default")
            End If

            If rgSports.EditIndexes.Count > 0 Or rgSports.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                End If
            End If

            If e.Item.OwnerTableView.IsItemInserted = False And e.Item.IsInEditMode = False Then
                rgSports.MasterTableView.GetColumn("SportsEditCmdClmn").Visible = False
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddSports"), LinkButton).Text = "Edit Sports : " + DataBinder.Eval(e.Item.DataItem, "STUDENT_SPORTS.description").ToString
                DirectCast(cmdItem.FindControl("lnkSportsClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSportsShowHideFilter"), LinkButton).Visible = False
            End If

            If rgSports.EditIndexes.Count > 0 Or rgSports.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSports.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbSportDesc As RadComboBox = TryCast(edititem("STUDENT_SPORTS.description").FindControl("rcbSportDesc"), RadComboBox)
                    rcbSportDesc.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If

    End Sub

    Protected Sub rgSports_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSports.ItemInserted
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
    '' Added Sports Tab by Bala on 23-Feb-2016 - End
    '' Added BodyArea Tab by Bala on 25-Feb-2016 - Begin
    Protected Sub edsGrpBodyAreas_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGrpBodyAreas.Inserted
        If e.Exception Is Nothing Then
            BodyAreakey = DirectCast(e.Entity, ADSAthTrainerPlayStatusModel.GROUP_BODY_AREAS).GRP_BODY_AREA_ID
        End If
    End Sub

    Protected Sub edsGrpBodyAreas_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsGrpBodyAreas.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)

        If rgBodyAreas.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgBodyAreas, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgBodyAreas_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBodyAreas.ItemCommand
        If e.CommandName = "InitInsert" Then
            rgBodyAreas.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgBodyAreas.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgBodyAreas.AllowFilteringByColumn = True
            HCClearFilter(rgBodyAreas)
            rgBodyAreas.Rebind()
            TryCast(rgBodyAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBodyAreasShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBodyAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBodyAreasShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBodyAreas.AllowFilteringByColumn = False
            rgBodyAreas.Rebind()
            TryCast(rgBodyAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBodyAreasShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBodyAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBodyAreasShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgBodyAreas)
        End If
        If e.CommandName = "InitInsert" Then
            rgBodyAreas.AllowFilteringByColumn = False
            HCClearFilter(rgBodyAreas)
            rgBodyAreas.MasterTableView.ClearSelectedItems()
            rgBodyAreas.Rebind()
        End If
    End Sub

    Protected Sub rgBodyAreas_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBodyAreas.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgBodyAreas As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgBodyAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("BodyAreaEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("BodyAreaDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                rgBodyAreas.MasterTableView.GetColumn("BodyAreaEditCmdClmn").Visible = True
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkBodyAreasShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkBodyAreasClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddBodyAreas"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBodyAreas"), LinkButton).Style.Add("Cursor", "default")
            End If

            If rgBodyAreas.EditIndexes.Count > 0 Or rgBodyAreas.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                End If
            End If

            If e.Item.OwnerTableView.IsItemInserted = False And e.Item.IsInEditMode = False Then
                rgBodyAreas.MasterTableView.GetColumn("BodyAreaEditCmdClmn").Visible = False
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBodyAreas"), LinkButton).Text = "Edit Sports : " + DataBinder.Eval(e.Item.DataItem, "BODY_AREAS.description".ToString)
                DirectCast(cmdItem.FindControl("lnkBodyAreasClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkBodyAreasShowHideFilter"), LinkButton).Visible = False
            End If

            If rgBodyAreas.EditIndexes.Count > 0 Or rgBodyAreas.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBodyAreas.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbBodyAreaDesc As RadComboBox = TryCast(edititem("BODY_AREAS.description").FindControl("rcbBodyAreaDesc"), RadComboBox)
                    rcbBodyAreaDesc.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBodyAreas.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If
    End Sub

    Protected Sub rgBodyAreas_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBodyAreas.PreRender
        If BodyAreakey = "" Then
            If rgBodyAreas.Items.Count > 0 And rgBodyAreas.EditIndexes.Count = 0 And Not rgBodyAreas.MasterTableView.IsItemInserted And rgBodyAreas.SelectedIndexes.Count = 0 Then
                rgBodyAreas.Items(0).Selected = True
                rgBodyAreas.SelectedIndexes.Add(0)
                rgBodyAreas.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgBodyAreas.MasterTableView.FindItemByKeyValue("GRP_BODY_AREA_ID", Convert.ToInt32(BodyAreakey)) IsNot Nothing Then
                rgBodyAreas.MasterTableView.FindItemByKeyValue("GRP_BODY_AREA_ID", Convert.ToInt32(BodyAreakey)).Selected = True
                rgBodyAreas.MasterTableView.FindItemByKeyValue("GRP_BODY_AREA_ID", Convert.ToInt32(BodyAreakey)).FireCommandEvent("RowClick", "")
            End If
        End If
        If rgBodyAreas.AllowFilteringByColumn Then
            TryCast(rgBodyAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBodyAreasShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBodyAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBodyAreasShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgBodyAreas.AllowFilteringByColumn Then
            TryCast(rgBodyAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBodyAreasShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgBodyAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBodyAreasShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBodyAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBodyAreasClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgBodyAreas_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBodyAreas.ItemInserted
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

    Protected Sub rgBodyAreas_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBodyAreas.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    '' Added BodyArea Tab by Bala on 25-Feb-2016 - End
    '' Added PlayStatus Tab by Bala on 25-Feb-2016 - Begin
    Protected Sub edsPlayStatus_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPlayStatus.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)

        If rgPlayStatus.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgPlayStatus, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsPlayStatus_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPlayStatus.Inserted, edsPlayStatus.Updated
        If e.Exception Is Nothing Then
            PlayStatuskey = DirectCast(e.Entity, ADSAthTrainerPlayStatusModel.PLAY_STATUS).PLAY_STAT_ID
        End If
    End Sub

    Protected Sub rgPlayStatus_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPlayStatus.ItemInserted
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

    Protected Sub rgPlayStatus_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPlayStatus.ItemUpdated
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

    Protected Sub rgPlayStatus_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPlayStatus.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlayStatus_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlayStatus.PreRender

        If PlayStatuskey = "" Then
            If rgPlayStatus.Items.Count > 0 And rgPlayStatus.EditIndexes.Count = 0 And Not rgPlayStatus.MasterTableView.IsItemInserted And rgPlayStatus.SelectedIndexes.Count = 0 Then
                rgPlayStatus.Items(0).Selected = True
                rgPlayStatus.SelectedIndexes.Add(0)
                rgPlayStatus.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgPlayStatus.MasterTableView.FindItemByKeyValue("PLAY_STAT_ID", Convert.ToInt32(PlayStatuskey)) IsNot Nothing Then
                rgPlayStatus.MasterTableView.FindItemByKeyValue("PLAY_STAT_ID", Convert.ToInt32(PlayStatuskey)).Selected = True
                rgPlayStatus.MasterTableView.FindItemByKeyValue("PLAY_STAT_ID", Convert.ToInt32(PlayStatuskey)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgPlayStatus.AllowFilteringByColumn Then
            TryCast(rgPlayStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayStatusShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlayStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayStatusShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPlayStatus.AllowFilteringByColumn Then
            TryCast(rgPlayStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayStatusShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPlayStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayStatusShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlayStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayStatusClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub rgPlayStatus_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlayStatus.ItemCommand
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgPlayStatus As RadGrid = TryCast(sender, RadGrid)
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cbEDisp As CheckBox = DirectCast(e.Item.FindControl("cbEDisp"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsPlayStatus.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbEDisp.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsPlayStatus.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbEDisp.Checked = True, "Y", "N")
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgPlayStatus.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgPlayStatus.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PlayStatuskey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PLAY_STAT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PlayStatuskey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgPlayStatus.AllowFilteringByColumn = True
            HCClearFilter(rgPlayStatus)
            rgPlayStatus.Rebind()
            TryCast(rgPlayStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayStatusShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlayStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayStatusShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgPlayStatus.AllowFilteringByColumn = False
            rgPlayStatus.Rebind()
            TryCast(rgPlayStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayStatusShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlayStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlayStatusShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgPlayStatus)
        End If
        If e.CommandName = "InitInsert" Then
            rgPlayStatus.AllowFilteringByColumn = False
            HCClearFilter(rgPlayStatus)
            rgPlayStatus.MasterTableView.ClearSelectedItems()
            rgPlayStatus.Rebind()
        End If
    End Sub

    Protected Sub rgPlayStatus_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPlayStatus.ItemDataBound
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgPlayStatus As RadGrid = TryCast(sender, RadGrid)
        Dim cmdItem As GridCommandItem = DirectCast(rgPlayStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

        If (TypeOf e.Item Is GridEditableItem) And (e.Item.IsInEditMode) And e.Item.OwnerTableView.IsItemInserted = False Then
        ElseIf (TypeOf e.Item Is GridEditableItem) And (e.Item.IsInEditMode) And e.Item.OwnerTableView.IsItemInserted = True Then
            Dim rntbDisSeg As RadNumericTextBox = TryCast(editedItem.FindControl("rntbDisSeg"), RadNumericTextBox)
            rntbDisSeg.Text = "0"
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim imgEdit As ImageButton = TryCast(dataItem("PlayStatusEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("PlayStatusDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkPlayStatusShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPlayStatusClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddPlayStatus"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddPlayStatus"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddPlayStatus As LinkButton = DirectCast(cmdItem.FindControl("lnkAddPlayStatus"), LinkButton)
                lnkAddPlayStatus.Text = " Edit Play Status : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkAddPlayStatus.OnClientClick = "return false"
                lnkAddPlayStatus.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkPlayStatusClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPlayStatusShowHideFilter"), LinkButton).Visible = False
            End If

            If rgPlayStatus.EditIndexes.Count > 0 Or rgPlayStatus.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPlayStatus.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbCode As RadTextBox = TryCast(edititem("PLAY_STAT_CODE").FindControl("rtbCode"), RadTextBox)
                    rtbCode.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPlayStatus.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbCode As RadTextBox = TryCast(edititem("PLAY_STAT_CODE").FindControl("rtbCode"), RadTextBox)
                    rtbCode.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rbCopy_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCoPY.Click
        Dim rcbDesGroupPlayStaus As RadComboBox = TryCast(ucGroupForGridPlay.FindControl("rcbGroup"), RadComboBox)
        Dim msg As OracleParameter
        'Copy play status having display_flag = 'Y' to destination group
        Try
            Dim CopyQuery As String = " BEGIN " &
                                            " INSERT INTO     " &
                                                " play_status " &
                                                " ( " &
                                                    " play_stat_code " &
                                                    " , description " &
                                                    " , display_seq " &
                                                    " , display_flag " &
                                                    " , grp_id        " &
                                                " )   " &
                                                " SELECT " &
                                                    " ps.play_stat_code " &
                                                    " , ps.description " &
                                                    " , ps.display_seq " &
                                                    " , ps.display_flag " &
                                                    " , :P_DEST_GRP_ID " &
                                                " FROM " &
                                                    " play_status ps " &
                                                " WHERE " &
                                                    " ps.grp_id = :P_FROM_GROUP_ID " &
                                                    " AND ps.display_flag = 'Y' ; " &
                                            " COMMIT ; " &
                                            " :P_MESSAGE := 'SUCCESS' ; " &
                                        "  EXCEPTION " &
                                            " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := SQLERRM ; " &
                                                " ROLLBACK ;" &
                                        "  END;  "
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(CopyQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = rcbDesGroupPlayStaus.SelectedValue
            cmd.Parameters.Add("P_FROM_GROUP_ID", OracleType.Number, 10).Value = hfGroupId.Value
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()
            msg.Value = msg.Value.ToString().Trim()
            If msg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(msg.Value)
            Else
                RadAjaxManager.GetCurrent(Me).Alert("Play status records are copied")
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert("Problem in Loading Copy Play status, Please contact Administrator")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        rcbDesGroupPlayStaus.ClearSelection()
        rcbDesGroupPlayStaus.Text = ""
        rtbGrpName.Text = ""
    End Sub
    '' Added PlayStatus Tab by Bala on 25-Feb-2016 - End
    '' Added ReportPeriods Tab by Bala on 26-Feb-2016 - Begin
    Protected Sub edsReportPeriods_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReportPeriods.Inserted, edsReportPeriods.Updated
        If e.Exception Is Nothing Then
            ReportPeriodkey = DirectCast(e.Entity, ADSGroupRepPeriodEventTypeModel.ACADEMIC_REPORTING_PERIODS).RPT_PER_ID
        End If
    End Sub

    Protected Sub edsReportPeriods_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsReportPeriods.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)

        If rgReportPeriods.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgReportPeriods, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgReportPeriods_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReportPeriods.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ReportPeriodkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RPT_PER_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ReportPeriodkey = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgReportPeriods.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgReportPeriods.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgReportPeriods.AllowFilteringByColumn = True
            HCClearFilter(rgReportPeriods)
            rgReportPeriods.Rebind()
            TryCast(rgReportPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkReportingShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReportPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkReportingShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgReportPeriods.AllowFilteringByColumn = False
            rgReportPeriods.Rebind()
            TryCast(rgReportPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkReportingShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReportPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkReportingShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgReportPeriods)
        End If
        If e.CommandName = "InitInsert" Then
            rgReportPeriods.AllowFilteringByColumn = False
            HCClearFilter(rgReportPeriods)
            rgReportPeriods.MasterTableView.ClearSelectedItems()
            rgReportPeriods.Rebind()
        End If
    End Sub

    Protected Sub rgReportPeriods_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgReportPeriods.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgReportPeriods As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgReportPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("ReportPerEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("ReportPerDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkReportingShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkReportingClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddReporting"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddReporting"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddReporting As LinkButton = DirectCast(cmdItem.FindControl("lnkAddReporting"), LinkButton)
                lnkAddReporting.Text = "Edit Reporting Periods : " + DataBinder.Eval(e.Item.DataItem, "REPORTING_PERIOD_NAME").ToString
                lnkAddReporting.OnClientClick = "return false"
                lnkAddReporting.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkReportingClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkReportingShowHideFilter"), LinkButton).Visible = False
            End If

            If rgReportPeriods.EditIndexes.Count > 0 Or rgReportPeriods.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgReportPeriods.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbReportPeriodName As RadTextBox = TryCast(edititem("REPORTING_PERIOD_NAME").FindControl("rtbReportPeriodName"), RadTextBox)
                    rtbReportPeriodName.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgReportPeriods.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbReportPeriodName As RadTextBox = TryCast(edititem("REPORTING_PERIOD_NAME").FindControl("rtbReportPeriodName"), RadTextBox)
                    rtbReportPeriodName.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgReportPeriods_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReportPeriods.PreRender
        If ReportPeriodkey = "" Then
            If rgReportPeriods.Items.Count > 0 And rgReportPeriods.EditIndexes.Count = 0 And Not rgReportPeriods.MasterTableView.IsItemInserted And rgReportPeriods.SelectedIndexes.Count = 0 Then
                rgReportPeriods.Items(0).Selected = True
                rgReportPeriods.SelectedIndexes.Add(0)
                rgReportPeriods.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgReportPeriods.MasterTableView.FindItemByKeyValue("RPT_PER_ID", Convert.ToInt32(ReportPeriodkey)) IsNot Nothing Then
                rgReportPeriods.MasterTableView.FindItemByKeyValue("RPT_PER_ID", Convert.ToInt32(ReportPeriodkey)).Selected = True
            End If
        End If

        If rgReportPeriods.AllowFilteringByColumn Then
            TryCast(rgReportPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkReportingShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReportPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkReportingShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgReportPeriods.AllowFilteringByColumn Then
            TryCast(rgReportPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkReportingShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgReportPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkReportingShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReportPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkReportingClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgReportPeriods_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgReportPeriods.ItemInserted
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

    Protected Sub rgReportPeriods_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgReportPeriods.ItemUpdated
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

    Protected Sub rgReportPeriods_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgReportPeriods.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    '' Added PlayStatus Tab by Bala on 26-Feb-2016 - End
    '' Added AttachmentTypes Tab by Bala on 26-Feb-2016 - Begin
    Protected Sub edsAttTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAttTypes.Inserted, edsAttTypes.Updated
        If e.Exception Is Nothing Then
            AttTypKey = DirectCast(e.Entity, ADSGroupRepPeriodEventTypeModel.GROUP_ATTACHMENT_TYPES).GRP_ATT_TYP_ID
        End If
    End Sub

    Protected Sub edsAttTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAttTypes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value) & " AND it.APPLICATION_NAME= 'ADS'"

        If rgAttachmentTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgAttachmentTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgAttachmentTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAttachmentTypes.PreRender
        If AttTypKey = "" Then
            If rgAttachmentTypes.Items.Count > 0 And rgAttachmentTypes.EditIndexes.Count = 0 And Not rgAttachmentTypes.MasterTableView.IsItemInserted And rgAttachmentTypes.SelectedIndexes.Count = 0 Then
                rgAttachmentTypes.Items(0).Selected = True
                rgAttachmentTypes.SelectedIndexes.Add(0)
                rgAttachmentTypes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgAttachmentTypes.MasterTableView.FindItemByKeyValue("GRP_ATT_TYP_ID", Convert.ToInt32(AttTypKey)) IsNot Nothing Then
                rgAttachmentTypes.MasterTableView.FindItemByKeyValue("GRP_ATT_TYP_ID", Convert.ToInt32(AttTypKey)).Selected = True
            End If
        End If

        If rgAttachmentTypes.AllowFilteringByColumn Then
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAttachmentTypes.AllowFilteringByColumn Then
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgAttachmentTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAttachmentTypes.ItemCommand
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgAttachmentTypes As RadGrid = TryCast(sender, RadGrid)
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)

        If e.CommandName = "PerformInsert" Then
            edsAttTypes.InsertParameters("APPLICATION_NAME").DefaultValue = "ADS"
        ElseIf e.CommandName = "Update" Then
            edsAttTypes.UpdateParameters("APPLICATION_NAME").DefaultValue = "ADS"
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                AttTypKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GRP_ATT_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            AttTypKey = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgAttachmentTypes.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgAttachmentTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgAttachmentTypes.AllowFilteringByColumn = True
            HCClearFilter(rgAttachmentTypes)
            rgAttachmentTypes.Rebind()
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAttachmentTypes.AllowFilteringByColumn = False
            rgAttachmentTypes.Rebind()
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgAttachmentTypes)
        End If
        If e.CommandName = "InitInsert" Then
            rgAttachmentTypes.AllowFilteringByColumn = False
            HCClearFilter(rgAttachmentTypes)
            rgAttachmentTypes.MasterTableView.ClearSelectedItems()
            rgAttachmentTypes.Rebind()
        End If
    End Sub

    Protected Sub rgAttachmentTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAttachmentTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgAttachmentTypes As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("AttTypesEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("AttTypesDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkAttachmentClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAttachmentShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddAttachment"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddAttachment"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddAttachment As LinkButton = DirectCast(cmdItem.FindControl("lnkAddAttachment"), LinkButton)
                lnkAddAttachment.Text = "Edit  Attachment Types : " + DataBinder.Eval(e.Item.DataItem, "ATT_TYP_CODE").ToString
                lnkAddAttachment.OnClientClick = "return false"
                lnkAddAttachment.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAttachmentClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAttachmentShowHideFilter"), LinkButton).Visible = False
            End If

            If rgAttachmentTypes.EditIndexes.Count > 0 Or rgAttachmentTypes.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAttachmentTypes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbAttTypCode As RadTextBox = TryCast(edititem("ATT_TYP_CODE").FindControl("rtbAttTypCode"), RadTextBox)
                    rtbAttTypCode.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAttachmentTypes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbAttTypCode As RadTextBox = TryCast(edititem("ATT_TYP_CODE").FindControl("rtbAttTypCode"), RadTextBox)
                    rtbAttTypCode.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgAttachmentTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAttachmentTypes.ItemInserted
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

    Protected Sub rgAttachmentTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAttachmentTypes.ItemUpdated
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

    Protected Sub rgAttachmentTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAttachmentTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    '' Added AttachmentTypes Tab by Bala on 26-Feb-2016 - End
    '' Added MedicalProvider Tab by Bala on 26-Feb-2016 - Begin
    Protected Sub edsAthleticDoctors_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAthleticDoctors.Inserted, edsAthleticDoctors.Updated
        If e.Exception Is Nothing Then
            MedProviderkey = DirectCast(e.Entity, ADSGroupRepPeriodEventTypeModel.ATHLETIC_DOCTORS).ATH_DOCTOR_ID
        End If
    End Sub

    Protected Sub edsAthleticDoctors_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAthleticDoctors.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)

        If rgMedProviders.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgMedProviders, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgMedProviders_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMedProviders.ItemCommand
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgMedProviders As RadGrid = TryCast(sender, RadGrid)
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cbEDisp As CheckBox = DirectCast(e.Item.FindControl("cbEDisp"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsAthleticDoctors.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbEDisp.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsAthleticDoctors.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbEDisp.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Then
            Dim LastName As String = TryCast(dataItem.FindControl("lblLastName"), Label).Text
            Dim FirstName As String = TryCast(dataItem.FindControl("lblFirstName"), Label).Text
            DetailName = LastName & ", " & FirstName
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgMedProviders.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgMedProviders.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                MedProviderkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ATH_DOCTOR_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            MedProviderkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgMedProviders.AllowFilteringByColumn = True
            HCClearFilter(rgMedProviders)
            rgMedProviders.Rebind()
            TryCast(rgMedProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMedProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgMedProviders.AllowFilteringByColumn = False
            rgMedProviders.Rebind()
            TryCast(rgMedProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMedProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgMedProviders)
        End If
        If e.CommandName = "InitInsert" Then
            rgMedProviders.AllowFilteringByColumn = False
            HCClearFilter(rgMedProviders)
            rgMedProviders.MasterTableView.ClearSelectedItems()
            rgMedProviders.Rebind()
        End If
    End Sub

    Protected Sub rgMedProviders_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgMedProviders.PreRender

        If MedProviderkey = "" Then
            If rgMedProviders.Items.Count > 0 And rgMedProviders.EditIndexes.Count = 0 And Not rgMedProviders.MasterTableView.IsItemInserted And rgMedProviders.SelectedIndexes.Count = 0 Then
                rgMedProviders.Items(0).Selected = True
                rgMedProviders.SelectedIndexes.Add(0)
                rgMedProviders.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgMedProviders.MasterTableView.FindItemByKeyValue("ATH_DOCTOR_ID", Convert.ToInt32(MedProviderkey)) IsNot Nothing Then
                rgMedProviders.MasterTableView.FindItemByKeyValue("ATH_DOCTOR_ID", Convert.ToInt32(MedProviderkey)).Selected = True
            End If
        End If

        If rgMedProviders.AllowFilteringByColumn Then
            TryCast(rgMedProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMedProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgMedProviders.AllowFilteringByColumn Then
            TryCast(rgMedProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgMedProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMedProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgMedProviders_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgMedProviders.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgMedProviders As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgMedProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("MedProvidersEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("MedProvidersDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkMedicalClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkMedicalShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddMedical"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddMedical"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddMedical As LinkButton = DirectCast(cmdItem.FindControl("lnkAddMedical"), LinkButton)
                lnkAddMedical.Text = "Edit Medical Providers : " + DetailName
                lnkAddMedical.OnClientClick = "return false"
                lnkAddMedical.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkMedicalClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkMedicalShowHideFilter"), LinkButton).Visible = False
            End If

            If rgMedProviders.EditIndexes.Count > 0 Or rgMedProviders.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgMedProviders.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbFirstName As RadTextBox = TryCast(edititem("FIRST_NAME").FindControl("rtbFirstName"), RadTextBox)
                    rtbFirstName.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgMedProviders.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbFirstName As RadTextBox = TryCast(edititem("FIRST_NAME").FindControl("rtbFirstName"), RadTextBox)
                    rtbFirstName.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgMedProviders_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgMedProviders.ItemInserted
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

    Protected Sub rgMedProviders_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgMedProviders.ItemUpdated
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

    Protected Sub rgMedProviders_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgMedProviders.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    '' Added MedicalProvider Tab by Bala on 26-Feb-2016 - End
    '' Added SportLocation Tab by Bala on 26-Feb-2016 - Begin
    Protected Sub edsSportLocations_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSportLocations.Inserted, edsSportLocations.Updated
        If e.Exception Is Nothing Then
            SportsLockey = DirectCast(e.Entity, ADSGroupRepPeriodEventTypeModel.SPORTS_LOCATIONS).SPORT_LOCATION_ID
        End If
    End Sub

    Protected Sub edsSportLocations_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSportLocations.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)

        If rgSportsLoc.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgSportsLoc, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgSportsLoc_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSportsLoc.ItemCommand
        Dim cbLocDisp As CheckBox = DirectCast(e.Item.FindControl("cbLocDisp"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsSportLocations.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbLocDisp.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsSportLocations.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbLocDisp.Checked = True, "Y", "N")
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                SportsLockey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SPORT_LOCATION_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            SportsLockey = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgSportsLoc.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgSportsLoc.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgSportsLoc.AllowFilteringByColumn = True
            HCClearFilter(rgSportsLoc)
            rgSportsLoc.Rebind()
            TryCast(rgSportsLoc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocationsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSportsLoc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocationsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgSportsLoc.AllowFilteringByColumn = False
            rgSportsLoc.Rebind()
            TryCast(rgSportsLoc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocationsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSportsLoc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocationsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgSportsLoc)
        End If
        If e.CommandName = "InitInsert" Then
            rgSportsLoc.AllowFilteringByColumn = False
            HCClearFilter(rgSportsLoc)
            rgSportsLoc.MasterTableView.ClearSelectedItems()
            rgSportsLoc.Rebind()
        End If
    End Sub

    Protected Sub rgSportsLoc_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSportsLoc.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgSportsLoc As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgSportsLoc.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("SportsLocaEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("SportsLocaDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkLocationsClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkLocationsShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddLocations"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddLocations"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddLocation As LinkButton = DirectCast(cmdItem.FindControl("lnkAddLocations"), LinkButton)
                lnkAddLocation.Text = "Edit Sports Locations : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkAddLocation.OnClientClick = "return false"
                lnkAddLocation.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkLocationsClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkLocationsShowHideFilter"), LinkButton).Visible = False
            End If

            If rgSportsLoc.EditIndexes.Count > 0 Or rgSportsLoc.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSportsLoc.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbDescription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDescription"), RadTextBox)
                    rtbDescription.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSportsLoc.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbDescription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDescription"), RadTextBox)
                    rtbDescription.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If
    End Sub

    Protected Sub rgSportsLoc_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSportsLoc.PreRender

        If SportsLockey = "" Then
            If rgSportsLoc.Items.Count > 0 And rgSportsLoc.EditIndexes.Count = 0 And Not rgSportsLoc.MasterTableView.IsItemInserted And rgSportsLoc.SelectedIndexes.Count = 0 Then
                rgSportsLoc.Items(0).Selected = True
                rgSportsLoc.SelectedIndexes.Add(0)
                rgSportsLoc.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgSportsLoc.MasterTableView.FindItemByKeyValue("SPORT_LOCATION_ID", Convert.ToInt32(SportsLockey)) IsNot Nothing Then
                rgSportsLoc.MasterTableView.FindItemByKeyValue("SPORT_LOCATION_ID", Convert.ToInt32(SportsLockey)).Selected = True
            End If
        End If

        If rgSportsLoc.AllowFilteringByColumn Then
            TryCast(rgSportsLoc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocationsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSportsLoc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocationsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSportsLoc.AllowFilteringByColumn Then
            TryCast(rgSportsLoc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocationsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSportsLoc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocationsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSportsLoc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocationsClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub rgSportsLoc_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSportsLoc.ItemInserted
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

    Protected Sub rgSportsLoc_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSportsLoc.ItemUpdated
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

    Protected Sub rgSportsLoc_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSportsLoc.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    '' Added SportLocation Tab by Bala on 26-Feb-2016 - End
    '' Added ProtectiveGears Tab by Bala on 26-Feb-2016 - Begin
    Protected Sub edsProtectiveGears_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProtectiveGears.Inserted, edsProtectiveGears.Updated
        If e.Exception Is Nothing Then
            ProtectiveGears = DirectCast(e.Entity, ADSGroupRepPeriodEventTypeModel.PROTECTIVE_GEARS).PROTECTIVE_GEAR_ID
        End If
    End Sub

    Protected Sub edsProtectiveGears_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsProtectiveGears.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)

        If rgProtectiveGears.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgProtectiveGears, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgProtectiveGears_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgProtectiveGears.PreRender
        If ProtectiveGears = "" Then
            If rgProtectiveGears.Items.Count > 0 And rgProtectiveGears.EditIndexes.Count = 0 And Not rgProtectiveGears.MasterTableView.IsItemInserted And rgProtectiveGears.SelectedIndexes.Count = 0 Then
                rgProtectiveGears.Items(0).Selected = True
                rgProtectiveGears.SelectedIndexes.Add(0)
                rgProtectiveGears.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgProtectiveGears.MasterTableView.FindItemByKeyValue("PROTECTIVE_GEAR_ID", Convert.ToInt32(ProtectiveGears)) IsNot Nothing Then
                rgProtectiveGears.MasterTableView.FindItemByKeyValue("PROTECTIVE_GEAR_ID", Convert.ToInt32(ProtectiveGears)).Selected = True
            End If
        End If

        If rgProtectiveGears.AllowFilteringByColumn Then
            TryCast(rgProtectiveGears.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProtectiveShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgProtectiveGears.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProtectiveShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgProtectiveGears.AllowFilteringByColumn Then
            TryCast(rgProtectiveGears.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProtectiveShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgProtectiveGears.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProtectiveShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgProtectiveGears.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProtectiveClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgProtectiveGears_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgProtectiveGears.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ProtectiveGears = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PROTECTIVE_GEAR_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ProtectiveGears = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgProtectiveGears.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgProtectiveGears.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgProtectiveGears.AllowFilteringByColumn = True
            HCClearFilter(rgProtectiveGears)
            rgProtectiveGears.Rebind()
            TryCast(rgProtectiveGears.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProtectiveShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgProtectiveGears.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProtectiveShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgProtectiveGears.AllowFilteringByColumn = False
            rgProtectiveGears.Rebind()
            TryCast(rgProtectiveGears.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProtectiveShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgProtectiveGears.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProtectiveShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgProtectiveGears)
        End If
        If e.CommandName = "InitInsert" Then
            rgProtectiveGears.AllowFilteringByColumn = False
            HCClearFilter(rgProtectiveGears)
            rgProtectiveGears.MasterTableView.ClearSelectedItems()
            rgProtectiveGears.Rebind()
        End If
    End Sub

    Protected Sub rgProtectiveGears_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgProtectiveGears.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgProtectiveGears As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgProtectiveGears.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("ProtecGearsEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("ProtecGearsDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkProtectiveClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkProtectiveShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddProtective"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddProtective"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddProtective As LinkButton = DirectCast(cmdItem.FindControl("lnkAddProtective"), LinkButton)
                lnkAddProtective.Text = "Edit Protective Gears:  " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkAddProtective.OnClientClick = "return false"
                lnkAddProtective.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkProtectiveClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkProtectiveShowHideFilter"), LinkButton).Visible = False
            End If

            If rgProtectiveGears.EditIndexes.Count > 0 Or rgProtectiveGears.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgProtectiveGears.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbDescription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDescription"), RadTextBox)
                    rtbDescription.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgProtectiveGears.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbDescription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDescription"), RadTextBox)
                    rtbDescription.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgProtectiveGears_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgProtectiveGears.ItemInserted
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

    Protected Sub rgProtectiveGears_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgProtectiveGears.ItemUpdated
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

    Protected Sub rgProtectiveGears_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgProtectiveGears.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    '' Added ProtectiveGears Tab by Bala on 26-Feb-2016 - End
    '' Added EventTypes Tab by Bala on 26-Feb-2016 - Begin
    Protected Sub edsEventTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEventTypes.Inserted, edsEventTypes.Updated
        If e.Exception Is Nothing Then
            EventTypkey = DirectCast(e.Entity, ADSGroupRepPeriodEventTypeModel.STUDENT_EVENT_TYPES).STU_EVT_TYPE_ID
        End If
    End Sub

    Protected Sub edsEventTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEventTypes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)

        If rgEventTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgEventTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgEventTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEventTypes.ItemCommand
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgEventTypes As RadGrid = TryCast(sender, RadGrid)
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)

        If e.CommandName = "PerformInsert" Then
            edsEventTypes.InsertParameters("APPLICATION_NAME").DefaultValue = "ADS"
        ElseIf e.CommandName = "Update" Then
            edsEventTypes.UpdateParameters("APPLICATION_NAME").DefaultValue = "ADS"
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                EventTypkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("STU_EVT_TYPE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            EventTypkey = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgEventTypes.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgEventTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgEventTypes.AllowFilteringByColumn = True
            HCClearFilter(rgEventTypes)
            rgEventTypes.Rebind()
            TryCast(rgEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgEventTypes.AllowFilteringByColumn = False
            rgEventTypes.Rebind()
            TryCast(rgEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgEventTypes)
        End If
        If e.CommandName = "InitInsert" Then
            rgEventTypes.AllowFilteringByColumn = False
            HCClearFilter(rgEventTypes)
            rgEventTypes.MasterTableView.ClearSelectedItems()
            rgEventTypes.Rebind()
        End If
    End Sub

    Protected Sub rgEventTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEventTypes.PreRender
        If EventTypkey = "" Then
            If rgEventTypes.Items.Count > 0 And rgEventTypes.EditIndexes.Count = 0 And Not rgEventTypes.MasterTableView.IsItemInserted And rgEventTypes.SelectedIndexes.Count = 0 Then
                rgEventTypes.Items(0).Selected = True
                rgEventTypes.SelectedIndexes.Add(0)
                rgEventTypes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgEventTypes.MasterTableView.FindItemByKeyValue("STU_EVT_TYPE_ID", Convert.ToInt32(EventTypkey)) IsNot Nothing Then
                rgEventTypes.MasterTableView.FindItemByKeyValue("STU_EVT_TYPE_ID", Convert.ToInt32(EventTypkey)).Selected = True
            End If
        End If

        If rgEventTypes.AllowFilteringByColumn Then
            TryCast(rgEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEventTypes.AllowFilteringByColumn Then
            TryCast(rgEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgEventTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEventTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgEventTypes As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgEventTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EventTypesEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("EventTypesDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkEventClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkEventShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddEvent"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddEvent"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddEvent As LinkButton = DirectCast(cmdItem.FindControl("lnkAddEvent"), LinkButton)
                lnkAddEvent.Text = "Edit Event Types : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkAddEvent.OnClientClick = "return false"
                lnkAddEvent.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkEventClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkEventShowHideFilter"), LinkButton).Visible = False
            End If

            If rgEventTypes.EditIndexes.Count > 0 Or rgEventTypes.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEventTypes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbDescription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDescription"), RadTextBox)
                    rtbDescription.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEventTypes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbDescription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDescription"), RadTextBox)
                    rtbDescription.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If
    End Sub

    Protected Sub rgEventTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEventTypes.ItemInserted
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

    Protected Sub rgEventTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEventTypes.ItemUpdated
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

    Protected Sub rgEventTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEventTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    '' Added EventTypes Tab by Bala on 26-Feb-2016 - End
    '' Added TrainingCategory Tab by Bala on 26-Feb-2016 - Begin
    Protected Sub edsTrainCategory_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTrainCategory.Inserted, edsTrainCategory.Updated
        If e.Exception Is Nothing Then
            TrainingCatekey = DirectCast(e.Entity, ADSTrainingCatDocOrderModel.STUDENT_TRAINING_CATEGORIES).STU_TRN_CAT_ID
        End If
    End Sub

    Protected Sub edsTrainCategory_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTrainCategory.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)

        If rgTrainCategories.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgTrainCategories, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgTrainCategories_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTrainCategories.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                TrainingCatekey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("STU_TRN_CAT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            TrainingCatekey = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgTrainCategories.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgTrainCategories.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgTrainCategories.AllowFilteringByColumn = True
            HCClearFilter(rgTrainCategories)
            rgTrainCategories.Rebind()
            TryCast(rgTrainCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTrainCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgTrainCategories.AllowFilteringByColumn = False
            rgTrainCategories.Rebind()
            TryCast(rgTrainCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTrainCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgTrainCategories)
        End If
        If e.CommandName = "InitInsert" Then
            rgTrainCategories.AllowFilteringByColumn = False
            HCClearFilter(rgTrainCategories)
            rgTrainCategories.MasterTableView.ClearSelectedItems()
            rgTrainCategories.Rebind()
        End If
    End Sub

    Protected Sub rgTrainCategories_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTrainCategories.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgTrainCategories As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgTrainCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("TrainCategoriesEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("TrainCategoriesDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkTrainingShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTrainingClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddTraining"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddTraining"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddTraninig As LinkButton = DirectCast(cmdItem.FindControl("lnkAddTraining"), LinkButton)
                lnkAddTraninig.Text = "Edit Training Categories: " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkAddTraninig.OnClientClick = "return false"
                lnkAddTraninig.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkTrainingClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkTrainingShowHideFilter"), LinkButton).Visible = False
            End If

            If rgTrainCategories.EditIndexes.Count > 0 Or rgTrainCategories.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTrainCategories.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbDescription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDescription"), RadTextBox)
                    rtbDescription.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTrainCategories.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbDescription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDescription"), RadTextBox)
                    rtbDescription.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgTrainCategories_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTrainCategories.PreRender
        If TrainingCatekey = "" Then
            If rgTrainCategories.Items.Count > 0 And rgTrainCategories.EditIndexes.Count = 0 And Not rgTrainCategories.MasterTableView.IsItemInserted And rgTrainCategories.SelectedIndexes.Count = 0 Then
                rgTrainCategories.Items(0).Selected = True
                rgTrainCategories.SelectedIndexes.Add(0)
                rgTrainCategories.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgTrainCategories.MasterTableView.FindItemByKeyValue("STU_TRN_CAT_ID", Convert.ToInt32(TrainingCatekey)) IsNot Nothing Then
                rgTrainCategories.MasterTableView.FindItemByKeyValue("STU_TRN_CAT_ID", Convert.ToInt32(TrainingCatekey)).Selected = True
            End If
        End If

        If rgTrainCategories.AllowFilteringByColumn Then
            TryCast(rgTrainCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTrainCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTrainCategories.AllowFilteringByColumn Then
            TryCast(rgTrainCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTrainCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTrainCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgTrainCategories_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTrainCategories.ItemInserted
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

    Protected Sub rgTrainCategories_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTrainCategories.ItemUpdated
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

    Protected Sub rgTrainCategories_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTrainCategories.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    '' Added TrainingCategory Tab by Bala on 26-Feb-2016 - End
    '' Added VirtualFile Tab by Bala on 26-Feb-2016 - Begin
    Protected Sub edsStuVirtualFileSetup_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsStuVirtualFileSetup.Inserted, edsStuVirtualFileSetup.Updated
        If e.Exception Is Nothing Then
            VirtualFilekey = DirectCast(e.Entity, ADSTrainingCatDocOrderModel.STUDENT_VIRTUAL_FILE_SETUP).STU_VIR_FILE_ID
        End If
    End Sub

    Protected Sub edsStuVirtualFileSetup_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsStuVirtualFileSetup.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)

        If rgVirtualFiles.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgVirtualFiles, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgVirtualFiles_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgVirtualFiles.PreRender
        If VirtualFilekey = "" Then
            If rgVirtualFiles.Items.Count > 0 And rgVirtualFiles.EditIndexes.Count = 0 And Not rgVirtualFiles.MasterTableView.IsItemInserted And rgVirtualFiles.SelectedIndexes.Count = 0 Then
                rgVirtualFiles.Items(0).Selected = True
                rgVirtualFiles.SelectedIndexes.Add(0)
                rgVirtualFiles.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgVirtualFiles.MasterTableView.FindItemByKeyValue("STU_VIR_FILE_ID", Convert.ToInt32(VirtualFilekey)) IsNot Nothing Then
                rgVirtualFiles.MasterTableView.FindItemByKeyValue("STU_VIR_FILE_ID", Convert.ToInt32(VirtualFilekey)).Selected = True
            End If
        End If

        If rgVirtualFiles.AllowFilteringByColumn Then
            TryCast(rgVirtualFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirtualShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgVirtualFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirtualShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgVirtualFiles.AllowFilteringByColumn Then
            TryCast(rgVirtualFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirtualShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgVirtualFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirtualShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgVirtualFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirtualClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgVirtualFiles_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgVirtualFiles.ItemCommand
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgVirtualFiles As RadGrid = TryCast(sender, RadGrid)
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cbETrainer As CheckBox = DirectCast(e.Item.FindControl("cbETrainer"), CheckBox)
        Dim cbEStudent As CheckBox = DirectCast(e.Item.FindControl("cbEStudent"), CheckBox)
        Dim cbEConfidential As CheckBox = DirectCast(e.Item.FindControl("cbEConfidential"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsStuVirtualFileSetup.InsertParameters("TRAINER_VIEW_FLAG").DefaultValue = IIf(cbETrainer.Checked = True, "Y", "N")
            edsStuVirtualFileSetup.InsertParameters("STUDENT_VIEW_FLAG").DefaultValue = IIf(cbEStudent.Checked = True, "Y", "N")
            edsStuVirtualFileSetup.InsertParameters("CONFIDENTIAL_FLAG").DefaultValue = IIf(cbEConfidential.Checked = True, "Y", "N")

        ElseIf e.CommandName = "Update" Then
            edsStuVirtualFileSetup.UpdateParameters("TRAINER_VIEW_FLAG").DefaultValue = IIf(cbETrainer.Checked = True, "Y", "N")
            edsStuVirtualFileSetup.UpdateParameters("STUDENT_VIEW_FLAG").DefaultValue = IIf(cbEStudent.Checked = True, "Y", "N")
            edsStuVirtualFileSetup.UpdateParameters("CONFIDENTIAL_FLAG").DefaultValue = IIf(cbEConfidential.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                VirtualFilekey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("STU_VIR_FILE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            VirtualFilekey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgVirtualFiles.AllowFilteringByColumn = True
            HCClearFilter(rgVirtualFiles)
            rgVirtualFiles.Rebind()
            TryCast(rgVirtualFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirtualShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgVirtualFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirtualShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgVirtualFiles.AllowFilteringByColumn = False
            rgVirtualFiles.Rebind()
            TryCast(rgVirtualFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirtualShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgVirtualFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirtualShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgVirtualFiles)
        End If
        If e.CommandName = "InitInsert" Then
            rgVirtualFiles.AllowFilteringByColumn = False
            HCClearFilter(rgVirtualFiles)
            rgVirtualFiles.MasterTableView.ClearSelectedItems()
            rgVirtualFiles.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgVirtualFiles.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgVirtualFiles.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgVirtualFiles_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgVirtualFiles.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgVirtualFiles As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgVirtualFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("VirtualFilesEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("VirtualFilesDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkVirtualShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkVirtualClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddVirtual"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddVirtual"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddVirtual As LinkButton = DirectCast(cmdItem.FindControl("lnkAddVirtual"), LinkButton)
                lnkAddVirtual.Text = "Edit Virtual Files : " + DataBinder.Eval(e.Item.DataItem, "ATTACHMENT_TYPES.ATT_TYP_CODE".ToString)
                lnkAddVirtual.OnClientClick = "return false"
                lnkAddVirtual.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkVirtualClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkVirtualShowHideFilter"), LinkButton).Visible = False
            End If

            If rgVirtualFiles.EditIndexes.Count > 0 Or rgVirtualFiles.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgVirtualFiles.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbDocType As RadComboBox = TryCast(edititem("ATTACHMENT_TYPES.ATT_TYP_CODE").FindControl("rcbDocType"), RadComboBox)
                    rcbDocType.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgVirtualFiles.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim cbtrainer As CheckBox = TryCast(edititem("TRAINER_VIEW_FLAG").FindControl("cbETrainer"), CheckBox)
                    cbtrainer.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If
    End Sub

    Protected Sub rgVirtualFiles_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgVirtualFiles.ItemInserted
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

    Protected Sub rgVirtualFiles_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgVirtualFiles.ItemUpdated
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

    Protected Sub rgVirtualFiles_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgVirtualFiles.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    '' Added VirtualFile Tab by Bala on 26-Feb-2016 - End
    '' Added Admin Tab by Bala on 26-Feb-2016 - Begin
    Protected Sub edsGrpCompDocs_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGrpCompDocs.Inserted, edsGrpCompDocs.Updated
        If e.Exception Is Nothing Then
            AdminDocskey = DirectCast(e.Entity, ADSTrainingCatDocOrderModel.GROUP_COMPLIANCE_DOCS).GRP_COMP_DOC_ID
        End If
    End Sub

    Protected Sub edsGrpCompDocs_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsGrpCompDocs.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)

        If rgAdminDocs.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgAdminDocs, e.DataSource.Where).ToUpper
        End If
    End Sub

    'Protected Sub btnAttach_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnAttach.Click
    '    TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow).VisibleOnPageLoad = True
    'End Sub

    Protected Sub rgAdminDocs_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAdminDocs.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgAdminDocs.AllowFilteringByColumn = True
            HCClearFilter(rgAdminDocs)
            rgAdminDocs.Rebind()
            TryCast(rgAdminDocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdminDocShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAdminDocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdminDocShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAdminDocs.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAdminDocs.AllowFilteringByColumn = False
            HCClearFilter(rgAdminDocs)
            rgAdminDocs.Rebind()
            TryCast(rgAdminDocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdminDocShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAdminDocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdminDocShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgAdminDocs)
            rgAdminDocs.Rebind()
            rgAdminDocs.AllowFilteringByColumn = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChang.Value = "AdminDocs"
            rgAdminDocs.ClientSettings.Selecting.AllowRowSelect = False
            rgAdminDocs.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgAdminDocs.ClientSettings.Selecting.AllowRowSelect = True
            rgAdminDocs.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                AdminDocskey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GRP_COMP_DOC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            AdminDocskey = ""
        End If

        If e.CommandName = "RowClick" Then
            AdminDocskey = ""
            rgTobeSignduring.Rebind()
        End If
        If e.CommandName = "InitInsert" Then
            rgAdminDocs.AllowFilteringByColumn = False
            HCClearFilter(rgAdminDocs)
            rgAdminDocs.MasterTableView.ClearSelectedItems()
            rgAdminDocs.Rebind()
        End If
        If e.CommandName = "InitInsert" Then
            rgAdminDocs.MasterTableView.ClearSelectedItems()
            rgTobeSignduring.Rebind()
        End If
    End Sub

    Protected Sub HCClearFilter(ByVal filtergrid As RadGrid)
        For Each HCCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf HCCol Is GridTemplateColumn Then
                Dim HCClumn As GridTemplateColumn = TryCast(HCCol, GridTemplateColumn)
                HCClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgAdminDocs_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAdminDocs.PreRender

        If AdminDocskey = "" Then
            If rgAdminDocs.Items.Count > 0 And rgAdminDocs.EditIndexes.Count = 0 And Not rgAdminDocs.MasterTableView.IsItemInserted And rgAdminDocs.SelectedIndexes.Count = 0 Then
                rgAdminDocs.Items(0).Selected = True
                rgAdminDocs.SelectedIndexes.Add(0)
                rgAdminDocs.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgAdminDocs.MasterTableView.FindItemByKeyValue("GRP_COMP_DOC_ID", Convert.ToInt32(AdminDocskey)) IsNot Nothing Then
                rgAdminDocs.MasterTableView.FindItemByKeyValue("GRP_COMP_DOC_ID", Convert.ToInt32(AdminDocskey)).Selected = True
            End If
        End If

        If rgAdminDocs.SelectedIndexes.Count > 0 Then
            hfRowIndex.Value = rgAdminDocs.SelectedItems.Item(0).ItemIndex
        End If

        If rgAdminDocs.EditIndexes.Count > 0 Then
            rgAdminDocs.SelectedIndexes.Add(rgAdminDocs.EditItems.Item(0).ItemIndex)
            rgAdminDocs.MasterTableView.Items(rgAdminDocs.EditItems.Item(0).ItemIndex).Selected = True
            rgAdminDocs.EditItems.Item(0).FireCommandEvent("RowClick", "")
            rgTobeSignduring.Rebind()
        End If

        If rgAdminDocs.Items.Count >= 0 And rgTobeSignduring.MasterTableView.IsItemInserted = False Then
            rgTobeSignduring.Rebind()
        End If

        If rgAdminDocs.EditIndexes.Count = 1 Or rgAdminDocs.MasterTableView.IsItemInserted Then
            rgAdminDocs.ClientSettings.Selecting.AllowRowSelect = False
            rgAdminDocs.ClientSettings.EnablePostBackOnRowClick = False
        End If


        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgAdminDocs.AllowFilteringByColumn Then
                TryCast(rgAdminDocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdminDocShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgAdminDocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdminDocShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgAdminDocs.AllowFilteringByColumn Then
                TryCast(rgAdminDocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdminDocShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgAdminDocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdminDocShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgAdminDocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdminDocClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgAdminDocs_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAdminDocs.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgAdminDocs As RadGrid = TryCast(sender, RadGrid)

            If rgAdminDocs.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then

                Dim cmdItem As GridCommandItem = DirectCast(rgAdminDocs.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                If e.Item.ItemIndex >= 0 Then
                    Dim imgAdminDocAttach As ImageButton = TryCast(dataItem.FindControl("imgAdminDocAttach"), ImageButton)
                    imgAdminDocAttach.OnClientClick = String.Format("return imgAdminDocAttach_OnClientClick(this, {0});", e.Item.ItemIndex)
                End If

                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    Dim lnkcmditemtext = DirectCast(cmdItem.FindControl("lnkCmdItemText"), LinkButton)
                    lnkcmditemtext.Text = "Edit Admin Doc: " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION".ToString)
                    lnkcmditemtext.OnClientClick = "return false"
                    lnkcmditemtext.Style.Add("Cursor", "default")
                    DirectCast(cmdItem.FindControl("imgAddRecord"), ImageButton).Visible = False
                    TryCast(dataItem.FindControl("imgAdminDocAttach"), ImageButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkAdminDocShowFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkAdminDocClearFilter"), LinkButton).Visible = False

                End If

                ' hide add new record button.
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmdItem.FindControl("imgAddRecord"), ImageButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkAdminDocShowFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkAdminDocClearFilter"), LinkButton).Visible = False
                    Dim lnkinsBtn As ImageButton = DirectCast(cmdItem.FindControl("imgAddRecord"), ImageButton)
                    DirectCast(cmdItem.FindControl("lnkCmdItemText"), LinkButton).Text = "Add Admin Doc"
                    DirectCast(cmdItem.FindControl("lnkCmdItemText"), LinkButton).OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("lnkCmdItemText"), LinkButton).Style.Add("Cursor", "default")
                End If

                'Hide edit and delete and add buttons
                If rgAdminDocs.EditIndexes.Count > 0 Or rgAdminDocs.MasterTableView.IsItemInserted Then
                    If Not e.Item.IsInEditMode Then
                        TryCast(dataItem("AdminDocsEditCmdClmn").Controls(0), ImageButton).Visible = False
                        TryCast(dataItem("AdminDocsDelcmdClmn").Controls(0), ImageButton).Visible = False
                        TryCast(dataItem.FindControl("imgAdminDocAttach"), ImageButton).Visible = False
                    End If
                End If

            End If

        End If

        If TypeOf e.Item Is GridDataItem Then

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAdminDocs.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbDescription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDescription"), RadTextBox)
                rtbDescription.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If
        End If

        If TypeOf e.Item Is GridDataItem Then

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAdminDocs.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbDescription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDescription"), RadTextBox)
                rtbDescription.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub rgAdminDocs_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAdminDocs.ItemInserted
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

    Protected Sub rgAdminDocs_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAdminDocs.ItemUpdated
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

    Protected Sub rgAdminDocs_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAdminDocs.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    '' Added Admin Tab Tab by Bala on 26-Feb-2016 - End
    '' Added To be signed during by Bala on 26-Feb-2016 - Begin
    Protected Sub edsCompDocRPeriods_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCompDocRPeriods.Inserted, edsCompDocRPeriods.Updated
        If e.Exception Is Nothing Then
            TobeSignKey = DirectCast(e.Entity, ADSTrainingCatDocOrderModel.COMPLIANCE_DOC_REP_PERIODS).COMP_DOC_PER_ID
        End If
    End Sub

    Protected Sub edsCompDocRPeriods_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCompDocRPeriods.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_COMP_DOC_ID= " & If(rgAdminDocs.SelectedValue Is Nothing, "0", rgAdminDocs.SelectedValue)

        If rgTobeSignduring.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgTobeSignduring, e.DataSource.Where).ToUpper
        End If
    End Sub

    'Protected Sub rcbReportPeriod_SelectionChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
    '    Dim rcbReportPeriod As RadComboBox = TryCast(sender, RadComboBox)
    '    Dim rtbEffDate As RadTextBox = TryCast(rcbReportPeriod.NamingContainer.FindControl("rtbEffDate"), RadTextBox)
    '    Dim rtbTermDate As RadTextBox = TryCast(rcbReportPeriod.NamingContainer.FindControl("rtbTermDate"), RadTextBox)
    '    If rcbReportPeriod.SelectedValue = "" Then
    '        rtbEffDate.Text = ""
    '        rtbTermDate.Text = ""
    '    Else
    '        rtbEffDate.Text = TryCast(TryCast(sender, RadComboBox).SelectedItem.FindControl("lblEffDate"), Label).Text
    '        rtbTermDate.Text = TryCast(TryCast(sender, RadComboBox).SelectedItem.FindControl("lblTermDate"), Label).Text
    '    End If

    '    Dim rdpDueDate As RadDatePicker = TryCast(rcbReportPeriod.NamingContainer.FindControl("rdpDueDate"), RadDatePicker)
    '    rdpDueDate.DateInput.Focus()
    'End Sub

    Protected Sub rgTobeSignduring_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTobeSignduring.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgTobeSignduring.AllowFilteringByColumn = True
            HCClearFilter(rgTobeSignduring)
            rgTobeSignduring.Rebind()
            TryCast(rgTobeSignduring.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSignDocShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTobeSignduring.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSignDocShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTobeSignduring.AllowFilteringByColumn = False
            HCClearFilter(rgTobeSignduring)
            rgTobeSignduring.Rebind()
            TryCast(rgTobeSignduring.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSignDocShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTobeSignduring.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSignDocShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgTobeSignduring)
            rgTobeSignduring.Rebind()
            rgTobeSignduring.AllowFilteringByColumn = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChang.Value = "Signed"
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                TobeSignKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("COMP_DOC_PER_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            TobeSignKey = ""
        End If

        If e.CommandName = "RebindGrid" Then
            rgTobeSignduring.Rebind()
        End If
        If e.CommandName = "InitInsert" Then
            rgTobeSignduring.AllowFilteringByColumn = False
            HCClearFilter(rgTobeSignduring)
            rgTobeSignduring.MasterTableView.ClearSelectedItems()
            rgTobeSignduring.Rebind()
        End If

        '' Added by Sridevi on 01-02-2017
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgTobeSignduring.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgTobeSignduring.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgTobeSignduring_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTobeSignduring.PreRender
        If rgTobeSignduring.AllowFilteringByColumn Then
            TryCast(rgTobeSignduring.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSignDocShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTobeSignduring.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSignDocShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTobeSignduring.AllowFilteringByColumn Then
            TryCast(rgTobeSignduring.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSignDocShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTobeSignduring.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSignDocShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTobeSignduring.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSignDocClearFilter"), LinkButton).Visible = False
        End If

        If TobeSignKey = "" Then
            If rgTobeSignduring.Items.Count > 0 And rgTobeSignduring.EditIndexes.Count = 0 And Not rgTobeSignduring.MasterTableView.IsItemInserted And rgTobeSignduring.SelectedIndexes.Count = 0 Then
                rgTobeSignduring.Items(0).Selected = True
                rgTobeSignduring.SelectedIndexes.Add(0)
                rgTobeSignduring.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgTobeSignduring.MasterTableView.FindItemByKeyValue("COMP_DOC_PER_ID", Convert.ToInt32(TobeSignKey)) IsNot Nothing Then
                rgTobeSignduring.MasterTableView.FindItemByKeyValue("COMP_DOC_PER_ID", Convert.ToInt32(TobeSignKey)).Selected = True
            End If
        End If

    End Sub

    Protected Sub rgTobeSignduring_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTobeSignduring.ItemDataBound
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgTobeSignduring As RadGrid = TryCast(sender, RadGrid)
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

        If (TypeOf e.Item Is GridEditableItem) And (e.Item.IsInEditMode) And e.Item.OwnerTableView.IsItemInserted = False Then
            Dim rtbEffDate As RadTextBox = TryCast(editItem.FindControl("rtbEffDate"), RadTextBox)
            Dim rtbTermDate As RadTextBox = TryCast(editItem.FindControl("rtbTermDate"), RadTextBox)
            rtbEffDate.Text = TryCast(TryCast(editItem.FindControl("rcbReportPeriod"), RadComboBox).SelectedItem.FindControl("lblEffDate"), Label).Text
            rtbTermDate.Text = TryCast(TryCast(editItem.FindControl("rcbReportPeriod"), RadComboBox).SelectedItem.FindControl("lblTermDate"), Label).Text
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim cmdItem As GridCommandItem = DirectCast(rgTobeSignduring.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("TobeSignduringEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("TobeSignduringDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("imgAddRecord"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSignDocShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSignDocClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As ImageButton = DirectCast(cmdItem.FindControl("imgAddRecord"), ImageButton)
                DirectCast(cmdItem.FindControl("lnkSignCmdItemText"), LinkButton).Text = "Add To be signed during"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkSignCmdItemText"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkSignCmdItemText"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkSingCmdItemText As LinkButton = DirectCast(cmdItem.FindControl("lnkSignCmdItemText"), LinkButton)
                lnkSingCmdItemText.Text = "Edit To be signed during:  " + DataBinder.Eval(e.Item.DataItem, "ACADEMIC_REPORTING_PERIODS.REPORTING_PERIOD_NAME".ToString)
                lnkSingCmdItemText.OnClientClick = "return false"
                lnkSingCmdItemText.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("imgAddRecord"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSignDocShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSignDocClearFilter"), LinkButton).Visible = False
            End If

            If rgTobeSignduring.EditIndexes.Count > 0 Or rgTobeSignduring.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTobeSignduring.MasterTableView.IsItemInserted Then
                    Dim rcbReportPeriod As RadComboBox = TryCast(editItem("ACADEMIC_REPORTING_PERIODS.REPORTING_PERIOD_NAME").FindControl("rcbReportPeriod"), RadComboBox)
                    rcbReportPeriod.Focus()
                    TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 103
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 104
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTobeSignduring.MasterTableView.IsItemInserted Then
                    Dim rcbReportPeriod As RadComboBox = TryCast(editItem("ACADEMIC_REPORTING_PERIODS.REPORTING_PERIOD_NAME").FindControl("rcbReportPeriod"), RadComboBox)
                    rcbReportPeriod.Focus()
                    TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 103
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 104
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgTobeSignduring_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTobeSignduring.ItemInserted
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

    Protected Sub rgTobeSignduring_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTobeSignduring.ItemUpdated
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

    Protected Sub rgTobeSignduring_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTobeSignduring.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    '' Added To be signed during Tab by Bala on 26-Feb-2016 - End
    '' Added Medical History by Bala on 26-Feb-2016 - Begin
    Protected Sub edsMedicalHis_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsMedicalHis.Inserted, edsMedicalHis.Updated
        If e.Exception Is Nothing Then
            MedicalHiskey = DirectCast(e.Entity, ADSTrainingCatDocOrderModel.GROUP_FILL_IN_DOCS).GRP_FILL_IN_DOC_ID
        End If
    End Sub

    Protected Sub edsMedicalHis_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsMedicalHis.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)

        If rgMedicalHistory.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgMedicalHistory, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgMedicalHistory_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMedicalHistory.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                MedicalHiskey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GRP_FILL_IN_DOC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            MedicalHiskey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgMedicalHistory.AllowFilteringByColumn = True
            HCClearFilter(rgMedicalHistory)
            rgMedicalHistory.Rebind()
            TryCast(rgMedicalHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMedicalHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgMedicalHistory.AllowFilteringByColumn = False
            rgMedicalHistory.Rebind()
            TryCast(rgMedicalHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMedicalHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgMedicalHistory)
        End If
        If e.CommandName = "InitInsert" Then
            rgMedicalHistory.AllowFilteringByColumn = False
            HCClearFilter(rgMedicalHistory)
            rgMedicalHistory.MasterTableView.ClearSelectedItems()
            rgMedicalHistory.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgMedicalHistory.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgMedicalHistory.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgMedicalHistory_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgMedicalHistory.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgMedicalHistory As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgMedicalHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("MedicalHisEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("MedicalHisDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkMedicalClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkMedicalShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddMedical"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddMedical"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddMedical As LinkButton = DirectCast(cmdItem.FindControl("lnkAddMedical"), LinkButton)
                lnkAddMedical.Text = "Edit Medical History : " + DataBinder.Eval(e.Item.DataItem, "FILL_IN_DOCS.DESCRIPTION".ToString)
                lnkAddMedical.OnClientClick = "return false"
                lnkAddMedical.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkMedicalClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkMedicalShowHideFilter"), LinkButton).Visible = False
            End If

            If rgMedicalHistory.EditIndexes.Count > 0 Or rgMedicalHistory.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgMedicalHistory.MasterTableView.IsItemInserted Then
                    Dim rcbDecription As RadComboBox = TryCast(editItem("FILL_IN_DOCS.DESCRIPTION").FindControl("rcbDecription"), RadComboBox)
                    rcbDecription.Focus()
                    TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgMedicalHistory.MasterTableView.IsItemInserted Then
                    Dim rtbGroupDesc As RadTextBox = TryCast(editItem("GROUP_DESCRIPTION").FindControl("rtbGroupDesc"), RadTextBox)
                    rtbGroupDesc.Focus()
                    TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

        End If
    End Sub

    Protected Sub rgMedicalHistory_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgMedicalHistory.PreRender
        If MedicalHiskey = "" Then
            If rgMedicalHistory.Items.Count > 0 And rgMedicalHistory.EditIndexes.Count = 0 And Not rgMedicalHistory.MasterTableView.IsItemInserted And rgMedicalHistory.SelectedIndexes.Count = 0 Then
                rgMedicalHistory.Items(0).Selected = True
                rgMedicalHistory.SelectedIndexes.Add(0)
                rgMedicalHistory.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgMedicalHistory.MasterTableView.FindItemByKeyValue("GRP_FILL_IN_DOC_ID", Convert.ToInt32(MedicalHiskey)) IsNot Nothing Then
                rgMedicalHistory.MasterTableView.FindItemByKeyValue("GRP_FILL_IN_DOC_ID", Convert.ToInt32(MedicalHiskey)).Selected = True
            End If
        End If

        If rgMedicalHistory.AllowFilteringByColumn Then
            TryCast(rgMedicalHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMedicalHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgMedicalHistory.AllowFilteringByColumn Then
            TryCast(rgMedicalHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgMedicalHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMedicalHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMedicalClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub rgMedicalHistory_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgMedicalHistory.ItemInserted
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

    Protected Sub rgMedicalHistory_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgMedicalHistory.ItemUpdated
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

    Protected Sub rgMedicalHistory_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgMedicalHistory.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    '' Added Medical History Tab by Bala on 26-Feb-2016 - End
    '' Added Allergy by Bala on 26-Feb-2016 - Begin
    Protected Sub edsAllergy_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAllergy.Inserted, edsAllergy.Updated
        If e.Exception Is Nothing Then
            Allergykey = DirectCast(e.Entity, ADSTrainingCatDocOrderModel.ALLERGY_TYPES).ALLERGY_ID
        End If
    End Sub

    Protected Sub edsAllergy_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAllergy.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)

        If rgAllergies.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgAllergies, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgAllergies_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAllergies.ItemCommand
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgAllergies As RadGrid = TryCast(sender, RadGrid)
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cbEDisp As CheckBox = DirectCast(e.Item.FindControl("cbEDisp"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsAllergy.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbEDisp.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsAllergy.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbEDisp.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Allergykey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ALLERGY_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Allergykey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgAllergies.AllowFilteringByColumn = True
            HCClearFilter(rgAllergies)
            rgAllergies.Rebind()
            TryCast(rgAllergies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllergiesShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAllergies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllergiesShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgAllergies.AllowFilteringByColumn = False
            rgAllergies.Rebind()
            TryCast(rgAllergies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllergiesShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAllergies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllergiesShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgAllergies)
        End If
        If e.CommandName = "InitInsert" Then
            rgAllergies.AllowFilteringByColumn = False
            HCClearFilter(rgAllergies)
            rgAllergies.MasterTableView.ClearSelectedItems()
            rgAllergies.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgAllergies.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgAllergies.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgAllergies_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAllergies.PreRender

        If Allergykey = "" Then
            If rgAllergies.Items.Count > 0 And rgAllergies.EditIndexes.Count = 0 And Not rgAllergies.MasterTableView.IsItemInserted And rgAllergies.SelectedIndexes.Count = 0 Then
                rgAllergies.Items(0).Selected = True
                rgAllergies.SelectedIndexes.Add(0)
                rgAllergies.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgAllergies.MasterTableView.FindItemByKeyValue("ALLERGY_ID", Convert.ToInt32(Allergykey)) IsNot Nothing Then
                rgAllergies.MasterTableView.FindItemByKeyValue("ALLERGY_ID", Convert.ToInt32(Allergykey)).Selected = True
            End If
        End If

        If rgAllergies.AllowFilteringByColumn Then
            TryCast(rgAllergies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllergiesShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAllergies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllergiesShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAllergies.AllowFilteringByColumn Then
            TryCast(rgAllergies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllergiesShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAllergies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllergiesShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAllergies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllergiesClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub rgAllergies_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAllergies.ItemDataBound
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgAllergies As RadGrid = TryCast(sender, RadGrid)
        Dim cmdItem As GridCommandItem = DirectCast(rgAllergies.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)


        If (TypeOf e.Item Is GridEditableItem) And (e.Item.IsInEditMode) And e.Item.OwnerTableView.IsItemInserted = False Then
        ElseIf (TypeOf e.Item Is GridEditableItem) And (e.Item.IsInEditMode) And e.Item.OwnerTableView.IsItemInserted = True Then
            Dim rntbDisSeg As RadNumericTextBox = TryCast(editedItem.FindControl("rntbDisSeg"), RadNumericTextBox)
            rntbDisSeg.Text = "0"
        End If

        If TypeOf e.Item Is GridDataItem Then


            Dim imgEdit As ImageButton = TryCast(dataItem("AllergiesEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("AllergiesDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkAllergiesClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAllergiesShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddAllergies"), LinkButton).Text = "Add Allergies"
                DirectCast(cmdItem.FindControl("lnkAddAllergies"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddAllergies"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddAllergies As LinkButton = DirectCast(cmdItem.FindControl("lnkAddAllergies"), LinkButton)
                lnkAddAllergies.Text = "Edit Allergy Type:  " + DataBinder.Eval(e.Item.DataItem, "ALLERGY_TYPE".ToString)
                lnkAddAllergies.OnClientClick = "return false"
                lnkAddAllergies.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAllergiesClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAllergiesShowHideFilter"), LinkButton).Visible = False
            End If

            If rgAllergies.EditIndexes.Count > 0 Or rgAllergies.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAllergies.MasterTableView.IsItemInserted Then
                    Dim rntbDisSeg As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbDisSeg"), RadNumericTextBox)
                    rntbDisSeg.Focus()
                    TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAllergies.MasterTableView.IsItemInserted Then
                    Dim rntbDisSeg As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbDisSeg"), RadNumericTextBox)
                    rntbDisSeg.Focus()
                    TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

        End If
    End Sub

    Protected Sub rgAllergies_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAllergies.ItemInserted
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

    Protected Sub rgAllergies_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAllergies.ItemUpdated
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

    Protected Sub rgAllergies_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAllergies.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    '' Added Medical History Tab by Bala on 26-Feb-2016 - End
    '' Added DoctorOrderTemplate by Bala on 26-Feb-2016 - Begin
    Protected Sub rbCopyDoc_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCopyDoc.Click
        Dim mgecpy, msgErr As OracleParameter
        Dim rcbGroupDocTemp As RadComboBox = TryCast(ucGroupForGridDoctor.FindControl("rcbGroup"), RadComboBox)

        If rgDoctorOrderTemplates.MasterTableView.GetSelectedItems().Length <> 0 Then

            For Each item As GridDataItem In rgDoctorOrderTemplates.MasterTableView.GetSelectedItems

                If hfDocOrderTempId.Value = "" Then
                    hfDocOrderTempId.Value = item.GetDataKeyValue("doc_order_temp_id")
                    hfTempName.Value = item.GetDataKeyValue("template_name")
                Else
                    hfDocOrderTempId.Value = hfDocOrderTempId.Value & "," & item.GetDataKeyValue("doc_order_temp_id")
                    hfTempName.Value = hfTempName.Value & "," & item.GetDataKeyValue("template_name")
                End If
            Next

            Try
                Dim con As New OracleConnection
                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                ' Dhamu modified parameter l_new_doc_order_temp_id instead of l_doc_order_temp_id to add doc_order_temp_details table on 13-Jan-2016
                Dim DocTempCpyQuery As String = " DECLARE " &
                                                            " l_tot_rec			        NUMBER ;   " &
                                                            " l_doc_order_temp_id	    NUMBER ; " &
                                                            " l_new_doc_order_temp_id	NUMBER ; " &
                                                            " l_template_name		    VARCHAR2(60) ; " &
                                                            " l_trmt_cnt                NUMBER ; " &
                                                            " l_dest_trmt_cnt           NUMBER ;   " &
                                                            " l_not_copy_cnt            NUMBER := 0 ;  " &
                                                            " l_response                VARCHAR2(50) ; " &
                                                            " l_temp_cnt                NUMBER ;  " &
                                                            " l_cursor			        SYS_REFCURSOR ; " &
                                                " BEGIN  " &
                                                         " OPEN l_cursor FOR " &
                                                          " SELECT " &
                                                                   " doc_order_temp_id " &
                                                                   " , template_name " &
                                                          " FROM " &
                                                                   " doc_order_templates " &
                                                          " WHERE " &
                                                                   " doc_order_temp_id IN (" & hfDocOrderTempId.Value & ") ; " &
                                                          " LOOP " &
                                                                   " FETCH l_cursor " &
                                                              " INTO " &
                                                                       " l_doc_order_temp_id " &
                                                                       " , l_template_name ; " &
                                                                       " EXIT WHEN l_cursor%NOTFOUND ; " &
                                                              " /* To check whether the target group has template with same name */ " &
                                                              " SELECT " &
                                                                         " COUNT(*) " &
                                                              " INTO " &
                                                                         " l_temp_cnt " &
                                                              " FROM " &
                                                                         " doc_order_templates dot " &
                                                              " WHERE " &
                                                                         " dot.grp_id = :P_DEST_GRP_ID " &
                                                                         " AND dot.template_name = l_template_name ; " &
                                                                      " IF l_temp_cnt > 0 THEN " &
                                                                           " l_template_name := SUBSTR(l_template_name, 0, 43) || '_(' || TO_CHAR(SYSDATE,'YYYYMMDDHHMISS') || ')'  ; " &
                                                                      " ELSE  " &
                                                                           " l_template_name := l_template_name ; " &
                                                                      " END IF ;  " &
                                                              " /* select count of treatment */ " &
                                                              " SELECT " &
                                                                       " COUNT(dotd.trmt_mod_id)   " &
                                                              " INTO " &
                                                                       " l_trmt_cnt " &
                                                              " FROM " &
                                                                       " doc_order_temp_details dotd " &
                                                              " WHERE " &
                                                                       " dotd.doc_order_temp_id = l_doc_order_temp_id ; " &
                                                              " IF l_trmt_cnt > 0 THEN   " &
                                                                     " /* Select count of treatment not exists in destinatin group */ " &
                                                                     " SELECT " &
                                                                              " COUNT(*)  " &
                                                                              " INTO   " &
                                                                              " l_dest_trmt_cnt " &
                                                                     " FROM " &
                                                                              " doc_order_temp_details  dotd " &
                                                                              " , treatments            trmt   " &
                                                                     " WHERE" &
                                                                              " dotd.trmt_mod_id = trmt.trmt_mod_id " &
                                                                              " AND dotd.doc_order_temp_id = l_doc_order_temp_id " &
                                                                              " AND NOT EXISTS ( SELECT 1  FROM treatments t WHERE t.grp_id = :P_DEST_GRP_ID AND UPPER(t.treatment) = UPPER(trmt.treatment) ) ; " &
                                                                     " IF l_dest_trmt_cnt > 0 THEN " &
                                                                         " l_not_copy_cnt := l_not_copy_cnt + 1 ; " &
                                                                     " END IF ; " &
                                                             " END IF ;   " &
                                                             " IF l_trmt_cnt = 0 OR ( l_trmt_cnt > 0 AND l_dest_trmt_cnt = 0 )  THEN  " &
                                                                   " SELECT cla_doc_order_temp_seq.nextval INTO l_new_doc_order_temp_id FROM DUAL ; " &
                                                                       " /* Insert doctor order template for this group */ " &
                                                                       " INSERT INTO " &
                                                                                      " doc_order_templates ( " &
                                                                                      " doc_order_temp_id  " &
                                                                                      " , template_name " &
                                                                                      " , termination_date   " &
                                                                                      " , description  " &
                                                                                      " , duration  " &
                                                                                      " , duration_period " &
                                                                                      " , frequency " &
                                                                                      " , dx_code_1  " &
                                                                                      " , dx_code_2  " &
                                                                                      " , dx_code_3  " &
                                                                                      " , dx_code_4  " &
                                                                                      " , comments " &
                                                                                      " , grp_id  " &
                                                                                      " , effective_date " &
                                                                               " )   " &
                                                                      " SELECT " &
                                                                                 " l_new_doc_order_temp_id  " &
                                                                                 " , l_template_name   " &
                                                                                 " , add_months(sysdate, 12) - 1" &
                                                                                 " , description  " &
                                                                                 " , duration   " &
                                                                                 " , duration_period " &
                                                                                 " , frequency   " &
                                                                                 " , dx_code_1  " &
                                                                                 " , dx_code_2 " &
                                                                                 " , dx_code_3  " &
                                                                                 " , dx_code_4  " &
                                                                                 " , comments  " &
                                                                                 " , :P_DEST_GRP_ID " &
                                                                                 " , sysdate " &
                                                                    " FROM " &
                                                                                 " doc_order_templates " &
                                                                    " WHERE " &
                                                                                 " doc_order_temp_id = l_doc_order_temp_id ; " &
                                                                    " INSERT INTO " &
                                                                                   " doc_order_temp_details ( " &
                                                                                   " doc_order_temp_id  " &
                                                                                   " , dr_order_prc_id " &
                                                                                   " , comments " &
                                                                              " )  " &
                                                                    " SELECT " &
                                                                             " l_new_doc_order_temp_id " &
                                                                             " , dr_order_prc_id  " &
                                                                             " , comments  " &
                                                                    " FROM " &
                                                                             " doc_order_temp_details   " &
                                                                    " WHERE " &
                                                                             " doc_order_temp_id = l_doc_order_temp_id " &
                                                                             " AND dr_order_prc_id IS NOT NULL ; " &
                                                                   " IF l_trmt_cnt > 0 THEN " &
                                                                         " /* Insert doctor order template details */ " &
                                                                         " INSERT INTO " &
                                                                                        " doc_order_temp_details ( " &
                                                                                        " doc_order_temp_id " &
                                                                                        " , comments   " &
                                                                                        " , trmt_mod_id  " &
                                                                                        " )  " &
                                                                         " SELECT " &
                                                                                  " l_new_doc_order_temp_id  " &
                                                                                  " , comments  " &
                                                                                  " , dt.trmt_mod_id  " &
                                                                         " FROM " &
                                                                                  " doc_order_temp_details  dotd " &
                                                                                  " , treatments            t  " &
                                                                                  " , treatments            dt    " &
                                                                         " WHERE " &
                                                                                  " t.trmt_mod_id = dotd.trmt_mod_id  " &
                                                                                  " AND doc_order_temp_id = l_doc_order_temp_id " &
                                                                                  " AND dt.grp_id  = :P_DEST_GRP_ID " &
                                                                                  " AND UPPER(dt.treatment) = UPPER(t.treatment)  AND dt.display_flag = 'Y' ; " &
                                                                   " END IF ; " &
                                                                   " /* Insert doctor order body_parts details */                       " &
                                                                    "         INSERT INTO                                               " &
                                                                    "                doc_order_body_parts(                              " &
                                                                    "                    doc_order_temp_id                              " &
                                                                    "                    , body_area_id				                    " &
                                                                    "                    , body_part_id                                 " &
                                                                    "                   )                                               " &
                                                                    "               Select                                              " &
                                                                    "                    l_new_doc_order_temp_id                        " &
                                                                    "                   , dobp.body_area_id                             " &
                                                                    "                    , dobp.body_part_id                            " &
                                                                    "                FROM                                               " &
                                                                    "                   doc_order_body_parts    dobp                    " &
                                                                    "                WHERE                                              " &
                                                                    "                   dobp.doc_order_temp_id = l_doc_order_temp_id  ;  " &
                                                              " END IF ;  " &
                                                         " END LOOP ; " &
                                                      " CLOSE l_cursor ; " &
                                                    " COMMIT ;  " &
                                                  " :P_COPY_CNT := l_not_copy_cnt ; " &
                                                  " :P_MESSAGE := 'SUCCESS' ; " &
                                              " EXCEPTION " &
                                                    " WHEN OTHERS THEN " &
                                                        " :P_MESSAGE := SQLERRM ; " &
                                                        " ROLLBACK ;" &
                                              " END;  "

                cmd = New OracleCommand(DocTempCpyQuery, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = rcbGroupDocTemp.SelectedValue
                msgErr = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                msgErr.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(msgErr)

                mgecpy = New OracleParameter("P_COPY_CNT", OracleType.Number, 10)
                mgecpy.Direction = ParameterDirection.Output
                cmd.Parameters.Add(mgecpy)
                cmd.ExecuteNonQuery()
                If mgecpy.Value > 0 Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(mgecpy.Value & " Doctor order template(s) have identical treatment. others  have been copied successfully.")
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Doctor order templates have been copied successfully.")
                End If
                msgErr.Value = msgErr.Value.ToString().Trim()
                If msgErr.Value <> "SUCCESS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(msgErr.Value)
                Else
                    If rcbGroupDocTemp.SelectedValue = hfGroupId.Value Then
                        rgDoctorOrderTemplates.Rebind()
                    End If
                End If
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in Loading Copy Doctor Order Templates, Please contact Administrator.")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            rcbGroupDocTemp.ClearSelection()
            rcbGroupDocTemp.Text = ""
            rtbDocGroupName.Text = ""
        End If
    End Sub

    Protected Sub rgDoctorOrderTemplates_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDoctorOrderTemplates.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgDoctorOrderTemplates.AllowFilteringByColumn = True
            HCClearFilter(rgDoctorOrderTemplates)
            rgDoctorOrderTemplates.Rebind()
            TryCast(rgDoctorOrderTemplates.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDocOrderShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDoctorOrderTemplates.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDocOrderShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgDoctorOrderTemplates.AllowFilteringByColumn = False
            rgDoctorOrderTemplates.Rebind()
            TryCast(rgDoctorOrderTemplates.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDocOrderShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDoctorOrderTemplates.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDocOrderShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgDoctorOrderTemplates)
        End If
    End Sub

    Protected Sub rgDoctorOrderTemplates_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDoctorOrderTemplates.PreRender
        If rgDoctorOrderTemplates.Items.Count > 0 And rgDoctorOrderTemplates.EditIndexes.Count = 0 And Not rgDoctorOrderTemplates.MasterTableView.IsItemInserted And rgDoctorOrderTemplates.SelectedIndexes.Count = 0 Then
            rgDoctorOrderTemplates.Items(0).Selected = True
            rgDoctorOrderTemplates.SelectedIndexes.Add(0)
            rgDoctorOrderTemplates.Items(0).FireCommandEvent("RowClick", "")
        End If


        If rgDoctorOrderTemplates.AllowFilteringByColumn Then
            TryCast(rgDoctorOrderTemplates.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDocOrderShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDoctorOrderTemplates.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDocOrderShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgDoctorOrderTemplates.AllowFilteringByColumn Then
            TryCast(rgDoctorOrderTemplates.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDocOrderShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgDoctorOrderTemplates.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDocOrderShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDoctorOrderTemplates.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDocOrderClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    '' Added DoctorOrderTemplate Tab by Bala on 26-Feb-2016 - End
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgAthTrainer.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAthTrainer.MasterTableView.GetColumn("LAST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAthTrainer.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAthTrainer.MasterTableView.GetColumn("NPI_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAthTrainer.MasterTableView.GetColumn("SOFTCARE_TIN_EXTENSION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgAthTrainer.MasterTableView.GetColumn("TRAINER_TYPES.description").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgSports.MasterTableView.GetColumn("STUDENT_SPORTS.description").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgBodyAreas.MasterTableView.GetColumn("BODY_AREAS.description").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayStatus.MasterTableView.GetColumn("PLAY_STAT_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayStatus.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlayStatus.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlayStatus.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgReportPeriods.MasterTableView.GetColumn("REPORTING_PERIOD_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgReportPeriods.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgReportPeriods.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgAttachmentTypes.MasterTableView.GetColumn("ATT_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAttachmentTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMedProviders.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMedProviders.MasterTableView.GetColumn("LAST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMedProviders.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgSportsLoc.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgProtectiveGears.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgEventTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTrainCategories.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgVirtualFiles.MasterTableView.GetColumn("ATTACHMENT_TYPES.ATT_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgVirtualFiles.MasterTableView.GetColumn("TRAINER_VIEW_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgVirtualFiles.MasterTableView.GetColumn("STUDENT_VIEW_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgVirtualFiles.MasterTableView.GetColumn("CONFIDENTIAL_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAdminDocs.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAdminDocs.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgAdminDocs.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTobeSignduring.MasterTableView.GetColumn("ACADEMIC_REPORTING_PERIODS.REPORTING_PERIOD_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTobeSignduring.MasterTableView.GetColumn("ACADEMIC_REPORTING_PERIODS.EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTobeSignduring.MasterTableView.GetColumn("ACADEMIC_REPORTING_PERIODS.TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTobeSignduring.MasterTableView.GetColumn("DUE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgMedicalHistory.MasterTableView.GetColumn("FILL_IN_DOCS.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMedicalHistory.MasterTableView.GetColumn("FILL_IN_DOCS.FILL_IN_DOC_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMedicalHistory.MasterTableView.GetColumn("GROUP_DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMedicalHistory.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgMedicalHistory.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgAllergies.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgAllergies.MasterTableView.GetColumn("ALLERGY_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAllergies.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAllergies.MasterTableView.GetColumn("APPLICATION_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAllergies.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgDoctorOrderTemplates.MasterTableView.GetColumn("template_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgDoctorOrderTemplates.MasterTableView.GetColumn("eff_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgDoctorOrderTemplates.MasterTableView.GetColumn("term_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        If rgNutritionForms.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgNutritionForms.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgNutritionist.MasterTableView.GetColumn("LAST_NAME").CurrentFilterValue = "" Then
            rgNutritionist.MasterTableView.GetColumn("LAST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        rgNutritionist.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgNutritionist.MasterTableView.GetColumn("MIDDLE_INITIAL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgNutritionist.MasterTableView.GetColumn("TITLE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgNutritionist.MasterTableView.GetColumn("NPI").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgNutritionist.MasterTableView.GetColumn("user_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgNutritionist.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgNutritionist.MasterTableView.GetColumn("CREDENTIAL_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgNutritionist.MasterTableView.GetColumn("CERTIFY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgNutritionist.MasterTableView.GetColumn("MAX_APPT_COUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    Protected Sub rgNutritionForms_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgNutritionForms.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgNutritionForms.AllowFilteringByColumn = True
            TryCast(rgNutritionForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriFormShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgNutritionForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriFormShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgNutritionForms.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgNutritionForms.AllowFilteringByColumn = False
            TryCast(rgNutritionForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriFormShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgNutritionForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriFormShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgNutritionForms.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            rgNutritionForms.Rebind()
            rgNutritionForms.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgNutritionForms_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgNutritionForms.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgNutritionForms.AllowFilteringByColumn Then
                TryCast(rgNutritionForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriFormShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgNutritionForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriFormShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgNutritionForms.AllowFilteringByColumn Then
                TryCast(rgNutritionForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriFormShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgNutritionForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriFormShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgNutritionForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriFormClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rbcopies_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbcopies.Click
        Dim CopySuccess As String = ""
        Dim NutriFormTypeId As String = ""
        Dim Query As String = ""

        For Each item As GridDataItem In rgNutritionForms.SelectedItems
            If CopySuccess = "" Then
                NutriFormTypeId = item.GetDataKeyValue("nutri_form_typ_id")
            Else
                NutriFormTypeId = NutriFormTypeId & "," & item.GetDataKeyValue("nutri_form_typ_id")
            End If
        Next

        If rgNutritionForms.MasterTableView.GetSelectedItems.Length <> 0 And rcbDestGrp.SelectedValue <> "" Then

            Try

                Query = " DECLARE " &
                                                    " l_source_nutri_form_type_id 	NUMBER ; " &
                                                    " l_source_desc			VARCHAR2(50); " &
                                                    " l_source_disp_flag		VARCHAR2(1); " &
                                                    " l_source_disp_seq			NUMBER ; " &
                                                    " l_dest_nutri_form_typ_id  		NUMBER ; " &
                                                    " l_dest_nutri_form_sec_id  		NUMBER ; " &
                                                    " l_dest_nutri_form_ques_id 		NUMBER ; " &
                                                    " l_cursor	    		SYS_REFCURSOR; " &
                                    " BEGIN " &
                         " OPEN l_cursor FOR " &
                                        " ' SELECT " &
                                                      " nutri_form_typ_id " &
                                                      " , description " &
                                                      " , display_flag " &
                                                      " , display_seq " &
                                            " FROM " &
                                                      " nutrition_form_types " &
                                            " WHERE " &
                                                " nutri_form_typ_id IN ( ' || :P_NUTRI_FORM_TYP_ID  || ') ' ; " &
                                    " LOOP " &
                                             " FETCH " &
                                                         " l_cursor " &
                                             " INTO " &
                                                         " l_source_nutri_form_type_id " &
                                                         " , l_source_desc " &
                                                         " , l_source_disp_flag " &
                                                         " , l_source_disp_seq ; " &
                                            " EXIT WHEN " &
                                                            " l_cursor% NOTFOUND; " &
                                         " SELECT " &
                                                     " cla_nutri_form_typ_seq.NEXTVAL " &
                                          " INTO " &
                                                      " l_dest_nutri_form_typ_id " &
                                          " FROM  " &
                                                      " dual ; " &
                                          " INSERT INTO " &
                                                            " nutrition_form_types" &
                                                     " ( " &
                                                            " nutri_form_typ_id" &
                                                            " , description " &
                                                            " , display_flag " &
                                                            " , display_seq" &
                                                            " , grp_id" &
                                                    " ) " &
                                         " VALUES " &
                                                         " ( " &
                                                                 " l_dest_nutri_form_typ_id" &
                                                                 " , l_source_desc" &
                                                                 " , l_source_disp_flag " &
                                                                 " , l_source_disp_seq" &
                                                                  " , :P_GRP_ID " &
                                                          " )  ;  " &
                            " FOR sec_rec IN " &
                                             " ( " &
                                                 " SELECT " &
                                                             " nutri_form_sec_id " &
                                                             " , description " &
                                                             " , display_flag " &
                                                             " , display_seq" &
                                                " FROM " &
                                                           " nutrition_form_sections " &
                                                " WHERE " &
                                                         " nutri_form_typ_id = l_source_nutri_form_type_id" &
                                           " ) " &
                                   " LOOP " &
                                        " SELECT " &
                                                     " cla_nutri_form_sec_seq.NEXTVAL " &
                                        " INTO " &
                                                    " l_dest_nutri_form_sec_id " &
                                        " FROM " &
                                                        " dual ; " &
                                         " INSERT INTO " &
                                                             " nutrition_form_sections" &
                                                               " ( " &
                                                                    " nutri_form_sec_id " &
                                                                    " , description " &
                                                                    " , display_flag " &
                                                                    " , display_seq " &
                                                                    " , nutri_form_typ_id " &
                                                               " ) " &
                                           " VALUES " &
                                                           " ( " &
                                                                    " l_dest_nutri_form_sec_id " &
                                                                    " , sec_rec.description " &
                                                                    " , sec_rec.display_flag " &
                                                                    " , sec_rec.display_seq " &
                                                                    " , l_dest_nutri_form_typ_id " &
                                                           " ) ; " &
                                   " FOR ques_rec IN " &
                                                    " ( " &
                                                         " SELECT " &
                                                                " nutri_form_ques_id " &
                                                                " , question_text " &
                                                                " , answer_type " &
                                                                " , gather_detail_answer_flag " &
                                                                " , display_flag " &
                                                                " , display_seq " &
                                                    " FROM " &
                                                                " nutrition_form_questions " &
                                                     " WHERE " &
                                                               " nutri_form_sec_id = sec_rec.nutri_form_sec_id" &
                                                  " )  " &
                                      " LOOP " &
                                                      "  SELECT " &
                                                                 " cla_nutri_ques_seq.NEXTVAL " &
                                                      " INTO" &
                                                                " l_dest_nutri_form_ques_id " &
                                                      " FROM " &
                                                               " dual ; " &
                                         " INSERT INTO " &
                                                       " nutrition_form_questions " &
                                                            " ( " &
                                                                " nutri_form_ques_id" &
                                                               " , question_text" &
                                                               " , answer_type" &
                                                               " , gather_detail_answer_flag " &
                                                                " , display_flag, display_seq " &
                                                                " , nutri_form_sec_id " &
                                                            " ) " &
                                         " VALUES " &
                                                            " ( " &
                                                                " l_dest_nutri_form_ques_id " &
                                                                " , ques_rec.question_text" &
                                                                " , ques_rec.answer_type" &
                                                                " , ques_rec.gather_detail_answer_flag " &
                                                                " , ques_rec.display_flag " &
                                                                " , ques_rec.display_seq " &
                                                                " , l_dest_nutri_form_sec_id " &
                                                                " ) ; " &
                                     " FOR ans_rec IN (" &
                                                        " SELECT " &
                                                                 " description " &
                                                                " , display_flag " &
                                                                " , display_seq " &
                                                        " FROM " &
                                                                " potential_nutri_answers " &
                                                       " WHERE " &
                                                                " nutri_form_ques_id = ques_rec.nutri_form_ques_id" &
                                                         " ) " &
                                        " LOOP " &
                                         " INSERT INTO" &
                                                            " potential_nutri_answers" &
                                                          " ( " &
                                                                " description " &
                                                                " , display_flag " &
                                                                " , display_seq " &
                                                                " , nutri_form_ques_id " &
                                                        " ) " &
                                          " VALUES " &
                                                        " ( " &
                                                                " ans_rec.description" &
                                                                " , ans_rec.display_flag" &
                                                                " , ans_rec.display_seq" &
                                                                " ,  l_dest_nutri_form_ques_id " &
                                                        " ) ; " &
                                     " END LOOP ; " &
                            " END LOOP ; " &
                      " END LOOP ; " &
                " END LOOP; " &
                " CLOSE l_cursor; " &
                " END;  "

                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(Query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = rcbDestGrp.SelectedValue
                cmd.Parameters.Add("P_NUTRI_FORM_TYP_ID", OracleType.VarChar, 60).Value = NutriFormTypeId
                cmd.ExecuteNonQuery()
                CopySuccess = "SUCCESS"
                rcbDestGrp.ClearSelection()
                ''lblNutriGrpName.Text = ""
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in copying records")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        If CopySuccess = "SUCCESS" Then
            rcbDestGrp.ClearSelection()
            rcbDestGrp.Text = ""
            rtbNutGrpName.Text = ""
            RadAjaxManager.GetCurrent(Me.Page).Alert("Selected records copied to Destination Group")
        End If

    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim dtgrp As New DataTable
        Dim dtgrps As New OracleDataAdapter
        Dim query As String = ""
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)

        If context("grp_id") <> "" Then
            query = " SELECT " &
                                              " g.grp_id " &
                                              " , g.grp_num  " &
                                              " , g.name  " &
                                  " FROM " &
                                            " groups g " &
                                            " JOIN health_centers hc ON (hc.grp_id = g.grp_id AND hc.athletic_billing_center_flag='Y') " &
                                  " WHERE " &
                                            "g.grp_id <> " & context("grp_id") &
                                            " AND g.school_flag='Y'"

            Try
                cmd = New OracleCommand(query, con)
                dtgrps.SelectCommand = cmd
                dtgrps.Fill(dtgrp)
                For Each dtRow As DataRow In dtgrp.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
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
                dtgrp.Dispose()
                dtgrps.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    Protected Sub rgNutritionist_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgNutritionist.ItemCommand
        Dim rgNutritionist As RadGrid = TryCast(sender, RadGrid)
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            If e.CommandName = "InitInsert" Then
                rgNutritionist.MasterTableView.InsertItemPageIndexAction = GridInsertItemPageIndexAction.ShowItemOnFirstPage
            End If
        End If
        Dim ADS_RES_ID, GRP_ID, DISPLAY_FLAG, PORT_SESSION_ID, NPI, TITLE, MIDDLE_INITIAL, FIRST_NAME, LAST_NAME, MAX_APPT_COUNT, CREDENTIAL_FLAG, CERTIFY_FLAG, MODE, MESSAGE As String
        ' If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
        If e.CommandName = "PerformInsert" Then
            ADS_RES_ID = ""
            MODE = "INSERT"
            If TryCast(edititem.FindControl("chkEditDisplayFlag"), CheckBox).Checked Then
                DISPLAY_FLAG = "Y"
            Else
                DISPLAY_FLAG = "N"
            End If
            If TryCast(edititem.FindControl("chkEditCredentialFlag"), CheckBox).Checked Then
                CREDENTIAL_FLAG = "Y"
            Else
                CREDENTIAL_FLAG = "N"
            End If

            If TryCast(edititem.FindControl("chkEditCertifyFlag"), CheckBox).Checked Then
                CERTIFY_FLAG = "Y"
            Else
                CERTIFY_FLAG = "N"
            End If


        ElseIf e.CommandName = "Update" Then
            ADS_RES_ID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADS_RES_ID").ToString
            MODE = "UPDATE"
            If TryCast(edititem.FindControl("chkEditDisplayFlag"), CheckBox).Checked Then
                DISPLAY_FLAG = "Y"
            Else
                DISPLAY_FLAG = "N"
            End If
            If TryCast(edititem.FindControl("chkEditCredentialFlag"), CheckBox).Checked Then
                CREDENTIAL_FLAG = "Y"
            Else
                CREDENTIAL_FLAG = "N"
            End If

            If TryCast(edititem.FindControl("chkEditCertifyFlag"), CheckBox).Checked Then
                CERTIFY_FLAG = "Y"
            Else
                CERTIFY_FLAG = "N"
            End If

        ElseIf e.CommandName = "Delete" Then
            ADS_RES_ID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADS_RES_ID").ToString
            MODE = "DELETE"
            TryCast(sender, RadGrid).EditIndexes.Clear()
        End If
        'End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            LAST_NAME = TryCast(edititem.FindControl("rtbLastName"), RadTextBox).Text
            FIRST_NAME = TryCast(edititem.FindControl("rtbFirstName"), RadTextBox).Text
            MAX_APPT_COUNT = TryCast(edititem.FindControl("rcbMaxApptCount"), RadComboBox).SelectedValue
            NPI = TryCast(edititem.FindControl("rtbNPI"), RadTextBox).Text
            TITLE = TryCast(edititem.FindControl("rtbTitle"), RadTextBox).Text
            MIDDLE_INITIAL = TryCast(edititem.FindControl("rtbMiddIn"), RadTextBox).Text
            Insert_Update_Nutritionist(ADS_RES_ID, DISPLAY_FLAG, NPI, TITLE, MIDDLE_INITIAL, FIRST_NAME, LAST_NAME, CREDENTIAL_FLAG, CERTIFY_FLAG, MAX_APPT_COUNT, MODE, MESSAGE)
        ElseIf e.CommandName = "Delete" Then
            LAST_NAME = ""
            FIRST_NAME = ""
            MAX_APPT_COUNT = ""
            NPI = ""
            TITLE = ""
            MIDDLE_INITIAL = ""
            DISPLAY_FLAG = ""
            CREDENTIAL_FLAG = ""
            CERTIFY_FLAG = ""
            Insert_Update_Nutritionist(ADS_RES_ID, DISPLAY_FLAG, NPI, TITLE, MIDDLE_INITIAL, FIRST_NAME, LAST_NAME, CREDENTIAL_FLAG, CERTIFY_FLAG, MAX_APPT_COUNT, MODE, MESSAGE)
        End If
        If e.CommandName = "Edit" Then
            Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
            If TypeOf e.Item Is GridDataItem Then
                Dim lbllastname As Label = TryCast(item.FindControl("lbllastname"), Label)
                Lname = lbllastname.Text
            End If
        End If
        If e.CommandName = "ShowFilter" Then
            rgNutritionist.AllowFilteringByColumn = True
            TryCast(rgNutritionist.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgNutritionist.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgNutritionist.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgNutritionist.AllowFilteringByColumn = False
            TryCast(rgNutritionist.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgNutritionist.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgNutritionist.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            rgNutritionist.Rebind()
            rgNutritionist.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgNutritionist_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgNutritionist.ItemDataBound
        Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgNutritionist As RadGrid = TryCast(sender, RadGrid)
        Dim cmdItem As GridCommandItem = DirectCast(rgNutritionist.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            item = TryCast(e.Item, GridDataItem)
            rgNutritionist = TryCast(sender, RadGrid)
            cmdItem = DirectCast(rgNutritionist.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.Item.IsInEditMode Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkNutriCmdItmTxt"), LinkButton)
                lnkinsBtn.Text = "Edit Nutritionist :" + Lname
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "none")
            Else
                TryCast(item("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete the {0} details?');", TryCast(item.FindControl("lblLastName"), Label).Text)
            End If
            Dim imgEdit As ImageButton = TryCast(item("EditCommandColumn").Controls(0), ImageButton)
            If imgEdit.CommandName = "Edit" And rgNutritionist.EditIndexes.Count > 0 Then
                imgEdit.OnClientClick = String.Format("return confirm('Do you want to close without save ?');")
            End If
            If imgEdit.CommandName = "Update" And rgNutritionist.EditIndexes.Count > 0 And rgNutritionist.MasterTableView.IsItemInserted Then
                rgNutritionist.MasterTableView.IsItemInserted = False
            End If
            If rgNutritionist.EditIndexes.Count > 0 Or rgNutritionist.MasterTableView.IsItemInserted Then
                Dim ImageButton As ImageButton = DirectCast(e.Item.FindControl("btnDelete"), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(item("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            If e.Item.OwnerTableView.IsItemInserted Then
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkNutriCmdItmTxt"), LinkButton)
                lnkinsBtn.Text = "Add Nutritionist"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "none")
                If imgEdit.CommandName = "Update" And rgNutritionist.EditIndexes.Count > 0 And rgNutritionist.MasterTableView.IsItemInserted Then
                    rgNutritionist.MasterTableView.IsItemInserted = False
                    If e.Item.IsInEditMode Then
                        DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                        Dim lnkinsBtnn As LinkButton = DirectCast(cmdItem.FindControl("lnkNutriCmdItmTxt"), LinkButton)
                        lnkinsBtnn.Text = "Edit Nutritionist :"
                        lnkinsBtnn.Style.Add("Cursor", "none")
                    End If
                End If
            End If
        End If
        If TypeOf e.Item Is GridDataItem Then
            Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgNutritionist.MasterTableView.IsItemInserted Then
                Dim rtbLastName As RadTextBox = TryCast(editItem("LAST_NAME").FindControl("rtbLastName"), RadTextBox)
                rtbLastName.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 10
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 11
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgNutritionist.MasterTableView.IsItemInserted Then
                Dim rtbLastName As RadTextBox = TryCast(editItem("LAST_NAME").FindControl("rtbLastName"), RadTextBox)
                rtbLastName.Focus()
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 10
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 11
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgNutritionist_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgNutritionist.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgNutritionist.AllowFilteringByColumn Then
                TryCast(rgNutritionist.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgNutritionist.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgNutritionist.AllowFilteringByColumn Then
                TryCast(rgNutritionist.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgNutritionist.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgNutritionist.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNutriClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Insert_Update_Nutritionist(ByVal ADS_RES_ID As String, ByVal DISPLAY_FLAG As String, ByVal NPI As String, ByVal Title As String, ByVal MIDDLE_INITIAL As String, ByVal FIRST_NAME As String, ByVal LAST_NAME As String, ByVal CREDENTIAL_FLAG As String, ByVal CERTIFY_FLAG As String, ByVal MAX_APPT_COUNT As String, ByVal MODE As String, ByVal MESSAGE As String)
        Try
            Dim ADSResID As New OracleParameter
            Dim ErrMsg As OracleParameter
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand("ADS_APPT_PKG.MNG_ADS_RESOURCES", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            ADSResID = New OracleParameter("P_ADS_RES_ID", OracleType.Number, 10)
            ADSResID.Direction = ParameterDirection.InputOutput
            If MODE = "UPDATE" Or MODE = "DELETE" Then
                ADSResID.Value = ADS_RES_ID
            Else
                ADSResID.Value = DBNull.Value
            End If
            cmd.Parameters.Add(ADSResID)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = hfGroupId.Value
            cmd.Parameters.Add("P_DISPLAY_FLAG", OracleType.VarChar, 1).Value = DISPLAY_FLAG
            cmd.Parameters.Add("P_CREDENTIAL_FLAG", OracleType.VarChar, 1).Value = CREDENTIAL_FLAG
            cmd.Parameters.Add("P_CERTIFY_FLAG", OracleType.VarChar, 1).Value = CERTIFY_FLAG
            cmd.Parameters.Add("P_NPI", OracleType.VarChar, 20).Value = NPI
            cmd.Parameters.Add("P_RESOURCE_TYPE", OracleType.VarChar, 2).Value = "N"
            cmd.Parameters.Add("P_TITLE", OracleType.VarChar, 10).Value = Title
            cmd.Parameters.Add("P_MIDDLE_INITIAL", OracleType.VarChar, 10).Value = MIDDLE_INITIAL
            cmd.Parameters.Add("P_FIRST_NAME", OracleType.VarChar, 40).Value = FIRST_NAME
            cmd.Parameters.Add("P_LAST_NAME", OracleType.VarChar, 40).Value = LAST_NAME
            cmd.Parameters.Add("P_MAX_APPT_COUNT", OracleType.Number, 38).Value = IIf(MAX_APPT_COUNT <> "", MAX_APPT_COUNT, DBNull.Value)
            cmd.Parameters.Add("P_SOURCE", OracleType.VarChar, 10).Value = "NUTRITION"
            cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = MODE
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                ramADSGrplist.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            Else
                ErrMsg.Value = ""
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in saving Nutritionist")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    ''----------- Activate/InActivate Students - Start ---------
    Protected Sub rcbActiveSport_SelectedIndexChanged(sender As Object, e As RadComboBoxSelectedIndexChangedEventArgs) Handles rcbActiveSport.SelectedIndexChanged
        If rcbActiveSport.SelectedValue <> "" Then
            hfSportID.Value = rcbActiveSport.SelectedValue
            sdsStudents.SelectParameters.Clear()
            sdsStudents.SelectParameters.Add("P_GRP_ID", hfGroupId.Value)
            sdsStudents.SelectParameters.Add("P_SPORT_ID", hfSportID.Value)
            rgActiveStudents.MasterTableView.FilterExpression = ""
            ClearFilter(rgActiveStudents)
            rgActiveStudents.DataSourceID = "sdsStudents"
            rgActiveStudents.Rebind()
        End If
    End Sub

    Private Sub rbActivate_Click(sender As Object, e As EventArgs) Handles rbActivate.Click
        Dim selectedPortUserIDs As String = ""
        Try
            For Each rgActStu As GridDataItem In rgActiveStudents.SelectedItems
                If selectedPortUserIDs = "" Then
                    selectedPortUserIDs = rgActStu.GetDataKeyValue("port_user_id").ToString
                Else
                    selectedPortUserIDs = selectedPortUserIDs + "," + rgActStu.GetDataKeyValue("port_user_id").ToString
                End If
            Next

            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand("UPDATE portal_users SET active_flag = 'Y' WHERE port_user_id IN (" & selectedPortUserIDs & ")", con)
            cmd.ExecuteNonQuery()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in Activate Students")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        rgActiveStudents.Rebind()
    End Sub

    Private Sub rbInactivate_Click(sender As Object, e As EventArgs) Handles rbInactivate.Click
        Dim selectedPortUserIDs As String = ""
        Try
            For Each rgIncActStu As GridDataItem In rgActiveStudents.SelectedItems
                If selectedPortUserIDs = "" Then
                    selectedPortUserIDs = rgIncActStu.GetDataKeyValue("port_user_id").ToString
                Else
                    selectedPortUserIDs = selectedPortUserIDs + "," + rgIncActStu.GetDataKeyValue("port_user_id").ToString
                End If
            Next

            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand("UPDATE portal_users SET active_flag = 'N' WHERE port_user_id IN (" & selectedPortUserIDs & ")", con)
            cmd.ExecuteNonQuery()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in InActivate Students")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        rgActiveStudents.Rebind()
    End Sub

    Private Sub rgActiveStudents_ItemCommand(sender As Object, e As GridCommandEventArgs) Handles rgActiveStudents.ItemCommand
        If e.CommandName = "Filter" Then
            rgActiveStudents.Rebind()
        End If
    End Sub
    ''----------- Activate/InActivate Students - End ---------
    '' Default Student Password Tab - Start

    Private Sub rbSave_Click(sender As Object, e As EventArgs) Handles rbSave.Click
        Try
            Dim ErrMsg As OracleParameter
            Dim query As String = ""
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            query = "BEGIN " &
                        " UPDATE groups SET default_student_password = :P_DEFAULT_STUDENT_PASSWORD WHERE grp_id = :P_GRP_ID ; " &
                        " :P_MESSAGE := 'SUCCESS' ; " &
                    " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                            " :P_MESSAGE := 'PROBLEM IN PROCEDURE UPD_DFLT_STU_PWD - ' || SQLERRM ; " &
                            " ROLLBACK ; " &
                    " END ;"
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = hfGroupId.Value
            cmd.Parameters.Add("P_DEFAULT_STUDENT_PASSWORD", OracleType.VarChar, 40).Value = rtbPassword.Text.ToLower()
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value <> "SUCCESS" Then
                ramADSGrplist.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            Else
                ramADSGrplist.Alert("Saved successfully")
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in saving default password")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Private Sub BindDefaultPassword()
        If hfGroupId.Value <> "" Then
            Try
                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                Dim query As String = " SELECT " &
                                            " default_student_password " &
                                      " FROM " &
                                            " groups " &
                                      " WHERE " &
                                            " grp_id = " & hfGroupId.Value
                cmd = New OracleCommand(query, con)
                rtbPassword.Text = cmd.ExecuteScalar().ToString()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in getting default password")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Private Sub rbCancel_Click(sender As Object, e As EventArgs) Handles rbCancel.Click
        BindDefaultPassword()
    End Sub

    Private Sub rbUpdStudent_Click(sender As Object, e As EventArgs) Handles rbUpdStudent.Click
        Try
            Dim ErrMsg As OracleParameter
            Dim query As String = ""
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            query = " DECLARE " &
                        " l_grp_id                    NUMBER ; " &
                        " l_default_student_password  VARCHAR2(40) ; " &
                    " BEGIN         " &
                        " SELECT default_student_password INTO l_default_student_password FROM groups WHERE grp_id = :P_GRP_ID ;  " &
                        " /* If Default Student Password not found */ " &
                        " IF l_default_student_password IS NULL THEN " &
                            " :P_MESSAGE := 'DFLT_STU_PWD_NOT_FOUND' ; " &
                            " RETURN ;     " &
                        " END IF ;                " &
                        " /*Fetch students*/ " &
                        " FOR rec IN ( " &
                            " SELECT " &
                                " puv.port_user_id " &
                            " FROM " &
                                " portal_users_view puv " &
                            " WHERE               " &
                                " puv.grp_id = :P_GRP_ID " &
                                " AND puv.sport_id = :P_SPORT_ID " &
                                " AND puv.active_flag = 'Y' " &
                                " AND puv.password_type = 'RANDOM' " &
                                " AND puv.sel_for_active = 'Y' " &
                        " ) " &
                        " LOOP " &
                            " UPDATE       " &
                                " portal_users " &
                            " SET " &
                                " password = portal_pkg.encrypt_pwd(l_default_student_password) " &
                                " , port_session_id = NULL" &
                                " , default_password_flag = 'Y' " &
                            " WHERE " &
                                " port_user_id = rec.port_user_id ; " &
                        " END LOOP ;         " &
                        " :P_MESSAGE := 'SUCCESS' ;     " &
                    " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                            " :P_MESSAGE := 'PROBLEM IN PROCEDURE RESET_DFLT_STU_PWD - ' || SQLERRM ; " &
                            " ROLLBACK ; " &
                    " END ; "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = hfGroupId.Value
            cmd.Parameters.Add("P_SPORT_ID", OracleType.Number, 10).Value = rcbSport.SelectedValue
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "DFLT_STU_PWD_NOT_FOUND" Then
                ramADSGrplist.Alert("No default student password found for this group")
            ElseIf ErrMsg.Value = "SUCCESS" Then
                ramADSGrplist.Alert("Students updated successfully")
            Else
                ramADSGrplist.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in updating student default password")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunDefaultStudentPasswordReport(ByVal grpID As String, ByVal sportID As String, ByVal reportFormat As String) As String
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        Dim paramList As String = ""
        Dim OutFileName As String = ""
        Dim P_For_Excel As String = "Y"

        If reportFormat = "PDF" Then
            P_For_Excel = "N"
        End If

        paramList = "+P_GRP_ID=" + grpID + "+P_SPORT_ID=" + sportID + "+P_FOR_EXCEL=" + P_For_Excel

        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"),
                                                   "BS", "DefaultStudentPassword", paramList, reportFormat)
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackstage.ShowBlobDirFile(hfReportName.Value)
    End Sub
    '' Default Student Password Tab - End

    Protected Sub ClearFilter(ByVal filtergrid As RadGrid)
        For Each FltrCoulmn As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf FltrCoulmn Is GridBoundColumn Then
                Dim Column As GridBoundColumn = TryCast(FltrCoulmn, GridBoundColumn)
                Column.CurrentFilterValue = String.Empty
            End If
            If TypeOf FltrCoulmn Is GridTemplateColumn Then
                Dim Column As GridTemplateColumn = TryCast(FltrCoulmn, GridTemplateColumn)
                Column.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetMissingTreatmentClass(ByVal docOrderTempId As String, ByVal destinationgrpid As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of MisingTreatmentList)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim daMisingTreatmentList As New OracleDataAdapter
        Dim dsMissingTreatmentList As New DataSet()
        Dim MisingTreatmentList As New System.Collections.Generic.List(Of MisingTreatmentList)
        Dim l_MisingTreatmentList As MisingTreatmentList



        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_MisingTreatmentList = New MisingTreatmentList
            l_MisingTreatmentList.ErrMsg = "Session Expired"
            MisingTreatmentList.Add(l_MisingTreatmentList)
            Return MisingTreatmentList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY treatment" & ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExplist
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
            con.Open()
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                                    " q.* " &
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                " SELECT  " &
                    "    trmt.trmt_mod_id                                                                                   " &
                    "    , trmt.grp_id                                                                                      " &
                    "    , trmt.treatment                                                                                   " &
                    "    , trmt.treatment_type                                                                              " &
                    "    , trmt.cpt_code                                                                                    " &
                    "    , trmt.modifier                                                                                    " &
                    "    , trmt.unit_cost                                                                                   " &
                    "    , trmt.billed_units                                                                                " &
                    "    , trmt.display_flag                                                                                " &
                    "    , trmt.billable_flag                                                                               " &
                    "    , trmt.allow_for_unbillable_inj_flag                                                               " &
                    "    , trmt.allow_for_preventative_flag                                                                 " &
                    "    , trmt.unit_based_billing                                                                          " &
                   " FROM                                                                                                   " &
                   "    doc_order_temp_details  dotd                                                                                   " &
                   "    , treatments            trmt                                                                       " &
                   " WHERE                                                                                                  " &
           "            dotd.trmt_mod_id = trmt.trmt_mod_id                                                                            " &
              "          And INSTR ( ',' || TRIM(:P_DOC_ORDER_TEMP_ID) || ',' , ',' || dotd.doc_order_temp_id|| ',' ) > 0   " &
               "         And NOT EXISTS ( SELECT 1  FROM treatments t WHERE t.grp_id = :P_DEST_GRP_ID AND UPPER(t.treatment) = UPPER(trmt.treatment) ) " &
               "    ORDER BY " &
               "trmt.display_flag desc , trmt.treatment asc" &
            " ) q WHERE 1=1 " & l_filterExpression.ToUpper &
            ")             WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number).Value = destinationgrpid
            cmd.Parameters.Add("P_DOC_ORDER_TEMP_ID", OracleType.VarChar, 4000).Value = docOrderTempId
            daMisingTreatmentList.SelectCommand = cmd
            daMisingTreatmentList.Fill(dsMissingTreatmentList)

            For Each drMissingTreatmentList As DataRow In dsMissingTreatmentList.Tables(0).Rows
                l_MisingTreatmentList = New MisingTreatmentList
                l_MisingTreatmentList.treatment = drMissingTreatmentList("treatment").ToString
                l_MisingTreatmentList.treatment_type = drMissingTreatmentList("treatment_type").ToString
                l_MisingTreatmentList.cpt_code = drMissingTreatmentList("cpt_code").ToString
                l_MisingTreatmentList.modifier = drMissingTreatmentList("modifier").ToString
                l_MisingTreatmentList.unit_cost = drMissingTreatmentList("unit_cost").ToString
                l_MisingTreatmentList.billed_units = drMissingTreatmentList("billed_units").ToString
                l_MisingTreatmentList.display_flag = drMissingTreatmentList("display_flag").ToString
                l_MisingTreatmentList.billable_flag = drMissingTreatmentList("billable_flag").ToString
                l_MisingTreatmentList.allow_for_unbillable_inj_flag = drMissingTreatmentList("allow_for_unbillable_inj_flag").ToString
                l_MisingTreatmentList.allow_for_preventative = drMissingTreatmentList("allow_for_preventative_flag").ToString
                l_MisingTreatmentList.unit_based_billing = drMissingTreatmentList("unit_based_billing").ToString
                l_MisingTreatmentList.RowCount = drMissingTreatmentList("rows_count").ToString

                l_MisingTreatmentList.ErrMsg = "SUCCESS"
                MisingTreatmentList.Add(l_MisingTreatmentList)
            Next
        Catch ex As Exception
            l_MisingTreatmentList = New MisingTreatmentList
            l_MisingTreatmentList.ErrMsg = ex.Message.ToString.Replace("""", "'")
            MisingTreatmentList.Add(l_MisingTreatmentList)
        Finally
            dsMissingTreatmentList.Clear()
            daMisingTreatmentList.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return MisingTreatmentList
    End Function

    Public Class MisingTreatmentList
        Private _treatment As String
        Private _treatment_type As String
        Private _cpt_code As String
        Private _modifier As String
        Private _unit_cost As String
        Private _billed_units As String
        Private _display As String
        Private _billable_flag As String
        Private _allow_for_unbillable_inj_flag As String
        Private _allow_for_preventative As String
        Private _unit_based_billing As String
        Private _ErrMsg As String
        Private _RowCount As String

        Public Property treatment As String
            Get
                Return Me._treatment
            End Get
            Set(ByVal value As String)
                If Me._treatment <> value Then
                    Me._treatment = value
                End If
            End Set
        End Property

        Public Property treatment_type As String
            Get
                Return Me._treatment_type
            End Get
            Set(ByVal value As String)
                If Me._treatment_type <> value Then
                    Me._treatment_type = value
                End If
            End Set
        End Property

        Public Property cpt_code As String
            Get
                Return Me._cpt_code
            End Get
            Set(ByVal value As String)
                If Me._cpt_code <> value Then
                    Me._cpt_code = value
                End If
            End Set
        End Property

        Public Property modifier As String
            Get
                Return Me._modifier
            End Get
            Set(ByVal value As String)
                If Me._modifier <> value Then
                    Me._modifier = value
                End If
            End Set
        End Property

        Public Property unit_cost As String
            Get
                Return Me._unit_cost
            End Get
            Set(ByVal value As String)
                If Me._unit_cost <> value Then
                    Me._unit_cost = value
                End If
            End Set
        End Property

        Public Property billed_units As String
            Get
                Return Me._billed_units
            End Get
            Set(ByVal value As String)
                If Me._billed_units <> value Then
                    Me._billed_units = value
                End If
            End Set
        End Property

        Public Property display_flag As String
            Get
                Return Me._display
            End Get
            Set(ByVal value As String)
                If Me._display <> value Then
                    Me._display = value
                End If
            End Set
        End Property
        Public Property billable_flag As String
            Get
                Return Me._billable_flag
            End Get
            Set(ByVal value As String)
                If Me._billable_flag <> value Then
                    Me._billable_flag = value
                End If
            End Set
        End Property
        Public Property allow_for_unbillable_inj_flag As String
            Get
                Return Me._allow_for_unbillable_inj_flag
            End Get
            Set(ByVal value As String)
                If Me._allow_for_unbillable_inj_flag <> value Then
                    Me._allow_for_unbillable_inj_flag = value
                End If
            End Set
        End Property
        Public Property allow_for_preventative As String
            Get
                Return Me._allow_for_preventative
            End Get
            Set(ByVal value As String)
                If Me._allow_for_preventative <> value Then
                    Me._allow_for_preventative = value
                End If
            End Set
        End Property
        Public Property unit_based_billing As String
            Get
                Return Me._unit_based_billing
            End Get
            Set(ByVal value As String)
                If Me._unit_based_billing <> value Then
                    Me._unit_based_billing = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _ErrMsg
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
    End Class



    Protected Sub rbHiddenExportExcel1_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbHiddenExportExcel1.Click
        ExportToExcel()
    End Sub
    Private Sub ExportToExcel()
        Dim tw As New System.IO.StringWriter()
        Dim hw As New System.Web.UI.HtmlTextWriter(tw)
        Dim dtExportToExcel As New DataTable
        Dim filterExpressionVal As String
        Dim style As String = "<style>.text {mso-number-format:\-; } </style>"

        Try
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()

            Dim query As String = " SELECT  " &
                    "     trmt.treatment                                            treatment                              " &
                    "    , trmt.treatment_type                                       treatment_type                         " &
                    "    , trmt.cpt_code                                             cpt_code                               " &
                    "    , trmt.modifier                                             modifier                               " &
                    "    , trmt.unit_cost                                            unit_cost                              " &
                    "    , trmt.billed_units                                         billed_units                           " &
                    "    , trmt.display_flag                                         display_flag                           " &
                    "    , trmt.billable_flag                                        billable_flag                          " &
                    "    , trmt.allow_for_unbillable_inj_flag                        allow_for_unbillable_inj_flag          " &
                    "    , trmt.allow_for_preventative_flag                          allow_for_preventative_flag            " &
                    "    , trmt.unit_based_billing                                   unit_based_billing                     " &
                   " FROM                                                                                                   " &
                   "    doc_order_temp_details  dotd                                                                        " &
                   "    , treatments            trmt                                                                        " &
                   " WHERE                                                                                                  " &
            "            dotd.trmt_mod_id = trmt.trmt_mod_id                                                                 " &
              "          And INSTR ( ',' || TRIM('" + hfdocOrderTempIdlist.Value + "') || ',' , ',' || dotd.doc_order_temp_id|| ',' ) > 0   " &
               "         And NOT EXISTS ( SELECT 1  FROM treatments t WHERE t.grp_id =" + hfdestinationgrpid.Value + " AND UPPER(t.treatment) = UPPER(trmt.treatment) ) " &
               "    ORDER BY " &
               "trmt.display_flag desc , trmt.treatment asc"

            cmd = New OracleCommand(query, con)
            dtExportToExcel.Load(cmd.ExecuteReader, LoadOption.OverwriteChanges)
            cmd.ExecuteNonQuery()

            Dim dgExcelGrid As New DataGrid()
            dgExcelGrid.DataSource = dtExportToExcel
            dtExportToExcel.Columns("treatment").ColumnName = "Treatment"
            dtExportToExcel.Columns("treatment_type").ColumnName = "Treatment Type"
            dtExportToExcel.Columns("cpt_code").ColumnName = "CPT Code	"
            dtExportToExcel.Columns("modifier").ColumnName = "Modifier"
            dtExportToExcel.Columns("unit_cost").ColumnName = "Unit Cost"
            dtExportToExcel.Columns("billed_units").ColumnName = "Unit Multiplier"
            dtExportToExcel.Columns("display_flag").ColumnName = "Display?"
            dtExportToExcel.Columns("billable_flag").ColumnName = "Billable?"
            dtExportToExcel.Columns("allow_for_unbillable_inj_flag").ColumnName = "Allow For Unbillable Injuries?"
            dtExportToExcel.Columns("allow_for_preventative_flag").ColumnName = "Allow For Preventative?"
            dtExportToExcel.Columns("unit_based_billing").ColumnName = "Unit Based?"
            dgExcelGrid.HeaderStyle.Font.Bold = True
            dgExcelGrid.Font.Size = 10
            dgExcelGrid.HeaderStyle.HorizontalAlign = HorizontalAlign.Center
            dgExcelGrid.DataBind()
            dgExcelGrid.RenderControl(hw)
            Response.AddHeader("content-disposition", "attachment; filename=Missing_Treatment_List.xls")
            Response.ContentType = "application/excel"
            Me.EnableViewState = False
            Response.Write(style.ToString)
            Response.Write(tw.ToString())
            Response.End()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            dtExportToExcel.Clear()
            cmd.Dispose()
            con.Close()
        End Try
    End Sub



End Class
