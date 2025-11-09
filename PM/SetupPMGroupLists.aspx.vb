'================================================================================================================================
' Purpose : To Setup PM GroupLists.

' Who             When           What
''--------        -------        -------
''Yogesh         06-Mar-15        Intial

'' Yogesh       26-Aug-15        Fixed the row select issue

'' Yogesh       27-Aug-15        Modified the Zip column in health center tab by allow the user to enter only 9 digits.

'' Yogesh       28-Aug-15        Fixed the alignment issue in Zip column Health center tab.

'' Yogesh       31-Aug-15        Fixed the issues told by Miranda in e-mail.

'' Yogesh       01-Sep-15        Fixed the Download tab issue and also added one column in Download tab (FILE_ERROR_EXIST_FLAG)

'' Yogesh       10-Sep-15        Provide filters for single grids.

'' Yogesh       14-Sep-15        Fixed the dropdown tab and enter key issue.

'' Yogesh       17-Sep-15        Added carrier website tab and inside the provider tab added two grids for pre-auth changes.

'' Yogesh       24-Sep-15        Added delete image for edititemtemplate in Raddataform

'' Yogesh       02-Oct-15        Changed all the controls on load on demand in tab click and fix the performance issue.
''
'' Yogesh       02-Oct-15        PROC Code grid revert into PMModel
''
'' Yogesh       10-Oct-15        PROC Code grid Changed into PMGroupKioskModel
''
'' Jeyashree    09-Oct-15        Added Page_Unload Event  
'' 
'' Yogesh       2-Nov-15         Fixed the filter lower case and upper case issue.

'' Yogesh       16-Nov-15        Fixed the overall issues.

'' Yogesh       24-Nov-15        Replace state to addr_state

'' Yogesh       30-Nov-15        Replace primary_identifier to emcid & Added the address columns in providers tab and carrier websites tab.
''
'' Jaiyanthi    25-Feb-16       In Health Center  Tab, in rgHealthCenter added new columns-(hc_npi, payto_name, payto_npi and hc_tin),added a new Grid rgEDIAdd.

'' Yogesh        04-May-16      In Providers tab, Softcare Carrier Network grid implemented Multi select option for selecting the carriers.
''                              And also visible false the  rgAMDBillingProfile gid & rgCarProvNwAMD grid.

'' Yogesh       25-May-16       Added ADS_ELIG_DEF_PROV_FLAG in Providers tab in Providers grid.

'' Yogesh       23-June-16      Visible on the AMD Billing Profile screen.  

'' Yogesh       24-June-16      Changed the caption 'Add AMD Billing Profile' to 'Add Provider Billing Facility' and also visible false the Synchronize button in Health Center tab.
''
'' Yogesh       29-June-16      Added three columns 'NDC', 'DRUG_UNITS', 'DRUG_UNIT_MEASURE' in Dx and CPT tab in CPT grid.
''
'' Karthik      26-Aug-16       Changed sort order in edsProviders to show active Providers first as per request from Neufeld.
''
'' Karthik      29-Aug-16       Implemented show all option in rgProviders grid to restrict non-active providers as default.
''
'' Jaiyanthi    28-Sep-16       In Dx and CPT tab in CPT grid for drug_units allowed decimal digits.
''
'' Nandhinidevi 04-Nov-16       Added a Carrier Secondary Id Child Grid For Health Center.
''
''Priyanka C.S. 14-Jul-17       In DXandCPT Tab Show Atheltic centers in Destination Center Drop Down.
''
''Mohanapriya   28-Sep-17       Added new column in Counseling tab and also hide counseling note template for health center.
''                              And also copy the forms for the health center and duplicate check for copy in the counseling and health center forms and note templates.
''
''Priyanka C.S. 16-Nov-17      Fixed the issuse in rcbTimeSlotMin
''
''Priyanka C.S. 08-Jan-18      Fixed the issuse in rbSOAPCopy_Click
''
''Meenakshi     21-Jun-18      Added new column(Provider Name Type) in provider tab in rgSoftcare
''
''Sangeetha M   26-JUL-2018    Provider tab - In rgSoftcare Added new column(Last Name, First Name) and also added "OTHER" in rcbRendNameType.
''
''K.Jusmitha    29-Aug-2018    DX and CPT tab - Added paging for rgDXCodes, rgCPTCodes.
''
''Sangeetha M   05-Dec-2018    Fixed Payer Combobox issue in Provider Tab --> Softcare Carrier ID .
''       
''Rajaganapathy P 09-Apr-2019  Added New Column in Providers Tab -->Pre Auth Attestation Prov?.
''
''Muralidharan N  28-May-2019  Added New Grid(rgCarrierReplace) in Health Center Tab.
''
''Muralidharan N  12-Jun-2019  Fixed binding issue for Charge Amount Column in rgCPTCodes.
''
''Muralidharan N 24-Jun-2019  Added four Columns(Mod1,Mod2,Mod3,Mod4)in rgCPTCodes in DX and CPT Tab.
''
''Uma Maheswari K   21-Nov-2019  Secondary GroupID Column Changed to Optional  in Health Center Tab(rgcarrierName Grid).
''
''Miranda,Mohana    07-Apr-2020  Changed to Char datatype for the output oracle parameter for cloud migration
''
'' Yohapriya S      21-Oct-2020   Added New Column (CLIA NUMBER) In Health Center tab On rgHealthCenter grid and 
''                                NUTRITION_DX_FLAG, PRINTER_ATTACHED_FLAG, ACADEMIC_FLAG  as insert And update parameter for rgDXCodes And rgKiosk grid.
'' Abishek S        16-Feb-2021   Added three columns(IsPregnant,IsHipanic,Race) for NCAA Covid Testing
''
'' Balabhuvana B    24-Feb-2021   Added a Constraint Unknown in Pregnant? and Hispanic? columns.
''
'' Nandini R        22-Sep-2021   Changed the rgHealthCenter second column title from AMD Fac Code to HC Code.
''
'' Nivetha P        24-Mar-2022   Removed rtbZip_OnBlur for rtbZip and Implemented CustomValidator,RegularExpressionValidator
''                                for rtbZip and rtbPhone.
''
'' Nivetha P        20-Apr-2022   Removed rntbZip_OnBlur() and Implemented CustomValidator for rntbZip.
''
'' Miranda          03-JAN-2022   Added Extra Descriptor column in rgCPTCodes.
''
'' Prema Latha S    28-MAR-2023   Changed the query of sdsbatches.
''
'' Prema Latha S    13-MAR-2024   Added display sequence column in edsProviders.
''================================================================================================================================
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports Telerik.Web.UI
Imports System.Drawing
Imports System.Web.Services
Imports System.Web.Configuration
Partial Class PM_SetupPMGroupLists
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim sdr As OracleDataReader
    Dim msg As OracleParameter
    Dim pmresid As String = ""
    Dim hcid As String = ""
    Dim pmprofacid As String = ""
    Dim drfusrid As String = ""
    Dim kioallip As String = ""
    Dim pmdxcodeid As String = ""
    Dim pmhcprocid As String = ""
    Dim Appttypeid As String = ""
    Dim Apptreasonid As String = ""
    Dim ImmunListid As String = ""
    Dim HPILocid As String = ""
    Dim HPIQuaid As String = ""
    Dim HPISevid As String = ""
    Dim HPIDurid As String = ""
    Dim HPITimid As String = ""
    Dim HPIModfid As String = ""
    Dim HPIAssid As String = ""
    Dim surglistid As String = ""
    Dim surgtypeid As String = ""
    Dim sysconid As String = ""
    Dim famhissecid As String = ""
    Dim famhiscondid As String = ""
    Dim perhisrecid As String = ""
    Dim perhiscondid As String = ""
    Dim Urlid As String = ""
    Dim nwid As String = ""
    Dim nwidSoft As String = ""
    Dim SoftUrlid As String = ""
    Dim SoftCareKey As String
    Dim CarrNameKey As String
    Dim CarrierReplace As String
    Dim EdiAddKey As String
    Dim ucUserAccess, ucPortalUsers As UserControl
    Dim cbShowAllIsChecked As Boolean = False



    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        edsHealthCenter.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupModel")
        edsEDIAdd.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupModel")
        edsSuperbillFiles.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupModel")
        edsProviders.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupModel")
        edsAMDBillingProfile.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupModel")
        edsSoftcareCarrier.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupModel")
        ''   edsCarProvNwAMD.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupModel")
        edsCarProvNwSoft.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupModel")

        edsStudents.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupDownloadModel")
        edseRx.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupDownloadModel")
        edseRxUsers.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupDownloadModel")
        edseLab.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupDownloadModel")

        edsKiosk.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupKioskModel")
        edsDXCodes.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupKioskModel")
        edsCPTCodes.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupKioskModel")
        edsAppTypes.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupKioskModel")
        edsApptReasons.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupKioskModel")
        edsImmunization.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupKioskModel")
        edsHPILocations.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupKioskModel")
        edsHPIQualities.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupKioskModel")
        edsHPISeverities.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupKioskModel")
        edsHPIDurations.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupKioskModel")
        edsHPITimings.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupKioskModel")
        edsHPIModiFac.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupKioskModel")
        edsAssSigns.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupKioskModel")
        edsHPISevPainScales.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupKioskModel")
        edsSurgeryList.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupKioskModel")
        edsSurgTypes.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupKioskModel")

        edsROSConditions.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupExaminationModel")
        edsFamHistory.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupExaminationModel")
        edsFamHisCond.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupExaminationModel")
        edsPerHistSec.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupExaminationModel")
        edsPersHisCond.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupExaminationModel")
        edsCarrierOnlineUrl.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupExaminationModel")
        edsSoftCarOnlineUrl.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupExaminationModel")
        edsCarrierHcIDs.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupModel")

        sdsVwProvider.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsProviderTitles.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsDefHc.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsHealthCenters.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsBatches.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsPortalUser.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsDxandCPT.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsDxandCPTDesCen.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsCounseling.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsCounselForms.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdscounselNoteTemp.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsDesConCen.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsAppointments.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsAPPtDescCen.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsExamination.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsAreas.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsROS.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsGrpEmrTemp.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsResEmrTenp.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsCarrierReplace.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        rwBatchErrors.VisibleOnPageLoad = False
        hfRowSelect.Value = ""
        hfSaveChanges.Value = ""

        If hfGroupId.Value <> "" Then
            rtbOffKey.Enabled = True
            ibUpdate.Enabled = True
            rpbGroups.Items(0).Text = String.Format("Group {0}", If(rtbName.Text <> "", " - " & rtbName.Text, ""))
        Else
            rtbOffKey.Enabled = False
            ibUpdate.Enabled = False
            lblDesConCen.Text = "Destination Counseling/Health Center"


        End If


        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "ImmunizationSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "ImmunizationOnClientDropDownClosed"

        TryCast(ucGroupForGrid1.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim rcbPMGrp As RadComboBox = TryCast(ucGroupForGrid1.FindControl("rcbGroup"), RadComboBox)
        rcbPMGrp.OnClientSelectedIndexChanged = "GrpNumSelectedIndexChanged"

        TryCast(ucHPIGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim HIPrcbGrp As RadComboBox = TryCast(ucHPIGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        HIPrcbGrp.OnClientSelectedIndexChanged = "HPISelectedIndexChanged"
        HIPrcbGrp.OnClientDropDownClosed = "HPIOnClientDropDownClosed"

        TryCast(UcSurgeryListGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim SurgrcbGrp As RadComboBox = TryCast(UcSurgeryListGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        SurgrcbGrp.OnClientSelectedIndexChanged = "SurgerySelectedIndexChanged"
        SurgrcbGrp.OnClientDropDownClosed = "SurgeryOnClientDropDownClosed"

        TryCast(UcExaminationGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim ExamrcbGrp As RadComboBox = TryCast(UcExaminationGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        ExamrcbGrp.OnClientSelectedIndexChanged = "ExaminationSelectedIndexChanged"
        ExamrcbGrp.OnClientDropDownClosed = "ExaminationOnClientDropDownClosed"

        TryCast(UcROSGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim ROSrcbGrp As RadComboBox = TryCast(UcROSGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        ROSrcbGrp.OnClientSelectedIndexChanged = "ROSSelectedIndexChanged"
        ROSrcbGrp.OnClientDropDownClosed = "ROSOnClientDropDownClosed"

        TryCast(UcFamHistoryGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim FamHistoryrcbGrp As RadComboBox = TryCast(UcFamHistoryGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        FamHistoryrcbGrp.OnClientSelectedIndexChanged = "FamHistorySelectedIndexChanged"
        FamHistoryrcbGrp.OnClientDropDownClosed = "FamHistoryOnClientDropDownClosed"

        TryCast(UcPerHistGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim PersHistoryrcbGrp As RadComboBox = TryCast(UcPerHistGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        PersHistoryrcbGrp.OnClientSelectedIndexChanged = "PerHistorySelectedIndexChanged"
        PersHistoryrcbGrp.OnClientDropDownClosed = "PerHistoryOnClientDropDownClosed"

        TryCast(UcSOAPGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim SOAPrcbGrp As RadComboBox = TryCast(UcSOAPGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        SOAPrcbGrp.OnClientSelectedIndexChanged = "SOAPSelectedIndexChanged"
        SOAPrcbGrp.OnClientDropDownClosed = "SOAPOnClientDropDownClosed"

        Dim rcbGrp As RadComboBox = TryCast(ucGroupForGrid1.FindControl("rcbGroup"), RadComboBox)
        AddHandler rcbGrp.SelectedIndexChanged, AddressOf rcbAddGroup_SelectedIndexChanged
        rcbGrp.AutoPostBack = True
        rcbPMGrp.AutoPostBack = True

        TryCast(ucDestinationGrp.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim rcbDestGroup As RadComboBox = TryCast(ucDestinationGrp.FindControl("rcbGroup"), RadComboBox)
        AddHandler rcbDestGroup.SelectedIndexChanged, AddressOf rcbDestGroup_SelectedIndexChanged
        rcbDestGroup.OnClientSelectedIndexChanged = "rcbDestGroupSelectedIndexChanged"
        rcbDestGroup.Width = Unit.Pixel(100)
        rcbDestGroup.AutoPostBack = True

        If rcbDestGroup.SelectedValue = "" Then
            rtbDestName.Text = ""
            hfgrp.Value = ""
            rcbDesConCen.ClearSelection()
            rcbDesConCen.Items.Clear()
        End If

        Server.ScriptTimeout = 1000

        If rtsSetupPMGroupLists.SelectedIndex = 4 Then
            ucPortalUsers = DirectCast(Page.LoadControl("~/Tools/ucPortalUsers.ascx"), Web.UI.UserControl)
            If hfGroupId.Value <> "" Then
                TryCast(ucPortalUsers.FindControl("hfGrpId"), HiddenField).Value = hfGroupId.Value
                TryCast(ucPortalUsers.FindControl("hfApplicationName"), HiddenField).Value = hfAppName.Value
                TryCast(ucPortalUsers.FindControl("hfBrowserHt"), HiddenField).Value = hfBrowHt.Value
                divPortalUsers.Controls.Add(ucPortalUsers)
                divUserAccess.Controls.Clear()
            Else
                TryCast(ucPortalUsers.FindControl("hfGrpId"), HiddenField).Value = 0
                TryCast(ucPortalUsers.FindControl("hfApplicationName"), HiddenField).Value = "PM"
                TryCast(ucPortalUsers.FindControl("hfBrowserHt"), HiddenField).Value = hfBrowHt.Value
                divPortalUsers.Controls.Add(ucPortalUsers)
                divUserAccess.Controls.Clear()
            End If
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 3 Then
            ucUserAccess = DirectCast(Page.LoadControl("~/Tools/ucUserAccess.ascx"), Web.UI.UserControl)
            If hfGroupId.Value <> "" Then
                TryCast(ucUserAccess.FindControl("hfGrpId"), HiddenField).Value = hfGroupId.Value
                TryCast(ucUserAccess.FindControl("hfApplicationName"), HiddenField).Value = hfAppName.Value
                TryCast(ucUserAccess.FindControl("hfBrowserHt"), HiddenField).Value = hfBrowHt.Value
                divUserAccess.Controls.Add(ucUserAccess)
                divPortalUsers.Controls.Clear()
            Else
                TryCast(ucUserAccess.FindControl("hfGrpId"), HiddenField).Value = 0
                TryCast(ucUserAccess.FindControl("hfApplicationName"), HiddenField).Value = "PM"
                TryCast(ucUserAccess.FindControl("hfBrowserHt"), HiddenField).Value = hfBrowHt.Value
                divUserAccess.Controls.Add(ucUserAccess)
                divPortalUsers.Controls.Clear()
            End If
        End If

        If Not Page.IsPostBack Then
            rtsSetupPMGroupLists_TabClick(rtsSetupPMGroupLists, New Telerik.Web.UI.RadTabStripEventArgs(rtsSetupPMGroupLists.SelectedTab))
        Else
            Dim cmdItem As GridCommandItem = DirectCast(rgProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            cbShowAllIsChecked = DirectCast(cmdItem.FindControl("cbShowAll"), CheckBox).Checked
        End If

        rwSoftCarNW.VisibleOnPageLoad = False
    End Sub

    Protected Sub rcbAddGroup_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        Dim rcbGroup As RadComboBox = TryCast(sender, RadComboBox)
        If sender.SelectedValue <> "" Then
            rdfeRx.IsItemInserted = False
            rdfeLab.IsItemInserted = False
            btnGrpSelect_Click(btnGrpSelect, New System.EventArgs)
            rtsSetupPMGroupLists_TabClick(rtsSetupPMGroupLists, New Telerik.Web.UI.RadTabStripEventArgs(rtsSetupPMGroupLists.SelectedTab))
            rcbGroup.Focus()
        End If
    End Sub

    Protected Sub rtsSetupPMGroupLists_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsSetupPMGroupLists.TabClick

        If rtsSetupPMGroupLists.SelectedIndex = 0 Then
            rgHealthCenter.DataSourceID = "edsHealthCenter"
            rgHealthCenter.Rebind()
            rgEDIAdd.Rebind()
            rgCarrierReplace.DataSourceID = "sdsCarrierReplace"
            rgCarrierReplace.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 1 Then
            rgProviders.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 2 Then
            rgBatches.DataSourceID = "sdsBatches"
            rgStudents.DataSourceID = "edsStudents"
            rgBatches.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 3 Then
            If hfGroupId.Value <> "" Then
                TryCast(ucUserAccess.FindControl("hfGrpId"), HiddenField).Value = hfGroupId.Value
                TryCast(ucUserAccess.FindControl("hfApplicationName"), HiddenField).Value = hfAppName.Value
                TryCast(ucUserAccess.FindControl("hfBrowserHt"), HiddenField).Value = hfBrowHt.Value
                TryCast(ucUserAccess.FindControl("rgUserAccess"), RadGrid).Rebind()
            Else
                TryCast(ucUserAccess.FindControl("hfGrpId"), HiddenField).Value = 0
                TryCast(ucUserAccess.FindControl("hfApplicationName"), HiddenField).Value = "PM"
                TryCast(ucUserAccess.FindControl("hfBrowserHt"), HiddenField).Value = hfBrowHt.Value
                TryCast(ucUserAccess.FindControl("rgUserAccess"), RadGrid).Rebind()
            End If
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 4 Then
            If hfGroupId.Value <> "" Then
                TryCast(ucPortalUsers.FindControl("hfGrpId"), HiddenField).Value = hfGroupId.Value
                TryCast(ucPortalUsers.FindControl("hfApplicationName"), HiddenField).Value = hfAppName.Value
                TryCast(ucPortalUsers.FindControl("hfBrowserHt"), HiddenField).Value = hfBrowHt.Value
                TryCast(ucPortalUsers.FindControl("rgPortalUsers"), RadGrid).Rebind()
            Else
                TryCast(ucPortalUsers.FindControl("hfGrpId"), HiddenField).Value = 0
                TryCast(ucPortalUsers.FindControl("hfApplicationName"), HiddenField).Value = "PM"
                TryCast(ucPortalUsers.FindControl("hfBrowserHt"), HiddenField).Value = hfBrowHt.Value
                TryCast(ucPortalUsers.FindControl("rgPortalUsers"), RadGrid).Rebind()
            End If
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 5 Then
            rdfeRx.DataSourceID = "edseRx"
            rgeRxUsers.DataSourceID = "edseRxUsers"
            rdfeRx.Rebind()
            rgeRxUsers.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 6 Then
            rdfeLab.DataSourceID = "edseLab"
            rdfeLab.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 7 Then
            rgKiosk.DataSourceID = "edsKiosk"
            rgKiosk.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 8 Then
            rgDXandCPT.DataSourceID = "sdsDxandCPT"
            rgDXCodes.DataSourceID = "edsDXCodes"
            rgCPTCodes.DataSourceID = "edsCPTCodes"
            rgDXandCPT.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 9 Then
            rgCounseling.DataSourceID = "sdsCounseling"
            rgCounselForms.DataSourceID = "sdsCounselForms"
            rgcounselNoteTemp.DataSourceID = "sdscounselNoteTemp"
            rgCounseling.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 10 Then
            rgAppointments.DataSourceID = "sdsAppointments"
            rgAppTypes.DataSourceID = "edsAppTypes"
            rgApptReasons.DataSourceID = "edsApptReasons"
            rgAppointments.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 11 Then
            rgImmunization.DataSourceID = "edsImmunization"
            rgImmunization.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 12 Then
            rgHPILocations.DataSourceID = "edsHPILocations"
            rgHPIQualities.DataSourceID = "edsHPIQualities"
            rgHPISeverities.DataSourceID = "edsHPISeverities"
            rgHPIDurations.DataSourceID = "edsHPIDurations"
            rgHPITimings.DataSourceID = "edsHPITimings"
            rgHPIModiFac.DataSourceID = "edsHPIModiFac"
            rgHPIAssSigns.DataSourceID = "edsAssSigns"
            rgHPIPainScales.DataSourceID = "edsHPISevPainScales"
            rgHPILocations.Rebind()
            rgHPIQualities.Rebind()
            rgHPISeverities.Rebind()
            rgHPIDurations.Rebind()
            rgHPITimings.Rebind()
            rgHPIModiFac.Rebind()
            rgHPIAssSigns.Rebind()
            rgHPIPainScales.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 13 Then
            rgSurgeryList.DataSourceID = "edsSurgeryList"
            rgSurgTypes.DataSourceID = "edsSurgTypes"
            rgSurgeryList.Rebind()
            rgSurgTypes.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 14 Then
            rgExamination.DataSourceID = "sdsExamination"
            rgExamAreas.DataSourceID = "sdsAreas"
            rgExamination.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 15 Then
            rgROS.DataSourceID = "sdsROS"
            rgROSCond.DataSourceID = "edsROSConditions"
            rgROS.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 16 Then
            rgFamHis.DataSourceID = "edsFamHistory"
            rgFamHisCond.DataSourceID = "edsFamHisCond"
            rgFamHis.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 17 Then
            rgPersHistory.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 18 Then
            rgGrpEmrTemp.DataSourceID = "sdsGrpEmrTemp"
            rgResEmrTenp.DataSourceID = "sdsResEmrTenp"
            rgGrpEmrTemp.Rebind()
            rgResEmrTenp.Rebind()
        ElseIf rtsSetupPMGroupLists.SelectedIndex = 19 Then
            rgCarrierOnlineUrl.DataSourceID = "edsCarrierOnlineUrl"
            rgSoftCarOnlineUrl.DataSourceID = "edsSoftCarOnlineUrl"
            rgCarrierOnlineUrl.Rebind()
            rgSoftCarOnlineUrl.Rebind()
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgHealthCenter.MasterTableView.GetColumn("HC_NAME").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("HC_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("AMD_FACILITY_CODE").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("AMD_FACILITY_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("CITY").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("STATE").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("ZIP").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgHealthCenter.MasterTableView.GetColumn("PHONE").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("FAX").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("FAX").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("EMAIL").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("EMAIL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("TIMESLOT_MINUTES").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("TIMESLOT_MINUTES").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgHealthCenter.MasterTableView.GetColumn("SUPERBILL_FILES.FORMAT_NAME").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("SUPERBILL_FILES.FORMAT_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("VW_PROVIDER.PROVIDER_NAME").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("VW_PROVIDER.PROVIDER_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("COUNSELING_CENTER_FLAG").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("COUNSELING_CENTER_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("ONLINE_APPTS_APPROVAL_REQ_FLAG").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("ONLINE_APPTS_APPROVAL_REQ_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("ALLOW_ONLINE_APPTS_FLAG").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("ALLOW_ONLINE_APPTS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("ATHLETIC_BILLING_CENTER_FLAG").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("ATHLETIC_BILLING_CENTER_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("HC_NPI").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("HC_NPI").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("PAYTO_NAME").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("PAYTO_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("PAYTO_NPI").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("PAYTO_NPI").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("HC_TIN").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("HC_TIN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHealthCenter.MasterTableView.GetColumn("CLIA_NUMBER").CurrentFilterValue = "" Then
            rgHealthCenter.MasterTableView.GetColumn("CLIA_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgProviders.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgProviders.MasterTableView.GetColumn("MIDDLE_INITIAL").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("MIDDLE_INITIAL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("TITLE").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("TITLE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("NPI").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("NPI").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("DEA").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("DEA").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("DEA_EXPIRATION_DATE").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("DEA_EXPIRATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgProviders.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("CITY").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("STATE").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("ZIP").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("PHONE").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("FAX").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("FAX").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("EMAIL").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("EMAIL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("OVERBOOKING_COUNT").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("OVERBOOKING_COUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgProviders.MasterTableView.GetColumn("HEALTH_CENTERS2.HC_NAME").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("HEALTH_CENTERS2.HC_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("SPECIALTY").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("SPECIALTY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("COMMENTS").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("COMMENTS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("COUNSELING_PROVIDER_FLAG").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("COUNSELING_PROVIDER_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("LAB_ORDERING_FLAG").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("LAB_ORDERING_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("ALLOW_ONLINE_APPTS_FLAG").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("ALLOW_ONLINE_APPTS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviders.MasterTableView.GetColumn("PRE_AUTH_ATT_PROV_FLAG").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("PRE_AUTH_ATT_PROV_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgProviders.MasterTableView.GetColumn("DISPLAY_SEQUENCE").CurrentFilterValue = "" Then
            rgProviders.MasterTableView.GetColumn("DISPLAY_SEQUENCE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgAMDBillingProfile.MasterTableView.GetColumn("HC_NAME").CurrentFilterValue = "" Then
            rgAMDBillingProfile.MasterTableView.GetColumn("HC_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAMDBillingProfile.MasterTableView.GetColumn("AMD_FACILITY_ID").CurrentFilterValue = "" Then
            rgAMDBillingProfile.MasterTableView.GetColumn("AMD_FACILITY_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSoftcare.MasterTableView.GetColumn("PM_INS_CAR_ID").CurrentFilterValue = "" Then
            rgSoftcare.MasterTableView.GetColumn("PM_INS_CAR_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSoftcare.MasterTableView.GetColumn("CARRIER_ID").CurrentFilterValue = "" Then
            rgSoftcare.MasterTableView.GetColumn("CARRIER_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        'Commented by Sangeetha M on 26-JUL-2018

        'If rgSoftcare.MasterTableView.GetColumn("REND_NAME_TYPE").CurrentFilterValue = "" Then
        '    rgSoftcare.MasterTableView.GetColumn("REND_NAME_TYPE").CurrentFilterValue = Telerik.Web.UI.GridKnownFunction.StartsWith
        'End If

        'Added by Sangeetha M on 26-Jul-2018 - Begin

        If rgSoftcare.MasterTableView.GetColumn("REND_NAME_LAST").CurrentFilterValue = "" Then
            rgSoftcare.MasterTableView.GetColumn("REND_NAME_LAST").CurrentFilterValue = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSoftcare.MasterTableView.GetColumn("REND_NAME_FIRST").CurrentFilterValue = "" Then
            rgSoftcare.MasterTableView.GetColumn("REND_NAME_FIRST").CurrentFilterValue = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        'Added by Sangeetha M on 26-Jul-2018 - End

        If rgSoftcare.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERS.ADDRESS_1").CurrentFilterValue = "" Then
            rgSoftcare.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERS.ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSoftcare.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERS.ADDRESS_2").CurrentFilterValue = "" Then
            rgSoftcare.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERS.ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSoftcare.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERS.EMCID").CurrentFilterValue = "" Then
            rgSoftcare.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERS.EMCID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarProvNwAMD.MasterTableView.GetColumn("CARPROVAMD").CurrentFilterValue = "" Then
            rgCarProvNwAMD.MasterTableView.GetColumn("CARPROVAMD").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarProvNwAMD.MasterTableView.GetColumn("STATUS").CurrentFilterValue = "" Then
            rgCarProvNwAMD.MasterTableView.GetColumn("STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarProvNwAMD.MasterTableView.GetColumn("INSURANCE_CARRIERS.ADDRESS_1").CurrentFilterValue = "" Then
            rgCarProvNwAMD.MasterTableView.GetColumn("INSURANCE_CARRIERS.ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarProvNwAMD.MasterTableView.GetColumn("INSURANCE_CARRIERS.ADDRESS_2").CurrentFilterValue = "" Then
            rgCarProvNwAMD.MasterTableView.GetColumn("INSURANCE_CARRIERS.ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarProvNwAMD.MasterTableView.GetColumn("INSURANCE_CARRIERS.AMD_CAR_CODE").CurrentFilterValue = "" Then
            rgCarProvNwAMD.MasterTableView.GetColumn("INSURANCE_CARRIERS.AMD_CAR_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarProvNwAMD.MasterTableView.GetColumn("INSURANCE_CARRIERS.AMD_CAR_ID").CurrentFilterValue = "" Then
            rgCarProvNwAMD.MasterTableView.GetColumn("INSURANCE_CARRIERS.AMD_CAR_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSoftProNw.MasterTableView.GetColumn("SOFTNW").CurrentFilterValue = "" Then
            rgSoftProNw.MasterTableView.GetColumn("SOFTNW").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSoftProNw.MasterTableView.GetColumn("STATUSSOFT").CurrentFilterValue = "" Then
            rgSoftProNw.MasterTableView.GetColumn("STATUSSOFT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSoftProNw.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERSNW.ADDRESS_1").CurrentFilterValue = "" Then
            rgSoftProNw.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERSNW.ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSoftProNw.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERSNW.ADDRESS_2").CurrentFilterValue = "" Then
            rgSoftProNw.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERSNW.ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSoftProNw.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERSNW.EMCID").CurrentFilterValue = "" Then
            rgSoftProNw.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERSNW.EMCID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatches.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgBatches.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgBatches.MasterTableView.GetColumn("STATUS").CurrentFilterValue = "" Then
            rgBatches.MasterTableView.GetColumn("STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatches.MasterTableView.GetColumn("ERROR_EXISTS_FLAG").CurrentFilterValue = "" Then
            rgBatches.MasterTableView.GetColumn("ERROR_EXISTS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgBatches.MasterTableView.GetColumn("FILE_NAME").CurrentFilterValue = "" Then
            rgBatches.MasterTableView.GetColumn("FILE_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("STUDENT_ID").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("STUDENT_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("LAST_NAME").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("LAST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("MIDDLE_INITIAL").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("MIDDLE_INITIAL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("BIRTH_DATE").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("BIRTH_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgStudents.MasterTableView.GetColumn("GENDER").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("GENDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("MARITAL_STATUS").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("MARITAL_STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("ENROLLMENT_DATE").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("ENROLLMENT_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgStudents.MasterTableView.GetColumn("ENROLLMENT_TYPE").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("ENROLLMENT_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("SSN").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("SSN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("EMAIL").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("EMAIL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("CELL").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("CELL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("PHONE").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("CLASS").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("CLASS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("SCHOOL_OF_STUDY").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("SCHOOL_OF_STUDY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("ON_CAMPUS_HOUSING").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("ON_CAMPUS_HOUSING").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("SPORT").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("SPORT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("SPORT_POSITION").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("SPORT_POSITION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("ADDRESS1").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("ADDRESS1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("ADDRESS2").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("ADDRESS2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("CITY").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("STATE").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("ZIP").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("PRI_EMERGENCY_CONTACT").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("PRI_EMERGENCY_CONTACT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("PRI_CONTACT_RELATIONSHIP").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("PRI_CONTACT_RELATIONSHIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("PRI_CONTACT_CELL_PHONE").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("PRI_CONTACT_CELL_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("PRI_CONTACT_WORK_PHONE").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("PRI_CONTACT_WORK_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("PRI_CONTACT_HOME_PHONE").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("PRI_CONTACT_HOME_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStudents.MasterTableView.GetColumn("IS_PREGNANT").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("IS_PREGNANT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("IS_HISPANIC").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("IS_HISPANIC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStudents.MasterTableView.GetColumn("EEOC_DESCRIPTION").CurrentFilterValue = "" Then
            rgStudents.MasterTableView.GetColumn("EEOC_DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgeRxUsers.MasterTableView.GetColumn("PORTAL_USERS.USERNAME").CurrentFilterValue = "" Then
            rgeRxUsers.MasterTableView.GetColumn("PORTAL_USERS.USERNAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgeRxUsers.MasterTableView.GetColumn("DRFIRST_USERNAME").CurrentFilterValue = "" Then
            rgeRxUsers.MasterTableView.GetColumn("DRFIRST_USERNAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgKiosk.MasterTableView.GetColumn("APPLICATION_NAME").CurrentFilterValue = "" Then
            rgKiosk.MasterTableView.GetColumn("APPLICATION_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgKiosk.MasterTableView.GetColumn("IP_FIRST_3_OCTETS").CurrentFilterValue = "" Then
            rgKiosk.MasterTableView.GetColumn("IP_FIRST_3_OCTETS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgKiosk.MasterTableView.GetColumn("IP_4TH_OCTET_FROM").CurrentFilterValue = "" Then
            rgKiosk.MasterTableView.GetColumn("IP_4TH_OCTET_FROM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgKiosk.MasterTableView.GetColumn("IP_4TH_OCTET_TO").CurrentFilterValue = "" Then
            rgKiosk.MasterTableView.GetColumn("IP_4TH_OCTET_TO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgKiosk.MasterTableView.GetColumn("LOCATION_NAME").CurrentFilterValue = "" Then
            rgKiosk.MasterTableView.GetColumn("LOCATION_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgDXandCPT.MasterTableView.GetColumn("HC_NAME").CurrentFilterValue = "" Then
            rgDXandCPT.MasterTableView.GetColumn("HC_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgDXandCPT.MasterTableView.GetColumn("COUNSELING_CENTER_FLAG").CurrentFilterValue = "" Then
            rgDXandCPT.MasterTableView.GetColumn("COUNSELING_CENTER_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgDXandCPT.MasterTableView.GetColumn("ATHLETIC_BILLING_CENTER_FLAG").CurrentFilterValue = "" Then
            rgDXandCPT.MasterTableView.GetColumn("ATHLETIC_BILLING_CENTER_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgDXCodes.MasterTableView.GetColumn("DX_CODE").CurrentFilterValue = "" Then
            rgDXCodes.MasterTableView.GetColumn("DX_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgDXCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgDXCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgDXCodes.MasterTableView.GetColumn("HC_DESCRIPTION").CurrentFilterValue = "" Then
            rgDXCodes.MasterTableView.GetColumn("HC_DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgDXCodes.MasterTableView.GetColumn("ICD_TYPE").CurrentFilterValue = "" Then
            rgDXCodes.MasterTableView.GetColumn("ICD_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCPTCodes.MasterTableView.GetColumn("PRC_CODE").CurrentFilterValue = "" Then
            rgCPTCodes.MasterTableView.GetColumn("PRC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCPTCodes.MasterTableView.GetColumn("HC_DESCRIPTION").CurrentFilterValue = "" Then
            rgCPTCodes.MasterTableView.GetColumn("HC_DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCPTCodes.MasterTableView.GetColumn("CHARGE_AMOUNT").CurrentFilterValue = "" Then
            rgCPTCodes.MasterTableView.GetColumn("CHARGE_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgCPTCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgCPTCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCPTCodes.MasterTableView.GetColumn("NDC").CurrentFilterValue = "" Then
            rgCPTCodes.MasterTableView.GetColumn("NDC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCPTCodes.MasterTableView.GetColumn("MOD_CODE").CurrentFilterValue = "" Then
            rgCPTCodes.MasterTableView.GetColumn("MOD_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCPTCodes.MasterTableView.GetColumn("MOD_CODE_2").CurrentFilterValue = "" Then
            rgCPTCodes.MasterTableView.GetColumn("MOD_CODE_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCPTCodes.MasterTableView.GetColumn("MOD_CODE_3").CurrentFilterValue = "" Then
            rgCPTCodes.MasterTableView.GetColumn("MOD_CODE_3").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCPTCodes.MasterTableView.GetColumn("MOD_CODE_4").CurrentFilterValue = "" Then
            rgCPTCodes.MasterTableView.GetColumn("MOD_CODE_4").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCPTCodes.MasterTableView.GetColumn("EXTRA_DESCRIPTOR").CurrentFilterValue = "" Then
            rgCPTCodes.MasterTableView.GetColumn("EXTRA_DESCRIPTOR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCPTCodes.MasterTableView.GetColumn("DRUG_UNITS").CurrentFilterValue = "" Then
            rgCPTCodes.MasterTableView.GetColumn("DRUG_UNITS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCPTCodes.MasterTableView.GetColumn("DRUG_UNIT_MEASURE").CurrentFilterValue = "" Then
            rgCPTCodes.MasterTableView.GetColumn("DRUG_UNIT_MEASURE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCounseling.MasterTableView.GetColumn("HC_NAME").CurrentFilterValue = "" Then
            rgCounseling.MasterTableView.GetColumn("HC_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCounseling.MasterTableView.GetColumn("APP_NAME").CurrentFilterValue = "" Then
            rgCounseling.MasterTableView.GetColumn("APP_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCounselForms.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgCounselForms.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgcounselNoteTemp.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgcounselNoteTemp.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAppointments.MasterTableView.GetColumn("HC_NAME").CurrentFilterValue = "" Then
            rgAppointments.MasterTableView.GetColumn("HC_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAppointments.MasterTableView.GetColumn("COUNSELING_CENTER_FLAG").CurrentFilterValue = "" Then
            rgAppointments.MasterTableView.GetColumn("COUNSELING_CENTER_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAppointments.MasterTableView.GetColumn("ATHLETIC_BILLING_CENTER_FLAG").CurrentFilterValue = "" Then
            rgAppointments.MasterTableView.GetColumn("ATHLETIC_BILLING_CENTER_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAppTypes.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgAppTypes.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgAppTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgAppTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAppTypes.MasterTableView.GetColumn("DEFAULT_DURATION").CurrentFilterValue = "" Then
            rgAppTypes.MasterTableView.GetColumn("DEFAULT_DURATION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgAppTypes.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue = "" Then
            rgAppTypes.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAppTypes.MasterTableView.GetColumn("ALLOW_ONLINE_APPTS_FLAG").CurrentFilterValue = "" Then
            rgAppTypes.MasterTableView.GetColumn("ALLOW_ONLINE_APPTS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgApptReasons.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgApptReasons.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgApptReasons.MasterTableView.GetColumn("REASON").CurrentFilterValue = "" Then
            rgApptReasons.MasterTableView.GetColumn("REASON").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgApptReasons.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue = "" Then
            rgApptReasons.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgImmunization.MasterTableView.GetColumn("IMM_DESCRIPTION").CurrentFilterValue = "" Then
            rgImmunization.MasterTableView.GetColumn("IMM_DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgImmunization.MasterTableView.GetColumn("SHORT_DESCRIPTION").CurrentFilterValue = "" Then
            rgImmunization.MasterTableView.GetColumn("SHORT_DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgImmunization.MasterTableView.GetColumn("CPT_CODE").CurrentFilterValue = "" Then
            rgImmunization.MasterTableView.GetColumn("CPT_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgImmunization.MasterTableView.GetColumn("CVX_CODE").CurrentFilterValue = "" Then
            rgImmunization.MasterTableView.GetColumn("CVX_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgImmunization.MasterTableView.GetColumn("IMM_COMMENT").CurrentFilterValue = "" Then
            rgImmunization.MasterTableView.GetColumn("IMM_COMMENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgImmunization.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue = "" Then
            rgImmunization.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHPILocations.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgHPILocations.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgHPILocations.MasterTableView.GetColumn("HPI_LOC_DESC").CurrentFilterValue = "" Then
            rgHPILocations.MasterTableView.GetColumn("HPI_LOC_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHPIQualities.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgHPIQualities.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgHPIQualities.MasterTableView.GetColumn("HPI_QUA_DESC").CurrentFilterValue = "" Then
            rgHPIQualities.MasterTableView.GetColumn("HPI_QUA_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHPISeverities.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgHPISeverities.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgHPISeverities.MasterTableView.GetColumn("HPI_SEV_DESC").CurrentFilterValue = "" Then
            rgHPISeverities.MasterTableView.GetColumn("HPI_SEV_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHPIDurations.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgHPIDurations.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgHPIDurations.MasterTableView.GetColumn("HPI_DUR_DESC").CurrentFilterValue = "" Then
            rgHPIDurations.MasterTableView.GetColumn("HPI_DUR_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHPITimings.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgHPITimings.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgHPITimings.MasterTableView.GetColumn("HPI_TIMING_DESC").CurrentFilterValue = "" Then
            rgHPITimings.MasterTableView.GetColumn("HPI_TIMING_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHPIModiFac.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgHPIModiFac.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgHPIModiFac.MasterTableView.GetColumn("HPI_MODI_FAC_DESC").CurrentFilterValue = "" Then
            rgHPIModiFac.MasterTableView.GetColumn("HPI_MODI_FAC_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHPIAssSigns.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgHPIAssSigns.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgHPIAssSigns.MasterTableView.GetColumn("HPI_ASS_SIGN_DESC").CurrentFilterValue = "" Then
            rgHPIAssSigns.MasterTableView.GetColumn("HPI_ASS_SIGN_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHPIPainScales.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgHPIPainScales.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgHPIPainScales.MasterTableView.GetColumn("HPI_SEV_PAI_SCA_DESC").CurrentFilterValue = "" Then
            rgHPIPainScales.MasterTableView.GetColumn("HPI_SEV_PAI_SCA_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSurgeryList.MasterTableView.GetColumn("SURGERY").CurrentFilterValue = "" Then
            rgSurgeryList.MasterTableView.GetColumn("SURGERY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSurgeryList.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue = "" Then
            rgSurgeryList.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSurgTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgSurgTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSurgTypes.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue = "" Then
            rgSurgTypes.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExamination.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgExamination.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExamination.MasterTableView.GetColumn("GENDER").CurrentFilterValue = "" Then
            rgExamination.MasterTableView.GetColumn("GENDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExamination.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgExamination.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgExamination.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue = "" Then
            rgExamination.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExamAreas.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgExamAreas.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExamAreas.MasterTableView.GetColumn("GENDER").CurrentFilterValue = "" Then
            rgExamAreas.MasterTableView.GetColumn("GENDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExamAreas.MasterTableView.GetColumn("GYN_AREA_FLAG").CurrentFilterValue = "" Then
            rgExamAreas.MasterTableView.GetColumn("GYN_AREA_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExamAreas.MasterTableView.GetColumn("DEP_ON_MUS_SKEL_SELECTION_FLAG").CurrentFilterValue = "" Then
            rgExamAreas.MasterTableView.GetColumn("DEP_ON_MUS_SKEL_SELECTION_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExamAreas.MasterTableView.GetColumn("OTHER_AREA_FLAG").CurrentFilterValue = "" Then
            rgExamAreas.MasterTableView.GetColumn("OTHER_AREA_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgROS.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgROS.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgROS.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgROS.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgROS.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue = "" Then
            rgROS.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgROSCond.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgROSCond.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgROSCond.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgROSCond.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgROSCond.MasterTableView.GetColumn("OTHER_FLAG").CurrentFilterValue = "" Then
            rgROSCond.MasterTableView.GetColumn("OTHER_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgROSCond.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue = "" Then
            rgROSCond.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgFamHis.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgFamHis.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgFamHis.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgFamHis.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgFamHis.MasterTableView.GetColumn("SHOW_TO_STUDENT_FLAG").CurrentFilterValue = "" Then
            rgFamHis.MasterTableView.GetColumn("SHOW_TO_STUDENT_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgFamHis.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue = "" Then
            rgFamHis.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgFamHisCond.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgFamHisCond.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgFamHisCond.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgFamHisCond.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgFamHisCond.MasterTableView.GetColumn("SHOW_TO_STUDENT_FLAG").CurrentFilterValue = "" Then
            rgFamHisCond.MasterTableView.GetColumn("SHOW_TO_STUDENT_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgFamHisCond.MasterTableView.GetColumn("OTHER_FLAG").CurrentFilterValue = "" Then
            rgFamHisCond.MasterTableView.GetColumn("OTHER_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgFamHisCond.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue = "" Then
            rgFamHisCond.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPersHistory.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgPersHistory.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPersHistory.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgPersHistory.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPersHistory.MasterTableView.GetColumn("SHOW_TO_STUDENT_FLAG").CurrentFilterValue = "" Then
            rgPersHistory.MasterTableView.GetColumn("SHOW_TO_STUDENT_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPersHistory.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue = "" Then
            rgPersHistory.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPersHistCond.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgPersHistCond.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPersHistCond.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgPersHistCond.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPersHistCond.MasterTableView.GetColumn("SHOW_TO_STUDENT_FLAG").CurrentFilterValue = "" Then
            rgPersHistCond.MasterTableView.GetColumn("SHOW_TO_STUDENT_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPersHistCond.MasterTableView.GetColumn("OTHER_CONDITION_FLAG").CurrentFilterValue = "" Then
            rgPersHistCond.MasterTableView.GetColumn("OTHER_CONDITION_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPersHistCond.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue = "" Then
            rgPersHistCond.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgGrpEmrTemp.MasterTableView.GetColumn("TEMPLATE_NAME").CurrentFilterValue = "" Then
            rgGrpEmrTemp.MasterTableView.GetColumn("TEMPLATE_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgGrpEmrTemp.MasterTableView.GetColumn("LAB_TEMPLATE_FLAG").CurrentFilterValue = "" Then
            rgGrpEmrTemp.MasterTableView.GetColumn("LAB_TEMPLATE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgGrpEmrTemp.MasterTableView.GetColumn("APPLICATION_NAME").CurrentFilterValue = "" Then
            rgGrpEmrTemp.MasterTableView.GetColumn("APPLICATION_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgResEmrTenp.MasterTableView.GetColumn("TEMPLATE_NAME").CurrentFilterValue = "" Then
            rgResEmrTenp.MasterTableView.GetColumn("TEMPLATE_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgResEmrTenp.MasterTableView.GetColumn("RESP_TEMPLATE_FLAG").CurrentFilterValue = "" Then
            rgResEmrTenp.MasterTableView.GetColumn("RESP_TEMPLATE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgResEmrTenp.MasterTableView.GetColumn("LAB_TEMPLATE_FLAG").CurrentFilterValue = "" Then
            rgResEmrTenp.MasterTableView.GetColumn("LAB_TEMPLATE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgResEmrTenp.MasterTableView.GetColumn("APPLICATION_NAME").CurrentFilterValue = "" Then
            rgResEmrTenp.MasterTableView.GetColumn("APPLICATION_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgResEmrTenp.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgResEmrTenp.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgResEmrTenp.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterValue = "" Then
            rgResEmrTenp.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgResEmrTenp.MasterTableView.GetColumn("TITLE").CurrentFilterValue = "" Then
            rgResEmrTenp.MasterTableView.GetColumn("TITLE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarrierOnlineUrl.MasterTableView.GetColumn("INSURANCE_CARRIERS.CARRIER_NAME").CurrentFilterValue = "" Then
            rgCarrierOnlineUrl.MasterTableView.GetColumn("INSURANCE_CARRIERS.CARRIER_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarrierOnlineUrl.MasterTableView.GetColumn("URL_NAME").CurrentFilterValue = "" Then
            rgCarrierOnlineUrl.MasterTableView.GetColumn("URL_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarrierOnlineUrl.MasterTableView.GetColumn("USER_ID").CurrentFilterValue = "" Then
            rgCarrierOnlineUrl.MasterTableView.GetColumn("USER_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarrierOnlineUrl.MasterTableView.GetColumn("INSURANCE_CARRIERS.ADDRESS_1URL").CurrentFilterValue = "" Then
            rgCarrierOnlineUrl.MasterTableView.GetColumn("INSURANCE_CARRIERS.ADDRESS_1URL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarrierOnlineUrl.MasterTableView.GetColumn("INSURANCE_CARRIERS.ADDRESS_2URL").CurrentFilterValue = "" Then
            rgCarrierOnlineUrl.MasterTableView.GetColumn("INSURANCE_CARRIERS.ADDRESS_2URL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarrierOnlineUrl.MasterTableView.GetColumn("INSURANCE_CARRIERS.AMD_CAR_CODEURL").CurrentFilterValue = "" Then
            rgCarrierOnlineUrl.MasterTableView.GetColumn("INSURANCE_CARRIERS.AMD_CAR_CODEURL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarrierOnlineUrl.MasterTableView.GetColumn("INSURANCE_CARRIERS.AMD_CAR_IDURL").CurrentFilterValue = "" Then
            rgCarrierOnlineUrl.MasterTableView.GetColumn("INSURANCE_CARRIERS.AMD_CAR_IDURL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSoftCarOnlineUrl.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC").CurrentFilterValue = "" Then
            rgSoftCarOnlineUrl.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSoftCarOnlineUrl.MasterTableView.GetColumn("URL_NAMESOFT").CurrentFilterValue = "" Then
            rgSoftCarOnlineUrl.MasterTableView.GetColumn("URL_NAMESOFT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSoftCarOnlineUrl.MasterTableView.GetColumn("USER_IDSOFT").CurrentFilterValue = "" Then
            rgSoftCarOnlineUrl.MasterTableView.GetColumn("USER_IDSOFT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSoftCarOnlineUrl.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERS.ADDRESS_1URL").CurrentFilterValue = "" Then
            rgSoftCarOnlineUrl.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERS.ADDRESS_1URL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSoftCarOnlineUrl.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERS.ADDRESS_2URL").CurrentFilterValue = "" Then
            rgSoftCarOnlineUrl.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERS.ADDRESS_2URL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSoftCarOnlineUrl.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERS.EMCIDURL").CurrentFilterValue = "" Then
            rgSoftCarOnlineUrl.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERS.EMCIDURL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEDIAdd.MasterTableView.GetColumn("ADDRESS_TYPE").CurrentFilterValue = "" Then
            rgEDIAdd.MasterTableView.GetColumn("ADDRESS_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEDIAdd.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterValue = "" Then
            rgEDIAdd.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEDIAdd.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterValue = "" Then
            rgEDIAdd.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEDIAdd.MasterTableView.GetColumn("CITY").CurrentFilterValue = "" Then
            rgEDIAdd.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEDIAdd.MasterTableView.GetColumn("STATE").CurrentFilterValue = "" Then
            rgEDIAdd.MasterTableView.GetColumn("STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEDIAdd.MasterTableView.GetColumn("ZIP").CurrentFilterValue = "" Then
            rgEDIAdd.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgcarrierName.MasterTableView.GetColumn("PM_INS_CAR_ID").CurrentFilterValue = "" Then
            rgcarrierName.MasterTableView.GetColumn("PM_INS_CAR_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgcarrierName.MasterTableView.GetColumn("GROUP_ID").CurrentFilterValue = "" Then
            rgcarrierName.MasterTableView.GetColumn("GROUP_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgcarrierName.MasterTableView.GetColumn("PROVIDER_ID").CurrentFilterValue = "" Then
            rgcarrierName.MasterTableView.GetColumn("PROVIDER_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgcarrierName.MasterTableView.GetColumn("CARR_PM_INSURANCE_CARRIERS.ID_PAYER").CurrentFilterValue = "" Then
            rgcarrierName.MasterTableView.GetColumn("CARR_PM_INSURANCE_CARRIERS.ID_PAYER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        'Added by Muralidharan N on 28-May-2019 - Begin

        If rgCarrierReplace.MasterTableView.GetColumn("CARRIER_NAME").CurrentFilterValue = "" Then
            rgCarrierReplace.MasterTableView.GetColumn("CARRIER_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarrierReplace.MasterTableView.GetColumn("ID_PAYER").CurrentFilterValue = "" Then
            rgCarrierReplace.MasterTableView.GetColumn("ID_PAYER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgCarrierReplace.MasterTableView.GetColumn("CARRIER_NPI").CurrentFilterValue = "" Then
            rgCarrierReplace.MasterTableView.GetColumn("CARRIER_NPI").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        'Added by Muralidharan N on 28-May-2019 - End
    End Sub

    Protected Sub btnGrpSelect_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnGrpSelect.Click

        Try
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            cmd.Connection = con
            cmd.CommandText = " SELECT " &
                                          " g.grp_id " &
                                       "  , g.grp_num  " &
                                        ", g.name  " &
                                        ", g.amd_office_key " &
                                         ", gabi.bill_through_amd_flag " &
                              " FROM " &
                                        " groups g " &
                                        " LEFT JOIN group_amd_billing_info gabi ON(gabi.grp_id = g.grp_id)" &
                              " WHERE " &
                                        "g.grp_id=" & hfGroupId.Value
            con.Open()
            sdr = cmd.ExecuteReader()
            sdr.Read()
            Dim rtbName As RadTextBox = DirectCast(rpbGroups.FindItemByValue("rpiGroups").FindControl("rtbName"), RadTextBox)
            Dim rtbOffKey As RadTextBox = DirectCast(rpbGroups.FindItemByValue("rpiGroups").FindControl("rtbOffKey"), RadTextBox)
            Dim rcbGrpNum As RadComboBox = DirectCast(rpbGroups.Items(0).FindControl("ucGroupForGrid1").FindControl("rcbGroup"), RadComboBox)
            If sdr.HasRows Then
                rcbGrpNum.Text = sdr("grp_num").ToString
                rtbName.Text = sdr("name").ToString
                rtbOffKey.Text = sdr("amd_office_key").ToString
                lblBillAMDFlag.Text = If(sdr("bill_through_amd_flag").ToString = "", "N", sdr("bill_through_amd_flag").ToString)
                rgHealthCenter.Rebind()
                rtsSetupPMGroupLists_TabClick(rtsSetupPMGroupLists, New Telerik.Web.UI.RadTabStripEventArgs(rtsSetupPMGroupLists.SelectedTab))
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in getting Group")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        rtsSetupPMGroupLists.FindTabByText("Health Center").Selected = True
        rpvHealthCenter.Selected = True

    End Sub

    Protected Sub ibUpdate_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs) Handles ibUpdate.Click
        If rtbOffKey.Text <> "" Then
            Try
                Dim AMDOfficeKey As String = " DECLARE " &
                                             " BEGIN " &
                                             " UPDATE " &
                                                      " groups " &
                                              " SET " &
                                                      " amd_office_key = :P_AMD_OFFICE_KEY" &
                                             " WHERE " &
                                                   " grp_id = :P_GRP_ID ; " &
                                                  " :P_MESSAGE := 'SUCCESS' ; " &
                                              " END ; "
                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(AMDOfficeKey, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_AMD_OFFICE_KEY", OracleType.VarChar, 20).Value = rtbOffKey.Text
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = hfGroupId.Value

                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                msg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(msg)
                cmd.ExecuteNonQuery()
                con.Close()
                msg.Value = msg.Value.ToString().Trim()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in saving AMD Office Key.")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        Else
            RadAjaxManager.GetCurrent(Me.Page).Alert("Please enter Office Key.")
        End If
    End Sub

    '' Health Center Tab
    Protected Sub rgHealthCenter_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgHealthCenter.ItemCommand
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cbCounseCenter As CheckBox = DirectCast(e.Item.FindControl("cbCounseCenter"), CheckBox)
        Dim cbOnAppAprReq As CheckBox = DirectCast(e.Item.FindControl("cbOnAppAprReq"), CheckBox)
        Dim cbAllowOnApp As CheckBox = DirectCast(e.Item.FindControl("cbAllowOnApp"), CheckBox)
        Dim cbDisplayFlag As CheckBox = DirectCast(e.Item.FindControl("cbDisplayFlag"), CheckBox)
        Dim cbAthleticBill As CheckBox = DirectCast(e.Item.FindControl("cbAthleticBill"), CheckBox)


        If e.CommandName = "PerformInsert" Then
            edsHealthCenter.InsertParameters("COUNSELING_CENTER_FLAG").DefaultValue = IIf(cbCounseCenter.Checked = True, "Y", "N")
            edsHealthCenter.InsertParameters("ONLINE_APPTS_APPROVAL_REQ_FLAG").DefaultValue = IIf(cbOnAppAprReq.Checked = True, "Y", "N")
            edsHealthCenter.InsertParameters("ALLOW_ONLINE_APPTS_FLAG").DefaultValue = IIf(cbAllowOnApp.Checked = True, "Y", "N")
            edsHealthCenter.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbDisplayFlag.Checked = True, "Y", "N")
            edsHealthCenter.InsertParameters("ATHLETIC_BILLING_CENTER_FLAG").DefaultValue = IIf(cbAthleticBill.Checked = True, "Y", "N")
            edsHealthCenter.InsertParameters("ADDL_NOTES_REQ_ON_YES_FLAG").DefaultValue = "N"
        ElseIf e.CommandName = "Update" Then
            edsHealthCenter.UpdateParameters("COUNSELING_CENTER_FLAG").DefaultValue = IIf(cbCounseCenter.Checked = True, "Y", "N")
            edsHealthCenter.UpdateParameters("ONLINE_APPTS_APPROVAL_REQ_FLAG").DefaultValue = IIf(cbOnAppAprReq.Checked = True, "Y", "N")
            edsHealthCenter.UpdateParameters("ALLOW_ONLINE_APPTS_FLAG").DefaultValue = IIf(cbAllowOnApp.Checked = True, "Y", "N")
            edsHealthCenter.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbDisplayFlag.Checked = True, "Y", "N")
            edsHealthCenter.UpdateParameters("ATHLETIC_BILLING_CENTER_FLAG").DefaultValue = IIf(cbAthleticBill.Checked = True, "Y", "N")
            edsHealthCenter.UpdateParameters("ADDL_NOTES_REQ_ON_YES_FLAG").DefaultValue = "N"
        ElseIf e.CommandName = "ShowFilter" Then
            rgHealthCenter.AllowFilteringByColumn = True
            TryCast(rgHealthCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHCShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgHealthCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHCShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgHealthCenter.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgHealthCenter.AllowFilteringByColumn = False
            HCClearFilter(rgHealthCenter)
            TryCast(rgHealthCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHCShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgHealthCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHCShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgHealthCenter.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgHealthCenter)
            rgHealthCenter.Rebind()
            rgHealthCenter.AllowFilteringByColumn = True

        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgHealthCenter)
            rgHealthCenter.AllowFilteringByColumn = False
            rgHealthCenter.MasterTableView.ClearSelectedItems()
            rgHealthCenter.Rebind()
            rgEDIAdd.Rebind()
            rgCarrierReplace.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                hcid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("HC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            hcid = ""
        End If

        If e.CommandName = "RowClick" Then
            rgEDIAdd.Rebind()
            rgcarrierName.Rebind()
            rgCarrierReplace.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgHealthCenter.ClientSettings.Selecting.AllowRowSelect = False
            rgHealthCenter.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgHealthCenter.ClientSettings.Selecting.AllowRowSelect = True
            rgHealthCenter.ClientSettings.EnablePostBackOnRowClick = True
        End If
    End Sub
    Protected Sub rgHealthCenter_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgHealthCenter.PreRender
        If hcid = "" Then
            If rgHealthCenter.Items.Count > 0 And rgHealthCenter.EditIndexes.Count = 0 And Not rgHealthCenter.MasterTableView.IsItemInserted And rgHealthCenter.SelectedIndexes.Count = 0 Then
                rgHealthCenter.Items(0).Selected = True
                rgHealthCenter.SelectedIndexes.Add(0)
                rgHealthCenter.Items(0).FireCommandEvent("RowClick", "")
                rgEDIAdd.Rebind()
                rgCarrierReplace.Rebind()
            End If
        Else
            If rgHealthCenter.MasterTableView.FindItemByKeyValue("HC_ID", Convert.ToInt32(hcid)) IsNot Nothing Then
                rgHealthCenter.MasterTableView.FindItemByKeyValue("HC_ID", Convert.ToInt32(hcid)).Selected = True
                rgHealthCenter.MasterTableView.FindItemByKeyValue("HC_ID", Convert.ToInt32(hcid)).FireCommandEvent("RowClick", "")
            End If

        End If

        If rgHealthCenter.EditItems.Count <> 0 Then
            rgHealthCenter.SelectedIndexes.Add(rgHealthCenter.EditItems.Item(0).ItemIndex)
            rgHealthCenter.EditItems(0).FireCommandEvent("RowClick", "")
            rgEDIAdd.Rebind()
        End If

        If rgHealthCenter.MasterTableView.Items.Count = 0 Then
            rgEDIAdd.Rebind()
        End If

        If rgHealthCenter.SelectedIndexes.Count = 0 Then
            rgCarrierReplace.Rebind()
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgHealthCenter.AllowFilteringByColumn Then
                TryCast(rgHealthCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHCShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgHealthCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHCShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgHealthCenter.AllowFilteringByColumn Then
                TryCast(rgHealthCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHCShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgHealthCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHCShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgHealthCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHCClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub HCClearFilter(ByVal filtergrid As RadGrid)
        For Each HCCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf HCCol Is GridTemplateColumn Then
                Dim HCClumn As GridTemplateColumn = TryCast(HCCol, GridTemplateColumn)
                HCClumn.CurrentFilterValue = String.Empty
            End If
            If TypeOf HCCol Is GridBoundColumn Then
                Dim HCClumn As GridBoundColumn = TryCast(HCCol, GridBoundColumn)
                HCClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub


    Protected Sub rgHealthCenter_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgHealthCenter.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgHealthCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgHealthCenter.EditIndexes.Count > 0 Or rgHealthCenter.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("HealthCenEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("HealthCenDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkHCCmdItmTxt"), LinkButton).Text = "Edit Health Center : " + DataBinder.Eval(e.Item.DataItem, "HC_NAME").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkHCShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkHCClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkHCCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkHCCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkHCShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkHCClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkHCCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkHCCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgHealthCenter.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbHcName As RadTextBox = TryCast(editItem("HC_NAME").FindControl("rtbHcName"), RadTextBox)
                'rtbHcName.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 24
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 25
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgHealthCenter.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbHcName As RadTextBox = TryCast(editItem("HC_NAME").FindControl("rtbHcName"), RadTextBox)
            'rtbHcName.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 24
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 25
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub edsHealthCenter_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsHealthCenter.Inserting
        If e.Exception Is Nothing Then
            DirectCast(e.Entity, PMGroupModel.HEALTH_CENTERS).ONLINE_SUGGESTED_TIME_COUNT = "0"
        End If

    End Sub
    Protected Sub edsHealthCenter_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsHealthCenter.Updating
        If e.Exception Is Nothing Then
            DirectCast(e.Entity, PMGroupModel.HEALTH_CENTERS).ONLINE_SUGGESTED_TIME_COUNT = "0"
        End If
    End Sub

    Protected Sub edsHealthCenter_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsHealthCenter.Inserted, edsHealthCenter.Updated
        If e.Exception Is Nothing Then
            hcid = DirectCast(e.Entity, PMGroupModel.HEALTH_CENTERS).HC_ID
        End If
    End Sub
    Protected Sub edsHealthCenter_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsHealthCenter.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgHealthCenter.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgHealthCenter, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgHealthCenter_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgHealthCenter.ItemInserted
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

    Protected Sub rgHealthCenter_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgHealthCenter.ItemUpdated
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

    Protected Sub rgHealthCenter_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgHealthCenter.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rbSync_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSync.Click
        If hfGroupId.Value = "" Then
            ramPMGroupLists.Alert(String.Format("Please select a group"))
        Else

            Try

                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                cmd = New OracleCommand("amd_sync_pkg.amd_sync_facility", con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_GRP_ID", OracleType.VarChar, 10).Value = hfGroupId.Value
                con.Open()
                cmd.ExecuteNonQuery()
                con.Close()
                ramPMGroupLists.Alert(String.Format("Completed"))
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in Synchronizing the group.")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            rgHealthCenter.Rebind()

        End If
    End Sub

    '' Providers Tab

    Protected Sub rgProviders_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgProviders.PreRender

        If pmresid = "" Then
            If rgProviders.Items.Count > 0 And rgProviders.EditIndexes.Count = 0 And rgProviders.SelectedIndexes.Count = 0 And Not rgProviders.MasterTableView.IsItemInserted Then
                rgProviders.SelectedIndexes.Add(0)
                rgProviders.MasterTableView.Items(0).Selected = True
                rgProviders.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgProviders.MasterTableView.FindItemByKeyValue("PM_RES_ID", Convert.ToInt32(pmresid)) IsNot Nothing Then
                rgProviders.MasterTableView.FindItemByKeyValue("PM_RES_ID", Convert.ToInt32(pmresid)).Selected = True
            End If
        End If

        If rgProviders.SelectedIndexes.Count = 0 Then
            rgAMDBillingProfile.Rebind()
            rgCarProvNwAMD.Rebind()
            rgSoftcare.Rebind()
            rgSoftProNw.Rebind()
        End If

        If rgProviders.EditItems.Count <> 0 Then
            rgProviders.SelectedIndexes.Add(rgProviders.EditItems.Item(0).ItemIndex)
            rgProviders.MasterTableView.Items(rgProviders.EditItems.Item(0).ItemIndex).Selected = True
            rgProviders.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgProviders.AllowFilteringByColumn Then
            TryCast(rgProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgProviders.AllowFilteringByColumn Then
            TryCast(rgProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("tdProvClearFilter"), HtmlTableCell).Style.Add("display", "none")
        End If

        TryCast(rgProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("cbShowAll"), CheckBox).Checked = cbShowAllIsChecked
    End Sub

    Public Sub cbShowAll_OnCheckedChanged()
        rgProviders.Rebind()
    End Sub

    Protected Sub rgProviders_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgProviders.ItemCommand
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cbCounProvi As CheckBox = DirectCast(e.Item.FindControl("cbCounProvi"), CheckBox)
        Dim cbeLab As CheckBox = DirectCast(e.Item.FindControl("cbeLab"), CheckBox)
        Dim cbDisplayFlag As CheckBox = DirectCast(e.Item.FindControl("cbDisplayFlag"), CheckBox)
        Dim cbAllowOnlineAppts As CheckBox = DirectCast(e.Item.FindControl("cbAllowOnlineAppts"), CheckBox)
        Dim cbETADSEligDefProv As CheckBox = DirectCast(e.Item.FindControl("cbETADSEligDefProv"), CheckBox)
        Dim cbPreAuthProvFlag As CheckBox = DirectCast(e.Item.FindControl("cbPreAuthProvFlag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsProviders.InsertParameters("COUNSELING_PROVIDER_FLAG").DefaultValue = IIf(cbCounProvi.Checked = True, "Y", "N")
            edsProviders.InsertParameters("LAB_ORDERING_FLAG").DefaultValue = IIf(cbeLab.Checked = True, "Y", "N")
            edsProviders.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbDisplayFlag.Checked = True, "Y", "N")
            edsProviders.InsertParameters("ALLOW_ONLINE_APPTS_FLAG").DefaultValue = IIf(cbAllowOnlineAppts.Checked = True, "Y", "N")
            edsProviders.InsertParameters("RESOURCE_TYPE").DefaultValue = "P"
            edsProviders.InsertParameters("ADS_ELIG_DEF_PROV_FLAG").DefaultValue = IIf(cbETADSEligDefProv.Checked = True, "Y", "N")
            edsProviders.InsertParameters("PRE_AUTH_ATT_PROV_FLAG").DefaultValue = IIf(cbPreAuthProvFlag.Checked = True, "Y", "N")

        ElseIf e.CommandName = "Update" Then
            edsProviders.UpdateParameters("COUNSELING_PROVIDER_FLAG").DefaultValue = IIf(cbCounProvi.Checked = True, "Y", "N")
            edsProviders.UpdateParameters("LAB_ORDERING_FLAG").DefaultValue = IIf(cbeLab.Checked = True, "Y", "N")
            edsProviders.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbDisplayFlag.Checked = True, "Y", "N")
            edsProviders.UpdateParameters("ALLOW_ONLINE_APPTS_FLAG").DefaultValue = IIf(cbAllowOnlineAppts.Checked = True, "Y", "N")
            edsProviders.UpdateParameters("RESOURCE_TYPE").DefaultValue = "P"
            edsProviders.UpdateParameters("ADS_ELIG_DEF_PROV_FLAG").DefaultValue = IIf(cbETADSEligDefProv.Checked = True, "Y", "N")
            edsProviders.UpdateParameters("PRE_AUTH_ATT_PROV_FLAG").DefaultValue = IIf(cbPreAuthProvFlag.Checked = True, "Y", "N")

        ElseIf e.CommandName = "ShowFilter" Then
            rgProviders.AllowFilteringByColumn = True
            TryCast(rgProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgProviders.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgProviders.AllowFilteringByColumn = False
            HCClearFilter(rgProviders)
            TryCast(rgProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgProviders.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgProviders)
            rgProviders.Rebind()
            rgProviders.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgHealthCenter)
            rgProviders.AllowFilteringByColumn = False
            rgProviders.MasterTableView.ClearSelectedItems()
            rgProviders.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgProviders.ClientSettings.Selecting.AllowRowSelect = False
            rgProviders.ClientSettings.EnablePostBackOnRowClick = False

        Else
            rgProviders.ClientSettings.Selecting.AllowRowSelect = True
            rgProviders.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "InitInsert" Then
            rgProviders.MasterTableView.ClearSelectedItems()
            rgAMDBillingProfile.Rebind()
            rgSoftcare.Rebind()
            rgCarProvNwAMD.Rebind()
            rgSoftProNw.Rebind()
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                pmresid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_RES_ID").ToString()
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            pmresid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "Yes"
        End If

        If e.CommandName = "RowClick" Then
            pmresid = ""
            SoftCareKey = ""
            nwid = ""
            rgAMDBillingProfile.Rebind()
            rgSoftcare.Rebind()
            rgCarProvNwAMD.Rebind()
            rgSoftProNw.Rebind()
        End If
    End Sub

    Protected Sub edsProviders_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProviders.Inserted, edsProviders.Updated
        If e.Exception Is Nothing Then
            pmresid = DirectCast(e.Entity, PMGroupModel.PM_RESOURCES).PM_RES_ID
        End If
    End Sub

    Protected Sub edsProviders_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsProviders.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgProviders.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgProviders, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
        If cbShowAllIsChecked = False Then
            e.DataSource.Where += " AND it.display_flag = 'Y' "
        End If
    End Sub

    Protected Sub rgProviders_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgProviders.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgProviders.EditIndexes.Count > 0 Or rgProviders.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("ProviderEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("ProviderDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkProCmdItmTxt"), LinkButton).Text = "Edit Provider : " + DataBinder.Eval(e.Item.DataItem, "NAME").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkProShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("tdProvClearFilter"), HtmlTableCell).Style.Add("display", "none")
                DirectCast(cmditem.FindControl("lnkProCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkProCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkProShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("tdProvClearFilter"), HtmlTableCell).Style.Add("display", "none")
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkProCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkProCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgProviders.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                '' Dim rtbLastName As RadTextBox = TryCast(editItem("NAME").FindControl("rtbLastName"), RadTextBox)
                '' rtbLastName.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 25
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 26
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgProviders.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbLastName As RadTextBox = TryCast(editItem("NAME").FindControl("rtbLastName"), RadTextBox)
            rtbLastName.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 25
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 26
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgProviders_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgProviders.ItemInserted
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

    Protected Sub rgProviders_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgProviders.ItemUpdated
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

    Protected Sub rgProviders_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgProviders.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    '' Commented by Yogesh on 04-May-2016

    Protected Sub edsAMDBillingProfile_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAMDBillingProfile.Inserted, edsAMDBillingProfile.Updated
        If e.Exception Is Nothing Then
            pmprofacid = DirectCast(e.Entity, PMGroupModel.PM_PROV_FACILITY_LOOKUP).PM_PROV_FAC_ID
        End If
    End Sub

    Protected Sub edsAMDBillingProfile_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAMDBillingProfile.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgAMDBillingProfile.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgAMDBillingProfile, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.PM_RES_ID= " & If(rgProviders.SelectedValue Is Nothing, "0", rgProviders.SelectedValue)
    End Sub

    Protected Sub rgAMDBillingProfile_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAMDBillingProfile.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgAMDBillingProfile.AllowFilteringByColumn = True
            TryCast(rgAMDBillingProfile.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAMDBillingProfile.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAMDBillingProfile.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAMDBillingProfile.AllowFilteringByColumn = False
            HCClearFilter(rgAMDBillingProfile)
            TryCast(rgAMDBillingProfile.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAMDBillingProfile.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgAMDBillingProfile.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgAMDBillingProfile)
            rgAMDBillingProfile.Rebind()
            rgAMDBillingProfile.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
            rgAMDBillingProfile.ClientSettings.Selecting.AllowRowSelect = False

        Else
            rgAMDBillingProfile.ClientSettings.Selecting.AllowRowSelect = True

        End If

        If e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                pmprofacid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_PROV_FAC_ID").ToString
            End If

        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            pmprofacid = ""
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgAMDBillingProfile)
            rgAMDBillingProfile.AllowFilteringByColumn = False
            rgAMDBillingProfile.MasterTableView.ClearSelectedItems()
            rgAMDBillingProfile.Rebind()
        End If


    End Sub

    Protected Sub rgAMDBillingProfile_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAMDBillingProfile.PreRender
        If pmprofacid = "" Then
            If rgAMDBillingProfile.Items.Count > 0 And rgAMDBillingProfile.EditIndexes.Count = 0 And Not rgAMDBillingProfile.MasterTableView.IsItemInserted And rgAMDBillingProfile.SelectedIndexes.Count = 0 Then
                rgAMDBillingProfile.Items(0).Selected = True
                rgAMDBillingProfile.SelectedIndexes.Add(0)
                rgAMDBillingProfile.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgAMDBillingProfile.MasterTableView.FindItemByKeyValue("PM_PROV_FAC_ID", Convert.ToInt32(pmprofacid)) IsNot Nothing Then
                rgAMDBillingProfile.MasterTableView.FindItemByKeyValue("PM_PROV_FAC_ID", Convert.ToInt32(pmprofacid)).Selected = True
            End If

        End If


        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgAMDBillingProfile.AllowFilteringByColumn Then
                TryCast(rgAMDBillingProfile.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgAMDBillingProfile.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgAMDBillingProfile.AllowFilteringByColumn Then
                TryCast(rgAMDBillingProfile.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgAMDBillingProfile.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgAMDBillingProfile.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub rgAMDBillingProfile_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAMDBillingProfile.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgAMDBillingProfile.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgAMDBillingProfile.EditIndexes.Count > 0 Or rgAMDBillingProfile.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("AMDEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("AMDDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.OwnerTableView.IsItemInserted = False And e.Item.IsInEditMode = False Then
                rgAMDBillingProfile.MasterTableView.GetColumn("AMDEditCmdClmn").Visible = False
            End If



            If e.Item.OwnerTableView.IsItemInserted Then
                rgAMDBillingProfile.MasterTableView.GetColumn("AMDEditCmdClmn").Visible = True
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAMDShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAMDClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkAMDCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkAMDCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAMDBillingProfile.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbHealthCenter As RadComboBox = TryCast(editItem("HC_NAME").FindControl("rcbHealthCenter"), RadComboBox)
                rcbHealthCenter.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If


    End Sub

    Protected Sub rbDownload_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbDownload.Click
        If hfGroupId.Value = "" Then
            ramPMGroupLists.Alert(String.Format("Please select a group"))
        Else
            Try

                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                cmd = New OracleCommand("amd_sync_pkg.amd_sync_providers", con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_GRP_ID", OracleType.VarChar, 10).Value = hfGroupId.Value
                con.Open()
                cmd.ExecuteNonQuery()
                con.Close()
                ramPMGroupLists.Alert(String.Format("Download Completed"))
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in Synchronizing the providers.")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            rgProviders.Rebind()
        End If
    End Sub

    '' Commented by Yogesh on 04-May-2016
    Protected Sub rgAMDBillingProfile_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAMDBillingProfile.ItemInserted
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

    Protected Sub rgAMDBillingProfile_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAMDBillingProfile.ItemUpdated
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

    Protected Sub rgAMDBillingProfile_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAMDBillingProfile.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub


    'Protected Sub rgCarProvNwAMD_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCarProvNwAMD.ItemCommand
    '    If e.CommandName = "ShowFilter" Then
    '        rgCarProvNwAMD.AllowFilteringByColumn = True
    '        TryCast(rgCarProvNwAMD.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarProvAMDShowFilter"), LinkButton).Text = "Hide Filter"
    '        TryCast(rgCarProvNwAMD.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarProvAMDShowFilter"), LinkButton).CommandName = "RemoveFilter"
    '        rgCarProvNwAMD.Rebind()
    '    ElseIf e.CommandName = "RemoveFilter" Then
    '        rgCarProvNwAMD.AllowFilteringByColumn = False
    '        HCClearFilter(rgCarProvNwAMD)
    '        TryCast(rgCarProvNwAMD.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarProvAMDShowFilter"), LinkButton).Text = "Show Filter"
    '        TryCast(rgCarProvNwAMD.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarProvAMDShowFilter"), LinkButton).CommandName = "ShowFilter"
    '        rgCarProvNwAMD.Rebind()
    '    ElseIf e.CommandName = "ClearFilter" Then
    '        HCClearFilter(rgCarProvNwAMD)
    '        rgCarProvNwAMD.Rebind()
    '        rgCarProvNwAMD.AllowFilteringByColumn = True
    '    End If

    '    If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
    '        If e.Item.ItemIndex <> -1 Then
    '            nwid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PROV_CAR_NW_STA_ID").ToString
    '        End If
    '    End If

    '    If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
    '        nwid = ""
    '    End If

    '    If e.CommandName = "InitInsert" Then
    '        HCClearFilter(rgCarProvNwAMD)
    '        rgCarProvNwAMD.AllowFilteringByColumn = False
    '        rgCarProvNwAMD.MasterTableView.ClearSelectedItems()
    '        rgCarProvNwAMD.Rebind()
    '    End If

    '    If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
    '        hfRowSelect.Value = "Yes"
    '        rgCarProvNwAMD.ClientSettings.Selecting.AllowRowSelect = False
    '    Else
    '        rgCarProvNwAMD.ClientSettings.Selecting.AllowRowSelect = True
    '    End If
    'End Sub

    'Protected Sub rgCarProvNwAMD_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCarProvNwAMD.ItemDataBound
    '    If TypeOf e.Item Is GridDataItem Then
    '        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
    '        Dim cmditem As GridCommandItem = DirectCast(rgCarProvNwAMD.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

    '        ''To hide edit and delete button  while editing
    '        If rgCarProvNwAMD.EditIndexes.Count > 0 Or rgCarProvNwAMD.MasterTableView.IsItemInserted Then
    '            Dim imgEdit As ImageButton = TryCast(dataitem("AMDProvEditCmdClmn").Controls(0), ImageButton)
    '            If Not e.Item.IsInEditMode Then
    '                imgEdit.Visible = False
    '                TryCast(dataitem("ProvAMDDelCmdClmn").Controls(0), ImageButton).Visible = False
    '            End If
    '        End If

    '        '' hide add button and show edited field
    '        If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
    '            DirectCast(cmditem.FindControl("lnkProvAMDCmdItmTxt"), LinkButton).Text = "Edit AMD Carrier Network : " + DataBinder.Eval(e.Item.DataItem, "INSURANCE_CARRIERS.CARRIER_NAME").ToString
    '            DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
    '            DirectCast(cmditem.FindControl("lnkCarProvAMDShowFilter"), LinkButton).Visible = False
    '            DirectCast(cmditem.FindControl("lnkProvAMDClearFilter"), LinkButton).Visible = False
    '            DirectCast(cmditem.FindControl("lnkProvAMDCmdItmTxt"), LinkButton).OnClientClick = "return false"
    '            DirectCast(cmditem.FindControl("lnkProvAMDCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
    '        End If

    '        If e.Item.OwnerTableView.IsItemInserted Then
    '            DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
    '            DirectCast(cmditem.FindControl("lnkCarProvAMDShowFilter"), LinkButton).Visible = False
    '            DirectCast(cmditem.FindControl("lnkProvAMDClearFilter"), LinkButton).Visible = False
    '            DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
    '            DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
    '            DirectCast(cmditem.FindControl("lnkProvAMDCmdItmTxt"), LinkButton).OnClientClick = "return false"
    '            DirectCast(cmditem.FindControl("lnkProvAMDCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
    '        End If

    '        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCarProvNwAMD.MasterTableView.IsItemInserted Then
    '            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
    '            Dim rcbCarProvAMD As RadComboBox = TryCast(editItem("CARPROVAMD").FindControl("rcbCarProvAMD"), RadComboBox)
    '            rcbCarProvAMD.Focus()
    '            TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
    '            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
    '            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    '        End If
    '    End If

    '    If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCarProvNwAMD.MasterTableView.IsItemInserted Then
    '        Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
    '        'Dim rcbStatus As RadComboBox = TryCast(editItem("STATUS").FindControl("rcbStatus"), RadComboBox)
    '        'rcbStatus.Focus()
    '        TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
    '        TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
    '        TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    '    End If
    'End Sub

    ''Protected Sub rgCarProvNwAMD_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCarProvNwAMD.ItemDeleted
    ''    If e.Exception IsNot Nothing Then
    ''        e.ExceptionHandled = True
    ''        If e.Exception.InnerException IsNot Nothing Then
    ''            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
    ''        Else
    ''            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
    ''        End If
    ''    End If
    ''End Sub

    ''Protected Sub rgCarProvNwAMD_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCarProvNwAMD.ItemInserted
    ''    If e.Exception IsNot Nothing Then
    ''        e.ExceptionHandled = True
    ''        e.KeepInInsertMode = True
    ''        If e.Exception.InnerException IsNot Nothing Then
    ''            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
    ''        Else
    ''            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
    ''        End If
    ''    End If
    ''End Sub

    ''Protected Sub rgCarProvNwAMD_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCarProvNwAMD.ItemUpdated
    ''    If e.Exception IsNot Nothing Then
    ''        e.ExceptionHandled = True
    ''        e.KeepInEditMode = True
    ''        If e.Exception.InnerException IsNot Nothing Then
    ''            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
    ''        Else
    ''            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
    ''        End If
    ''    End If
    ''End Sub

    ''Protected Sub rgCarProvNwAMD_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCarProvNwAMD.PreRender
    ''    If nwid = "" Then
    ''        If rgCarProvNwAMD.Items.Count > 0 And rgCarProvNwAMD.EditIndexes.Count = 0 And Not rgCarProvNwAMD.MasterTableView.IsItemInserted And rgCarProvNwAMD.SelectedIndexes.Count = 0 Then
    ''            rgCarProvNwAMD.Items(0).Selected = True
    ''            rgCarProvNwAMD.SelectedIndexes.Add(0)
    ''            rgCarProvNwAMD.Items(0).FireCommandEvent("RowClick", "")
    ''        End If
    ''    Else
    ''        If rgCarProvNwAMD.MasterTableView.FindItemByKeyValue("PROV_CAR_NW_STA_ID", Convert.ToInt32(nwid)) IsNot Nothing Then
    ''            rgCarProvNwAMD.MasterTableView.FindItemByKeyValue("PROV_CAR_NW_STA_ID", Convert.ToInt32(nwid)).Selected = True
    ''        End If

    ''    End If


    ''    If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
    ''        If rgCarProvNwAMD.AllowFilteringByColumn Then
    ''            TryCast(rgCarProvNwAMD.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarProvAMDShowFilter"), LinkButton).Text = "Hide Filter"
    ''            TryCast(rgCarProvNwAMD.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarProvAMDShowFilter"), LinkButton).CommandName = "RemoveFilter"
    ''        ElseIf Not rgCarProvNwAMD.AllowFilteringByColumn Then
    ''            TryCast(rgCarProvNwAMD.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarProvAMDShowFilter"), LinkButton).CommandName = "ShowFilter"
    ''            TryCast(rgCarProvNwAMD.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarProvAMDShowFilter"), LinkButton).Text = "Show Filter"
    ''            TryCast(rgCarProvNwAMD.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProvAMDClearFilter"), LinkButton).Visible = False
    ''        End If
    ''    End If
    ''End Sub
    ''Protected Sub edsCarProvNwAMD_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCarProvNwAMD.Selecting
    ''    If e.DataSource.Where <> String.Empty Then
    ''        e.DataSource.Where += " AND "

    ''        If rgCarProvNwAMD.MasterTableView.FilterExpression <> "" Then
    ''            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgCarProvNwAMD, e.DataSource.Where).ToUpper
    ''        End If

    ''    End If
    ''    e.DataSource.Where += "it.INS_CAR_ID IS NOT NULL AND it.PM_RES_ID= " & If(rgProviders.SelectedValue Is Nothing, "0", rgProviders.SelectedValue)
    ''End Sub
    ''Protected Sub edsCarProvNwAMD_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCarProvNwAMD.Inserting
    ''    DirectCast(e.Entity, PMGroupModel.PROVIDER_CARRIER_NW_STATUS).INS_CAR_ID = hfInsCarId.Value
    ''End Sub

    ''Protected Sub edsCarProvNwAMD_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCarProvNwAMD.Inserted, edsCarProvNwAMD.Updated
    ''    If e.Exception Is Nothing Then
    ''        nwid = DirectCast(e.Entity, PMGroupModel.PROVIDER_CARRIER_NW_STATUS).PROV_CAR_NW_STA_ID
    ''    End If
    ''End Sub



    Protected Sub rgSoftProNw_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSoftProNw.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgSoftProNw.AllowFilteringByColumn = True
            TryCast(rgSoftProNw.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarProvSoftShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSoftProNw.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarProvSoftShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgSoftProNw.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSoftProNw.AllowFilteringByColumn = False
            HCClearFilter(rgSoftProNw)
            TryCast(rgSoftProNw.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarProvSoftShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSoftProNw.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarProvSoftShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgSoftProNw.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgSoftProNw)
            rgSoftProNw.Rebind()
            rgSoftProNw.AllowFilteringByColumn = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                nwidSoft = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PROV_CAR_NW_STA_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "Delete" Then
            nwidSoft = ""
        End If

        If e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
            rgSoftProNw.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgSoftProNw.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgSoftProNw_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSoftProNw.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgSoftProNw.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgSoftProNw.EditIndexes.Count > 0 Or rgSoftProNw.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("SoftProvEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("ProvSoftDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkProvSoftCmdItmTxt"), LinkButton).Text = "Edit Softcare Carrier Network : " + DataBinder.Eval(e.Item.DataItem, "PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCarProvSoftShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkProvSoftClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkProvSoftCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkProvSoftCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If


        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSoftProNw.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            'Dim rcbStatusSoft As RadComboBox = TryCast(editItem("STATUSSOFT").FindControl("rcbStatusSoft"), RadComboBox)
            'rcbStatusSoft.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgSoftProNw_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSoftProNw.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSoftProNw_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSoftProNw.ItemUpdated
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

    Protected Sub rgSoftProNw_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSoftProNw.PreRender
        If nwidSoft = "" Then
            If rgSoftProNw.Items.Count > 0 And rgSoftProNw.EditIndexes.Count = 0 And Not rgSoftProNw.MasterTableView.IsItemInserted And rgSoftProNw.SelectedIndexes.Count = 0 Then
                rgSoftProNw.Items(0).Selected = True
                rgSoftProNw.SelectedIndexes.Add(0)
                rgSoftProNw.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgSoftProNw.MasterTableView.FindItemByKeyValue("PROV_CAR_NW_STA_ID", Convert.ToInt32(nwidSoft)) IsNot Nothing Then
                rgSoftProNw.MasterTableView.FindItemByKeyValue("PROV_CAR_NW_STA_ID", Convert.ToInt32(nwidSoft)).Selected = True
            End If

        End If


        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgSoftProNw.AllowFilteringByColumn Then
                TryCast(rgSoftProNw.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarProvSoftShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgSoftProNw.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarProvSoftShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgSoftProNw.AllowFilteringByColumn Then
                TryCast(rgSoftProNw.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarProvSoftShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgSoftProNw.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarProvSoftShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgSoftProNw.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProvSoftClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsCarProvNwSoft_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCarProvNwSoft.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgSoftProNw.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgSoftProNw, e.DataSource.Where).ToUpper
            End If


        End If
        e.DataSource.Where += "it.PM_INS_CAR_ID IS NOT NULL AND it.PM_RES_ID= " & If(rgProviders.SelectedValue Is Nothing, "0", rgProviders.SelectedValue)
    End Sub

    Protected Sub edsCarProvNwSoft_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCarProvNwSoft.Updated
        If e.Exception Is Nothing Then
            nwidSoft = DirectCast(e.Entity, PMGroupModel.PROVIDER_CARRIER_NW_STATUS).PROV_CAR_NW_STA_ID
        End If
    End Sub

    '' Download Tab

    Protected Sub rgBatches_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBatches.PreRender
        If rgBatches.MasterTableView.Items.Count <> 0 And rgBatches.SelectedIndexes.Count = 0 And Not rgBatches.MasterTableView.IsItemInserted Then
            rgBatches.SelectedIndexes.Add(0)
            rgBatches.MasterTableView.Items(0).Selected = True
            rgBatches.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgBatches.SelectedIndexes.Count = 0 Then
            rgStudents.Rebind()
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgBatches.AllowFilteringByColumn Then
                TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBatchShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBatchShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgBatches.AllowFilteringByColumn Then
                TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBatchShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBatchShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBatchClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub


    Protected Sub rgBatches_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBatches.ItemCommand
        rgBatches.ClientSettings.Selecting.AllowRowSelect = True
        rgBatches.ClientSettings.EnablePostBackOnRowClick = True

        If e.CommandName = "RowClick" Then
            rgStudents.Rebind()
        End If

        If e.CommandName = "Filter" Then

        End If
        If e.CommandName = "ShowFilter" Then
            rgBatches.AllowFilteringByColumn = True
            TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBatchShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBatchShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgBatches.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBatches.AllowFilteringByColumn = False
            HCClearFilter(rgBatches)
            TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBatchShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBatchShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgBatches.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgBatches)
            rgBatches.Rebind()
            rgBatches.AllowFilteringByColumn = True
        End If

    End Sub

    Protected Sub edsStudents_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsStudents.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgStudents.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgStudents, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += " it.STU_BCH_ID= " & If(rgBatches.SelectedValue Is Nothing, "0", rgBatches.SelectedValue)
    End Sub

    Protected Sub rgStudents_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgStudents.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgStudents.AllowFilteringByColumn = True
            TryCast(rgStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgStudents.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgStudents.AllowFilteringByColumn = False
            HCClearFilter(rgStudents)
            TryCast(rgStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgStudents.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgStudents)
            rgStudents.Rebind()
            rgStudents.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgStudents_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgStudents.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgStudents.AllowFilteringByColumn Then
                TryCast(rgStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgStudents.AllowFilteringByColumn Then
                TryCast(rgStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub btnError_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnError.Click
        rwBatchErrors.VisibleOnPageLoad = True
        TryCast(ucDownloadControl.FindControl("rgStuIntErrors"), RadGrid).Rebind()
    End Sub

    Protected Sub rbImport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbImport.Click
        If rsuDownload.UploadedFiles.Count <> 0 Then

            Dim FName As String = rsuDownload.UploadedFiles.Item(0).FileName
            Dim uploadAttachFile As UploadedFile = rsuDownload.UploadedFiles.Item(0)
            Dim strFilePath As String = Session("blob_dir") & FName
            uploadAttachFile.SaveAs(strFilePath, True)

            Try
                Dim ImportData As String = " DECLARE " &
                                                " l_stu_bch_id NUMBER ;  " &
                                                " l_message VARCHAR2(4000) ;  " &
                                                " l_file_err_flag VARCHAR2(1) := 'N' ; " &
                                            " BEGIN  " &
                                                "  l_stu_bch_id := :P_STU_BCH_ID ;" &
                                                " pm_load_pkg.import_pm_students(  " &
                                                " P_FILE_NAME => :P_FILE_NAME  " &
                                                " , P_STU_BCH_ID => l_stu_bch_id   " &
                                                " , P_GRP_ID => :P_GRP_ID  " &
                                                " , P_PORT_SESSION_ID => NULL   " &
                                                " , P_MESSAGE => l_message) ; " &
                                                " COMMIT ;  " &
                                                " IF l_message <> 'SUCCESS' THEN " &
                                                    " /* Get the file_error_exists_flag value */ " &
                                                    " SELECT " &
                                                        " file_error_exists_flag " &
                                                    " INTO " &
                                                        " l_file_err_flag " &
                                                    " FROM " &
                                                        " student_batches " &
                                                    " WHERE " &
                                                        " stu_bch_id = l_stu_bch_id ; " &
                                                    " /* If Yes show the error as File Has Errors */ " &
                                                    " IF l_file_err_flag = 'Y' THEN " &
                                                        " :P_MESSAGE := ('Import Failed. Due to File has errors.') ; " &
                                                    " ELSE " &
                                                        " :P_MESSAGE :=('Import Failed. Message: ' || l_message) ; " &
                                                    " END IF ;  " &
                                                " ELSE " &
                                                    " :P_MESSAGE := ('Import completed.  Message: ' || l_message) ; " &
                                                " END IF ; " &
                                                " :P_MESSAGE := l_message ;" &
                                            " EXCEPTION " &
                                                " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := ' Error : ' || SQLERRM ; " &
                                            " END; "

                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(ImportData, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 60).Value = FName
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = hfGroupId.Value
                cmd.Parameters.Add("P_STU_BCH_ID", OracleType.Int32).Value = DBNull.Value

                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                msg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(msg)

                cmd.ExecuteNonQuery()

                msg.Value = msg.Value.ToString().Trim()

                If msg.Value = "SUCCESS" Then
                    ramPMGroupLists.Alert("Import completed")
                Else
                    ramPMGroupLists.Alert(msg.Value)
                End If
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Error Occured")
            Finally
                con.Close()
                cmd.Dispose()
            End Try
            rgBatches.Rebind()
        End If

    End Sub

    ''e-Rx Tab
    Protected Sub edseRx_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edseRx.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rdfeRx_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfeRx.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rdfeRx_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfeRx.ItemInserted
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

    Protected Sub rdfeRx_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfeRx.ItemUpdated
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

    Protected Sub rdfeRx_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfeRx.PreRender
        If hfGroupId.Value <> "" Then
            If rdfeRx.Items.Count > 0 Then
                rdfeRx.Items(0).Edit = True
                rdfeRx.Rebind()
            Else
                rdfeRx.IsItemInserted = True
                rdfeRx.Rebind()
            End If
        End If
    End Sub

    Protected Sub edseRxUsers_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edseRxUsers.Inserted, edseRxUsers.Updated
        If e.Exception Is Nothing Then
            drfusrid = DirectCast(e.Entity, PMGroupDownloadModel.DRFIRST_USERS).DRF_USER_ID
        End If
    End Sub

    Protected Sub edseRxUsers_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edseRxUsers.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgeRxUsers.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgeRxUsers, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgeRxUsers_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgeRxUsers.ItemCommand


        If e.CommandName = "ShowFilter" Then
            rgeRxUsers.AllowFilteringByColumn = True
            TryCast(rgeRxUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkerxShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgeRxUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkerxShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgeRxUsers.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgeRxUsers.AllowFilteringByColumn = False
            HCClearFilter(rgeRxUsers)
            TryCast(rgeRxUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkerxShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgeRxUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkerxShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgeRxUsers.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgeRxUsers)
            rgeRxUsers.Rebind()
            rgeRxUsers.AllowFilteringByColumn = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                drfusrid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DRF_USER_ID").ToString
            End If
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgeRxUsers)
            rgeRxUsers.AllowFilteringByColumn = False
            rgeRxUsers.MasterTableView.ClearSelectedItems()
            rgeRxUsers.Rebind()
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            drfusrid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgeRxUsers.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgeRxUsers.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub
    Protected Sub rgeRxUsers_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgeRxUsers.PreRender
        If drfusrid = "" Then
            If rgeRxUsers.Items.Count > 0 And rgeRxUsers.EditIndexes.Count = 0 And Not rgeRxUsers.MasterTableView.IsItemInserted And rgeRxUsers.SelectedIndexes.Count = 0 Then
                rgeRxUsers.Items(0).Selected = True
                rgeRxUsers.SelectedIndexes.Add(0)
                rgeRxUsers.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgeRxUsers.MasterTableView.FindItemByKeyValue("DRF_USER_ID", Convert.ToInt32(drfusrid)) IsNot Nothing Then
                rgeRxUsers.MasterTableView.FindItemByKeyValue("DRF_USER_ID", Convert.ToInt32(drfusrid)).Selected = True
            End If
        End If

        If rgeRxUsers.AllowFilteringByColumn Then
            TryCast(rgeRxUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkerxShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgeRxUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkerxShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgeRxUsers.AllowFilteringByColumn Then
            TryCast(rgeRxUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkerxShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgeRxUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkerxShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgeRxUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkerxClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgeRxUsers_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgeRxUsers.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgeRxUsers_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgeRxUsers.ItemInserted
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

    Protected Sub rgeRxUsers_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgeRxUsers.ItemUpdated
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

    Protected Sub rgeRxUsers_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgeRxUsers.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgeRxUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgeRxUsers.EditIndexes.Count > 0 Or rgeRxUsers.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("DrFirstEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DrFirstDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkerxCmdItmTxt"), LinkButton).Text = "Edit e-Rx User : " + DataBinder.Eval(e.Item.DataItem, "PORTAL_USERS.USERNAME").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkerxShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkerxClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkerxCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkerxCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")

            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkerxShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkerxClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkerxCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkerxCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgeRxUsers.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbPortalUser As RadComboBox = TryCast(editItem("PORTAL_USERS.USERNAME").FindControl("rcbPortalUser"), RadComboBox)
                rcbPortalUser.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 13
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 14
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgeRxUsers.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbDrFirstUsername As RadTextBox = TryCast(editItem("DRFIRST_USERNAME").FindControl("rtbDrFirstUsername"), RadTextBox)
            rtbDrFirstUsername.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 12
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 13
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    '' e-Lab Tab
    Protected Sub edseLab_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edseLab.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rdfeLab_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfeLab.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rdfeLab_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfeLab.ItemInserted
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

    Protected Sub rdfeLab_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfeLab.ItemUpdated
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

    Protected Sub rdfeLab_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfeLab.PreRender
        If hfGroupId.Value <> "" Then
            If rdfeLab.Items.Count > 0 Then
                rdfeLab.Items(0).Edit = True
                rdfeLab.Rebind()
            Else
                rdfeLab.IsItemInserted = True
                rdfeLab.Rebind()
            End If
        End If
    End Sub

    '' Kiosk Tab
    Protected Sub edsKiosk_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsKiosk.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgKiosk.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgKiosk, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub edsKiosk_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsKiosk.Inserted, edsKiosk.Updated
        If e.Exception Is Nothing Then
            kioallip = DirectCast(e.Entity, PMGroupKioskModel.KIOSK_ALLOWED_IP).KIO_ALL_IP_ID
        End If
    End Sub

    Protected Sub rgKiosk_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgKiosk.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                kioallip = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("KIO_ALL_IP_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            kioallip = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgKiosk.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgKiosk.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgKiosk)
            rgKiosk.AllowFilteringByColumn = False
            rgKiosk.MasterTableView.ClearSelectedItems()
            rgKiosk.Rebind()
        End If
        If e.CommandName = "ShowFilter" Then
            rgKiosk.AllowFilteringByColumn = True
            TryCast(rgKiosk.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkkioskShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgKiosk.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkkioskShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgKiosk.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgKiosk.AllowFilteringByColumn = False
            HCClearFilter(rgKiosk)
            TryCast(rgKiosk.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkkioskShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgKiosk.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkkioskShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgKiosk.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgKiosk)
            rgKiosk.Rebind()
            rgKiosk.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgKiosk_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgKiosk.PreRender
        If kioallip = "" Then
            If rgKiosk.Items.Count > 0 And rgKiosk.EditIndexes.Count = 0 And Not rgKiosk.MasterTableView.IsItemInserted And rgKiosk.SelectedIndexes.Count = 0 Then
                rgKiosk.Items(0).Selected = True
                rgKiosk.SelectedIndexes.Add(0)
                rgKiosk.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgKiosk.MasterTableView.FindItemByKeyValue("KIO_ALL_IP_ID", Convert.ToInt32(kioallip)) IsNot Nothing Then
                rgKiosk.MasterTableView.FindItemByKeyValue("KIO_ALL_IP_ID", Convert.ToInt32(kioallip)).Selected = True
            End If
        End If

        If rgKiosk.AllowFilteringByColumn Then
            TryCast(rgKiosk.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkkioskShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgKiosk.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkkioskShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgKiosk.AllowFilteringByColumn Then
            TryCast(rgKiosk.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkkioskShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgKiosk.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkkioskShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgKiosk.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkkioskClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub rgKiosk_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgKiosk.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgKiosk.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgKiosk.EditIndexes.Count > 0 Or rgKiosk.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("KioskEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("KioskDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkkioskCmdItmTxt"), LinkButton).Text = "Edit Kiosk : " + DataBinder.Eval(e.Item.DataItem, "APPLICATION_NAME").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkkioskShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkkioskClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkkioskCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkkioskCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkkioskShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkkioskClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkkioskCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkkioskCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgKiosk.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbApplicationName As RadComboBox = TryCast(editItem("APPLICATION_NAME").FindControl("rcbApplicationName"), RadComboBox)
                rcbApplicationName.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgKiosk.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rcbApplicationName As RadComboBox = TryCast(editItem("APPLICATION_NAME").FindControl("rcbApplicationName"), RadComboBox)
            rcbApplicationName.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 7
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgKiosk_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgKiosk.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgKiosk_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgKiosk.ItemInserted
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

    Protected Sub rgKiosk_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgKiosk.ItemUpdated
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

    '' Dx and CPT Tab

    Protected Sub rgDXandCPT_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDXandCPT.PreRender
        If rgDXandCPT.MasterTableView.Items.Count <> 0 And rgDXandCPT.SelectedIndexes.Count = 0 And Not rgDXandCPT.MasterTableView.IsItemInserted Then
            rgDXandCPT.SelectedIndexes.Add(0)
            rgDXandCPT.MasterTableView.Items(0).Selected = True
            rgDXandCPT.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgDXandCPT.SelectedIndexes.Count = 0 Then
            rgDXCodes.Rebind()
            rgCPTCodes.Rebind()
        End If
        If rgDXandCPT.AllowFilteringByColumn Then
            TryCast(rgDXandCPT.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDxandCPTShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDXandCPT.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDxandCPTShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgDXandCPT.AllowFilteringByColumn Then
            TryCast(rgDXandCPT.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDxandCPTShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgDXandCPT.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDxandCPTShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDXandCPT.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDxandCPTClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgDXandCPT_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDXandCPT.ItemCommand
        rgDXandCPT.ClientSettings.Selecting.AllowRowSelect = True
        rgDXandCPT.ClientSettings.EnablePostBackOnRowClick = True
        If e.CommandName = "RowClick" Then
            sdsDxandCPTDesCen.SelectParameters("P_COUNSELING_CENTER_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("cbCounel"), CheckBox).Checked = True, "Y", "N")
            sdsDxandCPTDesCen.SelectParameters("P_ATHLETIC_BILLING_CENTER_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("cbAthletic"), CheckBox).Checked = True, "Y", "N")
            rgDXCodes.MasterTableView.IsItemInserted = False
            rgCPTCodes.MasterTableView.IsItemInserted = False
            If rgDXCodes.EditItems.Count > 0 Then
                rgDXCodes.EditItems(0).Edit = False
            End If
            If rgCPTCodes.EditItems.Count > 0 Then
                rgCPTCodes.EditItems(0).Edit = False
            End If
            rgDXCodes.Rebind()
            rgCPTCodes.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgDXandCPT.AllowFilteringByColumn = True
            TryCast(rgDXandCPT.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDxandCPTShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDXandCPT.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDxandCPTShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgDXandCPT.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgDXandCPT.AllowFilteringByColumn = False
            HCClearFilter(rgDXandCPT)
            TryCast(rgDXandCPT.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDxandCPTShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDXandCPT.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDxandCPTShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgDXandCPT.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgDXandCPT)
            rgDXandCPT.Rebind()
            rgDXandCPT.AllowFilteringByColumn = True
        ElseIf e.CommandName = "RebindGrid" Then
            rgDXandCPT.AllowFilteringByColumn = False
            HCClearFilter(rgDXandCPT)
            TryCast(rgDXandCPT.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDxandCPTShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDXandCPT.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDxandCPTShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgDXandCPT.Rebind()
        End If

    End Sub

    Protected Sub edsDXCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDXCodes.Inserted, edsDXCodes.Updated
        If e.Exception Is Nothing Then
            pmdxcodeid = DirectCast(e.Entity, PMGroupKioskModel.PM_CENTER_DX_CODES).PM_HC_DX_CODE_ID
        End If
    End Sub

    Protected Sub edsDXCodes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsDXCodes.Inserting
        TryCast(e.Entity, PMGroupKioskModel.PM_CENTER_DX_CODES).DX_CODE = hfDxAndCPTCode.Value
        TryCast(e.Entity, PMGroupKioskModel.PM_CENTER_DX_CODES).DESCRIPTION = hfHcDesc.Value
        TryCast(e.Entity, PMGroupKioskModel.PM_CENTER_DX_CODES).ICD_TYPE = hfICDType.Value
    End Sub

    Protected Sub edsDXCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsDXCodes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgDXCodes.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgDXCodes, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.HC_ID= " & If(rgDXandCPT.SelectedValue Is Nothing, "0", rgDXandCPT.SelectedValue)

    End Sub

    Protected Sub edsCPTCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCPTCodes.Inserted, edsCPTCodes.Updated
        If e.Exception Is Nothing Then
            pmhcprocid = DirectCast(e.Entity, PMGroupKioskModel.PM_CENTER_PROC_CODES).PM_HC_PROC_CODE_ID
        End If
    End Sub

    Protected Sub edsCPTCodes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCPTCodes.Inserting
        TryCast(e.Entity, PMGroupKioskModel.PM_CENTER_PROC_CODES).PRC_CODE = hfDxAndCPTCode.Value
        TryCast(e.Entity, PMGroupKioskModel.PM_CENTER_PROC_CODES).DESCRIPTION = hfHcDesc.Value
        TryCast(e.Entity, PMGroupKioskModel.PM_CENTER_PROC_CODES).AMA_FLAG = "Y"
        TryCast(e.Entity, PMGroupKioskModel.PM_CENTER_PROC_CODES).DISPLAY_FLAG = "Y"
    End Sub

    Protected Sub edsCPTCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCPTCodes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgCPTCodes.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgCPTCodes, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.HC_ID= " & If(rgDXandCPT.SelectedValue Is Nothing, "0", rgDXandCPT.SelectedValue)
    End Sub

    Protected Sub rgDXCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDXCodes.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgDXCodes.AllowFilteringByColumn = True
            TryCast(rgDXCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDXShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDXCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDXShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgDXCodes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgDXCodes.AllowFilteringByColumn = False
            HCClearFilter(rgDXCodes)
            TryCast(rgDXCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDXShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDXCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDXShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgDXCodes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgDXCodes)
            rgDXCodes.Rebind()
            rgDXCodes.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgDXCodes)
            rgDXCodes.AllowFilteringByColumn = False
            rgDXCodes.MasterTableView.ClearSelectedItems()
            rgDXCodes.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                pmdxcodeid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_HC_DX_CODE_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            pmdxcodeid = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgDXCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgDXCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgDXCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDXCodes.PreRender
        If rgDXCodes.AllowFilteringByColumn Then
            TryCast(rgDXCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDXShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDXCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDXShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgDXCodes.AllowFilteringByColumn Then
            TryCast(rgDXCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDXShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgDXCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDXShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDXCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDXClearFilter"), LinkButton).Visible = False
        End If

        If pmdxcodeid = "" Then
            If rgDXCodes.Items.Count > 0 And rgDXCodes.EditIndexes.Count = 0 And Not rgDXCodes.MasterTableView.IsItemInserted And rgDXCodes.SelectedIndexes.Count = 0 Then
                rgDXCodes.Items(0).Selected = True
                rgDXCodes.SelectedIndexes.Add(0)
                rgDXCodes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgDXCodes.MasterTableView.FindItemByKeyValue("PM_HC_DX_CODE_ID", Convert.ToInt32(pmdxcodeid)) IsNot Nothing Then
                rgDXCodes.MasterTableView.FindItemByKeyValue("PM_HC_DX_CODE_ID", Convert.ToInt32(pmdxcodeid)).Selected = True
            Else
                rgDXCodes.Items(0).Selected = True
                rgDXCodes.SelectedIndexes.Add(0)
            End If
        End If
    End Sub

    Protected Sub rgDXCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgDXCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgDXCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgDXCodes.EditIndexes.Count > 0 Or rgDXCodes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("DXCodeEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DxCodeDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkDXCmdItmTxt"), LinkButton).Text = " Edit DX Code : " + DataBinder.Eval(e.Item.DataItem, "DX_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkDXShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkDXClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkDXCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkDXCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkDXShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkDXClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkDXCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkDXCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgDXCodes.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbDXCode As RadComboBox = TryCast(editItem("DX_CODE").FindControl("rcbDXCode"), RadComboBox)
                rcbDXCode.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgDXCodes.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbDxHCDesc As RadTextBox = TryCast(editItem("HC_DESCRIPTION").FindControl("rtbDxHCDesc"), RadTextBox)
            rtbDxHCDesc.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgDXCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgDXCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgDXCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgDXCodes.ItemInserted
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

    Protected Sub rgDXCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgDXCodes.ItemUpdated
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

    Protected Sub rgCPTCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCPTCodes.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgCPTCodes.AllowFilteringByColumn = True
            TryCast(rgCPTCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCPTCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgCPTCodes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCPTCodes.AllowFilteringByColumn = False
            HCClearFilter(rgCPTCodes)
            TryCast(rgCPTCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCPTCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgCPTCodes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgCPTCodes)
            rgCPTCodes.Rebind()
            rgCPTCodes.AllowFilteringByColumn = True
        End If


        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgCPTCodes)
            rgCPTCodes.AllowFilteringByColumn = False
            rgCPTCodes.MasterTableView.ClearSelectedItems()
            rgCPTCodes.Rebind()
        End If
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                pmhcprocid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_HC_PROC_CODE_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            pmhcprocid = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgCPTCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgCPTCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgCPTCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCPTCodes.PreRender
        If rgCPTCodes.AllowFilteringByColumn Then
            TryCast(rgCPTCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCPTCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCPTCodes.AllowFilteringByColumn Then
            TryCast(rgCPTCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCPTCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCPTCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTClearFilter"), LinkButton).Visible = False
        End If

        If pmhcprocid = "" Then
            If rgCPTCodes.Items.Count > 0 And rgCPTCodes.EditIndexes.Count = 0 And Not rgCPTCodes.MasterTableView.IsItemInserted And rgCPTCodes.SelectedIndexes.Count = 0 Then
                rgCPTCodes.Items(0).Selected = True
                rgCPTCodes.SelectedIndexes.Add(0)
                rgCPTCodes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgCPTCodes.MasterTableView.FindItemByKeyValue("PM_HC_PROC_CODE_ID", Convert.ToInt32(pmhcprocid)) IsNot Nothing Then
                rgCPTCodes.MasterTableView.FindItemByKeyValue("PM_HC_PROC_CODE_ID", Convert.ToInt32(pmhcprocid)).Selected = True
            Else
                rgCPTCodes.Items(0).Selected = True
                rgCPTCodes.SelectedIndexes.Add(0)
            End If
        End If
    End Sub

    Protected Sub rgCPTCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCPTCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgCPTCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgCPTCodes.EditIndexes.Count > 0 Or rgCPTCodes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("CPTCodeEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("CPTCodeDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkCPTCmdItmTxt"), LinkButton).Text = " Edit CPT Code : " + DataBinder.Eval(e.Item.DataItem, "PRC_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCPTShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCPTClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCPTCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkCPTCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCPTShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCPTClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkCPTCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkCPTCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCPTCodes.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbPrcCode As RadComboBox = TryCast(editItem("PRC_CODE").FindControl("rcbPrcCode"), RadComboBox)
                rcbPrcCode.Focus()
                Dim rntbChargeAmnt As RadNumericTextBox = TryCast(editItem("CHARGE_AMOUNT").FindControl("rntbChargeAmnt"), RadNumericTextBox)
                rntbChargeAmnt.Text = "0.00"
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 12
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 13
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If


            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCPTCodes.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbModCode As RadTextBox = TryCast(editItem("MOD_CODE").FindControl("rtbModCode"), RadTextBox)
                rtbModCode.Focus()
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 12
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 13
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgCPTCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCPTCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCPTCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCPTCodes.ItemInserted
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

    Protected Sub rgCPTCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCPTCodes.ItemUpdated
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

    Protected Sub rbCopyDx_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCopyDx.Click
        If rcbDxandCPTDesCen.SelectedValue <> "" And rgDXandCPT.SelectedValue <> 0 Then
            Try

                Dim Query As String = " BEGIN " & _
                                                  " amd_sync_pkg.amd_sync_dx_codes( " & _
                                                " P_FROM_HC_ID => :P_FROM_HC_ID " & _
                                                " , P_TO_HC_ID => :P_TO_HC_ID) ;" & _
                                      " COMMIT ; " & _
                                      " END; "

                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(Query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_FROM_HC_ID", OracleType.Number, 10).Value = rgDXandCPT.SelectedValue
                cmd.Parameters.Add("P_TO_HC_ID", OracleType.Number, 10).Value = rcbDxandCPTDesCen.SelectedValue
                cmd.ExecuteNonQuery()
                rcbDxandCPTDesCen.ClearSelection()
                lblDxGrpName.Text = ""
                RadAjaxManager.GetCurrent(Me.Page).Alert("DX codes copied to destination health center")
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in copying DX Codes")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub rbCopyCPT_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCopyCPT.Click
        If rcbDxandCPTDesCen.SelectedValue <> "" And rgDXandCPT.SelectedValue <> 0 Then
            Try

                Dim Query As String = " BEGIN " & _
                                                  " amd_sync_pkg.amd_sync_proc_codes( " & _
                                                " P_FROM_HC_ID => :P_FROM_HC_ID " & _
                                                " , P_TO_HC_ID => :P_TO_HC_ID) ;" & _
                                      " COMMIT ;" & _
                                       " END; "
                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(Query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_FROM_HC_ID", OracleType.Number, 10).Value = rgDXandCPT.SelectedValue
                cmd.Parameters.Add("P_TO_HC_ID", OracleType.Number, 10).Value = rcbDxandCPTDesCen.SelectedValue
                cmd.ExecuteNonQuery()
                rcbDxandCPTDesCen.ClearSelection()
                lblDxGrpName.Text = ""
                RadAjaxManager.GetCurrent(Me.Page).Alert("CPT codes copied to destination health center")
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in copying CPT Codes")
            Finally
                cmd.Dispose()
                con.Close()
            End Try

        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetDiagnosisCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_connstr As New ConnString
        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper.Replace("'", "''")
            query = " SELECT " & _
                            " dc.dx_id " & _
                             " , dc.display_dx_code dx_code " & _
                              " , dc.description " & _
                              " , dc.icd_type " & _
                  " FROM " & _
                            " diagnosis_codes dc " & _
                " WHERE " & _
                          " ( UPPER (dc.display_dx_code) LIKE '%" & matchStr & "%' OR UPPER (dc.description) LIKE '%" & matchStr & "%')" & _
               " ORDER BY " & _
                            " dc.display_dx_code "

            Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim dadiag As New OracleDataAdapter(cmd)
            Dim dtdiag As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                dadiag.Fill(dtdiag)
                Dim i As Integer = 0
                For Each dtrow As DataRow In dtdiag.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtrow("dx_id").ToString()
                    itemData.Text = dtrow("dx_code").ToString()
                    itemData.Attributes("DxCode") = dtrow("dx_code").ToString()
                    itemData.Attributes("Description") = dtrow("description").ToString()
                    itemData.Attributes("ICDType") = dtrow("icd_type").ToString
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
                dtdiag.Dispose()
                dadiag.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Public Class ComboBoxItem
        Private _text As String
        Private _value As String

        Public Property Text() As String
            Get
                Return _text
            End Get
            Set(ByVal value As String)
                _text = value
            End Set
        End Property

        Public Property Value() As String
            Get
                Return _value
            End Get
            Set(ByVal value As String)
                _value = value
            End Set
        End Property

    End Class

    '' Counseling Tab
    Protected Sub rgCounseling_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCounseling.ItemCommand
        rgCounseling.ClientSettings.Selecting.AllowRowSelect = True
        rgCounseling.ClientSettings.EnablePostBackOnRowClick = True
        If e.CommandName = "RowClick" Then
            TryCast(ucDestinationGrp.FindControl("rcbGroup"), RadComboBox).Text = ""
            TryCast(ucDestinationGrp.FindControl("rcbGroup"), RadComboBox).ClearSelection()
            rcbDesConCen.Text = ""
            rcbDesConCen.ClearSelection()
            rcbDesConCen.Items.Clear()
            rtbDestName.Text = ""
            hfgrp.Value = ""
            rgCounselForms.Rebind()

            sdsDesConCen.SelectParameters.Item("P_COUNSEL_FLAG").DefaultValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("counseling_center_flag").ToString
            If e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("app_name").ToString <> "HEALTH CENTER" Then
                tdcounselNoteTemp.Style.Add("visibility", "")
                rgcounselNoteTemp.Rebind()
                lblDesConCen.Text = "Destination Counseling Center"
            Else
                tdcounselNoteTemp.Style.Add("visibility", "hidden")
                lblDesConCen.Text = "Destination Health Center"
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgCounseling.AllowFilteringByColumn = True
            TryCast(rgCounseling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounCenShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCounseling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounCenShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgCounseling.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCounseling.AllowFilteringByColumn = False
            HCClearFilter(rgCounseling)
            TryCast(rgCounseling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounCenShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCounseling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounCenShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgCounseling.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgCounseling)
            rgCounseling.Rebind()
            rgCounseling.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgCounseling_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCounseling.PreRender
        If rgCounseling.MasterTableView.Items.Count <> 0 And rgCounseling.SelectedIndexes.Count = 0 And Not rgCounseling.MasterTableView.IsItemInserted Then
            rgCounseling.SelectedIndexes.Add(0)
            rgCounseling.MasterTableView.Items(0).Selected = True
            rgCounseling.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgCounseling.SelectedIndexes.Count = 0 Then
            rgCounselForms.Rebind()
            rgcounselNoteTemp.Rebind()
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgCounseling.AllowFilteringByColumn Then
                TryCast(rgCounseling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounCenShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgCounseling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounCenShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgCounseling.AllowFilteringByColumn Then
                TryCast(rgCounseling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounCenShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgCounseling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounCenShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgCounseling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounCenClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub rbCoPY_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCoPY.Click
        Dim CopySuccess As String = ""
        Dim ConFormTypeId As String = ""
        Dim ConNotTempId As String = ""
        Dim ErrorMsg As New OracleParameter

        For Each item As GridDataItem In rgCounselForms.SelectedItems
            If ConFormTypeId = "" Then
                ConFormTypeId = item.GetDataKeyValue("coun_form_typ_id")
            Else
                ConFormTypeId = ConFormTypeId & "," & item.GetDataKeyValue("coun_form_typ_id")
            End If
        Next


        For Each item As GridDataItem In rgcounselNoteTemp.SelectedItems
            If ConNotTempId = "" Then
                ConNotTempId = item.GetDataKeyValue("coun_not_temp_id")
            Else
                ConNotTempId = ConNotTempId & "," & item.GetDataKeyValue("coun_not_temp_id")
            End If
        Next

        If rgCounselForms.MasterTableView.GetSelectedItems.Length <> 0 And rcbDesConCen.SelectedValue <> "" Then

            Try

                Dim Query As String = " DECLARE " & _
                                                    " l_source_coun_form_type_id 	NUMBER ; " & _
                                                    " l_source_desc			VARCHAR2(60); " & _
                                                    " l_source_disp_flag		VARCHAR2(1); " & _
                                                    " l_source_disp_seq			NUMBER ; " & _
                                                    " l_dest_coun_form_typ_id  		NUMBER ; " & _
                                                    " l_dest_coun_form_sec_id  		NUMBER ; " & _
                                                    " l_dest_coun_form_ques_id 		NUMBER ; " & _
                                                    " l_cursor	    		SYS_REFCURSOR; " & _
                                                    " l_form_cnt                    NUMBER ; " & _
                                                     " l_dup_form_names VARCHAR2(4000) := NULL ; " & _
                                    " BEGIN " & _
                         " OPEN l_cursor FOR " & _
                                        " ' SELECT " & _
                                                      " coun_form_typ_id " & _
                                                      " , description " & _
                                                      " , display_flag " & _
                                                      " , display_seq " & _
                                            " FROM " & _
                                                      " counseling_form_types " & _
                                            " WHERE " & _
                                                " coun_form_typ_id IN ( ' || :P_COUN_FORM_TYP_ID  || ') ' ; " & _
                                    " LOOP " & _
                                             " FETCH " & _
                                                         " l_cursor " & _
                                             " INTO " & _
                                                         " l_source_coun_form_type_id " & _
                                                         " , l_source_desc " & _
                                                         " , l_source_disp_flag " & _
                                                         " , l_source_disp_seq ; " & _
                                            " EXIT WHEN " & _
                                                            " l_cursor% NOTFOUND; " & _
                                            " SELECT COUNT(*) INTO l_form_cnt FROM counseling_form_types WHERE lower(description ) = lower(l_source_desc) and hc_id = :P_HC_ID ; " & _
                                            " IF l_form_cnt > 0 THEN " & _
                                            " IF l_dup_form_names IS NULL THEN " & _
                                            "   l_dup_form_names := 'Form(s) already exists -  ' || CHR(10) || l_source_desc ; " & _
                                            " ELSE " & _
                                            "   l_dup_form_names :=  l_dup_form_names || CHR(10) || l_source_desc ; " & _
                                            " END IF; " & _
                                            "   CONTINUE ;" & _
                                            " ELSE " & _
                                            " SELECT " & _
                                                     " cla_coun_form_typ_seq.NEXTVAL " & _
                                            " INTO " & _
                                                      " l_dest_coun_form_typ_id " & _
                                            " FROM  " & _
                                                      " dual ; " & _
                                            " INSERT INTO " & _
                                                            " counseling_form_types" & _
                                                     " ( " & _
                                                            " coun_form_typ_id" & _
                                                            " , description " & _
                                                            " , display_flag " & _
                                                            " , display_seq" & _
                                                            " , hc_id" & _
                                                    " ) " & _
                                         " VALUES " & _
                                                         " ( " & _
                                                                 " l_dest_coun_form_typ_id" & _
                                                                 " , l_source_desc" & _
                                                                 " , l_source_disp_flag " & _
                                                                 " , l_source_disp_seq" & _
                                                                  " , :P_HC_ID " & _
                                                          " )  ;  " & _
                            " FOR sec_rec IN " & _
                                             " ( " & _
                                                 " SELECT " & _
                                                             " coun_form_sec_id " & _
                                                             " , description " & _
                                                             " , display_flag " & _
                                                             " , display_seq" & _
                                                             ", soap_type" & _
                                                " FROM " & _
                                                           " counseling_form_sections " & _
                                                " WHERE " & _
                                                         " coun_form_typ_id = l_source_coun_form_type_id" & _
                                           " ) " & _
                                   " LOOP " & _
                                        " SELECT " & _
                                                     " cla_coun_form_sec_seq.NEXTVAL " & _
                                        " INTO " & _
                                                    " l_dest_coun_form_sec_id " & _
                                        " FROM " & _
                                                        " dual ; " & _
                                         " INSERT INTO " & _
                                                             " counseling_form_sections" & _
                                                               " ( " & _
                                                                    " coun_form_sec_id " & _
                                                                    " , description " & _
                                                                    " , display_flag " & _
                                                                    " , display_seq " & _
                                                                    " , coun_form_typ_id " & _
                                                                    " , soap_type " & _
                                                               " ) " & _
                                           " VALUES " & _
                                                           " ( " & _
                                                                    " l_dest_coun_form_sec_id " & _
                                                                    " , sec_rec.description " & _
                                                                    " , sec_rec.display_flag " & _
                                                                    " , sec_rec.display_seq " & _
                                                                    " , l_dest_coun_form_typ_id " & _
                                                                    " , sec_rec.soap_type " & _
                                                           " ) ; " & _
                                   " FOR ques_rec IN " & _
                                                    " ( " & _
                                                         " SELECT " & _
                                                                " coun_form_ques_id " & _
                                                                " , question_text " & _
                                                                " , answer_type " & _
                                                                " , gather_detail_answer_flag " & _
                                                                " , display_flag " & _
                                                                " , display_seq " & _
                                                    " FROM " & _
                                                                " counseling_form_questions " & _
                                                     " WHERE " & _
                                                               " coun_form_sec_id = sec_rec.coun_form_sec_id" & _
                                                  " )  " & _
                                      " LOOP " & _
                                                      "  SELECT " & _
                                                                 " cla_coun_form_ques_seq.NEXTVAL " & _
                                                      " INTO" & _
                                                                " l_dest_coun_form_ques_id " & _
                                                      " FROM " & _
                                                               " dual ; " & _
                                         " INSERT INTO " & _
                                                       " counseling_form_questions " & _
                                                            " ( " & _
                                                                " coun_form_ques_id" & _
                                                               " , question_text" & _
                                                               " , answer_type" & _
                                                               " , gather_detail_answer_flag " & _
                                                                " , display_flag, display_seq " & _
                                                                " , coun_form_sec_id " & _
                                                            " ) " & _
                                         " VALUES " & _
                                                            " ( " & _
                                                                " l_dest_coun_form_ques_id " & _
                                                                " , ques_rec.question_text" & _
                                                                " , ques_rec.answer_type" & _
                                                                " , ques_rec.gather_detail_answer_flag " & _
                                                                " , ques_rec.display_flag " & _
                                                                " , ques_rec.display_seq " & _
                                                                " , l_dest_coun_form_sec_id " & _
                                                                " ) ; " & _
                                     " FOR ans_rec IN (" & _
                                                        " SELECT " & _
                                                                 " description " & _
                                                                " , display_flag " & _
                                                                " , display_seq " & _
                                                        " FROM " & _
                                                                " potential_counsel_answers " & _
                                                       " WHERE " & _
                                                                " coun_form_ques_id = ques_rec.coun_form_ques_id" & _
                                                         " ) " & _
                                        " LOOP " & _
                                         " INSERT INTO" & _
                                                            " potential_counsel_answers" & _
                                                          " ( " & _
                                                                " description " & _
                                                                " , display_flag " & _
                                                                " , display_seq " & _
                                                                " , coun_form_ques_id " & _
                                                        " ) " & _
                                          " VALUES " & _
                                                        " ( " & _
                                                                " ans_rec.description" & _
                                                                " , ans_rec.display_flag" & _
                                                                " , ans_rec.display_seq" & _
                                                                " ,  l_dest_coun_form_ques_id " & _
                                                        " ) ; " & _
                                     " END LOOP ; " & _
                            " END LOOP ; " & _
                      " END LOOP ; " & _
                      " END IF ;" & _
                " END LOOP; " & _
                " CLOSE l_cursor; " & _
                " :P_MESSAGE := NVL(l_dup_form_names, 'SUCCESS') ; " & _
                " EXCEPTION " & _
                "   WHEN OTHERS THEN " & _
                "       :P_MESSAGE := 'ERROR IN SAVING FORMS - ' || SQLERRM ;" & _
                "       ROLLBACK ;" & _
                " END;  "

                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(Query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_HC_ID", OracleType.Number).Value = rcbDesConCen.SelectedValue
                cmd.Parameters.Add("P_COUN_FORM_TYP_ID", OracleType.VarChar, 4000).Value = ConFormTypeId
                ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrorMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ErrorMsg)
                cmd.ExecuteNonQuery()
                ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
                'CopySuccess = "SUCCESS"
                rcbDesConCen.ClearSelection()
                rcbDesConCen.Items.Clear()
                TryCast(ucDestinationGrp.FindControl("rcbGroup"), RadComboBox).Text = ""
                TryCast(ucDestinationGrp.FindControl("rcbGroup"), RadComboBox).ClearSelection()
                rtbDestName.Text = ""

                'lblCounGrpName.Text = ""
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in copying records")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        ElseIf rgcounselNoteTemp.MasterTableView.GetSelectedItems.Length <> 0 And rcbDesConCen.SelectedValue <> "" Then

            Try

                Dim Query As String = " DECLARE" & _
                                            " l_temp_cnt    NUMBER ; " & _
                                            " l_dup_temp    VARCHAR2(4000) ;" & _
                                            " l_cursor      SYS_REFCURSOR ; " & _
                                             " l_source_desc			VARCHAR2(255); " & _
                                             " l_source_temp_text    CLOB := EMPTY_CLOB() ; " & _
                                        " BEGIN " & _
                                            " OPEN l_cursor FOR " & _
                                                " ' SELECT " & _
                                                    " description " & _
                                                    " , template_text " & _
                                                " FROM " & _
                                                    " counseling_note_templates " & _
                                                " WHERE " & _
                                                    " coun_not_temp_id IN (' || :P_COUN_NOT_TEMP_ID || ') ' ; " & _
                                            " LOOP " & _
                                                " FETCH " & _
                                                    " l_cursor " & _
                                                " INTO " & _
                                                    "  l_source_desc " & _
                                                    " , l_source_temp_text ; " & _
                                                " EXIT WHEN l_cursor% NOTFOUND; " & _
                                                " SELECT COUNT(*) INTO l_temp_cnt FROM counseling_note_templates WHERE hc_id = :P_HC_ID AND lower(description) = lower(l_source_desc);  " & _
                                                " IF l_temp_cnt > 0 THEN " & _
                                                "   IF l_dup_temp IS NULL THEN " & _
                                                "       l_dup_temp := 'Note Template(s) already exists for - ' || CHR(10) || l_source_desc ; " & _
                                                "   ELSE " & _
                                                "       l_dup_temp := l_dup_temp || CHR(10) || l_source_desc ; " & _
                                                "   END IF ;" & _
                                                "   :P_MESSAGE := l_dup_temp ; " & _
                                                " ELSE " & _
                                                "    INSERT INTO " & _
                                                "       counseling_note_templates " & _
                                                "           ( " & _
                                                "                 description " & _
                                                "                   , template_text " & _
                                                "                   , hc_id " & _
                                                "           ) " & _
                                                "   VALUES ( " & _
                                                "       l_source_desc " & _
                                                "       , l_source_temp_text" & _
                                                "       , :P_HC_ID " & _
                                                "   ) ; " & _
                                                "   :P_MESSAGE := 'SUCCESS' ; " & _
                                                " END IF;" & _
                                            " END LOOP; " & _
                                            " EXCEPTION " & _
                                            "   WHEN OTHERS THEN " & _
                                            "       :P_MESSAGE := 'ERROR IN SAVING NOTE_TEMPLATES - ' || SQLERRM ;" & _
                                            "       ROLLBACK ;" & _
                                           " END ; "

                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(Query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_HC_ID", OracleType.Number).Value = rcbDesConCen.SelectedValue
                cmd.Parameters.Add("P_COUN_NOT_TEMP_ID", OracleType.VarChar, 60).Value = ConNotTempId
                ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrorMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ErrorMsg)
                cmd.ExecuteNonQuery()
                ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
                'CopySuccess = "SUCCESS"
                rcbDesConCen.ClearSelection()
                rcbDesConCen.Items.Clear()
                TryCast(ucDestinationGrp.FindControl("rcbGroup"), RadComboBox).Text = ""
                TryCast(ucDestinationGrp.FindControl("rcbGroup"), RadComboBox).ClearSelection()
                rtbDestName.Text = ""
                'lblCounGrpName.Text = ""
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in copying records")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        If ErrorMsg.Value = "SUCCESS" Then
            If rgCounseling.MasterTableView.Items.Item(rgCounseling.SelectedItems.Item(0).ItemIndex).GetDataKeyValue("app_name").ToString() = "COUNSEL" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("Selected records copied to Destination Counseling Center")
            ElseIf rgCounseling.MasterTableView.Items.Item(rgCounseling.SelectedItems.Item(0).ItemIndex).GetDataKeyValue("app_name").ToString() = "HEALTH CENTER" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("Selected records copied to Destination Health Center")
            End If
        Else
            RadAjaxManager.GetCurrent(Me.Page).Alert(ErrorMsg.Value.ToString)
        End If

    End Sub

    Protected Sub rgCounselForms_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCounselForms.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgCounselForms.AllowFilteringByColumn = True
            TryCast(rgCounselForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounFormShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCounselForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounFormShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgCounselForms.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCounselForms.AllowFilteringByColumn = False
            HCClearFilter(rgCounselForms)
            TryCast(rgCounselForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounFormShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCounselForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounFormShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgCounselForms.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgCounselForms)
            rgCounselForms.Rebind()
            rgCounselForms.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgCounselForms_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCounselForms.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgCounselForms.AllowFilteringByColumn Then
                TryCast(rgCounselForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounFormShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgCounselForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounFormShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgCounselForms.AllowFilteringByColumn Then
                TryCast(rgCounselForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounFormShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgCounselForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounFormShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgCounselForms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounFormClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub rgcounselNoteTemp_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgcounselNoteTemp.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgcounselNoteTemp.AllowFilteringByColumn = True
            TryCast(rgcounselNoteTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounNoteClearFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgcounselNoteTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounNoteClearFilter"), LinkButton).CommandName = "RemoveFilter"
            rgcounselNoteTemp.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgcounselNoteTemp.AllowFilteringByColumn = False
            HCClearFilter(rgcounselNoteTemp)
            TryCast(rgcounselNoteTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounNoteShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgcounselNoteTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounNoteShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgcounselNoteTemp.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgcounselNoteTemp)
            rgcounselNoteTemp.Rebind()
            rgcounselNoteTemp.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgcounselNoteTemp_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgcounselNoteTemp.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgcounselNoteTemp.AllowFilteringByColumn Then
                TryCast(rgcounselNoteTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounNoteShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgcounselNoteTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounNoteShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgcounselNoteTemp.AllowFilteringByColumn Then
                TryCast(rgcounselNoteTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounNoteShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgcounselNoteTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounNoteShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgcounselNoteTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCounNoteClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    '' Appointments Tab
    Protected Sub rgAppointments_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAppointments.ItemCommand
        rgAppointments.ClientSettings.Selecting.AllowRowSelect = True
        rgAppointments.ClientSettings.EnablePostBackOnRowClick = True
        If e.CommandName = "RowClick" Then
            sdsAPPtDescCen.SelectParameters("P_COUNSELING_CENTER_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("cbCounseling"), CheckBox).Checked = True, "Y", "N")
            sdsAPPtDescCen.SelectParameters("P_ATHLETIC_BILLING_CENTER_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("cbAthletic"), CheckBox).Checked = True, "Y", "N")
            rgAppTypes.MasterTableView.IsItemInserted = False
            rgApptReasons.MasterTableView.IsItemInserted = False
            If rgAppTypes.EditItems.Count > 0 Then
                rgAppTypes.EditItems(0).Edit = False
            End If
            If rgApptReasons.EditItems.Count > 0 Then
                rgApptReasons.EditItems(0).Edit = False
            End If
            rgAppTypes.Rebind()
            rgApptReasons.Rebind()
        End If
        If e.CommandName = "ShowFilter" Then
            rgAppointments.AllowFilteringByColumn = True
            TryCast(rgAppointments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAppointments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAppointments.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAppointments.AllowFilteringByColumn = False
            HCClearFilter(rgAppointments)
            TryCast(rgAppointments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAppointments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgAppointments.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgAppointments)
            rgAppointments.Rebind()
            rgAppointments.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgAppointments_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAppointments.PreRender
        If rgAppointments.MasterTableView.Items.Count <> 0 And rgAppointments.SelectedIndexes.Count = 0 And Not rgAppointments.MasterTableView.IsItemInserted Then
            rgAppointments.SelectedIndexes.Add(0)
            rgAppointments.MasterTableView.Items(0).Selected = True
            rgAppointments.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgAppointments.SelectedIndexes.Count = 0 Then
            rgAppTypes.Rebind()
            rgApptReasons.Rebind()
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgAppointments.AllowFilteringByColumn Then
                TryCast(rgAppointments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgAppointments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgAppointments.AllowFilteringByColumn Then
                TryCast(rgAppointments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgAppointments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgAppointments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub rgAppTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAppTypes.ItemCommand
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cbETDisplay As CheckBox = DirectCast(e.Item.FindControl("cbETDisplay"), CheckBox)
        Dim cbETAllowOnlineAppts As CheckBox = DirectCast(e.Item.FindControl("cbETAllowOnlineAppts"), CheckBox)
        Dim rcpApptColor As RadColorPicker = TryCast(e.Item.FindControl("rcpApptColor"), RadColorPicker)

        If e.CommandName = "PerformInsert" Then
            edsAppTypes.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbETDisplay.Checked = True, "Y", "N")
            edsAppTypes.InsertParameters("ALLOW_ONLINE_APPTS_FLAG").DefaultValue = IIf(cbETAllowOnlineAppts.Checked = True, "Y", "N")
            edsAppTypes.InsertParameters("COLOR_CODE").DefaultValue = ColorTranslator.ToHtml(rcpApptColor.SelectedColor)
        ElseIf e.CommandName = "Update" Then
            edsAppTypes.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbETDisplay.Checked = True, "Y", "N")
            edsAppTypes.UpdateParameters("ALLOW_ONLINE_APPTS_FLAG").DefaultValue = IIf(cbETAllowOnlineAppts.Checked = True, "Y", "N")
            edsAppTypes.UpdateParameters("COLOR_CODE").DefaultValue = ColorTranslator.ToHtml(rcpApptColor.SelectedColor)
        End If

        If e.CommandName = "ShowFilter" Then
            rgAppTypes.AllowFilteringByColumn = True
            TryCast(rgAppTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptTypeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAppTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptTypeShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAppTypes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAppTypes.AllowFilteringByColumn = False
            HCClearFilter(rgAppTypes)
            TryCast(rgAppTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptTypeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAppTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptTypeShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgAppTypes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgAppTypes)
            rgAppTypes.Rebind()
            rgAppTypes.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgAppTypes)
            rgAppTypes.AllowFilteringByColumn = False
            rgAppTypes.MasterTableView.ClearSelectedItems()
            rgAppTypes.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Appttypeid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("APPT_TYP_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Appttypeid = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgAppTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAppTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgAppTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAppTypes.PreRender

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgAppTypes.AllowFilteringByColumn Then
                TryCast(rgAppTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptTypeShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgAppTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptTypeShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgAppTypes.AllowFilteringByColumn Then
                TryCast(rgAppTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptTypeShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgAppTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptTypeShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgAppTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptTypeClearFilter"), LinkButton).Visible = False
            End If
        End If

        If Appttypeid = "" Then
            If rgAppTypes.Items.Count > 0 And rgAppTypes.EditIndexes.Count = 0 And Not rgAppTypes.MasterTableView.IsItemInserted And rgAppTypes.SelectedIndexes.Count = 0 Then
                rgAppTypes.Items(0).Selected = True
                rgAppTypes.SelectedIndexes.Add(0)
                rgAppTypes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgAppTypes.MasterTableView.FindItemByKeyValue("APPT_TYP_ID", Convert.ToInt32(Appttypeid)) IsNot Nothing Then
                rgAppTypes.MasterTableView.FindItemByKeyValue("APPT_TYP_ID", Convert.ToInt32(Appttypeid)).Selected = True
            End If
        End If

    End Sub

    Protected Sub rgAppTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAppTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgAppTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgAppTypes.EditIndexes.Count > 0 Or rgAppTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("AppTypeEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("AppTypeDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            ' Setting appointment color to the background-color for label
            If Not TryCast(e.Item.FindControl("lblApptColor"), Label) Is Nothing Then
                Dim ApptColor As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("COLOR_CODE").ToString
                TryCast(e.Item.FindControl("lblApptColor"), Label).Style.Add("Background-color", ApptColor)
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkApptTypeCmdItmTxt"), LinkButton).Text = " Edit Appointment Type : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkApptTypeShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkApptTypeClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkApptTypeCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkApptTypeCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.IsInEditMode Then
                If rgAppTypes.EditIndexes.Count > 0 And e.Item.IsInEditMode Then
                    Dim ApptColor As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("COLOR_CODE").ToString
                    TryCast(e.Item.FindControl("rcpApptColor"), RadColorPicker).SelectedColor = ColorTranslator.FromHtml(ApptColor)
                End If
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkApptTypeShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkApptTypeClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkApptTypeCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkApptTypeCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAppTypes.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbSeq"), RadNumericTextBox)
                rntbSeq.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAppTypes.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rntbSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbSeq"), RadNumericTextBox)
            rntbSeq.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 7
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 8
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub edsAppTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAppTypes.Inserted, edsAppTypes.Updated
        If e.Exception Is Nothing Then
            Appttypeid = DirectCast(e.Entity, PMGroupKioskModel.APPOINTMENT_TYPES).APPT_TYP_ID
        End If
    End Sub

    Protected Sub edsAppTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAppTypes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgAppTypes.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgAppTypes, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.HC_ID= " & If(rgAppointments.SelectedValue Is Nothing, "0", rgAppointments.SelectedValue)
    End Sub

    Protected Sub rgAppTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAppTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAppTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAppTypes.ItemInserted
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

    Protected Sub rgAppTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAppTypes.ItemUpdated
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

    Protected Sub edsApptReasons_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsApptReasons.Inserted, edsApptReasons.Updated
        If e.Exception Is Nothing Then
            Apptreasonid = DirectCast(e.Entity, PMGroupKioskModel.APPOINTMENT_REASONS).APPT_REA_ID
        End If
    End Sub

    Protected Sub edsApptReasons_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsApptReasons.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgApptReasons.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgApptReasons, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.HC_ID= " & If(rgAppointments.SelectedValue Is Nothing, "0", rgAppointments.SelectedValue)
    End Sub

    Protected Sub rgApptReasons_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgApptReasons.ItemCommand
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cbApptReaDisp As CheckBox = DirectCast(e.Item.FindControl("cbApptReaDisp"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsApptReasons.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbApptReaDisp.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsApptReasons.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbApptReaDisp.Checked = True, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgApptReasons.AllowFilteringByColumn = True
            TryCast(rgApptReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptReasonShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgApptReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptReasonShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgApptReasons.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgApptReasons.AllowFilteringByColumn = False
            HCClearFilter(rgApptReasons)
            TryCast(rgApptReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptReasonShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgApptReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptReasonShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgApptReasons.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgApptReasons)
            rgApptReasons.Rebind()
            rgApptReasons.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgApptReasons)
            rgApptReasons.AllowFilteringByColumn = False
            rgApptReasons.MasterTableView.ClearSelectedItems()
            rgApptReasons.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Apptreasonid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("APPT_REA_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Apptreasonid = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgApptReasons.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgApptReasons.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgApptReasons_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgApptReasons.PreRender

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgApptReasons.AllowFilteringByColumn Then
                TryCast(rgApptReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptReasonShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgApptReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptReasonShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgApptReasons.AllowFilteringByColumn Then
                TryCast(rgApptReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptReasonShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgApptReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptReasonShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgApptReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkApptReasonClearFilter"), LinkButton).Visible = False
            End If
        End If

        If Apptreasonid = "" Then
            If rgApptReasons.Items.Count > 0 And rgApptReasons.EditIndexes.Count = 0 And Not rgApptReasons.MasterTableView.IsItemInserted And rgApptReasons.SelectedIndexes.Count = 0 Then
                rgApptReasons.Items(0).Selected = True
                rgApptReasons.SelectedIndexes.Add(0)
                rgApptReasons.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgApptReasons.MasterTableView.FindItemByKeyValue("APPT_REA_ID", Convert.ToInt32(Apptreasonid)) IsNot Nothing Then
                rgApptReasons.MasterTableView.FindItemByKeyValue("APPT_REA_ID", Convert.ToInt32(Apptreasonid)).Selected = True
            End If
        End If
    End Sub

    Protected Sub rgApptReasons_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgApptReasons.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgApptReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgApptReasons.EditIndexes.Count > 0 Or rgApptReasons.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("ApptReaEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("ApptReaDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkApptReasonCmdItmTxt"), LinkButton).Text = " Edit Appointment Reason : " + DataBinder.Eval(e.Item.DataItem, "REASON").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkApptReasonShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkApptReasonClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkApptReasonCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkApptReasonCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkApptReasonShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkApptReasonClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkApptReasonCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkApptReasonCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgApptReasons.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rntbDispSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbDispSeq"), RadNumericTextBox)
            rntbDispSeq.Focus()
            TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 14
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 15
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If


        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgApptReasons.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rntbDispSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbDispSeq"), RadNumericTextBox)
            rntbDispSeq.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 14
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 15
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rbTypes_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbTypes.Click

        If rgAppointments.SelectedValue <> 0 And rcpAppointments.SelectedValue <> "" Then
            Try
                Dim ApptTypesCopy As String = " BEGIN " & _
                                                   " INSERT INTO " & _
                                                     " appointment_types " & _
                                                          " ( " & _
                                                          " description " & _
                                                           " , default_duration " & _
                                                           " , display_seq " & _
                                                           " , display_flag " & _
                                                           " , hc_id " & _
                                                       " ) " & _
                                             " SELECT " & _
                                                                  " description " & _
                                                          " , default_duration " & _
                                                          " , display_seq " & _
                                                          " , display_flag " & _
                                                          " , :P_TO_HC_ID " & _
                                                " FROM " & _
                                                             " appointment_types apt " & _
                                             " WHERE " & _
                                                        " hc_id = :P_FROM_HC_ID " & _
                                                        " AND display_flag = 'Y' " & _
                                                        " AND NOT EXISTS " & _
                                                                        " ( " & _
                                                                           " SELECT  " & _
                                                                                       " 1  " & _
                                                                           " FROM " & _
                                                                                   " appointment_types " & _
                                                                           " WHERE " & _
                                                                                     " hc_id = :P_TO_HC_ID " & _
                                                                                     " AND TRIM(UPPER(description)) = TRIM(UPPER(apt.description))) " & _
                                                        " ; " & _
                                                        " COMMIT ; " & _
                                                        " END; "

                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(ApptTypesCopy, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_FROM_HC_ID", OracleType.Number, 10).Value = rgAppointments.SelectedValue
                cmd.Parameters.Add("P_TO_HC_ID", OracleType.Number, 10).Value = rcpAppointments.SelectedValue
                cmd.ExecuteNonQuery()
                rcpAppointments.ClearSelection()
                lblApptGrpText.Text = ""
                RadAjaxManager.GetCurrent(Me.Page).Alert("Appointment types have been copied")
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in copying Appointment types")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

    End Sub

    Protected Sub rbReasons_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbReasons.Click
        If rgAppointments.SelectedValue <> 0 And rcpAppointments.SelectedValue <> "" Then
            Try
                Dim ApptReasons As String = " BEGIN " & _
                                                " INSERT INTO " & _
                                                             " appointment_reasons " & _
                                                             " ( " & _
                                                                      " reason " & _
                                                                     " , display_seq " & _
                                                                     " , display_flag " & _
                                                                     " , hc_id " & _
                                                             " ) " & _
                                             " SELECT " & _
                                                                " reason " & _
                                                              " , display_seq " & _
                                                              " , display_flag " & _
                                                              " , :P_TO_HC_ID " & _
                                             " FROM " & _
                                                              " appointment_reasons ar " & _
                                            " WHERE " & _
                                                              " hc_id = :P_FROM_HC_ID " & _
                                                               " AND display_flag = 'Y' " & _
                                                              " AND NOT EXISTS " & _
                                                      " ( " & _
                                                           " SELECT  " & _
                                                                       " 1  " & _
                                                          " FROM " & _
                                                                     " appointment_reasons " & _
                                                         " WHERE " & _
                                                              " hc_id = :P_TO_HC_ID " & _
                                                             " AND TRIM(UPPER(reason)) = TRIM(UPPER(ar.reason))) " & _
                                                             " ; " & _
                                         " COMMIT ; " & _
                                         " END; "
                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(ApptReasons, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_FROM_HC_ID", OracleType.Number, 10).Value = rgAppointments.SelectedValue
                cmd.Parameters.Add("P_TO_HC_ID", OracleType.Number, 10).Value = rcpAppointments.SelectedValue
                cmd.ExecuteNonQuery()
                rcpAppointments.ClearSelection()
                lblApptGrpText.Text = ""
                RadAjaxManager.GetCurrent(Me.Page).Alert("Appointment reasons have been copied")
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in copying Appointment reasons")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub rgApptReasons_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgApptReasons.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgApptReasons_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgApptReasons.ItemInserted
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

    Protected Sub rgApptReasons_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgApptReasons.ItemUpdated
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



    '' Immunization Tab

    Protected Sub edsImmunization_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsImmunization.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgImmunization.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgImmunization, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub
    Protected Sub edsImmunization_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsImmunization.Inserted, edsImmunization.Updated
        If e.Exception Is Nothing Then
            ImmunListid = DirectCast(e.Entity, PMGroupKioskModel.IMMUNIZATION_LIST).IMM_LIST_ID
        End If
    End Sub

    Protected Sub rgImmunization_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgImmunization.ItemCommand
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cbImmDisplay As CheckBox = DirectCast(e.Item.FindControl("cbImmDisplay"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsImmunization.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbImmDisplay.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsImmunization.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbImmDisplay.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ImmunListid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("IMM_LIST_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ImmunListid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgImmunization.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgImmunization.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgImmunization)
            rgImmunization.AllowFilteringByColumn = False
            rgImmunization.MasterTableView.ClearSelectedItems()
            rgImmunization.Rebind()
        End If


        If e.CommandName = "ShowFilter" Then
            rgImmunization.AllowFilteringByColumn = True
            TryCast(rgImmunization.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImmunShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgImmunization.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImmunShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgImmunization.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgImmunization.AllowFilteringByColumn = False
            HCClearFilter(rgImmunization)
            TryCast(rgImmunization.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImmunShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgImmunization.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImmunShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgImmunization.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgImmunization)
            rgImmunization.Rebind()
            rgImmunization.AllowFilteringByColumn = True
        End If
    End Sub
    Protected Sub rgImmunization_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgImmunization.PreRender
        If ImmunListid = "" Then
            If rgImmunization.Items.Count > 0 And rgImmunization.EditIndexes.Count = 0 And Not rgImmunization.MasterTableView.IsItemInserted And rgImmunization.SelectedIndexes.Count = 0 Then
                rgImmunization.Items(0).Selected = True
                rgImmunization.SelectedIndexes.Add(0)
                rgImmunization.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgImmunization.MasterTableView.FindItemByKeyValue("IMM_LIST_ID", Convert.ToInt32(ImmunListid)) IsNot Nothing Then
                rgImmunization.MasterTableView.FindItemByKeyValue("IMM_LIST_ID", Convert.ToInt32(ImmunListid)).Selected = True
            End If
        End If

        If rgImmunization.AllowFilteringByColumn Then
            TryCast(rgImmunization.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImmunShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgImmunization.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImmunShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgImmunization.AllowFilteringByColumn Then
            TryCast(rgImmunization.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImmunShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgImmunization.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImmunShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgImmunization.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImmunClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    Protected Sub rgImmunization_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgImmunization.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgImmunization.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgImmunization.EditIndexes.Count > 0 Or rgImmunization.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("ImmunEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("ImmunDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkImmunCmdItmTxt"), LinkButton).Text = "Edit Immunization : " + DataBinder.Eval(e.Item.DataItem, "SHORT_DESCRIPTION").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImmunShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImmunClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImmunCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkImmunCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImmunShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImmunClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImmunCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkImmunCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgImmunization.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbImmunization As RadTextBox = TryCast(editItem("IMM_DESCRIPTION").FindControl("rtbImmunization"), RadTextBox)
                rtbImmunization.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgImmunization.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbImmunization As RadTextBox = TryCast(editItem("IMM_DESCRIPTION").FindControl("rtbImmunization"), RadTextBox)
            rtbImmunization.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 7
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 8
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgImmunization_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgImmunization.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgImmunization_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgImmunization.ItemInserted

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

    Protected Sub rgImmunization_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgImmunization.ItemUpdated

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

    Protected Sub rbImmunCopy_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbImmunCopy.Click

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        If hfGroupId.Value <> "" And rcbGroup.SelectedValue <> "" Then
            Try
                Dim ImmunCopy As String = " DECLARE " & _
                                               " BEGIN " & _
                                  " INSERT INTO immunization_list( " & _
                                                                    " imm_description " & _
                                                                    " , cpt_code " & _
                                                                    " , cvx_code " & _
                                                                    " , short_description " & _
                                                                    " , display_flag " & _
                                                                    " , imm_comment " & _
                                                                    " , grp_id) " & _
                                                    " SELECT " & _
                                                                    " imm_description " & _
                                                                    " , cpt_code " & _
                                                                    " , cvx_code " & _
                                                                    " , short_description " & _
                                                                    " , display_flag " & _
                                                                    " , imm_comment " & _
                                                                    " , :P_DEST_GRP_ID " & _
                                                     " FROM " & _
                                                                     " immunization_list imm  " & _
                                                    " WHERE " & _
                                                                    " grp_id = :P_FROM_GROUP_ID " & _
                                                                    " AND display_flag = 'Y' " & _
                                                                    " AND NOT EXISTS " & _
                                                                        " (SELECT 1 FROM immunization_list WHERE grp_id = :P_DEST_GRP_ID " & _
                                                                        " AND TRIM(UPPER(imm_description)) = TRIM(UPPER(imm.imm_description))) " & _
                                                        " ; " & _
                                                        " COMMIT ; " & _
                                                        "END; "

                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(ImmunCopy, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = rcbGroup.SelectedValue
                cmd.Parameters.Add("P_FROM_GROUP_ID", OracleType.Number, 10).Value = hfGroupId.Value
                cmd.ExecuteNonQuery()
                rcbGroup.ClearSelection()
                rcbGroup.Text = ""
                lblImmunGrpName.Text = ""
                RadAjaxManager.GetCurrent(Me.Page).Alert("Immunizations have been copied")
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in copying Immunizations")
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If
    End Sub



    '' HPI Locations Tab

    Protected Sub edsHPILocations_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsHPILocations.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgHPILocations.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgHPILocations, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub
    Protected Sub edsHPILocations_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsHPILocations.Inserted, edsHPILocations.Updated
        If e.Exception Is Nothing Then
            HPILocid = DirectCast(e.Entity, PMGroupKioskModel.HPI_LOCATIONS).HPI_LOC_ID
        End If
    End Sub

    Protected Sub rgHPILocations_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgHPILocations.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgHPILocations.AllowFilteringByColumn = True
            TryCast(rgHPILocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgHPILocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgHPILocations.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgHPILocations.AllowFilteringByColumn = False
            HCClearFilter(rgHPILocations)
            TryCast(rgHPILocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgHPILocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgHPILocations.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgHPILocations)
            rgHPILocations.Rebind()
            rgHPILocations.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgHPILocations)
            rgHPILocations.AllowFilteringByColumn = False
            rgHPILocations.MasterTableView.ClearSelectedItems()
            rgHPILocations.Rebind()
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                HPILocid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("HPI_LOC_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            HPILocid = ""
        End If
    End Sub

    Protected Sub rgHPILocations_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgHPILocations.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgHPILocations.AllowFilteringByColumn Then
                TryCast(rgHPILocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgHPILocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgHPILocations.AllowFilteringByColumn Then
                TryCast(rgHPILocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgHPILocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgHPILocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkLocClearFilter"), LinkButton).Visible = False
            End If
        End If
        If HPILocid = "" Then
            If rgHPILocations.Items.Count > 0 And rgHPILocations.EditIndexes.Count = 0 And Not rgHPILocations.MasterTableView.IsItemInserted And rgHPILocations.SelectedIndexes.Count = 0 Then
                rgHPILocations.Items(0).Selected = True
                rgHPILocations.SelectedIndexes.Add(0)
                rgHPILocations.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgHPILocations.MasterTableView.FindItemByKeyValue("HPI_LOC_ID", Convert.ToInt32(HPILocid)) IsNot Nothing Then
                rgHPILocations.MasterTableView.FindItemByKeyValue("HPI_LOC_ID", Convert.ToInt32(HPILocid)).Selected = True
            End If
        End If

    End Sub

    Protected Sub rgHPILocations_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgHPILocations.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgHPILocations.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgHPILocations.EditIndexes.Count > 0 Or rgHPILocations.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("HPILocEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("HPILocDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkLocCmdItmTxt"), LinkButton).Text = " Edit HPI Location : " + DataBinder.Eval(e.Item.DataItem, "HPI_LOC_DESC").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkLocShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkLocClearFilter"), LinkButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkLocCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkLocCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkLocShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkLocClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkLocCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkLocCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgHPILocations.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbLocSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbLocSeq"), RadNumericTextBox)
                rntbLocSeq.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgHPILocations.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rntbLocSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbLocSeq"), RadNumericTextBox)
            rntbLocSeq.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgHPILocations_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgHPILocations.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgHPILocations_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgHPILocations.ItemInserted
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

    Protected Sub rgHPILocations_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgHPILocations.ItemUpdated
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

    Protected Sub edsHPIQualities_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsHPIQualities.Inserted, edsHPIQualities.Updated
        If e.Exception Is Nothing Then
            HPIQuaid = DirectCast(e.Entity, PMGroupKioskModel.HPI_QUALITIES).HPI_QUA_ID
        End If
    End Sub

    Protected Sub edsHPIQualities_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsHPIQualities.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgHPIQualities.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgHPIQualities, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgHPIQualities_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgHPIQualities.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgHPIQualities.AllowFilteringByColumn = True
            TryCast(rgHPIQualities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQuaShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgHPIQualities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQuaShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgHPIQualities.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgHPIQualities.AllowFilteringByColumn = False
            HCClearFilter(rgHPIQualities)
            TryCast(rgHPIQualities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQuaShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgHPIQualities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQuaShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgHPIQualities.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgHPIQualities)
            rgHPIQualities.Rebind()
            rgHPIQualities.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgHPIQualities)
            rgHPIQualities.AllowFilteringByColumn = False
            rgHPIQualities.MasterTableView.ClearSelectedItems()
            rgHPIQualities.Rebind()
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                HPIQuaid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("HPI_QUA_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            HPIQuaid = ""
        End If
    End Sub

    Protected Sub rgHPIQualities_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgHPIQualities.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgHPIQualities.AllowFilteringByColumn Then
                TryCast(rgHPIQualities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQuaShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgHPIQualities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQuaShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgHPIQualities.AllowFilteringByColumn Then
                TryCast(rgHPIQualities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQuaShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgHPIQualities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQuaShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgHPIQualities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQuaClearFilter"), LinkButton).Visible = False
            End If
        End If
        If HPIQuaid = "" Then
            If rgHPIQualities.Items.Count > 0 And rgHPIQualities.EditIndexes.Count = 0 And Not rgHPIQualities.MasterTableView.IsItemInserted And rgHPIQualities.SelectedIndexes.Count = 0 Then
                rgHPIQualities.Items(0).Selected = True
                rgHPIQualities.SelectedIndexes.Add(0)
                rgHPIQualities.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgHPIQualities.MasterTableView.FindItemByKeyValue("HPI_QUA_ID", Convert.ToInt32(HPIQuaid)) IsNot Nothing Then
                rgHPIQualities.MasterTableView.FindItemByKeyValue("HPI_QUA_ID", Convert.ToInt32(HPIQuaid)).Selected = True
            End If
        End If

    End Sub

    Protected Sub rgHPIQualities_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgHPIQualities.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgHPIQualities.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgHPIQualities.EditIndexes.Count > 0 Or rgHPIQualities.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("HPIQuaEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("HPIQuaDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkQuaCmdItmTxt"), LinkButton).Text = " Edit HPI Quality : " + DataBinder.Eval(e.Item.DataItem, "HPI_QUA_DESC").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkQuaShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkQuaClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkQuaCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkQuaCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkQuaShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkQuaClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkQuaCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkQuaCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgHPIQualities.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbQuaSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbQuaSeq"), RadNumericTextBox)
                rntbQuaSeq.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgHPIQualities.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rntbQuaSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbQuaSeq"), RadNumericTextBox)
            rntbQuaSeq.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgHPIQualities_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgHPIQualities.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgHPIQualities_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgHPIQualities.ItemInserted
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

    Protected Sub rgHPIQualities_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgHPIQualities.ItemUpdated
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

    Protected Sub edsHPISeverities_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsHPISeverities.Inserted, edsHPISeverities.Updated
        If e.Exception Is Nothing Then
            HPISevid = DirectCast(e.Entity, PMGroupKioskModel.HPI_SEVERITIES).HPI_SEV_ID
        End If
    End Sub

    Protected Sub edsHPISeverities_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsHPISeverities.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgHPISeverities.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgHPISeverities, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgHPISeverities_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgHPISeverities.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgHPISeverities.AllowFilteringByColumn = True
            TryCast(rgHPISeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSevShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgHPISeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSevShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgHPISeverities.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgHPISeverities.AllowFilteringByColumn = False
            HCClearFilter(rgHPISeverities)
            TryCast(rgHPISeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSevShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgHPISeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSevShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgHPISeverities.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgHPISeverities)
            rgHPISeverities.Rebind()
            rgHPISeverities.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgHPISeverities)
            rgHPISeverities.AllowFilteringByColumn = False
            rgHPISeverities.MasterTableView.ClearSelectedItems()
            rgHPISeverities.Rebind()
        End If
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                HPISevid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("HPI_SEV_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            HPISevid = ""
        End If
    End Sub

    Protected Sub rgHPISeverities_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgHPISeverities.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgHPISeverities.AllowFilteringByColumn Then
                TryCast(rgHPISeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSevShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgHPISeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSevShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgHPISeverities.AllowFilteringByColumn Then
                TryCast(rgHPISeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSevShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgHPISeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSevShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgHPISeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSevClearFilter"), LinkButton).Visible = False
            End If
        End If

        If HPISevid = "" Then
            If rgHPISeverities.Items.Count > 0 And rgHPISeverities.EditIndexes.Count = 0 And Not rgHPISeverities.MasterTableView.IsItemInserted And rgHPISeverities.SelectedIndexes.Count = 0 Then
                rgHPISeverities.Items(0).Selected = True
                rgHPISeverities.SelectedIndexes.Add(0)
                rgHPISeverities.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgHPISeverities.MasterTableView.FindItemByKeyValue("HPI_SEV_ID", Convert.ToInt32(HPISevid)) IsNot Nothing Then
                rgHPISeverities.MasterTableView.FindItemByKeyValue("HPI_SEV_ID", Convert.ToInt32(HPISevid)).Selected = True
            End If
        End If
    End Sub

    Protected Sub rgHPISeverities_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgHPISeverities.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgHPISeverities.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgHPISeverities.EditIndexes.Count > 0 Or rgHPISeverities.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("HPISevEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("HPISevDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkSevCmdItmTxt"), LinkButton).Text = " Edit HPI Severity : " + DataBinder.Eval(e.Item.DataItem, "HPI_SEV_DESC").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSevShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSevClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSevCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkSevCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSevShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSevClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkSevCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkSevCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgHPISeverities.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbSevSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbSevSeq"), RadNumericTextBox)
                rntbSevSeq.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgHPISeverities.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rntbSevSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbSevSeq"), RadNumericTextBox)
            rntbSevSeq.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgHPISeverities_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgHPISeverities.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgHPISeverities_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgHPISeverities.ItemInserted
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

    Protected Sub rgHPISeverities_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgHPISeverities.ItemUpdated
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

    Protected Sub edsHPIDurations_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsHPIDurations.Inserted, edsHPIDurations.Updated
        If e.Exception Is Nothing Then
            HPIDurid = DirectCast(e.Entity, PMGroupKioskModel.HPI_DURATIONS).HPI_DUR_ID
        End If
    End Sub

    Protected Sub edsHPIDurations_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsHPIDurations.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgHPIDurations.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgHPIDurations, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgHPIDurations_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgHPIDurations.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgHPIDurations.AllowFilteringByColumn = True
            TryCast(rgHPIDurations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDurShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgHPIDurations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDurShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgHPIDurations.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgHPIDurations.AllowFilteringByColumn = False
            HCClearFilter(rgHPIDurations)
            TryCast(rgHPIDurations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDurShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgHPIDurations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDurShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgHPIDurations.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgHPIDurations)
            rgHPIDurations.Rebind()
            rgHPIDurations.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgHPIDurations)
            rgHPIDurations.AllowFilteringByColumn = False
            rgHPIDurations.MasterTableView.ClearSelectedItems()
            rgHPIDurations.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                HPIDurid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("HPI_DUR_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            HPIDurid = ""
        End If
    End Sub

    Protected Sub rgHPIDurations_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgHPIDurations.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgHPIDurations.AllowFilteringByColumn Then
                TryCast(rgHPIDurations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDurShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgHPIDurations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDurShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgHPIDurations.AllowFilteringByColumn Then
                TryCast(rgHPIDurations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDurShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgHPIDurations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDurShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgHPIDurations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDurClearFilter"), LinkButton).Visible = False
            End If
        End If

        If HPIDurid = "" Then
            If rgHPIDurations.Items.Count > 0 And rgHPIDurations.EditIndexes.Count = 0 And Not rgHPIDurations.MasterTableView.IsItemInserted And rgHPIDurations.SelectedIndexes.Count = 0 Then
                rgHPIDurations.Items(0).Selected = True
                rgHPIDurations.SelectedIndexes.Add(0)
                rgHPIDurations.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgHPIDurations.MasterTableView.FindItemByKeyValue("HPI_DUR_ID", Convert.ToInt32(HPIDurid)) IsNot Nothing Then
                rgHPIDurations.MasterTableView.FindItemByKeyValue("HPI_DUR_ID", Convert.ToInt32(HPIDurid)).Selected = True
            End If
        End If
    End Sub

    Protected Sub rgHPIDurations_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgHPIDurations.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgHPIDurations.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgHPIDurations.EditIndexes.Count > 0 Or rgHPIDurations.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("HPIDurEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("HPIDurDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkDurCmdItmTxt"), LinkButton).Text = " Edit HPI Duration : " + DataBinder.Eval(e.Item.DataItem, "HPI_DUR_DESC").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkDurShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkDurClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkDurCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkDurCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkDurShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkDurClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkDurCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkDurCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgHPIDurations.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbDurSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbDurSeq"), RadNumericTextBox)
                rntbDurSeq.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgHPIDurations.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rntbDurSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbDurSeq"), RadNumericTextBox)
            rntbDurSeq.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgHPIDurations_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgHPIDurations.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgHPIDurations_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgHPIDurations.ItemInserted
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

    Protected Sub rgHPIDurations_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgHPIDurations.ItemUpdated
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

    Protected Sub edsHPITimings_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsHPITimings.Inserted, edsHPITimings.Updated
        If e.Exception Is Nothing Then
            HPITimid = DirectCast(e.Entity, PMGroupKioskModel.HPI_TIMINGS).HPI_TIMING_ID
        End If
    End Sub

    Protected Sub edsHPITimings_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsHPITimings.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgHPITimings.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgHPITimings, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgHPITimings_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgHPITimings.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgHPITimings.AllowFilteringByColumn = True
            TryCast(rgHPITimings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTimShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgHPITimings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTimShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgHPITimings.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgHPITimings.AllowFilteringByColumn = False
            HCClearFilter(rgHPITimings)
            TryCast(rgHPITimings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTimShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgHPITimings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTimShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgHPITimings.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgHPITimings)
            rgHPITimings.Rebind()
            rgHPITimings.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgHPITimings)
            rgHPITimings.AllowFilteringByColumn = False
            rgHPITimings.MasterTableView.ClearSelectedItems()
            rgHPITimings.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                HPITimid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("HPI_TIMING_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            HPITimid = ""
        End If
    End Sub

    Protected Sub rgHPITimings_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgHPITimings.PreRender

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgHPITimings.AllowFilteringByColumn Then
                TryCast(rgHPITimings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTimShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgHPITimings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTimShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgHPITimings.AllowFilteringByColumn Then
                TryCast(rgHPITimings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTimShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgHPITimings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTimShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgHPITimings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTimClearFilter"), LinkButton).Visible = False
            End If
        End If
        If HPITimid = "" Then
            If rgHPITimings.Items.Count > 0 And rgHPITimings.EditIndexes.Count = 0 And Not rgHPITimings.MasterTableView.IsItemInserted And rgHPITimings.SelectedIndexes.Count = 0 Then
                rgHPITimings.Items(0).Selected = True
                rgHPITimings.SelectedIndexes.Add(0)
                rgHPITimings.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgHPITimings.MasterTableView.FindItemByKeyValue("HPI_TIMING_ID", Convert.ToInt32(HPITimid)) IsNot Nothing Then
                rgHPITimings.MasterTableView.FindItemByKeyValue("HPI_TIMING_ID", Convert.ToInt32(HPITimid)).Selected = True
            End If
        End If
    End Sub

    Protected Sub rgHPITimings_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgHPITimings.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgHPITimings.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgHPITimings.EditIndexes.Count > 0 Or rgHPITimings.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("HPITimEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("HPITimDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkTimCmdItmTxt"), LinkButton).Text = " Edit HPI Timing : " + DataBinder.Eval(e.Item.DataItem, "HPI_TIMING_DESC").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkTimShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTimClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTimCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkTimCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTimShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTimClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkTimCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkTimCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgHPITimings.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbTimSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbTimSeq"), RadNumericTextBox)
                rntbTimSeq.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgHPITimings.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rntbTimSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbTimSeq"), RadNumericTextBox)
            rntbTimSeq.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgHPITimings_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgHPITimings.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgHPITimings_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgHPITimings.ItemInserted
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

    Protected Sub rgHPITimings_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgHPITimings.ItemUpdated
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

    Protected Sub edsHPIModiFac_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsHPIModiFac.Inserted, edsHPIModiFac.Updated
        If e.Exception Is Nothing Then
            HPIModfid = DirectCast(e.Entity, PMGroupKioskModel.HPI_MODI_FACTORS).HPI_MODI_FAC_ID
        End If
    End Sub

    Protected Sub edsHPIModiFac_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsHPIModiFac.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgHPIModiFac.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgHPIModiFac, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgHPIModiFac_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgHPIModiFac.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgHPIModiFac.AllowFilteringByColumn = True
            TryCast(rgHPIModiFac.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgHPIModiFac.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgHPIModiFac.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgHPIModiFac.AllowFilteringByColumn = False
            HCClearFilter(rgHPIModiFac)
            TryCast(rgHPIModiFac.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgHPIModiFac.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgHPIModiFac.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgHPIModiFac)
            rgHPIModiFac.Rebind()
            rgHPIModiFac.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgHPIModiFac)
            rgHPIModiFac.AllowFilteringByColumn = False
            rgHPIModiFac.MasterTableView.ClearSelectedItems()
            rgHPIModiFac.Rebind()
        End If
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                HPIModfid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("HPI_MODI_FAC_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            HPIModfid = ""
        End If
    End Sub

    Protected Sub rgHPIModiFac_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgHPIModiFac.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgHPIModiFac.AllowFilteringByColumn Then
                TryCast(rgHPIModiFac.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgHPIModiFac.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgHPIModiFac.AllowFilteringByColumn Then
                TryCast(rgHPIModiFac.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgHPIModiFac.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgHPIModiFac.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModClearFilter"), LinkButton).Visible = False
            End If
        End If
        If HPIModfid = "" Then
            If rgHPIModiFac.Items.Count > 0 And rgHPIModiFac.EditIndexes.Count = 0 And Not rgHPIModiFac.MasterTableView.IsItemInserted And rgHPIModiFac.SelectedIndexes.Count = 0 Then
                rgHPIModiFac.Items(0).Selected = True
                rgHPIModiFac.SelectedIndexes.Add(0)
                rgHPIModiFac.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgHPIModiFac.MasterTableView.FindItemByKeyValue("HPI_MODI_FAC_ID", Convert.ToInt32(HPIModfid)) IsNot Nothing Then
                rgHPIModiFac.MasterTableView.FindItemByKeyValue("HPI_MODI_FAC_ID", Convert.ToInt32(HPIModfid)).Selected = True
            End If
        End If
    End Sub

    Protected Sub rgHPIModiFac_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgHPIModiFac.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgHPIModiFac.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgHPIModiFac.EditIndexes.Count > 0 Or rgHPIModiFac.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("HPIModiFacEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("HPIModiFacDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkModCmdItmTxt"), LinkButton).Text = " Edit HPI Modifying Factor : " + DataBinder.Eval(e.Item.DataItem, "HPI_MODI_FAC_DESC").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkModShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkModClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkModCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkModCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkModShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkModClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkModCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkModCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgHPIModiFac.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbModiFacSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbModiFacSeq"), RadNumericTextBox)
                rntbModiFacSeq.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgHPIModiFac.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rntbModiFacSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbModiFacSeq"), RadNumericTextBox)
            rntbModiFacSeq.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgHPIModiFac_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgHPIModiFac.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgHPIModiFac_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgHPIModiFac.ItemInserted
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

    Protected Sub rgHPIModiFac_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgHPIModiFac.ItemUpdated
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

    Protected Sub edsAssSigns_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAssSigns.Inserted, edsAssSigns.Updated
        If e.Exception Is Nothing Then
            HPIAssid = DirectCast(e.Entity, PMGroupKioskModel.HPI_ASSOC_SIGNS).HPI_ASS_SIGN_ID
        End If
    End Sub

    Protected Sub edsAssSigns_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAssSigns.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgHPIAssSigns.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgHPIAssSigns, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgHPIAssSigns_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgHPIAssSigns.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgHPIAssSigns.AllowFilteringByColumn = True
            TryCast(rgHPIAssSigns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAssShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgHPIAssSigns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAssShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgHPIAssSigns.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgHPIAssSigns.AllowFilteringByColumn = False
            HCClearFilter(rgHPIAssSigns)
            TryCast(rgHPIAssSigns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAssShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgHPIAssSigns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAssShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgHPIAssSigns.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgHPIAssSigns)
            rgHPIAssSigns.Rebind()
            rgHPIAssSigns.AllowFilteringByColumn = True
        End If
        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgHPIAssSigns)
            rgHPIAssSigns.AllowFilteringByColumn = False
            rgHPIAssSigns.MasterTableView.ClearSelectedItems()
            rgHPIAssSigns.Rebind()
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                HPIAssid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("HPI_ASS_SIGN_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            HPIAssid = ""
        End If
    End Sub

    Protected Sub rgHPIAssSigns_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgHPIAssSigns.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgHPIAssSigns.AllowFilteringByColumn Then
                TryCast(rgHPIAssSigns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAssShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgHPIAssSigns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAssShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgHPIAssSigns.AllowFilteringByColumn Then
                TryCast(rgHPIAssSigns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAssShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgHPIAssSigns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAssShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgHPIAssSigns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAssClearFilter"), LinkButton).Visible = False
            End If
        End If
        If HPIAssid = "" Then
            If rgHPIAssSigns.Items.Count > 0 And rgHPIAssSigns.EditIndexes.Count = 0 And Not rgHPIAssSigns.MasterTableView.IsItemInserted And rgHPIAssSigns.SelectedIndexes.Count = 0 Then
                rgHPIAssSigns.Items(0).Selected = True
                rgHPIAssSigns.SelectedIndexes.Add(0)
                rgHPIAssSigns.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgHPIAssSigns.MasterTableView.FindItemByKeyValue("HPI_ASS_SIGN_ID", Convert.ToInt32(HPIAssid)) IsNot Nothing Then
                rgHPIAssSigns.MasterTableView.FindItemByKeyValue("HPI_ASS_SIGN_ID", Convert.ToInt32(HPIAssid)).Selected = True
            End If
        End If

    End Sub

    Protected Sub rgHPIAssSigns_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgHPIAssSigns.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgHPIAssSigns.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgHPIAssSigns.EditIndexes.Count > 0 Or rgHPIAssSigns.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("HPIAssSignEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("HPIAssSignsDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkAssCmdItmTxt"), LinkButton).Text = " Edit HPI Associated Sign : " + DataBinder.Eval(e.Item.DataItem, "HPI_ASS_SIGN_DESC").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAssShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAssClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAssCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkAssCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAssShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAssClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkAssCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkAssCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgHPIAssSigns.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbAssSignSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbAssSignSeq"), RadNumericTextBox)
                rntbAssSignSeq.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgHPIAssSigns.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rntbAssSignSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbAssSignSeq"), RadNumericTextBox)
            rntbAssSignSeq.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgHPIAssSigns_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgHPIAssSigns.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgHPIAssSigns_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgHPIAssSigns.ItemInserted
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

    Protected Sub rgHPIAssSigns_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgHPIAssSigns.ItemUpdated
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

    Protected Sub edsHPISevPainScales_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsHPISevPainScales.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgHPIPainScales.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgHPIPainScales, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgHPIPainScales_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgHPIPainScales.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgHPIPainScales.AllowFilteringByColumn = True
            TryCast(rgHPIPainScales.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPainShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgHPIPainScales.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPainShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgHPIPainScales.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgHPIPainScales.AllowFilteringByColumn = False
            HCClearFilter(rgHPIPainScales)
            TryCast(rgHPIPainScales.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPainShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgHPIPainScales.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPainShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgHPIPainScales.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgHPIPainScales)
            rgHPIPainScales.Rebind()
            rgHPIPainScales.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgHPIPainScales_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgHPIPainScales.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgHPIPainScales.AllowFilteringByColumn Then
                TryCast(rgHPIPainScales.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPainShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgHPIPainScales.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPainShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgHPIPainScales.AllowFilteringByColumn Then
                TryCast(rgHPIPainScales.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPainShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgHPIPainScales.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPainShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgHPIPainScales.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPainClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rbHPICopy_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbHPICopy.Click
        Dim HIPrcbGrp As RadComboBox = TryCast(ucHPIGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        If hfGroupId.Value <> "" And HIPrcbGrp.SelectedValue <> "" Then
            Try
                Dim HPICopy As String = " DECLARE " & _
                                    " BEGIN " & _
                                    " /* Copy the HPI Locations */ " & _
                                       " INSERT INTO hpi_locations( " & _
                                           " hpi_loc_desc " & _
                                           " , display_seq " & _
                                           " , grp_id) " & _
                                       " SELECT " & _
                                           " hl.hpi_loc_desc " & _
                                           " , hl.display_seq " & _
                                           " , :P_DEST_GRP_ID " & _
                                       " FROM " & _
                                           " hpi_locations hl " & _
                                       " WHERE " & _
                                           " hl.grp_id = :P_FROM_GRP_ID " & _
                                           " AND NOT EXISTS " & _
                                               " (SELECT 1 FROM hpi_locations WHERE grp_id = :P_DEST_GRP_ID AND TRIM(UPPER(hpi_loc_desc)) = TRIM(UPPER " & _
                                               " (hl.hpi_loc_desc))) ; " & _
                               " /* Copy the HPI Qualities */ " & _
                                       " INSERT INTO hpi_qualities( " & _
                                           " hpi_qua_desc " & _
                                           " , display_seq " & _
                                           " , grp_id) " & _
                                       " SELECT " & _
                                           " hq.hpi_qua_desc " & _
                                           " , hq.display_seq " & _
                                           " , :P_DEST_GRP_ID " & _
                                       " FROM " & _
                                           " hpi_qualities hq " & _
                                       " WHERE " & _
                                           " hq.grp_id = :P_FROM_GRP_ID " & _
                                           " AND NOT EXISTS " & _
                                               " (SELECT 1 FROM hpi_qualities WHERE grp_id = :P_DEST_GRP_ID AND TRIM(UPPER(hpi_qua_desc)) = TRIM(UPPER" & _
                                               " (hq.hpi_qua_desc))) ; " & _
                           " /* Copy the HPI Severities */ " & _
                                       " INSERT INTO hpi_severities( " & _
                                           " hpi_sev_desc " & _
                                           " , display_seq " & _
                                           " , grp_id) " & _
                                       " SELECT " & _
                                           " hs.hpi_sev_desc " & _
                                           " , hs.display_seq " & _
                                           " , :P_DEST_GRP_ID " & _
                                       " FROM " & _
                                           " hpi_severities hs " & _
                                       " WHERE " & _
                                           " hs.grp_id = :P_FROM_GRP_ID " & _
                                           " AND NOT EXISTS " & _
                                               " (SELECT 1 FROM hpi_severities WHERE grp_id = :P_DEST_GRP_ID AND TRIM(UPPER(hpi_sev_desc)) = TRIM(UPPER" & _
                                               " (hs.hpi_sev_desc))) ; " & _
                           " /* Copy the HPI Durations  */ " & _
                                   " INSERT INTO hpi_durations( " & _
                                       " hpi_dur_desc " & _
                                       " , display_seq " & _
                                       " , grp_id) " & _
                                   " SELECT " & _
                                       " hd.hpi_dur_desc " & _
                                       " , hd.display_seq " & _
                                       " , :P_DEST_GRP_ID " & _
                                   " FROM " & _
                                       " hpi_durations hd " & _
                                   " WHERE  " & _
                                       " hd.grp_id = :P_FROM_GRP_ID " & _
                                       " AND NOT EXISTS " & _
                                           " (SELECT 1 FROM hpi_durations WHERE grp_id = :P_DEST_GRP_ID AND TRIM(UPPER(hpi_dur_desc)) = TRIM(UPPER" & _
                                           " (hd.hpi_dur_desc))) ; " & _
                          " /* Copy the HPI Timings  */ " & _
                               " INSERT INTO hpi_timings( " & _
                                   " hpi_timing_desc  " & _
                                   " , display_seq " & _
                                   " , grp_id) " & _
                               " SELECT " & _
                                   " ht.hpi_timing_desc " & _
                                   " , ht.display_seq " & _
                                   " , :P_DEST_GRP_ID " & _
                               " FROM " & _
                                   " hpi_timings ht " & _
                               " WHERE " & _
                                   " ht.grp_id = :P_FROM_GRP_ID " & _
                                   " AND NOT EXISTS " & _
                                       " (SELECT 1 FROM hpi_timings WHERE grp_id = :P_DEST_GRP_ID AND TRIM(UPPER(hpi_timing_desc)) = TRIM(UPPER" & _
                                       " (ht.hpi_timing_desc))) ; " & _
                       " /* Copy the HPI Modifying Factors */ " & _
                               " INSERT INTO hpi_modi_factors( " & _
                                   " hpi_modi_fac_desc " & _
                                   " , display_seq " & _
                                   " , grp_id) " & _
                               " SELECT " & _
                                   " hmf.hpi_modi_fac_desc " & _
                                   " , hmf.display_seq " & _
                                   " , :P_DEST_GRP_ID " & _
                               " FROM " & _
                                   " hpi_modi_factors hmf " & _
                               " WHERE " & _
                                   " hmf.grp_id = :P_FROM_GRP_ID " & _
                                   " AND NOT EXISTS " & _
                                       " (SELECT 1 FROM hpi_modi_factors WHERE grp_id = :P_DEST_GRP_ID AND TRIM(UPPER(hpi_modi_fac_desc)) = TRIM(UPPER" & _
                                       " (hmf.hpi_modi_fac_desc))) ; " & _
                   " /* Copy the HPI Association Signs */ " & _
                           " INSERT INTO hpi_assoc_signs( " & _
                               " hpi_ass_sign_desc " & _
                               " , display_seq " & _
                               " , grp_id) " & _
                           " SELECT " & _
                               " has.hpi_ass_sign_desc " & _
                               " , has.display_seq " & _
                               " , :P_DEST_GRP_ID" & _
                           " FROM " & _
                               " hpi_assoc_signs has " & _
                           " WHERE " & _
                               " has.grp_id = :P_FROM_GRP_ID " & _
                               " AND NOT EXISTS " & _
                                   " (SELECT 1 FROM hpi_assoc_signs WHERE grp_id = :P_DEST_GRP_ID AND TRIM(UPPER(hpi_ass_sign_desc)) = TRIM(UPPER" & _
                                   " (has.hpi_ass_sign_desc))) ; " & _
               " /* Copy the HPI Severity Pain Scales */ " & _
                           " INSERT INTO hpi_sev_pain_scales( " & _
                               " hpi_sev_pai_sca_desc " & _
                               " , display_seq " & _
                               " , grp_id) " & _
                           " SELECT " & _
                               " hsps.hpi_sev_pai_sca_desc " & _
                               " , hsps.display_seq " & _
                               " , :P_DEST_GRP_ID " & _
                           " FROM " & _
                               " hpi_sev_pain_scales hsps " & _
                          "  WHERE " & _
                               " hsps.grp_id = :P_FROM_GRP_ID " & _
                               " AND NOT EXISTS " & _
                                   " (SELECT 1 FROM hpi_sev_pain_scales WHERE grp_id = :P_DEST_GRP_ID  " & _
                                       " AND TRIM(UPPER(hpi_sev_pai_sca_desc)) = TRIM(UPPER(hsps.hpi_sev_pai_sca_desc))) ;   " & _
               " COMMIT ; " & _
               " END; "

                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(HPICopy, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = HIPrcbGrp.SelectedValue
                cmd.Parameters.Add("P_FROM_GRP_ID", OracleType.Number, 10).Value = hfGroupId.Value
                cmd.ExecuteNonQuery()
                HIPrcbGrp.ClearSelection()
                HIPrcbGrp.Text = ""
                lblHPIGrpNameText.Text = ""
                RadAjaxManager.GetCurrent(Me.Page).Alert("HPI lists have been copied")
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in Copying HPI lists")
            Finally
                cmd.Dispose()
                con.Close()
            End Try

        End If
    End Sub



    '' Surgery List Tab
    Protected Sub edsSurgeryList_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSurgeryList.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgSurgeryList.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgSurgeryList, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub edsSurgTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSurgTypes.Inserted, edsSurgTypes.Updated
        If e.Exception Is Nothing Then
            surglistid = DirectCast(e.Entity, PMGroupKioskModel.SURGERY_TYPES).SURG_TYP_ID
        End If
    End Sub

    Protected Sub edsSurgTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSurgTypes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgSurgTypes.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgSurgTypes, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub
    Protected Sub edsSurgeryList_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSurgeryList.Inserted, edsSurgeryList.Updated
        If e.Exception Is Nothing Then
            surglistid = DirectCast(e.Entity, PMGroupKioskModel.SURGERY_LIST).SURG_LIST_ID
        End If
    End Sub

    Protected Sub rgSurgeryList_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSurgeryList.ItemCommand
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cbSurgListDisp As CheckBox = DirectCast(e.Item.FindControl("cbSurgListDisp"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsSurgeryList.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbSurgListDisp.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsSurgeryList.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbSurgListDisp.Checked = True, "Y", "N")
        End If


        If e.CommandName = "ShowFilter" Then
            rgSurgeryList.AllowFilteringByColumn = True
            TryCast(rgSurgeryList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkListShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSurgeryList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkListShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgSurgeryList.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSurgeryList.AllowFilteringByColumn = False
            HCClearFilter(rgSurgeryList)
            TryCast(rgSurgeryList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkListShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSurgeryList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkListShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgSurgeryList.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgSurgeryList)
            rgSurgeryList.Rebind()
            rgSurgeryList.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgSurgeryList)
            rgSurgeryList.AllowFilteringByColumn = False
            rgSurgeryList.MasterTableView.ClearSelectedItems()
            rgSurgeryList.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                surglistid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SURG_LIST_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            surglistid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgSurgeryList.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgSurgeryList.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgSurgeryList_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSurgeryList.PreRender

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgSurgeryList.AllowFilteringByColumn Then
                TryCast(rgSurgeryList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkListShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgSurgeryList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkListShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgSurgeryList.AllowFilteringByColumn Then
                TryCast(rgSurgeryList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkListShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgSurgeryList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkListShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgSurgeryList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkListClearFilter"), LinkButton).Visible = False
            End If
        End If

        If surglistid = "" Then
            If rgSurgeryList.Items.Count > 0 And rgSurgeryList.EditIndexes.Count = 0 And Not rgSurgeryList.MasterTableView.IsItemInserted And rgSurgeryList.SelectedIndexes.Count = 0 Then
                rgSurgeryList.Items(0).Selected = True
                rgSurgeryList.SelectedIndexes.Add(0)
                rgSurgeryList.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgSurgeryList.MasterTableView.FindItemByKeyValue("SURG_LIST_ID", Convert.ToInt32(surglistid)) IsNot Nothing Then
                rgSurgeryList.MasterTableView.FindItemByKeyValue("SURG_LIST_ID", Convert.ToInt32(surglistid)).Selected = True
            End If

        End If
    End Sub

    Protected Sub rgSurgeryList_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSurgeryList.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgSurgeryList.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgSurgeryList.EditIndexes.Count > 0 Or rgSurgeryList.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("SurgListEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("SurgListDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkListCmdItmTxt"), LinkButton).Text = " Edit Surgery List : " + DataBinder.Eval(e.Item.DataItem, "SURGERY").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkListShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkListClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkListCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkListCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkListShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkListClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkListCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkListCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSurgeryList.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbSurgery As RadTextBox = TryCast(editItem("SURGERY").FindControl("rtbSurgery"), RadTextBox)
                rtbSurgery.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSurgeryList.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbSurgery As RadTextBox = TryCast(editItem("SURGERY").FindControl("rtbSurgery"), RadTextBox)
            rtbSurgery.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgSurgeryList_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSurgeryList.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSurgeryList_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSurgeryList.ItemInserted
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

    Protected Sub rgSurgeryList_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSurgeryList.ItemUpdated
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

    Protected Sub rgSurgTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSurgTypes.ItemCommand
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cbSurgTypeDisp As CheckBox = DirectCast(e.Item.FindControl("cbSurgTypeDisp"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsSurgTypes.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbSurgTypeDisp.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsSurgTypes.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbSurgTypeDisp.Checked = True, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgSurgTypes.AllowFilteringByColumn = True
            TryCast(rgSurgTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTypeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSurgTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTypeShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgSurgTypes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSurgTypes.AllowFilteringByColumn = False
            HCClearFilter(rgSurgTypes)
            TryCast(rgSurgTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTypeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSurgTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTypeShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgSurgTypes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgSurgTypes)
            rgSurgTypes.Rebind()
            rgSurgTypes.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgSurgTypes)
            rgSurgTypes.AllowFilteringByColumn = False
            rgSurgTypes.MasterTableView.ClearSelectedItems()
            rgSurgTypes.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                surgtypeid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SURG_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            surgtypeid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgSurgTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgSurgTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgSurgTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSurgTypes.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgSurgTypes.AllowFilteringByColumn Then
                TryCast(rgSurgTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTypeShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgSurgTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTypeShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgSurgTypes.AllowFilteringByColumn Then
                TryCast(rgSurgTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTypeShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgSurgTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTypeShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgSurgTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTypeClearFilter"), LinkButton).Visible = False
            End If
        End If
        If surgtypeid = "" Then
            If rgSurgTypes.Items.Count > 0 And rgSurgTypes.EditIndexes.Count = 0 And Not rgSurgTypes.MasterTableView.IsItemInserted And rgSurgTypes.SelectedIndexes.Count = 0 Then
                rgSurgTypes.Items(0).Selected = True
                rgSurgTypes.SelectedIndexes.Add(0)
                rgSurgTypes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgSurgTypes.MasterTableView.FindItemByKeyValue("SURG_TYP_ID", Convert.ToInt32(surgtypeid)) IsNot Nothing Then
                rgSurgTypes.MasterTableView.FindItemByKeyValue("SURG_TYP_ID", Convert.ToInt32(surgtypeid)).Selected = True
            End If

        End If

    End Sub

    Protected Sub rgSurgTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSurgTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgSurgTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgSurgTypes.EditIndexes.Count > 0 Or rgSurgTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("SurgTypeEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("SurgTypeDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkTypeCmdItmTxt"), LinkButton).Text = " Edit Surgery Type : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTypeShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTypeClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTypeCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkTypeCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTypeShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTypeClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkTypeCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkTypeCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSurgTypes.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbSurgDesc As RadTextBox = TryCast(editItem("DESCRIPTION").FindControl("rtbSurgDesc"), RadTextBox)
                rtbSurgDesc.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSurgTypes.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbSurgDesc As RadTextBox = TryCast(editItem("DESCRIPTION").FindControl("rtbSurgDesc"), RadTextBox)
            rtbSurgDesc.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgSurgTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSurgTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSurgTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSurgTypes.ItemInserted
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

    Protected Sub rgSurgTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSurgTypes.ItemUpdated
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

    Protected Sub rbSurgCopy_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSurgCopy.Click
        Dim SurgrcbGrp As RadComboBox = TryCast(UcSurgeryListGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        If hfGroupId.Value <> "" And SurgrcbGrp.SelectedValue <> "" Then
            Try
                Dim SurgeryListCopy As String = " DECLARE " & _
                                                    " BEGIN " & _
                                                     " /* Copy the surgery list */ " & _
                                                         " INSERT INTO surgery_list( " & _
                                                                            " surgery " & _
                                                                            " , display_flag " & _
                                                                            " , grp_id) " & _
                                                                        " SELECT " & _
                                                                            " surgery " & _
                                                                            " , display_flag " & _
                                                                            " , :P_DEST_GRP_ID " & _
                                                                        " FROM " & _
                                                                            " surgery_list sl " & _
                                                                        " WHERE " & _
                                                                            " grp_id = :P_FROM_GRP_ID " & _
                                                                            " AND display_flag = 'Y' " & _
                                                                            " AND NOT EXISTS " & _
                                                                                " (SELECT 1 FROM surgery_list WHERE grp_id = :P_DEST_GRP_ID  " & _
                                                                                        " AND TRIM(UPPER(surgery)) = TRIM(UPPER(sl.surgery))) " & _
                                                                            " ; " & _
                                                     " /* Copy surgery types */ " & _
                                                                    " INSERT INTO surgery_types( " & _
                                                                        " description " & _
                                                                        " , display_flag " & _
                                                                        " , grp_id) " & _
                                                                    " SELECT " & _
                                                                        " description " & _
                                                                        " , display_flag " & _
                                                                        " , :P_DEST_GRP_ID  " & _
                                                                    " FROM " & _
                                                                        " surgery_types st " & _
                                                                    " WHERE " & _
                                                                        " grp_id = :P_FROM_GRP_ID  " & _
                                                                        " AND display_flag = 'Y' " & _
                                                                        " AND NOT EXISTS " & _
                                                                            " (SELECT 1 FROM surgery_types WHERE grp_id = :P_DEST_GRP_ID " & _
                                                                                    " AND TRIM(UPPER(description)) = TRIM(UPPER(st.description))) " & _
                                                                        " ; " & _
                                                         " COMMIT ; " & _
                                                 " END; "


                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(SurgeryListCopy, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = SurgrcbGrp.SelectedValue
                cmd.Parameters.Add("P_FROM_GRP_ID", OracleType.Number, 10).Value = hfGroupId.Value
                cmd.ExecuteNonQuery()
                SurgrcbGrp.ClearSelection()
                SurgrcbGrp.Text = ""
                lblSurgGrpName.Text = ""
                RadAjaxManager.GetCurrent(Me.Page).Alert("Surgery Lists and Types have been copied")
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in Copying Surgery Lists and Types")
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If
    End Sub

    '' Examination Tab

    Protected Sub rgExamination_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgExamination.ItemCommand
        rgExamination.ClientSettings.Selecting.AllowRowSelect = True
        rgExamination.ClientSettings.EnablePostBackOnRowClick = True
        If e.CommandName = "RowClick" Then
            rgExamAreas.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgExamination.AllowFilteringByColumn = True
            TryCast(rgExamination.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExamShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgExamination.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExamShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgExamination.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgExamination.AllowFilteringByColumn = False
            HCClearFilter(rgExamination)
            TryCast(rgExamination.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExamShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgExamination.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExamShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgExamination.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgExamination)
            rgExamination.Rebind()
            rgExamination.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgExamination_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgExamination.PreRender
        If rgExamination.MasterTableView.Items.Count <> 0 And rgExamination.SelectedIndexes.Count = 0 And Not rgExamination.MasterTableView.IsItemInserted Then
            rgExamination.SelectedIndexes.Add(0)
            rgExamination.MasterTableView.Items(0).Selected = True
            rgExamination.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgExamination.SelectedIndexes.Count = 0 Then
            rgExamAreas.Rebind()
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgExamination.AllowFilteringByColumn Then
                TryCast(rgExamination.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExamShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgExamination.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExamShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgExamination.AllowFilteringByColumn Then
                TryCast(rgExamination.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExamShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgExamination.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExamShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgExamination.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExamClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub rgExamAreas_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgExamAreas.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgExamAreas.AllowFilteringByColumn = True
            TryCast(rgExamAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAreaShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgExamAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAreaShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgExamAreas.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgExamAreas.AllowFilteringByColumn = False
            HCClearFilter(rgExamAreas)
            TryCast(rgExamAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAreaShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgExamAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAreaShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgExamAreas.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgExamAreas)
            rgExamAreas.Rebind()
            rgExamAreas.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgExamAreas_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgExamAreas.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgExamAreas.AllowFilteringByColumn Then
                TryCast(rgExamAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAreaShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgExamAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAreaShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgExamAreas.AllowFilteringByColumn Then
                TryCast(rgExamAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAreaShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgExamAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAreaShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgExamAreas.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAreaClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub rbExamCopy_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbExamCopy.Click
        Dim ExamrcbGrp As RadComboBox = TryCast(UcExaminationGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        If hfGroupId.Value <> "" And ExamrcbGrp.SelectedValue <> "" Then
            Try
                Dim ExamAreaCopy As String = " DECLARE " & _
                                             " BEGIN " & _
                                          " /* Copy the exam areas */ " & _
                                        " INSERT INTO physical_exam_areas( " & _
                                            " description " & _
                                            " , display_flag " & _
                                            " , display_seq " & _
                                            " , other_area_flag " & _
                                            " , phy_exam_sec_id " & _
                                            " , gender " & _
                                            " , dep_on_mus_skel_selection_flag " & _
                                            " , gyn_area_flag " & _
                                            " , system_generated_flag " & _
                                            " , grp_id) " & _
                                        " SELECT " & _
                                            " description " & _
                                            " , display_flag " & _
                                            " , display_seq " & _
                                            " , other_area_flag " & _
                                            " , phy_exam_sec_id " & _
                                            " , gender " & _
                                            " , dep_on_mus_skel_selection_flag " & _
                                            " , gyn_area_flag " & _
                                            " , system_generated_flag " & _
                                            " , :P_DEST_GRP_ID " & _
                                        " FROM " & _
                                            " physical_exam_areas pea " & _
                                        " WHERE " & _
                                            " grp_id = :P_FROM_GRP_ID " & _
                                            " AND display_flag = 'Y' " & _
                                            " AND NOT EXISTS " & _
                                                " (SELECT 1 FROM physical_exam_areas  " & _
                                                    " WHERE grp_id = :P_DEST_GRP_ID " & _
                                                        " AND TRIM(UPPER(description)) =  " & _
                                                    " TRIM(UPPER(pea.description))) " & _
                                            " ; " & _
                                            " COMMIT ; " & _
                                            " END; "

                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(ExamAreaCopy, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = ExamrcbGrp.SelectedValue
                cmd.Parameters.Add("P_FROM_GRP_ID", OracleType.Number, 10).Value = hfGroupId.Value
                cmd.ExecuteNonQuery()
                ExamrcbGrp.ClearSelection()
                ExamrcbGrp.Text = ""
                lblExamGrp.Text = ""
                RadAjaxManager.GetCurrent(Me.Page).Alert("Exam areas have been copied")
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in Copying Exam areas")
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If


    End Sub

    '' ROS Tab

    Protected Sub rgROS_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgROS.ItemCommand
        rgROS.ClientSettings.Selecting.AllowRowSelect = True
        rgROS.ClientSettings.EnablePostBackOnRowClick = True
        If e.CommandName = "RowClick" Then
            rgROSCond.MasterTableView.IsItemInserted = False
            If rgROSCond.EditItems.Count > 0 Then
                rgROSCond.EditItems(0).Edit = False
            End If
            sysconid = ""
            rgROSCond.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgROS.AllowFilteringByColumn = True
            TryCast(rgROS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkROSShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgROS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkROSShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgROS.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgROS.AllowFilteringByColumn = False
            HCClearFilter(rgROS)
            TryCast(rgROS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkROSShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgROS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkROSShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgROS.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgROS)
            rgROS.Rebind()
            rgROS.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgROS_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgROS.PreRender
        If rgROS.MasterTableView.Items.Count <> 0 And rgROS.SelectedIndexes.Count = 0 And Not rgROS.MasterTableView.IsItemInserted Then
            rgROS.SelectedIndexes.Add(0)
            rgROS.MasterTableView.Items(0).Selected = True
            rgROS.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgROS.SelectedIndexes.Count = 0 Then
            rgROSCond.Rebind()
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgROS.AllowFilteringByColumn Then
                TryCast(rgROS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkROSShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgROS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkROSShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgROS.AllowFilteringByColumn Then
                TryCast(rgROS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkROSShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgROS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkROSShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgROS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkROSClearFilter"), LinkButton).Visible = False
            End If
        End If


    End Sub

    Protected Sub rgROSCond_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgROSCond.ItemCommand
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cbROSCondOtherFlag As CheckBox = DirectCast(e.Item.FindControl("cbROSCondOtherFlag"), CheckBox)
        Dim cbROSCondDispFlag As CheckBox = DirectCast(e.Item.FindControl("cbROSCondDispFlag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsROSConditions.InsertParameters("OTHER_FLAG").DefaultValue = IIf(cbROSCondOtherFlag.Checked = True, "Y", "N")
            edsROSConditions.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbROSCondDispFlag.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsROSConditions.UpdateParameters("OTHER_FLAG").DefaultValue = IIf(cbROSCondOtherFlag.Checked = True, "Y", "N")
            edsROSConditions.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbROSCondDispFlag.Checked = True, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgROSCond.AllowFilteringByColumn = True
            TryCast(rgROSCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCondShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgROSCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCondShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgROSCond.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgROSCond.AllowFilteringByColumn = False
            HCClearFilter(rgROSCond)
            TryCast(rgROSCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCondShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgROSCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCondShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgROSCond.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgROSCond)
            rgROSCond.Rebind()
            rgROSCond.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgROSCond)
            rgROSCond.AllowFilteringByColumn = False
            rgROSCond.MasterTableView.ClearSelectedItems()
            rgROSCond.Rebind()
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                sysconid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SYS_CON_ID").ToString()
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            sysconid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "Yes"
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgROSCond.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgROSCond.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgROSCond_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgROSCond.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgROSCond.AllowFilteringByColumn Then
                TryCast(rgROSCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCondShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgROSCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCondShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgROSCond.AllowFilteringByColumn Then
                TryCast(rgROSCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCondShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgROSCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCondShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgROSCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCondClearFilter"), LinkButton).Visible = False
            End If
        End If
        If sysconid = "" Then
            If rgROSCond.Items.Count > 0 And rgROSCond.EditIndexes.Count = 0 And rgROSCond.SelectedIndexes.Count = 0 And Not rgROSCond.MasterTableView.IsItemInserted Then
                rgROSCond.SelectedIndexes.Add(0)
                rgROSCond.MasterTableView.Items(0).Selected = True
                rgROSCond.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgROSCond.MasterTableView.FindItemByKeyValue("SYS_CON_ID", Convert.ToInt32(sysconid)) IsNot Nothing Then
                rgROSCond.MasterTableView.FindItemByKeyValue("SYS_CON_ID", Convert.ToInt32(sysconid)).Selected = True
            End If
        End If
    End Sub

    Protected Sub rgROSCond_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgROSCond.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgROSCond.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgROSCond.EditIndexes.Count > 0 Or rgROSCond.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("ROSCondEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("ROSCondDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkCondCmdItmTxt"), LinkButton).Text = " Edit ROS Condition : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCondShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCondClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCondCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkCondCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCondShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCondClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkCondCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkCondCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgROSCond.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbROSCondDesc As RadTextBox = TryCast(editItem("DESCRIPTION").FindControl("rtbROSCondDesc"), RadTextBox)
                rtbROSCondDesc.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgROSCond.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbROSCondDesc As RadTextBox = TryCast(editItem("DESCRIPTION").FindControl("rtbROSCondDesc"), RadTextBox)
            rtbROSCondDesc.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 6
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgROSCond_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgROSCond.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgROSCond_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgROSCond.ItemInserted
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

    Protected Sub rgROSCond_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgROSCond.ItemUpdated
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

    Protected Sub edsROSConditions_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsROSConditions.Inserted, edsROSConditions.Updated
        If e.Exception Is Nothing Then
            sysconid = DirectCast(e.Entity, PMGroupExaminationModel.SYSTEM_CONDITIONS).SYS_CON_ID
        End If
    End Sub

    Protected Sub edsROSConditions_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsROSConditions.Inserting
        TryCast(e.Entity, PMGroupExaminationModel.SYSTEM_CONDITIONS).SYS_SEC_ID = rgROS.SelectedValue
    End Sub

    Protected Sub edsROSConditions_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsROSConditions.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgROSCond.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgROSCond, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value) & " AND it.SYS_SEC_ID= " & If(rgROS.SelectedValue Is Nothing, "0", rgROS.SelectedValue)
    End Sub

    Protected Sub rtbROSCopy_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rtbROSCopy.Click
        Dim ROSrcbGrp As RadComboBox = TryCast(UcROSGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        If hfGroupId.Value <> "" And ROSrcbGrp.SelectedValue <> "" Then

            Try
                Dim ROSCopy As String = " DECLARE " & _
                                        " BEGIN " & _
                                             " /* Copy the ROS Conditions */ " & _
                                                " INSERT INTO system_conditions( " & _
                                                    " description " & _
                                                    " , display_seq " & _
                                                    " , display_flag " & _
                                                    " , sys_sec_id " & _
                                                    " , other_flag " & _
                                                    " , system_generated_flag " & _
                                                    " , grp_id) " & _
                                                " SELECT " & _
                                                    " description " & _
                                                    " , display_seq " & _
                                                    " , display_flag " & _
                                                    " , sys_sec_id " & _
                                                    " , other_flag " & _
                                                    " , system_generated_flag " & _
                                                    " , :P_DEST_GRP_ID " & _
                                                " FROM " & _
                                                    " system_conditions sc " & _
                                                " WHERE " & _
                                                    " grp_id = :P_FROM_GRP_ID " & _
                                                    " AND display_flag = 'Y' " & _
                                                    " AND NOT EXISTS " & _
                                                        " (SELECT 1 FROM system_conditions WHERE grp_id = :P_DEST_GRP_ID AND TRIM(UPPER(description)) =  " & _
                                                            " TRIM(UPPER(sc.description))) " & _
                                                    " ; " & _
                                   " COMMIT ; " & _
                                   " END; "

                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(ROSCopy, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = ROSrcbGrp.SelectedValue
                cmd.Parameters.Add("P_FROM_GRP_ID", OracleType.Number, 10).Value = hfGroupId.Value
                cmd.ExecuteNonQuery()
                ROSrcbGrp.ClearSelection()
                ROSrcbGrp.Text = ""
                lblROSGrpNNameText.Text = ""
                RadAjaxManager.GetCurrent(Me.Page).Alert("ROS Conditions have been copied")
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in Copying ROS Conditions")
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If
    End Sub

    '' Family History Tab

    Protected Sub rgFamHis_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFamHis.ItemCommand
        Dim cbFamHisStuFlag As CheckBox = DirectCast(e.Item.FindControl("cbFamHisStuFlag"), CheckBox)
        Dim cbFamHisDisFlag As CheckBox = DirectCast(e.Item.FindControl("cbFamHisDisFlag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsFamHistory.InsertParameters("SHOW_TO_STUDENT_FLAG").DefaultValue = IIf(cbFamHisStuFlag.Checked = True, "Y", "N")
            edsFamHistory.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbFamHisDisFlag.Checked = True, "Y", "N")
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgFamHis.ClientSettings.Selecting.AllowRowSelect = False
            rgFamHis.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgFamHis.ClientSettings.Selecting.AllowRowSelect = True
            rgFamHis.ClientSettings.EnablePostBackOnRowClick = True
        End If

        'If e.CommandName = "InitInsert" Then
        '    rgFamHis.MasterTableView.ClearSelectedItems()
        '    rgFamHisCond.Rebind()
        'End If

        If e.CommandName = "RowClick" Then
            rgFamHisCond.MasterTableView.IsItemInserted = False
            If rgFamHisCond.EditItems.Count > 0 Then
                rgFamHisCond.EditItems(0).Edit = False
            End If
            rgFamHisCond.Rebind()
            famhissecid = ""
            famhiscondid = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgFamHis.AllowFilteringByColumn = True
            TryCast(rgFamHis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamHisShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFamHis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamHisShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgFamHis.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgFamHis.AllowFilteringByColumn = False
            HCClearFilter(rgFamHis)
            TryCast(rgFamHis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamHisShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFamHis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamHisShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgFamHis.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgFamHis)
            rgFamHis.Rebind()
            rgFamHis.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgFamHis)
            rgFamHis.AllowFilteringByColumn = False
            rgFamHis.MasterTableView.ClearSelectedItems()
            rgFamHis.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                famhissecid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("FAM_HIS_SEC_ID").ToString()
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            famhissecid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "Yes"
        End If
    End Sub

    Protected Sub rgFamHis_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgFamHis.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgFamHis.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgFamHis.EditIndexes.Count > 0 Or rgFamHis.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("FamHisEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("FamHisDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If rgFamHis.MasterTableView.IsItemInserted = False And e.Item.IsInEditMode = False Then
                rgFamHis.MasterTableView.GetColumn("FamHisEditCmdClmn").Visible = False
            End If

            '' hide add button and show edited field

            If e.Item.OwnerTableView.IsItemInserted Then
                rgFamHis.MasterTableView.GetColumn("FamHisEditCmdClmn").Visible = True
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkFamHisShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkFamHisClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkFamHisCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkFamHisCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgFamHis.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbFamHisDesc As RadTextBox = TryCast(editItem("DESCRIPTION").FindControl("rtbFamHisDesc"), RadTextBox)
                Dim rntbFamHisSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbFamHisSeq"), RadNumericTextBox)
                rtbFamHisDesc.Focus()
                rntbFamHisSeq.Value = "0"
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgFamHis_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgFamHis.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgFamHis_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgFamHis.ItemInserted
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

    Protected Sub rgFamHis_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgFamHis.ItemUpdated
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

    Protected Sub rgFamHis_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFamHis.PreRender
        If famhissecid = "" Then
            If rgFamHis.Items.Count > 0 And rgFamHis.EditIndexes.Count = 0 And rgFamHis.SelectedIndexes.Count = 0 And Not rgFamHis.MasterTableView.IsItemInserted Then
                rgFamHis.SelectedIndexes.Add(0)
                rgFamHis.MasterTableView.Items(0).Selected = True
                rgFamHis.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgFamHis.MasterTableView.FindItemByKeyValue("FAM_HIS_SEC_ID", Convert.ToInt32(famhissecid)) IsNot Nothing Then
                rgFamHis.MasterTableView.FindItemByKeyValue("FAM_HIS_SEC_ID", Convert.ToInt32(famhissecid)).Selected = True
            End If
        End If

        If rgFamHis.EditItems.Count <> 0 Then
            rgFamHis.SelectedIndexes.Add(rgFamHis.EditItems.Item(0).ItemIndex)
            rgFamHis.MasterTableView.Items(rgFamHis.EditItems.Item(0).ItemIndex).Selected = True
            rgFamHis.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If



        If rgFamHis.SelectedIndexes.Count = 0 Then
            rgFamHisCond.Rebind()
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgFamHis.AllowFilteringByColumn Then
                TryCast(rgFamHis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamHisShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgFamHis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamHisShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgFamHis.AllowFilteringByColumn Then
                TryCast(rgFamHis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamHisShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgFamHis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamHisShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgFamHis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamHisClearFilter"), LinkButton).Visible = False
            End If
        End If


    End Sub

    Protected Sub edsFamHistory_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFamHistory.Inserted, edsFamHistory.Updated
        If e.Exception Is Nothing Then
            famhissecid = DirectCast(e.Entity, PMGroupExaminationModel.FAMILY_HISTORY_SECTIONS).FAM_HIS_SEC_ID
        End If
    End Sub

    Protected Sub edsFamHistory_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFamHistory.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgFamHis.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgFamHis, e.DataSource.Where).ToUpper
            End If


        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgFamHisCond_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFamHisCond.ItemCommand
        Dim cbFamHisCondStuFlg As CheckBox = DirectCast(e.Item.FindControl("cbFamHisCondStuFlg"), CheckBox)
        Dim cbFamHisCondOthFlg As CheckBox = DirectCast(e.Item.FindControl("cbFamHisCondOthFlg"), CheckBox)
        Dim cbFamHisCondDispFlg As CheckBox = DirectCast(e.Item.FindControl("cbFamHisCondDispFlg"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsFamHisCond.InsertParameters("SHOW_TO_STUDENT_FLAG").DefaultValue = IIf(cbFamHisCondStuFlg.Checked = True, "Y", "N")
            edsFamHisCond.InsertParameters("OTHER_FLAG").DefaultValue = IIf(cbFamHisCondOthFlg.Checked = True, "Y", "N")
            edsFamHisCond.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbFamHisCondDispFlg.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsFamHisCond.UpdateParameters("SHOW_TO_STUDENT_FLAG").DefaultValue = IIf(cbFamHisCondStuFlg.Checked = True, "Y", "N")
            edsFamHisCond.UpdateParameters("OTHER_FLAG").DefaultValue = IIf(cbFamHisCondOthFlg.Checked = True, "Y", "N")
            edsFamHisCond.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbFamHisCondDispFlg.Checked = True, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgFamHisCond.AllowFilteringByColumn = True
            TryCast(rgFamHisCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamCondShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFamHisCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamCondShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgFamHisCond.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgFamHisCond.AllowFilteringByColumn = False
            HCClearFilter(rgFamHisCond)
            TryCast(rgFamHisCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamCondShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFamHisCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamCondShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgFamHisCond.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgFamHisCond)
            rgFamHisCond.Rebind()
            rgFamHisCond.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgFamHisCond)
            rgFamHisCond.AllowFilteringByColumn = False
            rgFamHisCond.MasterTableView.ClearSelectedItems()
            rgFamHisCond.Rebind()
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                famhiscondid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("FAM_HIS_CON_ID").ToString()
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            famhiscondid = ""
        End If


        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgFamHisCond.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgFamHisCond.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgFamHisCond_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFamHisCond.PreRender

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgFamHisCond.AllowFilteringByColumn Then
                TryCast(rgFamHisCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamCondShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgFamHisCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamCondShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgFamHisCond.AllowFilteringByColumn Then
                TryCast(rgFamHisCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamCondShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgFamHisCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamCondShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgFamHisCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFamCondClearFilter"), LinkButton).Visible = False
            End If
        End If

        If famhiscondid = "" Then
            If rgFamHisCond.Items.Count > 0 And rgFamHisCond.EditIndexes.Count = 0 And rgFamHisCond.SelectedIndexes.Count = 0 And Not rgFamHisCond.MasterTableView.IsItemInserted Then
                rgFamHisCond.SelectedIndexes.Add(0)
                rgFamHisCond.MasterTableView.Items(0).Selected = True
                rgFamHisCond.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgFamHisCond.MasterTableView.FindItemByKeyValue("FAM_HIS_CON_ID", Convert.ToInt32(famhiscondid)) IsNot Nothing Then
                rgFamHisCond.MasterTableView.FindItemByKeyValue("FAM_HIS_CON_ID", Convert.ToInt32(famhiscondid)).Selected = True
            End If
        End If

    End Sub

    Protected Sub rgFamHisCond_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgFamHisCond.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgFamHisCond.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgFamHisCond.EditIndexes.Count > 0 Or rgFamHisCond.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("FamHisCondEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("FamHisCondDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkFamCondCmdItmTxt"), LinkButton).Text = " Edit Family History Condition : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkFamCondShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkFamCondClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkFamCondCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkFamCondCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkFamCondShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkFamCondClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkFamCondCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkFamCondCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgFamHisCond.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbFamHisCondDesc As RadTextBox = TryCast(editItem("DESCRIPTION").FindControl("rtbFamHisCondDesc"), RadTextBox)
                rtbFamHisCondDesc.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgFamHisCond.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbFamHisCondDesc As RadTextBox = TryCast(editItem("DESCRIPTION").FindControl("rtbFamHisCondDesc"), RadTextBox)
            rtbFamHisCondDesc.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 7
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgFamHisCond_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgFamHisCond.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgFamHisCond_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgFamHisCond.ItemInserted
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

    Protected Sub rgFamHisCond_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgFamHisCond.ItemUpdated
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

    Protected Sub edsFamHisCond_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFamHisCond.Inserted, edsFamHisCond.Updated
        If e.Exception Is Nothing Then
            famhiscondid = DirectCast(e.Entity, PMGroupExaminationModel.FAMILY_HISTORY_CONDITIONS).FAM_HIS_CON_ID
        End If
    End Sub

    Protected Sub edsFamHisCond_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFamHisCond.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgFamHisCond.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgFamHisCond, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.FAM_HIS_SEC_ID =" & If(rgFamHis.SelectedValue Is Nothing, "0", rgFamHis.SelectedValue)
    End Sub

    Protected Sub rbFamHistoryCopy_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFamHistoryCopy.Click
        Dim FamHistoryrcbGrp As RadComboBox = TryCast(UcFamHistoryGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        If hfGroupId.Value <> "" And FamHistoryrcbGrp.SelectedValue <> "" Then
            Try
                Dim FamHistoryCopy As String = " DECLARE " & _
                                                     " l_fam_his_sec_id	NUMBER(10) ; " & _
                                                " BEGIN " & _
                                            " /* INSERT family history sections */ " & _
                                               " INSERT INTO " & _
                                                      " family_history_sections( " & _
                                                       " description " & _
                                                       " , display_flag  " & _
                                                       " , grp_id " & _
                                                       " , show_to_student_flag " & _
                                                       " ) " & _
                                              " SELECT " & _
                                                       " fhs.description " & _
                                                       " , fhs.display_flag " & _
                                                       " , :P_DEST_GRP_ID " & _
                                                       " , fhs.show_to_student_flag  " & _
                                              " FROM " & _
                                                        " family_history_sections fhs " & _
                                              " WHERE " & _
                                                       " fhs.grp_id = :P_FROM_GRP_ID " & _
                                                       " AND fhs.display_flag = 'Y' ; " & _
                                          " /* INSERT family history sections */ " & _
                                             " FOR sec_rec IN( " & _
                                              " SELECT " & _
                                                       " fhs.fam_his_sec_id  " & _
                                                       " , fhs.description " & _
                                              " FROM " & _
                                                     " family_history_sections fhs " & _
                                              " WHERE " & _
                                                    " fhs.grp_id = :P_FROM_GRP_ID  " & _
                                                    " AND fhs.display_flag = 'Y' " & _
                                                    " )LOOP " & _
                                              " SELECT  " & _
                                                        " dfhs.fam_his_sec_id " & _
                                              " INTO " & _
                                                        " l_fam_his_sec_id " & _
                                              " FROM  " & _
                                                        " family_history_sections dfhs  " & _
                                             " WHERE " & _
                                                        " dfhs.grp_id = :P_DEST_GRP_ID" & _
                                                        " AND  dfhs.description = sec_rec.description ; " & _
                                  " /* INSERT family history conditions */ " & _
                                       " FOR  con_rec IN ( " & _
                                         " SELECT " & _
                                                  " fhc.fam_his_con_id " & _
                                                  " , fhc.description " & _
                                                  " , fhc.display_flag " & _
                                                  " , fhc.display_seq  " & _
                                                  " , fhc.other_flag  " & _
                                                  " , fhc.show_to_student_flag  " & _
                                         " FROM " & _
                                                  " family_history_conditions fhc " & _
                                                  " , family_history_sections fhsm " & _
                                         " WHERE " & _
                                                  " fhsm.fam_his_sec_id = fhc.fam_his_sec_id " & _
                                                  " AND fhsm.grp_id = :P_FROM_GRP_ID " & _
                                                  " AND fhsm.fam_his_sec_id = sec_rec.fam_his_sec_id " & _
                                                  " AND fhc.display_flag = 'Y' " & _
                                               " ) LOOP " & _
                               " /* INSERT family history conditions */ " & _
                                            " INSERT INTO  " & _
                                                         " family_history_conditions( " & _
                                                          " description	 " & _
                                                          " , display_flag   " & _
                                                          " , display_seq   " & _
                                                          " , other_flag " & _
                                                          " , fam_his_sec_id " & _
                                                          " , show_to_student_flag  " & _
                                                          " ) " & _
                                             " VALUES( " & _
                                                          " con_rec.description " & _
                                                          " , con_rec.display_flag  " & _
                                                          " , con_rec.display_seq " & _
                                                          " , con_rec.other_flag  " & _
                                                          " , l_fam_his_sec_id " & _
                                                          " , con_rec.show_to_student_flag  " & _
                                                          " ) ; " & _
                                       " END LOOP ; " & _
                                     " END LOOP ; " & _
                                     " COMMIT ; " & _
                                     " END; "
                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(FamHistoryCopy, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = FamHistoryrcbGrp.SelectedValue
                cmd.Parameters.Add("P_FROM_GRP_ID", OracleType.Number, 10).Value = hfGroupId.Value
                cmd.ExecuteNonQuery()
                FamHistoryrcbGrp.ClearSelection()
                FamHistoryrcbGrp.Text = ""
                lblFamHistoryGrpName.Text = ""
                RadAjaxManager.GetCurrent(Me.Page).Alert("Family history section and conditions have been copied")
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in copying Family history section and conditions")
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If
    End Sub


    '' Personal History Tab
    Protected Sub rgPersHistory_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPersHistory.ItemCommand
        Dim cbPersHisSecStuFlg As CheckBox = DirectCast(e.Item.FindControl("cbPersHisSecStuFlg"), CheckBox)
        Dim cbPersHisSecDispFlg As CheckBox = DirectCast(e.Item.FindControl("cbPersHisSecDispFlg"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsPerHistSec.InsertParameters("SHOW_TO_STUDENT_FLAG").DefaultValue = IIf(cbPersHisSecStuFlg.Checked = True, "Y", "N")
            edsPerHistSec.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbPersHisSecDispFlg.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsPerHistSec.UpdateParameters("SHOW_TO_STUDENT_FLAG").DefaultValue = IIf(cbPersHisSecStuFlg.Checked = True, "Y", "N")
            edsPerHistSec.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbPersHisSecDispFlg.Checked = True, "Y", "N")
        End If


        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgPersHistory.ClientSettings.Selecting.AllowRowSelect = False
            rgPersHistory.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgPersHistory.ClientSettings.Selecting.AllowRowSelect = True
            rgPersHistory.ClientSettings.EnablePostBackOnRowClick = True
        End If

        'If e.CommandName = "InitInsert" Then
        '    rgPersHistory.MasterTableView.ClearSelectedItems()
        '    rgPersHistCond.Rebind()
        'End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgPersHistory)
            rgPersHistory.AllowFilteringByColumn = False
            rgPersHistory.MasterTableView.ClearSelectedItems()
            rgPersHistory.Rebind()
        End If

        If e.CommandName = "RowClick" Then
            rgPersHistCond.MasterTableView.IsItemInserted = False
            If rgPersHistCond.EditItems.Count > 0 Then
                rgPersHistCond.EditItems(0).Edit = False
            End If
            perhisrecid = ""
            perhiscondid = ""
            rgPersHistCond.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                perhisrecid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PER_HIS_SEC_ID").ToString()
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            perhisrecid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "Yes"
        End If

        If e.CommandName = "ShowFilter" Then
            rgPersHistory.AllowFilteringByColumn = True
            TryCast(rgPersHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerHisShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPersHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerHisShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPersHistory.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPersHistory.AllowFilteringByColumn = False
            HCClearFilter(rgPersHistory)
            TryCast(rgPersHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerHisShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPersHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerHisShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgPersHistory.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgPersHistory)
            rgPersHistory.Rebind()
            rgPersHistory.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgPersHistory_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPersHistory.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgPersHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgPersHistory.EditIndexes.Count > 0 Or rgPersHistory.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("PersHistSecEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("PersHistSecDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkPerHisCmdItmTxt"), LinkButton).Text = " Edit Personal History : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPerHisShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPerHisClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPerHisCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkPerHisCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPerHisShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPerHisClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkPerHisCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkPerHisCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPersHistory.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbPersHisSecDesc As RadTextBox = TryCast(editItem("DESCRIPTION").FindControl("rtbPersHisSecDesc"), RadTextBox)
                rtbPersHisSecDesc.Focus()
                Dim rntbPersHisSecSeq As RadNumericTextBox = TryCast(editItem("DISPLAY_SEQ").FindControl("rntbPersHisSecSeq"), RadNumericTextBox)
                rntbPersHisSecSeq.Text = "0"
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPersHistory.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbPersHisSecDesc As RadTextBox = TryCast(editItem("DESCRIPTION").FindControl("rtbPersHisSecDesc"), RadTextBox)
            rtbPersHisSecDesc.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 6
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgPersHistory_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPersHistory.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPersHistory_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPersHistory.ItemInserted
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

    Protected Sub rgPersHistory_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPersHistory.ItemUpdated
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

    Protected Sub rgPersHistory_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPersHistory.PreRender
        If perhisrecid = "" Then
            If rgPersHistory.Items.Count > 0 And rgPersHistory.EditIndexes.Count = 0 And rgPersHistory.SelectedIndexes.Count = 0 And Not rgPersHistory.MasterTableView.IsItemInserted Then
                rgPersHistory.SelectedIndexes.Add(0)
                rgPersHistory.MasterTableView.Items(0).Selected = True
                rgPersHistory.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgPersHistory.MasterTableView.FindItemByKeyValue("PER_HIS_SEC_ID", Convert.ToInt32(perhisrecid)) IsNot Nothing Then
                rgPersHistory.MasterTableView.FindItemByKeyValue("PER_HIS_SEC_ID", Convert.ToInt32(perhisrecid)).Selected = True
            End If
        End If


        If rgPersHistory.EditItems.Count <> 0 Then
            rgPersHistory.SelectedIndexes.Add(rgPersHistory.EditItems.Item(0).ItemIndex)
            rgPersHistory.MasterTableView.Items(rgPersHistory.EditItems.Item(0).ItemIndex).Selected = True
            rgPersHistory.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If



        If rgPersHistory.SelectedIndexes.Count = 0 Then
            rgPersHistCond.Rebind()
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgPersHistory.AllowFilteringByColumn Then
                TryCast(rgPersHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerHisShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgPersHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerHisShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgPersHistory.AllowFilteringByColumn Then
                TryCast(rgPersHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerHisShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgPersHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerHisShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgPersHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerHisClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub edsPerHistSec_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPerHistSec.Inserted, edsPerHistSec.Updated
        If e.Exception Is Nothing Then
            perhisrecid = DirectCast(e.Entity, PMGroupExaminationModel.PERSONAL_HISTORY_SECTIONS).PER_HIS_SEC_ID
        End If
    End Sub

    Protected Sub edsPerHistSec_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPerHistSec.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgPersHistory.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgPersHistory, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgPersHistCond_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPersHistCond.ItemCommand
        Dim cbPersHisCondStuFlg As CheckBox = DirectCast(e.Item.FindControl("cbPersHisCondStuFlg"), CheckBox)
        Dim cbPersHisCondOthFlg As CheckBox = DirectCast(e.Item.FindControl("cbPersHisCondOthFlg"), CheckBox)
        Dim cbPersHisCondDisFlg As CheckBox = DirectCast(e.Item.FindControl("cbPersHisCondDisFlg"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsPersHisCond.InsertParameters("SHOW_TO_STUDENT_FLAG").DefaultValue = IIf(cbPersHisCondStuFlg.Checked = True, "Y", "N")
            edsPersHisCond.InsertParameters("OTHER_CONDITION_FLAG").DefaultValue = IIf(cbPersHisCondOthFlg.Checked = True, "Y", "N")
            edsPersHisCond.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbPersHisCondDisFlg.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsPersHisCond.UpdateParameters("SHOW_TO_STUDENT_FLAG").DefaultValue = IIf(cbPersHisCondStuFlg.Checked = True, "Y", "N")
            edsPersHisCond.UpdateParameters("OTHER_CONDITION_FLAG").DefaultValue = IIf(cbPersHisCondOthFlg.Checked = True, "Y", "N")
            edsPersHisCond.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbPersHisCondDisFlg.Checked = True, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgPersHistCond.AllowFilteringByColumn = True
            TryCast(rgPersHistCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerCondShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPersHistCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerCondShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPersHistCond.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPersHistCond.AllowFilteringByColumn = False
            HCClearFilter(rgPersHistCond)
            TryCast(rgPersHistCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerCondShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPersHistCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerCondShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgPersHistCond.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgPersHistCond)
            rgPersHistCond.Rebind()
            rgPersHistCond.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgPersHistCond)
            rgPersHistCond.AllowFilteringByColumn = False
            rgPersHistCond.MasterTableView.ClearSelectedItems()
            rgPersHistCond.Rebind()
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                perhiscondid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PER_HIS_CON_ID").ToString()
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            perhiscondid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "Yes"
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgPersHistCond.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPersHistCond.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgPersHistCond_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPersHistCond.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgPersHistCond.AllowFilteringByColumn Then
                TryCast(rgPersHistCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerCondShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgPersHistCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerCondShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgPersHistCond.AllowFilteringByColumn Then
                TryCast(rgPersHistCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerCondShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgPersHistCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerCondShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgPersHistCond.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPerCondClearFilter"), LinkButton).Visible = False
            End If
        End If
        If perhiscondid = "" Then
            If rgPersHistCond.Items.Count > 0 And rgPersHistCond.EditIndexes.Count = 0 And rgPersHistCond.SelectedIndexes.Count = 0 And Not rgPersHistCond.MasterTableView.IsItemInserted Then
                rgPersHistCond.SelectedIndexes.Add(0)
                rgPersHistCond.MasterTableView.Items(0).Selected = True
                rgPersHistCond.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgPersHistCond.MasterTableView.FindItemByKeyValue("PER_HIS_CON_ID", Convert.ToInt32(perhiscondid)) IsNot Nothing Then
                rgPersHistCond.MasterTableView.FindItemByKeyValue("PER_HIS_CON_ID", Convert.ToInt32(perhiscondid)).Selected = True
            End If
        End If

    End Sub

    Protected Sub rgPersHistCond_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPersHistCond.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgPersHistCond.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgPersHistCond.EditIndexes.Count > 0 Or rgPersHistCond.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("PersHisConEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("PerHisCondDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkPerCondCmdItmTxt"), LinkButton).Text = " Edit Personal History Condition : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPerCondShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPerCondClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPerCondCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkPerCondCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPerCondShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPerCondClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkPerCondCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkPerCondCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPersHistCond.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbPersHisCondDesc As RadTextBox = TryCast(editItem("DESCRIPTION").FindControl("rtbPersHisCondDesc"), RadTextBox)
                rtbPersHisCondDesc.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPersHistCond.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbPersHisCondDesc As RadTextBox = TryCast(editItem("DESCRIPTION").FindControl("rtbPersHisCondDesc"), RadTextBox)
            rtbPersHisCondDesc.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 7
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgPersHistCond_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPersHistCond.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPersHistCond_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPersHistCond.ItemInserted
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

    Protected Sub rgPersHistCond_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPersHistCond.ItemUpdated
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

    Protected Sub edsPersHisCond_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPersHisCond.Inserted, edsPersHisCond.Updated
        If e.Exception Is Nothing Then
            perhiscondid = DirectCast(e.Entity, PMGroupExaminationModel.PERSONAL_HISTORY_CONDITIONS).PER_HIS_CON_ID
        End If
    End Sub

    Protected Sub edsPersHisCond_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPersHisCond.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgPersHistCond.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgPersHistCond, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.PER_HIS_SEC_ID =" & If(rgPersHistory.SelectedValue Is Nothing, "0", rgPersHistory.SelectedValue)
    End Sub

    Protected Sub rbPerHistCopy_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPerHistCopy.Click
        Dim PersHistoryrcbGrp As RadComboBox = TryCast(UcPerHistGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        If hfGroupId.Value <> "" And PersHistoryrcbGrp.SelectedValue <> "" Then

            Try

                Dim PersHistCopy As String = " DECLARE " & _
                                                   " l_per_his_sec_id	NUMBER(10) ; " & _
                                            " BEGIN " & _
                                                 " /* INSERT Personal history sections */ " & _
                                                  " INSERT INTO  " & _
                                                        " personal_history_sections( " & _
                                                         " description " & _
                                                         " , display_flag   " & _
                                                         " , grp_id " & _
                                                         " , show_to_student_flag " & _
                                                         " ) " & _
                                                   " SELECT " & _
                                                         " phs.description " & _
                                                         " , phs.display_flag " & _
                                                         " , :P_DEST_GRP_ID  " & _
                                                         " , phs.show_to_student_flag " & _
                                                   " FROM " & _
                                                         "  personal_history_sections phs " & _
                                                   " WHERE " & _
                                                         " phs.grp_id = :P_FROM_GRP_ID  " & _
                                                         " AND phs.display_flag = 'Y'; " & _
                                             " /*  INSERT Personal history sections */ " & _
                                                        " FOR sec_rec IN( " & _
                                                        " SELECT " & _
                                                                 " phs.per_his_sec_id   " & _
                                                                 " , phs.description " & _
                                                        " FROM " & _
                                                                 " personal_history_sections phs " & _
                                                        " WHERE " & _
                                                                 " phs.grp_id = :P_FROM_GRP_ID " & _
                                                                 " AND phs.display_flag = 'Y' " & _
                                                        " )LOOP " & _
                                                        " SELECT  " & _
                                                            " dphs.per_his_sec_id " & _
                                                        " INTO " & _
                                                            " l_per_his_sec_id " & _
                                                        " FROM  " & _
                                                            " personal_history_sections dphs  " & _
                                                        " WHERE  " & _
                                                            " dphs.grp_id = :P_DEST_GRP_ID " & _
                                                            " AND  dphs.description = sec_rec.description ;  " & _
                                          " /*  INSERT Personal History Conditions */ " & _
                                                         " FOR  con_rec IN ( " & _
                                                           " SELECT " & _
                                                                    " phc.per_his_con_id " & _
                                                                    " , phc.description " & _
                                                                    " , phc.display_flag   " & _
                                                                    " , phc.display_seq " & _
                                                                    " , phc.other_condition_flag " & _
                                                                    " , phc.show_to_student_flag  " & _
                                                           " FROM " & _
                                                                    " personal_history_conditions phc " & _
                                                                    " , personal_history_sections phsm " & _
                                                           " WHERE  " & _
                                                                    " phsm.per_his_sec_id = phc.per_his_sec_id " & _
                                                                    " AND phsm.grp_id = :P_FROM_GRP_ID " & _
                                                                    " AND phsm.per_his_sec_id = sec_rec.per_his_sec_id " & _
                                                                    " AND phc.display_flag = 'Y' " & _
                                                " ) LOOP " & _
                        " /* INSERT personal history conditions */ " & _
                                                    " INSERT INTO  " & _
                                                                 " personal_history_conditions( " & _
                                                                  " description	 " & _
                                                                  " , display_flag   " & _
                                                                  " , display_seq    " & _
                                                                  " , other_condition_flag " & _
                                                                  " , per_his_sec_id  " & _
                                                                  " , show_to_student_flag  " & _
                                                                  " ) " & _
                                                  " VALUES( " & _
                                                                  " con_rec.description " & _
                                                                  " , con_rec.display_flag " & _
                                                                  " , con_rec.display_seq " & _
                                                                  " , con_rec.other_condition_flag  " & _
                                                                  " , l_per_his_sec_id " & _
                                                                  " , con_rec.show_to_student_flag " & _
                                                                  " ) ; " & _
                                                 " END LOOP ; " & _
                                  " END LOOP ; " & _
                            " COMMIT ; " & _
                " END; "

                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(PersHistCopy, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = PersHistoryrcbGrp.SelectedValue
                cmd.Parameters.Add("P_FROM_GRP_ID", OracleType.Number, 10).Value = hfGroupId.Value
                cmd.ExecuteNonQuery()
                PersHistoryrcbGrp.ClearSelection()
                PersHistoryrcbGrp.Text = ""
                lblPerHistGrpNameText.Text = ""
                RadAjaxManager.GetCurrent(Me.Page).Alert("Personal history section and conditions have been copied")
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in copying Personal history section and conditions")
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If
    End Sub


    '' SOAP Tab

    Protected Sub rgGrpEmrTemp_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGrpEmrTemp.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgGrpEmrTemp.AllowFilteringByColumn = True
            TryCast(rgGrpEmrTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpTempShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgGrpEmrTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpTempShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgGrpEmrTemp.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgGrpEmrTemp.AllowFilteringByColumn = False
            HCClearFilter(rgGrpEmrTemp)
            TryCast(rgGrpEmrTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpTempShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgGrpEmrTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpTempShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgGrpEmrTemp.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgGrpEmrTemp)
            rgGrpEmrTemp.Rebind()
            rgGrpEmrTemp.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgGrpEmrTemp_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGrpEmrTemp.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgGrpEmrTemp.AllowFilteringByColumn Then
                TryCast(rgGrpEmrTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpTempShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgGrpEmrTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpTempShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgGrpEmrTemp.AllowFilteringByColumn Then
                TryCast(rgGrpEmrTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpTempShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgGrpEmrTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpTempShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgGrpEmrTemp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpTempClearFilter"), LinkButton).Visible = False
            End If
        End If


    End Sub

    Protected Sub rgResEmrTenp_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgResEmrTenp.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgResEmrTenp.AllowFilteringByColumn = True
            TryCast(rgResEmrTenp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmrTempShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgResEmrTenp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmrTempShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgResEmrTenp.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgResEmrTenp.AllowFilteringByColumn = False
            HCClearFilter(rgResEmrTenp)
            TryCast(rgResEmrTenp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmrTempShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgResEmrTenp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmrTempShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgResEmrTenp.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgResEmrTenp)
            rgResEmrTenp.Rebind()
            rgResEmrTenp.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgResEmrTenp_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgResEmrTenp.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgResEmrTenp.AllowFilteringByColumn Then
                TryCast(rgResEmrTenp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmrTempShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgResEmrTenp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmrTempShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgResEmrTenp.AllowFilteringByColumn Then
                TryCast(rgResEmrTenp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmrTempShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgResEmrTenp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmrTempShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgResEmrTenp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmrTempClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub rbSOAPCopy_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSOAPCopy.Click
        Dim GrpEmrTempId As String = ""
        Dim ResEmrTempId As String = ""
        Dim CopySuccess As String = ""
        Dim SOAPrcbGrp As RadComboBox = TryCast(UcSOAPGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        For Each item As GridDataItem In rgGrpEmrTemp.SelectedItems
            If GrpEmrTempId = "" Then
                GrpEmrTempId = item.GetDataKeyValue("grp_emr_temp_id")
            Else
                GrpEmrTempId = GrpEmrTempId & "," & item.GetDataKeyValue("grp_emr_temp_id")
            End If
        Next

        For Each item As GridDataItem In rgResEmrTenp.SelectedItems
            If ResEmrTempId = "" Then
                ResEmrTempId = item.GetDataKeyValue("res_emr_temp_id")
            Else
                ResEmrTempId = ResEmrTempId & "," & item.GetDataKeyValue("res_emr_temp_id")
            End If
        Next

        If rgGrpEmrTemp.MasterTableView.GetSelectedItems.Length <> 0 And SOAPrcbGrp.SelectedValue <> "" Then
            Try
                Dim GrpEmrTempCopy As String = " DECLARE " & _
                                                            " l_grp_emr_temp_id			NUMBER;  " & _
                                                            " l_source_grp_emr_temp_id			NUMBER;" & _
                                                            " l_count					NUMBER ; " & _
                                                            " l_app_name				VARCHAR2(60); " & _
                                                            " l_cursor					SYS_REFCURSOR; " & _
                                                " BEGIN " & _
                                             " /* Run through the templates block and copy all selected records  */ " & _
                                                           " OPEN l_cursor FOR   " & _
                                                     " ' SELECT grp_emr_temp_id,application_name FROM group_emr_templates WHERE grp_emr_temp_id IN (' || :P_GRP_EMR_TEMP_ID || ' )' ;   " & _
                                        " LOOP  " & _
                                                     " FETCH l_cursor INTO l_source_grp_emr_temp_id, l_app_name  ; " & _
                                                     " EXIT WHEN l_cursor% NOTFOUND; " & _
                                        " /* Check whether the Name already exists for the Group */ " & _
                                         " SELECT  " & _
                                                    " COUNT(*)  " & _
                                        " INTO " & _
                                                     " l_count " & _
                                       " FROM  " & _
                                                  " group_emr_templates  " & _
                                       " WHERE  " & _
                                                " grp_id = :P_DEST_GRP_ID " & _
                                                " AND application_name = l_app_name  " & _
                                                " AND TRIM(UPPER(template_name)) =  " & _
                                                 " (SELECT TRIM(UPPER(template_name))  " & _
                                                  " FROM group_emr_templates  " & _
                                                    " WHERE grp_emr_temp_id = l_source_grp_emr_temp_id) ;  " & _
                                    " /* Copy this record to the destination hc_id */ " & _
                                        " SELECT cla_grp_emr_temp_seq.NEXTVAL INTO l_grp_emr_temp_id FROM dual ;  " & _
                                       " INSERT INTO  " & _
                                                    " group_emr_templates ( " & _
                                                     " grp_emr_temp_id " & _
                                                     " , template_name " & _
                                                     " , display_seq " & _
                                                     " , lab_template_flag " & _
                                                     " , grp_id " & _
                                                     " , application_name " & _
                                                     " ) " & _
                                         " SELECT " & _
                                                     " l_grp_emr_temp_id " & _
                                                     " , DECODE(l_count, 0, TRIM(template_name) " & _
                                                     " , TRIM(template_name) || ' (' || TO_CHAR(SYSDATE, 'MM-DD-YYYY HH24:MI:SS') || ')') " & _
                                                     " 	, display_seq " & _
                                                     " , lab_template_flag " & _
                                                     " , :P_DEST_GRP_ID " & _
                                                     " , application_name " & _
                                        " FROM  " & _
                                                     " group_emr_templates gt " & _
                                      "  WHERE " & _
                                                     " grp_emr_temp_id = l_source_grp_emr_temp_id ; " & _
                             " /* Now copy Template Lines  */ " & _
                                     " INSERT INTO " & _
                                                        " group_emr_template_lines ( " & _
                                                         " line_type " & _
                                                         " , description " & _
                                                         " , display_seq " & _
                                                         " , grp_emr_temp_id " & _
                                                         " , dx_code " & _
                                                         " , prc_code " & _
                                                         " , prc_units  " & _
                                                         " , mod_code " & _
                                                         " , mod_code_2 " & _
                                                         " , mod_code_3 " & _
                                                         " , mod_code_4 " & _
                                                         " , exclude_flag " & _
                                                         " , icd10_code " & _
                                                         " ) " & _
                                    " SELECT  " & _
                                                         " line_type " & _
                                                         " , description " & _
                                                         " , display_seq " & _
                                                         " , l_grp_emr_temp_id " & _
                                                         " , dx_code " & _
                                                         " , prc_code " & _
                                                         " , prc_units " & _
                                                         " , mod_code " & _
                                                         " , mod_code_2 " & _
                                                         " , mod_code_3 " & _
                                                         " , mod_code_4 " & _
                                                         " , exclude_flag " & _
                                                          " , icd10_code " & _
                                    " FROM " & _
                                                    " group_emr_template_lines " & _
                                     " WHERE " & _
                                                   " grp_emr_temp_id = l_source_grp_emr_temp_id ;	 " & _
                                     " END LOOP; " & _
                        " CLOSE l_cursor; " & _
                        " END; "

                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(GrpEmrTempCopy, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number).Value = SOAPrcbGrp.SelectedValue
                cmd.Parameters.Add("P_GRP_EMR_TEMP_ID", OracleType.VarChar, 4000).Value = GrpEmrTempId
                cmd.ExecuteNonQuery()
                CopySuccess = "SUCCESS"
                SOAPrcbGrp.ClearSelection()
                SOAPrcbGrp.Text = ""
                lblSOAPGrpNameText.Text = ""
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in copying records")
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        ElseIf rgResEmrTenp.MasterTableView.GetSelectedItems.Length <> 0 And SOAPrcbGrp.SelectedValue <> "" Then
            Try
                Dim ResEmrTempCopy As String = " DECLARE " & _
                                                       " l_res_emr_temp_id		NUMBER ; " & _
                                                       " l_grp_emr_temp_id		NUMBER ; " & _
                                                       " l_app_name			VARCHAR2(60);" & _
                                                       " l_count				NUMBER ; " & _
                                                      " l_cursor				SYS_REFCURSOR; " & _
                                              " BEGIN " & _
                                    " /* Run through the templates block and copy all selected records */ " & _
                                 " OPEN  l_cursor FOR " & _
                                                    " ' SELECT res_emr_temp_id , application_name FROM res_emr_templates WHERE res_emr_temp_id IN ('|| :P_RES_EMR_TEMP_ID ||' )' ;  " & _
                                             " LOOP  " & _
                                                    " FETCH l_cursor INTO l_res_emr_temp_id, l_app_name;  " & _
                                                     " EXIT WHEN l_cursor% NOTFOUND;  " & _
                                  " /* Check whether the Name already exists for the Group  */ " & _
                                             " SELECT   " & _
                                                       " COUNT(*)   " & _
                                              " INTO   " & _
                                                       " l_count   " & _
                                              " FROM   " & _
                                                       " group_emr_templates  " & _
                                              " WHERE  " & _
                                                       " grp_id = :P_DEST_GRP_ID  " & _
                                                       " AND application_name =  l_app_name " & _
                                                       " AND TRIM(UPPER(template_name)) =  " & _
                                                        " (SELECT TRIM(UPPER(template_name))  " & _
                                                        "  FROM res_emr_templates  " & _
                                                         " WHERE res_emr_temp_id = l_res_emr_temp_id) ; " & _
                                        " /* Copy this record to the destination hc_id */ " & _
                                                               " SELECT cla_grp_emr_temp_seq.NEXTVAL INTO l_grp_emr_temp_id FROM dual ; " & _
                                                                               " INSERT INTO " & _
                                                       " group_emr_templates ( " & _
                                                        " grp_emr_temp_id " & _
                                                        " , template_name " & _
                                                        " , display_seq " & _
                                                        " , lab_template_flag " & _
                                                        " , grp_id " & _
                                                        " , application_name " & _
                                                        " ) " & _
                                  "  SELECT  " & _
                                                    " l_grp_emr_temp_id " & _
                                                    " , DECODE(l_count, 0, TRIM(template_name) " & _
                                                    " , TRIM(template_name) || ' (' || TO_CHAR(SYSDATE, 'MM-DD-YYYY HH24:MI:SS') || ')')  " & _
                                                    "   , display_seq " & _
                                                    " , lab_template_flag " & _
                                                    " , :P_DEST_GRP_ID " & _
                                                    " , application_name  " & _
                                  " FROM  " & _
                                                  " res_emr_templates gt " & _
                                  " WHERE " & _
                                                 " res_emr_temp_id = l_res_emr_temp_id ; " & _
                          " /* Now copy Template Lines */ " & _
                                 "  INSERT INTO " & _
                                                       " group_emr_template_lines ( " & _
                                                        " line_type " & _
                                                        " , description " & _
                                                        " , display_seq " & _
                                                        " , grp_emr_temp_id " & _
                                                        " , dx_code " & _
                                                        " , prc_code " & _
                                                        " , prc_units " & _
                                                        " , mod_code " & _
                                                        " , mod_code_2  " & _
                                                        " , mod_code_3 " & _
                                                        " , mod_code_4 " & _
                                                        " , exclude_flag " & _
                                                        " , icd10_code " & _
                                                        " ) " & _
                                 " SELECT  " & _
                                                    " line_type " & _
                                                    " , description " & _
                                                    " , display_seq " & _
                                                    " , l_grp_emr_temp_id " & _
                                                    " , dx_code " & _
                                                    " , prc_code " & _
                                                    " , prc_units " & _
                                                    " , mod_code " & _
                                                    " , mod_code_2 " & _
                                                    " , mod_code_3 " & _
                                                    " , mod_code_4 " & _
                                                    " , exclude_flag " & _
                                                    " , icd10_code " & _
                              " FROM " & _
                                                   " res_emr_template_lines " & _
                             " WHERE " & _
                                                  " res_emr_temp_id = l_res_emr_temp_id; " & _
                            " END LOOP; " & _
                " CLOSE l_cursor; " & _
            " END;  "
                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(ResEmrTempCopy, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number).Value = SOAPrcbGrp.SelectedValue
                cmd.Parameters.Add("P_RES_EMR_TEMP_ID", OracleType.VarChar, 4000).Value = ResEmrTempId
                cmd.ExecuteNonQuery()
                CopySuccess = "SUCCESS"
                SOAPrcbGrp.ClearSelection()
                SOAPrcbGrp.Text = ""
                lblSOAPGrpNameText.Text = ""
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in copying records")
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If

        If CopySuccess = "SUCCESS" Then
            RadAjaxManager.GetCurrent(Me.Page).Alert("Selected records copied to destination health center")
        End If
    End Sub

    Protected Sub rgSoftcare_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSoftcare.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgSoftcare.AllowFilteringByColumn = True
            ClearFilterExpression(rgSoftcare)
            rgSoftcare.Rebind()
            TryCast(rgSoftcare.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSoftcare.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgSoftcare.AllowFilteringByColumn = False
            rgSoftcare.Rebind()
            TryCast(rgSoftcare.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSoftcare.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgSoftcare)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "Yes"
            rgSoftcare.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgSoftcare.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgSoftcare)
            rgSoftcare.AllowFilteringByColumn = False
            rgSoftcare.MasterTableView.ClearSelectedItems()
            rgSoftcare.Rebind()

        End If



        If e.CommandName = "PerformInsert" Then
            edsSoftcareCarrier.InsertParameters("PM_INS_CAR_ID").DefaultValue = TryCast(e.Item.FindControl("rcbInsTempSoftCarePayer"), RadComboBox).SelectedValue
        ElseIf e.CommandName = "Update" Then
            edsSoftcareCarrier.UpdateParameters("PM_INS_CAR_ID").DefaultValue = TryCast(e.Item.FindControl("rcbSoftCarePayer"), RadComboBox).SelectedValue
        End If



        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Or e.CommandName = "Update" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                SoftCareKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CAR_PROV_ID").ToString

            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            SoftCareKey = ""
        End If

    End Sub



    Protected Sub rgSoftcare_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSoftcare.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgSoftcare.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgSoftcare.EditIndexes.Count > 0 Or rgSoftcare.MasterTableView.IsItemInserted Then

                Dim imgEdit As ImageButton = TryCast(dataitem("EditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCmndColumn").Controls(0), ImageButton).Visible = False

                End If
            End If


            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then


                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSoftcare"), LinkButton).OnClientClick = "return false"
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False



                DirectCast(cmdItem.FindControl("lnkSoftcare"), LinkButton).Text = "Edit Softcare Carrier ID : " + DataBinder.Eval(e.Item.DataItem, "CARRIER_ID").ToString

                DirectCast(cmdItem.FindControl("lnkSoftcare"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then

                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkSoftcare As LinkButton = DirectCast(cmdItem.FindControl("lnkSoftcare"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                lnkSoftcare.OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If



            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSoftcare.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbInsTempSoftCarePayer As RadComboBox = TryCast(edititem("PM_INS_CAR_ID").FindControl("rcbInsTempSoftCarePayer"), RadComboBox)
                    rcbInsTempSoftCarePayer.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSoftcare.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbSoftCarePayer As RadComboBox = TryCast(edititem("PM_INS_CAR_ID").FindControl("rcbSoftCarePayer"), RadComboBox)
                    rcbSoftCarePayer.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If

    End Sub

    Protected Sub edsSoftcareCarrier_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSoftcareCarrier.Inserted
        If e.Exception Is Nothing Then
            SoftCareKey = DirectCast(e.Entity, PMGroupModel.CARRIER_PROVIDER_IDS).CAR_PROV_ID
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each SoftcareCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf SoftcareCol Is GridTemplateColumn Then
                Dim SoftcareTemp As GridTemplateColumn = TryCast(SoftcareCol, GridTemplateColumn)
                SoftcareTemp.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgSoftcare_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSoftcare.ItemInserted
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

    Protected Sub rgSoftcare_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSoftcare.ItemUpdated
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

    Protected Sub rgSoftcare_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSoftcare.PreRender

        If rgSoftcare.AllowFilteringByColumn Then
            TryCast(rgSoftcare.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSoftcare.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSoftcare.AllowFilteringByColumn Then
            TryCast(rgSoftcare.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSoftcare.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSoftcare.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
        If SoftCareKey = "" Then
            If rgSoftcare.Items.Count > 0 And rgSoftcare.EditIndexes.Count = 0 And Not rgSoftcare.MasterTableView.IsItemInserted And rgSoftcare.SelectedIndexes.Count = 0 Then
                rgSoftcare.Items(0).Selected = True
                rgSoftcare.SelectedIndexes.Add(0)
                rgSoftcare.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgSoftcare.MasterTableView.FindItemByKeyValue("CAR_PROV_ID", Convert.ToInt32(SoftCareKey)) IsNot Nothing Then
                rgSoftcare.MasterTableView.FindItemByKeyValue("CAR_PROV_ID", Convert.ToInt32(SoftCareKey)).Selected = True
            End If
        End If
    End Sub

    Protected Sub edsSoftcareCarrier_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSoftcareCarrier.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgSoftcare.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgSoftcare, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.PM_RES_ID =" & If(rgProviders.SelectedValue Is Nothing, "0", rgProviders.SelectedValue)
    End Sub

    Protected Sub edsCarrierOnlineUrl_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCarrierOnlineUrl.Inserting
        TryCast(e.Entity, PMGroupExaminationModel.CARRIER_ONLINE_ACCESS_URL).INS_CAR_ID = hfInsCarId.Value
    End Sub
    Protected Sub edsCarrierOnlineUrl_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCarrierOnlineUrl.Inserted, edsCarrierOnlineUrl.Updated
        If e.Exception Is Nothing Then
            Urlid = DirectCast(e.Entity, PMGroupExaminationModel.CARRIER_ONLINE_ACCESS_URL).CAR_ONL_ACC_URL_ID
        End If
    End Sub
    Protected Sub edsCarrierOnlineUrl_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCarrierOnlineUrl.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgCarrierOnlineUrl.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgCarrierOnlineUrl, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += "it.INS_CAR_ID IS NOT NULL AND it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgCarrierOnlineUrl_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCarrierOnlineUrl.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Urlid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CAR_ONL_ACC_URL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Urlid = ""
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgCarrierOnlineUrl.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgCarrierOnlineUrl.ClientSettings.Selecting.AllowRowSelect = True
        End If


        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgCarrierOnlineUrl)
            rgCarrierOnlineUrl.AllowFilteringByColumn = False
            rgCarrierOnlineUrl.MasterTableView.ClearSelectedItems()
            rgCarrierOnlineUrl.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgCarrierOnlineUrl.AllowFilteringByColumn = True
            TryCast(rgCarrierOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkurlShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCarrierOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkurlShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgCarrierOnlineUrl.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCarrierOnlineUrl.AllowFilteringByColumn = False
            HCClearFilter(rgCarrierOnlineUrl)
            TryCast(rgCarrierOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkurlShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCarrierOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkurlShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgCarrierOnlineUrl.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgCarrierOnlineUrl)
            rgCarrierOnlineUrl.Rebind()
            rgCarrierOnlineUrl.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgCarrierOnlineUrl_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCarrierOnlineUrl.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgCarrierOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgCarrierOnlineUrl.EditIndexes.Count > 0 Or rgCarrierOnlineUrl.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("edCarrierOnlineUrl").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DelCarUrl").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkUrlCmdItmTxt"), LinkButton).Text = "Edit AMD Carrier Online Url : " + DataBinder.Eval(e.Item.DataItem, "URL_NAME").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkurlShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkurlClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkUrlCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkUrlCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkurlShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkurlClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkUrlCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkUrlCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCarrierOnlineUrl.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbCarrierName As RadComboBox = TryCast(editItem("INSURANCE_CARRIERS.CARRIER_NAME").FindControl("rcbCarrierName"), RadComboBox)
                rcbCarrierName.TabIndex = 1
                rcbCarrierName.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCarrierOnlineUrl.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            'Dim rtbUrlName As RadTextBox = TryCast(editItem("URL_NAME").FindControl("rtbUrlName"), RadTextBox)
            'rtbUrlName.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 6
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgCarrierOnlineUrl_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCarrierOnlineUrl.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCarrierOnlineUrl_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCarrierOnlineUrl.ItemInserted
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

    Protected Sub rgCarrierOnlineUrl_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCarrierOnlineUrl.ItemUpdated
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

    Protected Sub rgCarrierOnlineUrl_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCarrierOnlineUrl.PreRender
        If Urlid = "" Then
            If rgCarrierOnlineUrl.Items.Count > 0 And rgCarrierOnlineUrl.EditIndexes.Count = 0 And Not rgCarrierOnlineUrl.MasterTableView.IsItemInserted And rgCarrierOnlineUrl.SelectedIndexes.Count = 0 Then
                rgCarrierOnlineUrl.Items(0).Selected = True
                rgCarrierOnlineUrl.SelectedIndexes.Add(0)
                rgCarrierOnlineUrl.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgCarrierOnlineUrl.MasterTableView.FindItemByKeyValue("CAR_ONL_ACC_URL_ID", Convert.ToInt32(Urlid)) IsNot Nothing Then
                rgCarrierOnlineUrl.MasterTableView.FindItemByKeyValue("CAR_ONL_ACC_URL_ID", Convert.ToInt32(Urlid)).Selected = True
            End If

        End If

        If rgCarrierOnlineUrl.AllowFilteringByColumn Then
            TryCast(rgCarrierOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkurlShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCarrierOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkurlShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCarrierOnlineUrl.AllowFilteringByColumn Then
            TryCast(rgCarrierOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkurlShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCarrierOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkurlShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCarrierOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkurlClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAMDInsCarriers(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim query As String
        Dim match As String = ""
        Dim l_connstr As New ConnString
        If context("match") <> "" Then
            match = context("match").ToString.ToUpper & "%"
            whereCond = " ic.grp_id = " & context("GrpID") & _
                    " AND ( UPPER(ic.carrier_name) LIKE '" & match & "' " & _
                      " OR UPPER(ic.address_1) LIKE '" & match & "' " & _
                            " OR UPPER(ic.amd_car_code) LIKE '" & match & "' ) "

        End If

        If context("match").ToString <> "" Then
            query = " SELECT " & _
                                 " ic.carrier_name " & _
                                 " , ic.address_1 " & _
                                 " , ic.address_2 " & _
                                 " , ic.city " & _
                                 " , ic.state " & _
                                 " , ic.zip " & _
                                 " , ic.ins_car_id " & _
                                 " , ic.amd_car_id " & _
                                 " , ic.amd_car_code " & _
                    " FROM " & _
                                 " insurance_carriers ic " & _
                    " WHERE " & _
                                    whereCond

            Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim dadiag As New OracleDataAdapter(cmd)
            Dim dtdiag As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                dadiag.Fill(dtdiag)
                Dim i As Integer = 0
                For Each dtrow As DataRow In dtdiag.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtrow("carrier_name").ToString()
                    itemData.Value = dtrow("ins_car_id").ToString()
                    itemData.Attributes("address_1") = dtrow("address_1").ToString()
                    itemData.Attributes("address_2") = dtrow("address_2").ToString()
                    itemData.Attributes("city") = dtrow("city").ToString()
                    itemData.Attributes("state") = dtrow("state").ToString()
                    itemData.Attributes("zip") = dtrow("zip").ToString()
                    itemData.Attributes("amd_car_id") = dtrow("amd_car_id").ToString()
                    itemData.Attributes("amd_car_code") = dtrow("amd_car_code").ToString()
                    itemData.Attributes("carrier_name") = dtrow("carrier_name").ToString()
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
                dtdiag.Dispose()
                dadiag.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetSoftcareInsCarriers(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim query As String
        Dim match As String = ""
        Dim l_connstr As New ConnString

        If context("match") <> "" Then
            match = context("match").ToString.ToUpper & "%"
            whereCond = " ( UPPER(pic.vivature_payer_desc) LIKE '" & match & "' " & _
                        " OR UPPER(pic.emcid) LIKE '" & match & "' " & _
                            " OR UPPER(pic.address_1) LIKE '" & match & "' ) "
        End If

        If context("match").ToString <> "" Then
            query = " SELECT " & _
                                 " pic.vivature_payer_desc " & _
                                 " , pic.pm_ins_car_id " & _
                                 " , pic.addr_state " & _
                                " , pic.address_1 " & _
                                " , pic.address_2 " & _
                                " , pic.city " & _
                                " , pic.zip " & _
                                " , pic.emcid " & _
                    " FROM " & _
                                 " pm_insurance_carriers pic " & _
                    " WHERE " & _
                                    whereCond

            Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim dadiag As New OracleDataAdapter(cmd)
            Dim dtdiag As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                dadiag.Fill(dtdiag)
                Dim i As Integer = 0
                For Each dtrow As DataRow In dtdiag.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtrow("vivature_payer_desc").ToString()
                    itemData.Value = dtrow("pm_ins_car_id").ToString()
                    itemData.Attributes("address_1") = dtrow("address_1").ToString()
                    itemData.Attributes("address_2") = dtrow("address_2").ToString()
                    itemData.Attributes("city") = dtrow("city").ToString()
                    itemData.Attributes("addr_state") = dtrow("addr_state").ToString()
                    itemData.Attributes("zip") = dtrow("zip").ToString()
                    itemData.Attributes("emcid") = dtrow("emcid").ToString()
                    itemData.Attributes("vivature_payer_desc") = dtrow("vivature_payer_desc").ToString()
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
                dtdiag.Dispose()
                dadiag.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function


    Protected Sub rgSoftCarOnlineUrl_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSoftCarOnlineUrl.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                SoftUrlid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CAR_ONL_ACC_URL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            SoftUrlid = ""
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgSoftCarOnlineUrl.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgSoftCarOnlineUrl.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgSoftCarOnlineUrl)
            rgSoftCarOnlineUrl.AllowFilteringByColumn = False
            rgSoftCarOnlineUrl.MasterTableView.ClearSelectedItems()
            rgSoftCarOnlineUrl.Rebind()
        End If


        If e.CommandName = "ShowFilter" Then
            rgSoftCarOnlineUrl.AllowFilteringByColumn = True
            TryCast(rgSoftCarOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSofturlShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSoftCarOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSofturlShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgSoftCarOnlineUrl.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSoftCarOnlineUrl.AllowFilteringByColumn = False
            HCClearFilter(rgSoftCarOnlineUrl)
            TryCast(rgSoftCarOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSofturlShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSoftCarOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSofturlShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgSoftCarOnlineUrl.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgSoftCarOnlineUrl)
            rgSoftCarOnlineUrl.Rebind()
            rgSoftCarOnlineUrl.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgSoftCarOnlineUrl_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSoftCarOnlineUrl.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgSoftCarOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgSoftCarOnlineUrl.EditIndexes.Count > 0 Or rgSoftCarOnlineUrl.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditSoftCarOnlineUrl").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DelSoftCarUrl").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkUrlSoftCmdItmTxt"), LinkButton).Text = "Edit Softcare Carrier Online Url : " + DataBinder.Eval(e.Item.DataItem, "URL_NAME").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSofturlShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSofturlClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkUrlSoftCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkUrlSoftCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSofturlShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSofturlClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkUrlSoftCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkUrlSoftCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSoftCarOnlineUrl.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbSoftCarrierName1 As RadComboBox = TryCast(editItem("PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC").FindControl("rcbSoftCarrierName1"), RadComboBox)
                rcbSoftCarrierName1.TabIndex = 1
                rcbSoftCarrierName1.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSoftCarOnlineUrl.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            'Dim rtbSoftUrlName As RadTextBox = TryCast(editItem("URL_NAMESOFT").FindControl("rtbSoftUrlName"), RadTextBox)
            'rtbSoftUrlName.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 6
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgSoftCarOnlineUrl_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSoftCarOnlineUrl.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSoftCarOnlineUrl_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSoftCarOnlineUrl.ItemInserted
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

    Protected Sub rgSoftCarOnlineUrl_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSoftCarOnlineUrl.ItemUpdated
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

    Protected Sub rgSoftCarOnlineUrl_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSoftCarOnlineUrl.PreRender
        If SoftUrlid = "" Then
            If rgSoftCarOnlineUrl.Items.Count > 0 And rgSoftCarOnlineUrl.EditIndexes.Count = 0 And Not rgSoftCarOnlineUrl.MasterTableView.IsItemInserted And rgSoftCarOnlineUrl.SelectedIndexes.Count = 0 Then
                rgSoftCarOnlineUrl.Items(0).Selected = True
                rgSoftCarOnlineUrl.SelectedIndexes.Add(0)
                rgSoftCarOnlineUrl.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgSoftCarOnlineUrl.MasterTableView.FindItemByKeyValue("CAR_ONL_ACC_URL_ID", Convert.ToInt32(SoftUrlid)) IsNot Nothing Then
                rgSoftCarOnlineUrl.MasterTableView.FindItemByKeyValue("CAR_ONL_ACC_URL_ID", Convert.ToInt32(SoftUrlid)).Selected = True
            End If
        End If

        If rgSoftCarOnlineUrl.AllowFilteringByColumn Then
            TryCast(rgSoftCarOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSofturlShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSoftCarOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSofturlShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSoftCarOnlineUrl.AllowFilteringByColumn Then
            TryCast(rgSoftCarOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSofturlShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSoftCarOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSofturlShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSoftCarOnlineUrl.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSofturlClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsSoftCarOnlineUrl_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSoftCarOnlineUrl.Inserted, edsSoftCarOnlineUrl.Updated
        If e.Exception Is Nothing Then
            SoftUrlid = DirectCast(e.Entity, PMGroupExaminationModel.CARRIER_ONLINE_ACCESS_URL).CAR_ONL_ACC_URL_ID
        End If
    End Sub

    Protected Sub edsSoftCarOnlineUrl_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsSoftCarOnlineUrl.Inserting
        TryCast(e.Entity, PMGroupExaminationModel.CARRIER_ONLINE_ACCESS_URL).PM_INS_CAR_ID = hfPMInsCarId.Value
    End Sub

    Protected Sub edsSoftCarOnlineUrl_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSoftCarOnlineUrl.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgSoftCarOnlineUrl.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgSoftCarOnlineUrl, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += "it.PM_INS_CAR_ID IS NOT NULL AND it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rgEDIAdd_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEDIAdd.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                EdiAddKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EDI_837_ADD_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            EdiAddKey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgEDIAdd.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgEDIAdd.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgEDIAdd)
            rgEDIAdd.AllowFilteringByColumn = False
            rgEDIAdd.MasterTableView.ClearSelectedItems()
            'rgEDIAdd.Rebind()
        End If


        If e.CommandName = "ShowFilter" Then
            rgEDIAdd.AllowFilteringByColumn = True
            TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgEDIAdd.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEDIAdd.AllowFilteringByColumn = False
            HCClearFilter(rgEDIAdd)
            TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgEDIAdd.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgEDIAdd)
            rgEDIAdd.Rebind()
            rgEDIAdd.AllowFilteringByColumn = True
        End If

    End Sub

    Protected Sub rgEDIAdd_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEDIAdd.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgEDIAdd.EditIndexes.Count > 0 Or rgEDIAdd.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EDIAddEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("EDIAddDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkEDICmdItmTxt"), LinkButton).Text = "Edit EDI Address : " + DataBinder.Eval(e.Item.DataItem, "ADDRESS_TYPE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkEDIShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkEDIClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkEDICmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkEDICmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkEDIShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkEDIClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkEDICmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkEDICmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEDIAdd.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbAddType As RadComboBox = TryCast(editItem("ADDRESS_TYPE").FindControl("rcbAddType"), RadComboBox)
                rcbAddType.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 106
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 107
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEDIAdd.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rcbAddType As RadComboBox = TryCast(editItem("ADDRESS_TYPE").FindControl("rcbAddType"), RadComboBox)
            rcbAddType.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 106
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 107
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgEDIAdd_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEDIAdd.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEDIAdd_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEDIAdd.ItemInserted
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

    Protected Sub rgEDIAdd_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEDIAdd.ItemUpdated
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

    Protected Sub rgEDIAdd_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEDIAdd.PreRender
        If EdiAddKey = "" Then
            If rgEDIAdd.Items.Count > 0 And rgEDIAdd.EditIndexes.Count = 0 And Not rgEDIAdd.MasterTableView.IsItemInserted And rgEDIAdd.SelectedIndexes.Count = 0 Then
                rgEDIAdd.Items(0).Selected = True
                rgEDIAdd.SelectedIndexes.Add(0)
                rgEDIAdd.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgEDIAdd.MasterTableView.FindItemByKeyValue("EDI_837_ADD_ID", Convert.ToInt32(EdiAddKey)) IsNot Nothing Then
                rgEDIAdd.MasterTableView.FindItemByKeyValue("EDI_837_ADD_ID", Convert.ToInt32(EdiAddKey)).Selected = True
            End If

        End If

        If rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgEDIAdd.AllowFilteringByColumn Then
                TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgEDIAdd.AllowFilteringByColumn Then
                TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsEDIAdd_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEDIAdd.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            EdiAddKey = DirectCast(e.Entity, PMGroupModel.EDI_837_ADDRESSES).EDI_837_ADD_ID
        End If
    End Sub

    Protected Sub edsEDIAdd_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsEDIAdd.Inserting
        If e.Exception Is Nothing Then
            EdiAddKey = DirectCast(e.Entity, PMGroupModel.EDI_837_ADDRESSES).EDI_837_ADD_ID
        End If
    End Sub

    Protected Sub edsEDIAdd_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEDIAdd.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgEDIAdd.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgEDIAdd, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.HC_ID=" & If(rgHealthCenter.SelectedValue Is Nothing, "0", rgHealthCenter.SelectedValue)
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetProvSoftCareCarrNW(ByVal pageIndex As String, ByVal filtercond As String, ByVal pm_res_id As String) As System.Collections.Generic.IList(Of SoftcareCarriersNW)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdSoftNW As New OracleCommand
        Dim daSoftNW As New OracleDataAdapter
        Dim dsSoftNW As New DataSet()
        Dim SoftcarCarrNW As New System.Collections.Generic.List(Of SoftcareCarriersNW)
        Dim l_SoftcarCarrNW As New SoftcareCarriersNW
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer
        Dim whereCond As String = ""



        fromRecNo = (pageIndex * 50) + 1
        toRecNo = fromRecNo + 49

        If filtercond <> "" Then
            query = " SELECT " & _
                        " * " & _
                    " FROM " & _
                        " (  " & _
                            " SELECT  " & _
                                " q.*  " & _
                                " , ROWNUM	rnum  " & _
                                " , MAX(ROWNUM)  OVER ( PARTITION BY 1 )	rows_count  " & _
                            " FROM " & _
                                " (  " & _
                                    " SELECT  " & _
                                             " pic.vivature_payer_desc " & _
                                             " , pic.pm_ins_car_id " & _
                                             " , pic.addr_state " & _
                                            " , pic.address_1 " & _
                                            " , pic.address_2 " & _
                                            " , pic.city " & _
                                            " , pic.zip " & _
                                             " , pic.emcid " & _
                                 " FROM " & _
                                             " pm_insurance_carriers pic " & _
                                 " WHERE " & _
                                              "1 = 1 " & filtercond.ToUpper & _
                                               " AND NOT EXISTS ( " & _
                                            " SELECT " & _
                                                " 1 " & _
                                            " FROM " & _
                                                " provider_carrier_nw_status pcns " & _
                                            " WHERE " & _
                                                " pcns.pm_ins_car_id = pic.pm_ins_car_id " & _
                                                " AND pcns.pm_res_id = " & pm_res_id & _
                                        " ) " & _
                                   " ORDER BY " & _
                                                "  pic.vivature_payer_desc " & _
                              " ) q " & _
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            Try
                cmdSoftNW = New OracleCommand(query, con)
                daSoftNW.SelectCommand = cmdSoftNW
                daSoftNW.Fill(dsSoftNW)
                For Each drSoftNW As DataRow In dsSoftNW.Tables(0).Rows
                    l_SoftcarCarrNW = New SoftcareCarriersNW
                    l_SoftcarCarrNW.VivaturePayDesc = drSoftNW("vivature_payer_desc").ToString
                    l_SoftcarCarrNW.PMInsCarId = drSoftNW("pm_ins_car_id").ToString
                    l_SoftcarCarrNW.AddrState = drSoftNW("addr_state").ToString
                    l_SoftcarCarrNW.Address1 = drSoftNW("address_1").ToString
                    l_SoftcarCarrNW.Address2 = drSoftNW("address_2").ToString
                    l_SoftcarCarrNW.City = drSoftNW("city").ToString
                    l_SoftcarCarrNW.Zip = drSoftNW("zip").ToString
                    l_SoftcarCarrNW.Emcid = drSoftNW("emcid").ToString
                    l_SoftcarCarrNW.RowCount = drSoftNW("rows_count")
                    l_SoftcarCarrNW.ErrMsg = "SUCCESS"
                    SoftcarCarrNW.Add(l_SoftcarCarrNW)
                Next
            Catch ex As Exception
                l_SoftcarCarrNW = New SoftcareCarriersNW
                l_SoftcarCarrNW.ErrMsg = ex.Message.ToString
                SoftcarCarrNW.Add(l_SoftcarCarrNW)
            Finally
                dsSoftNW.Clear()
                daSoftNW.Dispose()
                cmdSoftNW.Dispose()
                con.Close()
            End Try
        Else
            query = ""
        End If

        Return SoftcarCarrNW
    End Function

    Public Class SoftcareCarriersNW
        Private _PMInsCarId As String
        Private _VivaturePayDesc As String
        Private _AddrState As String
        Private _Address1 As String
        Private _Address2 As String
        Private _City As String
        Private _Zip As String
        Private _Emcid As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property PMInsCarId() As String
            Get
                Return Me._PMInsCarId
            End Get
            Set(ByVal value As String)
                If Me._PMInsCarId <> value Then
                    Me._PMInsCarId = value
                End If
            End Set
        End Property
        Public Property VivaturePayDesc() As String
            Get
                Return Me._VivaturePayDesc
            End Get
            Set(ByVal value As String)
                If Me._VivaturePayDesc <> value Then
                    Me._VivaturePayDesc = value
                End If
            End Set
        End Property

        Public Property AddrState() As String
            Get
                Return Me._AddrState
            End Get
            Set(ByVal value As String)
                If Me._AddrState <> value Then
                    Me._AddrState = value
                End If
            End Set
        End Property
        Public Property Address1() As String
            Get
                Return Me._Address1
            End Get
            Set(ByVal value As String)
                If Me._Address1 <> value Then
                    Me._Address1 = value
                End If
            End Set
        End Property
        Public Property Address2() As String
            Get
                Return Me._Address2
            End Get
            Set(ByVal value As String)
                If Me._Address2 <> value Then
                    Me._Address2 = value
                End If
            End Set
        End Property
        Public Property City() As String
            Get
                Return Me._City
            End Get
            Set(ByVal value As String)
                If Me._City <> value Then
                    Me._City = value
                End If
            End Set
        End Property
        Public Property Zip() As String
            Get
                Return Me._Zip
            End Get
            Set(ByVal value As String)
                If Me._Zip <> value Then
                    Me._Zip = value
                End If
            End Set
        End Property
        Public Property Emcid() As String
            Get
                Return Me._Emcid
            End Get
            Set(ByVal value As String)
                If Me._Emcid <> value Then
                    Me._Emcid = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Protected Sub rbProvSoftCarSave_Click(sender As Object, e As System.EventArgs) Handles rbProvSoftCarSave.Click
        con = New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim l_msg As OracleParameter
        Dim ProvSoftCarSaveQuery As String

        Try
            ProvSoftCarSaveQuery = " BEGIN " & _
                                     " FOR rec IN ( " & _
                               " SELECT " & _
                                               " pm_ins_car_id " & _
                               " FROM " & _
                                               " pm_insurance_carriers  " & _
                               " WHERE" & _
                                               " pm_ins_car_id IN (" & hfProvNwPmInsCarId.Value & ") " & _
                                            " ) " & _
                            " LOOP " & _
                               " /* Inserting into provider_carrier_nw_status */ " & _
                                        " INSERT INTO " & _
                                                   " provider_carrier_nw_status ( " & _
                                                               " pm_res_id " & _
                                                               " , pm_ins_car_id " & _
                                                               " , status " & _
                                                      " ) " & _
                                               " VALUES ( " & _
                                                               " :P_PM_RES_ID " & _
                                                               " , rec.pm_ins_car_id " & _
                                                                " , :P_STATUS " & _
                                                      "  ) ; " & _
                             " END LOOP ; " & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                   " EXCEPTION " & _
               " WHEN OTHERS THEN " & _
                               " :P_MESSAGE := 'PROBLEM IN ADDING SOFTCARE CARRIER NETWORKS - ' || SQLERRM ; " & _
                               " ROLLBACK ; " & _
                   " END ; "

            con.Open()
            cmd = New OracleCommand(ProvSoftCarSaveQuery, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_PM_RES_ID", OracleType.Number, 10).Value = rgProviders.SelectedValue
            cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = rcbProvNWStatus.SelectedValue
            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            l_msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_msg)
            cmd.ExecuteNonQuery()
            l_msg.Value = l_msg.Value.ToString().Trim()
            If l_msg.Value <> "SUCCESS" Then
                ramPMGroupLists.Alert(l_msg.Value.ToString.Replace("""", "'"))
            Else
                rwSoftCarNW.VisibleOnPageLoad = False
                rwSoftCarNW.Visible = True
                rgSoftProNw.Rebind()
            End If

        Catch ex As Exception
            ramPMGroupLists.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "close", "CloseWindow();", True)
    End Sub

    Protected Sub rgcarrierName_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgcarrierName.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgcarrierName.AllowFilteringByColumn = True
            ClearFilterExpression(rgcarrierName)
            rgcarrierName.Rebind()
            TryCast(rgcarrierName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgcarrierName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierShowFilter"), LinkButton).CommandName = "Remove Filter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgcarrierName.AllowFilteringByColumn = False
            rgcarrierName.Rebind()
            TryCast(rgcarrierName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgcarrierName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgcarrierName)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgcarrierName.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgcarrierName.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgcarrierName)
            rgcarrierName.AllowFilteringByColumn = False
            rgcarrierName.MasterTableView.ClearSelectedItems()
            rgcarrierName.Rebind()
        End If

        If e.CommandName = "PerformInsert" Then
            edsCarrierHcIDs.InsertParameters("PM_INS_CAR_ID").DefaultValue = TryCast(e.Item.FindControl("rcbInsCarrName"), RadComboBox).SelectedValue
        ElseIf e.CommandName = "Update" Then
            edsCarrierHcIDs.UpdateParameters("PM_INS_CAR_ID").DefaultValue = TryCast(e.Item.FindControl("rcbCarrName"), RadComboBox).SelectedValue
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Or e.CommandName = "Update" Then
            If e.Item.ItemIndex <> -1 Then
                CarrNameKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CAR_HC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            CarrNameKey = ""
        End If

    End Sub

    Protected Sub edsCarrierHcIDs_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCarrierHcIDs.Inserted
        If e.Exception Is Nothing Then
            CarrNameKey = DirectCast(e.Entity, PMGroupModel.CARRIER_HC_IDS).CAR_HC_ID
        End If
    End Sub

    Protected Sub edsCarrierHcIDs_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCarrierHcIDs.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgcarrierName.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgcarrierName, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.HC_ID=" & If(rgHealthCenter.SelectedValue Is Nothing, "0", rgHealthCenter.SelectedValue)
    End Sub

    Protected Sub rgcarrierName_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgcarrierName.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgcarrierName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To Hide Edit and Delete button While Editing
            If rgcarrierName.EditIndexes.Count > 0 Or rgcarrierName.MasterTableView.IsItemInserted Then

                Dim imgEdit As ImageButton = TryCast(dataitem("CarrierEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("CarrDeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            ''Hide Add Button While Edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkCarrierCmdItmTxt"), LinkButton).OnClientClick = "return false"
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkCarrierShowFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkCarrierClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkCarrierCmdItmTxt"), LinkButton).Text = "Edit Carrier Secondary ID : " + DataBinder.Eval(e.Item.DataItem, "PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC").ToString
                DirectCast(cmdItem.FindControl("lnkCarrierCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''Hide add Button after Clicking add new Button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
                Dim lnkCarrierCmdItmTxt As LinkButton = DirectCast(cmdItem.FindControl("lnkCarrierCmdItmTxt"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkCarrierShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkCarrierClearFilter"), LinkButton).Visible = False
                lnkCarrierCmdItmTxt.OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridDataItem Then
                    If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode Then
                        Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                        Dim rcbCarrName As RadComboBox
                        If e.Item.OwnerTableView.IsItemInserted Then
                            rcbCarrName = TryCast(edititem("PM_INS_CAR_ID").FindControl("rcbInsCarrName"), RadComboBox)
                            TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                        Else
                            rcbCarrName = TryCast(edititem("PM_INS_CAR_ID").FindControl("rcbCarrName"), RadComboBox)
                            TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                        End If
                        rcbCarrName.Focus()
                        TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                        TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                    End If
                End If
            End If

        End If
    End Sub

    Protected Sub rgcarrierName_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgcarrierName.ItemInserted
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

    Protected Sub rgcarrierName_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgcarrierName.ItemUpdated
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

    Protected Sub rgcarrierName_PreRender(sender As Object, e As System.EventArgs) Handles rgcarrierName.PreRender
        If rgcarrierName.AllowFilteringByColumn Then
            TryCast(rgcarrierName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgcarrierName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgcarrierName.AllowFilteringByColumn Then
            TryCast(rgcarrierName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgcarrierName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgcarrierName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierClearFilter"), LinkButton).Visible = False
        End If

        If CarrNameKey = "" Then
            If rgcarrierName.Items.Count > 0 And rgcarrierName.EditIndexes.Count = 0 And Not rgcarrierName.MasterTableView.IsItemInserted And rgcarrierName.SelectedIndexes.Count = 0 Then
                rgcarrierName.Items(0).Selected = True
                rgcarrierName.SelectedIndexes.Add(0)
                rgcarrierName.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgcarrierName.MasterTableView.FindItemByKeyValue("CAR_HC_ID", Convert.ToInt32(CarrNameKey)) IsNot Nothing Then
                rgcarrierName.MasterTableView.FindItemByKeyValue("CAR_HC_ID", Convert.ToInt32(CarrNameKey)).Selected = True
            End If
        End If
    End Sub

    Protected Sub rcbDestGroup_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        rcbDesConCen.DataBind()
    End Sub
    Protected Sub rgCarrierReplace_PreRender(ByVal sender As Object, ByVal e As EventArgs) Handles rgCarrierReplace.PreRender
        If CarrierReplace = "" Then
            If rgCarrierReplace.MasterTableView.Items.Count <> 0 And rgCarrierReplace.SelectedIndexes.Count = 0 And Not rgCarrierReplace.MasterTableView.IsItemInserted Then
                rgCarrierReplace.MasterTableView.Items(0).Selected = True
                rgCarrierReplace.SelectedIndexes.Add(0)
            End If
        Else
            If rgCarrierReplace.MasterTableView.FindItemByKeyValue("car_hc_rep_id", Convert.ToDecimal(CarrierReplace)) IsNot Nothing Then
                rgCarrierReplace.MasterTableView.FindItemByKeyValue("car_hc_rep_id", Convert.ToDecimal(CarrierReplace)).Selected = True
            End If
        End If
        If rgCarrierReplace.MasterTableView.IsItemInserted Or rgCarrierReplace.MasterTableView.Items.Count = 0 Then
            rgCarrierReplace.Rebind()
        End If

        If rgCarrierReplace.EditItems.Count <> 0 Then
            rgCarrierReplace.SelectedIndexes.Add(rgCarrierReplace.EditItems.Item(0).ItemIndex)
            rgCarrierReplace.MasterTableView.Items(rgCarrierReplace.EditItems.Item(0).ItemIndex).Selected = True
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgCarrierReplace.AllowFilteringByColumn Then
                TryCast(rgCarrierReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierReplaceShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgCarrierReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierReplaceShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgCarrierReplace.AllowFilteringByColumn Then
                TryCast(rgCarrierReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierReplaceShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgCarrierReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierReplaceShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgCarrierReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierReplaceClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub
    Private Sub rgCarrierReplace_ItemDataBound(ByVal sender As Object, ByVal e As GridItemEventArgs) Handles rgCarrierReplace.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim rgCarrierReplace As RadGrid = TryCast(sender, RadGrid)
            Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCarrierReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            ''To hide edit and delete button while inserting and editing
            If rgCarrierReplace.EditIndexes.Count > 0 Or rgCarrierReplace.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("CarrierReplaceEditColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteCarrierReplacementID").Controls(0), ImageButton).Visible = False
                End If
            End If

            item = TryCast(e.Item, GridDataItem)
            rgCarrierReplace = TryCast(sender, RadGrid)
            cmdItem = DirectCast(rgCarrierReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            '' hide add button and filters while editing
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("imgCarrierReplaceAdd"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkCarrierReplaceShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkCarrierReplaceClearFilter"), LinkButton).Visible = False
                Dim lnkinsertBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkCarrierReplaceAdd"), LinkButton)
                lnkinsertBtn.Text = "Edit Carrier Replacement ID : " + DataBinder.Eval(e.Item.DataItem, "carrier_name").ToString
                lnkinsertBtn.OnClientClick = "return false"
                lnkinsertBtn.Style.Add("Cursor", "default")
            End If
            ''hide add button and filters while inserting
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("imgCarrierReplaceAdd"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkCarrierReplaceShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkCarrierReplaceClearFilter"), LinkButton).Visible = False
                Dim lnkinsertBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkCarrierReplaceAdd"), LinkButton)
                lnkinsertBtn.Text = "Add Carrier Replacement ID"
                lnkinsertBtn.OnClientClick = "return false"
                lnkinsertBtn.Style.Add("Cursor", "default")
            End If
            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCarrierReplace.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbCarrierHcReplace As RadComboBox = TryCast(edititem("carrier_name").FindControl("rcbCarrierHcReplace"), RadComboBox)

                rcbCarrierHcReplace.Focus()

                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            ''For Tab Key while Editing and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCarrierReplace.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbCarrierHcReplace As RadComboBox = TryCast(edititem("carrier_name").FindControl("rcbCarrierHcReplace"), RadComboBox)
                rcbCarrierHcReplace.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pm_ins_car_id")
                rcbCarrierHcReplace.Focus()

                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub
    Protected Sub rgCarrierReplace_ItemCommand(ByVal sender As Object, ByVal e As GridCommandEventArgs) Handles rgCarrierReplace.ItemCommand
        If e.CommandName = "InitInsert" Then
            rgCarrierReplace.MasterTableView.ClearSelectedItems()
            rgCarrierReplace.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                CarrierReplace = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("car_hc_rep_id").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            CarrierReplace = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "CarrierReplace"

        End If
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_car_hc_rep_id As String = ""
            Dim l_ins_car_id As String = ""
            Dim l_carrier_npi As String = ""
            Dim l_hc_id As String = ""
            Dim l_mode As String = ""

            ''Not to select other rows when insert or edit operation is performed in a particular row
            If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
                rgCarrierReplace.ClientSettings.Selecting.AllowRowSelect = False
            Else
                rgCarrierReplace.ClientSettings.Selecting.AllowRowSelect = True
            End If

            '' To perform Insert
            If e.CommandName = "PerformInsert" Then
                l_car_hc_rep_id = ""
                l_ins_car_id = TryCast(e.Item.FindControl("rcbCarrierHcReplace"), RadComboBox).SelectedValue
                l_carrier_npi = TryCast(e.Item.FindControl("rtbCarrierNpi"), RadTextBox).Text
                l_hc_id = rgHealthCenter.SelectedValue
                l_mode = "INSERT"

                '' To perform Update
            ElseIf e.CommandName = "Update" Then
                l_car_hc_rep_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("car_hc_rep_id").ToString
                l_ins_car_id = TryCast(e.Item.FindControl("rcbCarrierHcReplace"), RadComboBox).SelectedValue
                l_carrier_npi = TryCast(e.Item.FindControl("rtbCarrierNpi"), RadTextBox).Text
                l_hc_id = rgHealthCenter.SelectedValue
                l_mode = "UPDATE"

            Else
                l_car_hc_rep_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("car_hc_rep_id").ToString
                l_ins_car_id = ""
                l_carrier_npi = ""
                l_hc_id = rgHealthCenter.SelectedValue
                l_mode = "DELETE"
            End If
            CarrierReplace_Insert_Update_Delete(l_car_hc_rep_id, l_ins_car_id, l_carrier_npi, l_hc_id, l_mode)
        End If

        '' To perform Show Filter
        If e.CommandName = "ShowFilter" Then
            rgCarrierReplace.AllowFilteringByColumn = True
            ClearFilterExpression(rgCarrierReplace)
            rgCarrierReplace.Rebind()
            TryCast(rgCarrierReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierReplaceShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCarrierReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierReplaceShowFilter"), LinkButton).CommandName = "RemoveFilter"

            '' To perform Remove filter
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCarrierReplace.AllowFilteringByColumn = False
            rgCarrierReplace.Rebind()
            TryCast(rgCarrierReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierReplaceShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCarrierReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarrierReplaceShowFilter"), LinkButton).CommandName = "ShowFilter"

            '' To perform Clear filter
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgCarrierReplace)
        End If

    End Sub
    Protected Sub CarrierReplace_Insert_Update_Delete(ByVal l_car_hc_rep_id As String, ByVal l_ins_car_id As String, ByVal l_carrier_npi As String, ByVal l_hc_id As String, ByVal l_mode As String)
        Dim errMsg, CarrierRep As New OracleParameter
        Dim query As String = ""
        Try
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            query = " DECLARE " &
                        " l_err_point   NUMBER := 0 ; " &
                     " BEGIN " &
                        " IF :P_MODE = 'INSERT' THEN " &
                            " l_err_point := 1 ; " &
                            " INSERT INTO " &
                                " carrier_hc_replace_ids ( " &
                                    " pm_ins_car_id " &
                                    " , carrier_npi " &
                                    " , hc_id " &
                                " ) " &
                            " VALUES( " &
                                " :P_PM_INS_CAR_ID " &
                                " , :P_CARRIER_NPI " &
                                " , :P_HC_ID " &
                            " ) " &
                            " RETURNING " &
                                " car_hc_rep_id " &
                            " INTO " &
                                " :P_CAR_HC_REP_ID ; " &
                        " ELSIF :P_MODE = 'UPDATE' THEN " &
                            " l_err_point := 2 ; " &
                            " UPDATE " &
                                " carrier_hc_replace_ids " &
                            " SET " &
                                " carrier_npi = :P_CARRIER_NPI " &
                                " , pm_ins_car_id = :P_PM_INS_CAR_ID " &
                            " WHERE " &
                                " car_hc_rep_id = :P_CAR_HC_REP_ID ; " &
                        " ELSIF :P_MODE = 'DELETE' THEN " &
                            " l_err_point := 3 ; " &
                            " DELETE From carrier_hc_replace_ids Where car_hc_rep_id = :P_CAR_HC_REP_ID ; " &
                       " END IF ; " &
                       " :P_MESSAGE := 'SUCCESS' ; " &
                       " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                            " :P_MESSAGE :=  'ERROR ' || l_err_point || ' IN CARRIER_HC_REPLACE_IDS - ' || SQLERRM ; " &
                        " ROLLBACK ; " &
                    " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            CarrierRep = New OracleParameter("P_CAR_HC_REP_ID", OracleType.Number, 10)
            CarrierRep.Direction = ParameterDirection.InputOutput
            If l_car_hc_rep_id = "" Then
                CarrierRep.Value = DBNull.Value
            Else
                CarrierRep.Value = l_car_hc_rep_id
            End If
            cmd.Parameters.Add(CarrierRep)
            cmd.Parameters.Add("P_PM_INS_CAR_ID", OracleType.Number, 10).Value = IIf(l_ins_car_id <> "", l_ins_car_id, DBNull.Value)
            cmd.Parameters.Add("P_CARRIER_NPI", OracleType.VarChar, 10).Value = l_carrier_npi
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_mode
            cmd.Parameters.Add("P_HC_ID", OracleType.Number, 10).Value = l_hc_id
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If l_mode = "INSERT" Or l_mode = "UPDATE" Then
                    CarrierReplace = CarrierRep.Value.ToString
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

End Class
