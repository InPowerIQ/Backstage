'================================================================================================================================
' Purpose : To Setup PM Billing.

' Who             When           What
''--------        -------        -------
''Yogesh         18-May-15        Intial

'' Yogesh        21-Aug-15        Added column "AMD_WRITEOFF_CODE" in InsExclusion(Softcare) tab and also fixed the grid refresh issue in  InsExclusion(Softcare)

'' Yogesh        21-Aug-15        Modified the captions in INsExclusion(Softcare) tab Grid Template column header and also replace the textbox to combobox.

'' Yogesh        24-Aug-15        Replace WE as VIVATURE in all the Billing Method dropdown lists in settings tab and also fixed the height issue in Map Carriers tab.

'' Yogesh        27-Aug-15        Modified the zip column in settings tab,rearrange the order of dropdown values in settings tab, and also modify if the ADS Billing method is NO BILLING
''                                then the ADS Billing Start Date is not mandatory.

'' Yogesh        28-Aug-15        Fixed the alignment issue in Settings tab.

'' Yogesh        09-Sep-15        Added show and Hide filter options in single grids.

'' Yogesh        16-Sep-15        Added two columns in ins carriers tab.

'' Yogesh        24-Sep-15        Added delete image for edititemtemplate in Raddataform

'' Karthik       01-Oct-15        Splitted entity model into two and assigned datasource in radtab click event to enhance performance.

'' Yogesh       05-Oct-15        In Ins Exclusion tab, AMD write off code is made into mandat and also the default will be "B7"

'' Yogesh       06-Oct-15        In Ins Exclusion tab, Ins Carriers, Ins Mapping and Map Carriers AMD_CAR_CODE column is added and also in lov.

'' Yogesh       08-Oct-15        In Map Carriers tab, Provided the option for the user to click the AMD_ID as link to add insurance details for students. 

'' Yogesh       09-Oct-15        Fixed the ajax issue in Isurance info View link and also changed the Spelling of Accounts Manager to Account Manager. 

'' Yogesh       16-Oct-15        Fixed the dropdown issue in all the tabs by removing the set_text in onclientselectedIndexChanging and ondropdownclosed events. 

'' Yogesh       19-Oct-15        Fixed the alignment issue in mapp carriers tab dropdown

'' Yogesh       20-Oct-15        changed the inline edit mode to Editforms in Ins Mapping Tab

'' Yogesh       2-Nov-15        fixed the dropdown id issue in ins Exclusion Tab

'' Yogesh       4-Nov-15        Always show the AMD to Softcare carrier Tab intead of respecting the bill_through_amd_flag and make it enable on and off.

'' Yogesh       6-Nov-15        visible false the amd to softcare tab.

'' Yogesh       09-Nov-15       Removed the 'VIVATURE FIX ERRORS' option in ADS Billing Method in Settings tab. 

'' Yogesh       13-Nov-15       Added the address search option in softcare carrier combobox in  Map Carriers tab.    

'' Yogesh       17-Nov-15       Fixed overall issues.  

'' Yogesh       23-Nov-15       Changed the Inline edit mode to edit form settings in AMD to Softcare Mapping tab.

'' Yogesh       24-Nov-15       Added delete_flag = 'N' in AMD to Softcare tab.

'' Yogesh       24-Nov-15       Added address_1, address_2, amd_car_code, city, state, zip, payer_id columns in dropdownlist in Ins Exclusion(Softcare) tab.

'' Yogesh       24-Nov-15       Replace the state to addr_state column.

'' Yogesh       30-Nov-15      Added the address columns wherever softcare carriers used & Replace the primary_identifier to emcid column.
''
'' Jaiyanthi   24-Nov-2015    Added a AR Category RadGrid:rgCategory

'' Yogesh      05-Jan-2016    Modified the update query in Amd to Map Carriers tab.

'' Yogesh      12-Jan-2016    Added the filter condition in edsMapCarriers selecting event like delete_flag = 'N', active insurance, ext_car_look_id is having a student_insurance & also Primary Insurance.

'' Yogesh       29-Jan-2016    Added AMD_WRITEOFF_CODE column in PROC_WRITEOFF_EXCL_RULES table and also visible false the  rgInsExclusionSoft - AMD_WRITEOFF_CODE column.

'' Yogesh       03-Feb-2016    Make the write_off_code as mandatory, only if the bill_to is 'WRITEOFF' in Ins Exclusion Tab.

'' Yogesh       03-Feb-2016    Modify the Username query in Routing tab.

'' Yogesh       11-Feb-2016    Modified the Query in sdsBillProvName by Removing the where condition 'amd_prof_id IS NOT NULL'.

'' Yogesh       25-Feb-2016    New Column ‘ACADEMIC_MONTH’ added in Settings Tab. Visible false the 4 columns in Settings tab and also visible false the EDI Address Grid

'' Yogesh       31-Mar-2016    New tab - Additional PR added.

'' Yogesh       07-Apr-2016    New column ads_270_batch_flag, health_270_real_time_flag, counsel_270_real_time_flag & ads_270_batch_dom added in Settings tab.
''                             New column VOI_USER_FLAG  added in Routing Tab.     
''
'' Jaiyanthi    01-Jul-2016    hfInsCarId and hfPMInsCarId hidden values cleared after updating and,Values added for these Hidden values in rgMapCarriers_OnCommand Java Script event
''
'' Santhi       12-Aug-2016    Show alert flag for ADS 270 Batch Flag
''
'' Karthik      08-Sep-2016    Fixed issue with map carriers Student ID link button (while in edit mode it shows previous records).
''
'' Karthik      12-Sep-2016    Added delete option in Map Carriers tab, Changed where clause for show all option, Added Stylesheet.
''
'' Vignesh Babu 07-Nov-2016    To Add Health Center Grid in CPT Replace Tab
''  
'' Sridevi                     Added new column - Pre Auth Start Date in Settings tab
''
'' Shabitha S   12-Dec-2016    Added the Combobox for Timezone in Settings Tab.
'' 
'' Shabitha S   24-Feb-2017    Implemented Recognized AR Exclusions Tab.
''
'' Poorna K     06-Apr-2017     Added a new tab Trainer Billing.
'' 
'' Balkis       04-May-2017     Change validation group name into "vgTrainerBill" in Trainer Billing tab (rwTrainerBilling).
''
'' Balkis       11-May-2017     Modified query to check hc_id condition in GetInsurance webmethod.
''
'' Kavitha       28-Sep-2017     Added New column - ADS Dr.order Req Start date in Settings Tab.
''
'' Balkis       11-Dec-2017     Fixed production issue - While selecting the termed account manager.
''
'' Nandhinidevi 08-Feb-2018     Added new column rend_npi_type in Trainer Billing tab.
''
'' Priyanka C.S.29-Mar-2018     Fixed production issue - multiple insert for a group in Settings Tab.
''
'' Sushmitha S.R 11-Apr-2018    Added new tab 'Modality Billing'
''
'' Sushmitha S.R 18-Apr-2018    Added new columns ads_edt_bill_pay_opt_flag,pm_edt_bill_pay_opt_flag & coun_edt_bill_pay_opt_flag in 'Settings Tab'
''
''Priyanka C.S.  23-Apr-2018    Adjust the window size for ucInsuranceInfo in rgMapCarriers Grid.
''
''Sushmitha S.R,
''Priyanka C.S.  04-Apr-2018    Added address_1,address_2,id_payer,city,state,zip New Columns in 'Modality Billing' Tab and 'Trainer Billing' Tab.
''
''Abinaya B,Deepika G, 27-Jun-2018 Moved showall option into grid. 
'' Bilal J

''Deepika G    25-Jul-2018      Added GrpNumOnClientDropDownClosed event and changed the rcbAddGroup_SelectedIndexChanged to clear the hfGroupId.
''
'' Karthik      27-Jul-2018     Added bill for nutrition flag in settings tab, added 3 new columns for 'OTHERS' constraint in trainer billing tab.
''
'' Deepika G    30-Jul-2018      Added new tab 'Workflow User'
''
'' Deepika G    14-Sep-2018     Query change in GetWFUsers to display the transaction count based on the selected Group.
''
'' Bilal        04-Oct-2018     Added Established date(REQUIRE_EST_PAT_FLAG) in settings tab.
''
'' Saranya R    02-08-2019      Query change in AdditionalWhere condition for rgMapCarriers_Selecting 
''
''  Mahemaa B   02-20-2019      Added new column Provider Title For Provider Mapping Tab
''
''Divyalakshmi  23-Apr-2019     Added a new column as Injury Progress Notes Required? 
''
'' Poorna K     01-Apr-2020     Changed the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                              To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
'' Miranda      25-OCT-2022     To add new Rend NPI option for SELF+B33A to put trainer NPI as rendering provider npi in boxes 32A and 33A of HCFA
'' Miranda      25-OCT-2022     To add new Rend NPI option for SELF+GROUP to put trainer NPI as rendering provider npi and group NPI in 32A and 33A of HCFA
''=============================================================================================================================================================================================
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class PM_BillingSetup
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim sdr As OracleDataReader
    Dim msg As OracleParameter
    Dim inscarname As String = ""
    Dim pminscarname As String = ""
    Dim inscarid As String
    Dim pminscarid As String
    Dim ediaddid As String = ""
    Dim inscarbilidsoft As String = ""
    Dim inscarbilidAMD As String = ""
    Dim pmprovbilllokup As String = ""
    Dim trareslokid As String = ""
    Dim insbilincrulid As String = ""
    Dim prowoexrulid As String = ""
    Dim insbilincrulidsoft As String = ""
    Dim prowoexrulidsoft As String = ""
    Dim cptbilexclrulid As String = ""
    Dim amdextcarlokid As String = ""
    Dim amdrourulid As String = ""
    Dim prccodelookid As String = ""
    Dim splprccodelookid As String = ""
    Dim stuinsinfiid As String = ""
    Dim amdinscarid As String = ""
    Dim CategoryKey As String
    Dim AddAllocCodeId As String = ""

    Dim rcbProcsoft, rcbsoftbillto, rcbProccode, rcbbillto As String
    Dim cbShowAllChk As Boolean = False

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        edsSettings.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupModel")
        '' edsEDIAdd.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupModel")
        edsInsCarriers.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupModel")
        edsInsMapping.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupModel")
        edsInsMappingSoft.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupModel")
        edsProvMap.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupModel")
        edsAthTraMapping.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupModel")
        edsInsExclRules.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupModel")
        edsExcProcCodes.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupModel")
        edsInsExclRulesSoft.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupModel")
        edsSoftExcProcCodes.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupModel")
        edsCPTExcluRules.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupExtModel")
        edsCPTReplace.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupExtModel")
        edsCPTRepWith.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupExtModel")
        edsRouting.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupExtModel")
        edsMapCarriers.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupExtModel")
        edsRoutingCategories.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupExtModel")
        edsAddPRAllocCodes.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMBillingSetupExtModel")

        sdsRoutingCategory.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsProvName.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsBillProvName.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsAthTraLastName.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsATLastName.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsAllocCode.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsUsername.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsMapStudents.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsAccMan.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsHealthCenter.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsTimeZone.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If TryCast(ucInsuranceInfo.FindControl("hfStudentid"), HiddenField).Value = "" Then
            rwInsurance.VisibleOnPageLoad = False
        End If
        rwMulStudents.VisibleOnPageLoad = False
        rwMapBCBS.VisibleOnPageLoad = False
        hfRowSelect.Value = ""


        If hfGroupId.Value <> "" Then
            rtbOffKey.Enabled = True
            ibUpdate.Enabled = True
            rpbGroups.Items(0).Text = String.Format("Group {0}", If(rtbName.Text <> "", " - " & rtbName.Text, ""))
        Else
            rtbOffKey.Enabled = False
            ibUpdate.Enabled = False
        End If

        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim rcbPMGrp As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbPMGrp.OnClientSelectedIndexChanged = "GrpNumSelectedIndexChanged"
        rcbPMGrp.OnClientDropDownClosed = "GrpNumOnClientDropDownClosed"
        rcbPMGrp.TabIndex = 1

        Dim rcbGrp As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        AddHandler rcbGrp.SelectedIndexChanged, AddressOf rcbAddGroup_SelectedIndexChanged
        rcbGrp.AutoPostBack = True
        rcbPMGrp.AutoPostBack = True

        Server.ScriptTimeout = 600
        If Not IsPostBack Then
            rdfSettings.DataSource = String.Empty
            rdfSettings.Rebind()
        End If
        lblErrMsg.Text = ""

        If Not Page.IsPostBack Then
            rgRecogARExclusions.DataSource = String.Empty
            rgRecogARExclusions.DataBind()
        End If
    End Sub

    Protected Sub rtsPMBillingSetup_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsPMBillingSetup.TabClick

        If rtsPMBillingSetup.SelectedIndex = 0 Then
            rdfSettings.DataSourceID = "edsSettings"
            rdfSettings.Rebind()
            GetEDIProvCount()
        ElseIf rtsPMBillingSetup.SelectedIndex = 1 Then
            rgInsCarriers.DataSourceID = "edsInsCarriers"
            rgInsCarriers.Rebind()
        ElseIf rtsPMBillingSetup.SelectedIndex = 2 Then
            rgInsMappingSoft.DataSourceID = "edsInsMappingSoft"
            rgInsMapping.DataSourceID = "edsInsMapping"
            rgInsMappingSoft.Rebind()
            rgInsMapping.Rebind()
        ElseIf rtsPMBillingSetup.SelectedIndex = 3 Then
            rgProvMapping.DataSourceID = "edsProvMap"
            rgAthTrMap.DataSourceID = "edsAthTraMapping"
            rgProvMapping.Rebind()
            rgAthTrMap.Rebind()
        ElseIf rtsPMBillingSetup.SelectedIndex = 5 Then
            rgInsExclusionSoft.Rebind()
            rgInsExcluRule.Rebind()
        ElseIf rtsPMBillingSetup.SelectedIndex = 6 Then
            rgCPTExclusion.DataSourceID = "edsCPTExcluRules"
            rgCPTExclusion.Rebind()
        ElseIf rtsPMBillingSetup.SelectedIndex = 7 Then
            '' Updated By Vignesh Babu.S.S on 11-07-2016 
            rgCPTReplaceHealth.DataSourceID = "sdsHealthCenter"
            rgCPTReplaceHealth.Rebind()
            'rgCPTReplace.Rebind()
        ElseIf rtsPMBillingSetup.SelectedIndex = 8 Then
            rgRouting.Rebind()
            '' rgCategory.Rebind()
        ElseIf rtsPMBillingSetup.SelectedIndex = 9 Then
            If lblBillAMDFlag.Text = "Y" Then
                rgMapCarriers.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC").Visible = False
                rgMapCarriers.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.PRIMARY_IDENTIFIER").Visible = False
                rgMapCarriers.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.MAPCARADDRESS_1").Visible = False
                rgMapCarriers.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.MAPCARADDRESS_2").Visible = False
            ElseIf lblBillAMDFlag.Text = "N" Then
                rgMapCarriers.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC").Visible = True
                rgMapCarriers.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.PRIMARY_IDENTIFIER").Visible = True
                rgMapCarriers.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.MAPCARADDRESS_1").Visible = True
                rgMapCarriers.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.MAPCARADDRESS_2").Visible = True
            End If
            rgMapCarriers.Rebind()
        ElseIf rtsPMBillingSetup.SelectedIndex = 10 Then
            rgMapStudents.Rebind()
        ElseIf rtsPMBillingSetup.SelectedIndex = 11 Then
            rgHealthCenters.DataSourceID = "sdsHealthCenter"
            rgAddPrAllocCodes.DataSourceID = "edsAddPrAllocCodes"
            rgHealthCenters.Rebind()

        End If

    End Sub
    Protected Sub rcbAddGroup_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        Dim rcbGroup As RadComboBox = TryCast(sender, RadComboBox)
        If sender.SelectedValue <> "" Then
            ''rdfSettings.IsItemInserted = False
            btnGrpSelect_Click(btnGrpSelect, New System.EventArgs)
            rtsPMBillingSetup_TabClick(rtsPMBillingSetup, New Telerik.Web.UI.RadTabStripEventArgs(rtsPMBillingSetup.SelectedTab))
            rcbGroup.Focus()
        Else
            hfGroupId.Value = ""
            DirectCast(rpbGroups.FindItemByValue("rpiGroups").FindControl("rtbName"), RadTextBox).Text = ""
            DirectCast(rpbGroups.FindItemByValue("rpiGroups").FindControl("rtbOffKey"), RadTextBox).Text = ""
            rtsPMBillingSetup.FindTabByText("Settings").Selected = True
            rpvSettings.Selected = True
            rtsPMBillingSetup_TabClick(rtsPMBillingSetup, New Telerik.Web.UI.RadTabStripEventArgs(rtsPMBillingSetup.SelectedTab))
        End If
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
            Dim rcbGrpNum As RadComboBox = DirectCast(rpbGroups.Items(0).FindControl("ucGroupForGrid").FindControl("rcbGroup"), RadComboBox)
            If sdr.HasRows Then
                rcbGrpNum.Text = sdr("grp_num").ToString
                rtbName.Text = sdr("name").ToString
                rtbOffKey.Text = sdr("amd_office_key").ToString
                lblBillAMDFlag.Text = If(sdr("bill_through_amd_flag").ToString = "", "N", sdr("bill_through_amd_flag").ToString)
                rdfSettings.IsItemInserted = False
                rtsPMBillingSetup_TabClick(rtsPMBillingSetup, New Telerik.Web.UI.RadTabStripEventArgs(rtsPMBillingSetup.SelectedTab))
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in getting Group")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        rtsPMBillingSetup.FindTabByText("Settings").Selected = True
        rpvSettings.Selected = True

    End Sub

    Protected Sub ibUpdate_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs) Handles ibUpdate.Click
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
            msg.Value = msg.Value.ToString().Trim()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in saving AMD Office Key.")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        'rgEDIAdd.MasterTableView.GetColumn("ADDRESS_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        'rgEDIAdd.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        'rgEDIAdd.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        'rgEDIAdd.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        'rgEDIAdd.MasterTableView.GetColumn("STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        'rgEDIAdd.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo


        rgInsCarriers.MasterTableView.GetColumn("AMD_CAR_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsCarriers.MasterTableView.GetColumn("CARRIER_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsCarriers.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsCarriers.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsCarriers.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsCarriers.MasterTableView.GetColumn("STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsCarriers.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsCarriers.MasterTableView.GetColumn("AMD_CAR_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsCarriers.MasterTableView.GetColumn("BENEFIT_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsCarriers.MasterTableView.GetColumn("STATUS_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsCarriers.MasterTableView.GetColumn("PRE_AUTH_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgInsMapping.MasterTableView.GetColumn("INSURANCE_CARRIERS1.CARRIER_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsMapping.MasterTableView.GetColumn("INSURANCE_CARRIERS1.AMD_CAR_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsMapping.MasterTableView.GetColumn("INSURANCE_CARRIERS1.AMD_CAR_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsMapping.MasterTableView.GetColumn("INSURANCE_CARRIERS1.ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsMapping.MasterTableView.GetColumn("INSURANCE_CARRIERS1.ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsMapping.MasterTableView.GetColumn("INSURANCE_CARRIERS.CARRIER_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsMapping.MasterTableView.GetColumn("INSURANCE_CARRIERS.AMD_CAR_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsMapping.MasterTableView.GetColumn("INSURANCE_CARRIERS.AMD_CAR_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsMapping.MasterTableView.GetColumn("INSURANCE_CARRIERS.ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsMapping.MasterTableView.GetColumn("INSURANCE_CARRIERS.ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith


        rgInsMappingSoft.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS1.VIVATURE_PAYER_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsMappingSoft.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS1.ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsMappingSoft.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS1.ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsMappingSoft.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS1.PRIMARY_IDENTIFIER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsMappingSoft.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsMappingSoft.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsMappingSoft.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsMappingSoft.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.PRIMARY_IDENTIFIER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgProvMapping.MasterTableView.GetColumn("PM_RESOURCES1.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgProvMapping.MasterTableView.GetColumn("PM_RESOURCES1.FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgProvMapping.MasterTableView.GetColumn("PM_RESOURCES1.NPI").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgProvMapping.MasterTableView.GetColumn("PM_RESOURCES1.TITLE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgProvMapping.MasterTableView.GetColumn("PM_RESOURCES.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgProvMapping.MasterTableView.GetColumn("PM_RESOURCES.FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgProvMapping.MasterTableView.GetColumn("PM_RESOURCES.NPI").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgProvMapping.MasterTableView.GetColumn("PM_RESOURCES.TITLE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAthTrMap.MasterTableView.GetColumn("ATHLETIC_TRAINERS.LAST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAthTrMap.MasterTableView.GetColumn("ATHLETIC_TRAINERS.FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAthTrMap.MasterTableView.GetColumn("PM_RESOURCES1.ATHTRAINER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAthTrMap.MasterTableView.GetColumn("PM_RESOURCES1.BILLPROFRSTNAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAthTrMap.MasterTableView.GetColumn("PM_RESOURCES.BILLPROTITLE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAthTrMap.MasterTableView.GetColumn("PM_RESOURCES.BILLPRONPI").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith


        rgInsExcluRule.MasterTableView.GetColumn("INSURANCE_CARRIERS.INSEXCLCARNAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsExcluRule.MasterTableView.GetColumn("INSURANCE_CARRIERS.INSEXCLAMD_CAR_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsExcluRule.MasterTableView.GetColumn("INSURANCE_CARRIERS.INSEXCLAMD_CAR_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsExcluRule.MasterTableView.GetColumn("INSURANCE_CARRIERS.ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsExcluRule.MasterTableView.GetColumn("INSURANCE_CARRIERS.ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsExcluRule.MasterTableView.GetColumn("AMD_WRITEOFF_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgExclPrcCode.MasterTableView.GetColumn("PRC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgInsExclusionSoft.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsExclusionSoft.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERS.CPID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsExclusionSoft.MasterTableView.GetColumn("AMD_WRITEOFF_CODE_SOFT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsExclusionSoft.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERS.ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsExclusionSoft.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERS.ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInsExclusionSoft.MasterTableView.GetColumn("SOFT_PM_INSURANCE_CARRIERS.EMCID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgSoftExcProcCodes.MasterTableView.GetColumn("SOFT_PRC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgSoftExcProcCodes.MasterTableView.GetColumn("AMD_WRITEOFF_CODE_SOFT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith




        rgCPTExclusion.MasterTableView.GetColumn("CPT_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgCPTExclusion.MasterTableView.GetColumn("AMD_WRITEOFF_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgCPTReplace.MasterTableView.GetColumn("PRC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgCPTRepWith.MasterTableView.GetColumn("PRC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgRouting.MasterTableView.GetColumn("ORGANIZATION_USERS.USERNAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRouting.MasterTableView.GetColumn("CLAIMS_ENTRY_USER_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRouting.MasterTableView.GetColumn("AR_USER_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRouting.MasterTableView.GetColumn("PM_CLAIMS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRouting.MasterTableView.GetColumn("EXTERNAL_CLAIMS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRouting.MasterTableView.GetColumn("COUNSEL_CLAIMS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRouting.MasterTableView.GetColumn("ADS_CLAIMS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRouting.MasterTableView.GetColumn("ORGANIZATION_USERS.LAST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRouting.MasterTableView.GetColumn("ORGANIZATION_USERS.FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgMapCarriers.MasterTableView.GetColumn("AMD_EXT_CAR_LOOK_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgMapCarriers.MasterTableView.GetColumn("CARRIER_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapCarriers.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapCarriers.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapCarriers.MasterTableView.GetColumn("STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapCarriers.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapCarriers.MasterTableView.GetColumn("INSURANCE_CARRIERS.MAPCARCARNAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapCarriers.MasterTableView.GetColumn("INSURANCE_CARRIERS.MAPCARAMD_CAR_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapCarriers.MasterTableView.GetColumn("INSURANCE_CARRIERS.MAPCARADDRESS1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapCarriers.MasterTableView.GetColumn("INSURANCE_CARRIERS.MAPCARADDRESS2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapCarriers.MasterTableView.GetColumn("INSURANCE_CARRIERS.MAPCARCITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapCarriers.MasterTableView.GetColumn("INSURANCE_CARRIERS.MAPCARSTATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapCarriers.MasterTableView.GetColumn("INSURANCE_CARRIERS.MAPCARZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapCarriers.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapCarriers.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.PRIMARY_IDENTIFIER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapCarriers.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.MAPCARADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapCarriers.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.MAPCARADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgMapStudents.MasterTableView.GetColumn("carrier_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapStudents.MasterTableView.GetColumn("AMD_CAR_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapStudents.MasterTableView.GetColumn("ADDRESS1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapStudents.MasterTableView.GetColumn("ADDRESS2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapStudents.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapStudents.MasterTableView.GetColumn("STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMapStudents.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgHealthCenters.MasterTableView.GetColumn("HC_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgAddPrAllocCodes.MasterTableView.GetColumn("ALLOCATION_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAddPrAllocCodes.MasterTableView.GetColumn("ALLOCATION_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAddPrAllocCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

    End Sub

    '' Settings Tab

    Protected Sub rdfSettings_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfSettings.ItemCommand
        Dim cbPMOnly As CheckBox = DirectCast(e.DataFormItem.FindControl("cbPMOnly"), CheckBox)
        Dim ITcbPMOnly As CheckBox = DirectCast(e.DataFormItem.FindControl("ITcbPMOnly"), CheckBox)

        Dim ITcbADSAuto As CheckBox = DirectCast(e.DataFormItem.FindControl("ITcbADSAuto"), CheckBox)
        Dim cbADSAuto As CheckBox = DirectCast(e.DataFormItem.FindControl("cbADSAuto"), CheckBox)

        Dim cbADSReqDrOrd As CheckBox = DirectCast(e.DataFormItem.FindControl("cbADSReqDrOrd"), CheckBox)
        Dim ITcbADSReqDrOrd As CheckBox = DirectCast(e.DataFormItem.FindControl("ITcbADSReqDrOrd"), CheckBox)

        Dim cbADSReqRev As CheckBox = DirectCast(e.DataFormItem.FindControl("cbADSReqRev"), CheckBox)
        Dim ITcbADSReqRev As CheckBox = DirectCast(e.DataFormItem.FindControl("ITcbADSReqRev"), CheckBox)

        Dim cbITAMDFlag As CheckBox = DirectCast(e.DataFormItem.FindControl("cbITAMDFlag"), CheckBox)

        Dim cbITads270bchFlg As CheckBox = DirectCast(e.DataFormItem.FindControl("cbITads270bchFlg"), CheckBox)
        Dim cbETads270bchFlg As CheckBox = DirectCast(e.DataFormItem.FindControl("cbETads270bchFlg"), CheckBox)

        Dim cbETCounsel270RealTimeFlag As CheckBox = DirectCast(e.DataFormItem.FindControl("cbETCounsel270RealTimeFlag"), CheckBox)
        Dim cbITCounsel270RealTimeFlag As CheckBox = DirectCast(e.DataFormItem.FindControl("cbITCounsel270RealTimeFlag"), CheckBox)

        Dim cbETHeal270RealTimeFlag As CheckBox = DirectCast(e.DataFormItem.FindControl("cbETHeal270RealTimeFlag"), CheckBox)
        Dim cbITHeal270RealTimeFlag As CheckBox = DirectCast(e.DataFormItem.FindControl("cbITHeal270RealTimeFlag"), CheckBox)

        Dim cbETAdsAlloEditBillOpt As CheckBox = DirectCast(e.DataFormItem.FindControl("cbETAdsAlloEditBillOpt"), CheckBox)
        Dim cbINAdsAlloEditBillOpt As CheckBox = DirectCast(e.DataFormItem.FindControl("cbINAdsAlloEditBillOpt"), CheckBox)

        Dim cbETPmAlloEditBillOpt As CheckBox = DirectCast(e.DataFormItem.FindControl("cbETPmAlloEditBillOpt"), CheckBox)
        Dim cbINPmAlloEditBillOpt As CheckBox = DirectCast(e.DataFormItem.FindControl("cbINPmAlloEditBillOpt"), CheckBox)

        Dim cbETCounsAlloEditBillOpt As CheckBox = DirectCast(e.DataFormItem.FindControl("cbETCounsAlloEditBillOpt"), CheckBox)
        Dim cbINCounsAlloEditBillOpt As CheckBox = DirectCast(e.DataFormItem.FindControl("cbINCounsAlloEditBillOpt"), CheckBox)

        Dim cbBillNutFlag As CheckBox = DirectCast(e.DataFormItem.FindControl("cbBillNutFlag"), CheckBox)
        Dim ITcbBillNutFlag As CheckBox = DirectCast(e.DataFormItem.FindControl("ITcbBillNutFlag"), CheckBox)

        Dim cbETRequireEstPatFlag As CheckBox = DirectCast(e.DataFormItem.FindControl("cbETRequireEstPatFlag"), CheckBox)
        Dim cbINRequireEstPatFlag As CheckBox = DirectCast(e.DataFormItem.FindControl("cbINRequireEstPatFlag"), CheckBox)

        Dim cbETInjuryProgressFlag As CheckBox = DirectCast(e.DataFormItem.FindControl("cbETInjuryProgressFlag"), CheckBox)
        Dim cbITInjuryProgressFlag As CheckBox = DirectCast(e.DataFormItem.FindControl("cbITInjuryProgressFlag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsSettings.InsertParameters("PM_ONLY_USER_FLAG").DefaultValue = IIf(ITcbPMOnly.Checked = True, "Y", "N")
            edsSettings.InsertParameters("ADS_AUTO_WRITEOFF_PR_FLAG").DefaultValue = IIf(ITcbADSAuto.Checked = True, "Y", "N")
            edsSettings.InsertParameters("ADS_REQ_DR_ORDER_FLAG").DefaultValue = IIf(ITcbADSReqDrOrd.Checked = True, "Y", "N")
            edsSettings.InsertParameters("ADS_REQ_CHART_REV_FLAG").DefaultValue = IIf(ITcbADSReqRev.Checked = True, "Y", "N")
            edsSettings.InsertParameters("BILL_THROUGH_AMD_FLAG").DefaultValue = IIf(cbITAMDFlag.Checked = True, "Y", "N")

            edsSettings.InsertParameters("ADS_270_BATCH_FLAG").DefaultValue = IIf(cbITads270bchFlg.Checked = True, "Y", "N")
            edsSettings.InsertParameters("HEALTH_270_REAL_TIME_FLAG").DefaultValue = IIf(cbITHeal270RealTimeFlag.Checked = True, "Y", "N")
            edsSettings.InsertParameters("COUNSEL_270_REAL_TIME_FLAG").DefaultValue = IIf(cbITCounsel270RealTimeFlag.Checked = True, "Y", "N")
            edsSettings.InsertParameters("ADS_EDT_BILL_PAY_OPT_FLAG").DefaultValue = IIf(cbINAdsAlloEditBillOpt.Checked = True, "Y", "N")
            edsSettings.InsertParameters("PM_EDT_BILL_PAY_OPT_FLAG").DefaultValue = IIf(cbINPmAlloEditBillOpt.Checked = True, "Y", "N")
            edsSettings.InsertParameters("COUN_EDT_BILL_PAY_OPT_FLAG").DefaultValue = IIf(cbINCounsAlloEditBillOpt.Checked = True, "Y", "N")
            edsSettings.InsertParameters("BILL_NUTRI_FLAG").DefaultValue = IIf(ITcbBillNutFlag.Checked = True, "Y", "N")
            edsSettings.InsertParameters("REQUIRE_EST_PAT_FLAG").DefaultValue = IIf(cbINRequireEstPatFlag.Checked = True, "Y", "N")
            edsSettings.InsertParameters("INJURY_PROGRESS_REQ_FLAG").DefaultValue = IIf(cbITInjuryProgressFlag.Checked = True, "Y", "N")

            edsSettings.InsertParameters("ADS_270_REAL_TIME_FLAG").DefaultValue = "N"
            edsSettings.InsertParameters("HEALTH_270_BATCH_FLAG").DefaultValue = "N"
            edsSettings.InsertParameters("COUNSEL_270_BATCH_FLAG").DefaultValue = "N"
        ElseIf e.CommandName = "Update" Then
            edsSettings.UpdateParameters("PM_ONLY_USER_FLAG").DefaultValue = IIf(cbPMOnly.Checked = True, "Y", "N")
            edsSettings.UpdateParameters("ADS_AUTO_WRITEOFF_PR_FLAG").DefaultValue = IIf(cbADSAuto.Checked = True, "Y", "N")
            edsSettings.UpdateParameters("ADS_REQ_DR_ORDER_FLAG").DefaultValue = IIf(cbADSReqDrOrd.Checked = True, "Y", "N")
            edsSettings.UpdateParameters("ADS_REQ_CHART_REV_FLAG").DefaultValue = IIf(cbADSReqRev.Checked = True, "Y", "N")

            edsSettings.UpdateParameters("ADS_270_BATCH_FLAG").DefaultValue = IIf(cbETads270bchFlg.Checked = True, "Y", "N")
            edsSettings.UpdateParameters("HEALTH_270_REAL_TIME_FLAG").DefaultValue = IIf(cbETHeal270RealTimeFlag.Checked = True, "Y", "N")
            edsSettings.UpdateParameters("COUNSEL_270_REAL_TIME_FLAG").DefaultValue = IIf(cbETCounsel270RealTimeFlag.Checked = True, "Y", "N")
            edsSettings.UpdateParameters("ADS_EDT_BILL_PAY_OPT_FLAG").DefaultValue = IIf(cbETAdsAlloEditBillOpt.Checked = True, "Y", "N")
            edsSettings.UpdateParameters("PM_EDT_BILL_PAY_OPT_FLAG").DefaultValue = IIf(cbETPmAlloEditBillOpt.Checked = True, "Y", "N")
            edsSettings.UpdateParameters("COUN_EDT_BILL_PAY_OPT_FLAG").DefaultValue = IIf(cbETCounsAlloEditBillOpt.Checked = True, "Y", "N")
            edsSettings.UpdateParameters("BILL_NUTRI_FLAG").DefaultValue = IIf(cbBillNutFlag.Checked = True, "Y", "N")
            edsSettings.UpdateParameters("REQUIRE_EST_PAT_FLAG").DefaultValue = IIf(cbETRequireEstPatFlag.Checked = True, "Y", "N")
            edsSettings.UpdateParameters("INJURY_PROGRESS_REQ_FLAG").DefaultValue = IIf(cbETInjuryProgressFlag.Checked = True, "Y", "N")

            edsSettings.UpdateParameters("ADS_270_REAL_TIME_FLAG").DefaultValue = "N"
            edsSettings.UpdateParameters("HEALTH_270_BATCH_FLAG").DefaultValue = "N"
            edsSettings.UpdateParameters("COUNSEL_270_BATCH_FLAG").DefaultValue = "N"
        End If


    End Sub

    Protected Sub rdfSettings_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfSettings.ItemCreated
        If TypeOf e.Item Is RadDataFormInsertItem Then
            Dim InsertItem As RadDataFormInsertItem = DirectCast(e.Item, RadDataFormInsertItem)
            TryCast(InsertItem.FindControl("ITrntbNoOfCallFrAttmp"), RadNumericTextBox).Value = "0"
        End If
    End Sub
    Protected Sub cbITads270bchFlg_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim cbITads270bchFlg As CheckBox = TryCast(sender, CheckBox)
        Dim lblITDateOfMonth As Label = TryCast(cbITads270bchFlg.NamingContainer.FindControl("lblITDateOfMonth"), Label)
        Dim tdDateOfMonth As HtmlTableCell = TryCast(cbITads270bchFlg.NamingContainer.FindControl("tdDateOfMonth"), HtmlTableCell)

        cbITads270bchFlg.Attributes.Add("onClick", "return cbITads270bchFlg_onClick(this);")
        If cbITads270bchFlg.Checked = False Then
            lblITDateOfMonth.Text = ""
            tdDateOfMonth.Style.Add("visibility", "hidden")
        Else
            lblITDateOfMonth.Text = "Date of Month"
            tdDateOfMonth.Style.Add("visibility", "")
        End If
    End Sub

    Protected Sub cbETads270bchFlg_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim cbETads270bchFlg As CheckBox = TryCast(sender, CheckBox)
        Dim lblETDateOfMonth As Label = TryCast(cbETads270bchFlg.NamingContainer.FindControl("lblETDateOfMonth"), Label)
        Dim tdETDateOfMonth As HtmlTableCell = TryCast(cbETads270bchFlg.NamingContainer.FindControl("tdETDateOfMonth"), HtmlTableCell)

        cbETads270bchFlg.Attributes.Add("onClick", "return cbETads270bchFlg_onClick(this);")
        If cbETads270bchFlg.Checked = False Then
            lblETDateOfMonth.Text = ""
            tdETDateOfMonth.Style.Add("visibility", "hidden")
        Else
            lblETDateOfMonth.Text = "Date of Month"
            tdETDateOfMonth.Style.Add("visibility", "")
        End If
    End Sub

    Protected Sub ITrcbADSBillMeth_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim ITrcbADSBillMeth As RadComboBox = TryCast(sender, RadComboBox)

        Dim ITrfvADSBillStDate As RequiredFieldValidator = TryCast(ITrcbADSBillMeth.NamingContainer.FindControl("ITrfvADSBillStDate"), RequiredFieldValidator)
        Dim ITlblrfADSBillStDate As Label = TryCast(ITrcbADSBillMeth.NamingContainer.FindControl("ITlblrfADSBillStDate"), Label)

        If ITrcbADSBillMeth.SelectedValue = "NONE" Then
            ITrfvADSBillStDate.Enabled = False
            ITlblrfADSBillStDate.Text = ""
        ElseIf ITrcbADSBillMeth.SelectedValue = "CLIENT" Then
            ITrfvADSBillStDate.Enabled = True
            ITlblrfADSBillStDate.Text = "*"
        End If
    End Sub

    Protected Sub rcbADSBillMeth_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim rcbADSBillMeth As RadComboBox = TryCast(sender, RadComboBox)

        Dim rfvADSBillStDate As RequiredFieldValidator = TryCast(rcbADSBillMeth.NamingContainer.FindControl("rfvADSBillStDate"), RequiredFieldValidator)
        Dim lblrfADSBillStDate As Label = TryCast(rcbADSBillMeth.NamingContainer.FindControl("lblrfADSBillStDate"), Label)

        If rcbADSBillMeth.SelectedValue = "NONE" Then
            rfvADSBillStDate.Enabled = False
            lblrfADSBillStDate.Text = ""
        ElseIf rcbADSBillMeth.SelectedValue = "CLIENT" Then
            rfvADSBillStDate.Enabled = True
            lblrfADSBillStDate.Text = "*"
        End If
    End Sub

    Protected Sub rdfSettings_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfSettings.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rdfSettings_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfSettings.ItemInserted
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

    Protected Sub rdfSettings_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfSettings.ItemUpdated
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

    Protected Sub rdfSettings_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfSettings.PreRender
        If hfGroupId.Value <> "" Then
            If rdfSettings.Items.Count > 0 Then
                hfSetid.Value = "Y"
                rdfSettings.Items(0).Edit = True
                rdfSettings.Rebind()
                ''    rgEDIAdd.Rebind()
            Else
                hfSetid.Value = "N"
                rdfSettings.IsItemInserted = True
                rdfSettings.Rebind()
                ''   rgEDIAdd.Rebind()
            End If
        End If
    End Sub

    Protected Sub edsSettings_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsSettings.Inserting
        If TryCast(e.Entity, PMBillingSetupModel.GROUP_AMD_BILLING_INFO).WRK_TIME_ZONE_ID = 0 Then
            TryCast(e.Entity, PMBillingSetupModel.GROUP_AMD_BILLING_INFO).WRK_TIME_ZONE_ID = Nothing
        End If
    End Sub

    Protected Sub edsSettings_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSettings.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    '' Commented the EDI Addressed Grid on 25-Feb-2016

    'Protected Sub edsEDIAdd_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsEDIAdd.Inserting, edsEDIAdd.Updating
    '    DirectCast(e.Entity, PMBillingSetupModel.EDI_837_ADDRESSES).GRP_AMD_BIL_INFO_ID = rdfSettings.DataKeyValues(rdfSettings.EditIndex)("GRP_AMD_BIL_INFO_ID")
    'End Sub

    'Protected Sub edsEDIAdd_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEDIAdd.Inserted, edsEDIAdd.Updated
    '    If e.Exception Is Nothing Then
    '        ediaddid = DirectCast(e.Entity, PMBillingSetupModel.EDI_837_ADDRESSES).EDI_837_ADD_ID
    '    End If
    'End Sub

    'Protected Sub edsEDIAdd_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEDIAdd.Selecting
    '    If rdfSettings.Items.Count > 0 Then
    '        If e.DataSource.Where <> String.Empty Then
    '            e.DataSource.Where += " AND "

    '            If rgEDIAdd.MasterTableView.FilterExpression <> "" Then
    '                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgEDIAdd, e.DataSource.Where).ToUpper
    '            End If

    '        End If
    '        e.DataSource.Where += "it.GRP_AMD_BIL_INFO_ID = " & If(rdfSettings.DataKeyValues(rdfSettings.EditIndex)("GRP_AMD_BIL_INFO_ID") Is Nothing, "0", rdfSettings.DataKeyValues(rdfSettings.EditIndex)("GRP_AMD_BIL_INFO_ID"))
    '    Else
    '        e.DataSource.Where += "it.GRP_AMD_BIL_INFO_ID = 0"
    '    End If
    'End Sub

    'Protected Sub rgEDIAdd_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEDIAdd.ItemCommand
    '    If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
    '        If e.Item.ItemIndex <> -1 Then
    '            ediaddid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EDI_837_ADD_ID").ToString
    '        End If
    '    End If

    '    If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
    '        ediaddid = ""
    '    End If
    '    If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
    '        rgEDIAdd.ClientSettings.Selecting.AllowRowSelect = False
    '    Else
    '        rgEDIAdd.ClientSettings.Selecting.AllowRowSelect = True
    '    End If

    '    If e.CommandName = "InitInsert" Then
    '        ClearFilter(rgEDIAdd)
    '        rgEDIAdd.AllowFilteringByColumn = False
    '        rgEDIAdd.MasterTableView.ClearSelectedItems()
    '        rgEDIAdd.Rebind()
    '    End If

    '    If e.CommandName = "ShowFilter" Then
    '        rgEDIAdd.AllowFilteringByColumn = True
    '        TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIShowFilter"), LinkButton).Text = "Hide Filter"
    '        TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIShowFilter"), LinkButton).CommandName = "RemoveFilter"
    '        rgEDIAdd.Rebind()
    '    ElseIf e.CommandName = "RemoveFilter" Then
    '        rgEDIAdd.AllowFilteringByColumn = False
    '        ClearFilter(rgEDIAdd)
    '        TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIShowFilter"), LinkButton).Text = "Show Filter"
    '        TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIShowFilter"), LinkButton).CommandName = "ShowFilter"
    '        rgEDIAdd.Rebind()
    '    ElseIf e.CommandName = "ClearFilter" Then
    '        ClearFilter(rgEDIAdd)
    '        rgEDIAdd.Rebind()
    '        rgEDIAdd.AllowFilteringByColumn = True
    '    End If
    'End Sub

    'Protected Sub rgEDIAdd_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEDIAdd.ItemDataBound
    '    If TypeOf e.Item Is GridDataItem Then
    '        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
    '        Dim cmditem As GridCommandItem = DirectCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

    '        ''To hide edit and delete button  while editing
    '        If rgEDIAdd.EditIndexes.Count > 0 Or rgEDIAdd.MasterTableView.IsItemInserted Then
    '            Dim imgEdit As ImageButton = TryCast(dataitem("EDIAddEditCmdClmn").Controls(0), ImageButton)
    '            If Not e.Item.IsInEditMode Then
    '                imgEdit.Visible = False
    '                TryCast(dataitem("EDIAddDelCmdClmn").Controls(0), ImageButton).Visible = False
    '            End If
    '        End If

    '        '' hide add button and show edited field
    '        If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
    '            DirectCast(cmditem.FindControl("lnkEDICmdItmTxt"), LinkButton).Text = "Edit EDI Address : " + DataBinder.Eval(e.Item.DataItem, "ADDRESS_TYPE").ToString
    '            DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
    '            DirectCast(cmditem.FindControl("lnkEDIShowFilter"), LinkButton).Visible = False
    '            DirectCast(cmditem.FindControl("lnkEDIClearFilter"), LinkButton).Visible = False
    '            DirectCast(cmditem.FindControl("lnkEDICmdItmTxt"), LinkButton).OnClientClick = "return false"
    '            DirectCast(cmditem.FindControl("lnkEDICmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
    '        End If

    '        If e.Item.OwnerTableView.IsItemInserted Then
    '            DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
    '            DirectCast(cmditem.FindControl("lnkEDIShowFilter"), LinkButton).Visible = False
    '            DirectCast(cmditem.FindControl("lnkEDIClearFilter"), LinkButton).Visible = False
    '            DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
    '            DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
    '            DirectCast(cmditem.FindControl("lnkEDICmdItmTxt"), LinkButton).OnClientClick = "return false"
    '            DirectCast(cmditem.FindControl("lnkEDICmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
    '        End If

    '        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEDIAdd.MasterTableView.IsItemInserted Then
    '            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
    '            Dim rcbAddType As RadComboBox = TryCast(editItem("ADDRESS_TYPE").FindControl("rcbAddType"), RadComboBox)
    '            rcbAddType.Focus()
    '            TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 106
    '            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 107
    '            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    '        End If
    '    End If

    '    If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEDIAdd.MasterTableView.IsItemInserted Then
    '        Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
    '        Dim rcbAddType As RadComboBox = TryCast(editItem("ADDRESS_TYPE").FindControl("rcbAddType"), RadComboBox)
    '        rcbAddType.Focus()
    '        TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 106
    '        TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 107
    '        TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    '    End If
    'End Sub

    'Protected Sub rgEDIAdd_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEDIAdd.ItemDeleted
    '    If e.Exception IsNot Nothing Then
    '        e.ExceptionHandled = True
    '        If e.Exception.InnerException IsNot Nothing Then
    '            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
    '        Else
    '            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
    '        End If
    '    End If
    'End Sub

    'Protected Sub rgEDIAdd_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEDIAdd.ItemInserted
    '    If e.Exception IsNot Nothing Then
    '        e.ExceptionHandled = True
    '        e.KeepInInsertMode = True
    '        If e.Exception.InnerException IsNot Nothing Then
    '            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
    '        Else
    '            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
    '        End If
    '    End If
    'End Sub

    'Protected Sub rgEDIAdd_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEDIAdd.ItemUpdated
    '    If e.Exception IsNot Nothing Then
    '        e.ExceptionHandled = True
    '        e.KeepInEditMode = True
    '        If e.Exception.InnerException IsNot Nothing Then
    '            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
    '        Else
    '            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
    '        End If
    '    End If
    'End Sub

    'Protected Sub rgEDIAdd_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEDIAdd.PreRender
    '    If ediaddid = "" Then
    '        If rgEDIAdd.Items.Count > 0 And rgEDIAdd.EditIndexes.Count = 0 And Not rgEDIAdd.MasterTableView.IsItemInserted And rgEDIAdd.SelectedIndexes.Count = 0 Then
    '            rgEDIAdd.Items(0).Selected = True
    '            rgEDIAdd.SelectedIndexes.Add(0)
    '            rgEDIAdd.Items(0).FireCommandEvent("RowClick", "")
    '        End If
    '    Else
    '        If rgEDIAdd.MasterTableView.FindItemByKeyValue("EDI_837_ADD_ID", Convert.ToInt32(ediaddid)) IsNot Nothing Then
    '            rgEDIAdd.MasterTableView.FindItemByKeyValue("EDI_837_ADD_ID", Convert.ToInt32(ediaddid)).Selected = True
    '        End If

    '    End If

    '    If rgEDIAdd.AllowFilteringByColumn Then
    '        TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIShowFilter"), LinkButton).Text = "Hide Filter"
    '        TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIShowFilter"), LinkButton).CommandName = "RemoveFilter"
    '    ElseIf Not rgEDIAdd.AllowFilteringByColumn Then
    '        TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIShowFilter"), LinkButton).CommandName = "ShowFilter"
    '        TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIShowFilter"), LinkButton).Text = "Show Filter"
    '        TryCast(rgEDIAdd.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEDIClearFilter"), LinkButton).Visible = False
    '    End If
    'End Sub

    '' Ins Carriers Tab

    Protected Sub rbDownAMD_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbDownAMD.Click
        If hfGroupId.Value <> "" Then
            rgInsCarriers.DataSourceID = ""
            Try
                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                cmd = New OracleCommand("amd_pkg.amd_import_carriers", con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_GRP_ID", OracleType.VarChar, 10).Value = hfGroupId.Value
                con.Open()
                cmd.ExecuteNonQuery()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in Downloading.")
            Finally
                con.Close()
                cmd.Dispose()
            End Try
            rgInsCarriers.DataSourceID = "edsInsCarriers"
            rgInsCarriers.Rebind()
        End If
    End Sub

    '' Ins Mapping Tab

    Protected Sub edsInsMapping_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsInsMapping.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgInsMapping.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgInsMapping, e.DataSource.Where).ToUpper
            End If


        End If
        e.DataSource.Where += "it.INS_CAR_ID IS NOT NULL AND it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub edsInsMapping_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInsMapping.Inserted, edsInsMapping.Updated
        If e.Exception Is Nothing Then
            inscarbilidAMD = DirectCast(e.Entity, PMBillingSetupModel.INS_CAR_BILLING_LOOKUP).INS_CAR_BIL_ID
        End If
    End Sub

    Protected Sub edsInsMapping_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsInsMapping.Inserting
        TryCast(e.Entity, PMBillingSetupModel.INS_CAR_BILLING_LOOKUP).INS_CAR_ID = hfInsCarId.Value
        TryCast(e.Entity, PMBillingSetupModel.INS_CAR_BILLING_LOOKUP).BILLING_INS_CAR_ID = hfBillInsCarId.Value
    End Sub

    Protected Sub rgInsMapping_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInsMapping.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                inscarbilidAMD = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INS_CAR_BIL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            inscarbilidAMD = ""

        End If

        If e.CommandName = "InitInsert" Then
            ClearFilter(rgInsMapping)
            rgInsMapping.AllowFilteringByColumn = False
            rgInsMapping.MasterTableView.ClearSelectedItems()
            rgInsMapping.Rebind()
        End If
        If e.CommandName = "ShowFilter" Then
            rgInsMapping.AllowFilteringByColumn = True
            TryCast(rgInsMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsMapShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInsMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsMapShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgInsMapping.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgInsMapping.AllowFilteringByColumn = False
            ClearFilter(rgInsMapping)
            TryCast(rgInsMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsMapShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInsMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsMapShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgInsMapping.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgInsMapping)
            rgInsMapping.Rebind()
            rgInsMapping.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgInsMapping_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInsMapping.PreRender
        If inscarbilidAMD = "" Then
            If rgInsMapping.Items.Count > 0 And rgInsMapping.EditIndexes.Count = 0 And Not rgInsMapping.MasterTableView.IsItemInserted And rgInsMapping.SelectedIndexes.Count = 0 Then
                rgInsMapping.Items(0).Selected = True
                rgInsMapping.SelectedIndexes.Add(0)
                rgInsMapping.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgInsMapping.MasterTableView.FindItemByKeyValue("INS_CAR_BIL_ID", Convert.ToInt32(inscarbilidAMD)) IsNot Nothing Then
                rgInsMapping.MasterTableView.FindItemByKeyValue("INS_CAR_BIL_ID", Convert.ToInt32(inscarbilidAMD)).Selected = True
            End If

        End If

        If rgInsMapping.AllowFilteringByColumn Then
            TryCast(rgInsMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsMapShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInsMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsMapShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgInsMapping.AllowFilteringByColumn Then
            TryCast(rgInsMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsMapShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgInsMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsMapShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInsMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsMapClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgInsMapping_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInsMapping.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim cmditem As GridCommandItem = DirectCast(rgInsMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            ''  Dim imgDelete As ImageButton = TryCast(dataItem("VitalRangesDelCommandColumn1").Controls(0), ImageButton)
            If e.Item.OwnerTableView.IsItemInserted = True And Not e.Item.IsInEditMode Then
                DirectCast(cmditem.FindControl("lnkInsMapShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsMapClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsMapCmdItmTxt"), LinkButton).Text = "Add New Mapping"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsMapCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkInsMapCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If rgInsMapping.EditIndexes.Count > 0 Or rgInsMapping.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("InsMapDelCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                End If
            End If
        End If


        If TypeOf e.Item Is GridEditableItem AndAlso rgInsMapping.MasterTableView.IsItemInserted And e.Item.IsInEditMode = True Then

            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rcbCarrierName As RadComboBox = TryCast(editItem.FindControl("rcbCarrierName"), RadComboBox)
            rcbCarrierName.Focus()
            TryCast(editItem.FindControl("ibInsMapAMDUpdate"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("ibInsMapAMDCancel"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("ibInsMapAMDCancel"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

    End Sub

    Protected Sub rgInsMapping_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgInsMapping.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInsMapping_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgInsMapping.ItemInserted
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

    Protected Sub rgInsMapping_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgInsMapping.ItemUpdated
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

    Protected Sub edsInsMappingSoft_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInsMappingSoft.Inserted, edsInsMappingSoft.Updated
        If e.Exception Is Nothing Then
            inscarbilidsoft = DirectCast(e.Entity, PMBillingSetupModel.INS_CAR_BILLING_LOOKUP).INS_CAR_BIL_ID
        End If
    End Sub

    Protected Sub edsInsMappingSoft_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsInsMappingSoft.Inserting
        TryCast(e.Entity, PMBillingSetupModel.INS_CAR_BILLING_LOOKUP).PM_INS_CAR_ID = hfPMInsCarId.Value
        TryCast(e.Entity, PMBillingSetupModel.INS_CAR_BILLING_LOOKUP).BILLING_PM_INS_CAR_ID = hfBillPMInsCarId.Value
    End Sub

    Protected Sub edsInsMappingSoft_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsInsMappingSoft.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgInsMappingSoft.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgInsMappingSoft, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += "it.PM_INS_CAR_ID IS NOT NULL AND it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgInsMappingSoft_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInsMappingSoft.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                inscarbilidsoft = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INS_CAR_BIL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            inscarbilidsoft = ""
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilter(rgInsMappingSoft)
            rgInsMappingSoft.AllowFilteringByColumn = False
            rgInsMappingSoft.MasterTableView.ClearSelectedItems()
            rgInsMappingSoft.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgInsMappingSoft.AllowFilteringByColumn = True
            TryCast(rgInsMappingSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsSoftShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInsMappingSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsSoftShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgInsMappingSoft.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgInsMappingSoft.AllowFilteringByColumn = False
            ClearFilter(rgInsMappingSoft)
            TryCast(rgInsMappingSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsSoftShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInsMappingSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsSoftShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgInsMappingSoft.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgInsMappingSoft)
            rgInsMappingSoft.Rebind()
            rgInsMappingSoft.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgInsMappingSoft_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInsMappingSoft.PreRender
        If inscarbilidsoft = "" Then
            If rgInsMappingSoft.Items.Count > 0 And rgInsMappingSoft.EditIndexes.Count = 0 And Not rgInsMappingSoft.MasterTableView.IsItemInserted And rgInsMappingSoft.SelectedIndexes.Count = 0 Then
                rgInsMappingSoft.Items(0).Selected = True
                rgInsMappingSoft.SelectedIndexes.Add(0)
                rgInsMappingSoft.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgInsMappingSoft.MasterTableView.FindItemByKeyValue("INS_CAR_BIL_ID", Convert.ToInt32(inscarbilidsoft)) IsNot Nothing Then
                rgInsMappingSoft.MasterTableView.FindItemByKeyValue("INS_CAR_BIL_ID", Convert.ToInt32(inscarbilidsoft)).Selected = True
            End If
        End If

        If rgInsMappingSoft.AllowFilteringByColumn Then
            TryCast(rgInsMappingSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsSoftShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInsMappingSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsSoftShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgInsMappingSoft.AllowFilteringByColumn Then
            TryCast(rgInsMappingSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsSoftShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgInsMappingSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsSoftShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInsMappingSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsSoftClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgInsMappingSoft_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInsMappingSoft.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim cmditem As GridCommandItem = DirectCast(rgInsMappingSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = True And Not e.Item.IsInEditMode Then
                DirectCast(cmditem.FindControl("lnkInsSoftShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsSoftClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsSoftCmdItmTxt"), LinkButton).Text = "Add New Mapping"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsSoftCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("rbMapBCBS"), RadButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsSoftCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If rgInsMappingSoft.EditIndexes.Count > 0 Or rgInsMappingSoft.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("InsMapDelCmdClmn1").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                End If
            End If
        End If


        If TypeOf e.Item Is GridEditableItem AndAlso rgInsMappingSoft.MasterTableView.IsItemInserted And e.Item.IsInEditMode = True Then

            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)


            Dim rcbSoftCarrierName As RadComboBox = TryCast(editItem.FindControl("rcbSoftCarrierName"), RadComboBox)
            Dim rcbSoftCarrierName1 As RadComboBox = TryCast(editItem.FindControl("rcbSoftCarrierName1"), RadComboBox)

            rcbSoftCarrierName.Focus()
            TryCast(editItem.FindControl("ibInsMapSoftUpdate"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("ibInsMapSoftCancel"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("ibInsMapSoftCancel"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

    End Sub

    Protected Sub rgInsMappingSoft_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgInsMappingSoft.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInsMappingSoft_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgInsMappingSoft.ItemInserted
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

    Protected Sub rgInsMappingSoft_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgInsMappingSoft.ItemUpdated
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

    '' Pro Mapping Tab

    Protected Sub edsProvMap_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProvMap.Inserted, edsProvMap.Updated
        If e.Exception Is Nothing Then
            pmprovbilllokup = DirectCast(e.Entity, PMBillingSetupModel.PM_PROV_BILLING_LOOKUP).PM_PROV_BIL_LOOK_ID
        End If
    End Sub

    Protected Sub edsProvMap_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsProvMap.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgProvMapping.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgProvMapping, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub ClearFilter(ByVal filtergrid As RadGrid)
        For Each HCCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf HCCol Is GridTemplateColumn Then
                Dim HCClumn As GridTemplateColumn = TryCast(HCCol, GridTemplateColumn)
                HCClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgProvMapping_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgProvMapping.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgProvMapping.AllowFilteringByColumn = True
            TryCast(rgProvMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProvMapShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgProvMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProvMapShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgProvMapping.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgProvMapping.AllowFilteringByColumn = False
            ClearFilter(rgProvMapping)
            TryCast(rgProvMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProvMapShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgProvMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProvMapShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgProvMapping.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgProvMapping)
            rgProvMapping.Rebind()
            rgProvMapping.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilter(rgProvMapping)
            rgProvMapping.AllowFilteringByColumn = False
            rgProvMapping.MasterTableView.ClearSelectedItems()
            rgProvMapping.Rebind()
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                pmprovbilllokup = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_PROV_BIL_LOOK_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            pmprovbilllokup = ""
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgProvMapping.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgProvMapping.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgProvMapping_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgProvMapping.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgProvMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgProvMapping.EditIndexes.Count > 0 Or rgProvMapping.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("ProvMapEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("ProvMapDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkProvMapCmdItmTxt"), LinkButton).Text = "Edit Prov Mapping : " + DataBinder.Eval(e.Item.DataItem, "PM_RESOURCES1.NAME").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkProvMapShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkProvMapClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkProvMapCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkProvMapCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkProvMapShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkProvMapClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkProvMapCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkProvMapCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgProvMapping.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbProvName As RadComboBox = TryCast(editItem("PM_RESOURCES1.NAME").FindControl("rcbProvName"), RadComboBox)
                rcbProvName.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgProvMapping.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rcbBillProvName As RadComboBox = TryCast(editItem("PM_RESOURCES.NAME").FindControl("rcbBillProvName"), RadComboBox)
            rcbBillProvName.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgProvMapping_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgProvMapping.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgProvMapping_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgProvMapping.ItemInserted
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

    Protected Sub rgProvMapping_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgProvMapping.ItemUpdated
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

    Protected Sub rgProvMapping_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgProvMapping.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgProvMapping.AllowFilteringByColumn Then
                TryCast(rgProvMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProvMapShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgProvMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProvMapShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgProvMapping.AllowFilteringByColumn Then
                TryCast(rgProvMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProvMapShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgProvMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProvMapShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgProvMapping.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProvMapClearFilter"), LinkButton).Visible = False
            End If
        End If

        If pmprovbilllokup = "" Then
            If rgProvMapping.Items.Count > 0 And rgProvMapping.EditIndexes.Count = 0 And Not rgProvMapping.MasterTableView.IsItemInserted And rgProvMapping.SelectedIndexes.Count = 0 Then
                rgProvMapping.Items(0).Selected = True
                rgProvMapping.SelectedIndexes.Add(0)
                rgProvMapping.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgProvMapping.MasterTableView.FindItemByKeyValue("PM_PROV_BIL_LOOK_ID", Convert.ToInt32(pmprovbilllokup)) IsNot Nothing Then
                rgProvMapping.MasterTableView.FindItemByKeyValue("PM_PROV_BIL_LOOK_ID", Convert.ToInt32(pmprovbilllokup)).Selected = True
            End If

        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTrainerBill(ByVal GrpID As String, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of TrainerBill)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daTrainer As New OracleDataAdapter
        Dim dsTrainer As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim TrainerList As New System.Collections.Generic.List(Of TrainerBill)
        Dim l_Trainer As New TrainerBill
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Trainer = New TrainerBill
            l_Trainer.ErrMsg = "Session Expired"
            TrainerList.Add(l_Trainer)
            Return TrainerList
        End If

        If sortExpression <> "" Then
            l_sortExpression = "ORDER BY " & sortExpression & ",bill_ath_trainer_car_id"
        Else
            l_sortExpression = "ORDER BY vivature_payer_desc,bill_ath_trainer_car_id " & ""
        End If

        For Each expression As GridFilterExpression In filterExpList

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)

            If filterExpressionVal <> "" Then
                filterExpressionVal = Replace(filterExpressionVal, "rend_name_first", "UPPER(rend_name_first)")
                filterExpressionVal = Replace(filterExpressionVal, "rend_name_last", "UPPER(rend_name_last)")
                filterExpressionVal = Replace(filterExpressionVal, "address_1", "UPPER(address_1)")
                filterExpressionVal = Replace(filterExpressionVal, "address_2", "UPPER(address_2)")
                filterExpressionVal = Replace(filterExpressionVal, "city", "UPPER(city)")
            End If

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

            query = " SELECT " &
                                    " q.* " &
                                    " , Count(*) OVER() usercnt" &
                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                    " FROM ( " &
                                    " SELECT " &
                                          " hc.hc_name " &
                                          " , pic.vivature_payer_desc" &
                                          " , pic.id_payer " &
                                          " , pic.address_1 " &
                                          " , pic.address_2 " &
                                          " , pic.city " &
                                          " , pic.state " &
                                          " , pic.zip " &
                                          " , batc.bill_ath_trainer_car_id " &
                                          " , batc.rend_npi_type " &
                                          " , batc.rend_npi " &
                                          " , batc.rend_name_first " &
                                          " , batc.rend_name_last " &
                                    " FROM " &
                                          " bill_ath_train_carriers batc " &
                                          " JOIN health_centers           hc    ON    ( hc.hc_id = batc.hc_id ) " &
                                          " JOIN pm_insurance_carriers    pic   ON    ( pic.pm_ins_car_id = batc.pm_ins_car_id ) " &
                                    " WHERE " &
                                          " batc.grp_id = " & GrpID &
                    " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            daTrainer.SelectCommand = cmd
            daTrainer.Fill(dsTrainer)

            For Each drTrainer As DataRow In dsTrainer.Tables(0).Rows
                l_Trainer = New TrainerBill
                l_Trainer.hc_name = drTrainer("hc_name").ToString
                l_Trainer.vivature_payer_desc = drTrainer("vivature_payer_desc").ToString
                l_Trainer.id_payer = drTrainer("id_payer").ToString
                l_Trainer.address_1 = drTrainer("address_1").ToString
                l_Trainer.address_2 = drTrainer("address_2").ToString
                l_Trainer.city = drTrainer("city").ToString
                l_Trainer.state = drTrainer("state").ToString
                l_Trainer.zip = drTrainer("zip").ToString
                l_Trainer.bill_ath_trainer_car_id = drTrainer("bill_ath_trainer_car_id").ToString
                l_Trainer.rend_npi_type = drTrainer("rend_npi_type").ToString
                l_Trainer.rend_npi = drTrainer("rend_npi").ToString
                l_Trainer.rend_name_first = drTrainer("rend_name_first").ToString
                l_Trainer.rend_name_last = drTrainer("rend_name_last").ToString
                l_Trainer.ErrMsg = "SUCCESS"
                TrainerList.Add(l_Trainer)
            Next

        Catch ex As Exception
            l_Trainer = New TrainerBill
            l_Trainer.ErrMsg = ex.Message.ToString.Replace("""", "'")
            TrainerList.Add(l_Trainer)
        Finally
            dsTrainer.Clear()
            daTrainer.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return TrainerList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function InsTrainerBill(ByVal GrpID As String, ByVal bill_ath_trainer_id As String, ByVal healthcenID As String, ByVal inscarID As String, ByVal rendNPIType As String, ByVal rendNPI As String, ByVal rendFirstName As String, ByVal rendLastName As String, ByVal mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_trainerID As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If

        Try
            Dim query = " BEGIN " &
                                " IF :P_MODE = 'INSERT' THEN " &
                                        " INSERT INTO bill_ath_train_carriers " &
                                        " ( " &
                                                " hc_id " &
                                                " , pm_ins_car_id " &
                                                " , grp_id " &
                                                " , rend_npi_type " &
                                                " , rend_npi " &
                                                " , rend_name_first " &
                                                " , rend_name_last " &
                                        " ) " &
                                        " VALUES ( " &
                                                " :P_HC_ID " &
                                                " , :P_PM_INS_CAR_ID " &
                                                " , :P_GRP_ID " &
                                                " , :P_REND_NPI_TYPE " &
                                                " , :P_REND_NPI " &
                                                " , :P_REND_FIRST_NAME " &
                                                " , :P_REND_LAST_NAME " &
                                        " ) " &
                                        " RETURNING bill_ath_trainer_car_id INTO :P_BILL_ATH_TRAINER_ID ; " &
                                " ELSIF :P_MODE = 'DELETE' THEN " &
                                        " DELETE FROM bill_ath_train_carriers WHERE bill_ath_trainer_car_id = :P_BILL_ATH_TRAINER_ID ; " &
                                " END IF ; " &
                                " :P_MESSAGE := 'SUCCESS' ; " &
                        " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                                " :P_MESSAGE := ' Error in saving Carriers - ' || SQLERRM ; " &
                        " ROLLBACK ; " &
                        " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_trainerID = New OracleParameter("P_BILL_ATH_TRAINER_ID", OracleType.Number, 10)
            l_trainerID.Direction = ParameterDirection.InputOutput
            If bill_ath_trainer_id = "" Then
                l_trainerID.Value = DBNull.Value
            Else
                l_trainerID.Value = bill_ath_trainer_id
            End If
            cmd.Parameters.Add(l_trainerID)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(GrpID <> "", GrpID, DBNull.Value)
            cmd.Parameters.Add("P_HC_ID", OracleType.Number, 10).Value = IIf(healthcenID <> "", healthcenID, DBNull.Value)
            cmd.Parameters.Add("P_PM_INS_CAR_ID", OracleType.Number, 10).Value = IIf(inscarID <> "", inscarID, DBNull.Value)
            cmd.Parameters.Add("P_REND_NPI_TYPE", OracleType.VarChar, 10).Value = IIf(rendNPIType <> "", rendNPIType, DBNull.Value)
            cmd.Parameters.Add("P_REND_NPI", OracleType.VarChar, 80).Value = IIf(rendNPI <> "", rendNPI, DBNull.Value)
            cmd.Parameters.Add("P_REND_FIRST_NAME", OracleType.VarChar, 35).Value = IIf(rendFirstName <> "", rendFirstName, DBNull.Value)
            cmd.Parameters.Add("P_REND_LAST_NAME", OracleType.VarChar, 60).Value = IIf(rendLastName <> "", rendLastName, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If mode <> "DELETE" Then
                    result = result + "|" + l_trainerID.Value.ToString
                End If
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetHealthCentre(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_connstr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("GrpID").ToString <> "" Then

            query = " SELECT " &
                             " hc_id " &
                             " , hc_name " &
                    " FROM " &
                            " health_centers       " &
                    " WHERE " &
                            " athletic_billing_center_flag = 'Y' " &
                            " AND grp_id = '" & context("GrpID").ToString & "' "

            Dim con As New OracleConnection
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("hc_name").ToString()
                    itemData.Value = dtRow("hc_id").ToString()
                    itemData.Attributes("hc_name") = dtRow("hc_name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetInsurance(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_connstr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" And context("HCID").ToString <> "" Then

            matchStr = context("matchStr").ToString.ToUpper & "%"

            query = " SELECT " &
                             " pm.pm_ins_car_id " &
                             ", pm.vivature_payer_desc " &
                             ", pm.id_payer" &
                             ", pm.state" &
                             ", pm.address_1" &
                             ", pm.address_2" &
                             ", pm.city" &
                             ", pm.zip" &
                    " FROM " &
                            " pm_insurance_carriers pm" &
                    " WHERE " &
                            " pm.vivature_payer_desc LIKE '" & matchStr & "'" &
                            " AND NOT EXISTS (SELECT 1 FROM bill_ath_train_carriers batc WHERE batc.pm_ins_car_id = pm.pm_ins_car_id AND batc.hc_id = " & context("HCID").ToString & ") "

            Dim con As New OracleConnection
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("vivature_payer_desc").ToString()
                    itemData.Value = dtRow("pm_ins_car_id").ToString()
                    itemData.Attributes("vivature_payer_desc") = dtRow("vivature_payer_desc").ToString()
                    itemData.Attributes("id_payer") = dtRow("id_payer").ToString()
                    itemData.Attributes("address_1") = dtRow("address_1").ToString()
                    itemData.Attributes("address_2") = dtRow("address_2").ToString()
                    itemData.Attributes("city") = dtRow("city").ToString()
                    itemData.Attributes("state") = dtRow("state").ToString()
                    itemData.Attributes("zip") = dtRow("zip").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    Public Class TrainerBill
        Private _hc_name As String
        Private _vivature_payer_desc As String
        Private _bill_ath_trainer_car_id As String
        Private _rend_npi_type As String
        Private _id_payer As String
        Private _address_1 As String
        Private _address_2 As String
        Private _city As String
        Private _state As String
        Private _zip As String
        Private _rend_npi As String
        Private _rend_name_first As String
        Private _rend_name_last As String
        Private _errMsg As String

        Public Property hc_name() As String
            Get
                Return Me._hc_name
            End Get
            Set(ByVal value As String)
                If Me._hc_name <> value Then
                    Me._hc_name = value
                End If
            End Set
        End Property

        Public Property vivature_payer_desc() As String
            Get
                Return Me._vivature_payer_desc
            End Get
            Set(ByVal value As String)
                If Me._vivature_payer_desc <> value Then
                    Me._vivature_payer_desc = value
                End If
            End Set
        End Property

        Public Property bill_ath_trainer_car_id() As String
            Get
                Return Me._bill_ath_trainer_car_id
            End Get
            Set(ByVal value As String)
                If Me._bill_ath_trainer_car_id <> value Then
                    Me._bill_ath_trainer_car_id = value
                End If
            End Set
        End Property
        Public Property rend_npi_type() As String
            Get
                Return Me._rend_npi_type
            End Get
            Set(ByVal value As String)
                If Me._rend_npi_type <> value Then
                    Me._rend_npi_type = value
                End If
            End Set
        End Property
        Public Property id_payer() As String
            Get
                Return Me._id_payer
            End Get
            Set(ByVal value As String)
                If Me._id_payer <> value Then
                    Me._id_payer = value
                End If
            End Set
        End Property
        Public Property address_1() As String
            Get
                Return Me._address_1
            End Get
            Set(ByVal value As String)
                If Me._address_1 <> value Then
                    Me._address_1 = value
                End If
            End Set
        End Property
        Public Property address_2() As String
            Get
                Return Me._address_2
            End Get
            Set(ByVal value As String)
                If Me._address_2 <> value Then
                    Me._address_2 = value
                End If
            End Set
        End Property
        Public Property city() As String
            Get
                Return Me._city
            End Get
            Set(ByVal value As String)
                If Me._city <> value Then
                    Me._city = value
                End If
            End Set
        End Property
        Public Property state() As String
            Get
                Return Me._state
            End Get
            Set(ByVal value As String)
                If Me._state <> value Then
                    Me._state = value
                End If
            End Set
        End Property
        Public Property zip() As String
            Get
                Return Me._zip
            End Get
            Set(ByVal value As String)
                If Me._zip <> value Then
                    Me._zip = value
                End If
            End Set
        End Property

        Public Property rend_npi() As String
            Get
                Return Me._rend_npi
            End Get
            Set(ByVal value As String)
                If Me._rend_npi <> value Then
                    Me._rend_npi = value
                End If
            End Set
        End Property

        Public Property rend_name_first() As String
            Get
                Return Me._rend_name_first
            End Get
            Set(ByVal value As String)
                If Me._rend_name_first <> value Then
                    Me._rend_name_first = value
                End If
            End Set
        End Property

        Public Property rend_name_last() As String
            Get
                Return Me._rend_name_last
            End Get
            Set(ByVal value As String)
                If Me._rend_name_last <> value Then
                    Me._rend_name_last = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Protected Sub edsAthTraMapping_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAthTraMapping.Inserted, edsAthTraMapping.Updated
        If e.Exception Is Nothing Then
            trareslokid = DirectCast(e.Entity, PMBillingSetupModel.TRAINER_RESOURCE_LOOKUP).TRAINER_RES_LOOK_ID
        End If
    End Sub

    Protected Sub edsAthTraMapping_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAthTraMapping.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgAthTrMap.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgAthTrMap, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " EXISTS ( SELECT 1 FROM ATHLETIC_TRAINERS AS AT WHERE AT.ATH_TRAINER_ID = it.ATH_TRAINER_ID AND AT.GRP_ID = " & If(hfGroupId.Value = "", "0", hfGroupId.Value) & ")"
    End Sub

    Protected Sub rgAthTrMap_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAthTrMap.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgAthTrMap.AllowFilteringByColumn = True
            TryCast(rgAthTrMap.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthMapShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAthTrMap.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthMapShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAthTrMap.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAthTrMap.AllowFilteringByColumn = False
            ClearFilter(rgAthTrMap)
            TryCast(rgAthTrMap.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthMapShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAthTrMap.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthMapShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgAthTrMap.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgAthTrMap)
            rgAthTrMap.Rebind()
            rgAthTrMap.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilter(rgAthTrMap)
            rgAthTrMap.AllowFilteringByColumn = False
            rgAthTrMap.MasterTableView.ClearSelectedItems()
            rgAthTrMap.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                trareslokid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("TRAINER_RES_LOOK_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            trareslokid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgAthTrMap.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAthTrMap.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgAthTrMap_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAthTrMap.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgAthTrMap.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgAthTrMap.EditIndexes.Count > 0 Or rgAthTrMap.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("AthMapEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("AthMapDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkAthMapCmdItmTxt"), LinkButton).Text = "Edit Athletic Trainer Mapping : " + DataBinder.Eval(e.Item.DataItem, "ATHLETIC_TRAINERS.LAST_NAME").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAthMapShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAthMapClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAthMapCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkAthMapCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAthMapShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAthMapClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkAthMapCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkAthMapCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAthTrMap.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbATLastName As RadComboBox = TryCast(editItem("ATHLETIC_TRAINERS.LAST_NAME").FindControl("rcbATLastName"), RadComboBox)
                rcbATLastName.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAthTrMap.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rcbAthTraLastName As RadComboBox = TryCast(editItem("PM_RESOURCES1.ATHTRAINER").FindControl("rcbAthTraLastName"), RadComboBox)
            rcbAthTraLastName.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 7
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 8
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgAthTrMap_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAthTrMap.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAthTrMap_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAthTrMap.ItemInserted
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

    Protected Sub rgAthTrMap_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAthTrMap.ItemUpdated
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

    Protected Sub rgAthTrMap_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAthTrMap.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgAthTrMap.AllowFilteringByColumn Then
                TryCast(rgAthTrMap.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthMapShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgAthTrMap.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthMapShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgAthTrMap.AllowFilteringByColumn Then
                TryCast(rgAthTrMap.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthMapShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgAthTrMap.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthMapShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgAthTrMap.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthMapClearFilter"), LinkButton).Visible = False
            End If
        End If
        If trareslokid = "" Then
            If rgAthTrMap.Items.Count > 0 And rgAthTrMap.EditIndexes.Count = 0 And Not rgAthTrMap.MasterTableView.IsItemInserted And rgAthTrMap.SelectedIndexes.Count = 0 Then
                rgAthTrMap.Items(0).Selected = True
                rgAthTrMap.SelectedIndexes.Add(0)
                rgAthTrMap.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgAthTrMap.MasterTableView.FindItemByKeyValue("TRAINER_RES_LOOK_ID", Convert.ToInt32(trareslokid)) IsNot Nothing Then
                rgAthTrMap.MasterTableView.FindItemByKeyValue("TRAINER_RES_LOOK_ID", Convert.ToInt32(trareslokid)).Selected = True
            End If

        End If

    End Sub

    '' Ins Exclusion Tab

    Protected Sub rgInsExcluRule_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInsExcluRule.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgInsExcluRule.AllowFilteringByColumn = True
            TryCast(rgInsExcluRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInsExcluRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgInsExcluRule.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgInsExcluRule.AllowFilteringByColumn = False
            ClearFilter(rgInsExcluRule)
            TryCast(rgInsExcluRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInsExcluRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgInsExcluRule.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgInsExcluRule)
            rgInsExcluRule.Rebind()
            rgInsExcluRule.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilter(rgInsExcluRule)
            rgInsExcluRule.AllowFilteringByColumn = False
            rgInsExcluRule.MasterTableView.ClearSelectedItems()
            rgInsExcluRule.Rebind()
        End If


        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgInsExcluRule.ClientSettings.Selecting.AllowRowSelect = False
            rgInsExcluRule.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgInsExcluRule.ClientSettings.Selecting.AllowRowSelect = True
            rgInsExcluRule.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "InitInsert" Then
            rgInsExcluRule.MasterTableView.ClearSelectedItems()
            rgExclPrcCode.Rebind()
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                insbilincrulid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INS_BIL_INC_RUL_ID").ToString()
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            insbilincrulid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "Yes"
        End If





        If e.CommandName = "RowClick" Then
            rgExclPrcCode.Rebind()
            insbilincrulid = ""
        End If
    End Sub

    Protected Sub rgInsExcluRule_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInsExcluRule.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgInsExcluRule.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgInsExcluRule.EditIndexes.Count > 0 Or rgInsExcluRule.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("InsBlExclRulEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("InsBilExclRulDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkInsExcluRuleCmdItmTxt"), LinkButton).Text = "Edit Ins Exclusion: " + DataBinder.Eval(e.Item.DataItem, "INSURANCE_CARRIERS.CARRIER_NAME").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsExcluRuleShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsExcluRuleClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsExcluRuleCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkInsExcluRuleCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsExcluRuleShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsExcluRuleClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkInsExcluRuleCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkInsExcluRuleCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgInsExcluRule.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbInsExclCarrierName As RadComboBox = TryCast(editItem("INSURANCE_CARRIERS.INSEXCLCARNAME").FindControl("rcbInsExclCarrierName"), RadComboBox)
                Dim rtbAMDWrtOff As RadTextBox = TryCast(editItem("AMD_WRITEOFF_CODE").FindControl("rtbAMDWrtOff"), RadTextBox)
                rtbAMDWrtOff.Text = "B7"
                rcbInsExclCarrierName.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgInsExcluRule.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbAMDWrtOff As RadTextBox = TryCast(editItem("AMD_WRITEOFF_CODE").FindControl("rtbAMDWrtOff"), RadTextBox)
            rtbAMDWrtOff.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgInsExcluRule_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgInsExcluRule.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInsExcluRule_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgInsExcluRule.ItemInserted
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

    Protected Sub rgInsExcluRule_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgInsExcluRule.ItemUpdated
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

    Protected Sub rgInsExcluRule_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInsExcluRule.PreRender
        If insbilincrulid = "" Then
            If rgInsExcluRule.Items.Count > 0 And rgInsExcluRule.EditIndexes.Count = 0 And rgInsExcluRule.SelectedIndexes.Count = 0 And Not rgInsExcluRule.MasterTableView.IsItemInserted Then
                rgInsExcluRule.SelectedIndexes.Add(0)
                rgInsExcluRule.MasterTableView.Items(0).Selected = True
                rgInsExcluRule.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgInsExcluRule.MasterTableView.FindItemByKeyValue("INS_BIL_INC_RUL_ID", Convert.ToInt32(insbilincrulid)) IsNot Nothing Then
                rgInsExcluRule.MasterTableView.FindItemByKeyValue("INS_BIL_INC_RUL_ID", Convert.ToInt32(insbilincrulid)).Selected = True
            End If
        End If

        If rgInsExcluRule.SelectedIndexes.Count = 0 Then
            rgExclPrcCode.Rebind()
        End If

        If rgInsExcluRule.EditItems.Count <> 0 Then
            rgInsExcluRule.SelectedIndexes.Add(rgInsExcluRule.EditItems.Item(0).ItemIndex)
            rgInsExcluRule.MasterTableView.Items(rgInsExcluRule.EditItems.Item(0).ItemIndex).Selected = True
            rgInsExcluRule.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If


        If rgInsExcluRule.AllowFilteringByColumn Then
            TryCast(rgInsExcluRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInsExcluRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgInsExcluRule.AllowFilteringByColumn Then
            TryCast(rgInsExcluRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgInsExcluRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInsExcluRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsInsExclRules_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsInsExclRules.Inserting
        DirectCast(e.Entity, PMBillingSetupModel.INS_BILL_EXCLUSION_RULES).INS_CAR_ID = hfInsCarId.Value
    End Sub

    Protected Sub edsInsExclRules_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInsExclRules.Inserted, edsInsExclRules.Updated
        If e.Exception Is Nothing Then
            insbilincrulid = DirectCast(e.Entity, PMBillingSetupModel.INS_BILL_EXCLUSION_RULES).INS_BIL_INC_RUL_ID
        End If
    End Sub

    Protected Sub edsInsExclRules_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsInsExclRules.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgInsExcluRule.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgInsExcluRule, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += "it.INS_CAR_ID IS NOT NULL AND it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgExclPrcCode_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgExclPrcCode.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgExclPrcCode.AllowFilteringByColumn = True
            TryCast(rgExclPrcCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExclPrcShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgExclPrcCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExclPrcShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgExclPrcCode.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgExclPrcCode.AllowFilteringByColumn = False
            ClearFilter(rgExclPrcCode)
            TryCast(rgExclPrcCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExclPrcShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgExclPrcCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExclPrcShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgExclPrcCode.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgExclPrcCode)
            rgExclPrcCode.Rebind()
            rgExclPrcCode.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilter(rgExclPrcCode)
            rgExclPrcCode.AllowFilteringByColumn = False
            rgExclPrcCode.MasterTableView.ClearSelectedItems()
            rgExclPrcCode.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
        End If

        If e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                prowoexrulid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PRO_WO_EXCL_RUL_ID").ToString
            End If

        End If

        If e.CommandName = "PerformInsert" Then
            edsExcProcCodes.InsertParameters("PRC_CODE").DefaultValue = TryCast(e.Item.FindControl("rcbPrcCode"), RadComboBox).Text
        ElseIf e.CommandName = "Update" Then
            edsExcProcCodes.UpdateParameters("PRC_CODE").DefaultValue = TryCast(e.Item.FindControl("rcbPrcCode"), RadComboBox).Text
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            prowoexrulid = ""
        End If
    End Sub

    Protected Sub rgExclPrcCode_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgExclPrcCode.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgExclPrcCode.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgExclPrcCode.EditIndexes.Count > 0 Or rgExclPrcCode.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("ProcWriteofEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("ProcWriteofDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkExclPrcCmdItmTxt"), LinkButton).Text = "Edit Excluded Proc codes from Write-off: " + DataBinder.Eval(e.Item.DataItem, "PRC_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkExclPrcShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkExclPrcClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkExclPrcCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkExclPrcCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkExclPrcShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkExclPrcClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkExclPrcCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkExclPrcCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgExclPrcCode.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbPrcCode As RadComboBox = TryCast(editItem("PRC_CODE").FindControl("rcbPrcCode"), RadComboBox)
                rcbPrcCode.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 10
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 11
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgExclPrcCode.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rcbPrcCode As RadComboBox = TryCast(editItem("PRC_CODE").FindControl("rcbPrcCode"), RadComboBox)
            rcbPrcCode.Focus()
            rcbPrcCode.Text = DataBinder.Eval(e.Item.DataItem, "PRC_CODE").ToString
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 10
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 11
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rcbPrcCode_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If rcbProccode <> "" Then
            TryCast(sender, RadComboBox).Text = rcbProccode
        End If
    End Sub
    Protected Sub rcbBillTo_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If rcbbillto <> "" Then
            TryCast(sender, RadComboBox).Text = rcbbillto
        End If
    End Sub
    Protected Sub rgExclPrcCode_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgExclPrcCode.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgExclPrcCode_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgExclPrcCode.ItemInserted
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        rcbProccode = TryCast(edititem.FindControl("rcbPrcCode"), RadComboBox).Text
        rcbbillto = TryCast(edititem.FindControl("rcbBillTo"), RadComboBox).Text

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

    Protected Sub rgExclPrcCode_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgExclPrcCode.ItemUpdated
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        rcbProccode = TryCast(edititem.FindControl("rcbPrcCode"), RadComboBox).Text
        rcbbillto = TryCast(edititem.FindControl("rcbBillTo"), RadComboBox).Text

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

    Protected Sub rgExclPrcCode_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgExclPrcCode.PreRender
        If prowoexrulid = "" Then
            If rgExclPrcCode.Items.Count > 0 And rgExclPrcCode.EditIndexes.Count = 0 And Not rgExclPrcCode.MasterTableView.IsItemInserted And rgExclPrcCode.SelectedIndexes.Count = 0 Then
                rgExclPrcCode.Items(0).Selected = True
                rgExclPrcCode.SelectedIndexes.Add(0)
                rgExclPrcCode.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgExclPrcCode.MasterTableView.FindItemByKeyValue("PRO_WO_EXCL_RUL_ID", Convert.ToInt32(prowoexrulid)) IsNot Nothing Then
                rgExclPrcCode.MasterTableView.FindItemByKeyValue("PRO_WO_EXCL_RUL_ID", Convert.ToInt32(prowoexrulid)).Selected = True
            End If

        End If

        If rgExclPrcCode.AllowFilteringByColumn Then
            TryCast(rgExclPrcCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExclPrcShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgExclPrcCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExclPrcShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgExclPrcCode.AllowFilteringByColumn Then
            TryCast(rgExclPrcCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExclPrcShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgExclPrcCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExclPrcShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgExclPrcCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExclPrcClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsExcProcCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsExcProcCodes.Inserted, edsExcProcCodes.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            prowoexrulid = DirectCast(e.Entity, PMBillingSetupModel.PROC_WRITEOFF_EXCL_RULES).PRO_WO_EXCL_RUL_ID
        End If

    End Sub
    Protected Sub edsExcProcCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsExcProcCodes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgExclPrcCode.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgExclPrcCode, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.INS_BIL_INC_RUL_ID= " & If(rgInsExcluRule.SelectedValue Is Nothing, "0", rgInsExcluRule.SelectedValue)
    End Sub

    Protected Sub rgInsExclusionSoft_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInsExclusionSoft.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgInsExclusionSoft.AllowFilteringByColumn = True
            TryCast(rgInsExclusionSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleSoftShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInsExclusionSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleSoftShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgInsExclusionSoft.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgInsExclusionSoft.AllowFilteringByColumn = False
            ClearFilter(rgInsExclusionSoft)
            TryCast(rgInsExclusionSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleSoftShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInsExclusionSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleSoftShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgInsExclusionSoft.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgInsExclusionSoft)
            rgInsExclusionSoft.Rebind()
            rgInsExclusionSoft.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilter(rgInsExclusionSoft)
            rgInsExclusionSoft.AllowFilteringByColumn = False
            rgInsExclusionSoft.MasterTableView.ClearSelectedItems()
            rgInsExclusionSoft.Rebind()
        End If


        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgInsExclusionSoft.ClientSettings.Selecting.AllowRowSelect = False
            rgInsExclusionSoft.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgInsExclusionSoft.ClientSettings.Selecting.AllowRowSelect = True
            rgInsExclusionSoft.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "InitInsert" Then
            rgInsExclusionSoft.MasterTableView.ClearSelectedItems()
            rgSoftExcProcCodes.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                insbilincrulidsoft = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INS_BIL_INC_RUL_ID").ToString()
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            insbilincrulidsoft = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "Yes"
        End If




        If e.CommandName = "RowClick" Then
            rgSoftExcProcCodes.Rebind()
            insbilincrulidsoft = ""
        End If


    End Sub

    Protected Sub rgInsExclusionSoft_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInsExclusionSoft.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgInsExclusionSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgInsExclusionSoft.EditIndexes.Count > 0 Or rgInsExclusionSoft.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("InsBlExclRulSoftEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("InsBilExclRulSoftDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkInsExcluRuleSoftCmdItmTxt"), LinkButton).Text = "Edit Ins Exclusion: " + DataBinder.Eval(e.Item.DataItem, "PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsExcluRuleSoftShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsExcluRuleSoftClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsExcluRuleSoftCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkInsExcluRuleSoftCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsExcluRuleSoftShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkInsExcluRuleSoftClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkInsExcluRuleSoftCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkInsExcluRuleSoftCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgInsExclusionSoft.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbInsExclSoftCarrierName As RadComboBox = TryCast(editItem("PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC").FindControl("rcbInsExclSoftCarrierName"), RadComboBox)
                ''  Dim rcbAllocCode As RadComboBox = TryCast(editItem("AMD_WRITEOFF_CODE_SOFT").FindControl("rcbAllocCode"), RadComboBox)
                ''   rcbAllocCode.Text = "B7"
                rcbInsExclSoftCarrierName.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgInsExclusionSoft.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            ''  Dim rcbAllocCode As RadComboBox = TryCast(editItem("AMD_WRITEOFF_CODE_SOFT").FindControl("rcbAllocCode"), RadComboBox)
            '' rcbAllocCode.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgInsExclusionSoft_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgInsExclusionSoft.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInsExclusionSoft_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgInsExclusionSoft.ItemInserted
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

    Protected Sub rgInsExclusionSoft_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgInsExclusionSoft.ItemUpdated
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

    Protected Sub rgInsExclusionSoft_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInsExclusionSoft.PreRender
        If insbilincrulidsoft = "" Then
            If rgInsExclusionSoft.Items.Count > 0 And rgInsExclusionSoft.EditIndexes.Count = 0 And rgInsExclusionSoft.SelectedIndexes.Count = 0 And Not rgInsExclusionSoft.MasterTableView.IsItemInserted Then
                rgInsExclusionSoft.SelectedIndexes.Add(0)
                rgInsExclusionSoft.MasterTableView.Items(0).Selected = True
                rgInsExclusionSoft.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgInsExclusionSoft.MasterTableView.FindItemByKeyValue("INS_BIL_INC_RUL_ID", Convert.ToInt32(insbilincrulidsoft)) IsNot Nothing Then
                rgInsExclusionSoft.MasterTableView.FindItemByKeyValue("INS_BIL_INC_RUL_ID", Convert.ToInt32(insbilincrulidsoft)).Selected = True
            End If
        End If
        If rgInsExclusionSoft.SelectedIndexes.Count = 0 Then
            rgSoftExcProcCodes.Rebind()
        End If

        If rgInsExclusionSoft.EditItems.Count <> 0 Then
            rgInsExclusionSoft.SelectedIndexes.Add(rgInsExclusionSoft.EditItems.Item(0).ItemIndex)
            rgInsExclusionSoft.MasterTableView.Items(rgInsExclusionSoft.EditItems.Item(0).ItemIndex).Selected = True
            rgInsExclusionSoft.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgInsExclusionSoft.AllowFilteringByColumn Then
            TryCast(rgInsExclusionSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleSoftShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInsExclusionSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleSoftShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgInsExclusionSoft.AllowFilteringByColumn Then
            TryCast(rgInsExclusionSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleSoftShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgInsExclusionSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleSoftShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInsExclusionSoft.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInsExcluRuleSoftClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsInsExclRulesSoft_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsInsExclRulesSoft.Inserting
        DirectCast(e.Entity, PMBillingSetupModel.INS_BILL_EXCLUSION_RULES).PM_INS_CAR_ID = hfPMInsCarId.Value
    End Sub

    Protected Sub edsInsExclRulesSoft_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInsExclRulesSoft.Inserted, edsInsExclRulesSoft.Updated
        If e.Exception Is Nothing Then
            insbilincrulidsoft = DirectCast(e.Entity, PMBillingSetupModel.INS_BILL_EXCLUSION_RULES).INS_BIL_INC_RUL_ID
        End If
    End Sub

    Protected Sub edsInsExclRulesSoft_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsInsExclRulesSoft.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgInsExclusionSoft.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgInsExclusionSoft, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += "it.PM_INS_CAR_ID IS NOT NULL AND it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgSoftExcProcCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSoftExcProcCodes.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgSoftExcProcCodes.AllowFilteringByColumn = True
            TryCast(rgSoftExcProcCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftExclPrcShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSoftExcProcCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftExclPrcShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgSoftExcProcCodes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSoftExcProcCodes.AllowFilteringByColumn = False
            ClearFilter(rgSoftExcProcCodes)
            TryCast(rgSoftExcProcCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftExclPrcShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSoftExcProcCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftExclPrcShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgSoftExcProcCodes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgSoftExcProcCodes)
            rgSoftExcProcCodes.Rebind()
            rgSoftExcProcCodes.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilter(rgSoftExcProcCodes)
            rgSoftExcProcCodes.AllowFilteringByColumn = False
            rgSoftExcProcCodes.MasterTableView.ClearSelectedItems()
            rgSoftExcProcCodes.Rebind()
        End If
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
        End If

        If e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                prowoexrulidsoft = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PRO_WO_EXCL_RUL_ID").ToString
            End If

        End If

        If e.CommandName = "PerformInsert" Then
            edsSoftExcProcCodes.InsertParameters("PRC_CODE").DefaultValue = TryCast(e.Item.FindControl("rcbSoftPrcCode"), RadComboBox).Text
        ElseIf e.CommandName = "Update" Then
            edsSoftExcProcCodes.UpdateParameters("PRC_CODE").DefaultValue = TryCast(e.Item.FindControl("rcbSoftPrcCode"), RadComboBox).Text
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            prowoexrulidsoft = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgSoftExcProcCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgSoftExcProcCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgSoftExcProcCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSoftExcProcCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgSoftExcProcCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgSoftExcProcCodes.EditIndexes.Count > 0 Or rgSoftExcProcCodes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("ProcSoftWriteofEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("ProcWriteofSoftDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkSoftExclPrcCmdItmTxt"), LinkButton).Text = "Edit Excluded Proc codes from Write-off: " + DataBinder.Eval(e.Item.DataItem, "PRC_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSoftExclPrcShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSoftExclPrcClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSoftExclPrcCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkSoftExclPrcCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSoftExclPrcShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSoftExclPrcClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkSoftExclPrcCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkSoftExclPrcCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSoftExcProcCodes.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbSoftBillTo As RadComboBox = TryCast(editItem("SOFT_BILL_TO").FindControl("rcbSoftBillTo"), RadComboBox)
                Dim rfvAllocCode As RequiredFieldValidator = TryCast(editItem("AMD_WRITEOFF_CODE_SOFT").FindControl("rfvAllocCode"), RequiredFieldValidator)
                Dim lblrfAllocCode As Label = TryCast(editItem("AMD_WRITEOFF_CODE_SOFT").FindControl("lblrfAllocCode"), Label)

                If rcbSoftBillTo.SelectedValue = "W" Then
                    rfvAllocCode.Enabled = True
                    lblrfAllocCode.Text = "*"
                Else
                    rfvAllocCode.Enabled = False
                    lblrfAllocCode.Text = ""
                End If
                Dim rcbSoftPrcCode As RadComboBox = TryCast(editItem("SOFT_PRC_CODE").FindControl("rcbSoftPrcCode"), RadComboBox)
                rcbSoftPrcCode.Focus()
                Dim rcbAllocCode As RadComboBox = TryCast(editItem("AMD_WRITEOFF_CODE_SOFT").FindControl("rcbAllocCode"), RadComboBox)
                rcbAllocCode.Text = "B7"
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 11
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 12
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSoftExcProcCodes.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)

            Dim rcbSoftBillTo As RadComboBox = TryCast(editItem("SOFT_BILL_TO").FindControl("rcbSoftBillTo"), RadComboBox)
            Dim rfvAllocCode As RequiredFieldValidator = TryCast(editItem("AMD_WRITEOFF_CODE_SOFT").FindControl("rfvAllocCode"), RequiredFieldValidator)
            Dim lblrfAllocCode As Label = TryCast(editItem("AMD_WRITEOFF_CODE_SOFT").FindControl("lblrfAllocCode"), Label)

            If rcbSoftBillTo.SelectedValue = "W" Then
                rfvAllocCode.Enabled = True
                lblrfAllocCode.Text = "*"
            Else
                rfvAllocCode.Enabled = False
                lblrfAllocCode.Text = ""
            End If
            Dim rcbSoftPrcCode As RadComboBox = TryCast(editItem("SOFT_PRC_CODE").FindControl("rcbSoftPrcCode"), RadComboBox)
            rcbSoftPrcCode.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 11
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 12
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgSoftExcProcCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSoftExcProcCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSoftExcProcCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSoftExcProcCodes.ItemInserted
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        rcbProcsoft = TryCast(edititem.FindControl("rcbSoftPrcCode"), RadComboBox).Text
        rcbsoftbillto = TryCast(edititem.FindControl("rcbSoftBillTo"), RadComboBox).Text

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

    Protected Sub rgSoftExcProcCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSoftExcProcCodes.ItemUpdated

        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        rcbProcsoft = TryCast(edititem.FindControl("rcbSoftPrcCode"), RadComboBox).Text
        rcbsoftbillto = TryCast(edititem.FindControl("rcbSoftBillTo"), RadComboBox).Text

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

    Protected Sub rgSoftExcProcCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSoftExcProcCodes.PreRender
        If rgSoftExcProcCodes.AllowFilteringByColumn Then
            TryCast(rgSoftExcProcCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftExclPrcShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSoftExcProcCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftExclPrcShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSoftExcProcCodes.AllowFilteringByColumn Then
            TryCast(rgSoftExcProcCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftExclPrcShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSoftExcProcCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftExclPrcShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSoftExcProcCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSoftExclPrcClearFilter"), LinkButton).Visible = False
        End If

        If prowoexrulidsoft = "" Then
            If rgSoftExcProcCodes.Items.Count > 0 And rgSoftExcProcCodes.EditIndexes.Count = 0 And Not rgSoftExcProcCodes.MasterTableView.IsItemInserted And rgSoftExcProcCodes.SelectedIndexes.Count = 0 Then
                rgSoftExcProcCodes.Items(0).Selected = True
                rgSoftExcProcCodes.SelectedIndexes.Add(0)
                rgSoftExcProcCodes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgSoftExcProcCodes.MasterTableView.FindItemByKeyValue("PRO_WO_EXCL_RUL_ID", Convert.ToInt32(prowoexrulidsoft)) IsNot Nothing Then
                rgSoftExcProcCodes.MasterTableView.FindItemByKeyValue("PRO_WO_EXCL_RUL_ID", Convert.ToInt32(prowoexrulidsoft)).Selected = True
            End If

        End If

    End Sub
    Protected Sub rcbSoftPrcCode_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If rcbProcsoft <> "" Then
            TryCast(sender, RadComboBox).Text = rcbProcsoft
        End If
    End Sub
    Protected Sub rcbSoftBillTo_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If rcbsoftbillto <> "" Then
            TryCast(sender, RadComboBox).Text = rcbsoftbillto
        End If
    End Sub
    Protected Sub edsSoftExcProcCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSoftExcProcCodes.Inserted, edsSoftExcProcCodes.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            prowoexrulidsoft = DirectCast(e.Entity, PMBillingSetupModel.PROC_WRITEOFF_EXCL_RULES).PRO_WO_EXCL_RUL_ID
        End If

    End Sub
    Protected Sub edsSoftExcProcCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSoftExcProcCodes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgSoftExcProcCodes.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgSoftExcProcCodes, e.DataSource.Where).ToUpper
            End If


        End If
        e.DataSource.Where += " it.INS_BIL_INC_RUL_ID= " & If(rgInsExclusionSoft.SelectedValue Is Nothing, "0", rgInsExclusionSoft.SelectedValue)
    End Sub

    '' CPT Exclusion Tab

    Protected Sub edsCPTExcluRules_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCPTExcluRules.Inserted, edsCPTExcluRules.Updated
        If e.Exception Is Nothing Then
            cptbilexclrulid = DirectCast(e.Entity, PMBillingSetupExtModel.CPT_BILL_EXCLUSION_RULES).CPT_BIL_EXCL_RUL_ID
        End If
    End Sub

    Protected Sub edsCPTExcluRules_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCPTExcluRules.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgCPTExclusion.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgCPTExclusion, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgCPTExclusion_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCPTExclusion.ItemCommand
        Dim cbWrtOffEntClm As CheckBox = DirectCast(e.Item.FindControl("cbWrtOffEntClm"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsCPTExcluRules.InsertParameters("WRITEOFF_ENTIRE_CLAIM_FLAG").DefaultValue = IIf(cbWrtOffEntClm.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsCPTExcluRules.UpdateParameters("WRITEOFF_ENTIRE_CLAIM_FLAG").DefaultValue = IIf(cbWrtOffEntClm.Checked = True, "Y", "N")
        End If
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                cptbilexclrulid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CPT_BIL_EXCL_RUL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            cptbilexclrulid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgCPTExclusion.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgCPTExclusion.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilter(rgCPTExclusion)
            rgCPTExclusion.AllowFilteringByColumn = False
            rgCPTExclusion.MasterTableView.ClearSelectedItems()
            rgCPTExclusion.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgCPTExclusion.AllowFilteringByColumn = True
            TryCast(rgCPTExclusion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCPTExclusion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgCPTExclusion.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCPTExclusion.AllowFilteringByColumn = False
            ClearFilter(rgCPTExclusion)
            TryCast(rgCPTExclusion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCPTExclusion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgCPTExclusion.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgCPTExclusion)
            rgCPTExclusion.Rebind()
            rgCPTExclusion.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgCPTExclusion_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCPTExclusion.PreRender
        If cptbilexclrulid = "" Then
            If rgCPTExclusion.Items.Count > 0 And rgCPTExclusion.EditIndexes.Count = 0 And Not rgCPTExclusion.MasterTableView.IsItemInserted And rgCPTExclusion.SelectedIndexes.Count = 0 Then
                rgCPTExclusion.Items(0).Selected = True
                rgCPTExclusion.SelectedIndexes.Add(0)
                rgCPTExclusion.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgCPTExclusion.MasterTableView.FindItemByKeyValue("CPT_BIL_EXCL_RUL_ID", Convert.ToInt32(cptbilexclrulid)) IsNot Nothing Then
                rgCPTExclusion.MasterTableView.FindItemByKeyValue("CPT_BIL_EXCL_RUL_ID", Convert.ToInt32(cptbilexclrulid)).Selected = True
            End If

        End If


        If rgCPTExclusion.AllowFilteringByColumn Then
            TryCast(rgCPTExclusion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCPTExclusion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCPTExclusion.AllowFilteringByColumn Then
            TryCast(rgCPTExclusion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCPTExclusion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCPTExclusion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgCPTExclusion_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCPTExclusion.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgCPTExclusion.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgCPTExclusion.EditIndexes.Count > 0 Or rgCPTExclusion.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("CPTExcEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("CPTExclDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkCPTCmdItmTxt"), LinkButton).Text = "Edit CPT Exclusion : " + DataBinder.Eval(e.Item.DataItem, "CPT_CODE").ToString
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

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCPTExclusion.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbCPTCode As RadTextBox = TryCast(editItem("CPT_CODE").FindControl("rtbCPTCode"), RadTextBox)
                rtbCPTCode.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCPTExclusion.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbCPTCode As RadTextBox = TryCast(editItem("CPT_CODE").FindControl("rtbCPTCode"), RadTextBox)
            rtbCPTCode.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgCPTExclusion_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCPTExclusion.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCPTExclusion_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCPTExclusion.ItemInserted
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

    Protected Sub rgCPTExclusion_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCPTExclusion.ItemUpdated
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

    '' CPT Replace Tab

    Protected Sub rgCPTReplace_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCPTReplace.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgCPTReplace.AllowFilteringByColumn = True
            TryCast(rgCPTReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCPTReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgCPTReplace.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCPTReplace.AllowFilteringByColumn = False
            ClearFilter(rgCPTReplace)
            TryCast(rgCPTReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCPTReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgCPTReplace.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgCPTReplace)
            rgCPTReplace.Rebind()
            rgCPTReplace.AllowFilteringByColumn = True
        End If


        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgCPTReplace.ClientSettings.Selecting.AllowRowSelect = False
            rgCPTReplace.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgCPTReplace.ClientSettings.Selecting.AllowRowSelect = True
            rgCPTReplace.ClientSettings.EnablePostBackOnRowClick = True
        End If



        If e.CommandName = "InitInsert" Then
            ClearFilter(rgCPTReplace)
            rgCPTReplace.AllowFilteringByColumn = False
            rgCPTReplace.MasterTableView.ClearSelectedItems()
            rgCPTReplace.Rebind()
        End If

        If e.CommandName = "PerformInsert" Then
            edsCPTReplace.InsertParameters("PRC_CODE").DefaultValue = TryCast(e.Item.FindControl("rcbCPTRepPrcCode"), RadComboBox).Text
            edsCPTReplace.InsertParameters("GRP_ID").DefaultValue = hfGroupId.Value
        ElseIf e.CommandName = "Update" Then
            edsCPTReplace.UpdateParameters("PRC_CODE").DefaultValue = TryCast(e.Item.FindControl("rcbCPTRepPrcCode"), RadComboBox).Text
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                prccodelookid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PRC_CODE_LOOK_ID").ToString()
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            prccodelookid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "Yes"
        End If


        If e.CommandName = "RowClick" Then
            rgCPTRepWith.Rebind()
            prccodelookid = ""
        End If
    End Sub


    Protected Sub rgCPTReplace_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCPTReplace.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgCPTReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgCPTReplace.EditIndexes.Count > 0 Or rgCPTReplace.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("CPTRepEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("CPTRepDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkCPTReplaceCmdItmTxt"), LinkButton).Text = "Edit CPT Replace: " + DataBinder.Eval(e.Item.DataItem, "PRC_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCPTReplaceShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCPTReplaceClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCPTReplaceCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkCPTReplaceCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCPTReplaceShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCPTReplaceClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkCPTReplaceCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkCPTReplaceCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCPTReplace.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbCPTRepPrcCode As RadComboBox = TryCast(editItem("PRC_CODE").FindControl("rcbCPTRepPrcCode"), RadComboBox)
                rcbCPTRepPrcCode.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCPTReplace.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rcbCPTRepPrcCode As RadComboBox = TryCast(editItem("PRC_CODE").FindControl("rcbCPTRepPrcCode"), RadComboBox)
            rcbCPTRepPrcCode.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgCPTReplace_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCPTReplace.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCPTReplace_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCPTReplace.ItemInserted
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

    Protected Sub rgCPTReplace_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCPTReplace.ItemUpdated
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

    Protected Sub rgCPTReplace_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCPTReplace.PreRender
        If prccodelookid = "" Then
            If rgCPTReplace.Items.Count > 0 And rgCPTReplace.EditIndexes.Count = 0 And rgCPTReplace.SelectedIndexes.Count = 0 And Not rgCPTReplace.MasterTableView.IsItemInserted Then
                rgCPTReplace.SelectedIndexes.Add(0)
                rgCPTReplace.MasterTableView.Items(0).Selected = True
                rgCPTReplace.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgCPTReplace.MasterTableView.FindItemByKeyValue("PRC_CODE_LOOK_ID", Convert.ToInt32(prccodelookid)) IsNot Nothing Then
                rgCPTReplace.MasterTableView.FindItemByKeyValue("PRC_CODE_LOOK_ID", Convert.ToInt32(prccodelookid)).Selected = True
            End If
        End If

        If rgCPTReplace.SelectedIndexes.Count = 0 Then
            rgCPTRepWith.Rebind()
        End If

        If rgCPTReplace.EditItems.Count <> 0 Then
            rgCPTReplace.SelectedIndexes.Add(rgCPTReplace.EditItems.Item(0).ItemIndex)
            rgCPTReplace.MasterTableView.Items(rgCPTReplace.EditItems.Item(0).ItemIndex).Selected = True
            rgCPTReplace.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If


        If rgCPTReplace.AllowFilteringByColumn Then
            TryCast(rgCPTReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCPTReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCPTReplace.AllowFilteringByColumn Then
            TryCast(rgCPTReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCPTReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCPTReplace.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsCPTReplace_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCPTReplace.Inserted, edsCPTReplace.Updated
        If e.Exception Is Nothing Then
            prccodelookid = DirectCast(e.Entity, PMBillingSetupExtModel.PROC_CODE_LOOKUP).PRC_CODE_LOOK_ID
        End If
    End Sub

    Protected Sub edsCPTReplace_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCPTReplace.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgCPTReplace.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgCPTReplace, e.DataSource.Where).ToUpper
            End If
        End If
        '' Updated By Vignesh Babu.S.S on 11-07-2016 
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value) & " AND it.HC_ID = " & If(rgCPTReplaceHealth.SelectedValue Is Nothing, "0", rgCPTReplaceHealth.SelectedValue)
    End Sub

    Protected Sub rgCPTRepWith_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCPTRepWith.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgCPTRepWith.AllowFilteringByColumn = True
            TryCast(rgCPTRepWith.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceWthShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCPTRepWith.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceWthShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgCPTRepWith.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCPTRepWith.AllowFilteringByColumn = False
            ClearFilter(rgCPTRepWith)
            TryCast(rgCPTRepWith.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceWthShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCPTRepWith.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceWthShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgCPTRepWith.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgCPTRepWith)
            rgCPTRepWith.Rebind()
            rgCPTRepWith.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilter(rgCPTRepWith)
            rgCPTRepWith.AllowFilteringByColumn = False
            rgCPTRepWith.MasterTableView.ClearSelectedItems()
            rgCPTRepWith.Rebind()
        End If

        If e.CommandName = "PerformInsert" Then
            edsCPTRepWith.InsertParameters("PRC_CODE").DefaultValue = TryCast(e.Item.FindControl("rcbCPTRepWthPrcCode"), RadComboBox).Text
        ElseIf e.CommandName = "Update" Then
            edsCPTRepWith.UpdateParameters("PRC_CODE").DefaultValue = TryCast(e.Item.FindControl("rcbCPTRepWthPrcCode"), RadComboBox).Text
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                splprccodelookid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SPL_PRC_CODE_ID").ToString()
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            splprccodelookid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "Yes"
        End If

    End Sub

    Protected Sub rgCPTRepWith_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCPTRepWith.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgCPTRepWith.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgCPTRepWith.EditIndexes.Count > 0 Or rgCPTRepWith.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("CPTRepWthEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("CPTRepWthDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkCPTReplaceWthCmdItmTxt"), LinkButton).Text = "Edit CPT Replace With: " + DataBinder.Eval(e.Item.DataItem, "PRC_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCPTReplaceWthShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCPTReplaceWthClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCPTReplaceWthCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkCPTReplaceWthCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCPTReplaceWthShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCPTReplaceWthClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkCPTReplaceWthCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkCPTReplaceWthCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCPTRepWith.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbCPTRepWthPrcCode As RadComboBox = TryCast(editItem("PRC_CODE").FindControl("rcbCPTRepWthPrcCode"), RadComboBox)
                rcbCPTRepWthPrcCode.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCPTRepWith.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rcbCPTRepWthPrcCode As RadComboBox = TryCast(editItem("PRC_CODE").FindControl("rcbCPTRepWthPrcCode"), RadComboBox)
            rcbCPTRepWthPrcCode.Focus()
            ''   rcbCPTRepWthPrcCode.Text = DataBinder.Eval(e.Item.DataItem, "PRC_CODE").ToString
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgCPTRepWith_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCPTRepWith.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCPTRepWith_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCPTRepWith.ItemInserted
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

    Protected Sub rgCPTRepWith_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCPTRepWith.ItemUpdated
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

    Protected Sub rgCPTRepWith_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCPTRepWith.PreRender
        If rgCPTRepWith.AllowFilteringByColumn Then
            TryCast(rgCPTRepWith.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceWthShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCPTRepWith.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceWthShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCPTRepWith.AllowFilteringByColumn Then
            TryCast(rgCPTRepWith.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceWthShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCPTRepWith.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceWthShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCPTRepWith.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceWthClearFilter"), LinkButton).Visible = False
        End If

        If splprccodelookid = "" Then
            If rgCPTRepWith.Items.Count > 0 And rgCPTRepWith.EditIndexes.Count = 0 And rgCPTRepWith.SelectedIndexes.Count = 0 And Not rgCPTRepWith.MasterTableView.IsItemInserted Then
                rgCPTRepWith.SelectedIndexes.Add(0)
                rgCPTRepWith.MasterTableView.Items(0).Selected = True
                rgCPTRepWith.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgCPTRepWith.MasterTableView.FindItemByKeyValue("SPL_PRC_CODE_ID", Convert.ToInt32(splprccodelookid)) IsNot Nothing Then
                rgCPTRepWith.MasterTableView.FindItemByKeyValue("SPL_PRC_CODE_ID", Convert.ToInt32(splprccodelookid)).Selected = True
            End If
        End If
    End Sub

    Protected Sub edsCPTRepWith_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCPTRepWith.Inserted, edsCPTRepWith.Updated
        If e.Exception Is Nothing Then
            splprccodelookid = DirectCast(e.Entity, PMBillingSetupExtModel.SPLIT_PROC_CODES).SPL_PRC_CODE_ID
        End If
    End Sub
    Protected Sub edsCPTRepWith_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCPTRepWith.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgCPTRepWith.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgCPTRepWith, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.PRC_CODE_LOOK_ID= " & If(rgCPTReplace.SelectedValue Is Nothing, "0", rgCPTReplace.SelectedValue)
    End Sub

    '' Routing Tab
    Protected Sub edsRouting_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRouting.Inserted, edsRouting.Updated
        If e.Exception Is Nothing Then
            amdrourulid = DirectCast(e.Entity, PMBillingSetupExtModel.AMD_ROUTING_RULES).AMD_ROU_RUL_ID
        End If
    End Sub

    Protected Sub edsRouting_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRouting.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgRouting.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgRouting, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgRouting_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRouting.ItemCommand
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cbClmEntUsrFlag As CheckBox = DirectCast(e.Item.FindControl("cbClmEntUsrFlag"), CheckBox)
        Dim cbARUsrFlag As CheckBox = DirectCast(e.Item.FindControl("cbARUsrFlag"), CheckBox)
        Dim cbPMClmFlag As CheckBox = DirectCast(e.Item.FindControl("cbPMClmFlag"), CheckBox)
        Dim cbExtClmFlag As CheckBox = DirectCast(e.Item.FindControl("cbExtClmFlag"), CheckBox)
        Dim cbCounClmFlag As CheckBox = DirectCast(e.Item.FindControl("cbCounClmFlag"), CheckBox)
        Dim cbADSClmFlag As CheckBox = DirectCast(e.Item.FindControl("cbADSClmFlag"), CheckBox)
        Dim cbADSPreAuthFlag As CheckBox = DirectCast(e.Item.FindControl("cbADSPreAuthFlag"), CheckBox)
        Dim cbVoiUserFlag As CheckBox = DirectCast(e.Item.FindControl("cbVoiUserFlag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsRouting.InsertParameters("CLAIMS_ENTRY_USER_FLAG").DefaultValue = IIf(cbClmEntUsrFlag.Checked = True, "Y", "N")
            edsRouting.InsertParameters("AR_USER_FLAG").DefaultValue = IIf(cbARUsrFlag.Checked = True, "Y", "N")
            edsRouting.InsertParameters("PM_CLAIMS_FLAG").DefaultValue = IIf(cbPMClmFlag.Checked = True, "Y", "N")
            edsRouting.InsertParameters("EXTERNAL_CLAIMS_FLAG").DefaultValue = IIf(cbExtClmFlag.Checked = True, "Y", "N")
            edsRouting.InsertParameters("COUNSEL_CLAIMS_FLAG").DefaultValue = IIf(cbCounClmFlag.Checked = True, "Y", "N")
            edsRouting.InsertParameters("ADS_CLAIMS_FLAG").DefaultValue = IIf(cbADSClmFlag.Checked = True, "Y", "N")
            edsRouting.InsertParameters("ADS_PRE_AUTH_FLAG").DefaultValue = IIf(cbADSPreAuthFlag.Checked = True, "Y", "N")
            edsRouting.InsertParameters("VOI_USER_FLAG").DefaultValue = IIf(cbVoiUserFlag.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsRouting.UpdateParameters("CLAIMS_ENTRY_USER_FLAG").DefaultValue = IIf(cbClmEntUsrFlag.Checked = True, "Y", "N")
            edsRouting.UpdateParameters("AR_USER_FLAG").DefaultValue = IIf(cbARUsrFlag.Checked = True, "Y", "N")
            edsRouting.UpdateParameters("PM_CLAIMS_FLAG").DefaultValue = IIf(cbPMClmFlag.Checked = True, "Y", "N")
            edsRouting.UpdateParameters("EXTERNAL_CLAIMS_FLAG").DefaultValue = IIf(cbExtClmFlag.Checked = True, "Y", "N")
            edsRouting.UpdateParameters("COUNSEL_CLAIMS_FLAG").DefaultValue = IIf(cbCounClmFlag.Checked = True, "Y", "N")
            edsRouting.UpdateParameters("ADS_CLAIMS_FLAG").DefaultValue = IIf(cbADSClmFlag.Checked = True, "Y", "N")
            edsRouting.UpdateParameters("ADS_PRE_AUTH_FLAG").DefaultValue = IIf(cbADSPreAuthFlag.Checked = True, "Y", "N")
            edsRouting.UpdateParameters("VOI_USER_FLAG").DefaultValue = IIf(cbVoiUserFlag.Checked = True, "Y", "N")
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilter(rgRouting)
            rgRouting.AllowFilteringByColumn = False
            rgRouting.MasterTableView.ClearSelectedItems()
            rgRouting.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                amdrourulid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("AMD_ROU_RUL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            amdrourulid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "yes"
            rgRouting.ClientSettings.Selecting.AllowRowSelect = False
            rgRouting.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgRouting.ClientSettings.Selecting.AllowRowSelect = True
            rgRouting.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgRouting.AllowFilteringByColumn = True
            TryCast(rgRouting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoutShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRouting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoutShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgRouting.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRouting.AllowFilteringByColumn = False
            ClearFilter(rgRouting)
            TryCast(rgRouting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoutShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRouting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoutShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgRouting.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgRouting)
            rgRouting.Rebind()
            rgRouting.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RowClick" Then
            rgCategory.Rebind()
        End If
    End Sub

    Protected Sub rgRouting_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgRouting.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgRouting.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgRouting.EditIndexes.Count > 0 Or rgRouting.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("RoutEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("RoutDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkRoutCmdItmTxt"), LinkButton).Text = "Edit Routing : " + DataBinder.Eval(e.Item.DataItem, "ORGANIZATION_USERS.USERNAME").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRoutShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRoutClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRoutCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkRoutCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRoutShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRoutClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkRoutCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkRoutCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRouting.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbUsername As RadComboBox = TryCast(editItem("ORGANIZATION_USERS.USERNAME").FindControl("rcbUsername"), RadComboBox)
                rcbUsername.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 11
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 12
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRouting.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim cbClmEntUsrFlag As CheckBox = TryCast(editItem("CLAIMS_ENTRY_USER_FLAG").FindControl("cbClmEntUsrFlag"), CheckBox)
            cbClmEntUsrFlag.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 11
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 12
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub
    Protected Sub rgRouting_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgRouting.PreRender
        If amdrourulid = "" Then
            If rgRouting.Items.Count > 0 And rgRouting.EditIndexes.Count = 0 And Not rgRouting.MasterTableView.IsItemInserted And rgRouting.SelectedIndexes.Count = 0 Then
                rgRouting.Items(0).Selected = True
                rgRouting.SelectedIndexes.Add(0)
                rgRouting.Items(0).FireCommandEvent("RowClick", "")
                rgCategory.Rebind()
            End If
        Else
            If rgRouting.MasterTableView.FindItemByKeyValue("AMD_ROU_RUL_ID", Convert.ToInt32(amdrourulid)) IsNot Nothing Then
                rgRouting.MasterTableView.FindItemByKeyValue("AMD_ROU_RUL_ID", Convert.ToInt32(amdrourulid)).Selected = True
                rgCategory.Rebind()
            End If

        End If

        If rgRouting.AllowFilteringByColumn Then
            TryCast(rgRouting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoutShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRouting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoutShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRouting.AllowFilteringByColumn Then
            TryCast(rgRouting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoutShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRouting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoutShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRouting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoutClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    Protected Sub rgRouting_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRouting.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgRouting_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRouting.ItemInserted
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

    Protected Sub rgRouting_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRouting.ItemUpdated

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




    '' Map Carriers Tab

    Protected Sub rgMapCarriers_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMapCarriers.ItemCommand
        cbShowAllChk = TryCast(rgMapCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("cbShowAll"), CheckBox).Checked
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                amdextcarlokid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("AMD_EXT_CAR_LOOK_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            amdextcarlokid = ""
        End If
        '' Commented on 09-08-16 by Karthik for Student ID link button issue. 
        'If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
        '    rgMapCarriers.ClientSettings.Selecting.AllowRowSelect = False
        'Else
        '    rgMapCarriers.ClientSettings.Selecting.AllowRowSelect = True
        'End If

        If e.CommandName = "ShowFilter" Then
            rgMapCarriers.AllowFilteringByColumn = True
            TryCast(rgMapCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMapShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMapCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMapShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgMapCarriers.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgMapCarriers.AllowFilteringByColumn = False
            ClearFilter(rgMapCarriers)
            TryCast(rgMapCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMapShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMapCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMapShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgMapCarriers.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgMapCarriers)
            rgMapCarriers.Rebind()
            rgMapCarriers.AllowFilteringByColumn = True
        End If

        ''Added by Karthik on 09-12-2016
        If e.CommandName = "Delete" Then
            Try
                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                cmd = New OracleCommand("edi_voi_pkg.del_amd_ext_car_look", con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_AMD_EXT_CAR_LOOK_ID", OracleType.Number, 10).Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("AMD_EXT_CAR_LOOK_ID")
                con.Open()
                cmd.ExecuteNonQuery()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub rgMapCarriers_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgMapCarriers.ItemDataBound


        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim lnkITAMDID As LinkButton = TryCast(e.Item.FindControl("lnkITAMDID"), LinkButton)
            lnkITAMDID.OnClientClick = String.Format("return lnkITAMDID_OnClientClick(this, '{0}');", e.Item.ItemIndex)
            Dim cmditem As GridCommandItem = DirectCast(rgMapCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            ''To hide edit and delete button  while editing
            If rgMapCarriers.EditIndexes.Count > 0 Or rgMapCarriers.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("MapCarEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("MapCarrDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkMapShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkMapClearFilter"), LinkButton).Visible = False
            End If

        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgMapCarriers.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rcbMapCarCarrierName As RadComboBox = TryCast(editItem.FindControl("rcbMapCarCarrierName"), RadComboBox)
            Dim rcbSoftMapCarCarrierName As RadComboBox = TryCast(editItem.FindControl("rcbSoftMapCarCarrierName"), RadComboBox)
            Dim lblrfMapCarCarrierName As Label = TryCast(editItem.FindControl("lblrfMapCarCarrierName"), Label)
            Dim lblHiddenMapCarCarrierName As Label = TryCast(editItem.FindControl("lblHiddenMapCarCarrierName"), Label)
            Dim rfvMapCarCarrierName As RequiredFieldValidator = TryCast(editItem.FindControl("rfvMapCarCarrierName"), RequiredFieldValidator)
            Dim lblrfSoftMapCarCarrierName As Label = TryCast(editItem.FindControl("lblrfSoftMapCarCarrierName"), Label)
            Dim rfvSoftMapCarCarrierName As RequiredFieldValidator = TryCast(editItem.FindControl("rfvSoftMapCarCarrierName"), RequiredFieldValidator)

            If lblBillAMDFlag.Text = "N" Then
                rcbSoftMapCarCarrierName.Focus()
                rcbSoftMapCarCarrierName.TabIndex = 1
                lblHiddenMapCarCarrierName.Visible = True
                rcbMapCarCarrierName.Visible = False
                lblrfMapCarCarrierName.Visible = False
                rfvMapCarCarrierName.Visible = False
            ElseIf lblBillAMDFlag.Text = "Y" Then
                rcbMapCarCarrierName.Focus()
                rcbMapCarCarrierName.TabIndex = 1
                lblHiddenMapCarCarrierName.Visible = False
                lblrfSoftMapCarCarrierName.Visible = False
                rcbSoftMapCarCarrierName.Visible = False
                rfvSoftMapCarCarrierName.Visible = False
                lblrfMapCarCarrierName.Visible = True
                rfvMapCarCarrierName.Visible = True
            End If
            TryCast(editItem.FindControl("ibUpdate"), ImageButton).TabIndex = 2
            TryCast(editItem.FindControl("ibCancel"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("ibCancel"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgMapCarriers_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgMapCarriers.PreRender
        TryCast(rgMapCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("cbShowAll"), CheckBox).Checked = cbShowAllChk

        If amdextcarlokid = "" Then
            If rgMapCarriers.Items.Count > 0 And rgMapCarriers.EditIndexes.Count = 0 And Not rgMapCarriers.MasterTableView.IsItemInserted And rgMapCarriers.SelectedIndexes.Count = 0 Then
                rgMapCarriers.Items(0).Selected = True
                rgMapCarriers.SelectedIndexes.Add(0)
                rgMapCarriers.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgMapCarriers.MasterTableView.FindItemByKeyValue("AMD_EXT_CAR_LOOK_ID", Convert.ToInt32(amdextcarlokid)) IsNot Nothing Then
                rgMapCarriers.MasterTableView.FindItemByKeyValue("AMD_EXT_CAR_LOOK_ID", Convert.ToInt32(amdextcarlokid)).Selected = True
            End If

        End If

        If rgMapCarriers.AllowFilteringByColumn Then
            TryCast(rgMapCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMapShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMapCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMapShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgMapCarriers.AllowFilteringByColumn Then
            TryCast(rgMapCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMapShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgMapCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMapShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMapCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMapClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgMapCarriers_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgMapCarriers.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgMapCarriers_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgMapCarriers.ItemUpdated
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

    Protected Sub edsMapCarriers_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsMapCarriers.Selecting

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgMapCarriers.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgMapCarriers, e.DataSource.Where).ToUpper
            End If
        End If

        If hfGroupId.Value <> "" Then
            If cbShowAllChk = False And lblBillAMDFlag.Text = "Y" Then
                e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value) & " AND it.INS_CAR_ID IS NULL "
            ElseIf cbShowAllChk = True And lblBillAMDFlag.Text = "Y" Then
                e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
            ElseIf cbShowAllChk = False And lblBillAMDFlag.Text = "N" Then
                e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value) & " AND it.PM_INS_CAR_ID IS NULL "
            ElseIf cbShowAllChk = True And lblBillAMDFlag.Text = "N" Then
                e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
            End If
            ''Added by Karthik on 09-13-2016 to show delete_flag = "Y" and expired insurances in show all option
            ''AdditionalWhere condition is modified by Saranya R on 02-08-2019 
            Dim additionalWhere As String = ""
            If cbShowAllChk = False Then
                additionalWhere = " AND sii.delete_flag = 'N' " &
                                  " AND TRUNCATETIME(CurrentDateTime()) BETWEEN TRUNCATETIME(CASE WHEN sii.effective_date IS NULL THEN CurrentDateTime() ELSE sii.effective_date END) AND TRUNCATETIME(CASE WHEN sii.expiration_date IS NULL THEN CurrentDateTime() ELSE sii.expiration_date END) "
            End If
            '' Applying additional conditions
            e.DataSource.Where += " AND EXISTS " &
                                    " ( " &
                                        " SELECT " &
                                            " 1 " &
                                        " FROM " &
                                            " student_insurance_info AS sii " &
                                        " WHERE " &
                                            " sii.amd_ext_car_look_id = it.amd_ext_car_look_id " &
                                            " AND sii.insurance_category = 'PRIMARY' " & additionalWhere &
                                    " ) "
        Else
            e.DataSource.Where += " it.GRP_ID = 0"
        End If


    End Sub

    Protected Sub edsMapCarriers_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsMapCarriers.Updated
        If e.Exception Is Nothing Then
            amdextcarlokid = DirectCast(e.Entity, PMBillingSetupExtModel.AMD_EXT_CARR_LOOKUP).AMD_EXT_CAR_LOOK_ID
        End If
    End Sub

    Protected Sub edsMapCarriers_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsMapCarriers.Updating
        If lblBillAMDFlag.Text = "Y" Then
            TryCast(e.Entity, PMBillingSetupExtModel.AMD_EXT_CARR_LOOKUP).INS_CAR_ID = hfInsCarId.Value

        ElseIf lblBillAMDFlag.Text = "N" Then
            TryCast(e.Entity, PMBillingSetupExtModel.AMD_EXT_CARR_LOOKUP).PM_INS_CAR_ID = hfPMInsCarId.Value

        End If
        hfInsCarId.Value = ""
        hfPMInsCarId.Value = ""
    End Sub

    Protected Sub cbShowall_CheckedChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        cbShowAllChk = TryCast(sender, CheckBox).Checked
        rgMapCarriers.DataBind()
    End Sub

    '' AMD to Softcare Carriers Mapping Tab



    Protected Sub rgMapStudents_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMapStudents.ItemCommand
        If e.CommandName = "Update" Then
            If hfStuPMInsCarId.Value <> "" Then
                Try
                    con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                    cmd.Connection = con
                    Dim Query As String = "   BEGIN " &
                                            " UPDATE amd_ext_carr_lookup SET pm_ins_car_id = :P_PM_INS_CAR_ID WHERE ins_car_id = :P_INS_CAR_ID AND pm_ins_car_id IS NULL ; " &
                                            " UPDATE student_insurance_info SET pm_ins_car_id = :P_PM_INS_CAR_ID WHERE ins_car_id = :P_INS_CAR_ID AND amd_ext_car_look_id IS NULL ; " &
                                            " :P_MESSAGE := 'SUCCESS' ; " &
                                        " EXCEPTION " &
                                            " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := SQLERRM ; " &
                                        " END ; "
                    con.Open()
                    cmd = New OracleCommand(Query, con)
                    cmd.CommandType = Data.CommandType.Text
                    cmd.Parameters.Add("P_PM_INS_CAR_ID", OracleType.Number, 10).Value = hfStuPMInsCarId.Value
                    cmd.Parameters.Add("P_INS_CAR_ID", OracleType.Number, 10).Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ins_car_id")

                    msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                    msg.Direction = ParameterDirection.Output
                    cmd.Parameters.Add(msg)
                    cmd.ExecuteNonQuery()

                    msg.Value = msg.Value.ToString().Trim()
                    rgMapStudents.EditIndexes.Clear()

                Catch ex As Exception
                    ramPMBillingSetup.Alert(ex.Message.Replace("""", "'"))
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
            End If
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgMapStudents.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgMapStudents.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgMapStudents.AllowFilteringByColumn = True
            TryCast(rgMapStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMapStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgMapStudents.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgMapStudents.AllowFilteringByColumn = False
            ClearFilter(rgMapStudents)
            TryCast(rgMapStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMapStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgMapStudents.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgMapStudents)
            rgMapStudents.Rebind()
            rgMapStudents.AllowFilteringByColumn = True
        End If
    End Sub
    Protected Sub rgMapStudents_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgMapStudents.PreRender
        If rgMapStudents.AllowFilteringByColumn Then
            TryCast(rgMapStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMapStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgMapStudents.AllowFilteringByColumn Then
            If rgMapStudents.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                TryCast(rgMapStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgMapStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgMapStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkStuClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub
    Protected Sub rgMapStudents_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgMapStudents.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgMapStudents.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            ''To hide edit and delete button  while editing
            If rgMapStudents.EditIndexes.Count > 0 Or rgMapStudents.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("MapStuEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkStuShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkStuClearFilter"), LinkButton).Visible = False
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgMapCarriers.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rcbStudentSoftCarrier As RadComboBox = TryCast(editItem.FindControl("rcbStudentSoftCarrier"), RadComboBox)
            rcbStudentSoftCarrier.Focus()
            TryCast(editItem.FindControl("ibStuUpdate"), ImageButton).TabIndex = 2
            TryCast(editItem.FindControl("ibStuCancel"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("ibStuCancel"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    '' Web services

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAMDInsCarriers(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim query As String
        Dim match As String = ""
        Dim duplicate As String = ""
        Dim l_connstr As New ConnString
        If context("BillAMD") <> "" Then
            duplicate = " AND ins_car_id <> " & context("BillAMD")
        Else
            duplicate = ""
        End If

        If context("match") <> "" Then
            match = context("match").ToString.ToUpper & "%"
            If context.ContainsKey("InsExcl") = True Then
                whereCond = " ic.grp_id = " & context("GrpID") &
                   " AND ( UPPER(ic.carrier_name) LIKE '" & match & "' " &
                    " OR UPPER(ic.address_1) LIKE '" & match & "' " &
                            " OR UPPER(ic.amd_car_code) LIKE '" & match & "' ) " &
                   " AND NOT EXISTS " &
                       " (SELECT " &
                           " 1 " &
                       " FROM " &
                           " ins_bill_exclusion_rules iber " &
                       " WHERE " &
                           " iber.grp_id = ic.grp_id " &
                           " AND iber.ins_car_id = ic.ins_car_id) "
            Else
                whereCond = " ic.grp_id = " & context("GrpID") &
                    " AND ( UPPER(ic.carrier_name) LIKE '" & match & "' " &
                  " OR UPPER(ic.address_1) LIKE '" & match & "' " &
                    " OR UPPER(ic.amd_car_code) LIKE '" & match & "' ) "
            End If
        End If

        If context("match").ToString <> "" Then
            query = " SELECT " &
                                 " ic.carrier_name " &
                                 " , ic.address_1 " &
                                 " , ic.address_2 " &
                                 " , ic.city " &
                                 " , ic.state " &
                                 " , ic.zip " &
                                 " , ic.ins_car_id " &
                                 " , ic.amd_car_id " &
                                 " , ic.amd_car_code " &
                    " FROM " &
                                 " insurance_carriers ic " &
                    " WHERE " &
                                    whereCond &
                                    duplicate &
                    " ORDER BY " &
                                 " ic.carrier_name "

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
                    itemData.Attributes("carrier_name") = dtrow("carrier_name").ToString()
                    itemData.Attributes("amd_car_code") = dtrow("amd_car_code").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSoftcareInsCarriers(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim query As String
        Dim match As String = ""
        Dim duplicate As String = ""
        Dim BCBSwhere As String = ""
        Dim l_connstr As New ConnString
        Dim BCBSFlagY As String = ""

        If context("BCBS") = "Y" Then

            BCBSFlagY = " AND " &
                        " ( " &
                                "  (NVL((SELECT DISTINCT rec_count FROM BCBSMap), 0) = 0  AND pic.bcbs_mapping_flag = 'Y') " &
                                              "  OR " &
                                                   " (  " &
                                                              " NVL((SELECT DISTINCT rec_count FROM BCBSMap), 0) > 0   " &
                                                             "  AND " &
                                                            "    EXISTS  (SELECT 1   FROM    BCBSMap bcbs  WHERE    bcbs.pm_ins_car_id = pic.pm_ins_car_id  )   " &
                                                      " ) " &
                              " ) "
        ElseIf context("BCBS") = "N" Then
            BCBSFlagY = " AND '" & context("BCBS") & "' = 'N' AND pic.bcbs_mapping_flag = 'N' "
        ElseIf context("BCBS") = "" Then
            BCBSFlagY = ""
        End If



        If context("BillSoft") <> "" Then
            duplicate = " AND pm_ins_car_id <> " & context("BillSoft")
        Else
            duplicate = ""
        End If



        If context("match") <> "" Then
            match = "%" & context("match").ToString.ToUpper & "%"
            If context.ContainsKey("InsExcl") = True Then
                whereCond = " ( UPPER(pic.vivature_payer_desc) LIKE '" & match & "' " &
                     " OR UPPER(pic.emcid) LIKE '" & match & "' " &
                            " OR UPPER(pic.address_1) LIKE '" & match & "' ) " &
                           " AND NOT EXISTS " &
                                " (SELECT " &
                                    " 1 " &
                                " FROM " &
                                    " ins_bill_exclusion_rules iber " &
                                " WHERE " &
                                    " iber.grp_id= " & context("GrpID") &
                                    " AND iber.pm_ins_car_id = pic.pm_ins_car_id) "
            ElseIf context("InsSoftDup") = "" Then
                whereCond = " ( UPPER(pic.vivature_payer_desc) LIKE '" & match & "' " &
                            " OR UPPER(pic.emcid) LIKE '" & match & "' " &
                            " OR UPPER(pic.address_1) LIKE '" & match & "' ) "
            ElseIf context("InsSoftDup") = "Y" Then
                whereCond = " ( UPPER(pic.vivature_payer_desc) LIKE '" & match & "' " &
                     " OR UPPER(pic.emcid) LIKE '" & match & "' " &
                            " OR UPPER(pic.address_1) LIKE '" & match & "' ) " &
                             " AND NOT EXISTS " &
                                    " (SELECT " &
                                        " 1 " &
                                    " FROM " &
                                        " ins_car_billing_lookup icbl " &
                                    " WHERE " &
                                        " icbl.grp_id= " & context("GrpID") &
                                        " AND icbl.pm_ins_car_id = pic.pm_ins_car_id) "
            End If
        End If




        If whereCond <> "" Or duplicate <> "" Or BCBSFlagY <> "" Then
            whereCond = " WHERE " & whereCond
        End If





        If context("match").ToString <> "" Then

            If context("BCBS") = "" Or context("BCBS") = "N" Then
                query = " SELECT " &
                               " pic.vivature_payer_desc " &
                               " , pic.pm_ins_car_id " &
                              " , pic.cpid " &
                               " , pic.bcbs_mapping_flag " &
                                " , pic.address_1 " &
                              " , pic.address_2 " &
                              " , pic.city " &
                               " , pic.zip " &
                                " , pic.emcid " &
                                " , pic.addr_state " &
                  " FROM " &
                               " pm_insurance_carriers pic " &
                                  whereCond &
                                  duplicate &
                                   BCBSFlagY &
                 " ORDER BY " &
                                  " pic.vivature_payer_desc "

            ElseIf context("BCBS") = "Y" Then
                query = " WITH BCBSMap As " &
                        " ( " &
         " SELECT " &
                         " pm_ins_car_id " &
                         " , COUNT(*) OVER ()        rec_count " &
         " FROM " &
                         " pm_insurance_carriers pm_ins " &
         " WHERE " &
                         " pm_ins.bcbs_mapping_flag = 'Y' " &
                         " AND EXISTS " &
                         " (" &
                             " SELECT 1 FROM ins_car_billing_lookup icbl WHERE icbl.BILLING_PM_INS_CAR_ID = pm_ins.pm_ins_car_id AND icbl.grp_id = " & context("GrpID") &
                         " ) " &
                 " ) " &
                         " SELECT " &
                          " pic.vivature_payer_desc " &
                          " , pic.pm_ins_car_id " &
                          " , CASE WHEN NVL((SELECT DISTINCT rec_count FROM BCBSMap),0) > 1 AND '" & context("BCBS") & "' = 'Y' THEN " &
                          " 'Y' " &
                          " ELSE " &
                          " 'N' " &
                          " END   multiTargetFlag " &
                          " , pic.cpid " &
                          " , pic.bcbs_mapping_flag " &
                            " , pic.address_1 " &
                          " , pic.address_2 " &
                          " , pic.city " &
                          " , pic.zip " &
                            " , pic.emcid " &
                             " , pic.addr_state " &
             " FROM " &
                          " pm_insurance_carriers pic " &
                             whereCond &
                             duplicate &
                            BCBSFlagY &
             " ORDER BY " &
                             " pic.vivature_payer_desc "
            End If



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
                    itemData.Attributes("cpid") = dtrow("cpid").ToString()
                    itemData.Attributes("vivature_payer_desc") = dtrow("vivature_payer_desc").ToString()
                    itemData.Attributes("bcbs_mapping_flag") = dtrow("bcbs_mapping_flag").ToString()
                    itemData.Attributes("address_1") = dtrow("address_1").ToString()
                    itemData.Attributes("address_2") = dtrow("address_2").ToString()
                    itemData.Attributes("city") = dtrow("city").ToString()
                    itemData.Attributes("zip") = dtrow("zip").ToString()
                    itemData.Attributes("emcid") = dtrow("emcid").ToString()
                    itemData.Attributes("addr_state") = dtrow("addr_state").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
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

    Protected Sub rgInsCarriers_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInsCarriers.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                amdinscarid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INS_CAR_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "Delete" Then
            amdinscarid = ""
        End If

        If e.CommandName = "Edit" Then
            rgInsCarriers.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgInsCarriers.ClientSettings.Selecting.AllowRowSelect = True
        End If


        If e.CommandName = "ShowFilter" Then
            rgInsCarriers.AllowFilteringByColumn = True
            TryCast(rgInsCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInsCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgInsCarriers.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgInsCarriers.AllowFilteringByColumn = False
            ClearFilter(rgInsCarriers)
            TryCast(rgInsCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInsCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgInsCarriers.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgInsCarriers)
            rgInsCarriers.Rebind()
            rgInsCarriers.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgInsCarriers_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInsCarriers.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgInsCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            'Hide edit and delete button while insert/edit
            If rgInsCarriers.EditIndexes.Count > 0 Or rgInsCarriers.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditInsCarrier").Controls(0), ImageButton).Visible = False
                End If
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                End If
            End If


            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgInsCarriers.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If




    End Sub

    Protected Sub rgInsCarriers_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgInsCarriers.ItemUpdated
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

    Protected Sub edsInsCarriers_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsInsCarriers.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgInsCarriers.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgInsCarriers, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
    End Sub

    Protected Sub rgInsCarriers_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInsCarriers.PreRender

        If amdinscarid = "" Then
            If rgInsCarriers.Items.Count > 0 And rgInsCarriers.EditIndexes.Count = 0 And Not rgInsCarriers.MasterTableView.IsItemInserted And rgInsCarriers.SelectedIndexes.Count = 0 Then
                rgInsCarriers.Items(0).Selected = True
                rgInsCarriers.SelectedIndexes.Add(0)
                rgInsCarriers.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgInsCarriers.MasterTableView.FindItemByKeyValue("INS_CAR_ID", Convert.ToInt32(amdinscarid)) IsNot Nothing Then
                rgInsCarriers.MasterTableView.FindItemByKeyValue("INS_CAR_ID", Convert.ToInt32(amdinscarid)).Selected = True
            End If

        End If

        If rgInsCarriers.AllowFilteringByColumn Then
            TryCast(rgInsCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInsCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgInsCarriers.AllowFilteringByColumn Then
            If rgInsCarriers.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                TryCast(rgInsCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgInsCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgInsCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAMDClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsInsCarriers_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInsCarriers.Updated
        If e.Exception Is Nothing Then
            amdinscarid = DirectCast(e.Entity, PMBillingSetupModel.INSURANCE_CARRIERS).INS_CAR_ID
        End If
    End Sub

    Protected Sub lnkStudentID_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        TryCast(ucInsuranceInfo.FindControl("hfStudentid"), HiddenField).Value = rgMulStudents.MasterTableView.DataKeyValues(TryCast(TryCast(sender, LinkButton).NamingContainer, GridDataItem).ItemIndex)("StuId")
        TryCast(ucInsuranceInfo.FindControl("hfSelectedGrpID"), HiddenField).Value = hfGroupId.Value
        TryCast(ucInsuranceInfo.FindControl("hfAddInsurance"), HiddenField).Value = "Yes"
        TryCast(ucInsuranceInfo.FindControl("rgInsurance"), RadGrid).MasterTableView.IsItemInserted = False
        TryCast(ucInsuranceInfo.FindControl("rgInsurance"), RadGrid).Rebind()
        rwInsurance.Title = String.Format("Student - {0} ", TryCast(rgMulStudents.SelectedItems(0).FindControl("lblStuName"), Label).Text)
        lblShow.Text = "Yes"
        rwInsurance.VisibleOnPageLoad = True
        rwInsurance.Visible = True
    End Sub

    Protected Sub lnkITAMDID_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim con As New OracleConnection
        Dim dsStuCount As New DataSet()
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim query As String = ""
        Dim AmdExtId As String = hfAMDId.Value
        Dim cmd As New OracleCommand


        Dim dastudent As New OracleDataAdapter
        Try
            con.Open()
            query = " SELECT " &
                              "  sii.stu_id StuId " &
                              " , pm_pkg.get_student_name(sii.stu_id) stu_name " &
                              " , s.student_id StudentID " &
                     " FROM " &
                              " student_insurance_info sii " &
                              " JOIN students s ON (s.stu_id = sii.stu_id) " &
                   " WHERE " &
                             " sii.amd_ext_car_look_id = " & AmdExtId

            cmd = New OracleCommand(query, con)
            Dim StuID As String = cmd.ExecuteScalar()
            dastudent.SelectCommand = cmd
            dastudent.Fill(dsStuCount)

            If dsStuCount.Tables(0).Rows.Count = 1 Then
                TryCast(ucInsuranceInfo.FindControl("hfStudentid"), HiddenField).Value = StuID
                TryCast(ucInsuranceInfo.FindControl("hfSelectedGrpID"), HiddenField).Value = hfGroupId.Value
                TryCast(ucInsuranceInfo.FindControl("hfAddInsurance"), HiddenField).Value = "Yes"
                TryCast(ucInsuranceInfo.FindControl("rgInsurance"), RadGrid).MasterTableView.IsItemInserted = False
                TryCast(ucInsuranceInfo.FindControl("rgInsurance"), RadGrid).Rebind()
                rwInsurance.Title = String.Format("Student ({0}) - ID ({1}) - External Carrier ({2})", dsStuCount.Tables(0).Rows(0)("stu_name"), TryCast(rgMapCarriers.SelectedItems(0).FindControl("lnkITAMDID"), LinkButton).Text, TryCast(rgMapCarriers.SelectedItems(0).FindControl("lblITMapCarCarName"), Label).Text)
                lblShow.Text = ""
                rwInsurance.VisibleOnPageLoad = True
                rwInsurance.Visible = True
            ElseIf dsStuCount.Tables(0).Rows.Count > 1 Then
                TryCast(rwMulStudents.Controls(0).FindControl("rgMulStudents"), RadGrid).DataSource = dsStuCount
                TryCast(rwMulStudents.Controls(0).FindControl("rgMulStudents"), RadGrid).Rebind()
                rwMulStudents.Title = String.Format("Student List For ID - {0} - {1} ", TryCast(rgMapCarriers.SelectedItems(0).FindControl("lnkITAMDID"), LinkButton).Text, TryCast(rgMapCarriers.SelectedItems(0).FindControl("lblITMapCarCarName"), Label).Text)
                lblShow.Text = ""
                rwMulStudents.VisibleOnPageLoad = True
                rwMulStudents.Visible = True
            ElseIf dsStuCount.Tables(0).Rows.Count = 0 Then
                ramPMBillingSetup.Alert("This ID is not having Students")
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in getting Student Insurance Details")
        Finally
            con.Close()
            cmd.Dispose()
            dastudent.Dispose()
        End Try
    End Sub

    Public Sub CloseAction(ByVal result As String)
        If result = "CLOSE" Then
            rwInsurance.VisibleOnPageLoad = False
            rwInsurance.Visible = False
        End If
    End Sub

    Protected Sub rgMulStudents_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgMulStudents.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim item As GridDataItem = DirectCast(e.Item, GridDataItem)
            Dim lnkStudentID As LinkButton = TryCast(e.Item.FindControl("lnkStudentID"), LinkButton)
            lnkStudentID.OnClientClick = String.Format("return lnkStudentID_OnClientClick(this, '{0}');", e.Item.ItemIndex)
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbMapBCBS_Click(ByVal sender As Object, ByVal e As System.EventArgs)

        Try

            Dim Query As String = " WITH BCBSMap As " &
                       " ( " &
        " SELECT " &
                        " pm_ins_car_id " &
                        " , COUNT(*) OVER ()        rec_count " &
        " FROM " &
                        " pm_insurance_carriers pm_ins " &
        " WHERE " &
                         " pm_ins.bcbs_mapping_flag = 'Y' " &
                        " AND EXISTS " &
                     " (" &
                            " SELECT 1 FROM ins_car_billing_lookup icbl WHERE icbl.BILLING_PM_INS_CAR_ID = pm_ins.pm_ins_car_id AND icbl.grp_id = " & hfGroupId.Value &
                         " ) " &
                 " ) " &
                         " SELECT " &
                          " pic.vivature_payer_desc " &
                          " , pic.pm_ins_car_id " &
                          " , CASE WHEN NVL((SELECT DISTINCT rec_count FROM BCBSMap),0) > 1 AND 'Y' = 'Y' THEN " &
                          " 'Y' " &
                          " ELSE " &
                          " 'N' " &
                          " END   multiTargetFlag " &
                          " , pic.cpid " &
                          " , pic.bcbs_mapping_flag " &
                          " , pic.emcid " &
                           " , pic.addr_state " &
                           " , pic.address_1 " &
                            " , pic.address_2 " &
                             " , pic.city " &
                              " , pic.zip " &
             " FROM " &
                          " pm_insurance_carriers pic " &
             " WHERE " &
                        " ( " &
                                "  (NVL((SELECT DISTINCT rec_count FROM BCBSMap), 0) = 0  AND pic.bcbs_mapping_flag = 'Y') " &
                                              "  OR " &
                                                   " (  " &
                                                              " NVL((SELECT DISTINCT rec_count FROM BCBSMap), 0) > 0   " &
                                                             "  AND " &
                                                            "    EXISTS  (SELECT 1   FROM    BCBSMap bcbs  WHERE    bcbs.pm_ins_car_id = pic.pm_ins_car_id  )   " &
                                                      " ) " &
                              " ) " &
            " ORDER BY " &
                                " pic.vivature_payer_desc "

            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(Query, con)
            Dim daBCBS As New OracleDataAdapter(cmd)
            Dim dtBCBS As New DataTable()
            con.Open()
            daBCBS.Fill(dtBCBS)





            If dtBCBS.Rows(0)("multiTargetFlag").ToString = "Y" Then
                ramPMBillingSetup.Alert("Unable to map, since multiple Local BCBS records are mapped")
            ElseIf dtBCBS.Rows(0)("multiTargetFlag").ToString = "N" Then
                If dtBCBS.Rows.Count = 1 Then
                    tdBCBSCombo.Style.Add("display", "none")
                    tdBCBSLabel.Style.Add("display", "")
                    lblBCBSCarrierText.Text = dtBCBS.Rows(0)("vivature_payer_desc").ToString
                    lblLocalBCBSID.Text = dtBCBS.Rows(0)("pm_ins_car_id").ToString
                Else
                    tdBCBSCombo.Style.Add("display", "")
                    tdBCBSLabel.Style.Add("display", "none")
                    rcbBCBSMapCarrierName.DataSource = dtBCBS
                    rcbBCBSMapCarrierName.DataBind()
                End If

                cmd.Connection = con
                cmd.CommandText = " SELECT " &
                                          " COUNT(DISTINCT pic.pm_ins_car_id)     total " &
                                          " , SUM((SELECT COUNT(*) FROM ins_car_billing_lookup icbl WHERE icbl.pm_ins_car_id  = pic.pm_ins_car_id AND icbl.grp_id = " & hfGroupId.Value & ")) mapped " &
                                     " FROM " &
                                           " pm_insurance_carriers pic " &
                                     " WHERE " &
                                           "pic.bcbs_mapping_flag = 'Y' "

                sdr = cmd.ExecuteReader()
                sdr.Read()
                If sdr.HasRows Then
                    lblTotalBCBSText.Text = sdr("total").ToString
                    lblBCBSMappedCount.Text = sdr("mapped").ToString
                    lblBCBSNotMappedCount.Text = sdr("total") - sdr("mapped")
                End If

                rcbBCBSMapCarrierName.Text = ""
                rcbBCBSMapCarrierName.ClearSelection()
                rwMapBCBS.VisibleOnPageLoad = True
                rwMapBCBS.Visible = True
            End If


        Catch ex As Exception
            sdr.Dispose()
            cmd.Dispose()
            con.Close()
        End Try



    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBCBSCarrierName(ByVal context As RadComboBoxContext) As RadComboBoxData

        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim l_sqlConnStr As New ConnString
        Dim query As String
        Dim match As String = ""
        Dim wherecond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("match") <> "" Then
            match = "%" & context("match").ToString.ToUpper & "%"
            wherecond = String.Format(" AND (UPPER(pic.vivature_payer_desc) LIKE '{0}' OR UPPER(pic.primary_identifier) LIKE '{0}') ", match)
        End If


        If wherecond <> "" Then

            query = " SELECT " &
                                                            "   pic.pm_ins_car_id " &
                                                            " , pic.vivature_payer_desc " &
                                                            " , pic.state " &
                                                            " , pic.primary_identifier " &
                                                    " FROM " &
                                                        "  pm_insurance_carriers     pic " &
                                                    " WHERE " &
                                                            " pic.bcbs_mapping_flag = 'Y' " &
                                                           wherecond

            Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

            Dim cmd As New OracleCommand(query, con)
            Dim daCarrier As New OracleDataAdapter(cmd)
            Dim dtCarrier As New DataTable()

            Try

                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daCarrier.Fill(dtCarrier)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtCarrier.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("vivature_payer_desc").ToString()
                    itemData.Value = dtRow("pm_ins_car_id").ToString()
                    itemData.Attributes("state") = dtRow("state").ToString()
                    itemData.Attributes("primary_identifier") = dtRow("primary_identifier").ToString()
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
                dtCarrier.Dispose()
                daCarrier.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    Protected Sub rbBCBSMapping_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbBCBSMapping.Click
        con = New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim l_msg As OracleParameter
        Try

            Dim query As String = " DECLARE " &
                                            " l_count   number; " &
                                   " BEGIN " &
                                             " /* Skip process when target is not set */" &
                                   " IF :P_TARGET_PM_INS_CAR_ID IS NULL THEN " &
                                             " :P_MESSAGE := 'TARGET_PM_INS_CAR_ID IS NOT FOUND' ; " &
                                  " RETURN ; " &
                                    " END IF ; " &
                                            " /* Check whether the BCBS records already been mapped with the other carrier which is not a selected target */" &
                                    " SELECT " &
                                                 " COUNT(*) " &
                                 " INTO  " &
                                              " l_count " &
                                 " FROM " &
                                              " ins_car_billing_lookup		icbl " &
                                              " JOIN pm_insurance_carriers	pic		ON (pic.pm_ins_car_id = icbl.pm_ins_car_id) " &
                                 " WHERE " &
                                              " icbl.grp_id = :P_GRP_ID " &
                                              " AND icbl.billing_pm_ins_car_id NOT IN (:P_TARGET_PM_INS_CAR_ID) " &
                                              " AND pic.bcbs_mapping_flag = 'Y' ;	 " &
                                 " /* Skip process when mapped record with differnet target exists */" &
                                 " IF l_count > 0 THEN " &
                                            " :P_MESSAGE := 'ALREADY_MAPPED_WITH_DIFF_TARGET' ; " &
      " RETURN ; " &
     " END IF ;	 " &
     " /* Map the records with given target */" &
     " INSERT INTO " &
                      " ins_car_billing_lookup ( " &
                       " grp_id " &
                       " , pm_ins_car_id " &
                       " , billing_pm_ins_car_id " &
                       " ) " &
      " SELECT " &
                       " :P_GRP_ID " &
                       " , pc.pm_ins_car_id " &
                       " , :P_TARGET_PM_INS_CAR_ID  " &
      " FROM " &
                        " pm_insurance_carriers pc " &
      " WHERE " &
                       " pc.bcbs_mapping_flag = 'Y'  " &
                       " AND NOT EXISTS " &
                                  " ( " &
 _
                         " SELECT  " &
                                   " 1 " &
                         " FROM  " &
                                  " ins_car_billing_lookup ic " &
                         " WHERE " &
                                  " ic.grp_id = :P_GRP_ID " &
                                  " AND ic.pm_ins_car_id = pc.pm_ins_car_id " &
                                   " ) ;		 " &
         " :P_MESSAGE := 'SUCCESS' ;	 " &
      " EXCEPTION			 " &
     " WHEN OTHERS THEN " &
                  " :P_MESSAGE := 'ERROR IN PROC : ' || SQLERRM ; " &
         " ROLLBACK ; " &
    " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_TARGET_PM_INS_CAR_ID", OracleType.VarChar, 10).Value = If(lblLocalBCBSID.Text = "", rcbBCBSMapCarrierName.SelectedValue, lblLocalBCBSID.Text)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = hfGroupId.Value

            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            l_msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_msg)
            cmd.ExecuteNonQuery()

            l_msg.Value = l_msg.Value.ToString().Trim()
            If l_msg.Value <> "SUCCESS" Then
                ramPMBillingSetup.Alert(l_msg.Value)
            Else
                ramPMBillingSetup.Alert("Mapped Successfully.")
                rwMapBCBS.VisibleOnPageLoad = False
                rwMapBCBS.Visible = True
                rgInsMappingSoft.Rebind()
            End If

        Catch ex As Exception

        End Try

    End Sub

    Protected Sub edsRoutingCategories_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRoutingCategories.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            CategoryKey = DirectCast(e.Entity, PMBillingSetupExtModel.PM_AR_CAT_ROUTE_USERS).PM_AR_CAT_ROU_USR_ID
        End If
    End Sub

    Protected Sub edsRoutingCategories_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRoutingCategories.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgCategory.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgCategory, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.AMD_ROU_RUL_ID=" & If(rgRouting.SelectedValue Is Nothing, "0", rgRouting.SelectedValue)
    End Sub


    Protected Sub rgCategory_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCategory.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Or e.CommandName = "Release" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                CategoryKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_AR_CAT_ROU_USR_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            CategoryKey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgCategory.AllowFilteringByColumn = False
            ClearFilterExpression(rgCategory)
            rgCategory.MasterTableView.ClearSelectedItems()

        End If


        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "yes"
            rgCategory.ClientSettings.Selecting.AllowRowSelect = False
            rgCategory.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgCategory.ClientSettings.Selecting.AllowRowSelect = True
        End If
        Dim cmdItem As GridCommandItem = DirectCast(rgCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

        If e.CommandName = "InitInsert" Then
            rgCategory.MasterTableView.GetColumn("CategoryEditCmdClmn").Visible = True
        End If
    End Sub

    Protected Sub rgCategory_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCategory.ItemDataBound



        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing

            If rgCategory.EditIndexes.Count > 0 Or rgCategory.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("CategoryEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("CategoryDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If



            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then

                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkRoutingCategory"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkRoutingCategory"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''Visible Edit column only in edit mode
            If e.Item.IsInEditMode Then
                rgCategory.MasterTableView.GetColumn("CategoryEditCmdClmn").Visible = True
            Else
                rgCategory.MasterTableView.GetColumn("CategoryEditCmdClmn").Visible = False
            End If


            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCategory.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbCategory As RadComboBox = TryCast(edititem("PM_AR_CATEGORIES.CATEGORY_CODE").FindControl("rcbRoutingCategory"), RadComboBox)
                    rcbCategory.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

        End If
    End Sub

    Protected Sub edsRoutingCategories_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRoutingCategories.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            CategoryKey = DirectCast(e.Entity, PMBillingSetupExtModel.PM_AR_CAT_ROUTE_USERS).PM_AR_CAT_ROU_USR_ID
        End If
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
            If TypeOf ProviderCol Is GridBoundColumn Then
                Dim ProviderClmn As GridBoundColumn = TryCast(ProviderCol, GridBoundColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgCategory_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCategory.ItemInserted
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If

            If e.Exception.InnerException.Message.Contains("ORA-00001") Then

            Else
                lblErrMsg.Text = e.Exception.InnerException.Message
            End If

        End If
    End Sub

    Protected Sub rgCategory_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCategory.PreRender
        If CategoryKey = "" Then
            If rgCategory.Items.Count > 0 And rgCategory.EditIndexes.Count = 0 And Not rgCategory.MasterTableView.IsItemInserted And rgCategory.SelectedIndexes.Count = 0 Then
                rgCategory.Items(0).Selected = True
                rgCategory.SelectedIndexes.Add(0)
                rgCategory.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgCategory.MasterTableView.FindItemByKeyValue("PM_AR_CAT_ROU_USR_ID", Convert.ToInt32(CategoryKey)) IsNot Nothing Then
                rgCategory.MasterTableView.FindItemByKeyValue("PM_AR_CAT_ROU_USR_ID", Convert.ToInt32(CategoryKey)).Selected = True
            End If
        End If



    End Sub

    '' Additional PR Tab 
    Protected Sub rgHealthCenters_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgHealthCenters.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgHealthCenters.AllowFilteringByColumn = True
            TryCast(rgHealthCenters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHealthCentersShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgHealthCenters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHealthCentersShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgHealthCenters.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgHealthCenters.AllowFilteringByColumn = False
            ClearFilterExpression(rgHealthCenters)
            TryCast(rgHealthCenters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHealthCentersShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgHealthCenters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHealthCentersShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgHealthCenters.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgHealthCenters)
            rgHealthCenters.Rebind()
            rgHealthCenters.AllowFilteringByColumn = True
        ElseIf e.CommandName = "RebindGrid" Then
            rgHealthCenters.AllowFilteringByColumn = False
            ClearFilterExpression(rgHealthCenters)
            TryCast(rgHealthCenters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHealthCentersShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgHealthCenters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHealthCentersShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgHealthCenters.Rebind()
        End If

        If e.CommandName = "RowClick" Then
            rgAddPrAllocCodes.Rebind()
        End If

    End Sub

    Protected Sub rgHealthCenters_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgHealthCenters.PreRender
        If rgHealthCenters.MasterTableView.Items.Count <> 0 And rgHealthCenters.SelectedIndexes.Count = 0 And Not rgHealthCenters.MasterTableView.IsItemInserted Then
            rgHealthCenters.SelectedIndexes.Add(0)
            rgHealthCenters.MasterTableView.Items(0).Selected = True
            rgHealthCenters.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgHealthCenters.SelectedIndexes.Count = 0 Then
            rgAddPrAllocCodes.Rebind()
        End If
        If rgHealthCenters.AllowFilteringByColumn Then
            TryCast(rgHealthCenters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHealthCentersShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgHealthCenters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHealthCentersShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgHealthCenters.AllowFilteringByColumn Then
            TryCast(rgHealthCenters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHealthCentersShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgHealthCenters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHealthCentersShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgHealthCenters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHealthCentersClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAllocationCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)

        Dim l_sqlConnStr As New ConnString
        Dim query As String
        Dim matchStr As String = ""



        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"

            query = " SELECT " &
                                " cac.clm_alloc_id        clmAllocID " &
                                " , cac.allocation_code   allocCode " &
                                " , cac.allocation_type   allocType " &
                                 " , cac.description   description " &
                    " FROM " &
                                " claim_allocation_codes cac " &
                    " WHERE " &
                                 " (UPPER(cac.allocation_code) LIKE '" & matchStr & "'" &
                                "  OR UPPER(cac.allocation_type) LIKE '" & matchStr & "') " &
                                " AND NOT EXISTS " &
                                " ( SELECT 1 FROM additional_pr_alloc_codes apac WHERE apac.clm_alloc_id = cac.clm_alloc_id AND apac.hc_id = " & context("hcid") & ")" &
                            " ORDER BY " &
                                " cac.allocation_code "


            Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim da As New OracleDataAdapter(cmd)
            Dim dt As New DataTable()

            Try
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                da.Fill(dt)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dt.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("allocCode").ToString()
                    itemData.Value = dtRow("clmAllocID").ToString()
                    itemData.Attributes("allocCode") = dtRow("allocCode").ToString()
                    itemData.Attributes("allocType") = dtRow("allocType").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dt.Dispose()
                da.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData

    End Function

    Protected Sub rgAddPrAllocCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAddPrAllocCodes.ItemCommand
        If e.CommandName = "PerformInsert" Then
            edsAddPRAllocCodes.InsertParameters("CLM_ALLOC_ID").DefaultValue = TryCast(e.Item.FindControl("rcbAllocCodes"), RadComboBox).SelectedValue
        ElseIf e.CommandName = "ShowFilter" Then
            rgAddPrAllocCodes.AllowFilteringByColumn = True
            TryCast(rgAddPrAllocCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllocCodeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAddPrAllocCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllocCodeShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAddPrAllocCodes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAddPrAllocCodes.AllowFilteringByColumn = False
            ClearFilterExpression(rgAddPrAllocCodes)
            TryCast(rgAddPrAllocCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllocCodeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAddPrAllocCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllocCodeShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgAddPrAllocCodes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAddPrAllocCodes)
            rgAddPrAllocCodes.Rebind()
            rgAddPrAllocCodes.AllowFilteringByColumn = True
        End If


        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgAddPrAllocCodes)
            rgAddPrAllocCodes.AllowFilteringByColumn = False
            rgAddPrAllocCodes.MasterTableView.ClearSelectedItems()
            rgAddPrAllocCodes.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
            rgAddPrAllocCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAddPrAllocCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                AddAllocCodeId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADD_PR_ALLOC_CODE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            AddAllocCodeId = ""
        End If
    End Sub

    Protected Sub rgAddPrAllocCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAddPrAllocCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgAddPrAllocCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgAddPrAllocCodes.EditIndexes.Count > 0 Or rgAddPrAllocCodes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("AllocCodeEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("AddAllocCodeDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.OwnerTableView.IsItemInserted = False And e.Item.IsInEditMode = False Then
                rgAddPrAllocCodes.MasterTableView.GetColumn("AllocCodeEditCmdClmn").Visible = False
            End If



            If e.Item.OwnerTableView.IsItemInserted Then
                rgAddPrAllocCodes.MasterTableView.GetColumn("AllocCodeEditCmdClmn").Visible = True
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAllocCodeShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAllocCodeClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkAllocCodeCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkAllocCodeCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAddPrAllocCodes.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem("ALLOCATION_CODE").FindControl("rcbAllocCodes"), RadComboBox).Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgAddPrAllocCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAddPrAllocCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAddPrAllocCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAddPrAllocCodes.ItemInserted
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

    Protected Sub rgAddPrAllocCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAddPrAllocCodes.PreRender
        If AddAllocCodeId = "" Then
            If rgAddPrAllocCodes.Items.Count > 0 And rgAddPrAllocCodes.EditIndexes.Count = 0 And Not rgAddPrAllocCodes.MasterTableView.IsItemInserted And rgAddPrAllocCodes.SelectedIndexes.Count = 0 Then
                rgAddPrAllocCodes.Items(0).Selected = True
                rgAddPrAllocCodes.SelectedIndexes.Add(0)
            End If
        Else
            If rgAddPrAllocCodes.MasterTableView.FindItemByKeyValue("ADD_PR_ALLOC_CODE_ID", Convert.ToInt32(AddAllocCodeId)) IsNot Nothing Then
                rgAddPrAllocCodes.MasterTableView.FindItemByKeyValue("ADD_PR_ALLOC_CODE_ID", Convert.ToInt32(AddAllocCodeId)).Selected = True
            End If

        End If


        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgAddPrAllocCodes.AllowFilteringByColumn Then
                TryCast(rgAddPrAllocCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllocCodeShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgAddPrAllocCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllocCodeShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgAddPrAllocCodes.AllowFilteringByColumn Then
                TryCast(rgAddPrAllocCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllocCodeShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgAddPrAllocCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllocCodeShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgAddPrAllocCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAllocCodeClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsAddPRAllocCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAddPRAllocCodes.Inserted
        If e.Exception Is Nothing Then
            AddAllocCodeId = DirectCast(e.Entity, PMBillingSetupExtModel.ADDITIONAL_PR_ALLOC_CODES).ADD_PR_ALLOC_CODE_ID
        End If
    End Sub

    Protected Sub edsAddPRAllocCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAddPRAllocCodes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgAddPrAllocCodes.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgAddPrAllocCodes, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.HC_ID= " & If(rgHealthCenters.SelectedValue Is Nothing, "0", rgHealthCenters.SelectedValue)
    End Sub

    Private Sub GetEDIProvCount()
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try
            con.Open()
            Dim GetEDIProvCountQuery As String = " SELECT " &
                                                " count(*)" &
                                             " FROM " &
                                                " pm_resources pr" &
                                            " WHERE " &
                                                " pr.ads_elig_def_prov_flag ='Y' " &
                                                " AND pr.grp_id = " & hfGroupId.Value

            cmd = New OracleCommand(GetEDIProvCountQuery, con)

            hfADSEDIProvCount.Value = cmd.ExecuteScalar()

        Catch ex As Exception
            lblErrMsg.Text = "Problem in getting ADS Eligibility Default Provider count. Please contact Administrator."
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    '' Added By Vignesh Babu.S.S on 11-04-2016 for CPT Replace Tab
    Protected Sub rgCPTReplaceHealth_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCPTReplaceHealth.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgCPTReplaceHealth.AllowFilteringByColumn = True
            TryCast(rgCPTReplaceHealth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceHealthCentersShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCPTReplaceHealth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceHealthCentersShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgCPTReplaceHealth.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCPTReplaceHealth.AllowFilteringByColumn = False
            ClearFilterExpression(rgCPTReplaceHealth)
            TryCast(rgCPTReplaceHealth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceHealthCentersShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCPTReplaceHealth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceHealthCentersShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgCPTReplaceHealth.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgCPTReplaceHealth)
            rgCPTReplaceHealth.Rebind()
            rgCPTReplaceHealth.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RowClick" Then
            rgCPTReplace.Rebind()
        End If
    End Sub

    '' Added By Vignesh Babu.S.S on 11-04-2016 for CPT Replace Tab
    Protected Sub rgCPTReplaceHealth_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCPTReplaceHealth.PreRender
        If rgCPTReplaceHealth.MasterTableView.Items.Count <> 0 And rgCPTReplaceHealth.SelectedIndexes.Count = 0 And Not rgCPTReplaceHealth.MasterTableView.IsItemInserted Then
            rgCPTReplaceHealth.SelectedIndexes.Add(0)
            rgCPTReplaceHealth.MasterTableView.Items(0).Selected = True
            rgCPTReplaceHealth.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgCPTReplaceHealth.SelectedIndexes.Count = 0 Then
            rgCPTReplaceHealth.Rebind()
        End If

        If rgCPTReplaceHealth.AllowFilteringByColumn Then
            TryCast(rgCPTReplaceHealth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceHealthCentersShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCPTReplaceHealth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceHealthCentersShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCPTReplaceHealth.AllowFilteringByColumn Then
            TryCast(rgCPTReplaceHealth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceHealthCentersShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCPTReplaceHealth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceHealthCentersShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCPTReplaceHealth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCPTReplaceHealthCentersClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsSettings_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsSettings.Updating
        If TryCast(e.Entity, PMBillingSetupModel.GROUP_AMD_BILLING_INFO).WRK_TIME_ZONE_ID = 0 Then
            TryCast(e.Entity, PMBillingSetupModel.GROUP_AMD_BILLING_INFO).WRK_TIME_ZONE_ID = Nothing
        End If
    End Sub

    '' Recognized Ar Exclusions Tab Starts ''

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRecARExclusions(ByVal grpID As String, ByVal sortExp As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.List(Of RecogARExclusions)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim RecogARExclusions As New RecogARExclusions
        Dim RecogARExclusionsList As New System.Collections.Generic.List(Of RecogARExclusions)
        Dim query As String = String.Empty
        Dim sortexpression As String
        Dim l_filterExp As String = ""
        Dim filterExpVal As String
        Dim wsBackStage As New wsBackStage

        If HttpContext.Current.Session("username") Is Nothing Then
            RecogARExclusions = New RecogARExclusions
            RecogARExclusions.ErrMsg = "Session Expired"
            RecogARExclusionsList.Add(RecogARExclusions)
            Return RecogARExclusionsList
        End If

        For Each Expressions As GridFilterExpression In filterExpression
            filterExpVal = wsBackStage.GetFilterExpression(Expressions)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next

        If l_filterExp <> "" Then
            l_filterExp = Replace(l_filterExp, "vivature_payer_desc", "UPPER(vivature_payer_desc)")
            l_filterExp = Replace(l_filterExp, "address_1", "UPPER(address_1)")
            l_filterExp = Replace(l_filterExp, "address_2", "UPPER(address_2)")
            l_filterExp = Replace(l_filterExp, "city", "UPPER(city)")
        End If

        sortexpression = " ORDER BY " & If(sortExp = String.Empty, " vivature_payer_desc, address_1 ", sortExp)
        Try
            con.Open()
            query = " SELECT " &
                        " q.* " &
                    " FROM ( " &
                        " SELECT " &
                                " raecl.recog_ar_excl_carr_id " &
                                " , raecl.pm_ins_car_id " &
                                " , raecl.grp_id " &
                                " , pic.vivature_payer_desc " &
                                " , pic.id_payer " &
                                " , pic.address_1 " &
                                " , pic.address_2 " &
                                " , pic.city " &
                                " , pic.state " &
                                " , pic.zip " &
                " FROM " &
                                " recog_ar_excl_carr_list           raecl " &
                                " JOIN pm_insurance_carriers	    pic	ON ( pic.pm_ins_car_id = raecl.pm_ins_caR_id ) " &
            " WHERE " &
                                " raecl.grp_id = " & grpID &
          " ) " &
        " q WHERE 1 = 1 " & l_filterExp.ToUpper & sortexpression

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                RecogARExclusions = New RecogARExclusions
                RecogARExclusions.recog_ar_excl_carr_id = dr("recog_ar_excl_carr_id").ToString
                RecogARExclusions.pm_ins_car_id = dr("pm_ins_car_id").ToString
                RecogARExclusions.grp_id = dr("grp_id").ToString()
                RecogARExclusions.vivature_payer_desc = dr("vivature_payer_desc").ToString
                RecogARExclusions.id_payer = dr("id_payer").ToString
                RecogARExclusions.address_1 = dr("address_1").ToString
                RecogARExclusions.address_2 = dr("address_2").ToString
                RecogARExclusions.city = dr("city").ToString
                RecogARExclusions.state = dr("state").ToString
                RecogARExclusions.zip = dr("zip").ToString
                RecogARExclusions.ErrMsg = "SUCCESS"
                RecogARExclusionsList.Add(RecogARExclusions)
            Next

        Catch ex As Exception
            RecogARExclusions = New RecogARExclusions
            RecogARExclusions.ErrMsg = ex.Message.Replace("""", "'")
            RecogARExclusionsList.Add(RecogARExclusions)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return RecogARExclusionsList
    End Function

    Public Class RecogARExclusions
        Private _recog_ar_excl_carr_id As String
        Private _pm_ins_car_id As String
        Private _grp_id As String
        Private _vivature_payer_desc As String
        Private _id_payer As String
        Private _address_1 As String
        Private _address_2 As String
        Private _city As String
        Private _state As String
        Private _zip As String
        Private _ErrMsg As String
        Public Property recog_ar_excl_carr_id As String
            Get
                Return _recog_ar_excl_carr_id
            End Get
            Set(ByVal value As String)
                If Me._recog_ar_excl_carr_id <> value Then
                    Me._recog_ar_excl_carr_id = value
                End If
            End Set
        End Property

        Public Property pm_ins_car_id As String
            Get
                Return _pm_ins_car_id
            End Get
            Set(ByVal value As String)
                If Me._pm_ins_car_id <> value Then
                    Me._pm_ins_car_id = value
                End If
            End Set
        End Property
        Public Property grp_id As String
            Get
                Return _grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property
        Public Property vivature_payer_desc As String
            Get
                Return _vivature_payer_desc
            End Get
            Set(ByVal value As String)
                If Me._vivature_payer_desc <> value Then
                    Me._vivature_payer_desc = value
                End If
            End Set
        End Property

        Public Property id_payer As String
            Get
                Return _id_payer
            End Get
            Set(ByVal value As String)
                If Me._id_payer <> value Then
                    Me._id_payer = value
                End If
            End Set
        End Property

        Public Property address_1 As String
            Get
                Return _address_1
            End Get
            Set(ByVal value As String)
                If Me._address_1 <> value Then
                    Me._address_1 = value
                End If
            End Set
        End Property
        Public Property address_2 As String
            Get
                Return _address_2
            End Get
            Set(ByVal value As String)
                If Me._address_2 <> value Then
                    Me._address_2 = value
                End If
            End Set
        End Property
        Public Property city As String
            Get
                Return _city
            End Get
            Set(ByVal value As String)
                If Me._city <> value Then
                    Me._city = value
                End If
            End Set
        End Property

        Public Property state As String
            Get
                Return _state
            End Get
            Set(ByVal value As String)
                If Me._state <> value Then
                    Me._state = value
                End If
            End Set
        End Property
        Public Property zip As String
            Get
                Return _zip
            End Get
            Set(ByVal value As String)
                If Me._zip <> value Then
                    Me._zip = value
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
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetVivaPayerDesc(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim l_ConnStr As New ConnString
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        'If context("matchStr").ToString <> "" Then
        'matchStr = " vivature_payer_desc '" + context("matchStr").ToString.ToUpper & "%'"

        If context("GrpID") <> "" Then
            query = " SELECT " &
                              " pm_ins_car_id " &
                              " , vivature_payer_desc " &
                              " , id_payer " &
                              " , address_1 " &
                              " , address_2 " &
                              " , city " &
                              " , state " &
                              " , zip " &
           " FROM " &
                              " pm_insurance_carriers   pic " &
           " WHERE " &
                              " billable_flag = 'Y' " &
                              " AND NOT EXISTS (SELECT 1 FROM recog_ar_excl_carr_list WHERE pm_ins_car_id = pic.pm_ins_car_id AND grp_id = " & context("GrpID") & " ) " &
           " ORDER BY " &
                              " vivature_payer_desc, address_1 "
        End If

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Dim cmd As New OracleCommand(query, con)
        Dim daVivPayDesc As New OracleDataAdapter(cmd)
        Dim dtVivPayDesc As New DataTable

        Try
            ' Dim items As New Generic.List(Of ComboBoxItem)
            con.Open()
            daVivPayDesc.Fill(dtVivPayDesc)
            For Each dtVivPayDescRow As DataRow In dtVivPayDesc.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtVivPayDescRow("vivature_payer_desc").ToString()
                itemData.Value = dtVivPayDescRow("pm_ins_car_id").ToString()
                itemData.Attributes("id_payer") = dtVivPayDescRow("id_payer").ToString()
                itemData.Attributes("address_1") = dtVivPayDescRow("address_1").ToString()
                itemData.Attributes("address_2") = dtVivPayDescRow("address_2").ToString()
                itemData.Attributes("city") = dtVivPayDescRow("city").ToString()
                itemData.Attributes("state") = dtVivPayDescRow("state").ToString()
                itemData.Attributes("zip") = dtVivPayDescRow("zip").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtVivPayDesc.Dispose()
            daVivPayDesc.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        ' End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageRecogARExclusions(ByVal mode As String, ByVal recog_ar_excl_carr_id As String, ByVal grp_id As String, ByVal pm_ins_car_id As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_recog_ar_id As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS|"
        'Dim AddID As OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " DECLARE " &
                            "l_count  number(10);" &
                     " BEGIN " &
                            " SELECT COUNT(*) INTO l_count FROM recog_ar_excl_carr_list WHERE grp_id = :P_GRP_ID AND pm_ins_car_id = :P_PM_INS_CAR_ID ; " &
                                    " IF l_count > 0 THEN " &
                                        " :P_MESSAGE := 'CARR_ALREADY_EXISTS'; " &
                                    " RETURN ; " &
                                    " END IF; " &
                                                " IF :P_MODE = 'INSERT' THEN " &
                                                        " INSERT INTO " &
                                                                " recog_ar_excl_carr_list ( " &
                                                                " pm_ins_car_id " &
                                                                " , grp_id " &
                                                                " ) " &
                                                        " VALUES " &
                                                                 " ( " &
                                                                 " :P_PM_INS_CAR_ID " &
                                                                 " , :P_GRP_ID " &
                                                                 " ) " &
                                                        " RETURNING " &
                                                                 " recog_ar_excl_carr_id " &
                                                        " INTO " &
                                                                 " :P_RECOG_AR_EXCL_CARR_ID ; " &
                                             " ELSIF :P_MODE = 'DELETE' THEN " &
                                                        " DELETE FROM recog_ar_excl_carr_list WHERE recog_ar_excl_carr_id = :P_RECOG_AR_EXCL_CARR_ID; " &
                                             " END IF ; " &
                                                        " :P_MESSAGE := 'SUCCESS' ; " &
                                            " EXCEPTION " &
                                                        " WHEN OTHERS THEN " &
                                                        " :P_MESSAGE := 'ERROR IN SAVING RECOG_AR_EXCLUSIONS - '|| SQLERRM ; " &
                                                        " ROLLBACK; " &
                                            " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_recog_ar_id = New OracleParameter("P_RECOG_AR_EXCL_CARR_ID", OracleType.Number, 10)
            l_recog_ar_id.Direction = ParameterDirection.InputOutput
            If recog_ar_excl_carr_id = "" Then
                l_recog_ar_id.Value = DBNull.Value
            Else
                l_recog_ar_id.Value = recog_ar_excl_carr_id
            End If
            cmd.Parameters.Add(l_recog_ar_id)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(grp_id <> "", grp_id, DBNull.Value)
            cmd.Parameters.Add("P_PM_INS_CAR_ID", OracleType.Number, 10).Value = IIf(pm_ins_car_id <> "", pm_ins_car_id, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                If mode <> "DELETE" Then
                    result = "SUCCESS|" + l_recog_ar_id.Value.ToString
                End If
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

    '' Recognized AR Exclusion Tab Ends ''

    'Added By Kavitha on 28-Sep-2017 ----------- Begin
    Protected Sub ITcbADSReqDrOrd_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim ITcbADSReqDrOrd As CheckBox = TryCast(sender, CheckBox)
        Dim lblITStartDate As Label = TryCast(ITcbADSReqDrOrd.NamingContainer.FindControl("ITlblStartDate"), Label)
        Dim tdStartDate As HtmlTableCell = TryCast(ITcbADSReqDrOrd.NamingContainer.FindControl("tdReqDate"), HtmlTableCell)

        ITcbADSReqDrOrd.Attributes.Add("onClick", "return ITcbADSReqDrOrd_onClick(this);")
        If ITcbADSReqDrOrd.Checked = False Then
            lblITStartDate.Style.Add("Visibility", "hidden")
            tdStartDate.Style.Add("visibility", "hidden")
        Else
            lblITStartDate.Style.Add("Visibility", "")
            tdStartDate.Style.Add("visibility", "")
        End If
    End Sub

    Protected Sub cbADSReqDrOrd_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim cbADSReqDrOrd As CheckBox = TryCast(sender, CheckBox)
        Dim lblStartDate As Label = TryCast(cbADSReqDrOrd.NamingContainer.FindControl("lblStartDate"), Label)
        Dim tdReqStartDate As HtmlTableCell = TryCast(cbADSReqDrOrd.NamingContainer.FindControl("tdReqDate"), HtmlTableCell)

        cbADSReqDrOrd.Attributes.Add("onClick", "return cbADSReqDrOrd_onClick(this);")
        If cbADSReqDrOrd.Checked = False Then
            lblStartDate.Style.Add("Visibility", "hidden")
            tdReqStartDate.Style.Add("visibility", "hidden")
        Else
            lblStartDate.Style.Add("Visibility", "")
            tdReqStartDate.Style.Add("visibility", "")
        End If
    End Sub
    'Added By Kavitha on 28-Sep-2017 ----------- End

    'Added by Karthik on 26-Jul-2018 ------- Start
    Protected Sub ITcbBillNutFlag_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim ITcbBillNutFlag As CheckBox = TryCast(sender, CheckBox)
        Dim ITlblBillNutStrtDate As Label = TryCast(ITcbBillNutFlag.NamingContainer.FindControl("ITlblBillNutStrtDate"), Label)
        Dim ITtdNutBillReqDate As HtmlTableCell = TryCast(ITcbBillNutFlag.NamingContainer.FindControl("ITtdNutBillReqDate"), HtmlTableCell)

        ITcbBillNutFlag.Attributes.Add("onClick", "return ITcbBillNutFlag_onClick(this);")
        If ITcbBillNutFlag.Checked = False Then
            ITlblBillNutStrtDate.Style.Add("Visibility", "hidden")
            ITtdNutBillReqDate.Style.Add("visibility", "hidden")
        Else
            ITlblBillNutStrtDate.Style.Add("Visibility", "")
            ITtdNutBillReqDate.Style.Add("visibility", "")
        End If
    End Sub
    'Added by Bilal on 10-Aug-2018 ------- Start
    Protected Sub cbINRequireEstPatFlag_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim cbINRequireEstPatFlag As CheckBox = TryCast(sender, CheckBox)
        If cbINRequireEstPatFlag.Checked = True Then
            cbINRequireEstPatFlag.Enabled = False
        Else
            cbINRequireEstPatFlag.Enabled = True
        End If
    End Sub
    'Added by Bilal on 10-Aug-2018 ------- End


    Protected Sub cbBillNutFlag_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim cbBillNutFlag As CheckBox = TryCast(sender, CheckBox)
        Dim lblBillNutStrtDate As Label = TryCast(cbBillNutFlag.NamingContainer.FindControl("lblBillNutStrtDate"), Label)
        Dim tdNutBillReqDate As HtmlTableCell = TryCast(cbBillNutFlag.NamingContainer.FindControl("tdNutBillReqDate"), HtmlTableCell)

        cbBillNutFlag.Attributes.Add("onClick", "return cbBillNutFlag_onClick(this);")
        If cbBillNutFlag.Checked = False Then
            lblBillNutStrtDate.Style.Add("Visibility", "hidden")
            tdNutBillReqDate.Style.Add("visibility", "hidden")
        Else
            lblBillNutStrtDate.Style.Add("Visibility", "")
            tdNutBillReqDate.Style.Add("visibility", "")
        End If
    End Sub
    'Added by Karthik on 26-Jul-2018 ------- End

    ' Added by Balkis on 11-Dec-2017 - Begin
    Protected Sub rcbEdAccMan_OnItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemEventArgs)
        If Not e.Item Is Nothing Then
            e.Item.Attributes.Add("disable_flag", e.Item.DataItem("disable_flag").ToString)
        End If
    End Sub

    Protected Sub rcbEdAccMan_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim rcbEdAccMan As RadComboBox = TryCast(sender, RadComboBox)
        For itm = 0 To rcbEdAccMan.Items.Count - 1
            If rcbEdAccMan.Items.Item(itm).Attributes("disable_flag").ToString = "Y" Then
                rcbEdAccMan.Items.Item(itm).Enabled = False
            Else
                rcbEdAccMan.Items.Item(itm).Enabled = True
            End If
        Next
    End Sub
    ' Added by Balkis on 11-Dec-2017 - End

    'Added by Sushmitha on 11-Apr-2018 - Begin

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetModBillInsurance(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_connstr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" And context("HCID").ToString <> "" Then

            matchStr = context("matchStr").ToString.ToUpper & "%"


            query = " SELECT " &
                             " pm.pm_ins_car_id " &
                             " , pm.vivature_payer_desc " &
                             " , pm.address_1 " &
                             " , pm.address_2 " &
                             " , pm.id_payer " &
                             " , pm.city " &
                             " , pm.state " &
                             " , pm.zip " &
                    " FROM " &
                            " pm_insurance_carriers pm" &
                    " WHERE " &
                            " pm.vivature_payer_desc LIKE '" & matchStr & "'" &
                            " AND NOT EXISTS (SELECT 1 FROM edi_modality_billing_setup embs WHERE embs.pm_ins_car_id = pm.pm_ins_car_id AND embs.hc_id = " & context("HCID").ToString & ") "



            Dim con As New OracleConnection
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("vivature_payer_desc").ToString()
                    itemData.Value = dtRow("pm_ins_car_id").ToString()
                    itemData.Attributes("vivature_payer_desc") = dtRow("vivature_payer_desc").ToString()
                    itemData.Attributes("address_1") = dtRow("address_1").ToString()
                    itemData.Attributes("address_2") = dtRow("address_2").ToString()
                    itemData.Attributes("id_payer") = dtRow("id_payer").ToString()
                    itemData.Attributes("city") = dtRow("city").ToString()
                    itemData.Attributes("state") = dtRow("state").ToString()
                    itemData.Attributes("zip") = dtRow("zip").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetModalityBill(ByVal GrpID As String, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ModalityBill)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daModality As New OracleDataAdapter
        Dim dsModality As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim ModalityList As New System.Collections.Generic.List(Of ModalityBill)
        Dim l_Modality As New ModalityBill
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Modality = New ModalityBill
            l_Modality.ErrMsg = "Session Expired"
            ModalityList.Add(l_Modality)
            Return ModalityList
        End If

        If sortExpression <> "" Then
            l_sortExpression = "ORDER BY " & sortExpression & ",edi_mod_bill_set_id"
        Else
            l_sortExpression = "ORDER BY vivature_payer_desc, edi_mod_bill_set_id " & ""
        End If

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
                If l_filterExpression <> "" Then
                    l_filterExpression = Replace(l_filterExpression, "address_1", "UPPER(address_1)")
                    l_filterExpression = Replace(l_filterExpression, "address_2", "UPPER(address_2)")
                    l_filterExpression = Replace(l_filterExpression, "city", "UPPER(city)")
                End If
            End If
        Next

        Try

            query = " SELECT " &
                                    " q.* " &
                                    " , Count(*) OVER()                                 usercnt" &
                                    " , ROW_NUMBER() OVER ( " & l_sortExpression & " )  rnum " &
                    " FROM ( " &
                                    " SELECT " &
                                          " hc.hc_name " &
                                          " , pic.vivature_payer_desc " &
                                          " , pic.address_1 " &
                                          " , pic.address_2 " &
                                          " , pic.id_payer " &
                                          " , pic.city " &
                                          " , pic.state " &
                                          " , pic.zip " &
                                          " , embs.edi_mod_bill_set_id" &
                                          " , embs.modality_limit" &
                                    " FROM " &
                                          " edi_modality_billing_setup      embs " &
                                          " JOIN pm_insurance_carriers      pic   ON    ( pic.pm_ins_car_id = embs.pm_ins_car_id ) " &
                                          " JOIN health_centers             hc    ON    ( hc.hc_id = embs.hc_id ) " &
                                    " WHERE " &
                                          " embs.grp_id = " & GrpID &
                    " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            daModality.SelectCommand = cmd
            daModality.Fill(dsModality)

            For Each drTrainer As DataRow In dsModality.Tables(0).Rows
                l_Modality = New ModalityBill
                l_Modality.hc_name = drTrainer("hc_name").ToString
                l_Modality.vivature_payer_desc = drTrainer("vivature_payer_desc").ToString
                l_Modality.edi_mod_bill_set_id = drTrainer("edi_mod_bill_set_id").ToString
                l_Modality.modality_limit = drTrainer("modality_limit").ToString
                If drTrainer("address_1").ToString <> "" Then
                    l_Modality.address_1 = drTrainer("address_1")
                Else
                    l_Modality.address_1 = " "
                End If

                If drTrainer("address_2").ToString <> "" Then
                    l_Modality.address_2 = drTrainer("address_2")
                Else
                    l_Modality.address_2 = " "
                End If

                If drTrainer("id_payer").ToString <> "" Then
                    l_Modality.id_payer = drTrainer("id_payer")
                Else
                    l_Modality.id_payer = " "
                End If

                If drTrainer("city").ToString <> "" Then
                    l_Modality.city = drTrainer("city")
                Else
                    l_Modality.city = " "
                End If

                If drTrainer("state").ToString <> "" Then
                    l_Modality.state = drTrainer("state")
                Else
                    l_Modality.state = " "
                End If

                If drTrainer("zip").ToString <> "" Then
                    l_Modality.zip = drTrainer("zip")
                Else
                    l_Modality.zip = " "
                End If

                l_Modality.ErrMsg = "SUCCESS"
                ModalityList.Add(l_Modality)
            Next

        Catch ex As Exception
            l_Modality = New ModalityBill
            l_Modality.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ModalityList.Add(l_Modality)
        Finally
            dsModality.Clear()
            daModality.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return ModalityList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function InsModalityBill(ByVal GrpID As String, ByVal edi_mod_bil_set_id As String, ByVal healthcenID As String, ByVal inscarID As String, ByVal modalityLimit As String, ByVal mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_ModalityID As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        Dim Query As String = ""
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If

        Try
            Query = " DECLARE " &
                        " l_err_point	NUMBER := 0 ; " &
                    " BEGIN " &
                    "   IF :P_MODE = 'INSERT' THEN " &
                    "       l_err_point := 1 ; " &
                    "       INSERT INTO " &
                    "           edi_modality_billing_setup ( " &
                    "               modality_limit " &
                    "               , grp_id " &
                    "               , hc_id " &
                    "               , pm_ins_car_id " &
                    "       ) " &
                    "       VALUES ( " &
                    "           :P_MODALITY_LIMIT " &
                    "           , :P_GRP_ID " &
                    "           , :P_HC_ID " &
                    "           , :P_PM_INS_CAR_ID " &
                    "       ) " &
                    "       RETURNING " &
                    "           edi_mod_bill_set_id  " &
                    "       INTO " &
                    "           :P_EDI_MOD_BILL_SET_ID ; " &
                    "   ELSIF : P_MODE = 'UPDATE' THEN " &
                    "           l_err_point := 2 ; " &
                    "           UPDATE " &
                    "                     edi_modality_billing_setup " &
                    "           SET " &
                    "                     modality_limit = :P_MODALITY_LIMIT " &
                    "           WHERE " &
                    "                     edi_mod_bill_set_id = :P_EDI_MOD_BILL_SET_ID ; " &
                    "   ELSIF :P_MODE = 'DELETE' THEN " &
                    "       l_err_point := 3 ; " &
                    "       DELETE FROM edi_modality_billing_setup WHERE edi_mod_bill_set_id = :P_EDI_MOD_BILL_SET_ID ; " &
                    "   END IF ; " &
                    "   :P_MESSAGE := 'SUCCESS' ; " &
                    " EXCEPTION " &
                    "   WHEN OTHERS THEN " &
                    "       :P_MESSAGE := 'ERROR ' || l_err_point || 'IN EDI_MODALITY_BILLING_SETUP - ' || SQLERRM ; " &
                    "       ROLLBACK ; " &
                    " END ;"


            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            l_ModalityID = New OracleParameter("P_EDI_MOD_BILL_SET_ID", OracleType.Number, 10)
            l_ModalityID.Direction = ParameterDirection.InputOutput
            If edi_mod_bil_set_id = "" Then
                l_ModalityID.Value = DBNull.Value
            Else
                l_ModalityID.Value = edi_mod_bil_set_id
            End If
            cmd.Parameters.Add(l_ModalityID)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(GrpID <> "", GrpID, DBNull.Value)
            cmd.Parameters.Add("P_HC_ID", OracleType.Number, 10).Value = IIf(healthcenID <> "", healthcenID, DBNull.Value)
            cmd.Parameters.Add("P_PM_INS_CAR_ID", OracleType.Number, 10).Value = IIf(inscarID <> "", inscarID, DBNull.Value)
            cmd.Parameters.Add("P_MODALITY_LIMIT", OracleType.Number, 10).Value = IIf(modalityLimit <> "", modalityLimit, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "Error|" + ErrMsg.Value.ToString
            Else
                If mode <> "DELETE" Then
                    result = result + "|" + l_ModalityID.Value.ToString
                End If
            End If

        Catch ex As Exception
            result = "Error|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result
    End Function

    Public Class ModalityBill
        Private _hc_name As String
        Private _vivature_payer_desc As String
        Private _edi_mod_bill_set_id As String
        Private _modality_limit As String
        Private _address_1 As String
        Private _address_2 As String
        Private _id_payer As String
        Private _city As String
        Private _state As String
        Private _zip As String
        Private _errMsg As String

        Public Property hc_name() As String
            Get
                Return Me._hc_name
            End Get
            Set(ByVal value As String)
                If Me._hc_name <> value Then
                    Me._hc_name = value
                End If
            End Set
        End Property

        Public Property vivature_payer_desc() As String
            Get
                Return Me._vivature_payer_desc
            End Get
            Set(ByVal value As String)
                If Me._vivature_payer_desc <> value Then
                    Me._vivature_payer_desc = value
                End If
            End Set
        End Property

        Public Property edi_mod_bill_set_id() As String
            Get
                Return Me._edi_mod_bill_set_id
            End Get
            Set(ByVal value As String)
                If Me._edi_mod_bill_set_id <> value Then
                    Me._edi_mod_bill_set_id = value
                End If
            End Set
        End Property
        Public Property modality_limit() As String
            Get
                Return Me._modality_limit
            End Get
            Set(ByVal value As String)
                If Me._modality_limit <> value Then
                    Me._modality_limit = value
                End If
            End Set
        End Property
        Public Property address_1() As String
            Get
                Return Me._address_1
            End Get
            Set(ByVal value As String)
                If Me._address_1 <> value Then
                    Me._address_1 = value
                End If
            End Set
        End Property
        Public Property address_2() As String
            Get
                Return Me._address_2
            End Get
            Set(ByVal value As String)
                If Me._address_2 <> value Then
                    Me._address_2 = value
                End If
            End Set
        End Property
        Public Property id_payer() As String
            Get
                Return Me._id_payer
            End Get
            Set(ByVal value As String)
                If Me._id_payer <> value Then
                    Me._id_payer = value
                End If
            End Set
        End Property
        Public Property city() As String
            Get
                Return Me._city
            End Get
            Set(ByVal value As String)
                If Me._city <> value Then
                    Me._city = value
                End If
            End Set
        End Property
        Public Property state() As String
            Get
                Return Me._state
            End Get
            Set(ByVal value As String)
                If Me._state <> value Then
                    Me._state = value
                End If
            End Set
        End Property
        Public Property zip() As String
            Get
                Return Me._zip
            End Get
            Set(ByVal value As String)
                If Me._zip <> value Then
                    Me._zip = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    'Added by Sushmitha on 11-Apr-2018 - End

    'Added by Deepika on 18-Jul-2018 - Begin

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetWFUsers(ByVal GrpID As String, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of OnboardUsers)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daOnboardUsers As New OracleDataAdapter
        Dim dsOnboardUsers As New DataSet
        Dim l_OnboardUsers As New OnboardUsers
        Dim OnboardUsersList As New System.Collections.Generic.List(Of OnboardUsers)
        Dim l_connstr As New ConnString
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim filterExp As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_OnboardUsers = New OnboardUsers
            l_OnboardUsers.ErrMsg = "Session Expired"
            OnboardUsersList.Add(l_OnboardUsers)
            Return OnboardUsersList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " role_name ", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp
            End If
            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, "role_description", "UPPER(role_description)")
            End If
        Next

        Try
            con.Open()
            query = " SELECT                                                                            " &
                    "      q.*                                                                          " &
                    "      , ROW_NUMBER() OVER ( " & sortExpression & " )                               " &
                    " FROM (      " &
                    "       SELECT                                                                      " &
                    "             wu.wf_usr_id                                                          " &
                    "            , wr.wf_role_id                                                        " &
                    "            , wr.role_name                                                         " &
                    "            , wr.role_description                                                  " &
                    "            , ou.org_usr_id                                                        " &
                    "            , ou.username                                                          " &
                    "            , wu.grp_id                                                            " &
                    "            , (SELECT COUNT(*) " &
                    "               FROM  " &
                    "                   vw_wf_process_grps              vwpg " &
                    "                   JOIN wf_task_txns               wftt    ON ( vwpg.wf_proc_txn_id = wftt.wf_proc_txn_id ) " &
                    "               WHERE " &
                    "                   wftt.org_usr_id = wu.org_usr_id " &
                    "                   AND vwpg.grp_id = wu.grp_id " &
                    "                   AND wftt.complete_flag = 'N') wf_task_count " &
                    "       FROM                                                                        " &
                    "            wf_roles                   wr                                          " &
                    "            JOIN wf_users		        wu   ON ( wu.wf_role_id = wr.wf_role_id )   " &
                    "            JOIN organization_users	ou   ON ( ou.org_usr_id = wu.org_usr_id )   " &
                    "   ) q" &
                    "       WHERE " &
                    "           q.grp_id =  " & GrpID &
                                l_filterExpression.ToUpper
            cmd = New OracleCommand(query, con)
            daOnboardUsers.SelectCommand = cmd
            daOnboardUsers.Fill(dsOnboardUsers)

            For Each dr As DataRow In dsOnboardUsers.Tables(0).Rows
                l_OnboardUsers = New OnboardUsers
                l_OnboardUsers.wf_usr_id = dr("wf_usr_id").ToString
                l_OnboardUsers.wf_role_id = dr("wf_role_id").ToString
                l_OnboardUsers.role_name = dr("role_name").ToString
                l_OnboardUsers.role_description = dr("role_description").ToString
                l_OnboardUsers.org_usr_id = dr("org_usr_id").ToString
                l_OnboardUsers.username = dr("username").ToString
                l_OnboardUsers.grp_id = dr("grp_id").ToString
                l_OnboardUsers.wf_task_count = dr("wf_task_count").ToString
                l_OnboardUsers.ErrMsg = "SUCCESS"
                OnboardUsersList.Add(l_OnboardUsers)
            Next
        Catch ex As Exception
            l_OnboardUsers = New OnboardUsers
            l_OnboardUsers.ErrMsg = ex.Message.Replace("""", "'")
            OnboardUsersList.Add(l_OnboardUsers)
        Finally
            dsOnboardUsers.Clear()
            daOnboardUsers.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return OnboardUsersList
    End Function

    Public Class OnboardUsers
        Private _wf_usr_id As String
        Private _wf_role_id As String
        Private _role_name As String
        Private _role_description As String
        Private _org_usr_id As String
        Private _username As String
        Private _grp_id As String
        Private _wf_task_count As String
        Private _ErrMsg As String

        Public Property wf_usr_id() As String
            Get
                Return Me._wf_usr_id
            End Get
            Set(ByVal value As String)
                If Me._wf_usr_id <> value Then
                    Me._wf_usr_id = value
                End If
            End Set
        End Property

        Public Property wf_role_id() As String
            Get
                Return Me._wf_role_id
            End Get
            Set(ByVal value As String)
                If Me._wf_role_id <> value Then
                    Me._wf_role_id = value
                End If
            End Set
        End Property

        Public Property role_name() As String
            Get
                Return Me._role_name
            End Get
            Set(ByVal value As String)
                If Me._role_name <> value Then
                    Me._role_name = value
                End If
            End Set
        End Property

        Public Property role_description() As String
            Get
                Return Me._role_description
            End Get
            Set(ByVal value As String)
                If Me._role_description <> value Then
                    Me._role_description = value
                End If
            End Set
        End Property

        Public Property org_usr_id() As String
            Get
                Return Me._org_usr_id
            End Get
            Set(ByVal value As String)
                If Me._org_usr_id <> value Then
                    Me._org_usr_id = value
                End If
            End Set
        End Property

        Public Property username() As String
            Get
                Return Me._username
            End Get
            Set(ByVal value As String)
                If Me._username <> value Then
                    Me._username = value
                End If
            End Set
        End Property

        Public Property grp_id() As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property
        Public Property wf_task_count() As String
            Get
                Return Me._wf_task_count
            End Get
            Set(ByVal value As String)
                If Me._wf_task_count <> value Then
                    Me._wf_task_count = value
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
    Public Shared Function GetRole(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_constr As New ConnString
        Dim combodata As New RadComboBoxData()

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray
            Return combodata
        End If

        query = " SELECT " &
                         " wr.wf_role_id " &
                         " , wr.role_name " &
                         " , wr.role_description " &
                " FROM " &
                         " wf_roles wr " &
                " WHERE " &
                         " NOT EXISTS ( SELECT 1 FROM wf_users wu WHERE wu.wf_role_id = wr.wf_role_id AND wu.grp_id = " & context("grpID") & ")" &
                " ORDER BY " &
                         " wr.role_name " &
                         " , wr.role_description "

        Dim con As New OracleConnection
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daRoles As New OracleDataAdapter(cmd)
        Dim dtRoles As New DataTable

        Try
            con.Open()
            daRoles.Fill(dtRoles)
            For Each drPayServices As DataRow In dtRoles.Rows
                itemData = New RadComboBoxItemData
                itemData.Value = drPayServices("wf_role_id").ToString
                itemData.Text = drPayServices("role_name").ToString
                itemData.Attributes("role_name") = drPayServices("role_name").ToString
                itemData.Attributes("role_description") = drPayServices("role_description").ToString
                result.Add(itemData)
            Next
            combodata.Items = result.ToArray
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray()
        Finally
            dtRoles.Dispose()
            daRoles.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetUser(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_constr As New ConnString
        Dim EnterKeyCond As String = ""
        Dim matchStr As String = ""
        Dim combodata As New RadComboBoxData()

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray
            Return combodata
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format(" AND ou.username LIKE '{0}' ", matchStr)
        End If

        query = " SELECT                        " &
                    "       ou.org_usr_id           " &
                    "       , ou.username           " &
                    " FROM                          " &
                    "       organization_users ou   " &
                    " WHERE   " &
                    "       EXISTS ( SELECT 1 FROM dba_role_privs WHERE granted_role = 'ECS_WORKFLOW_USER' AND grantee = ou.username )" &
                    EnterKeyCond &
                    " ORDER BY                      " &
                    "      username                 "

        Dim con As New OracleConnection
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daUsers As New OracleDataAdapter(cmd)
        Dim dtUsers As New DataTable

        Try
            con.Open()
            daUsers.Fill(dtUsers)
            For Each drPayServices As DataRow In dtUsers.Rows
                itemData = New RadComboBoxItemData
                itemData.Value = drPayServices("org_usr_id").ToString
                itemData.Text = drPayServices("username").ToString
                itemData.Attributes("username") = drPayServices("username").ToString
                result.Add(itemData)
            Next
            combodata.Items = result.ToArray
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray()
        Finally
            dtUsers.Dispose()
            daUsers.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        'End If
        Return combodata
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function UsersSave(ByVal GrpId As String, ByVal Mode As String, ByVal Role As String, ByVal User As String, ByVal WfUsrId As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_WfUsrId As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " DECLARE                                                                                       " &
                    "    l_err_point	NUMBER :=0 ;                                                                " &
                    " BEGIN                                                                                         " &
                    "    IF :P_MODE = 'INSERT' THEN                                                                 " &
                    "        l_err_point := 1 ;                                                                     " &
                    "        INSERT INTO                                                                            " &
                    "           wf_users(                                                                           " &
                    "           grp_id                                                                              " &
                    "           , wf_role_id                                                                        " &
                    "           , org_usr_id                                                                        " &
                    "           )                                                                                   " &
                    "        VALUES(                                                                                " &
                    "               :P_GRP_ID                                                                       " &
                    "               , :P_WF_ROLE_ID                                                                 " &
                    "               , :P_ORG_USR_ID                                                                 " &
                    "             )                                                                                 " &
                    "     RETURNING                                                                                 " &
                    "         wf_usr_id                                                                             " &
                    "     INTO                                                                                      " &
                    "        :P_WF_USR_ID ;                                                                         " &
                    "  ELSIF :P_MODE = 'UPDATE' THEN                                                                " &
                    "       l_err_point := 2 ;                                                                      " &
                    "       UPDATE                                                                                  " &
                    "           wf_users                                                                            " &
                    "       SET                                                                                     " &
                    "           org_usr_id =  :P_ORG_USR_ID                                               " &
                    "       WHERE                                                                                   " &
                    "           wf_usr_id= :P_WF_USR_ID                                                             " &
                    "           AND org_usr_id <> :P_ORG_USR_ID ;                                                   " &
                    "  ELSIF :P_MODE = 'DELETE' THEN                                                                " &
                    "           l_err_point := 3 ;                                                                  " &
                    "           DELETE FROM wf_users WHERE wf_usr_id = :P_WF_USR_ID ;                               " &
                    " END IF ;                                                                                      " &
                    "   :P_MESSAGE := 'SUCCESS' ;                                                                   " &
                    " EXCEPTION                                                                                     " &
                    "   WHEN OTHERS THEN                                                                            " &
                    "       :P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE WF USERS -  ' || SQLERRM ;         " &
                    "       ROLLBACK ;                                                                              " &
                    " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_WfUsrId = New OracleParameter("P_WF_USR_ID", OracleType.Number, 10)
            l_WfUsrId.Direction = ParameterDirection.InputOutput
            If WfUsrId = "" Then
                l_WfUsrId.Value = DBNull.Value
            Else
                l_WfUsrId.Value = WfUsrId
            End If
            cmd.Parameters.Add(l_WfUsrId)
            cmd.Parameters.Add("P_GRP_ID", OracleType.VarChar, 60).Value = IIf(GrpId <> "", GrpId, DBNull.Value)
            cmd.Parameters.Add("P_WF_ROLE_ID", OracleType.VarChar, 20).Value = IIf(Role <> "", Role, DBNull.Value)
            cmd.Parameters.Add("P_ORG_USR_ID", OracleType.VarChar, 20).Value = IIf(User <> "", User, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + l_WfUsrId.Value.ToString
                End If
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    'Added by Deepika on 18-Jul-2018 - End

End Class





