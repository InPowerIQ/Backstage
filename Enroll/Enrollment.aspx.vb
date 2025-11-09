'=======================================================================================================================================
'' Purpose : Enrollment
''
''   Who                    When                What  
'' ----------            -----------           -------
'' Balkis,Karthik,        02-Mar-2016           Initial
'' Santhi,vigneshwari
''
'' Balkis                 16-Mar-2016           Only Employment/Plans tab.
''
'' Balkis,Karthik,        17-Mar-2016           Bind Combobox in Employment/Plans tab using web service.
'' Santhi, Vigneshwari                          Assign datasource dynamically for ACA, Beneficiaries, Flex.
''                                              Paging for plan participants grid.
''      
'' Balkis                 17-Mar-2016           Merge Address, Other Coverages, Portal, Contact Info and Alt keys tab.
''
'' Balkis,Karthik,        21-Mar-2016           Merge Dependents tab. Use Insert and update command for party details instead
'' Vigneshwari                                  of procedure. Check Event target in pre-render events.
''
'' Balkis, Vigneshwari    22-Mar-2016           Assign insurance datasource on button click. Use webservice to bind combobox in 
''                                              dependents tab.
''
'' Balkis                 22-Mar-2016           Restrict opening batch edit while row click in rgPlanparticipants.
''
'' Vigneshwari,           25-Mar-2016           Dependents,Plans Grid – Grid Created Changed  Scroll top removed for Dependents grid
'' Santhi                                       When row click, false batch edit mode in Dependents Plan grid,paging for Plans grid.
''                                              Merge customer service tab. 
''
'' Balkis, Karthik,       28-Mar-2016           While selecting parties from other tabs, make "Employment/Plans" tab as selected.
'' Santhi                                       Added Order by in sdsEmpAcaStatus, sdsBenefitCodes datasources.
''                                              Called procedure from javascript to save locations.
''
'' Karthi                 31-Mar-2016           Called procedure from javascript to save plan participants,network, coverage, volutary dependent and age rated.
''
'' Vigneshwari,           01-Apr-2016           Called procedure from javascript to save plan participants and network in dependents tab.    
'' Balkis                                       Made changes mentioned in document and code review.
''
'' Karthik,               08-Apr-2016           Restrict double save in Employment/plans and Dependants tab, Included date validation in javascript.
'' Balkis                                       Made "Employment/plans" tab as selected, while add party from other tabs.
''
'' Vigneshwari            11-Apr-2016           Network Clientside Validation in Employment and dependents error fixed
''
'' Karthik                13-Apr-2016           Added parameters for ManagePlanParticipants PageMethod to avoid additional queries in procedure.
''                                              Fixed issue with voluntary dependents while saving.
''
'' Karthik                14-Apr-2016           Fixed issue with voluntary volume, ancillary rate in coverages while updating.
''
'' Balkis, Karthik        02-May-2016           Changed all codes into client side.
'' Santhi, kavi
'' Siddharth, VijayaLakshmi
'' Malathy, Yogesh
''
'' Balkis, Karthik        09-May-2016           Made changes based on document and code review changes.
'' Santhi, kavi
'' Siddharth, VijayaLakshmi
'' Malathy, Yogesh
''
'' Balkis, Karthik        10-May-2016           Fix issues while term group insured and while adding plans.
''
'' Balkis, Karthik        12-May-2016           Fixed issue while updating Party record, Autofocus to plan num field while adding, 
''                                              Increased dependents grid height.
''
'' Karthik                13-May-2016           Fixed issue while adding plan, modified grid height to utilise max space(rgEmployment, rgDependents).
''
'' Karthik                18-May-2016           Implemented alert message when grid has unsaved changes.
''
'' Siddharth.R            10-May-2016           Called the ucClientnotes.ascx user control for performance issues.
''
'' Balkis                 23-May-2016           Added EnableLoadOnDemand property for rcbCvgType radcombobox.
'' , Siddharth.R                                Modified GetCallTypes function to check matchstr <> "".                                              
''
'' Balkis                 24-May-2016           Added scrollLeft property for rgPlanParticipants, rgCoverages and rgDepPlanDetails radgrid.
''                                              Modify orderby in GetCobraLettersList function as per Heidi.
''
'' Yogesh                 25-May-2016           Changed the More button Radwindow drop downs to client side.
''
'' Santhi                 26-May-2016           Changed the Pty_id while Saving Cobra_Event_Dates from Dependant.
'' , Malathy                                    Enter key problem fixed for dropdown in flex.
'' , Balkis                                     Remove one validation from ManageGroupInsured page method and added in rbEmpSave_OnClientClicked event.
''
'' Balkis                 02-Jun-2016           Add "BackStage_CommonStyles.css" link.
''
'' Balkis                 03-Jun-2016           Fix date issue in dependents tab. Check null for annual_sal in rcbPlans_OnClientSelectedIndexChanged.
''
'' Malathy                09-Jun-2016            To fix alert(Please save or cancel) showing problem in flex.
''
'' Karthik                13-Jun-2016            Fixed issue with plan participant date validation.
''
'' Karthik                14-Jun-2016           Changed attachments to client side, Fixed address tab term date isuue, Party SSN exists issue,
''                                              Implemented Plan Part term event validation in client.
''
'' Karthik                17-Jun-2016           Implemented Ajax panel while saving Group Insured to restrict multiple record save, Added modal property for rwVoluntarry
''
'' Karthik,               22-Jun-2016           Not allow to remove the term event while updating in group insured and plan participants. 
'' Balkis                                       Show ajax in flex. In customer service tab, for rcbCalltype combobox, rcbCust_OnClientItemsRequested is called.
''
'' karthik                24-Jun-2016           Fixed issue with Age rated members.
''
'' Siddharth              28-Jun-2016           Removed the ExecuteNotes functionality and ucExecuteNotes.ascx user control
''
'' Siddharth, Karthik      06-Jul-2016          Added 'hfEnrollWindowTitle' for distinguish the View Enrollment and Customer Service page and fixed the TRUNC(SYSDATE) problem
''                                              Fixed select column exposed issue in rgAgeRated grid.
''
'' Malathy                 08-Jul-2016          Fixed Coverage type combo box performance issue in other coverage tab.
''
'' Balkis, Karthik         14-Jul-2016          Fixed wrong item selection issue (if items has same text) in rcbPlans, rcbDepPlans. 
''
'' Karthik                 21-Jul-2016          Fixed default date issue in plan participant child grids, fixed Employment term date alert issue.
''
'' Karthik                 26-Jul-2016          Corrected a spelling mistake in dependents tab.
''
'' Karthik                 27-Jul-2016          Fixed issue while assigning call status, Updating call type in Customer Service Tab. 
''
'' Karthik                 04-Aug-2016          Exposed all call types without search condition in customer service tab. 
''
'' Balkis                  09-Aug-2016          If the context is view make party details as readonly or disable.
''
'' Malathy                 16-Aug-2016          To redirect claim Query Page      
''
'' Karthik                 30-Aug-2016          Fixed loading panel issue with Plan Participants, Cobra Event Date grids.
''
'' Karthik                 07-Sep-2016          Fixed issue with Age Rated members (Previous emp. dependents saved in next emp.)
''
'' Karthik                 26-Sep-2016          Fixed voluntary dependent dob issue.
''
'' Ramsekar.K              05-Oct-2016          Implement Request.QueryString("FormValue") - for call Enrollmwnt page from Reconciliation Action.
''                                              Added two hidden field hfCallPage, hfPartyID.
''
'' Nandhinidevi            13-oct-2016          Show the new window for long Resolver Comment. 
'' ,Karthik                 
''
'' Vignesh Babu.S.S        19-Oct-2016          To Add Ajax Loading Panel.
''
'' Balkis                  01-Nov-2016          Add Return in Mange Flex page method in validate contribution amount.
''
'' Nandhinidevi            02-Nov-2016          Column width changes.
''
'' Balkis                  03-Nov-2016          Removed validation validate_dep_pty_ssn - Backstage page Method Name (Repos validation Fn Name: validate_dep_ssn) as per Jambu advise.
''                                              Insert pty_id for pty_num column. Update for pty_num column was removed. To implement that, 
''                                              Page Method "ManageDependents" was modified by Mano.
''
'' Balkis                  04-Nov-2016          Call GetCurrentServerDate webmethod to set today date.
''                                              Load Ajax while saving.
''
'' Karthik                 09-Nov-2016          Fixed auto tab selecting if employee is changed.
''
'' Karthik                 01-Dec-2016          Implemented paging filtering and sorting in rgCustServiceCalls to fix issue when there are more than 100 records.
''
'' Malathy                 26-Dec-2016          Changed OpenWindow() for refersh the claims Query screen
''
'' Balkis, Karthik         06-Jan-2017          Changed the Warnnotes (textbox) to Warnnotes Image Icon, Exposed select employee button in search option.
''                                              
'' Balkis                  19-Jan-2017          Remove "Medicare" constraint from rcbCvgType combobox and GetOtherCoverage page method. Modified GetCustOtherCoverage page method to remove 'MEDICARE' and add
''                                              'MEDICARE_A', 'MEDICARE_B'.
''
'' Karthik                 14-Feb-2017          Fixed issue with plan participants grid (same record exposed in different pages).
''
'' Karthik                 15-Feb-2017          Customer Service 'More' option, F3 and F4 changes.
''
'' Balkis                  17-Feb-2017          Customer Service - Make selected the previous member in rcbMember combobox instead of selecting the first member while traversing through tabs.
''
'' Karthik                 27-Feb-2017          Exposed at least 2 records in coverage, location and networks grid.
''
'' Balkis                  01-Mar-2017          Change gridboundcolumn into gridtemplatecolumn for group column in rgEmployment - to allow user to copy the value.
''
'' Karthik                 03-Mar-2017          Fixed issue with claim number update, propagating to next record in Customer Service.
''
'' Karthik                 17-Mar-2017          Utilised full browser window height in customer service tab.
''
'' Karthik                 29-Mar-2017          Implemented paging in rgPlanDoc grid, Exposed accumulator link button in customer service insert window.
''
'' Balkis                  30-Mar-2017          Modified ManageFlex webmethod.
''
'' Balkis                  03-Apr-2017          Modified ManageFlex Webmethod.
''
'' Balkis                  05-Apr-2017          Added maximize option for rwRuleNote radwindow.
''
'' Shabitha S              10-Apr-2017          Added who columns in rgLocation, rgNetwork, rgDepNetworks grid.
'' , Balkis                                     Remove ACA Status from rgEmployment grid.
''
'' Balkis                  17-Apr-2017          Added Clear Button.
''
'' Karthik                 05-May-2017          Fixed issue with benefits window grid height.
''
'' Balkis                  21-Jun-2017          While add new party, clear Stuid hidden field and hide  insurance column. Hide ajax in ManageVolDepSuccess() in javascript.
''
''PRIYANKA C.S.            19-Jul-2017          Change Sort Order in GetPlanParticipantList As Per Jambu Advice.
''
''PRIYANKA C.S.            23-Jul-2017          Added Student Id and Sport Column in rgEmployemnt Grid.
''
'' Karthik                 06-Sep-2017          Fixed issue with saving dependent gender and party search double click on record panel issue.
''
'' Karthik                 14-Sep-2017          Fixed issue with all hard coded comboboxes (It passes null value even if item chosen in certain conditions).
''
'' Karthik                 03-Oct-2017          Fixed issue with updating dependents suffix (not allowing to update with null).
''
'' Karthik                 13-Nov-2017          Fixed issue with bemefit class combobox in Employment component.
''
'' Karthik                 22-Nov-2017          Fixed issue with rcbEventCode combobox in rgPlanParticipants.
''
'' Karthik                 11-Dec-2017          Restricted double enterkey press on saving flex contribution (rbFlxSave).
''
'' Karthik                 22-Dec-2017          Implemented post term claims validation.
''
'' Karthik                 22-Dec-2017          Fixed issue in if (result[1] != "") { condition in ManagePlanParticipantsSuccess function.
''
'' Karthik                 17-Jan-2018          Fixed issue with coverage, network, dependent network. (deleted the child record, if plan is changed in the combobox)
''
''PRIYANKA C.S.            19-Jan-2018          Implemented post claims report validation for Dependent plan participants.
''
'' Karthik                 05-Mar-2018          Fixed issue with special characters in rtbRepComment.
''
''PRIYANKA C.S.            23-Apr-2018          Adjust the window size for ucInsuranceInfo.
''
'' Nandhini R,              28-Jun-2018         Added a new column Salary Effective Date in rgEmployment Grid, Added Guardian Classes Button to Show classes,
'' Vijaya Vaishnavi J M                         Added ManageGuardianClass in ManageGroupInsuredSuccess
''
'' Remalin, Santhi         11-Jul-2018          Changes done in ManageGroupInsured query regarding showing alert Cobra Event Date changes. 
''
'' Remalin, Santhi         17-Jul-2018          Changed the query in ManageGroupInsured function.
''
'' Remalin                 24-Jul-2018          Changed the query in ManageGroupInsured function to check mail_count of term event.
''
'' Rajaganapathy P         11-Oct-2018          Added Beneficiaries Provision For Plan Type Code "ADD" in rgPlanParticipants Grid.
''
'' Malathy                 08-Nov-2018          Changed the pri textbox to checkbox in beneficiaries grid
''
'' Dhamu                    30-Jan-2019         Changed ORDER BY for Employment grid to replicate same as in BO 
''
'' Dhamu & Karthik          07-Feb-2019        Added ORDER BY to activeBenefits to get Current Active Plan Employment, Added new column(Payroll?) in rgEmployment
''
'' Dhamu                    08-Feb-2019        Added ORDER BY Active Benefit Group, TermDate Desc, HireDate Desc for Employment Record
''
'' Saranya R                27-Mar-2019        In rgContactInfo grid, Increase the column width for Info.
'' 
'' Sruthi V                 12-Jul-2019        Changed ucInsuranceInfo to ucInsuranceInfoClient.
''
'' Balkis                   05-Sep-2019        Commented ucInsuranceInfoClient code in the "View" context - To fix the View enrollment and customer service screen production issue.
''
'' Karthika R               10-Dec-2019        Added new column TFA Verified? for Two factor authentication.
''
'' Priyadharshini P,        21-Jan-2020        Added DX Code and Procedure code description in customer service tab,Exposed Family accumulators in AccumQuery and Added Show Filter in rgAccumSummary,
'' Suganya R,                                  Called BindrgEmployment() function in GetEnrollPartyDetailsSuccess() function - To fix the loading of group name and plan details in attachment 
'' Pavithra k,Sruthi G                         window when chosen other than employement tabs
''
'' Priyadharshini P         22-Jan-2020        rcbSuggBenCode & rcbSuggBenCodeCustServ is removed since it is not used anywhere in the page and increased the filter width for Year in rgAccumSummary.
''
'' Balkis, Santhi           17-Dec-2019        Made changes for Member ID
''
'' Abinaya B                09-Mar-2020        Calling CobraPaymentDetailsReport from ReportsWS 
''
'' Poorna K                 18-Mar-2020        Changed rtbMemberID to rtbEnrollMemberID since same id is used in ucAccumulatorQuery. Removed MemberID parameter in ManageDependents and managed in query.
''
'' Saranya A                30-Mar-2020        Changes made for COBRA retired reports generated as attachments
''
'' K. Jusmitha              06-Apr-2020        Cloud Migration - Changed Varchar as char (with size 2000 or doubled the size). 
''
'' Monica V K               17-Mar-2020        Rdf to Trdx Conversion and to change the report calling method via ReportsWS webservice for cobra_coverage.
''
'' Poorna K                 05-May-2020        Checked condition to set value for rcbGender and passed rcbGender.get_text() to save ManageEnrollPartyDetails if rcbGender.get_value() is null. 
''
'' Monica V K               06-May-2020        Rdf to Trdx Conversion and to change the report calling method via ReportsWS webservice for cobra_ccc.
''
'' Monica V K               06-May-2020        Rdf to Trdx Conversion and to change the report calling method via ReportsWS webservice for cobra_qualify.
''
''Abinaya B                 10-Jul-2020        Added two columns (calling_type and trdx_name) and to change the report calling method for COBRA Letters.

''Sathish Kumar S R         24-Nov-2020        Rdf to Trdx Conversion and to change the report calling method via ReportsWS webservice for post_term_claims. 
''
''Jagatish M                07-JUL-2022        Add pop up note for Voluntary plan when volume field is empty.
''
'' Roselin Monica J         06-Jan-2023        To add VI, VII, VIII in Suffix combobox.
''
'' Roselin Monica J         12-Jan-2023        To sort Suffix order as per the requirement.
'' 
'' Mahalakshmi C            19-Jun-2023        Added new fields for CIGNA ELIGIBILITY.
'' 
'' Mahalakshmi C            23-Aug-2023        To fix  Attachment grid loader issue.
'' 
'' Mahalakshmi C            07-Sep-2023        To Restrict numbers and special characters in preferredfirstname and preferredlastname textboxes.
''
'' Roselin Monica J         23-Oct-2023         To add Benefit Reporting Locations and Payroll Reporting Locations in Employment/ Plans tab.
''
'' Bharathi , ManojBritto 
'' Jagatish                 08-Feb-2024         To hide ParentNode CheckBox in Benefit Reporting Locations and Payroll Reporting Locations in Edit Employeement.

'' Sibiyarasu S             20-March-2024         Added new ComboBox column(Census Location) in Location Grid

'' AjayPandian S            04-Mar-2024         Changed GetBenReportingLocationSuccess, GetPayReportingLocationSuccess for DropDownTreeView Selection

'' Sibiyarasu S, Karthi H   03-May-2024         Added new Column (Benefit Annual Salary) for Employment Grid

'==========================================================================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports System.IO
Imports System.Drawing
Imports System.Collections.Generic
Imports ReportsWS

Partial Class Enroll_Enrollment
    Inherits System.Web.UI.Page
    Dim l_Connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim ErrMsg, Report_file_name As New OracleParameter
    Dim Report As New wsBackStage
    Dim strFilePath As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        strFilePath = Session("blob_dir")

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsGroups.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        TryCast(ucPartySearch.FindControl("hfShowAllParty"), HiddenField).Value = "N"
        con.ConnectionString = l_Connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        ''Added by Karthik           
        rgPlanParticipants.MasterTableView.ClearSelectedItems()

        If Not Page.IsPostBack Then
            Dim query As String
            Dim result As Boolean
            Try
                query = " SELECT DISTINCT " &
                                            " ecs_pkg.const_true " &
                                        " FROM " &
                                            " user_role_privs " &
                                        " WHERE " &
                                            " granted_role IN ('ECS_SUPER_USER','ECS_GRP_PLAN_ADMIN','ECS_PRE_DATE_PARTICIPANT') "
                con.Open()
                cmd = New OracleCommand(query, con)
                result = cmd.ExecuteScalar
                If result = True Then
                    hfUserCanPreDate.Value = "Y"
                End If
            Catch ex As Exception
                ramEnrollment.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        ''To find Default Value from ucPartydetails.ascx
        TryCast(TryCast(ucSearch.FindControl("rwSearch"), RadWindow).Controls(0).FindControl("rbtnOK"), RadButton).Visible = False
        TryCast(TryCast(ucSearch.FindControl("rwSearch"), RadWindow).Controls(0).FindControl("rbtnCancel"), RadButton).Visible = False
        TryCast(TryCast(ucSearch.FindControl("rwSearch"), RadWindow).Controls(0).FindControl("rbButtonSelect"), RadButton).Visible = True
        TryCast(TryCast(ucSearch.FindControl("rwSearch"), RadWindow).Controls(0).FindControl("rgPartyDetails"), RadGrid).MasterTableView.Columns.FindByUniqueName("SelectParty").Visible = False
        TryCast(TryCast(ucSearch.FindControl("rwSearch"), RadWindow).Controls(0).FindControl("rgPartyDetails"), RadGrid).ClientSettings.Selecting.UseClientSelectColumnOnly = False

        If Request("Context") = "View" Then
            'Party Details - Balkis
            imgAdd.Style.Add("display", "none")
            imgBtnSave.Style.Add("display", "none")
            imgBtnCancel.Style.Add("display", "none")
            'Added by Balkis on 09-Aug-2016
            rtbSSN.ReadOnly = True
            lblErrSSN.Visible = False
            rtbFstName.ReadOnly = True
            lblErrFirstName.Visible = False
            rtbMI.ReadOnly = True
            rtbLastName.ReadOnly = True
            lblErrName.Visible = False
            rcbSuffix.Enabled = False
            rcbGender.Enabled = False
            rdpDOB.DateInput.ReadOnly = True
            lblDOBMand.Visible = False
            rcbMaritalStatus.Enabled = False
            rdpDOB.DatePopupButton.Visible = False
            hfReqContext.Value = Request("Context")

            'Employment - Balkis            
            rgEmployment.MasterTableView.Columns.FindByUniqueName("EmploymentDelete").Visible = False
            rgEmployment.MasterTableView.Columns.FindByUniqueName("EditEmpColumn").Visible = False

            'Cobra - Santhi
            rgCobraEventDates.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
            lblCobraEventTitle.Visible = True
            rgCobraEventDates.MasterTableView.Columns.FindByUniqueName("EditColumn").Visible = False
            rgCobraEventDates.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            rgCobraLetters.MasterTableView.Columns.FindByUniqueName("editCobraColumn").Visible = False

            'ACA Status - Santhi
            rgAcaStatus.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
            rgAcaStatus.MasterTableView.Columns.FindByUniqueName("ACAStaEditColumn").Visible = False
            rgAcaStatus.MasterTableView.Columns.FindByUniqueName("ACAStatDeletecolumn").Visible = False

            ''Address - Vji
            rgAddress.MasterTableView.Columns.FindByUniqueName("AdrEditCmdClmn").Visible = False
            rgAddress.MasterTableView.Columns.FindByUniqueName("DeleteAddress").Visible = False

            'Alt Keys - viji
            rgAltKeys.MasterTableView.Columns.FindByUniqueName("AltKeyEditCmdClmn").Visible = False
            rgAltKeys.MasterTableView.Columns.FindByUniqueName("DeleteAltKey").Visible = False

            'Beneficiaries-Viji
            rgBeneficiaries.MasterTableView.Columns.FindByUniqueName("BefeEditCmdClmn").Visible = False
            rgBeneficiaries.MasterTableView.Columns.FindByUniqueName("DeleteBenef").Visible = False

            'Dependents  Kavikumar begin-
            rgDependents.MasterTableView.Columns.FindByUniqueName("DependentsEdit").Visible = False
            rgDependents.MasterTableView.Columns.FindByUniqueName("DepDeleteColumn").Visible = False

            rgDepPlanDetails.MasterTableView.Columns.FindByUniqueName("DeleteDepPlans").Visible = False
            rgDepPlanDetails.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None

            rgDepNetworks.MasterTableView.Columns.FindByUniqueName("DepNetDeleteColumn").Visible = False
            rgDepNetworks.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None

            TryCast(rwAltKeySave.Controls(0).FindControl("rgDepAltKeys"), RadGrid).MasterTableView.Columns.FindByUniqueName("DepAltEditCmdClmn").Visible = False
            TryCast(rwAltKeySave.Controls(0).FindControl("rgDepAltKeys"), RadGrid).MasterTableView.Columns.FindByUniqueName("DeleteDepAltKeys").Visible = False
            'Dependents  Kavikumar End

            'Portal Kavikumar
            rgportal.MasterTableView.Columns.FindByUniqueName("PortalEditColumn").Visible = False

            TryCast(rwOtherCvgSave.Controls(0).FindControl("rgDepOtherCoverage"), RadGrid).MasterTableView.Columns.FindByUniqueName("OtherCvgEditCmdClmn").Visible = False
            TryCast(rwOtherCvgSave.Controls(0).FindControl("rgDepOtherCoverage"), RadGrid).MasterTableView.Columns.FindByUniqueName("OtherCvgDeletecolumn").Visible = False


            'Siddharth -- Begin - Using this if the user has Customer Service role means, allowed to access only Customer Service Tab --'
            'Try
            '    con.ConnectionString = l_Connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            '    cmd.Connection = con

            '    cmd.CommandText = " SELECT " & _
            '                                   " COUNT(*) " & _
            '                        " FROM " & _
            '                                   " user_role_privs  u " & _
            '                       " WHERE " & _
            '                                  " username = USER " & _
            '                                  " AND granted_role in ('ECS_CUSTOMER_SERVICE') " & _
            '                                  " AND NOT EXISTS (SELECT 1 FROM user_role_privs WHERE username = u.username AND  " & _
            '                                  "  granted_role IN ('ECS_SUPER_USER', 'ECS_ENROLL_FULL', 'ECS_ENROLL_ADMN')) "

            '    con.Open()
            '    allow_CustomerService = cmd.ExecuteScalar.ToString
            'Catch ex As Exception
            '    If ex.Message IsNot Nothing Then
            '        RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            '    Else
            '        RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            '    End If
            'Finally
            '    cmd.Dispose()
            '    con.Close()
            'End Try

            'Commented by siddharth.R - (07-06-2016) instead of this above query, we used this 'hfEnrollWindowTitle' Hidden Field.


            If Not Page.IsPostBack Then
                ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "GetTitle();", True)
            End If


            If Request("Context") = "View" And hfEnrollWindowTitle.Value = "Customer Service" Then
                rgCustServiceCalls.MasterTableView.Columns.FindByUniqueName("CustEditColumn").Visible = True
                rgCustServiceCalls.MasterTableView.Columns.FindByUniqueName("CustDeletecolumn").Visible = True
                rgBenefit.MasterTableView.Columns.FindByUniqueName("BenefitEditColumn").Visible = True
                rgBenefit.MasterTableView.Columns.FindByUniqueName("BenefitDeletecolumn").Visible = True
                TryCast(TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow).Controls(0).FindControl("hfShowAccumulator"), HiddenField).Value = "SHOW_CUST"
            ElseIf Request("Context") = "View" And hfEnrollWindowTitle.Value = "View Enrollment" Then
                rgCustServiceCalls.MasterTableView.Columns.FindByUniqueName("CustEditColumn").Visible = False
                rgCustServiceCalls.MasterTableView.Columns.FindByUniqueName("CustDeletecolumn").Visible = False
                rgBenefit.MasterTableView.Columns.FindByUniqueName("BenefitEditColumn").Visible = False
                rgBenefit.MasterTableView.Columns.FindByUniqueName("BenefitDeletecolumn").Visible = False
            End If
            '----------- Siddharth - End Customer Service role ------------'

            ' Balkis -  Student Insurance - Begin
            'TryCast(ucInsuranceInfoClient.FindControl("rgInsurance"), RadGrid).MasterTableView.Columns.FindByUniqueName("DeleteColumn").Visible = False
            'Dim rdfUpdatePayer As RadDataForm = TryCast(ucInsuranceInfoClient.FindControl("rdfUpdatePayer"), RadDataForm)
            'AddHandler rdfUpdatePayer.ItemCreated, AddressOf rdfUpdatePayer_ItemCreated
            ' Balkis -  Student Insurance - End

            'Added by Karthik
            rgPlanParticipants.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            rgPlanParticipants.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            rgLocations.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            rgLocations.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            rgNetwork.MasterTableView.Columns.FindByUniqueName("NetworkDeletecolumn").Visible = False
            rgNetwork.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            rgCoverages.MasterTableView.Columns.FindByUniqueName("CoverageDeletecolumn").Visible = False
            rgCoverages.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            rgVoluntary.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            rgVoluntary.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None

            ''malathy
            rgOtherCoverage.MasterTableView.Columns.FindByUniqueName("OtherCvgEditCmdClmn").Visible = False
            rgOtherCoverage.MasterTableView.Columns.FindByUniqueName("OtherCvgDeletecolumn").Visible = False

            rgContactInfo.MasterTableView.Columns.FindByUniqueName("ContactInfoEditCmdClmn").Visible = False
            rgContactInfo.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False

            rgFlex.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
            rgFlex.MasterTableView.Columns.FindByUniqueName("FlxConEditCmdClmn").Visible = False
            rgFlex.MasterTableView.Columns.FindByUniqueName("DeleteCommandcolumn").Visible = False

            rgparticipant.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
            rgparticipant.MasterTableView.Columns.FindByUniqueName("ParticipantEditColumn").Visible = False
            rgparticipant.MasterTableView.Columns.FindByUniqueName("DeleteCommandcolumn").Visible = False
        Else
            lblCobraEventTitle.Visible = False
        End If

        sdsRelat.ConnectionString = l_Connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPronoun.ConnectionString = l_Connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsGenderIdentities.ConnectionString = l_Connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        'sdsBenefitReportingLocation.ConnectionString = l_Connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        TryCast(ucPartySearch.FindControl("rwPartySearch").Controls(0).FindControl("rtbStudentID"), RadTextBox).Enabled = True

        '' To Show the Year in Customer Service Tab
        rcbYear.Text = ""
        If rcbYear.Items.Count = 0 Then
            For Year As Integer = DateAndTime.Now().Year To 2002 Step -1
                rcbYear.Items.Add(New RadComboBoxItem(Year.ToString(), Year.ToString()))
            Next
        End If

        If TryCast(ucInsuranceInfoClient.FindControl("hfStudentid"), HiddenField).Value = "" Then
            rwInsurance.VisibleOnPageLoad = False
        End If

        TryCast(rwDependentsSave.Controls(0).FindControl("rdpDepDOB"), RadDatePicker).MaxDate = Date.Now
        rdpDOB.MaxDate = Date.Now

        'Added By Ramsekar.K - 10-06-2016 - Call Enrollment page from Reconciliation Action
        If Request.QueryString("FormValue") IsNot Nothing Then
            Dim EditValue As String() = Request.QueryString("FormValue").Split("|")
            hfCallPage.Value = EditValue(0)
            hfPartyID.Value = EditValue(1)
        End If

        TryCast(TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow).Controls(0).FindControl("rbAttachSave"), RadButton).OnClientClicked = "rbAttachSave_OnClientClicked"
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")

    End Sub

    ' Balkis -  Insurance changes - begin
    Protected Sub rdfUpdatePayer_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs)
        If Request("Context") = "View" Then
            If TypeOf e.Item Is RadDataFormEditableItem Then
                Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)

                TryCast(edititem.FindControl("rtbUpdate"), ImageButton).Visible = False
                TryCast(edititem.FindControl("rtbDelete"), ImageButton).Visible = False
            End If
        End If
    End Sub

    Public Sub CloseAction(ByVal result As String)
        If result = "CLOSE" Then
            rwInsurance.Visible = False
            rwInsurance.VisibleOnPageLoad = False
            hfGrpInsIdToSelIns.Value = ""
        End If
    End Sub
    '' Added by Balkis - Party Details - Begin

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetEnrollPartyDetails(ByVal ptyID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()

            query = " SELECT " &
                                 " p.pty_id " &
                                 " , p.fid_ssn " &
                                 " , p.first_name " &
                                 " , p.middle_initial " &
                                 " , p.name " &
                                 " , p.suffix " &
                                 " , p.gender " &
                                 " , p.birth_date " &
                                 " , p.marital_status " &
                                 " , p.member_id " &
                                 " , p.pref_first_name " &
                                 " , p.pref_last_name " &
                                 " , DECODE( pr.code , NULL, NULL, pr.code || ' - ' || pr.description )  prn_desc " &
                                 " , DECODE( gi.code, NULL, NULL, gi.code || ' - ' || gi.description )  gdr_desc " &
                    " FROM " &
                                " parties p " &
                                " LEFT JOIN pronouns pr ON (p.prn_id = pr.prn_id AND pr.code IS NOT NULL )" &
                                " LEFT JOIN gender_identities   gi ON (p.gdr_idy_id = gi.gdr_idy_id AND gi.code IS NOT NULL )" &
                    " WHERE " &
                                " p.pty_id = " & ptyID


            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("pty_id").ToString + "|" + dr("fid_ssn").ToString + "|" + dr("first_name").ToString + "|" + dr("middle_initial").ToString + "|" + dr("name").ToString + "|" + dr("suffix").ToString + "|" + dr("gender").ToString + "|" + dr("birth_date").ToString + "|" + dr("marital_status").ToString + "|" + dr("member_id").ToString + "|" + dr("pref_first_name").ToString + "|" + dr("pref_last_name").ToString + "|" + dr("prn_desc").ToString + "|" + dr("gdr_desc").ToString
                dr.Close()
            End If
            dr.Dispose()

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageEnrollPartyDetails(ByVal mode As String, ByVal fidSSN As String, ByVal fName As String, ByVal MI As String, ByVal lName As String, ByVal suffix As String, ByVal gender As String, ByVal birthDate As String, ByVal maritalStatus As String, ByVal ptyID As String, ByVal PreLastName As String, ByVal PreFirstName As String, ByVal rcbPronoun As String, ByVal rcbPreGender As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim ErrMsg, partyID, memberID As OracleParameter


        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()
            cmd = New OracleCommand("pty_pkg.manage_parties", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_FID_SSN", OracleType.VarChar, 12).Value = fidSSN
            cmd.Parameters.Add("P_FIRST_NAME", OracleType.VarChar, 40).Value = fName
            cmd.Parameters.Add("P_MIDDLE_INITIAL", OracleType.VarChar, 10).Value = MI
            cmd.Parameters.Add("P_NAME", OracleType.VarChar, 40).Value = lName
            cmd.Parameters.Add("P_SUFFIX", OracleType.VarChar, 4).Value = suffix
            cmd.Parameters.Add("P_GENDER", OracleType.VarChar, 1).Value = gender
            cmd.Parameters.Add("P_BIRTH_DATE", OracleType.DateTime).Value = birthDate
            cmd.Parameters.Add("P_MARITAL_STATUS", OracleType.VarChar, 12).Value = maritalStatus
            cmd.Parameters.Add("P_PREF_LAST_NAME", OracleType.VarChar, 30).Value = PreLastName
            cmd.Parameters.Add("P_PREF_FIRST_NAME", OracleType.VarChar, 15).Value = PreFirstName
            If rcbPronoun = "Select" Then
                cmd.Parameters.Add("P_PRONOUN", OracleType.VarChar, 64).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_PRONOUN", OracleType.VarChar, 64).Value = rcbPronoun
            End If
            If rcbPreGender = "Select" Then
                cmd.Parameters.Add("P_GENDER_IDY", OracleType.VarChar, 64).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_GENDER_IDY", OracleType.VarChar, 64).Value = rcbPreGender
            End If
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode



            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            partyID = New OracleParameter("P_PTY_ID", OracleType.Number, 10)
            partyID.Direction = Data.ParameterDirection.InputOutput
            If ptyID = "" Then
                partyID.Value = DBNull.Value
            Else
                partyID.Value = ptyID
            End If
            cmd.Parameters.Add(partyID)

            memberID = New OracleParameter("P_MEMBER_ID", OracleType.Char, 24)
            memberID.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(memberID)

            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            memberID.Value = memberID.Value.ToString().Trim()

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                result = result + "|" + partyID.Value.ToString + "|" + memberID.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    '' Added by Balkis - Party Details - End    

    ' Added by Balkis - Group Insured - Begin

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroupInsured(ByVal ptyID As String) As System.Collections.Generic.IList(Of GroupInsured)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim GroupInsured As New GroupInsured
        Dim query As String = String.Empty
        Dim sortExpression As String
        Dim GroupInsuredList As New System.Collections.Generic.List(Of GroupInsured)

        If HttpContext.Current.Session("username") Is Nothing Then
            GroupInsured = New GroupInsured
            GroupInsured.ErrMsg = "Session Expired"
            GroupInsuredList.Add(GroupInsured)
            Return GroupInsuredList
        End If
        '' Dhamu changed ORDER BY to replicate same as in BO on 30-Jan-2019
        '' Dhamu added ORDER BY to activeBenefits to get Current Active Plan Employment on 06-Feb-2019
        '' sortExpression = " ORDER BY active_employment DESC, hireDate DESC, termDate DESC, grp_ins_id DESC "
        sortExpression = " ORDER BY activeEmployment DESC, activeBenefits DESC, termDate DESC, hireDate DESC, grpName "

        Try
            con.Open()

            query = "SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                                        " SELECT " &
                                                                                    " gi.grp_ins_id " &
                                                                                    " , grp.grp_id " &
                                                                                    " , gi.annual_salary " &
                                                                                    " , TO_CHAR(gi.hire_date,'MM-DD-YYYY')  hire_date" &
                                                                                    " , gi.hire_date                        hireDate" &
                                                                                    " , TO_CHAR(gi.termination_date,'MM-DD-YYYY')  termination_date" &
                                                                                    " , gi.termination_date                 termDate" &
                                                                                    " , gi.cobra_flag " &
                                                                                    " , gi.portal_view_flag " &
                                                                                    " , ete.enr_trm_evt_id " &
                                                                                    " , ete.event_code          TermEventCode " &
                                                                                    " , ete.description         TermEventDesc " &
                                                                                    " , gi.cls_des_id " &
                                                                                    " , cd.cls_code             ClassDesig " &
                                                                                    " , bc.ben_cls_id " &
                                                                                    " , bc.ben_class_code       BenClassCode " &
                                                                                    " , bc.description          BenClassDesc " &
                                                                                    " , grp.grp_num             GroupNum " &
                                                                                    " , grp.name                GroupName " &
                                                                                    " , gi.cobra_subsidy_flag   cobSubFlag " &
                                                                                    " , TO_CHAR(gi.subsidy_effective_date,'MM-DD-YYYY')   subEffDate " &
                                                                                    " , TO_CHAR(gi.subsidy_termination_date,'MM-DD-YYYY') subTermDate " &
                                                                                    " , DECODE(grp.cobra_admin, 'T', 'TRUE', 'FALSE')    grp_has_tpa_cobra " &
                                                                                    " , s.student_id " &
                                                                                    " , sp.description " &
                                                                                    " , TO_CHAR(gi.salary_effective_date, 'MM-DD-YYYY')  salEffDate " &
                                                                                    " , (CASE WHEN TRUNC(SYSDATE) BETWEEN gi.hire_date And NVL(gi.termination_date, ecs_pkg.infinite_date) THEN 'Y' " &
                                                                                            " Else 'N' END) activeEmployment " &
                                                                                    " , (SELECT count(*) FROM plan_participants pp JOIN plans p ON (p.pln_id = pp.pln_id) WHERE pp.grp_ins_id = gi.grp_ins_id AND TRUNC(SYSDATE) BETWEEN pp.effective_date And NVL(pp.termination_date, p.termination_date)) activeBenefits" &
                                                                                    " , grp.name grpName" &
                                                                                    " , DECODE((SELECT COUNT(*) FROM emp_payroll_info epi WHERE epi.grp_ins_id = gi.grp_ins_id), 0, 'N', 'Y')   PayrollExists " &
                                                                                    " , repben.description                ben_description " &
                                                                                    " , reppay.description                pay_description " &
                                                                                    " , repben.rep_loc_id                 ben_rep_loc_id " &
                                                                                    " , reppay.rep_loc_id                 pay_rep_loc_id " &
                                                                                    " , gi.benefit_annual_salary                            " &
                                                                       " FROM " &
                                                                                    " group_insured gi " &
                                                                                    " JOIN groups                       grp     ON ( grp.grp_id = gi.grp_id) " &
                                                                                    " LEFT JOIN reporting_locations     repben ON ( gi.ben_rep_loc_id = repben.rep_loc_id) " &
                                                                                    " LEFT JOIN reporting_locations     reppay ON ( gi.pay_rep_loc_id = reppay.rep_loc_id) " &
                                                                                    " LEFT JOIN enroll_term_events      ete     ON ( ete.enr_trm_evt_id = gi.enr_trm_evt_id ) " &
                                                                                    " LEFT JOIN class_designations      cd      ON ( cd.cls_des_id = gi.cls_des_id ) " &
                                                                                    " LEFT JOIN benefit_classes         bc      ON ( bc.ben_cls_id = gi.ben_cls_id ) " &
                                                                                    " LEFT JOIN students                s       ON (gi.pty_id = s.pty_id )" &
                                                                                    " LEFT JOIN student_sports          sp      ON (s.sport_id = sp.sport_id) " &
                                                                       " WHERE " &
                                                                                    " gi.pty_id = " & ptyID &
                                                                        " ) q  WHERE  1 = 1 " &
                                                    " ) "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                GroupInsured = New GroupInsured
                GroupInsured.grp_ins_id = dr("grp_ins_id").ToString
                GroupInsured.grp_id = dr("grp_id").ToString
                GroupInsured.annual_salary = String.Format("{0:n}", dr("annual_salary"))
                GroupInsured.benefit_annual_salary = String.Format("{0:n}", dr("benefit_annual_salary"))
                GroupInsured.hire_date = dr("hire_date").ToString
                GroupInsured.termination_date = dr("termination_date").ToString
                GroupInsured.cobra_flag = dr("cobra_flag").ToString
                GroupInsured.portal_view_flag = dr("portal_view_flag").ToString

                If dr("enr_trm_evt_id").ToString <> "" Then
                    GroupInsured.enr_trm_evt_id = dr("enr_trm_evt_id").ToString
                Else
                    GroupInsured.enr_trm_evt_id = Nothing
                End If

                GroupInsured.TermEventcode = dr("TermEventCode").ToString
                GroupInsured.TermEventDesc = dr("TermEventDesc").ToString

                If dr("cls_des_id").ToString <> "" Then
                    GroupInsured.cls_des_id = dr("cls_des_id").ToString
                Else
                    GroupInsured.cls_des_id = Nothing
                End If

                GroupInsured.ClassDesig = dr("ClassDesig").ToString

                If dr("ben_cls_id").ToString <> "" Then
                    GroupInsured.ben_cls_id = dr("ben_cls_id").ToString
                Else
                    GroupInsured.ben_cls_id = Nothing
                End If

                GroupInsured.BenClassCode = dr("BenClassCode").ToString
                GroupInsured.BenClassDesc = dr("BenClassDesc").ToString
                GroupInsured.BenRepLoc = dr("ben_description").ToString
                GroupInsured.PayRepLoc = dr("pay_description").ToString
                GroupInsured.BenRepLocID = dr("ben_rep_loc_id").ToString
                GroupInsured.PayRepLocID = dr("pay_rep_loc_id").ToString
                GroupInsured.GroupNum = dr("GroupNum").ToString
                GroupInsured.GroupName = dr("GroupName").ToString
                GroupInsured.cobSubFlag = dr("cobSubFlag").ToString
                GroupInsured.subEffDate = dr("subEffDate").ToString
                GroupInsured.subTermDate = dr("subTermDate").ToString
                GroupInsured.grp_has_tpa_cobra = dr("grp_has_tpa_cobra").ToString
                GroupInsured.student_id = dr("student_id").ToString
                GroupInsured.description = dr("description").ToString
                GroupInsured.RowCount = dr("rows_count").ToString
                GroupInsured.salEffDate = dr("salEffDate").ToString
                GroupInsured.payroll_exists = dr("PayrollExists").ToString
                GroupInsured.ErrMsg = "SUCCESS"
                GroupInsuredList.Add(GroupInsured)
            Next
        Catch ex As Exception
            GroupInsured = New GroupInsured
            GroupInsured.ErrMsg = ex.Message.Replace("""", "'")
            GroupInsuredList.Add(GroupInsured)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GroupInsuredList
    End Function

    Public Class GroupInsured
        Private _grp_ins_id As String
        Private _grp_id As String
        Private _annual_salary As String
        Private _Benefit_annual_salary As String
        Private _hire_date As String
        Private _termination_date As String
        Private _cobra_flag As String
        Private _portal_view_flag As String
        Private _enr_trm_evt_id As String
        Private _TermEventcode As String
        Private _TermEventDesc As String
        Private _cls_des_id As String
        Private _ClassDesig As String
        Private _ben_cls_id As String
        Private _BenClassCode As String
        Private _BenClassDesc As String
        Private _BenRepLoc As String
        Private _PayRepLoc As String
        Private _BenRepLocID As String
        Private _PayRepLocID As String
        Private _GroupNum As String
        Private _GroupName As String
        Private _cobSubFlag As String
        Private _subEffDate As String
        Private _subTermDate As String
        Private _RowCount As String
        Private _grp_has_tpa_cobra As String
        Private _ErrMsg As String
        Private _mandate_term_date_flag As String
        Private _student_id As String
        Private _description As String
        Private _salEffDate As String
        Private _payrollExists As String

        Public Property grp_ins_id As String
            Get
                Return _grp_ins_id
            End Get
            Set(ByVal value As String)
                If Me._grp_ins_id <> value Then
                    Me._grp_ins_id = value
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

        Public Property annual_salary As String
            Get
                Return _annual_salary
            End Get
            Set(ByVal value As String)
                If Me._annual_salary <> value Then
                    Me._annual_salary = value
                End If
            End Set
        End Property

        Public Property benefit_annual_salary As String
            Get
                Return _Benefit_annual_salary
            End Get
            Set(ByVal value As String)
                If Me._Benefit_annual_salary <> value Then
                    Me._Benefit_annual_salary = value
                End If
            End Set
        End Property

        Public Property hire_date As String
            Get
                Return _hire_date
            End Get
            Set(ByVal value As String)
                If Me._hire_date <> value Then
                    Me._hire_date = value
                End If
            End Set
        End Property

        Public Property termination_date As String
            Get
                Return _termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property

        Public Property cobra_flag As String
            Get
                Return _cobra_flag
            End Get
            Set(ByVal value As String)
                If Me._cobra_flag <> value Then
                    Me._cobra_flag = value
                End If
            End Set
        End Property

        Public Property portal_view_flag As String
            Get
                Return _portal_view_flag
            End Get
            Set(ByVal value As String)
                If Me._portal_view_flag <> value Then
                    Me._portal_view_flag = value
                End If
            End Set
        End Property

        Public Property enr_trm_evt_id As String
            Get
                Return _enr_trm_evt_id
            End Get
            Set(ByVal value As String)
                If Me._enr_trm_evt_id <> value Then
                    Me._enr_trm_evt_id = value
                End If
            End Set
        End Property

        Public Property TermEventcode As String
            Get
                Return _TermEventcode
            End Get
            Set(ByVal value As String)
                If Me._TermEventcode <> value Then
                    Me._TermEventcode = value
                End If
            End Set
        End Property

        Public Property TermEventDesc As String
            Get
                Return _TermEventDesc
            End Get
            Set(ByVal value As String)
                If Me._TermEventDesc <> value Then
                    Me._TermEventDesc = value
                End If
            End Set
        End Property

        Public Property cls_des_id As String
            Get
                Return _cls_des_id
            End Get
            Set(ByVal value As String)
                If Me._cls_des_id <> value Then
                    Me._cls_des_id = value
                End If
            End Set
        End Property

        Public Property ClassDesig As String
            Get
                Return _ClassDesig
            End Get
            Set(ByVal value As String)
                If Me._ClassDesig <> value Then
                    Me._ClassDesig = value
                End If
            End Set
        End Property

        Public Property ben_cls_id As String
            Get
                Return _ben_cls_id
            End Get
            Set(ByVal value As String)
                If Me._ben_cls_id <> value Then
                    Me._ben_cls_id = value
                End If
            End Set
        End Property

        Public Property BenClassCode As String
            Get
                Return _BenClassCode
            End Get
            Set(ByVal value As String)
                If Me._BenClassCode <> value Then
                    Me._BenClassCode = value
                End If
            End Set
        End Property

        Public Property BenClassDesc As String
            Get
                Return _BenClassDesc
            End Get
            Set(ByVal value As String)
                If Me._BenClassDesc <> value Then
                    Me._BenClassDesc = value
                End If
            End Set
        End Property
        Public Property BenRepLoc As String
            Get
                Return _BenRepLoc
            End Get
            Set(ByVal value As String)
                If Me._BenRepLoc <> value Then
                    Me._BenRepLoc = value
                End If
            End Set
        End Property
        Public Property PayRepLoc As String
            Get
                Return _PayRepLoc
            End Get
            Set(ByVal value As String)
                If Me._PayRepLoc <> value Then
                    Me._PayRepLoc = value
                End If
            End Set
        End Property
        Public Property BenRepLocID As String
            Get
                Return _BenRepLocID
            End Get
            Set(ByVal value As String)
                If Me._BenRepLocID <> value Then
                    Me._BenRepLocID = value
                End If
            End Set
        End Property
        Public Property PayRepLocID As String
            Get
                Return _PayRepLocID
            End Get
            Set(ByVal value As String)
                If Me._PayRepLocID <> value Then
                    Me._PayRepLocID = value
                End If
            End Set
        End Property

        Public Property GroupNum As String
            Get
                Return _GroupNum
            End Get
            Set(ByVal value As String)
                If Me._GroupNum <> value Then
                    Me._GroupNum = value
                End If
            End Set
        End Property

        Public Property GroupName As String
            Get
                Return _GroupName
            End Get
            Set(ByVal value As String)
                If Me._GroupName <> value Then
                    Me._GroupName = value
                End If
            End Set
        End Property

        Public Property cobSubFlag As String
            Get
                Return _cobSubFlag
            End Get
            Set(ByVal value As String)
                If Me._cobSubFlag <> value Then
                    Me._cobSubFlag = value
                End If
            End Set
        End Property

        Public Property subEffDate As String
            Get
                Return _subEffDate
            End Get
            Set(ByVal value As String)
                If Me._subEffDate <> value Then
                    Me._subEffDate = value
                End If
            End Set
        End Property

        Public Property subTermDate As String
            Get
                Return _subTermDate
            End Get
            Set(ByVal value As String)
                If Me._subTermDate <> value Then
                    Me._subTermDate = value
                End If
            End Set
        End Property

        Public Property RowCount() As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property grp_has_tpa_cobra() As String
            Get
                Return Me._grp_has_tpa_cobra
            End Get
            Set(ByVal value As String)
                If Me._grp_has_tpa_cobra <> value Then
                    Me._grp_has_tpa_cobra = value
                End If
            End Set
        End Property

        Public Property mandate_term_date_flag() As String
            Get
                Return Me._mandate_term_date_flag
            End Get
            Set(ByVal value As String)
                If Me._mandate_term_date_flag <> value Then
                    Me._mandate_term_date_flag = value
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
        Public Property student_id As String
            Get
                Return _student_id
            End Get
            Set(ByVal value As String)
                If Me._student_id <> value Then
                    Me._student_id = value
                End If
            End Set
        End Property
        Public Property description As String
            Get
                Return _description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property
        Public Property salEffDate As String
            Get
                Return _salEffDate
            End Get
            Set(ByVal value As String)
                If Me._salEffDate <> value Then
                    Me._salEffDate = value
                End If
            End Set
        End Property

        Public Property payroll_exists As String
            Get
                Return _payrollExists
            End Get
            Set(ByVal value As String)
                If Me._payrollExists <> value Then
                    Me._payrollExists = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageGroupInsured(ByVal mode As String, ByVal termDate As String, ByVal hireDate As String, ByVal enrTrmEvtID As String, ByVal grpID As String, ByVal annualSal As String, ByVal cobraFlag As String, ByVal clsDesID As String, ByVal portalViewFlag As String, ByVal benClsID As String, ByVal ptyID As String, ByVal groupInsuredID As String, ByVal benRepLocId As String, ByVal payRepLocId As String, ByVal salEffDate As String, ByVal benAnnualSal As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, GrpInsId As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()
            If mode = "INSERT" Or mode = "UPDATE" Then
                query = " DECLARE " &
                                 " l_term_date_new		    DATE ; " &
                                 " l_term_date_old		    DATE ; " &
                                 " l_cbr_event_date	        DATE ; " &
                                 " l_mandate_term_date_flag	VARCHAR2(1) ; " &
                                 " l_count             		NUMBER ; " &
                                 " l_grp_ins_id        		NUMBER := NULL ; " &
                                 " l_pln_count         		NUMBER := 0 ; " &
                                 " l_pln_prt_count     		NUMBER := 0 ; " &
                                 " l_err_point		        NUMBER := 0 ; " &
                                 " l_enr_trm_event_code	    VARCHAR2(10) ; " &
                                 " l_grp_has_tpa_cobra      VARCHAR2 (5) := 'FALSE' ; " &
                                 " l_mail_count             NUMBER := 0 ; " &
                        " BEGIN " &
                            " /* -- Get term date new and old values */ " &
                            " /* -- Validate Cobra Flag */ " &
                            " l_grp_has_tpa_cobra := cobra_pkg.grp_has_tpa_cobra(:P_GRP_ID) ; " &
                            " l_term_date_new := :P_TERMINATION_DATE ; " &
                            " IF :P_MODE = 'UPDATE' THEN " &
                                " BEGIN " &
                                    " SELECT termination_date INTO l_term_date_old FROM group_insured WHERE grp_ins_id = :P_GRP_INS_ID ; " &
                                " EXCEPTION " &
                                    " WHEN NO_DATA_FOUND THEN " &
                                        " l_term_date_old := NULL ; " &
                                " END ; " &
                            " ELSE " &
                                " l_term_date_old := NULL ; " &
                            " END IF ; " &
                            " l_err_point := 1 ; " &
                            " IF :P_COBRA_FLAG = 'Y' AND :P_TERMINATION_DATE IS NULL THEN " &
                                " /* -- COBRA termination should be entered */ " &
                                " :P_MESSAGE := 'Please enter COBRA termination date of the employee' ; " &
                                " RETURN ; " &
                            " ELSIF :P_COBRA_FLAG = 'Y' AND :P_TERMINATION_DATE IS NOT NULL " &
                            " AND  :P_TERMINATION_DATE > ADD_MONTHS(:P_HIRE_DATE, 36) -1 THEN " &
                                " /* -- length of cobra employment should not exceed 36 months */ " &
                                " :P_MESSAGE := 'COBRA period can not exceed 36 months' ; " &
                                " RETURN ; " &
                            " ELSIF :P_COBRA_FLAG  = 'N' AND :P_COB_SUB_FLAG = 'Y' THEN " &
                                " /* -- subsidy is allowed only for Cobra participants */ " &
                                " :P_MESSAGE := 'Subsidy is allowed only for COBRA participants' ; " &
                                " RETURN ; " &
                            " ELSIF :P_COB_SUB_FLAG = 'Y' AND  " &
                                " (:P_SUBEFFDATE IS NULL OR :P_SUBTERMDATE IS NULL) THEN " &
                                " /*-- subsidy effective and and term date must be entered */ " &
                                " :P_MESSAGE := 'Subsidy effective date and term date should be entered' ; " &
                                " RETURN ; " &
                            " ELSIF :P_COB_SUB_FLAG = 'N' AND " &
                            " (:P_SUBEFFDATE IS NOT NULL OR :P_SUBTERMDATE IS NOT NULL) THEN " &
                                " /* -- subsidy effective and and term date can not be entered */ " &
                                " :P_MESSAGE := 'Only for subsidy, effective date and term date need to be entered' ; " &
                                " RETURN ; " &
                            " ELSIF :P_ENR_TRM_EVT_ID IS NOT NULL AND l_grp_has_tpa_cobra = ecs_pkg.const_true THEN " &
                                " SELECT mandate_term_date_flag INTO l_mandate_term_date_flag FROM enroll_term_events WHERE enr_trm_evt_id = :P_ENR_TRM_EVT_ID ; " &
                                " IF l_mandate_term_date_flag = 'Y' AND :P_TERMINATION_DATE IS NULL THEN " &
                                    " :P_MESSAGE := 'Please enter the term date for the event.' ; " &
                                    " RETURN ; " &
                                " /* ELSIF l_mandate_term_date_flag = 'N' AND :P_TERMINATION_DATE IS NOT NULL THEN " &
                                    " :P_MESSAGE := 'This event does not need a term date.' ; " &
                                    " RETURN ; 'This validation done in rbEmpSave_OnClientClicked on 26-May-2016' */" &
                                " END IF ; " &
                            " ELSE " &
                                " IF l_grp_has_tpa_cobra = ecs_pkg.const_true AND :P_MODE = 'UPDATE' THEN " &
                                    " IF l_term_date_new IS NOT NULL AND l_term_date_new <> NVL(l_term_date_old, ecs_pkg.infinite_date) THEN " &
                                        " /* -- The Term Event must be present */ " &
                                        " IF :P_ENR_TRM_EVT_ID IS NULL THEN " &
                                            " :P_MESSAGE := 'When changing termination date, you must choose an event.  Please ensure that you choose the right event.' ; " &
                                            " RETURN ; " &
                                        " END IF ; " &
                                    " END IF ; " &
                                " ELSE " &
                                    " /* -- Event should not be entered for */ " &
                                    " IF :P_ENR_TRM_EVT_ID IS NOT NULL THEN " &
                                        " :P_MESSAGE := 'The event needs to be entered only for TPA COBRA elected Groups' ; " &
                                        " RETURN ; " &
                                    " END IF ; " &
                                " END IF ; " &
                            " END IF ; " &
                            " l_err_point := 2 ; " &
                            " /* --Insert */ " &
                            " IF :P_MODE = 'INSERT' THEN " &
                                " INSERT INTO " &
                                    " group_insured ( " &
                                        " grp_id " &
                                        " , pty_id " &
                                        " , hire_date " &
                                        " , termination_date " &
                                        " , annual_salary " &
                                        " , cobra_flag " &
                                        " , enr_trm_evt_id " &
                                        " , cls_des_id " &
                                        " , portal_view_flag " &
                                        " , cobra_subsidy_flag  " &
                                        " , subsidy_effective_date " &
                                        " , subsidy_termination_date " &
                                        " , ben_cls_id " &
                                        " , rep_loc_id " &
                                        " , ben_rep_loc_id " &
                                        " , pay_rep_loc_id " &
                                        " , salary_effective_date " &
                                        " , benefit_annual_salary " &
                                        " ) " &
                                    " VALUES ( " &
                                        " :P_GRP_ID " &
                                        " , :P_PTY_ID " &
                                        " , :P_HIRE_DATE " &
                                        " , :P_TERMINATION_DATE " &
                                        " , NVL (:P_ANNUAL_SALARY, 0) " &
                                        " , :P_COBRA_FLAG " &
                                        " , :P_ENR_TRM_EVT_ID " &
                                        " , :P_CLS_DES_ID " &
                                        " , :P_PORTAL_VIEW_FLAG " &
                                        " , :P_COB_SUB_FLAG " &
                                        " , :P_SUBEFFDATE " &
                                        " , :P_SUBTERMDATE " &
                                        " , :P_BEN_CLS_ID " &
                                        " , :P_REP_LOC_ID " &
                                        " , :P_BEN_REP_LOC_ID " &
                                        " , :P_PAY_REP_LOC_ID " &
                                        " , :P_SALARY_EFFECTIVE_DATE " &
                                        " , :P_BENEFIT_ANNUAL_SALARY " &
                                        " ) " &
                                    " RETURNING " &
                                        " grp_ins_id " &
                                    " INTO " &
                                        " l_grp_ins_id ; " &
                                    " :P_GRP_INS_ID := l_grp_ins_id ; " &
                                " l_err_point := 3 ; " &
                                " /*-- POST-INSERT validation */ " &
                                " IF l_grp_has_tpa_cobra = ecs_pkg.const_true THEN " &
                                    " /* -- See if there was a initial report for this person */ " &
                                    " SELECT " &
                                        " COUNT(*) " &
                                   " INTO " &
                                        " l_count " &
                                   " FROM " &
                                        " cobra_outbound_letters cl " &
                                        " , cobra_letter_types clt " &
                                   " WHERE " &
                                        " grp_ins_id = l_grp_ins_id " &
                                        " AND cl.cbr_let_id = clt.cbr_let_id " &
                                        " AND clt.cbr_let_code = 'COBRA_INIT' ; " &
                                    " l_err_point := 4 ; " &
                                    " IF l_count = 0 OR :P_COBRA_FLAG = 'Y' THEN " &
                                        " SELECT " &
                                            " COUNT(*) " &
                                        " INTO " &
                                            " l_pln_count " &
                                        " FROM " &
                                            " group_insured gi " &
                                            " , groups g " &
                                            " , plans p " &
                                            " , cobra_allowed_plan_types capt " &
                                        " WHERE " &
                                            " gi.grp_ins_id = l_grp_ins_id " &
                                            " AND gi.grp_id = g.grp_id " &
                                            " AND g.grp_id = p.grp_id " &
                                            " AND p.pln_typ_id = capt.pln_typ_id " &
                                            " AND  " &
                                                " ( " &
                                                    " TRUNC(sysdate) BETWEEN p.effective_date AND p.termination_date " &
                                                    " OR " &
                                                    " effective_date > TRUNC(sysdate) " &
                                                " ) ; " &
                                        " l_err_point := 5 ; " &
                                        " IF l_pln_count > 0 OR :P_COBRA_FLAG = 'Y' THEN " &
                                            " l_err_point := 6 ; " &
                                            " cobra_pkg.cbr_ins_event " &
                                            " ( " &
                                                " p_grp_ins_id => l_grp_ins_id " &
                                                " , p_pln_prt_id 	=> NULL " &
                                                " , p_cobra_flag 	=> :P_COBRA_FLAG " &
                                                " , p_event_date 	=> :P_HIRE_DATE " &
                                            " ) ; " &
                                        " END IF ; " &
                                    " END IF ; " &
                                " END IF ; " &
                            " ELSIF :P_MODE = 'UPDATE' THEN " &
                                " l_err_point := 7 ; " &
                                "/* --Update */ " &
                                " UPDATE " &
                                    " group_insured " &
                                " SET  " &
                                    " annual_salary	=:P_ANNUAL_SALARY " &
                                    " , hire_date	=:P_HIRE_DATE " &
                                    " , termination_date	=:P_TERMINATION_DATE " &
                                    " , enr_trm_evt_id	=:P_ENR_TRM_EVT_ID " &
                                    " , portal_view_flag	=:P_PORTAL_VIEW_FLAG " &
                                    " , ben_cls_id	=:P_BEN_CLS_ID " &
                                    " , cls_des_id	=:P_CLS_DES_ID " &
                                    " , rep_loc_id = :P_REP_LOC_ID " &
                                    " , ben_rep_loc_id = :P_BEN_REP_LOC_ID " &
                                    " , pay_rep_loc_id = :P_PAY_REP_LOC_ID " &
                                    " , salary_effective_date =:P_SALARY_EFFECTIVE_DATE " &
                                    " , benefit_annual_salary = :P_BENEFIT_ANNUAL_SALARY " &
                                " WHERE " &
                                    " grp_ins_id = :P_GRP_INS_ID ; " &
                                " /* -- POST-UPDATE validation */ " &
                                " /* -- Terminate all related records */ " &
                                " IF l_term_date_new IS NOT NULL AND l_term_date_new <> NVL(l_term_date_old, ecs_pkg.infinite_date) THEN " &
                                    " /* -- COBRA events */ " &
                                    " l_err_point := 7.1 ; " &
                                    " IF l_grp_has_tpa_cobra = ecs_pkg.const_true THEN " &
                                        " /* -- See if this enroll term event need to create a letter */ " &
                                        " SELECT " &
                                            " COUNT(*) " &
                                        " INTO " &
                                            " l_mail_count " &
                                        " FROM " &
                                            " enroll_term_events " &
                                        " WHERE " &
                                            " enr_trm_evt_id = :P_ENR_TRM_EVT_ID " &
                                            " AND (mail_employee_flag = 'Y' OR mail_spouse_flag = 'Y' OR mail_dependant_flag = 'Y') ; " &
                                        " /* -- See if this record is terminated */ " &
                                        " /* -- Criteria - old value is different from the new value */ " &
                                        " IF :P_COBRA_FLAG = 'N' AND l_mail_count > 0 THEN " &
                                            " /* -- Check whether employee having non COBRA allowed plans alone, If so skip letter  */ " &
                                            " l_err_point := 7.2 ; " &
                                            " SELECT " &
                                                " COUNT(*) " &
                                            " INTO " &
                                                " l_pln_prt_count " &
                                            " FROM " &
                                                " group_insured                 gi " &
                                                " JOIN plan_participants        pp      ON (pp.grp_ins_id = gi.grp_ins_id) " &
                                                " JOIN plans                    p       ON (p.pln_id = pp.pln_id) " &
                                                " JOIN cobra_allowed_plan_types capt    ON (capt.pln_typ_id = p.pln_typ_id) " &
                                            " WHERE " &
                                                " gi.grp_ins_id = :P_GRP_INS_ID " &
                                                " AND TRUNC(:P_TERMINATION_DATE) BETWEEN pp.effective_date AND NVL(pp.termination_date, :P_TERMINATION_DATE) ; " &
                                            " IF l_pln_prt_count > 0 THEN " &
                                                " l_err_point := 7.3 ; " &
                                                " /* -- Check if event date is enetered, since event date should be mandatory for checking COBRA allowed plans for COBRA groups */ " &
                                                " BEGIN " &
                                                    " SELECT " &
                                                        " ced.event_date " &
                                                    " INTO " &
                                                        " l_cbr_event_date " &
                                                    " FROM " &
                                                        " cobra_event_date_types cedt " &
                                                        " JOIN cobra_event_dates ced ON ( cedt.cbr_evt_dt_typ_id = ced.cbr_evt_dt_typ_id AND ced.active_flag = 'Y' ) " &
                                                    " WHERE " &
                                                        " cedt.cbr_evt_dt_code = 'QUALIFYING' " &
                                                        " AND ced.pty_id = :P_PTY_ID ; " &
                                                " EXCEPTION " &
                                                    " WHEN OTHERS THEN " &
                                                        " :P_MESSAGE := 'Please enter one active COBRA event date.' ; " &
                                                        " ROLLBACK ; " &
                                                        " RETURN ; " &
                                                " END ; " &
                                                " l_err_point := 7.4 ; " &
                                                " /* -- See if the group has any cobra allowed plans */ " &
                                                " SELECT " &
                                                    " COUNT(*) " &
                                                " INTO " &
                                                    " l_pln_count " &
                                                " FROM " &
                                                    " group_insured gi " &
                                                    " , groups g " &
                                                    " , plans p " &
                                                    " , cobra_allowed_plan_types capt " &
                                                " WHERE " &
                                                    " gi.grp_ins_id = :P_GRP_INS_ID " &
                                                    " AND gi.grp_id = g.grp_id " &
                                                    " AND g.grp_id = p.grp_id " &
                                                    " AND p.pln_typ_id = capt.pln_typ_id " &
                                                    " AND ( " &
                                                            " TRUNC(l_cbr_event_date) BETWEEN p.effective_date AND p.termination_date " &
                                                            " OR " &
                                                            " p.effective_date > TRUNC(l_cbr_event_date) " &
                                                            " ) ; " &
                                            " END IF ;" &
                                        " ELSE " &
                                            " l_cbr_event_date := :P_TERMINATION_DATE ; " &
                                        " END IF ; " &
                                        " l_err_point := 8 ; " &
                                        " IF l_pln_count > 0 OR :P_COBRA_FLAG = 'Y' THEN " &
                                            " SELECT event_code INTO l_enr_trm_event_code FROM enroll_term_events WHERE enr_trm_evt_id = :P_ENR_TRM_EVT_ID ; " &
                                            " /* -- Schedule letter for the event */ " &
                                            " l_err_point := 9 ; " &
                                            " cobra_pkg.cbr_term_event " &
                                            " ( " &
                                                " p_grp_ins_id => :P_GRP_INS_ID " &
                                                " , p_pln_prt_id => NULL " &
                                                " , p_cobra_flag => :P_COBRA_FLAG " &
                                                " , p_event_code => l_enr_trm_event_code " &
                                                " , p_event_date => l_cbr_event_date " &
                                            " ) ; " &
                                        " END IF ; " &
                                    " END IF ; " &
                                " END IF ; " &
                            " END IF ; " &
                            " :P_MESSAGE := 'SUCCESS' ; " &
                        " EXCEPTION " &
                            " WHEN OTHERS THEN " &
                                " ROLLBACK ; " &
                                " :P_MESSAGE := 'ERR === ' || l_err_point || ' - ' || SQLERRM ; " &
                        " END ; "

                cmd = New OracleCommand(query, con)
                If termDate = "" Then
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = termDate
                End If

                If hireDate = "" Then
                    cmd.Parameters.Add("P_HIRE_DATE", OracleType.DateTime).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_HIRE_DATE", OracleType.DateTime).Value = hireDate
                End If

                cmd.Parameters.Add("P_SUBEFFDATE", OracleType.DateTime).Value = DBNull.Value
                cmd.Parameters.Add("P_SUBTERMDATE", OracleType.DateTime).Value = DBNull.Value

                If enrTrmEvtID = "" Then
                    cmd.Parameters.Add("P_ENR_TRM_EVT_ID", OracleType.Number, 10).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_ENR_TRM_EVT_ID", OracleType.Number, 10).Value = enrTrmEvtID
                End If

                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = grpID

                If annualSal = "" Then
                    cmd.Parameters.Add("P_ANNUAL_SALARY", OracleType.Number).Value = 0
                Else
                    cmd.Parameters.Add("P_ANNUAL_SALARY", OracleType.Number).Value = annualSal
                End If

                If benAnnualSal = "" Then
                    cmd.Parameters.Add("P_BENEFIT_ANNUAL_SALARY", OracleType.Number).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_BENEFIT_ANNUAL_SALARY", OracleType.Number).Value = benAnnualSal
                End If

                cmd.Parameters.Add("P_COBRA_FLAG", OracleType.VarChar, 1).Value = cobraFlag
                If clsDesID = "" Then
                    cmd.Parameters.Add("P_CLS_DES_ID", OracleType.Number, 10).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_CLS_DES_ID", OracleType.Number, 10).Value = clsDesID
                End If

                cmd.Parameters.Add("P_PORTAL_VIEW_FLAG", OracleType.VarChar, 1).Value = portalViewFlag

                If benClsID = "" Then
                    cmd.Parameters.Add("P_BEN_CLS_ID", OracleType.Number, 10).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_BEN_CLS_ID", OracleType.Number, 10).Value = benClsID
                End If
                cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = IIf(payRepLocId <> "", payRepLocId, DBNull.Value)
                cmd.Parameters.Add("P_BEN_REP_LOC_ID", OracleType.Number, 10).Value = IIf(benRepLocId <> "", benRepLocId, DBNull.Value)
                cmd.Parameters.Add("P_PAY_REP_LOC_ID", OracleType.Number, 10).Value = IIf(payRepLocId <> "", payRepLocId, DBNull.Value)
                cmd.Parameters.Add("P_COB_SUB_FLAG", OracleType.VarChar, 1).Value = "N"
                cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = ptyID
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 6).Value = mode

                '' Added by Nandhini R
                If salEffDate = "" Then
                    cmd.Parameters.Add("P_SALARY_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_SALARY_EFFECTIVE_DATE", OracleType.DateTime).Value = salEffDate
                End If

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)

                GrpInsId = New OracleParameter("P_GRP_INS_ID", OracleType.Number, 10)
                GrpInsId.Direction = Data.ParameterDirection.InputOutput
                If groupInsuredID = "" Then
                    GrpInsId.Value = DBNull.Value
                Else
                    GrpInsId.Value = groupInsuredID
                End If
                cmd.Parameters.Add(GrpInsId)

                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                If ErrMsg.Value.ToString <> "SUCCESS" Then
                    result = "ERROR|" + ErrMsg.Value.ToString
                Else
                    result = result + "|" + GrpInsId.Value.ToString
                End If
            End If

            If mode = "DELETE" Then
                query = " DELETE  FROM group_insured WHERE grp_ins_id = " & groupInsuredID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetEditGroupInsured(ByVal grpInsID As String) As System.Collections.Generic.IList(Of GroupInsured)
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim GroupInsured As New GroupInsured

        Dim GroupInsuredList As New System.Collections.Generic.List(Of GroupInsured)
        If HttpContext.Current.Session("username") Is Nothing Then
            GroupInsured = New GroupInsured
            GroupInsured.ErrMsg = "Session Expired"
            GroupInsuredList.Add(GroupInsured)
            Return GroupInsuredList
        End If

        Try
            con.Open()
            query = " SELECT " &
                                  " grp_ins_id " &
                                  " , grp.grp_id " &
                                  " , gi.annual_salary " &
                                  " , TO_CHAR(gi.hire_date,'MM-DD-YYYY')  hire_date" &
                                  " , gi.hire_date                        hireDate" &
                                  " , TO_CHAR(gi.termination_date,'MM-DD-YYYY')  termination_date" &
                                  " , gi.termination_date                 termDate" &
                                  " , gi.cobra_flag " &
                                  " , gi.portal_view_flag " &
                                  " , ete.enr_trm_evt_id " &
                                  " , ete.event_code          TermEventCode " &
                                  " , ete.description         TermEventDesc " &
                                  " , gi.cls_des_id " &
                                  " , cd.cls_code             ClassDesig " &
                                  " , bc.ben_cls_id " &
                                  " , bc.ben_class_code       BenClassCode " &
                                  " , bc.description          BenClassDesc " &
                                  " , grp.grp_num             GroupNum " &
                                  " , grp.name                GroupName " &
                                  " , gi.cobra_subsidy_flag   cobSubFlag " &
                                  " , TO_CHAR(gi.subsidy_effective_date,'MM-DD-YYYY')   subEffDate " &
                                  " , TO_CHAR(gi.subsidy_termination_date,'MM-DD-YYYY') subTermDate " &
                                  " , DECODE(grp.cobra_admin, 'T', 'TRUE', 'FALSE')    grp_has_tpa_cobra " &
                                  " , ete.mandate_term_date_flag " &
                                  " , TO_CHAR(gi.salary_effective_date, 'MM-DD-YYYY') salEffDate " &
                                  " , repben.description                ben_description " &
                                  " , reppay.description                pay_description " &
                                  " , repben.rep_loc_id                 ben_rep_loc_id  " &
                                  " , reppay.rep_loc_id                 pay_rep_loc_id  " &
                                  " , gi.benefit_annual_salary " &
                    " FROM " &
                                  " group_insured gi " &
                                  " JOIN groups                       grp     ON ( grp.grp_id = gi.grp_id) " &
                                  " LEFT JOIN reporting_locations     repben ON ( gi.ben_rep_loc_id = repben.rep_loc_id) " &
                                  " LEFT JOIN reporting_locations     reppay ON ( gi.pay_rep_loc_id = reppay.rep_loc_id) " &
                                  " LEFT JOIN enroll_term_events      ete     ON ( ete.enr_trm_evt_id = gi.enr_trm_evt_id ) " &
                                  " LEFT JOIN class_designations      cd      ON ( cd.cls_des_id = gi.cls_des_id ) " &
                                  " LEFT JOIN benefit_classes         bc      ON ( bc.ben_cls_id = gi.ben_cls_id ) " &
                    " WHERE " &
                                  " gi.grp_ins_id = " & grpInsID

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                GroupInsured = New GroupInsured
                GroupInsured.grp_ins_id = dr("grp_ins_id").ToString
                GroupInsured.grp_id = dr("grp_id").ToString
                GroupInsured.annual_salary = String.Format("{0:n}", dr("annual_salary"))
                GroupInsured.benefit_annual_salary = String.Format("{0:n}", dr("benefit_annual_salary"))

                GroupInsured.hire_date = dr("hire_date").ToString
                GroupInsured.termination_date = dr("termination_date").ToString
                GroupInsured.cobra_flag = dr("cobra_flag").ToString
                GroupInsured.portal_view_flag = dr("portal_view_flag").ToString

                If dr("enr_trm_evt_id").ToString <> "" Then
                    GroupInsured.enr_trm_evt_id = dr("enr_trm_evt_id").ToString
                Else
                    GroupInsured.enr_trm_evt_id = Nothing
                End If

                GroupInsured.TermEventcode = dr("TermEventCode").ToString
                GroupInsured.TermEventDesc = dr("TermEventDesc").ToString

                If dr("cls_des_id").ToString <> "" Then
                    GroupInsured.cls_des_id = dr("cls_des_id").ToString
                Else
                    GroupInsured.cls_des_id = Nothing
                End If

                GroupInsured.ClassDesig = dr("ClassDesig").ToString

                If dr("ben_cls_id").ToString <> "" Then
                    GroupInsured.ben_cls_id = dr("ben_cls_id").ToString
                Else
                    GroupInsured.ben_cls_id = Nothing
                End If

                GroupInsured.BenClassCode = dr("BenClassCode").ToString
                GroupInsured.BenClassDesc = dr("BenClassDesc").ToString
                GroupInsured.BenRepLoc = dr("ben_description").ToString
                GroupInsured.PayRepLoc = dr("pay_description").ToString
                GroupInsured.BenRepLocID = dr("ben_rep_loc_id").ToString
                GroupInsured.PayRepLocID = dr("pay_rep_loc_id").ToString
                GroupInsured.GroupNum = dr("GroupNum").ToString
                GroupInsured.GroupName = dr("GroupName").ToString
                GroupInsured.cobSubFlag = dr("cobSubFlag").ToString
                GroupInsured.subEffDate = dr("subEffDate").ToString
                GroupInsured.subTermDate = dr("subTermDate").ToString
                GroupInsured.grp_has_tpa_cobra = dr("grp_has_tpa_cobra").ToString
                GroupInsured.mandate_term_date_flag = dr("mandate_term_date_flag").ToString
                GroupInsured.salEffDate = dr("salEffDate").ToString
                GroupInsured.ErrMsg = "SUCCESS"
                GroupInsuredList.Add(GroupInsured)
            Next
        Catch ex As Exception
            GroupInsured = New GroupInsured
            GroupInsured.ErrMsg = ex.Message.Replace("""", "'")
            GroupInsuredList.Add(GroupInsured)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GroupInsuredList
    End Function

    Protected Sub rgEmployment_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEmployment.PreRender
        If Request("Context") = "View" Then
            rgEmployment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton").Visible = False
            TryCast(rgEmployment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("InitInsertButton"), LinkButton).Text = "Employment"
            TryCast(rgEmployment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
            TryCast(rgEmployment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
        End If
    End Sub

    ' Added by Balkis - Group Insured - End

    'Added by Karthik - Begin    

    Protected Sub rgPlanParticipants_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlanParticipants.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgPlanParticipants.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("tdAddNewRecord"), HtmlTableCell).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Plans"
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibPlanSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbPlanSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibPlanCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbPlanCancelChanges"), LinkButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgLocations_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgLocations.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgLocations.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("tdAddNewRecord"), HtmlTableCell).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Locations"
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibLocSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbLocSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibLocCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbLocCancelChanges"), LinkButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgNetwork_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgNetwork.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgNetwork.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("tdAddNewRecord"), HtmlTableCell).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Networks"
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibNetSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbNetSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibNetCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbNetCancelChanges"), LinkButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgCoverages_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCoverages.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgCoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("tdAddNewRecord"), HtmlTableCell).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Coverages"
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibCovSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbCovSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibCovCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbCovCancelChanges"), LinkButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgVoluntary_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgVoluntary.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgVoluntary.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("tdibInitInsert"), HtmlTableCell).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Coverages"
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibVolDepSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbVolDepSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Style.Add("display", "none")
        End If
    End Sub

    'Added by Karthik - End  

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetEnrollTermEvents(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnrolEvtquery As String
        Dim l_SortExpression As String
        Dim wherCond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            l_SortExpression = context("matchStr").ToString.ToUpper & "%"

        Else
            l_SortExpression = "%"
        End If

        If context("Grid") = "PlanPart" Then
            wherCond = " (show_user_flag= 'Y' AND DECODE ('" & context("CobraFlag") & "', 'N', show_user_pln_flag,show_user_pln_cbr_flag) = 'Y')" &
                                    " AND ent.event_code LIKE '" & l_SortExpression & "'"
        ElseIf context("Grid") = "Employment" Then
            wherCond = " (show_user_flag= 'Y' AND DECODE ('" & context("CobraFlag") & "', 'N', show_user_emp_flag,show_user_cbr_flag) = 'Y')" &
                                    " AND ent.event_code LIKE '" & l_SortExpression & "'"
        ElseIf context("Grid") = "CobraLetters" Then
            wherCond = " ent.show_user_flag='Y' " &
                                " AND ent.event_code LIKE '" & l_SortExpression & "'"
        ElseIf context("Grid") = "DepPlan" Then
            wherCond = " (show_user_flag= 'Y' AND DECODE ('" & context("CobraFlag") & "', 'N', show_user_Dep_flag,show_user_dep_cbr_flag) = 'Y')" &
                                  " AND ent.event_code LIKE '" & l_SortExpression & "'"
        End If

        EnrolEvtquery = "SELECT " &
                                    " ent.enr_trm_evt_id " &
                                    " , ent.event_code " &
                                    " , ent.description " &
                                    " , ent.mandate_term_date_flag " &
                        "  FROM " &
                                    " enroll_term_events ent " &
                        "  WHERE " &
                                    wherCond

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(EnrolEvtquery, con)
        Dim daStud As New OracleDataAdapter(cmd)
        Dim dtStud As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daStud.Fill(dtStud)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtStud.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("enr_trm_evt_id").ToString()
                itemData.Text = dtRow("event_code").ToString()
                itemData.Attributes("EventCode") = dtRow("event_code").ToString()
                itemData.Attributes("Description") = dtRow("description").ToString()
                itemData.Attributes("mandate_term_date_flag") = dtRow("mandate_term_date_flag").ToString()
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
            dtStud.Dispose()
            daStud.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBenefitClass(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim BenClsquery As String
        Dim l_SortExperssion As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            l_SortExperssion = context("matchStr").ToString.ToUpper & "%"

        Else
            l_SortExperssion = "%"
        End If

        If context("grp_id") <> "" Then
            BenClsquery = "SELECT " &
                                        " bc.ben_cls_id " &
                                        " , bc.ben_class_code " &
                                        " , bc.description " &
                            "  FROM " &
                                        " benefit_classes bc " &
                            "  WHERE " &
                                        " bc.grp_id=" & context("grp_id") & "" &
                                        " AND bc.ben_class_code LIKE '" & l_SortExperssion & "'"

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(BenClsquery, con)
            Dim daBenCls As New OracleDataAdapter(cmd)
            Dim dtBenCls As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daBenCls.Fill(dtBenCls)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtBenCls.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("ben_cls_id").ToString()
                    itemData.Text = dtRow("ben_class_code").ToString()
                    itemData.Attributes("BenClsCode") = dtRow("ben_class_code").ToString()
                    itemData.Attributes("Description") = dtRow("description").ToString()
                    result.Add(itemData)
                Next

                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtBenCls.Dispose()
                daBenCls.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetClassDesig(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_SortExpression As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            l_SortExpression = context("matchStr").ToString.ToUpper & "%"

        Else
            l_SortExpression = "%"
        End If


        query = "SELECT " &
                                    " cd.cls_des_id " &
                                    " ,cd.cls_code " &
                                    " ,cd.description " &
                        "  FROM " &
                                    " class_designations    cd" &
                        "  WHERE " &
                                    " cd.cls_code LIKE '" & l_SortExpression & "'"

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daBenCls As New OracleDataAdapter(cmd)
        Dim dtBenCls As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daBenCls.Fill(dtBenCls)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtBenCls.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("cls_des_id").ToString()
                itemData.Text = dtRow("cls_code").ToString()
                itemData.Attributes("ClsCode") = dtRow("cls_code").ToString()
                itemData.Attributes("Description") = dtRow("description").ToString()
                result.Add(itemData)
            Next

            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "ERROR"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtBenCls.Dispose()
            daBenCls.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAcaRptStatus(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_SortExpression As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            l_SortExpression = context("matchStr").ToString.ToUpper & "%"

        Else
            l_SortExpression = "%"
        End If


        query = " SELECT " &
                        " ars.aca_rep_sta_id " &
                        " , ars.status_code " &
                        " , ars.description " &
                " FROM " &
                        " aca_report_status   ars " &
                "  WHERE " &
                        " ars.status_code LIKE '" & l_SortExpression & "'" &
                " ORDER BY " &
                        " ars.status_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daBenCls As New OracleDataAdapter(cmd)
        Dim dtBenCls As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daBenCls.Fill(dtBenCls)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtBenCls.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("aca_rep_sta_id").ToString()
                itemData.Text = dtRow("status_code").ToString()
                itemData.Attributes("StatusCode") = dtRow("status_code").ToString()
                itemData.Attributes("Description") = dtRow("description").ToString()
                result.Add(itemData)
            Next

            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "ERROR"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtBenCls.Dispose()
            daBenCls.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetEventType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_SortExpression As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            l_SortExpression = context("matchStr").ToString.ToUpper & "%"

        Else
            l_SortExpression = "%"
        End If


        query = "SELECT " &
                                    " cedt.cbr_evt_dt_typ_id" &
                                    " ,cedt.cbr_evt_dt_code " &
                                    " ,cedt.description " &
                        "  FROM " &
                                    " cobra_event_date_types    cedt" &
                        "  WHERE " &
                                    " cedt.cbr_evt_dt_code LIKE '" & l_SortExpression & "'"

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daBenCls As New OracleDataAdapter(cmd)
        Dim dtBenCls As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daBenCls.Fill(dtBenCls)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtBenCls.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("cbr_evt_dt_typ_id").ToString()
                itemData.Text = dtRow("cbr_evt_dt_code").ToString()
                itemData.Attributes("CbrCode") = dtRow("cbr_evt_dt_code").ToString()
                itemData.Attributes("Description") = dtRow("description").ToString()
                result.Add(itemData)
            Next

            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "ERROR"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtBenCls.Dispose()
            daBenCls.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetFlexType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_pln_id As String = ""
        Dim l_SortExpression As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            l_SortExpression = context("matchStr").ToString.ToUpper & "%"

        Else
            l_SortExpression = "%"
        End If

        If context("pln_id") <> "" Then

            query = " SELECT " &
                            " fbt.flx_ben_id " &
                            " , fbt.flx_ben_type " &
                            " , fbt.description " &
                    " FROM " &
                            " flex_benefit_types    fbt " &
                    " WHERE " &
                            " EXISTS " &
                                    " ( " &
                                        " SELECT " &
                                            " 1 " &
                                        " FROM " &
                                            " plan_flex_benefits pfb " &
                                        " WHERE " &
                                            " pfb.pln_id = " & context("pln_id") &
                                            " AND pfb.flx_ben_id = fbt.flx_ben_id " &
                                    " ) " &
                            " AND fbt.flx_ben_type LIKE '" & l_SortExpression & "'"

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daBenCls As New OracleDataAdapter(cmd)
            Dim dtBenCls As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daBenCls.Fill(dtBenCls)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtBenCls.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("flx_ben_id").ToString()
                    itemData.Text = dtRow("flx_ben_type").ToString()
                    itemData.Attributes("BenType") = dtRow("flx_ben_type").ToString()
                    itemData.Attributes("Description") = dtRow("description").ToString()
                    result.Add(itemData)
                Next

                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtBenCls.Dispose()
                daBenCls.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    ''To verify whether the group has TPA Administered COBRA or Not
    <WebMethod(EnableSession:=True)>
    Public Shared Function VerifyCobraFlag(ByVal Grpid As String) As String
        Dim Result As String = "SUCCESS|"
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand

        If HttpContext.Current.Session("username") Is Nothing Then
            Result = "ERROR|Session Expired"
            Return Result
        End If

        Try
            con.Open()
            Dim CobraCheckChanded As String = String.Format("Select cobra_pkg.grp_has_tpa_cobra({0}) from dual", Grpid)
            cmd = New OracleCommand(CobraCheckChanded, con)
            Result = Result + cmd.ExecuteScalar().ToString
        Catch ex As Exception
            Result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return Result
    End Function

    'Added by Karthik - Begin         

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRepLoc(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlconnstr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        matchStr = context("matchStr").ToString.ToUpper & "%"

        If context("matchStr").ToString <> "" Then
            EnterKeyCond = String.Format("AND (lrl.rep_loc_code like '{0}' OR TRIM(lrl.location) like '{0}')", matchStr)
        Else
            EnterKeyCond = ""
        End If

        query = " SELECT " &
                        " lrl.rep_loc_id" &
                        " , lrl.rep_loc_code" &
                        " , lrl.location" &
                    " FROM " &
                        " level_rep_loc lrl " &
                    " WHERE " &
                        " lrl.grp_id =" & context("grpID") & EnterKeyCond &
                    " ORDER BY " &
                        " lrl.rep_loc_code "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daStud As New OracleDataAdapter(cmd)
        Dim dtStud As New DataTable()

        Try
            con.Open()
            daStud.Fill(dtStud)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtStud.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("rep_loc_code").ToString()
                itemData.Value = dtRow("rep_loc_id").ToString()
                itemData.Attributes("location") = dtRow("location").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "ERROR"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtStud.Dispose()
            daStud.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        hfCvgDepents.Value = ""
    End Sub

    ' Added by Karthik - End

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    '' Added by Vignesh Babu.S.S on 10-12-2016 To Retrieve The Report File
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub


    <WebMethod(EnableSession:=True)>
    Public Shared Function CobraEventSave(ByVal Mode As String, ByVal CbrEvtDtID As String, ByVal PtyID As String, ByVal EventDate As String, ByVal ActiveFlag As String, ByVal EventTypID As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim message As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If

        Try
            con.Open()
            If Mode = "INSERT" Or Mode = "UPDATE" Then
                query = " BEGIN " &
                             " IF :P_MODE = 'INSERT' THEN " &
                                    " INSERT INTO " &
                                            " cobra_event_dates( " &
                                                            " event_date " &
                                                " , active_flag " &
                                                " , cbr_evt_dt_typ_id " &
                                                " , pty_id " &
                                                    " ) " &
                                    " VALUES " &
                                            " ( " &
                                                " :P_EVENT_DATE " &
                                                " , :P_ACTIVE_FLAG " &
                                                " , :P_CBR_EVT_DT_TYP_ID " &
                                                " , :P_PTY_ID " &
                                            " ); " &
                                " ELSIF :P_MODE = 'UPDATE' THEN " &
                                        " UPDATE " &
                                                " cobra_event_dates " &
                                  " SET " &
                                        " event_date = :P_EVENT_DATE " &
                                        " , active_flag = :P_ACTIVE_FLAG " &
                                  " WHERE " &
                               " cbr_evt_dt_id = :P_CBR_EVT_DT_ID ; " &
                                " END IF ; " &
                                " :P_MESSAGE := 'SUCCESS' ; " &
                        " EXCEPTION " &
                             " WHEN OTHERS THEN " &
                              " :P_MESSAGE := 'Problem in saving cobra events -' || SQLERRM ;	 " &
                        " END ; "

                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                If CbrEvtDtID = "" Then
                    cmd.Parameters.Add("P_CBR_EVT_DT_ID", OracleType.Number, 10).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_CBR_EVT_DT_ID", OracleType.Number, 10).Value = CbrEvtDtID
                End If
                cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = PtyID
                If EventDate = "" Then
                    cmd.Parameters.Add("P_EVENT_DATE", OracleType.DateTime).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_EVENT_DATE", OracleType.DateTime).Value = EventDate
                End If
                cmd.Parameters.Add("P_ACTIVE_FLAG", OracleType.VarChar, 1).Value = ActiveFlag
                cmd.Parameters.Add("P_CBR_EVT_DT_TYP_ID", OracleType.Number, 10).Value = EventTypID
                message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                message.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(message)
                cmd.ExecuteNonQuery()
                message.Value = message.Value.ToString().Trim()
                If message.Value <> "SUCCESS" Then
                    retVal = message.Value
                End If
            End If

            If Mode = "DELETE" Then
                query = " DELETE FROM cobra_event_dates WHERE cbr_evt_dt_id =" & CbrEvtDtID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            End If
        Catch ex As Exception
            retVal = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCobraEventsList(ByVal PtyID As Int32) As System.Collections.Generic.IList(Of CobraEventsList)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daCobraEvent As New OracleDataAdapter
        Dim dsCobraEvent As New DataSet()
        Dim CobraEventsList As New System.Collections.Generic.List(Of CobraEventsList)
        Dim l_CobraEvent As New CobraEventsList
        Dim query As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CobraEvent = New CobraEventsList
            l_CobraEvent.ErrMsg = "Session Expired"
            CobraEventsList.Add(l_CobraEvent)
            Return CobraEventsList
        End If

        Try
            con.Open()
            query = " SELECT " &
                            " ced.cbr_evt_dt_id         CbrEvtDtID" &
                            " , ced.event_date          EventDate " &
                            " , ced.active_flag         ActiveFlag " &
                            " , cedt.cbr_evt_dt_code    CbrEvtDtCode " &
                            " , cedt.description        Description " &
                            " , cedt.cbr_evt_dt_typ_id  CbrEvtDtTypID " &
                    " FROM " &
                            " cobra_event_dates ced " &
                            " JOIN cobra_event_date_types   cedt  ON (cedt.cbr_evt_dt_typ_id = ced.cbr_evt_dt_typ_id ) " &
                    " WHERE " &
                            " ced.pty_id = :P_PTY_ID "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number).Value = PtyID

            daCobraEvent.SelectCommand = cmd
            daCobraEvent.Fill(dsCobraEvent)

            For Each drCobraEvent As DataRow In dsCobraEvent.Tables(0).Rows
                l_CobraEvent = New CobraEventsList
                l_CobraEvent.CbrEvtDtID = drCobraEvent("CbrEvtDtID").ToString
                l_CobraEvent.EventDate = Format(drCobraEvent("EventDate"), "MM-dd-yyyy")
                l_CobraEvent.ActiveFlag = drCobraEvent("ActiveFlag").ToString
                l_CobraEvent.CbrEvtDtCode = drCobraEvent("CbrEvtDtCode").ToString
                l_CobraEvent.Description = drCobraEvent("Description").ToString
                l_CobraEvent.CbrEvtDtTypID = drCobraEvent("CbrEvtDtTypID").ToString
                l_CobraEvent.ErrMsg = "SUCCESS"
                CobraEventsList.Add(l_CobraEvent)
            Next

        Catch ex As Exception
            l_CobraEvent = New CobraEventsList
            l_CobraEvent.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CobraEventsList.Add(l_CobraEvent)
        Finally
            dsCobraEvent.Clear()
            daCobraEvent.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CobraEventsList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function CobraLetterSave(ByVal CbrOutID As String, ByVal EnrTrmEvtID As String, ByVal ScheduleDate As String, ByVal Address1 As String, ByVal Address2 As String, ByVal City As String, ByVal State As String, ByVal Zip As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim message As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If

        Try
            con.Open()
            query = " BEGIN " &
                        " 	UPDATE " &
                        " 		cobra_outbound_letters " &
                        " 	SET " &
                        " 		enr_trm_evt_id = :P_ENR_TRM_EVT_ID " &
                        " 		, scheduled_date = :P_SCH_DATE " &
                        " 		, address_1 = :P_ADDRESS_1 " &
                        " 		, address_2 = :P_ADDRESS_2 " &
                        " 		, city = :P_CITY " &
                        " 		, state = :P_STATE " &
                        " 		, zip = :P_ZIP " &
                        " 	WHERE " &
                        " 		cbr_out_id = :P_CBR_OUT_ID ; " &
                        "  " &
                        " 	:P_MESSAGE := 'SUCCESS' ; " &
                        " EXCEPTION " &
                        " 	WHEN OTHERS THEN " &
                        " 		:P_MESSAGE := SQLERRM ; " &
                        " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            If CbrOutID = "" Then
                cmd.Parameters.Add("P_CBR_OUT_ID", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_CBR_OUT_ID", OracleType.Number, 10).Value = CbrOutID
            End If
            If EnrTrmEvtID = "" Then
                cmd.Parameters.Add("P_ENR_TRM_EVT_ID", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ENR_TRM_EVT_ID", OracleType.Number, 10).Value = EnrTrmEvtID
            End If
            If ScheduleDate = "" Then
                cmd.Parameters.Add("P_SCH_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_SCH_DATE", OracleType.DateTime).Value = ScheduleDate
            End If
            If Address1 = "" Then
                cmd.Parameters.Add("P_ADDRESS_1", OracleType.VarChar, 60).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ADDRESS_1", OracleType.VarChar, 60).Value = Address1
            End If
            If Address2 = "" Then
                cmd.Parameters.Add("P_ADDRESS_2", OracleType.VarChar, 60).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ADDRESS_2", OracleType.VarChar, 60).Value = Address2
            End If
            If City = "" Then
                cmd.Parameters.Add("P_CITY", OracleType.VarChar, 30).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_CITY", OracleType.VarChar, 30).Value = City
            End If
            If State = "" Then
                cmd.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = State
            End If
            If Zip = "" Then
                cmd.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = Zip
            End If
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            If message.Value <> "SUCCESS" Then
                retVal = message.Value
            End If
        Catch ex As Exception
            retVal = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCobraLettersList(ByVal GrpInsID As String) As System.Collections.Generic.IList(Of CobraLettersList)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daCobraLetter As New OracleDataAdapter
        Dim dsCobraLetter As New DataSet()
        Dim CobraLettersList As New System.Collections.Generic.List(Of CobraLettersList)
        Dim l_CobraLetter As New CobraLettersList
        Dim query As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CobraLetter = New CobraLettersList
            l_CobraLetter.ErrMsg = "Session Expired"
            CobraLettersList.Add(l_CobraLetter)
            Return CobraLettersList
        End If

        Try
            con.Open()
            query = " SELECT " &
                            " col.cbr_out_id                CbrOutID " &
                            " , col.scheduled_date          ScheduleDate " &
                            " , col.printed_date            PrintedDate " &
                            " , col.recipient_pty_id        RecPtyID " &
                            " , col.print_status            PrintStatus " &
                            " , col.address_1               Address1 " &
                            " , col.address_2               Address2 " &
                            " , col.city                    City " &
                            " , col.state                   State " &
                            " , col.zip                     Zip " &
                            " , ete.enr_trm_evt_id          EnrTrmEvtID " &
                            " , ete.event_code              EventCode " &
                            " , clt.cbr_let_id              CbrLetID " &
                            " , clt.cbr_let_code            CbrLetCode " &
                            " , cobra_pkg.get_cobra_rdf_name(col.cbr_out_id)                RdfName " &
                            " , SUBSTR(pty_pkg.get_pty_name(col.recipient_pty_id), 1, 128)   ReceName " &
                            " , NVL(col.printed_date, col.creation_date)                     PrintORCreationDate" &
                            " , clt.calling_type      CallingType     " &
                            " , clt.trdx_name         TrdxName        " &
                    " FROM " &
                            " cobra_outbound_letters col " &
                            " JOIN enroll_term_events ete  ON (ete.enr_trm_evt_id = col.enr_trm_evt_id) " &
                            " LEFT JOIN cobra_letter_types  clt  ON (clt.cbr_let_id = ete.cbr_let_id) " &
                    " WHERE " &
                            " col.grp_ins_id = :P_GRP_INS_ID " &
                    " ORDER BY " &
                            " col.printed_date desc "

            cmd = New OracleCommand(query, con)
            If GrpInsID = "" Then
                cmd.Parameters.Add("P_GRP_INS_ID", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_GRP_INS_ID", OracleType.Number, 10).Value = GrpInsID
            End If

            daCobraLetter.SelectCommand = cmd
            daCobraLetter.Fill(dsCobraLetter)

            For Each drCobraLetter As DataRow In dsCobraLetter.Tables(0).Rows
                l_CobraLetter = New CobraLettersList
                l_CobraLetter.CbrOutID = drCobraLetter("CbrOutID").ToString
                l_CobraLetter.ScheduleDate = Format(drCobraLetter("ScheduleDate"), "MM-dd-yyyy")
                If drCobraLetter("PrintedDate") Is DBNull.Value Then
                    l_CobraLetter.PrintedDate = ""
                Else
                    l_CobraLetter.PrintedDate = Format(drCobraLetter("PrintedDate"), "MM-dd-yyyy")
                End If
                l_CobraLetter.RecPtyID = drCobraLetter("RecPtyID").ToString
                If drCobraLetter("PrintStatus") = "P" Then
                    l_CobraLetter.PrintStatus = "Printed"
                ElseIf drCobraLetter("PrintStatus") = "S" Then
                    l_CobraLetter.PrintStatus = "Schedule"
                ElseIf drCobraLetter("PrintStatus") = "I" Then
                    l_CobraLetter.PrintStatus = "Incomplete"
                End If
                l_CobraLetter.Address1 = drCobraLetter("Address1").ToString
                l_CobraLetter.Address2 = drCobraLetter("Address2").ToString
                l_CobraLetter.City = drCobraLetter("City").ToString
                l_CobraLetter.State = drCobraLetter("State").ToString
                l_CobraLetter.Zip = drCobraLetter("Zip").ToString
                l_CobraLetter.EnrTrmEvtID = drCobraLetter("EnrTrmEvtID").ToString
                l_CobraLetter.EventCode = drCobraLetter("EventCode").ToString
                l_CobraLetter.CbrLetID = drCobraLetter("CbrLetID").ToString
                l_CobraLetter.CbrLetCode = drCobraLetter("CbrLetCode").ToString
                l_CobraLetter.RdfName = drCobraLetter("RdfName").ToString
                l_CobraLetter.ReceName = drCobraLetter("ReceName").ToString
                l_CobraLetter.PrintORCreationDate = drCobraLetter("PrintORCreationDate").ToString
                l_CobraLetter.CallingType = drCobraLetter("CallingType").ToString
                l_CobraLetter.TrdxName = drCobraLetter("TrdxName").ToString
                l_CobraLetter.ErrMsg = "SUCCESS"
                CobraLettersList.Add(l_CobraLetter)
            Next

        Catch ex As Exception
            l_CobraLetter = New CobraLettersList
            l_CobraLetter.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CobraLettersList.Add(l_CobraLetter)
        Finally
            dsCobraLetter.Clear()
            daCobraLetter.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CobraLettersList
    End Function

    Public Class CobraEventsList
        Private _CbrEvtDtID As Int32
        Private _EventDate As String
        Private _ActiveFlag As String
        Private _CbrEvtDtCode As String
        Private _Description As String
        Private _CbrEvtDtTypID As String
        Private _ErrMsg As String

        Public Property CbrEvtDtID As Int32
            Get
                Return _CbrEvtDtID
            End Get
            Set(ByVal value As Int32)
                If Me._CbrEvtDtID <> value Then
                    Me._CbrEvtDtID = value
                End If
            End Set
        End Property

        Public Property EventDate() As String
            Get
                Return Me._EventDate
            End Get
            Set(ByVal value As String)
                If Me._EventDate <> value Then
                    Me._EventDate = value
                End If
            End Set
        End Property

        Public Property ActiveFlag() As String
            Get
                Return Me._ActiveFlag
            End Get
            Set(ByVal value As String)
                If Me._ActiveFlag <> value Then
                    Me._ActiveFlag = value
                End If
            End Set
        End Property

        Public Property CbrEvtDtCode() As String
            Get
                Return Me._CbrEvtDtCode
            End Get
            Set(ByVal value As String)
                If Me._CbrEvtDtCode <> value Then
                    Me._CbrEvtDtCode = value
                End If
            End Set
        End Property

        Public Property Description() As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
                End If
            End Set
        End Property

        Public Property CbrEvtDtTypID As Int32
            Get
                Return _CbrEvtDtTypID
            End Get
            Set(ByVal value As Int32)
                If Me._CbrEvtDtTypID <> value Then
                    Me._CbrEvtDtTypID = value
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

    Public Class CobraLettersList
        Private _CbrOutID As Int32
        Private _ScheduleDate As String
        Private _PrintedDate As String
        Private _RecPtyID As Int32
        Private _PrintStatus As String
        Private _Address1 As String
        Private _Address2 As String
        Private _City As String
        Private _State As String
        Private _Zip As String
        Private _EnrTrmEvtID As Int32
        Private _EventCode As String
        Private _CbrLetID As Int32
        Private _CbrLetCode As String
        Private _RdfName As String
        Private _ReceName As String
        Private _PrintORCreationDate As String
        Private _CallingType As String
        Private _TrdxName As String
        Private _ErrMsg As String

        Public Property CbrOutID As Int32
            Get
                Return _CbrOutID
            End Get
            Set(ByVal value As Int32)
                If Me._CbrOutID <> value Then
                    Me._CbrOutID = value
                End If
            End Set
        End Property

        Public Property ScheduleDate() As String
            Get
                Return Me._ScheduleDate
            End Get
            Set(ByVal value As String)
                If Me._ScheduleDate <> value Then
                    Me._ScheduleDate = value
                End If
            End Set
        End Property

        Public Property PrintedDate() As String
            Get
                Return Me._PrintedDate
            End Get
            Set(ByVal value As String)
                If Me._PrintedDate <> value Then
                    Me._PrintedDate = value
                End If
            End Set
        End Property

        Public Property RecPtyID As Int32
            Get
                Return _RecPtyID
            End Get
            Set(ByVal value As Int32)
                If Me._RecPtyID <> value Then
                    Me._RecPtyID = value
                End If
            End Set
        End Property

        Public Property PrintStatus() As String
            Get
                Return Me._PrintStatus
            End Get
            Set(ByVal value As String)
                If Me._PrintStatus <> value Then
                    Me._PrintStatus = value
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

        Public Property State() As String
            Get
                Return Me._State
            End Get
            Set(ByVal value As String)
                If Me._State <> value Then
                    Me._State = value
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

        Public Property EnrTrmEvtID As Int32
            Get
                Return _EnrTrmEvtID
            End Get
            Set(ByVal value As Int32)
                If Me._EnrTrmEvtID <> value Then
                    Me._EnrTrmEvtID = value
                End If
            End Set
        End Property

        Public Property EventCode() As String
            Get
                Return Me._EventCode
            End Get
            Set(ByVal value As String)
                If Me._EventCode <> value Then
                    Me._EventCode = value
                End If
            End Set
        End Property

        Public Property CbrLetID As Int32
            Get
                Return _CbrLetID
            End Get
            Set(ByVal value As Int32)
                If Me._CbrLetID <> value Then
                    Me._CbrLetID = value
                End If
            End Set
        End Property

        Public Property CbrLetCode() As String
            Get
                Return Me._CbrLetCode
            End Get
            Set(ByVal value As String)
                If Me._CbrLetCode <> value Then
                    Me._CbrLetCode = value
                End If
            End Set
        End Property

        Public Property RdfName() As String
            Get
                Return Me._RdfName
            End Get
            Set(ByVal value As String)
                If Me._RdfName <> value Then
                    Me._RdfName = value
                End If
            End Set
        End Property

        Public Property ReceName() As String
            Get
                Return Me._ReceName
            End Get
            Set(ByVal value As String)
                If Me._ReceName <> value Then
                    Me._ReceName = value
                End If
            End Set
        End Property

        Public Property PrintORCreationDate() As String
            Get
                Return Me._PrintORCreationDate
            End Get
            Set(ByVal value As String)
                If Me._PrintORCreationDate <> value Then
                    Me._PrintORCreationDate = value
                End If
            End Set
        End Property
        Public Property CallingType As String
            Get
                Return Me._CallingType
            End Get
            Set(ByVal value As String)
                If Me._CallingType <> value Then
                    Me._CallingType = value
                End If
            End Set
        End Property
        Public Property TrdxName As String
            Get
                Return Me._TrdxName
            End Get
            Set(ByVal value As String)
                If Me._TrdxName <> value Then
                    Me._TrdxName = value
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

    '' Added by Santhi on 04-21-16 for Cobra Tab - End

    '' Added by Santhi on 04-26-16 for ACA Status Button - Begin

    <WebMethod(EnableSession:=True)>
    Public Shared Function ACASave(ByVal Mode As String, ByVal PtyID As String, ByVal GrpID As String, ByVal EmpACARepStaID As String, ByVal RepStaID As String, ByVal RepLocID As String, ByVal EffDate As String, ByVal TermDate As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim message As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If


        Try
            con.Open()
            If Mode = "INSERT" Or Mode = "UPDATE" Then
                query = " BEGIN " &
                            " 	IF :P_MODE = 'INSERT' THEN " &
                            " 		INSERT INTO " &
                            " 			emp_aca_report_status ( " &
                            " 				pty_id " &
                            " 				, rep_loc_id " &
                            " 				, aca_rep_sta_id  " &
                            " 				, grp_id " &
                            " 				, effective_date " &
                            " 				, termination_date " &
                            " 				) " &
                            " 			VALUES ( " &
                            " 				:P_PTY_ID " &
                            " 				, :P_REP_LOC_ID " &
                            " 				, :P_ACA_REP_STA_ID " &
                            " 				, :P_GRP_ID " &
                            " 				, :P_EFFECTIVE_DATE " &
                            " 				, :P_TERMINATION_DATE " &
                            " 				) ; " &
                            " 	ELSIF :P_MODE = 'UPDATE' THEN " &
                            " 		UPDATE " &
                            " 			emp_aca_report_status " &
                            " 		SET " &
                            " 			effective_date = :P_EFFECTIVE_DATE " &
                            " 			, termination_date = :P_TERMINATION_DATE " &
                            " 		WHERE " &
                            " 			emp_aca_rep_sta_id = :P_EMP_ACA_REP_STA_ID ; " &
                            " 	END IF ; " &
                            " 	:P_MESSAGE := 'SUCCESS' ; " &
                            " EXCEPTION " &
                            " 	WHEN OTHERS THEN " &
                            " 		:P_MESSAGE := SQLERRM ; " &
                            " END ; "

                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = PtyID
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = GrpID
                If EmpACARepStaID = "" Then
                    cmd.Parameters.Add("P_EMP_ACA_REP_STA_ID", OracleType.Number, 10).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_EMP_ACA_REP_STA_ID", OracleType.Number, 10).Value = EmpACARepStaID
                End If
                If RepLocID = "" Then
                    cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = RepLocID
                End If
                cmd.Parameters.Add("P_ACA_REP_STA_ID", OracleType.Number, 10).Value = RepStaID
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = EffDate
                If TermDate = "" Then
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = TermDate
                End If
                message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                message.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(message)
                cmd.ExecuteNonQuery()
                message.Value = message.Value.ToString().Trim()
                If message.Value <> "SUCCESS" Then
                    retVal = message.Value
                End If
            End If

            If Mode = "DELETE" Then
                query = " DELETE FROM emp_aca_report_status WHERE emp_aca_rep_sta_id = " & EmpACARepStaID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            End If
        Catch ex As Exception
            retVal = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetACAList(ByVal PtyID As Int32, ByVal GrpID As Int32) As System.Collections.Generic.IList(Of ACAList)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daACA As New OracleDataAdapter
        Dim dsACA As New DataSet()
        Dim ACAList As New System.Collections.Generic.List(Of ACAList)
        Dim l_ACA As New ACAList
        Dim query As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ACA = New ACAList
            l_ACA.ErrMsg = "Session Expired"
            ACAList.Add(l_ACA)
            Return ACAList
        End If

        Try
            con.Open()
            query = " SELECT " &
                            " ears.emp_aca_rep_sta_id       EmpAcaRepStaID " &
                            " , ars.status_code             StatusCode " &
                            " , ars.aca_rep_sta_id          AcaRepStaID " &
                            " , ars.description             Description " &
                            " , rl.rep_loc_code             RepLocCode " &
                            " , rl.description              RepDescription " &
                            " , rl.rep_loc_id               RepLocID " &
                            " , ears.effective_date         EffDate " &
                            " , ears.termination_date       TermDate " &
                    " FROM " &
                            " emp_aca_report_status ears " &
                            " JOIN aca_report_status            ars       ON (ars.aca_rep_sta_id = ears.aca_rep_sta_id) " &
                            " LEFT JOIN reporting_locations     rl        ON (rl.rep_loc_id = ears.rep_loc_id) " &
                    " WHERE " &
                            " ears.pty_id =:P_PTY_ID " &
                            " AND ears.grp_id =:P_GRP_ID " &
                    " ORDER BY " &
                            " ears.effective_date desc, ears.termination_date desc "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number).Value = PtyID
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = GrpID

            daACA.SelectCommand = cmd
            daACA.Fill(dsACA)

            For Each drACA As DataRow In dsACA.Tables(0).Rows
                l_ACA = New ACAList
                l_ACA.EmpAcaRepStaID = drACA("EmpAcaRepStaID").ToString
                l_ACA.StatusCode = drACA("StatusCode").ToString
                l_ACA.AcaRepStaID = drACA("AcaRepStaID").ToString
                l_ACA.Description = drACA("Description").ToString
                l_ACA.RepLocCode = drACA("RepLocCode").ToString
                l_ACA.RepDescription = drACA("RepDescription").ToString
                If drACA("RepLocID") Is DBNull.Value Then
                    l_ACA.RepLocID = ""
                Else
                    l_ACA.RepLocID = drACA("RepLocID")
                End If
                If drACA("EffDate") Is DBNull.Value Then
                    l_ACA.EffDate = ""
                Else
                    l_ACA.EffDate = Format(drACA("EffDate"), "MM-dd-yyyy")
                End If
                If drACA("TermDate") Is DBNull.Value Then
                    l_ACA.TermDate = ""
                Else
                    l_ACA.TermDate = Format(drACA("TermDate"), "MM-dd-yyyy")
                End If
                l_ACA.ErrMsg = "SUCCESS"
                ACAList.Add(l_ACA)
            Next

        Catch ex As Exception
            l_ACA = New ACAList
            l_ACA.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ACAList.Add(l_ACA)
        Finally
            dsACA.Clear()
            daACA.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ACAList
    End Function

    Public Class ACAList
        Private _EmpAcaRepStaID As Int32
        Private _StatusCode As String
        Private _AcaRepStaID As Int32
        Private _Description As String
        Private _RepLocCode As String
        Private _RepDescription As String
        Private _RepLocID As String
        Private _EffDate As String
        Private _TermDate As String
        Private _ErrMsg As String

        Public Property EmpAcaRepStaID As Int32
            Get
                Return _EmpAcaRepStaID
            End Get
            Set(ByVal value As Int32)
                If Me._EmpAcaRepStaID <> value Then
                    Me._EmpAcaRepStaID = value
                End If
            End Set
        End Property

        Public Property StatusCode() As String
            Get
                Return Me._StatusCode
            End Get
            Set(ByVal value As String)
                If Me._StatusCode <> value Then
                    Me._StatusCode = value
                End If
            End Set
        End Property

        Public Property AcaRepStaID As Int32
            Get
                Return _AcaRepStaID
            End Get
            Set(ByVal value As Int32)
                If Me._AcaRepStaID <> value Then
                    Me._AcaRepStaID = value
                End If
            End Set
        End Property

        Public Property Description() As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
                End If
            End Set
        End Property

        Public Property RepLocCode() As String
            Get
                Return Me._RepLocCode
            End Get
            Set(ByVal value As String)
                If Me._RepLocCode <> value Then
                    Me._RepLocCode = value
                End If
            End Set
        End Property

        Public Property RepDescription() As String
            Get
                Return Me._RepDescription
            End Get
            Set(ByVal value As String)
                If Me._RepDescription <> value Then
                    Me._RepDescription = value
                End If
            End Set
        End Property

        Public Property RepLocID() As String
            Get
                Return _RepLocID
            End Get
            Set(ByVal value As String)
                If Me._RepLocID <> value Then
                    Me._RepLocID = value
                End If
            End Set
        End Property

        Public Property EffDate() As String
            Get
                Return Me._EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property

        Public Property TermDate() As String
            Get
                Return Me._TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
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

    '' Added by Santhi on 04-26-16 for ACA Status Button - End      

    'Added by Kavi - Dependents - Begin

    Protected Sub rgDependents_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDependents.PreRender
        If Request("Context") = "View" Then
            rgDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton").Visible = False
            TryCast(rgDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("InitInsertButton"), LinkButton).Text = "Dependents"
            TryCast(rgDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
            TryCast(rgDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
        End If
    End Sub

    Protected Sub rgDepPlanDetails_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDepPlanDetails.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgDepPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Plans"
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Style.Add("display", "none")
        End If
        rgDepPlanDetails.MasterTableView.GetColumn("PlanNum").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDepPlanDetails.MasterTableView.GetColumn("effective_date").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgDepPlanDetails.MasterTableView.GetColumn("termination_date").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgDepPlanDetails.MasterTableView.GetColumn("PlanEffDate").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgDepPlanDetails.MasterTableView.GetColumn("PlanTermDate").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgDepPlanDetails.MasterTableView.GetColumn("PlanDesc").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDepPlanDetails.MasterTableView.GetColumn("Eventcode").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDepPlanDetails.MasterTableView.GetColumn("EventDescription").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDepPlanDetails.MasterTableView.GetColumn("CREATED_BY").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDepPlanDetails.MasterTableView.GetColumn("creation_date").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgDepPlanDetails.MasterTableView.GetColumn("last_updated_by").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDepPlanDetails.MasterTableView.GetColumn("last_update_date").CurrentFilterFunction = GridKnownFunction.EqualTo
    End Sub

    Protected Sub rgDepNetworks_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDepNetworks.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgDepNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Networks"
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgDepAltKeys_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDepAltKeys.PreRender
        If Request("Context") = "View" Then
            rgDepAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton").Visible = False
            TryCast(rgDepAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).Text = "AltKeys"
            TryCast(rgDepAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
            TryCast(rgDepAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
        End If
    End Sub

    Protected Sub rgDepOtherCoverage_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDepOtherCoverage.PreRender
        If Request("Context") = "View" Then
            rgDepOtherCoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton").Visible = False
            TryCast(rgDepOtherCoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).Text = "Other Coverage"
            TryCast(rgDepOtherCoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
            TryCast(rgDepOtherCoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetDependents(ByVal sortExpression As String, ByVal ptyID As String) As System.Collections.Generic.IList(Of Dependents)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_sqlconnstr As New ConnString
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim DependentsList As New System.Collections.Generic.List(Of Dependents)
        Dim query As String = ""
        If HttpContext.Current.Session("username") Is Nothing Then
            Dim l_Dependents As New Dependents
            l_Dependents.ErrMsg = "Session Experied"
            l_Dependents.RowCount = 0
            DependentsList.Add(l_Dependents)
            Return DependentsList
        End If
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " birth_date ", sortExpression)

        Try
            con.Open()
            query = "SELECT * FROM ( " &
                                         " SELECT " &
                                                                                                 " q.* " &
                                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                        " FROM( " &
                                                        " SELECT " &
                                                                      "  pty.pty_id " &
                                                                      " , pty.fid_ssn " &
                                                                      " , pty.dep_id " &
                                                                      " , pty.first_name||'<br/>' ||'Pref: ' || pty.pref_first_name first_name " &
                                                                      " , pty.middle_initial " &
                                                                      " , pty.name ||'<br/>' ||'Pref: ' || pty.pref_last_name  name " &
                                                                      " , pty.suffix " &
                                                                      " , pty.dependent_ssn " &
                                                                      " , DECODE( pty.gender, 'M', 'Male', 'F', 'Female','') ||'<br/>' ||  'Id: ' || gi.code   gender" &
                                                                      " , pty.birth_date    birth_date" &
                                                                      " , pty.date_of_death " &
                                                                      " , pr.related_pty_id " &
                                                                      " , rt.rel_typ_id " &
                                                                      " , rt.rel_code " &
                                                                      " , backstage_pkg.get_backst_notes_cnt('PTY_ID',NULL,NULL,pty.pty_id ,NULL,NULL,NULL,'Y')   warnNotesCnt " &
                                                                      " , pty.member_id " &
                                                                      "  , DECODE( pr.code , NULL, NULL, pr.code || ' - ' || pr.description )  prn_desc " &
                                                            " FROM " &
                                                                      " parties                                   pty " &
                                                                      " JOIN party_relationships    pr    ON ( pr.related_pty_id = pty.pty_id ) " &
                                                                      " JOIN relationship_types     rt      ON ( rt.rel_typ_id = pr.rel_typ_id ) " &
                                                                      " LEFT JOIN pronouns pr ON (pty.prn_id = pr.prn_id)" &
                                                                      " LEFT JOIN gender_identities   gi ON (pty.gdr_idy_id = gi.gdr_idy_id)" &
                                                            " WHERE " &
                                                                        " pr.principal_pty_id= " & ptyID & " " &
                                                         ") q WHERE 1 = 1 " &
                                                   ")"

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                Dim l_Dependents As New Dependents
                l_Dependents.pty_id = dr("pty_id")
                l_Dependents.related_pty_id = dr("related_pty_id")
                l_Dependents.rel_typ_id = dr("rel_typ_id")
                l_Dependents.fid_ssn = dr("fid_ssn").ToString
                l_Dependents.rel_code = dr("rel_code").ToString
                l_Dependents.dep_id = dr("dep_id").ToString
                l_Dependents.first_name = dr("first_name").ToString
                l_Dependents.middle_initial = dr("middle_initial").ToString
                l_Dependents.name = dr("name").ToString
                l_Dependents.suffix = dr("suffix").ToString
                l_Dependents.dependent_ssn = dr("dependent_ssn").ToString
                l_Dependents.gender = dr("gender").ToString
                If dr("birth_date") IsNot DBNull.Value Then
                    l_Dependents.birth_date = Format(Convert.ToDateTime(dr("birth_date")), "MM-dd-yyyy")
                Else
                    l_Dependents.birth_date = ""
                End If

                If dr("date_of_death") IsNot DBNull.Value Then
                    l_Dependents.date_of_death = Format(Convert.ToDateTime(dr("date_of_death")), "MM-dd-yyyy")
                Else
                    l_Dependents.date_of_death = ""
                End If


                l_Dependents.RowCount = dr("rows_count").ToString
                l_Dependents.ErrMsg = "SUCCESS"
                l_Dependents.WarnNotesCnt = dr("warnNotesCnt").ToString
                l_Dependents.Member_ID = dr("member_id").ToString
                l_Dependents.prn_desc = dr("prn_desc").ToString
                DependentsList.Add(l_Dependents)
            Next
        Catch ex As Exception
            Dim l_Dependents As New Dependents
            l_Dependents.ErrMsg = ex.Message.Replace("""", "'")
            DependentsList.Add(l_Dependents)
        Finally
            da.Dispose()
            ds.Clear()
            con.Close()
            cmd.Dispose()
        End Try

        Return DependentsList
    End Function

    Public Class Dependents
        Private _pty_id As Int32
        Private _related_pty_id As Int32
        Private _rel_typ_id As Int32
        Private _rel_code As String
        Private _fid_ssn As String
        Private _dep_id As String
        Private _first_name As String
        Private _middle_initial As String
        Private _name As String
        Private _suffix As String
        Private _dependent_ssn As String
        Private _gender As String
        Private _birth_date As String
        Private _date_of_death As String
        Private _RowCount As String
        Private _ErrMsg As String
        Private _warnNotesCnt As String
        Private _member_id As String
        Private _prn_desc As String
        Private _pref_first_name As String
        Private _pref_last_name As String
        Private _gen_desc As String


        Public Property pty_id As Int32
            Get
                Return _pty_id
            End Get
            Set(ByVal value As Int32)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property related_pty_id As Int32
            Get
                Return _related_pty_id
            End Get
            Set(ByVal value As Int32)
                If Me._related_pty_id <> value Then
                    Me._related_pty_id = value
                End If
            End Set
        End Property

        Public Property rel_typ_id As Int32
            Get
                Return _rel_typ_id
            End Get
            Set(ByVal value As Int32)
                If Me._rel_typ_id <> value Then
                    Me._rel_typ_id = value
                End If
            End Set

        End Property
        Public Property rel_code As String
            Get
                Return _rel_code
            End Get
            Set(ByVal value As String)
                If Me._rel_code <> value Then
                    Me._rel_code = value
                End If
            End Set
        End Property

        Public Property fid_ssn As String
            Get
                Return _fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        Public Property dep_id As String
            Get
                Return _dep_id
            End Get
            Set(ByVal value As String)
                If Me._dep_id <> value Then
                    Me._dep_id = value
                End If
            End Set
        End Property

        Public Property first_name As String
            Get
                Return _first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property middle_initial As String
            Get
                Return _middle_initial
            End Get
            Set(ByVal value As String)
                If Me._middle_initial <> value Then
                    Me._middle_initial = value
                End If
            End Set
        End Property

        Public Property name As String
            Get
                Return _name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property suffix As String
            Get
                Return _suffix
            End Get
            Set(ByVal value As String)
                If Me._suffix <> value Then
                    Me._suffix = value
                End If
            End Set
        End Property

        Public Property dependent_ssn As String
            Get
                Return _dependent_ssn
            End Get
            Set(ByVal value As String)
                If Me._dependent_ssn <> value Then
                    Me._dependent_ssn = value
                End If
            End Set
        End Property

        Public Property gender As String
            Get
                Return _gender
            End Get
            Set(ByVal value As String)
                If Me._gender <> value Then
                    Me._gender = value
                End If
            End Set
        End Property

        Public Property birth_date As String
            Get
                Return _birth_date
            End Get
            Set(ByVal value As String)
                If Me._birth_date <> value Then
                    Me._birth_date = value
                End If
            End Set
        End Property

        Public Property date_of_death As String
            Get
                Return _date_of_death
            End Get
            Set(ByVal value As String)
                If Me._date_of_death <> value Then
                    Me._date_of_death = value
                End If
            End Set
        End Property

        Public Property RowCount() As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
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

        Public Property WarnNotesCnt() As Int32
            Get
                Return Me._warnNotesCnt
            End Get
            Set(ByVal value As Int32)
                If Me._warnNotesCnt <> value Then
                    Me._warnNotesCnt = value
                End If
            End Set
        End Property
        Public Property Member_ID() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property
        Public Property prn_desc() As String
            Get
                Return Me._prn_desc
            End Get
            Set(ByVal value As String)
                If Me._prn_desc <> value Then
                    Me._prn_desc = value
                End If
            End Set
        End Property
        Public Property pref_first_name() As String
            Get
                Return Me._pref_first_name
            End Get
            Set(ByVal value As String)
                If Me._pref_first_name <> value Then
                    Me._pref_first_name = value
                End If
            End Set
        End Property

        Public Property pref_last_name() As String
            Get
                Return Me._pref_last_name
            End Get
            Set(ByVal value As String)
                If Me._pref_last_name <> value Then
                    Me._pref_last_name = value
                End If
            End Set
        End Property

        Public Property gen_desc() As String
            Get
                Return Me._gen_desc
            End Get
            Set(ByVal value As String)
                If Me._gen_desc <> value Then
                    Me._gen_desc = value
                End If
            End Set
        End Property

    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function EditDependents(ByVal ptyID As String) As System.Collections.Generic.IList(Of Dependents)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_sqlconnstr As New ConnString
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim DependentsList As New System.Collections.Generic.List(Of Dependents)
        Dim query As String = ""
        If HttpContext.Current.Session("username") Is Nothing Then
            Dim l_Dependents As New Dependents
            l_Dependents.ErrMsg = "Session Experied"
            l_Dependents.RowCount = 0
            DependentsList.Add(l_Dependents)
        End If


        Try
            con.Open()
            query = String.Format(" SELECT " &
                                    "  pty.pty_id " &
                                    " , pty.fid_ssn " &
                                    " , pty.dep_id " &
                                    " , pty.first_name " &
                                    " , pty.middle_initial " &
                                    " , pty.name " &
                                    " , pty.suffix " &
                                    " , pty.dependent_ssn " &
                                    " , DECODE( pty.gender, 'M', 'Male', 'F', 'Female','')    gender" &
                                    " , pty.birth_date    birth_date" &
                                    " , pty.date_of_death " &
                                    " , pr.related_pty_id " &
                                    " , rt.rel_typ_id " &
                                    " , rt.rel_code " &
                                    " , pty.pref_first_name " &
                                    " , pty.pref_last_name " &
                                    " , DECODE( pr.code , NULL, '0', pr.code || ' - ' || pr.description )  prn_desc " &
                                    " , DECODE( gi.code, NULL, '0', gi.code || ' - ' || gi.description )  gen_desc " &
                        " FROM " &
                                    " parties                                   pty " &
                                    " JOIN party_relationships    pr    ON ( pr.related_pty_id = pty.pty_id ) " &
                                    " JOIN relationship_types     rt      ON ( rt.rel_typ_id = pr.rel_typ_id ) " &
                                    " LEFT JOIN pronouns pr ON (pty.prn_id = pr.prn_id)" &
                                    " LEFT JOIN gender_identities   gi ON (pty.gdr_idy_id = gi.gdr_idy_id)" &
            " WHERE " &
                                    " pty.pty_id= " & ptyID & " ")
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                Dim l_Dependents As New Dependents
                l_Dependents.pty_id = dr("pty_id")
                l_Dependents.related_pty_id = dr("related_pty_id")
                l_Dependents.fid_ssn = dr("fid_ssn").ToString
                l_Dependents.rel_code = dr("rel_code").ToString
                l_Dependents.dep_id = dr("dep_id").ToString
                l_Dependents.first_name = dr("first_name").ToString
                l_Dependents.middle_initial = dr("middle_initial").ToString
                l_Dependents.name = dr("name").ToString
                l_Dependents.suffix = dr("suffix").ToString
                l_Dependents.dependent_ssn = dr("dependent_ssn").ToString
                l_Dependents.gender = dr("gender").ToString
                If dr("birth_date") IsNot DBNull.Value Then
                    l_Dependents.birth_date = Format(Convert.ToDateTime(dr("birth_date")), "MM-dd-yyyy")
                Else
                    l_Dependents.birth_date = ""
                End If

                If dr("date_of_death") IsNot DBNull.Value Then
                    l_Dependents.date_of_death = Format(Convert.ToDateTime(dr("date_of_death")), "MM-dd-yyyy")
                Else
                    l_Dependents.date_of_death = ""
                End If
                l_Dependents.pref_first_name = dr("pref_first_name").ToString
                l_Dependents.pref_last_name = dr("pref_last_name").ToString
                l_Dependents.gen_desc = dr("gen_desc").ToString
                l_Dependents.prn_desc = dr("prn_desc").ToString


                l_Dependents.RowCount = ds.Tables(0).Rows.Count
                l_Dependents.ErrMsg = "SUCCESS"
                DependentsList.Add(l_Dependents)
            Next
        Catch ex As Exception
            Dim l_Dependents As New Dependents
            l_Dependents.ErrMsg = ex.Message.Replace("""", "'")
            DependentsList.Add(l_Dependents)
        Finally
            da.Dispose()
            ds.Clear()
            con.Close()
            cmd.Dispose()
        End Try

        Return DependentsList
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageDependents(ByVal Mode As String, ByVal EmpptyID As String, ByVal DepPtyId As String, ByVal Relation As String, ByVal fid_ssn As String, ByVal DepId As String, ByVal FirstName As String, ByVal MI As String, ByVal LastName As String, ByVal suffix As String, ByVal DepSSN As String, ByVal Gender As String, ByVal DOB As String, ByVal DOD As String, ByVal PrefFName As String, ByVal PrefLName As String, ByVal Pronoun As String, ByVal GenderIdty As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_sqlconnstr As New ConnString
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim ErrMsg, InsertPtyId As OracleParameter
        Dim Result As String = "SUCCESS"


        If HttpContext.Current.Session("username") Is Nothing Then
            Result = "Session Experied"
            Return Result
        End If

        Try
            con.Open()
            query = " DECLARE " &
                                    " l_dep_pty_id     NUMBER ; " &
                                    " l_member_id      VARCHAR2(12) ; " &
                                    " l_cnt            NUMBER ; " &
                                    " l_pnr_id                     NUMBER ; " &
                                    " l_gdr_idy_id	             NUMBER ; " &
                    " BEGIN " &
                    " IF :P_PRONOUN IS NOT NULL THEN" &
                    " SELECT prn_id INTO l_pnr_id FROM pronouns WHERE code = SUBSTR(:P_PRONOUN, 1, 2)  ;" &
                    " END IF;" &
                    " IF :P_GENDER_IDY IS NOT NULL THEN " &
                    " SELECT gdr_idy_Id INTO l_gdr_idy_id FROM gender_identities WHERE code = SUBSTR(:P_GENDER_IDY, 1, 2)  ;" &
                    " END IF;" &
                                    " IF :P_MODE = 'INSERT' THEN" &
                                            " SELECT cla_pty_seq.nextval INTO l_dep_pty_id FROM dual ; " &
                                            " SELECT member_id INTO l_member_id FROM parties WHERE pty_id = :P_PRINCIPAL_PTY_ID ; " &
                                            " /* -- Insert the party record */ " &
                                            " INSERT INTO " &
                                                    " parties ( " &
                                                            " pty_id " &
                                                            " , fid_ssn " &
                                                            " , dep_id " &
                                                            " , first_name " &
                                                            " , middle_initial " &
                                                            " , name " &
                                                            " , suffix " &
                                                            " , dependent_ssn " &
                                                            " , gender " &
                                                            " , birth_date " &
                                                            " , pty_num " &
                                                            " , marital_status " &
                                                            " , risk_pool_candidate " &
                                                            " , pty_type " &
                                                            " , date_of_death " &
                                                            " , member_id " &
                                                             " , pref_first_name " &
                                                              " , pref_last_name  " &
                                                               " , prn_id " &
                                                                " , gdr_idy_id " &
                                                            " ) " &
                                                    " VALUES ( " &
                                                            " l_dep_pty_id " &
                                                            "  , :P_FID_SSN " &
                                                            "  , :P_DEP_ID " &
                                                            "  , :P_FIRST_NAME " &
                                                            "  , :P_MIDDLE_INITIAL " &
                                                            "  , :P_NAME " &
                                                            "  , :P_SUFFIX " &
                                                            "  , :P_DEP_SSN " &
                                                            "  , :P_GENDER " &
                                                            "  , :P_BIRTH_DATE " &
                                                            "  , l_dep_pty_id " &
                                                            "  , 'UNKNOWN' " &
                                                            "  , 'N' " &
                                                            "  , 'PER' " &
                                                            "  , :P_DATE_OF_DEATH " &
                                                            "  , l_member_id " &
                                                            "  , :P_PREF_FIRST_NAME " &
                                                            "  , :P_PREF_LAST_NAME   " &
                                                            "  , l_pnr_id " &
                                                            "  , l_gdr_idy_id " &
                                                            "  ) ; " &
                                                    " :P_PTY_ID := l_dep_pty_id; " &
                                                    " /* -- Insert party usuage record  */ " &
                                                    " pty_pkg.insert_ins_pty_usage(l_dep_pty_id) ; " &
                                                                " /*  -- Create relationship record   */ " &
                                                    " pty_pkg.manage_relationship( :P_PRINCIPAL_PTY_ID " &
                                                                                "  , l_dep_pty_id " &
                                                                                "  , :P_REL_TYP_ID  ); " &
                                     " ELSIF :P_MODE = 'UPDATE' THEN " &
                                            " UPDATE " &
                                                        " parties " &
                                            " SET " &
                                                            " fid_ssn	       =  :P_FID_SSN " &
                                                            " , dep_id         =  :P_DEP_ID" &
                                                            " , first_name	   =  :P_FIRST_NAME " &
                                                            " , middle_initial =  :P_MIDDLE_INITIAL " &
                                                            " , name		   =  :P_NAME " &
                                                            " , suffix	       =  :P_SUFFIX " &
                                                            " , dependent_ssn  =  :P_DEP_SSN " &
                                                            " , gender	       =  :P_GENDER " &
                                                            " , birth_date	   =  :P_BIRTH_DATE " &
                                                            " , date_of_death  =  :P_DATE_OF_DEATH " &
                                                            " , pref_first_name = :P_PREF_FIRST_NAME " &
                                                            " , pref_last_name  = :P_PREF_LAST_NAME  " &
                                                            " , prn_id          = l_pnr_id    " &
                                                            " , gdr_idy_id      = l_gdr_idy_id " &
                                            " WHERE " &
                                                            " pty_id = :P_PTY_ID " &
                                            " RETURNING  " &
                                                            "  pty_id " &
                                                    " INTO " &
                                                            " l_dep_pty_id ; " &
                                                            " :P_PTY_ID := l_dep_pty_id; " &
                                                            " /* -- Post Update */ " &
                                                                " /* -- Create Relationship record */ " &
                                                            " pty_pkg.manage_relationship( :P_PRINCIPAL_PTY_ID " &
                                                                                "  , :P_PTY_ID" &
                                                                                "  , :P_REL_TYP_ID ); " &
                                            " ELSIF :P_MODE = 'DELETE' THEN " &
                                                        " /*  -- First check if the user has been setup with any plan */ " &
                                                        " SELECT  " &
                                                                    " COUNT(*) " &
                                                        " INTO  " &
                                                                    " l_cnt " &
                                                        " FROM " &
                                                                    " plan_participants " &
                                                        " WHERE " &
                                                                    " pty_id = :P_PTY_ID ; " &
                                                         " IF l_cnt > 0 THEN " &
                                                               " /* -- error out  */ " &
                                                               " :P_MESSAGE := 'Please remove this user from the plans' ; " &
                                                               " RETURN ; " &
                                                         " ELSE " &
                                                                " /*   -- Cascade delete the references */ " &
                                                                " /*  -- Party usage */ " &
                                                                " DELETE FROM " &
                                                                        " party_usages " &
                                                                " WHERE " &
                                                                        "  pty_id = :P_PTY_ID ; " &
                                                                " /* -- Relationships */ " &
                                                                " DELETE FROM " &
                                                                        " party_relationships " &
                                                                " WHERE " &
                                                                        "  related_pty_id = :P_PTY_ID ; " &
                                                                " DELETE FROM " &
                                                                        " parties " &
                                                                " WHERE  " &
                                                                        " pty_id = :P_PTY_ID ; " &
                                                        " END IF ; " &
                                           " END IF; " &
                                           " :P_MESSAGE := 'SUCCESS'; " &
                  " EXCEPTION " &
                                " WHEN OTHERS THEN " &
                                ":P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " &
                                " ROLLBACK ; " &
                       " END ; "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 250).Value = Mode
            cmd.Parameters.Add("P_REL_TYP_ID", OracleType.Number, 10).Value = IIf(Relation <> "", Relation, DBNull.Value)
            cmd.Parameters.Add("P_PRINCIPAL_PTY_ID", OracleType.Number, 10).Value = IIf(EmpptyID <> "", EmpptyID, DBNull.Value)
            cmd.Parameters.Add("P_FID_SSN", OracleType.VarChar, 12).Value = fid_ssn
            cmd.Parameters.Add("P_DEP_ID", OracleType.VarChar, 2).Value = DepId
            cmd.Parameters.Add("P_FIRST_NAME", OracleType.VarChar, 40).Value = FirstName
            cmd.Parameters.Add("P_MIDDLE_INITIAL", OracleType.VarChar, 10).Value = MI
            cmd.Parameters.Add("P_NAME", OracleType.VarChar, 40).Value = LastName
            cmd.Parameters.Add("P_SUFFIX", OracleType.VarChar, 4).Value = suffix
            cmd.Parameters.Add("P_DEP_SSN", OracleType.VarChar, 12).Value = DepSSN
            cmd.Parameters.Add("P_GENDER", OracleType.VarChar, 1).Value = Gender
            cmd.Parameters.Add("P_PREF_FIRST_NAME", OracleType.VarChar, 15).Value = PrefFName
            cmd.Parameters.Add("P_PREF_LAST_NAME", OracleType.VarChar, 30).Value = PrefLName
            If Pronoun = "Select" Then
                cmd.Parameters.Add("P_PRONOUN", OracleType.VarChar, 64).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_PRONOUN", OracleType.VarChar, 64).Value = Pronoun
            End If
            If GenderIdty = "Select" Then
                cmd.Parameters.Add("P_GENDER_IDY", OracleType.VarChar, 64).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_GENDER_IDY", OracleType.VarChar, 64).Value = GenderIdty
            End If
            If DOB <> "" Then
                cmd.Parameters.Add("P_BIRTH_DATE", OracleType.DateTime).Value = Convert.ToDateTime(DOB)
            Else
                cmd.Parameters.Add("P_BIRTH_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            If DOD <> "" Then
                cmd.Parameters.Add("P_DATE_OF_DEATH", OracleType.DateTime).Value = Convert.ToDateTime(DOD)
            Else
                cmd.Parameters.Add("P_DATE_OF_DEATH", OracleType.DateTime).Value = DBNull.Value
            End If
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            InsertPtyId = New OracleParameter("P_PTY_ID", OracleType.Char, 20)
            InsertPtyId.Direction = Data.ParameterDirection.InputOutput
            InsertPtyId.Value = IIf(DepPtyId <> "", DepPtyId, DBNull.Value)

            cmd.Parameters.Add(InsertPtyId)

            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            InsertPtyId.Value = InsertPtyId.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                If Mode <> "DELETE" Then
                    Result = "SUCCESS" + "|" + InsertPtyId.Value
                End If
            Else
                Result = "ERROR" + "|" + ErrMsg.Value
            End If
        Catch ex As Exception

            Result = "ERROR" + "|" + ex.Message.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return Result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageDepPlanParticipants(ByVal grp_ins_id As String, ByVal pty_id As String, ByVal plan_prt_xml As String, ByVal rel_typ_id As String, ByVal net_xml As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If


        Dim ErrMsg, dep_pln_prt_id, hasPostTermClms As OracleParameter
        Try
            con.Open()
            cmd = New OracleCommand("backst_enroll_pkg.mng_dep_pln_part", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_GRP_INS_ID", OracleType.Number, 10).Value = grp_ins_id
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = pty_id
            cmd.Parameters.Add("P_PLN_PRT_XML", OracleType.Clob).Value = IIf(plan_prt_xml = "", DBNull.Value, plan_prt_xml)
            cmd.Parameters.Add("P_REL_TYP_ID", OracleType.Number, 10).Value = rel_typ_id
            cmd.Parameters.Add("P_PRT_NET_XML", OracleType.Clob).Value = IIf(net_xml = "", DBNull.Value, net_xml)
            dep_pln_prt_id = New OracleParameter("P_PLN_PRT_ID", OracleType.Char, 500)
            dep_pln_prt_id.Direction = ParameterDirection.Output
            cmd.Parameters.Add(dep_pln_prt_id)
            hasPostTermClms = New OracleParameter("P_RUN_POST_CLM_RPT_FLAG", OracleType.Char, 2)     '' Added by Priyanka on 01-19-2018 to implement post claims report validation.
            hasPostTermClms.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(hasPostTermClms)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            dep_pln_prt_id.Value = dep_pln_prt_id.Value.ToString().Trim()
            hasPostTermClms.Value = hasPostTermClms.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value <> "SUCCESS" Then
                Return ErrMsg.Value.ToString.Replace("""", "'")
            End If
        Catch ex As Exception
            Return ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        If dep_pln_prt_id.Value.ToString <> "" Then
            Return "SUCCESS|" & dep_pln_prt_id.Value & "|" & hasPostTermClms.Value
        End If
        Return "SUCCESS||" & hasPostTermClms.Value
    End Function

    'Added by Kavi - Dependents - End         

    '' Added By karthik - Begin

    ''To save location in client side - Added by Karthik
    <WebMethod(EnableSession:=True)>
    Public Shared Function ManagePlanParticipants(ByVal grp_ins_id As String, ByVal pty_id As String, ByVal grp_id As String, ByVal cobra_flag As String, ByVal grp_has_tpa_cobra As String,
                                                  ByVal plan_prt_xml As String, ByVal loc_xml As String, ByVal net_xml As String, ByVal cov_xml As String) As String

        If HttpContext.Current.Session("userName") Is Nothing Then
            Return "Session Expired"
        End If


        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand

        Dim ErrMsg, pln_prt_id, hasPostTermClms As OracleParameter
        Try
            con.Open()
            cmd = New OracleCommand("backst_enroll_pkg.mng_plan_participant", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_GRP_INS_ID", OracleType.Number, 10).Value = grp_ins_id
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = pty_id
            If grp_id = "" Then
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = grp_id
            End If
            cmd.Parameters.Add("P_COBRA_FLAG", OracleType.VarChar).Value = cobra_flag
            cmd.Parameters.Add("P_GRP_HAS_TPA_COBRA", OracleType.VarChar).Value = grp_has_tpa_cobra
            cmd.Parameters.Add("P_PLN_PRT_XML", OracleType.Clob).Value = IIf(plan_prt_xml = "", DBNull.Value, plan_prt_xml)
            cmd.Parameters.Add("P_PRT_LOC_XML", OracleType.VarChar).Value = IIf(loc_xml = "", DBNull.Value, loc_xml)
            cmd.Parameters.Add("P_PRT_NET_XML", OracleType.VarChar).Value = IIf(net_xml = "", DBNull.Value, net_xml)
            cmd.Parameters.Add("P_PRT_COV_XML", OracleType.VarChar).Value = IIf(cov_xml = "", DBNull.Value, cov_xml)
            pln_prt_id = New OracleParameter("P_PLN_PRT_ID", OracleType.Char, 500)
            pln_prt_id.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pln_prt_id)
            hasPostTermClms = New OracleParameter("P_RUN_POST_CLM_RPT_FLAG", OracleType.Char, 2)     '' Added by Karthik on 12-21-2017 to implement post claims report validation.
            hasPostTermClms.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(hasPostTermClms)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            pln_prt_id.Value = pln_prt_id.Value.ToString().Trim()
            hasPostTermClms.Value = hasPostTermClms.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value <> "SUCCESS" Then
                Return ErrMsg.Value.ToString.Replace("""", "'")
            End If
        Catch ex As Exception
            Return ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        If pln_prt_id.Value.ToString <> "" Then
            Return "SUCCESS|" & pln_prt_id.Value & "|" & hasPostTermClms.Value
        End If
        Return "SUCCESS||" & hasPostTermClms.Value
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPlanParticipantList(ByVal PtyID As Int32, ByVal GrpInsID As Int32, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlnPrtList)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daPlnPrt As New OracleDataAdapter
        Dim dsPlnPrt As New DataSet()
        Dim PlnPrtList As New System.Collections.Generic.List(Of PlnPrtList)
        Dim l_PlnPrt As New PlnPrtList
        Dim query, filterExpressionVal As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_PlnPrt = New PlnPrtList
            l_PlnPrt.ErrMsg = "Session Expired"
            PlnPrtList.Add(l_PlnPrt)
            Return PlnPrtList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " effective_date DESC, termination_date	DESC, CobraAllowedPlnType DESC, PlnTypCode ", sortExp) & ", PlnPrtID DESC "

        For Each expression As GridFilterExpression In filterExplist
            If expression.FieldName = "effective_date" Or expression.FieldName = "termination_date" Or expression.FieldName = "PlanEffDate" Or expression.FieldName = "PlanTermDate" Or expression.FieldName = "creation_date" Or expression.FieldName = "last_update_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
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

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            query = " SELECT * FROM ( " &
                        " SELECT " &
                            " q.* " &
                            " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " &
                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                        " FROM ( " &
                            " SELECT " &
                                    " pp.pln_prt_id                                             PlnPrtID" &
                                    " , pp.effective_date                                       effective_date " &
                                    " , pp.termination_date                                     termination_date " &
                                    " , pp.created_by                                           CREATED_BY " &
                                    " , pp.creation_date                                        creation_date " &
                                    " , pp.last_updated_by                                      last_updated_by" &
                                    " , pp.last_update_date                                     last_update_date" &
                                    " , ete.enr_trm_evt_id                                      EnrTrmEvtID " &
                                    " , ete.event_code                                          Eventcode " &
                                    " , ete.description                                         EventDescription " &
                                    " , pln.pln_num                                             PlanNum " &
                                    " , pln.grand_fathered_plan_flag                            GranFatherFlag " &
                                    " , pln.effective_date                                      PlanEffDate " &
                                    " , pln.termination_date                                    PlanTermDate " &
                                    " , pln.description                                         PlanDesc " &
                                    " , pln.non_billable_flag                                   NonBillableFlag " &
                                    " , pln.rate_schedule_type                                  RateScheduleType " &
                                    " , ( SELECT pft.pln_fnd_typ_code FROM plan_funding_types  pft  WHERE pft.pln_fnd_id = pln.pln_fnd_id)        FundingTypeCode " &
                                    " , pt.pln_typ_id                                           PlnTypID " &
                                    " , pt.pln_typ_code                                         PlnTypCode " &
                                    " , pp.pln_id                                               PlnID " &
                                    " , (SELECT count(*) FROM cobra_allowed_plan_types capt WHERE capt.pln_typ_id = pt.pln_typ_id)  CobraAllowedPlnType " &
                            " FROM " &
                                    " plan_participants  pp " &
                                    " LEFT JOIN enroll_term_events   ete  ON  ( ete.enr_trm_evt_id = pp.enr_trm_evt_id) " &
                                    " JOIN plans                             pln      ON    ( pln.pln_id = pp.pln_id ) " &
                                    " JOIN plan_types                        pt ON  ( pt.pln_typ_id = pln.pln_typ_id ) " &
                            " WHERE " &
                                    " pp.pty_id = :P_PTY_ID AND pp.GRP_INS_ID = :P_GRP_INS_ID " &
                            " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_GRP_INS_ID", OracleType.Number).Value = GrpInsID
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number).Value = PtyID
            daPlnPrt.SelectCommand = cmd
            daPlnPrt.Fill(dsPlnPrt)

            For Each drPlnPrt As DataRow In dsPlnPrt.Tables(0).Rows
                l_PlnPrt = New PlnPrtList
                l_PlnPrt.PlnPrtID = drPlnPrt("PlnPrtID").ToString
                l_PlnPrt.EffDate = Format(drPlnPrt("effective_date"), "MM-dd-yyyy").ToString
                If Not drPlnPrt("termination_date") Is DBNull.Value Then
                    l_PlnPrt.TermDate = Format(drPlnPrt("termination_date"), "MM-dd-yyyy").ToString
                Else
                    l_PlnPrt.TermDate = " "
                End If
                l_PlnPrt.CreatedBy = drPlnPrt("CREATED_BY").ToString
                l_PlnPrt.CreationDate = Format(drPlnPrt("creation_date"), "MM-dd-yyyy").ToString
                l_PlnPrt.LastUpdatedBy = drPlnPrt("last_updated_by").ToString
                l_PlnPrt.LastUpdatedDate = Format(drPlnPrt("last_update_date"), "MM-dd-yyyy").ToString
                If Not drPlnPrt("EnrTrmEvtID") Is DBNull.Value Then
                    l_PlnPrt.EnrTrmEvtID = drPlnPrt("EnrTrmEvtID").ToString
                Else
                    l_PlnPrt.EnrTrmEvtID = " "
                End If
                If Not drPlnPrt("Eventcode") Is DBNull.Value Then
                    l_PlnPrt.EventCode = drPlnPrt("Eventcode").ToString
                Else
                    l_PlnPrt.EventCode = " "
                End If
                If Not drPlnPrt("EventDescription") Is DBNull.Value Then
                    l_PlnPrt.EventDesc = drPlnPrt("EventDescription").ToString
                Else
                    l_PlnPrt.EventDesc = " "
                End If
                l_PlnPrt.PlnNum = drPlnPrt("PlanNum").ToString
                l_PlnPrt.GranFatherFlag = drPlnPrt("GranFatherFlag").ToString
                l_PlnPrt.PlnEffDate = Format(drPlnPrt("PlanEffDate"), "MM-dd-yyyy").ToString
                l_PlnPrt.PlnTermDate = Format(drPlnPrt("PlanTermDate"), "MM-dd-yyyy").ToString
                l_PlnPrt.PlanDesc = drPlnPrt("PlanDesc").ToString
                l_PlnPrt.NonBillableFlag = drPlnPrt("NonBillableFlag").ToString
                l_PlnPrt.RateScheduleType = drPlnPrt("RateScheduleType").ToString
                l_PlnPrt.FundingTypeCode = drPlnPrt("FundingTypeCode").ToString
                l_PlnPrt.PlnTypID = drPlnPrt("PlnTypID").ToString
                l_PlnPrt.PlnTypCode = drPlnPrt("PlnTypCode").ToString
                l_PlnPrt.PlnID = drPlnPrt("PlnID").ToString
                l_PlnPrt.RowCount = drPlnPrt("rows_count").ToString
                l_PlnPrt.ErrMsg = "SUCCESS"
                PlnPrtList.Add(l_PlnPrt)
            Next
        Catch ex As Exception
            l_PlnPrt = New PlnPrtList
            l_PlnPrt.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PlnPrtList.Add(l_PlnPrt)
        Finally
            dsPlnPrt.Clear()
            daPlnPrt.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PlnPrtList
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCensusRepLoc(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlconnstr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        'matchStr = context("matchStr").ToString.ToUpper & "%"

        'If context("matchStr").ToString <> "" Then
        '    EnterKeyCond = String.Format("AND (lrl.rep_loc_code like '{0}' OR TRIM(lrl.location) like '{0}')", matchStr)
        'Else
        '    EnterKeyCond = ""
        'End If

        query = " SELECT 																		                                " &
                "	rl.rep_loc_id  			    cen_rep_loc_id   										                            " &
                " 	, rl.rep_loc_code		    rep_loc_code 										                            " &
                " 	, rl.parent_rep_loc_id	    parent_rep_loc_id             						                            " &
                " 	, rl.description    		description           								                            " &
                " 	, LEVEL             		rep_loc_level										                            " &
                 " 	, client_dept_flag          client_dept_flag										                        " &
                " FROM 																			                                " &
                "	reporting_locations 	rl 													                                " &
                " WHERE 																		                                " &
                "	rl.grp_id = " & context("grpID") & "                                                                       " &
                " CONNECT BY PRIOR 																                                " &
                " 	rl.rep_loc_id = rl.parent_rep_loc_id  										                                " &
                " START WITH 																	                                " &
                "	 rl.parent_rep_loc_id IS NULL   		                                                                    " &
                " ORDER BY 																		                                " &
                "	rep_loc_level 																                                " &
                "	, rep_loc_code 																                                " &
                "	, description																                                "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daCenLoc As New OracleDataAdapter(cmd)
        Dim dtCenLoc As New DataTable()

        Try
            con.Open()
            daCenLoc.Fill(dtCenLoc)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtCenLoc.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("rep_loc_code").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                itemData.Value = dtRow("cen_rep_loc_id").ToString()
                itemData.Attributes("client_dept_flag") = dtRow("client_dept_flag").ToString()
                'itemData.Attributes("rep_loc_code") = dtRow("rep_loc_code").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "ERROR"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtCenLoc.Dispose()
            daCenLoc.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetLocationList(ByVal PlnPartID As Int32) As System.Collections.Generic.IList(Of LocationList)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daLoc As New OracleDataAdapter
        Dim dsLoc As New DataSet()
        Dim LocList As New System.Collections.Generic.List(Of LocationList)
        Dim l_loc As New LocationList
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_loc = New LocationList
            l_loc.ErrMsg = "Session Expired"
            LocList.Add(l_loc)
            Return LocList
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            query = " SELECT " &
                            " prl.prt_loc_id                                             PrtLocID" &
                            " , TO_CHAR(prl.effective_date,'MM-dd-rrrr')                 EffDate " &
                            " , TO_CHAR(prl.termination_date,'MM-dd-rrrr')               TermDate " &
                            " , prl.created_by " &
                            " , prl.creation_date " &
                            " , prl.last_updated_by " &
                            " , prl.last_update_date " &
                            " , rl.rep_loc_code                                          RepLocCode " &
                            " , rlc.rep_loc_id                                           CenRepLocID " &
                            " , rlc.rep_loc_code                                          CensusLoc " &
                    " FROM " &
                            " part_reporting_locations      prl " &
                            " JOIN reporting_locations      rl     ON  ( rl.rep_loc_id = prl.rep_loc_id) " &
                            " LEFT JOIN reporting_locations rlc    ON  ( prl.census_rep_loc_id = rlc.rep_loc_id) " &
                    " WHERE " &
                            " prl.pln_prt_id = :P_PLN_PRT_ID " &
                    " ORDER BY " &
                            " prl.effective_date        DESC " &
                            " , prl.termination_date    DESC "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Number).Value = PlnPartID
            daLoc.SelectCommand = cmd
            daLoc.Fill(dsLoc)

            For Each drLoc As DataRow In dsLoc.Tables(0).Rows
                l_loc = New LocationList
                l_loc.PrtLocID = drLoc("PrtLocID").ToString
                l_loc.EffDate = drLoc("EffDate").ToString
                If Not drLoc("TermDate") Is DBNull.Value Then
                    l_loc.TermDate = drLoc("TermDate").ToString
                Else
                    l_loc.TermDate = " "
                End If
                l_loc.created_by = drLoc("created_by").ToString
                l_loc.creation_date = Format(drLoc("creation_date"), "MM-dd-yyyy")
                l_loc.last_updated_by = drLoc("last_updated_by").ToString
                l_loc.last_update_date = Format(drLoc("last_update_date"), "MM-dd-yyyy")
                l_loc.ReoLocCode = drLoc("RepLocCode").ToString
                l_loc.CensusLoc = drLoc("CensusLoc").ToString
                l_loc.CensusRepLocID = drLoc("CenRepLocID").ToString
                If Not drLoc("CensusLoc") Is DBNull.Value Then
                    l_loc.CensusLoc = drLoc("CensusLoc").ToString
                Else
                    l_loc.CensusLoc = " "
                End If
                l_loc.ErrMsg = "SUCCESS"
                LocList.Add(l_loc)
            Next
        Catch ex As Exception
            l_loc = New LocationList
            l_loc.ErrMsg = ex.Message.ToString.Replace("""", "'")
            LocList.Add(l_loc)
        Finally
            dsLoc.Clear()
            daLoc.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return LocList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetNetworkList(ByVal PlnPartID As Int32) As System.Collections.Generic.IList(Of NetworkList)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daNet As New OracleDataAdapter
        Dim dsNet As New DataSet()
        Dim NetList As New System.Collections.Generic.List(Of NetworkList)
        Dim l_net As New NetworkList
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_net = New NetworkList
            l_net.ErrMsg = "Session Expired"
            NetList.Add(l_net)
            Return NetList
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            query = " SELECT " &
                            " ppn.prt_net_id                                             PrtNetID" &
                            " , TO_CHAR(ppn.effective_date,'MM-dd-rrrr')                 EffDate " &
                            " , TO_CHAR(ppn.termination_date,'MM-dd-rrrr')               TermDate " &
                            " , ppn.created_by " &
                            " , ppn.creation_date " &
                            " , ppn.last_updated_by " &
                            " , ppn.last_update_date " &
                            " , pty.pty_num                                              Network " &
                    " FROM " &
                            " part_provider_networks        ppn " &
                            " JOIN plan_provider_networks   pln  ON  ( pln.pln_net_id = ppn.pln_net_id) " &
                            " JOIN parties                  pty  ON  ( pty.pty_id = pln.pty_id ) " &
                    " WHERE " &
                            " ppn.pln_prt_id = :P_PLN_PRT_ID " &
                    " ORDER BY " &
                            " ppn.effective_date        DESC " &
                            " , ppn.termination_date    DESC " &
                            " , ppn.prt_net_id          DESC "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Number).Value = PlnPartID
            daNet.SelectCommand = cmd
            daNet.Fill(dsNet)

            For Each drNet As DataRow In dsNet.Tables(0).Rows
                l_net = New NetworkList
                l_net.PrtNetID = drNet("PrtNetID").ToString
                l_net.EffDate = drNet("EffDate").ToString
                If Not drNet("TermDate") Is DBNull.Value Then
                    l_net.TermDate = drNet("TermDate").ToString
                Else
                    l_net.TermDate = " "
                End If
                l_net.created_by = drNet("created_by").ToString
                l_net.creation_date = Format(drNet("creation_date"), "MM-dd-yyyy")
                l_net.last_updated_by = drNet("last_updated_by").ToString
                l_net.last_update_date = Format(drNet("last_update_date"), "MM-dd-yyyy")
                l_net.Network = drNet("Network").ToString
                l_net.ErrMsg = "SUCCESS"
                NetList.Add(l_net)
            Next
        Catch ex As Exception
            l_net = New NetworkList
            l_net.ErrMsg = ex.Message.ToString.Replace("""", "'")
            NetList.Add(l_net)
        Finally
            dsNet.Clear()
            daNet.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return NetList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCoverageList(ByVal PlnPartID As Int32) As System.Collections.Generic.IList(Of CoverageList)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daCov As New OracleDataAdapter
        Dim dsCov As New DataSet()
        Dim CovList As New System.Collections.Generic.List(Of CoverageList)
        Dim l_cov As New CoverageList
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_cov = New CoverageList
            l_cov.ErrMsg = "Session Expired"
            CovList.Add(l_cov)
            Return CovList
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            query = " SELECT " &
                            " ppc.prt_cvg_id                                             PrtCvgID" &
                            " , TO_CHAR(ppc.effective_date,'MM-dd-rrrr')                 CvgEffDate " &
                            " , TO_CHAR(ppc.termination_date,'MM-dd-rrrr')               CvgTermDate " &
                            " , TO_CHAR(ppc.voluntary_volume,'999,999,999.99')           VolVolume " &
                            " , TO_CHAR(ppc.ancillary_rate,'999,999,999.99')             AnxRate " &
                            " , ppc.created_by                                           CreatedBy " &
                            " , TO_CHAR(ppc.creation_date,'MM-dd-rrrr')                  CreationDate " &
                            " , ppc.last_updated_by                                      LastUpdBy " &
                            " , TO_CHAR(ppc.last_update_date,'MM-dd-rrrr')               LastUpdDate " &
                            " , ppc.cvg_dependents                                       CvgDep " &
                            " , ct.cvg_typ_code                                          CvgTypCode " &
                    " FROM " &
                            " plan_participant_coverages    ppc " &
                            " JOIN plan_coverage_types      pct ON  ( pct.pln_cvg_id = ppc.pln_cvg_id) " &
                            " JOIN coverage_types           ct  ON  ( ct.cvg_typ_id = pct.cvg_typ_id ) " &
                    " WHERE " &
                            " ppc.pln_prt_id = :P_PLN_PRT_ID " &
                    " ORDER BY " &
                            " ppc.effective_date        DESC " &
                            " , ppc.termination_date    DESC "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Number).Value = PlnPartID
            daCov.SelectCommand = cmd
            daCov.Fill(dsCov)

            For Each drCov As DataRow In dsCov.Tables(0).Rows
                l_cov = New CoverageList
                l_cov.PrtCvgID = drCov("PrtCvgID").ToString
                l_cov.CvgEffDate = drCov("CvgEffDate").ToString
                If Not drCov("CvgTermDate") Is DBNull.Value Then
                    l_cov.CvgTermDate = drCov("CvgTermDate").ToString
                Else
                    l_cov.CvgTermDate = " "
                End If
                l_cov.VolVolume = drCov("VolVolume").ToString
                l_cov.AnxRate = drCov("AnxRate").ToString
                l_cov.CreatedBy = drCov("CreatedBy").ToString
                l_cov.CreationDate = drCov("CreationDate").ToString
                l_cov.LastUpdatedBy = drCov("LastUpdBy").ToString
                l_cov.LastUpdateDate = drCov("LastUpdDate").ToString
                l_cov.CvgDep = drCov("CvgDep").ToString
                l_cov.CvgTypCode = drCov("CvgTypCode").ToString
                l_cov.ErrMsg = "SUCCESS"
                CovList.Add(l_cov)
            Next
        Catch ex As Exception
            l_cov = New CoverageList
            l_cov.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CovList.Add(l_cov)
        Finally
            dsCov.Clear()
            daCov.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CovList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetVolDepList(ByVal PrtCvgID As Int32) As System.Collections.Generic.IList(Of VolDepList)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daVolDep As New OracleDataAdapter
        Dim dsVolDep As New DataSet()
        Dim VolDepList As New System.Collections.Generic.List(Of VolDepList)
        Dim l_vol_dep As New VolDepList
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_vol_dep = New VolDepList
            l_vol_dep.ErrMsg = "Session Expired"
            VolDepList.Add(l_vol_dep)
            Return VolDepList
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            query = " SELECT " &
                            " vdc.vol_dep_cvg_id                            VolDepCvgID" &
                            " , vdc.prt_cvg_id                              PrtCvgID " &
                            " , vdc.pln_cvg_id                              PlnCvgID " &
                            " , ct.cvg_typ_code                             CvgTypCode " &
                            " , vdc.vol_relationship                        VolRel " &
                            " , TO_CHAR(vdc.vol_birth_date,'MM-dd-rrrr')    BirthDate " &
                            " , TO_CHAR(vdc.vol_volume,'999,999,999.99')    VolVolume " &
                    " FROM " &
                            " voluntary_dep_coverages       vdc " &
                            " JOIN plan_coverage_types      pct  ON  (pct.pln_cvg_id = vdc.pln_cvg_id) " &
                            " JOIN coverage_types           ct   ON  (ct.cvg_typ_id=pct.cvg_typ_id) " &
                    " WHERE " &
                            " vdc.prt_cvg_id = :P_PRT_CVG_ID "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PRT_CVG_ID", OracleType.Number).Value = PrtCvgID
            daVolDep.SelectCommand = cmd
            daVolDep.Fill(dsVolDep)

            For Each drVolDep As DataRow In dsVolDep.Tables(0).Rows
                l_vol_dep = New VolDepList
                l_vol_dep.VolDepCovID = drVolDep("VolDepCvgID").ToString
                l_vol_dep.PrtCvgID = drVolDep("PrtCvgID").ToString
                l_vol_dep.PlnCvgID = drVolDep("PlnCvgID").ToString
                l_vol_dep.CvgTypCode = drVolDep("CvgTypCode").ToString
                l_vol_dep.VolRel = drVolDep("VolRel").ToString
                l_vol_dep.BirthDate = drVolDep("BirthDate").ToString
                l_vol_dep.VolVolume = drVolDep("VolVolume").ToString
                l_vol_dep.ErrMsg = "SUCCESS"
                VolDepList.Add(l_vol_dep)
            Next
        Catch ex As Exception
            l_vol_dep = New VolDepList
            l_vol_dep.ErrMsg = ex.Message.ToString.Replace("""", "'")
            VolDepList.Add(l_vol_dep)
        Finally
            dsVolDep.Clear()
            daVolDep.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return VolDepList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageVolDep(ByVal VolDepCvgID As String, ByVal PrtCvgID As String, ByVal PlnCvgID As String, ByVal VolRel As String, ByVal BirthDate As String, ByVal VolVolume As String, ByVal LastItemFlag As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String
        Dim ErrMsg As OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            If VolDepCvgID = "" Then
                query = " BEGIN " &
                                " INSERT INTO voluntary_dep_coverages (vol_relationship, vol_birth_date, vol_volume, prt_cvg_id, pln_cvg_id) " &
                                " VALUES (:P_VOL_REL, :P_BIRTH_DATE, :P_VOL_VOLUME, :P_PRT_CVG_ID, :P_PLN_CVG_ID) ; " &
                                " :P_MESSAGE := 'SUCCESS'; " &
                        " EXCEPTION " &
                                " WHEN OTHERS THEN " &
                                    " :P_MESSAGE := SQLERRM; " &
                        " END ; "

                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_VOL_REL", OracleType.VarChar).Value = VolRel
                cmd.Parameters.Add("P_BIRTH_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(BirthDate), "dd-MMM-yy")
                cmd.Parameters.Add("P_VOL_VOLUME", OracleType.Number).Value = VolVolume
                cmd.Parameters.Add("P_PRT_CVG_ID", OracleType.VarChar).Value = PrtCvgID
                cmd.Parameters.Add("P_PLN_CVG_ID", OracleType.VarChar).Value = PlnCvgID
            Else
                query = " BEGIN " &
                                " DELETE FROM voluntary_dep_coverages vdc WHERE vdc.vol_dep_cvg_id = :P_VOL_DEP_CVG_ID ; " &
                                " :P_MESSAGE := 'SUCCESS'; " &
                        " EXCEPTION " &
                                " WHEN OTHERS THEN " &
                                    " :P_MESSAGE := SQLERRM; " &
                        " END ; "

                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_VOL_DEP_CVG_ID", OracleType.Number).Value = VolDepCvgID
            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                Return "ERROR|" + ErrMsg.Value
            End If

        Catch ex As Exception
            Return "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return "SUCCESS|" + LastItemFlag + "|" + PrtCvgID
    End Function

    <WebMethod()>
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.DoesNotContain
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.StartsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EndsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <='{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.Between
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <='{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.NotBetween
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.IsEmpty
                filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.NotIsEmpty
                filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.IsNull
                filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                Exit Select
            Case GridKnownFunction.NotIsNull
                filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                Exit Select
        End Select
        Return New String(filterExpressionVal)
    End Function

    Public Class PlnPrtList
        Private _PlnPrtID As Int32
        Private _EffDate As String
        Private _TermDate As String
        Private _CreatedBy As String
        Private _CreationDate As String
        Private _LastUpdatedBy As String
        Private _LastUpdatedDate As String
        Private _EnrTrmEvtID As String
        Private _EventCode As String
        Private _EventDesc As String
        Private _PlnNum As String
        Private _GranFatherFlag As String
        Private _PlnEffDate As String
        Private _PlnTermDate As String
        Private _PlanDesc As String
        Private _NonBillableFlag As String
        Private _RateScheduleType As String
        Private _FundingTypeCode As String
        Private _PlnTypID As Int32
        Private _PlnTypCode As String
        Private _PlnID As Int32
        Private _RowCount As Int32
        Private _errMsg As String

        Public Property PlnPrtID As Int32
            Get
                Return _PlnPrtID
            End Get
            Set(ByVal value As Int32)
                If Me._PlnPrtID <> value Then
                    Me._PlnPrtID = value
                End If
            End Set
        End Property

        Public Property EffDate() As String
            Get
                Return Me._EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property

        Public Property TermDate() As String
            Get
                Return Me._TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
                End If
            End Set
        End Property

        Public Property CreatedBy() As String
            Get
                Return Me._CreatedBy
            End Get
            Set(ByVal value As String)
                If Me._CreatedBy <> value Then
                    Me._CreatedBy = value
                End If
            End Set
        End Property

        Public Property CreationDate() As String
            Get
                Return Me._CreationDate
            End Get
            Set(ByVal value As String)
                If Me._CreationDate <> value Then
                    Me._CreationDate = value
                End If
            End Set
        End Property

        Public Property LastUpdatedBy() As String
            Get
                Return Me._LastUpdatedBy
            End Get
            Set(ByVal value As String)
                If Me._LastUpdatedBy <> value Then
                    Me._LastUpdatedBy = value
                End If
            End Set
        End Property

        Public Property LastUpdatedDate() As String
            Get
                Return Me._LastUpdatedDate
            End Get
            Set(ByVal value As String)
                If Me._LastUpdatedDate <> value Then
                    Me._LastUpdatedDate = value
                End If
            End Set
        End Property

        Public Property EnrTrmEvtID As String
            Get
                Return _EnrTrmEvtID
            End Get
            Set(ByVal value As String)
                If Me._EnrTrmEvtID <> value Then
                    Me._EnrTrmEvtID = value
                End If
            End Set
        End Property

        Public Property EventCode() As String
            Get
                Return Me._EventCode
            End Get
            Set(ByVal value As String)
                If Me._EventCode <> value Then
                    Me._EventCode = value
                End If
            End Set
        End Property

        Public Property EventDesc() As String
            Get
                Return Me._EventDesc
            End Get
            Set(ByVal value As String)
                If Me._EventDesc <> value Then
                    Me._EventDesc = value
                End If
            End Set
        End Property

        Public Property PlnNum() As String
            Get
                Return Me._PlnNum
            End Get
            Set(ByVal value As String)
                If Me._PlnNum <> value Then
                    Me._PlnNum = value
                End If
            End Set
        End Property

        Public Property GranFatherFlag() As String
            Get
                Return Me._GranFatherFlag
            End Get
            Set(ByVal value As String)
                If Me._GranFatherFlag <> value Then
                    Me._GranFatherFlag = value
                End If
            End Set
        End Property

        Public Property PlnEffDate() As String
            Get
                Return Me._PlnEffDate
            End Get
            Set(ByVal value As String)
                If Me._PlnEffDate <> value Then
                    Me._PlnEffDate = value
                End If
            End Set
        End Property

        Public Property PlnTermDate() As String
            Get
                Return Me._PlnTermDate
            End Get
            Set(ByVal value As String)
                If Me._PlnTermDate <> value Then
                    Me._PlnTermDate = value
                End If
            End Set
        End Property

        Public Property PlanDesc() As String
            Get
                Return Me._PlanDesc
            End Get
            Set(ByVal value As String)
                If Me._PlanDesc <> value Then
                    Me._PlanDesc = value
                End If
            End Set
        End Property

        Public Property NonBillableFlag() As String
            Get
                Return Me._NonBillableFlag
            End Get
            Set(ByVal value As String)
                If Me._NonBillableFlag <> value Then
                    Me._NonBillableFlag = value
                End If
            End Set
        End Property

        Public Property RateScheduleType() As String
            Get
                Return Me._RateScheduleType
            End Get
            Set(ByVal value As String)
                If Me._RateScheduleType <> value Then
                    Me._RateScheduleType = value
                End If
            End Set
        End Property

        Public Property FundingTypeCode() As String
            Get
                Return Me._FundingTypeCode
            End Get
            Set(ByVal value As String)
                If Me._FundingTypeCode <> value Then
                    Me._FundingTypeCode = value
                End If
            End Set
        End Property

        Public Property PlnTypID As Int32
            Get
                Return _PlnTypID
            End Get
            Set(ByVal value As Int32)
                If Me._PlnTypID <> value Then
                    Me._PlnTypID = value
                End If
            End Set
        End Property

        Public Property PlnTypCode() As String
            Get
                Return Me._PlnTypCode
            End Get
            Set(ByVal value As String)
                If Me._PlnTypCode <> value Then
                    Me._PlnTypCode = value
                End If
            End Set
        End Property

        Public Property PlnID As Int32
            Get
                Return _PlnID
            End Get
            Set(ByVal value As Int32)
                If Me._PlnID <> value Then
                    Me._PlnID = value
                End If
            End Set
        End Property

        Public Property RowCount() As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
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

    Public Class LocationList
        Private _PrtLocID As Int32
        Private _EffDate As String
        Private _TermDate As String
        Private _ReoLocCode As String
        Private _CensusLoc As String
        Private _CensusRepLocID As String
        Private _errMsg As String
        Private _created_by As String
        Private _creation_date As String
        Private _last_updated_by As String
        Private _last_update_date As String
        Public Property PrtLocID As Int32
            Get
                Return _PrtLocID
            End Get
            Set(ByVal value As Int32)
                If Me._PrtLocID <> value Then
                    Me._PrtLocID = value
                End If
            End Set
        End Property
        Public Property CensusRepLocID As String
            Get
                Return _CensusRepLocID
            End Get
            Set(ByVal value As String)
                If Me._CensusRepLocID <> value Then
                    Me._CensusRepLocID = value
                End If
            End Set
        End Property

        Public Property EffDate() As String
            Get
                Return Me._EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property

        Public Property TermDate() As String
            Get
                Return Me._TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
                End If
            End Set
        End Property
        Public Property created_by() As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If Me._created_by <> value Then
                    Me._created_by = value
                End If
            End Set
        End Property
        Public Property creation_date() As String
            Get
                Return Me._creation_date
            End Get
            Set(ByVal value As String)
                If Me._creation_date <> value Then
                    Me._creation_date = value
                End If
            End Set
        End Property
        Public Property last_updated_by() As String
            Get
                Return Me._last_updated_by
            End Get
            Set(ByVal value As String)
                If Me._last_updated_by <> value Then
                    Me._last_updated_by = value
                End If
            End Set
        End Property
        Public Property last_update_date() As String
            Get
                Return Me._last_update_date
            End Get
            Set(ByVal value As String)
                If Me._last_update_date <> value Then
                    Me._last_update_date = value
                End If
            End Set
        End Property
        Public Property CensusLoc() As String
            Get
                Return Me._CensusLoc
            End Get
            Set(ByVal value As String)
                If Me._CensusLoc <> value Then
                    Me._CensusLoc = value
                End If
            End Set
        End Property
        Public Property ReoLocCode() As String
            Get
                Return Me._ReoLocCode
            End Get
            Set(ByVal value As String)
                If Me._ReoLocCode <> value Then
                    Me._ReoLocCode = value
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

    Public Class NetworkList
        Private _PrtNetID As Int32
        Private _EffDate As String
        Private _TermDate As String
        Private _Network As String
        Private _created_by As String
        Private _creation_date As String
        Private _last_updated_by As String
        Private _last_update_date As String
        Private _errMsg As String

        Public Property PrtNetID As Int32
            Get
                Return _PrtNetID
            End Get
            Set(ByVal value As Int32)
                If Me._PrtNetID <> value Then
                    Me._PrtNetID = value
                End If
            End Set
        End Property

        Public Property EffDate() As String
            Get
                Return Me._EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property

        Public Property TermDate() As String
            Get
                Return Me._TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
                End If
            End Set
        End Property
        Public Property created_by() As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If Me._created_by <> value Then
                    Me._created_by = value
                End If
            End Set
        End Property
        Public Property creation_date() As String
            Get
                Return Me._creation_date
            End Get
            Set(ByVal value As String)
                If Me._creation_date <> value Then
                    Me._creation_date = value
                End If
            End Set
        End Property
        Public Property last_updated_by() As String
            Get
                Return Me._last_updated_by
            End Get
            Set(ByVal value As String)
                If Me._last_updated_by <> value Then
                    Me._last_updated_by = value
                End If
            End Set
        End Property
        Public Property last_update_date() As String
            Get
                Return Me._last_update_date
            End Get
            Set(ByVal value As String)
                If Me._last_update_date <> value Then
                    Me._last_update_date = value
                End If
            End Set
        End Property

        Public Property Network() As String
            Get
                Return Me._Network
            End Get
            Set(ByVal value As String)
                If Me._Network <> value Then
                    Me._Network = value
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

    Public Class CoverageList
        Private _PrtCvgID As Int32
        Private _CvgEffDate As String
        Private _CvgTermDate As String
        Private _VolVolume As String
        Private _AnxRate As String
        Private _CreatedBy As String
        Private _CreationDate As String
        Private _LastUpdatedBy As String
        Private _LastUpdateDate As String
        Private _CvgDep As String
        Private _CvgTypCode As String
        Private _errMsg As String

        Public Property PrtCvgID As Int32
            Get
                Return _PrtCvgID
            End Get
            Set(ByVal value As Int32)
                If Me._PrtCvgID <> value Then
                    Me._PrtCvgID = value
                End If
            End Set
        End Property

        Public Property CvgEffDate() As String
            Get
                Return Me._CvgEffDate
            End Get
            Set(ByVal value As String)
                If Me._CvgEffDate <> value Then
                    Me._CvgEffDate = value
                End If
            End Set
        End Property

        Public Property CvgTermDate() As String
            Get
                Return Me._CvgTermDate
            End Get
            Set(ByVal value As String)
                If Me._CvgTermDate <> value Then
                    Me._CvgTermDate = value
                End If
            End Set
        End Property

        Public Property VolVolume() As String
            Get
                Return Me._VolVolume
            End Get
            Set(ByVal value As String)
                If Me._VolVolume <> value Then
                    Me._VolVolume = value
                End If
            End Set
        End Property

        Public Property AnxRate() As String
            Get
                Return Me._AnxRate
            End Get
            Set(ByVal value As String)
                If Me._AnxRate <> value Then
                    Me._AnxRate = value
                End If
            End Set
        End Property

        Public Property CreatedBy() As String
            Get
                Return Me._CreatedBy
            End Get
            Set(ByVal value As String)
                If Me._CreatedBy <> value Then
                    Me._CreatedBy = value
                End If
            End Set
        End Property

        Public Property CreationDate() As String
            Get
                Return Me._CreationDate
            End Get
            Set(ByVal value As String)
                If Me._CreationDate <> value Then
                    Me._CreationDate = value
                End If
            End Set
        End Property

        Public Property LastUpdatedBy() As String
            Get
                Return Me._LastUpdatedBy
            End Get
            Set(ByVal value As String)
                If Me._LastUpdatedBy <> value Then
                    Me._LastUpdatedBy = value
                End If
            End Set
        End Property

        Public Property LastUpdateDate() As String
            Get
                Return Me._LastUpdateDate
            End Get
            Set(ByVal value As String)
                If Me._LastUpdateDate <> value Then
                    Me._LastUpdateDate = value
                End If
            End Set
        End Property

        Public Property CvgDep() As String
            Get
                Return Me._CvgDep
            End Get
            Set(ByVal value As String)
                If Me._CvgDep <> value Then
                    Me._CvgDep = value
                End If
            End Set
        End Property

        Public Property CvgTypCode() As String
            Get
                Return Me._CvgTypCode
            End Get
            Set(ByVal value As String)
                If Me._CvgTypCode <> value Then
                    Me._CvgTypCode = value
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

    Public Class VolDepList
        Private _VolDepCovID As Int32
        Private _PrtCvgID As Int32
        Private _PlnCvgID As Int32
        Private _CvgTypCode As String
        Private _VolRel As String
        Private _BirthDate As String
        Private _VolVolume As String
        Private _errMsg As String

        Public Property VolDepCovID As Int32
            Get
                Return _VolDepCovID
            End Get
            Set(ByVal value As Int32)
                If Me._VolDepCovID <> value Then
                    Me._VolDepCovID = value
                End If
            End Set
        End Property

        Public Property PrtCvgID As Int32
            Get
                Return _PrtCvgID
            End Get
            Set(ByVal value As Int32)
                If Me._PrtCvgID <> value Then
                    Me._PrtCvgID = value
                End If
            End Set
        End Property

        Public Property PlnCvgID As Int32
            Get
                Return _PlnCvgID
            End Get
            Set(ByVal value As Int32)
                If Me._PlnCvgID <> value Then
                    Me._PlnCvgID = value
                End If
            End Set
        End Property

        Public Property CvgTypCode As String
            Get
                Return Me._CvgTypCode
            End Get
            Set(ByVal value As String)
                If Me._CvgTypCode <> value Then
                    Me._CvgTypCode = value
                End If
            End Set
        End Property

        Public Property VolRel As String
            Get
                Return Me._VolRel
            End Get
            Set(ByVal value As String)
                If Me._VolRel <> value Then
                    Me._VolRel = value
                End If
            End Set
        End Property

        Public Property BirthDate As String
            Get
                Return Me._BirthDate
            End Get
            Set(ByVal value As String)
                If Me._BirthDate <> value Then
                    Me._BirthDate = value
                End If
            End Set
        End Property

        Public Property VolVolume As String
            Get
                Return Me._VolVolume
            End Get
            Set(ByVal value As String)
                If Me._VolVolume <> value Then
                    Me._VolVolume = value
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

    '' Added By karthik - End

    ''Added Vijayalakshmi-18-04-16-Address Tab-Begin

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAddress(ByVal SortExpression As String, ByVal ptyID As String, ByVal addID As String, ByVal mode As String) As System.Collections.Generic.IList(Of Address)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAddress As New OracleDataAdapter
        Dim dsAddress As New DataSet
        Dim Address As New Address
        Dim query As String = String.Empty
        Dim AddressList As New System.Collections.Generic.List(Of Address)

        If HttpContext.Current.Session("username") Is Nothing Then
            Address = New Address
            Address.ErrMsg = "Session Expired"
            AddressList.Add(Address)
        End If

        SortExpression = " ORDER BY " & If(SortExpression = String.Empty, " activeFlag desc, effective_date desc, termination_date desc ", SortExpression)

        Try
            con.Open()
            If mode = "Select" Then

                query = "SELECT * FROM ( " &
                                                            "SELECT " &
                                                                            " q.* " &
                                                                                " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " &
                                                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                             "FROM ( " &
                                                                            " SELECT " &
                                                                                         "   add_id                                      addID " &
                                                                                         " , adt.add_type_code                          addTypeCode " &
                                                                                         " , adr.add_type_id                            addTypID" &
                                                                                         " , address_1                                  address_1 " &
                                                                                         " , address_2                                  address_2 " &
                                                                                         " , city                                       city" &
                                                                                         " , state                                      state" &
                                                                                         " , zip                                        zip" &
                                                                                         " , effective_date                             effective_date" &
                                                                                         " , active_flag                                activeFlag" &
                                                                                         " , effective_date                             effectivaDate" &
                                                                                         " , termination_date                           terminationDate " &
                                                                                         " , termination_date                           termination_date" &
                                                                                 " FROM " &
                                                                                         " addresses		adr " &
                                                                                         " JOIN address_types	adt	ON (adt.add_type_id = adr.add_type_id) " &
                                                                                  " WHERE " &
                                                                                         " pty_id = " & ptyID &
                                                                 " ) q  WHERE  1 = 1 " &
                                    " ) "
            ElseIf mode = "Edit" Then

                query = "SELECT * FROM ( " &
                                                           "SELECT " &
                                                                           " q.* " &
                                                                               " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " &
                                                                               " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                            "FROM ( " &
                                                                           " SELECT " &
                                                                                        "   add_id                                     addID " &
                                                                                        " , adt.add_type_code                          addTypeCode " &
                                                                                        " , adr.add_type_id                                addTypID" &
                                                                                        " , address_1                                  address_1 " &
                                                                                        " , address_2                                  address_2 " &
                                                                                        " , city                                       city" &
                                                                                        " , state                                      state" &
                                                                                        " , zip                                        zip" &
                                                                                        " , effective_date                             effective_date" &
                                                                                        " , active_flag                                activeFlag" &
                                                                                        " , effective_date                             effectivaDate" &
                                                                                        " , termination_date                           terminationDate " &
                                                                                        " , termination_date                           termination_date" &
                                                                                " FROM " &
                                                                                        " addresses		adr " &
                                                                                        " JOIN address_types	adt	ON (adt.add_type_id = adr.add_type_id) " &
                                                                                 " WHERE " &
                                                                                        " add_id = " & addID &
                                                                " ) q  WHERE  1 = 1 " &
                                   " ) "
            End If


            cmd = New OracleCommand(query, con)
            daAddress.SelectCommand = cmd
            daAddress.Fill(dsAddress)

            For Each dr As DataRow In dsAddress.Tables(0).Rows
                Address = New Address
                Address.addTypeCode = dr("addTypeCode").ToString
                Address.addID = dr("addID").ToString
                Address.addTypID = dr("addTypID").ToString
                Address.address_1 = dr("address_1").ToString
                Address.address_2 = dr("address_2").ToString
                Address.city = dr("city").ToString
                Address.state = dr("state").ToString
                Address.zip = dr("zip").ToString
                If dr("effectivaDate").ToString <> "" Then
                    Address.effectivaDate = Format(dr("effectivaDate"), "MM-dd-yyyy")
                End If
                If dr("terminationDate").ToString <> "" Then
                    Address.terminationDate = Format(dr("terminationDate"), "MM-dd-yyyy")
                End If
                Address.activeFlag = dr("activeFlag").ToString
                Address.ErrMsg = "SUCCESS"
                AddressList.Add(Address)
            Next
        Catch ex As Exception
            Address = New Address
            Address.ErrMsg = ex.Message.Replace("""", "'")
            AddressList.Add(Address)
        Finally
            dsAddress.Clear()
            daAddress.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AddressList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAddressType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " &
                             "   adt.add_type_id " &
                             " , adt.add_type_code " &
                " FROM " &
                            " address_types adt " &
                " ORDER BY " &
                            " adt.add_type_code"

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daAddrType As New OracleDataAdapter(cmd)
        Dim dtAddrType As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daAddrType.Fill(dtAddrType)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtAddrType.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("add_type_id").ToString()
                itemData.Text = dtRow("add_type_code").ToString()
                itemData.Attributes("add_type_code") = dtRow("add_type_code").ToString()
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
            dtAddrType.Dispose()
            daAddrType.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function AddressSave(ByVal addressType As String, ByVal addressID As String, ByVal addressTypID As String, ByVal address1 As String, ByVal address2 As String, ByVal city As String, ByVal state As String, ByVal zip As String, ByVal effectivaDate As String, ByVal terminationDate As String, ByVal activeFlag As String, ByVal ptyID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, AddID As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            If addressType = "Insert" Then
                query = " BEGIN " &
                                    " 	INSERT INTO " &
                                    " 		addresses ( " &
                                    " 			add_type_id " &
                                    " 			, address_1 " &
                                    " 			, address_2 " &
                                    " 			, city " &
                                    " 			, state " &
                                    " 			, zip " &
                                    " 			, effective_date " &
                                    " 			, termination_date " &
                                    " 			, active_flag " &
                                    " 			, pty_id " &
                                    " 			) " &
                                    " 		VALUES ( " &
                                    " 			:P_ADD_TYPE_ID " &
                                    " 			, :P_ADDRESS_1 " &
                                    " 			, :P_ADDRESS_2 " &
                                    " 			, :P_CITY " &
                                    " 			, :P_STATE " &
                                    " 			, :P_ZIP " &
                                    " 			, :P_EFFECTIVE_DATE " &
                                    " 			, :P_TERMINATION_DATE " &
                                    " 			, :P_ACTIVE_FLAG " &
                                    " 			, :P_PTY_ID " &
                                    " 			) " &
                                    " 		RETURNING  " &
                                    " 			add_id  " &
                                    " 		INTO " &
                                    " 			:P_ADD_ID ; " &
                                    "  " &
                                    " 		:P_MESSAGE := 'SUCCESS' ; " &
                         " EXCEPTION " &
                            " 	WHEN OTHERS THEN " &
                                    " 	:P_MESSAGE := SQLERRM ; " &
                        " END ; "

            ElseIf addressType = "Update" Then
                query = " BEGIN " &
                                        " 	/* -- Updating the Address */ " &
                                        " 	UPDATE " &
                                                " 		addresses " &
                                        " 	SET " &
                                                " 		add_type_id	= :P_ADD_TYPE_ID " &
                                                " 		, address_1	= :P_ADDRESS_1 " &
                                                " 		, address_2	= :P_ADDRESS_2 " &
                                                " 		, city		= :P_CITY " &
                                                " 		, state		= :P_STATE " &
                                                " 		, zip		= :P_ZIP " &
                                                " 		, effective_date	= :P_EFFECTIVE_DATE " &
                                                " 		, termination_date	= :P_TERMINATION_DATE " &
                                                " 		, active_flag	= :P_ACTIVE_FLAG " &
                                        " 	WHERE " &
                                                " 		add_id = :P_ADD_ID ; " &
                                                "  " &
                                                " 	:P_MESSAGE := 'SUCCESS' ; " &
                                " EXCEPTION " &
                                    " 	WHEN OTHERS THEN " &
                                        " 		:P_MESSAGE := SQLERRM ; " &
                        " END ; "

            ElseIf addressType = "Delete" Then

                query = " BEGIN " &
                                " 	/* -- Deleting the address */ " &
                                " 	DELETE FROM addresses WHERE add_id = :P_ADD_ID ; " &
                                "  " &
                                " 	:P_MESSAGE := 'SUCCESS' ; " &
                                " EXCEPTION " &
                                " 	WHEN OTHERS THEN " &
                                " 		:P_MESSAGE := SQLERRM ; " &
                        " END ; "
            End If
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            If addressType = "Insert" Then
                cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = ptyID
            End If
            If addressType = "Insert" Or addressType = "Update" Then
                cmd.Parameters.Add("P_ADD_TYPE_ID", OracleType.Number, 10).Value = addressTypID
                cmd.Parameters.Add("P_ADDRESS_1", OracleType.VarChar, 600).Value = address1
                cmd.Parameters.Add("P_ADDRESS_2", OracleType.VarChar, 300).Value = address2
                cmd.Parameters.Add("P_CITY", OracleType.VarChar, 300).Value = city
                cmd.Parameters.Add("P_STATE", OracleType.VarChar, 300).Value = state
                cmd.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = zip
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime, 10).Value = effectivaDate
                If terminationDate = Nothing Then
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime, 10).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime, 10).Value = terminationDate
                End If

                cmd.Parameters.Add("P_ACTIVE_FLAG", OracleType.VarChar, 2).Value = activeFlag
                AddID = New OracleParameter("P_ADD_ID", OracleType.Number, 10)
                AddID.Direction = ParameterDirection.InputOutput
                If addressID = "" Then
                    AddID.Value = DBNull.Value
                Else
                    AddID.Value = addressID
                End If
                cmd.Parameters.Add(AddID)
            End If

            If addressType = "Delete" Then
                cmd.Parameters.Add("P_ADD_ID", OracleType.Number, 10).Value = addressID
            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = String.Format("{0}|{1}", ErrMsg.Value, AddID.Value)
        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Public Class Address
        Private _addTypeCode As String
        Private _addID As Int32
        Private _addTypID As Int32
        Private _address_1 As String
        Private _address_2 As String
        Private _city As String
        Private _state As String
        Private _zip As String
        Private _effectivaDate As String
        Private _activeFlag As String
        Private _terminationDate As String
        Private _errMsg As String

        Public Property addID() As Int32
            Get
                Return Me._addID
            End Get
            Set(ByVal value As Int32)
                If Me._addID <> value Then
                    Me._addID = value
                End If
            End Set
        End Property
        Public Property addTypID() As Int32
            Get
                Return Me._addTypID
            End Get
            Set(ByVal value As Int32)
                If Me._addTypID <> value Then
                    Me._addTypID = value
                End If
            End Set
        End Property

        Public Property addTypeCode() As String
            Get
                Return Me._addTypeCode
            End Get
            Set(ByVal value As String)
                If Me._addTypeCode <> value Then
                    Me._addTypeCode = value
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

        Public Property effectivaDate() As String
            Get
                Return Me._effectivaDate
            End Get
            Set(ByVal value As String)
                If Me._effectivaDate <> value Then
                    Me._effectivaDate = value
                End If
            End Set
        End Property

        Public Property activeFlag() As String
            Get
                Return Me._activeFlag
            End Get
            Set(ByVal value As String)
                If Me._activeFlag <> value Then
                    Me._activeFlag = value
                End If
            End Set
        End Property

        Public Property terminationDate() As String
            Get
                Return Me._terminationDate
            End Get
            Set(ByVal value As String)
                If Me._terminationDate <> value Then
                    Me._terminationDate = value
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

    Protected Sub rgAddress_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAddress.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Address"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    ''Added Vijayalakshmi-18-04-16-Address Tab-End

    '***************************Malathy - Begin ****************

    Protected Sub rgOtherCoverage_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgOtherCoverage.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgOtherCoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Other Coverage"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetOtherCoverage(ByVal sortExpressions As String, ByVal PtyID As Int32) As System.Collections.Generic.IList(Of OthCvg)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daOthCov As New OracleDataAdapter
        Dim dsOthCov As New DataSet()
        Dim OthCovList As New System.Collections.Generic.List(Of OthCvg)
        Dim l_Othcov As New OthCvg
        Dim query As String
        Dim l_sortExpressions As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Othcov = New OthCvg
            l_Othcov.ErrMsg = "Session Expired"
            OthCovList.Add(l_Othcov)
            Return OthCovList
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY other_coverage_type "
        End If

        Try
            query = "SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                                 " SELECT " &
                                                                         " poc.poc_id " &
                                                                         " , poc.other_coverage_type" &
                                                                         " , DECODE (poc.other_coverage_type" &
                                                                                    " , 'OTHER', 'Other Insurance Carrier' " &
                                                                                    " , 'CCC', 'Continuous Coverage Certificate' " &
                                                                                    " , 'STUDENT', 'Attenstation/ Student' " &
                                                                                    " , 'ORIG_CVG', 'Original Coverage' " &
                                                                                    " , 'DISABILITY', 'Disability' " &
                                                                                    " , 'LATE_ENTRY', 'Late Entrant' " &
                                                                                    " , 'MEDICARE_A', 'Entitled to Part A' " &
                                                                                    " , 'MEDICARE_B', 'Entitled to Part B' " &
                                                                                    " , 'ESRD', 'End Stage Renal Disease' " &
                                                                                    " , 'Special Enrollment' ) OtherCoverageType " &
                                                                         " , poc.primary_flag " &
                                                                         " , poc.effective_date " &
                                                                         " , poc.termination_date " &
                                                                         " , poc.comments " &
                                                                         " , poc.pln_typ_id " &
                                                                         " , pt.pln_typ_code " &
                                                                    " FROM " &
                                                                         " party_other_coverages	poc " &
                                                                         " LEFT JOIN plan_types	pt 	ON (pt.pln_typ_id = poc.pln_typ_id) " &
                                                                    " WHERE " &
                                                                         " pty_id  = :P_PTY_ID " &
                                                                    " ORDER BY " &
                                                                        " poc.other_coverage_type " &
                                                            " ) q " &
                                                    " ) "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number).Value = PtyID
            daOthCov.SelectCommand = cmd
            daOthCov.Fill(dsOthCov)

            For Each drCov As DataRow In dsOthCov.Tables(0).Rows
                l_Othcov = New OthCvg
                l_Othcov.poc_id = drCov("poc_id").ToString
                l_Othcov.pln_typ_id = drCov("pln_typ_id").ToString
                l_Othcov.OtherCoverageType = drCov("OtherCoverageType").ToString
                l_Othcov.other_coverage_type = drCov("other_coverage_type").ToString
                l_Othcov.primary_flag = drCov("primary_flag").ToString
                If drCov("effective_date").ToString <> "" Then
                    l_Othcov.effective_date = Format(drCov("effective_date"), "MM-dd-yyyy")
                Else
                    l_Othcov.effective_date = ""
                End If
                If drCov("termination_date").ToString <> "" Then
                    l_Othcov.termination_date = Format(drCov("termination_date"), "MM-dd-yyyy")
                Else
                    l_Othcov.termination_date = ""
                End If
                If drCov("comments").ToString <> "" Then
                    l_Othcov.comments = drCov("comments").ToString
                Else
                    l_Othcov.comments = ""
                End If

                l_Othcov.pln_typ_code = drCov("pln_typ_code").ToString
                l_Othcov.ErrMsg = "SUCCESS"
                OthCovList.Add(l_Othcov)
            Next
        Catch ex As Exception
            l_Othcov = New OthCvg
            l_Othcov.ErrMsg = ex.Message.ToString.Replace("""", "'")
            OthCovList.Add(l_Othcov)
        Finally
            dsOthCov.Clear()
            daOthCov.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return OthCovList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPlanType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        If context("matchStr") <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
        Else
            matchStr = "%"
        End If
        query = " SELECT " &
                        " pln_typ_id " &
                        " , pln_typ_code " &
                " FROM " &
                        " Plan_types " &
                "  WHERE " &
                        " pln_typ_code LIKE '" & matchStr & "'" &
                " ORDER BY " &
                        " Pln_typ_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daPlnTyp As New OracleDataAdapter(cmd)
        Dim dtPlnTyp As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daPlnTyp.Fill(dtPlnTyp)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtPlnTyp.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("pln_typ_id").ToString()
                itemData.Text = dtRow("pln_typ_code").ToString()
                itemData.Attributes("pln_typ_code") = dtRow("pln_typ_code").ToString()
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
            dtPlnTyp.Dispose()
            daPlnTyp.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageOthCvg(ByVal poc_id As String, ByVal pty_id As String, ByVal other_coverage_type As String, ByVal primary_flag As String, ByVal effective_date As String, ByVal termination_date As String, ByVal comments As String, ByVal pln_typ_id As String, ByVal Mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim PocId As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            Dim query As String = " BEGIN " &
                                         " IF :P_MODE = 'INSERT' THEN " &
                                          "/* Insert */ " &
                                                " INSERT INTO " &
                                                        " party_other_coverages ( " &
                                                                " other_coverage_type " &
                                                                " , primary_flag  " &
                                                                " , effective_date " &
                                                                " , termination_date " &
                                                                " , comments " &
                                                                " , pty_id " &
                                                                " , pln_typ_id " &
                                                            " ) " &
                                                " VALUES ( " &
                                                            " :P_OTHER_COVERAGE_TYPE " &
                                                            " , :P_PRIMARY_FLAG " &
                                                            " , :P_EFFECTIVE_DATE " &
                                                            " , :P_TERMINATION_DATE " &
                                                            " , :P_COMMENTS " &
                                                            " , :P_PTY_ID " &
                                                            " , :P_PLN_TYP_ID " &
                                                        " ) " &
                                                " RETURNING" &
                                                           " poc_id " &
                                                 " INTO " &
                                                            " :P_POC_ID " &
                                                        " ; " &
                                         " ELSIF :P_MODE = 'UPDATE' THEN " &
                                                "/* Update */ " &
                                                " UPDATE " &
                                                        " party_other_coverages " &
                                                " SET " &
                                                   " other_coverage_type = :P_OTHER_COVERAGE_TYPE " &
                                                   " , primary_flag = :P_PRIMARY_FLAG " &
                                                   " , effective_date = :P_EFFECTIVE_DATE " &
                                                   " , termination_date = :P_TERMINATION_DATE " &
                                                   " , comments = :P_COMMENTS " &
                                                   " , pln_typ_id = :P_PLN_TYP_ID " &
                                            " WHERE " &
                                                  " poc_id = :P_POC_ID ; " &
                                        " ELSIF :P_MODE = 'DELETE' THEN " &
                                            "/* Delete */ " &
                                            " DELETE FROM party_other_coverages WHERE poc_id = :P_POC_ID ; " &
                                        " END IF ; " &
                                                ":P_MESSAGE := 'SUCCESS' ;" &
                                " EXCEPTION " &
                                         " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := 'Problem in Saving Party Other Coverages - ' || SQLERRM ; " &
                                " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            PocId = New OracleParameter("P_POC_ID", OracleType.Number, 10)
            PocId.Direction = ParameterDirection.InputOutput
            If poc_id = "" Then
                PocId.Value = DBNull.Value
            Else
                PocId.Value = poc_id
            End If
            cmd.Parameters.Add(PocId)
            cmd.Parameters.Add("P_OTHER_COVERAGE_TYPE", OracleType.VarChar, 10).Value = other_coverage_type
            cmd.Parameters.Add("P_PRIMARY_FLAG", OracleType.VarChar, 1).Value = primary_flag
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(effective_date <> "", effective_date, DBNull.Value)
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = IIf(termination_date <> "", termination_date, DBNull.Value)
            cmd.Parameters.Add("P_COMMENTS", OracleType.VarChar, 80).Value = comments
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = IIf(pty_id <> "", pty_id, DBNull.Value)
            cmd.Parameters.Add("P_PLN_TYP_ID", OracleType.Number, 10).Value = IIf(pln_typ_id <> "", pln_typ_id, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + PocId.Value.ToString
                End If
            End If
        Catch ex As Exception
            Return ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    Public Class OthCvg
        Private _poc_id As String
        Private _other_coverage_type As String
        Private _OtherCoverageType As String
        Private _primary_flag As String
        Private _effective_date As String
        Private _termination_date As String
        Private _comments As String
        Private _pln_typ_code As String
        Private _pln_typ_id As String
        Private _errMsg As String

        Public Property poc_id() As String
            Get
                Return Me._poc_id
            End Get
            Set(ByVal value As String)
                If Me._poc_id <> value Then
                    Me._poc_id = value
                End If
            End Set
        End Property

        Public Property other_coverage_type() As String
            Get
                Return Me._other_coverage_type
            End Get
            Set(ByVal value As String)
                If Me._other_coverage_type <> value Then
                    Me._other_coverage_type = value
                End If
            End Set
        End Property

        Public Property OtherCoverageType() As String
            Get
                Return Me._OtherCoverageType
            End Get
            Set(ByVal value As String)
                If Me._OtherCoverageType <> value Then
                    Me._OtherCoverageType = value
                End If
            End Set
        End Property

        Public Property primary_flag() As String
            Get
                Return Me._primary_flag
            End Get
            Set(ByVal value As String)
                If Me._primary_flag <> value Then
                    Me._primary_flag = value
                End If
            End Set
        End Property

        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property

        Public Property comments() As String
            Get
                Return Me._comments
            End Get
            Set(ByVal value As String)
                If Me._comments <> value Then
                    Me._comments = value
                End If
            End Set
        End Property

        Public Property pln_typ_code() As String
            Get
                Return Me._pln_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_code <> value Then
                    Me._pln_typ_code = value
                End If
            End Set
        End Property

        Public Property pln_typ_id() As String
            Get
                Return Me._pln_typ_id
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_id <> value Then
                    Me._pln_typ_id = value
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

    '***************************Malathy - End ****************

    '***************************Kavi - Portal - Begin *************

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPortal(ByVal sortExpression As String, ByVal ptyID As String) As System.Collections.Generic.IList(Of Portal)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_sqlconnstr As New ConnString
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim PortalList As New System.Collections.Generic.List(Of Portal)
        Dim query As String = ""
        If HttpContext.Current.Session("username") Is Nothing Then
            Dim l_Portal As New Portal
            l_Portal.ErrMsg = "Session Experied"
            l_Portal.RowCount = 0
            PortalList.Add(l_Portal)
        End If
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "creation_date", sortExpression)

        Try
            con.Open()
            query = "SELECT * FROM ( " &
                                         " SELECT " &
                                                        " q.* " &
                                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                        " FROM( " &
                                                        " SELECT " &
                                                                       "  pt.port_txn_id " &
                                                                      " , pt.port_txn_type_id   port_txn_type_id" &
                                                                      " , pt.status             status" &
                                                                      " , pt.complete_flag      complete_flag" &
                                                                      " , pt.special_notes       special_notes" &
                                                                      " , pt.submitted_date     submitted_date" &
                                                                      " , pt.approved_date      approved_date" &
                                                                      " , ptt.port_txn_type_code    port_txn_type_code" &
                                                                      " , gi.grp_ins_id " &
                                                                      " , pt.creation_date      creation_date" &
                                                            " FROM " &
                                                                      " group_insured               gi " &
                                                                      " JOIN portal_transactions   pt     ON (pt.grp_ins_id = gi.grp_ins_id ) " &
                                                                      " JOIN portal_txn_types     ptt    ON (ptt.port_txn_type_id = pt.port_txn_type_id ) " &
                                                            " WHERE " &
                                                                        " gi.pty_id =  " & ptyID & " " &
                                                                        " AND port_txn_type_code IN ( 'ENROLL', 'RENEW') " &
                                                         ") q WHERE 1 = 1 " &
                                                    ")"
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                Dim l_Portal As New Portal
                l_Portal.port_txn_id = dr("port_txn_id")
                l_Portal.port_txn_type_id = dr("port_txn_type_id")
                l_Portal.Grp_ins_id = dr("grp_ins_id").ToString
                l_Portal.Status = dr("status").ToString
                l_Portal.Complete_Flag = (dr("complete_flag") = "Y")
                l_Portal.Special_notes = dr("special_notes").ToString
                l_Portal.port_txn_type_code = dr("port_txn_type_code").ToString

                If dr("submitted_date") IsNot DBNull.Value Then
                    l_Portal.submitted_date = Format(Convert.ToDateTime(dr("submitted_date")), "MM-dd-yyyy")
                Else
                    l_Portal.submitted_date = ""
                End If

                If dr("approved_date") IsNot DBNull.Value Then
                    l_Portal.approved_date = Format(Convert.ToDateTime(dr("approved_date")), "MM-dd-yyyy")
                Else
                    l_Portal.approved_date = ""
                End If


                l_Portal.RowCount = dr("rows_count").ToString
                l_Portal.ErrMsg = "SUCCESS"
                PortalList.Add(l_Portal)
            Next
        Catch ex As Exception
            Dim l_Portal As New Portal
            l_Portal.ErrMsg = ex.Message.Replace("""", "'")
            PortalList.Add(l_Portal)
        Finally
            da.Dispose()
            ds.Clear()
            con.Close()
            cmd.Dispose()
        End Try

        Return PortalList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function UpdatePortal(ByVal port_txn_id As String, ByVal CompleteFlage As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_sqlconnstr As New ConnString
        Dim Result As String = ""
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim ErrMsg As OracleParameter
        If HttpContext.Current.Session("username") Is Nothing Then
            Result = "Session Experied"

        End If


        Try
            con.Open()
            query = " BEGIN " &
                                    " UPDATE " &
                                                " portal_transactions " &
                                    " SET " &
                                                " complete_flag = :P_COMPLETE_FLAG " &
                                    " WHERE " &
                                                " port_txn_id = :P_PORT_TXN_ID ; " &
                                                " :P_MESSAGE := 'SUCCESS' ; " &
                     " EXCEPTION  " &
                                 " WHEN OTHERS THEN " &
                                 " :P_MESSAGE := 'Problem in updating portal txns -' || SQLERRM ; " &
                                 " ROLLBACK; " &
                     " END;"

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PORT_TXN_ID", OracleType.Number, 10).Value = port_txn_id
            cmd.Parameters.Add("P_COMPLETE_FLAG", OracleType.VarChar, 1).Value = CompleteFlage

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                Result = "SUCCESS"
            Else
                Result = ErrMsg.Value
            End If

        Catch ex As Exception
            Dim l_Portal As New Portal
            Result = ex.Message.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return Result
    End Function

    Public Class Portal
        Private _port_txn_id As Int32
        Private _port_txn_type_id As Int32
        Private _Grp_ins_id As Int32
        Private _Status As String
        Private _Complete_Flag As Boolean
        Private _Special_notes As String
        Private _submitted_date As String
        Private _approved_date As String
        Private _port_txn_type_code As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property port_txn_id As Int32
            Get
                Return _port_txn_id
            End Get
            Set(ByVal value As Int32)
                If Me._port_txn_id <> value Then
                    Me._port_txn_id = value
                End If
            End Set
        End Property

        Public Property port_txn_type_id As Int32
            Get
                Return _port_txn_type_id
            End Get
            Set(ByVal value As Int32)
                If Me._port_txn_type_id <> value Then
                    Me._port_txn_type_id = value
                End If
            End Set
        End Property

        Public Property Grp_ins_id As Int32
            Get
                Return _Grp_ins_id
            End Get
            Set(ByVal value As Int32)
                If Me._Grp_ins_id <> value Then
                    Me._Grp_ins_id = value
                End If
            End Set

        End Property

        Public Property Status As String
            Get
                Return _Status
            End Get
            Set(ByVal value As String)
                If Me._Status <> value Then
                    Me._Status = value
                End If
            End Set
        End Property

        Public Property Complete_Flag As Boolean
            Get
                Return _Complete_Flag
            End Get
            Set(ByVal value As Boolean)
                If Me._Complete_Flag <> value Then
                    Me._Complete_Flag = value
                End If
            End Set
        End Property

        Public Property Special_notes As String
            Get
                Return _Special_notes
            End Get
            Set(ByVal value As String)
                If Me._Special_notes <> value Then
                    Me._Special_notes = value
                End If
            End Set
        End Property

        Public Property submitted_date As String
            Get
                Return _submitted_date
            End Get
            Set(ByVal value As String)
                If Me._submitted_date <> value Then
                    Me._submitted_date = value
                End If
            End Set
        End Property

        Public Property approved_date As String
            Get
                Return _approved_date
            End Get
            Set(ByVal value As String)
                If Me._approved_date <> value Then
                    Me._approved_date = value
                End If
            End Set
        End Property

        Public Property port_txn_type_code As String
            Get
                Return _port_txn_type_code
            End Get
            Set(ByVal value As String)
                If Me._port_txn_type_code <> value Then
                    Me._port_txn_type_code = value
                End If
            End Set
        End Property

        Public Property RowCount() As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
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

    '***************************Kavi - Portal - End ***************

    '***************************Malathy - Contact Info - Begin ******************

    Protected Sub rgContactInfo_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgContactInfo.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Contact Info"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageContactInfo(ByVal l_ConInfID As String, ByVal pty_id As String, ByVal inf_typ_id As String, ByVal info As String, ByVal effective_date As String, ByVal termination_date As String, ByVal Qualifier As String, ByVal Notes As String, ByVal verified_flag As String, ByVal Mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ConInfID As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            Dim query As String = " BEGIN " &
                                        " IF :P_MODE = 'INSERT' THEN " &
                                                " INSERT INTO " &
                                                        " contact_info ( " &
                                                                    " info " &
                                                                    " , qualifier " &
                                                                    " , effective_date " &
                                                                    " , termination_date " &
                                                                    " , notes " &
                                                                    " , pty_id " &
                                                                    " , inf_typ_id " &
                                                                " ) " &
                                                    " VALUES ( " &
                                                                    " :P_INFO " &
                                                                    " , :P_QUALIFIER " &
                                                                    " , :P_EFFECTIVE_DATE " &
                                                                    " , :P_TERMINATION_DATE " &
                                                                    " , :P_NOTES " &
                                                                    " , :P_PTY_ID " &
                                                                    " , :P_INF_TYP_ID " &
                                                                " )  " &
                                                " RETURNING con_inf_id INTO :P_CON_INF_ID ; " &
                                        " ELSIF :P_MODE = 'UPDATE' THEN " &
                                                " UPDATE " &
                                                    " contact_info " &
                                                " SET " &
                                                    " info = :P_INFO " &
                                                    " , qualifier = :P_QUALIFIER " &
                                                    " , effective_date = :P_EFFECTIVE_DATE " &
                                                    " , termination_date = :P_TERMINATION_DATE " &
                                                    " , notes = :P_NOTES " &
                                                    " , verified_flag = :P_VERIFIED_FLAG" &
                                                " WHERE " &
                                                    " con_inf_id = :P_CON_INF_ID ; " &
                                        " ELSIF :P_MODE = 'DELETE' THEN " &
                                            " DELETE FROM contact_info WHERE con_inf_id = :P_CON_INF_ID ; " &
                                        " END IF ; " &
                                        " :P_MESSAGE := 'SUCCESS' ; " &
                            " EXCEPTION " &
                                " 	WHEN OTHERS THEN " &
                                            " :P_MESSAGE := 'ERR ==== ' || SQLERRM ; " &
                                            " ROLLBACK ; " &
                                " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            ConInfID = New OracleParameter("P_CON_INF_ID", OracleType.Number, 10)
            ConInfID.Direction = ParameterDirection.InputOutput
            If l_ConInfID = "" Then
                ConInfID.Value = DBNull.Value
            Else
                ConInfID.Value = l_ConInfID
            End If
            cmd.Parameters.Add(ConInfID)
            cmd.Parameters.Add("P_INFO", OracleType.VarChar, 60).Value = info
            cmd.Parameters.Add("P_QUALIFIER", OracleType.VarChar, 20).Value = Qualifier
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(effective_date <> "", effective_date, DBNull.Value)
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = IIf(termination_date <> "", termination_date, DBNull.Value)
            cmd.Parameters.Add("P_NOTES", OracleType.VarChar, 80).Value = Notes
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = IIf(pty_id <> "", pty_id, DBNull.Value)
            cmd.Parameters.Add("P_INF_TYP_ID", OracleType.Number, 10).Value = IIf(inf_typ_id <> "", inf_typ_id, DBNull.Value)
            cmd.Parameters.Add("P_VERIFIED_FLAG", OracleType.VarChar, 1).Value = verified_flag
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + ConInfID.Value.ToString
                End If
            End If
        Catch ex As Exception
            Return ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetContactInfo(ByVal sortExpressions As String, ByVal PtyID As Int32) As System.Collections.Generic.IList(Of ContactInfo)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daConInfo As New OracleDataAdapter
        Dim dsConInfo As New DataSet()
        Dim ConInfoList As New System.Collections.Generic.List(Of ContactInfo)
        Dim l_ConInfo As New ContactInfo
        Dim query As String
        Dim l_sortExpressions As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ConInfo = New ContactInfo
            l_ConInfo.ErrMsg = "Session Expired"
            ConInfoList.Add(l_ConInfo)
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY effective_date desc, termination_date desc "
        End If

        Try
            query = "SELECT * FROM ( " &
                                                     "SELECT " &
                                                                     " q.* " &
                                                                         " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                         " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                      " FROM ( " &
                                                               " SELECT " &
                                                                       " ci.con_inf_id " &
                                                                       " , cit.inf_typ_code " &
                                                                       " , ci.inf_typ_id " &
                                                                       " , ci.info " &
                                                                       " , ci.effective_date " &
                                                                       " , ci.termination_date " &
                                                                       " , ci.qualifier " &
                                                                       " , ci.notes " &
                                                                       " , ci.verified_flag " &
                                                           " FROM " &
                                                                       " contact_info                ci " &
                                                                       " JOIN contact_info_types         cit        ON (cit.inf_typ_id = ci.inf_typ_id) " &
                                                           " WHERE " &
                                                                       " ci.pty_id = :P_PTY_ID  " &
                                                           " ORDER BY " &
                                                                       " ci.effective_date desc, ci.termination_date desc, ci.verified_flag desc " &
                                                         " ) q " &
                                                 " ) "
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number).Value = PtyID
            daConInfo.SelectCommand = cmd
            daConInfo.Fill(dsConInfo)

            For Each drConInfo As DataRow In dsConInfo.Tables(0).Rows
                l_ConInfo = New ContactInfo
                l_ConInfo.con_inf_id = drConInfo("con_inf_id").ToString
                l_ConInfo.inf_typ_code = drConInfo("inf_typ_code").ToString
                l_ConInfo.inf_typ_id = drConInfo("inf_typ_id").ToString
                l_ConInfo.info = drConInfo("info").ToString
                l_ConInfo.verified_flag = drConInfo("verified_flag").ToString
                If drConInfo("effective_date").ToString <> "" Then
                    l_ConInfo.effective_date = Format(drConInfo("effective_date"), "MM-dd-yyyy")
                End If
                If drConInfo("termination_date").ToString <> "" Then
                    l_ConInfo.termination_date = Format(drConInfo("termination_date"), "MM-dd-yyyy")
                End If
                l_ConInfo.qualifier = drConInfo("qualifier").ToString
                l_ConInfo.notes = drConInfo("notes").ToString
                l_ConInfo.ErrMsg = "SUCCESS"
                ConInfoList.Add(l_ConInfo)
            Next
        Catch ex As Exception
            l_ConInfo = New ContactInfo
            l_ConInfo.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ConInfoList.Add(l_ConInfo)
        Finally
            dsConInfo.Clear()
            daConInfo.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ConInfoList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetContactType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        If context("matchStr") <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
        Else
            matchStr = "%"
        End If
        query = " SELECT " &
                        " cit.inf_typ_id " &
                        " , cit.inf_typ_code " &
                " FROM " &
                        " contact_info_types      cit " &
                "  WHERE " &
                        " cit.inf_typ_code LIKE '" & matchStr & "'" &
                " ORDER BY " &
                        " cit.inf_typ_code  "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daTyp As New OracleDataAdapter(cmd)
        Dim dtTyp As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daTyp.Fill(dtTyp)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtTyp.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("inf_typ_id").ToString()
                itemData.Text = dtRow("inf_typ_code").ToString()
                itemData.Attributes("inf_typ_code") = dtRow("inf_typ_code").ToString()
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
            dtTyp.Dispose()
            daTyp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    Public Class ContactInfo
        Private _con_inf_id As String
        Private _inf_typ_code As String
        Private _inf_typ_id As String
        Private _info As String
        Private _effective_date As String
        Private _termination_date As String
        Private _qualifier As String
        Private _notes As String
        Private _verified_flag As String
        Private _errMsg As String

        Public Property con_inf_id() As String
            Get
                Return Me._con_inf_id
            End Get
            Set(ByVal value As String)
                If Me._con_inf_id <> value Then
                    Me._con_inf_id = value
                End If
            End Set
        End Property

        Public Property inf_typ_code() As String
            Get
                Return Me._inf_typ_code
            End Get
            Set(ByVal value As String)
                If Me._inf_typ_code <> value Then
                    Me._inf_typ_code = value
                End If
            End Set
        End Property

        Public Property inf_typ_id() As String
            Get
                Return Me._inf_typ_id
            End Get
            Set(ByVal value As String)
                If Me._inf_typ_id <> value Then
                    Me._inf_typ_id = value
                End If
            End Set
        End Property

        Public Property info() As String
            Get
                Return Me._info
            End Get
            Set(ByVal value As String)
                If Me._info <> value Then
                    Me._info = value
                End If
            End Set
        End Property

        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property

        Public Property qualifier() As String
            Get
                Return Me._qualifier
            End Get
            Set(ByVal value As String)
                If Me._qualifier <> value Then
                    Me._qualifier = value
                End If
            End Set
        End Property

        Public Property notes() As String
            Get
                Return Me._notes
            End Get
            Set(ByVal value As String)
                If Me._notes <> value Then
                    Me._notes = value
                End If
            End Set
        End Property

        Public Property verified_flag() As String
            Get
                Return Me._verified_flag
            End Get
            Set(ByVal value As String)
                If Me._verified_flag <> value Then
                    Me._verified_flag = value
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

    '***************************Malathy - Contact Info - End ********************

    ''Added Vijayalakshmi-21-Apr-2016-Alt Keys-Tab-Begin

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAltKeysValue(ByVal SortExpression As String, ByVal ptyID As String) As System.Collections.Generic.IList(Of AltKeyValues)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAltKeyValue As New OracleDataAdapter
        Dim dsAltKeyValue As New DataSet
        Dim AltKeyValues As New AltKeyValues
        Dim query As String = String.Empty
        Dim AltKeyList As New System.Collections.Generic.List(Of AltKeyValues)

        If HttpContext.Current.Session("username") Is Nothing Then
            AltKeyValues = New AltKeyValues
            AltKeyValues.ErrMsg = "Session Expired"
            AltKeyList.Add(AltKeyValues)
        End If

        Try
            con.Open()

            SortExpression = " ORDER BY " & If(SortExpression = String.Empty, " effective_date desc, termination_date desc ", SortExpression)

            query = "SELECT * FROM ( " &
                                                            "SELECT " &
                                                                            " q.* " &
                                                                                " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " &
                                                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                             "FROM ( " &
                                                                    " SELECT " &
                                                                                 "   oi.effective_date              effectivaDate " &
                                                                                 " , oi.effective_date              effective_date " &
                                                                                 " , oi.obj_val_id                  objValID" &
                                                                                 " , oi.obj_ins_id                  objInsID " &
                                                                                 " , oi.termination_date            terminationDate" &
                                                                                 " , oi.termination_date            termination_date" &
                                                                                 " , oi.notes                       notes" &
                                                                                 " , ov.obj_cls_value               objClsValue" &
                                                                                 " , oc.name                        name" &
                                                                         " FROM " &
                                                                                 " object_class_instances	oi " &
                                                                                 " JOIN object_class_values	ov	ON (ov.obj_val_id = oi.obj_val_id) " &
                                                                                 " JOIN object_classifications	oc	ON (oc.obj_cls_id = ov.obj_cls_id) " &
                                                                         " WHERE " &
                                                                                 " oi.pty_id = " & ptyID &
                                                              " ) q  WHERE  1 = 1 " &
                                    " ) "


            cmd = New OracleCommand(query, con)
            daAltKeyValue.SelectCommand = cmd
            daAltKeyValue.Fill(dsAltKeyValue)

            For Each dr As DataRow In dsAltKeyValue.Tables(0).Rows
                AltKeyValues = New AltKeyValues
                If dr("effectivaDate").ToString <> "" Then
                    AltKeyValues.effectivaDate = Format(dr("effectivaDate"), "MM-dd-yyyy")
                End If
                If dr("terminationDate").ToString <> "" Then
                    AltKeyValues.terminationDate = Format(dr("terminationDate"), "MM-dd-yyyy")
                End If
                AltKeyValues.notes = dr("notes").ToString
                AltKeyValues.name = dr("name").ToString
                AltKeyValues.objInsID = dr("objInsID").ToString
                AltKeyValues.objClsValue = dr("objClsValue").ToString
                AltKeyValues.ErrMsg = "SUCCESS"
                AltKeyList.Add(AltKeyValues)
            Next
        Catch ex As Exception
            AltKeyValues = New AltKeyValues
            AltKeyValues.ErrMsg = ex.Message.Replace("""", "'")
            AltKeyList.Add(AltKeyValues)
        Finally
            dsAltKeyValue.Clear()
            daAltKeyValue.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AltKeyList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAltKeyName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " &
                        "   oc.obj_cls_id " &
                        " , oc.name " &
                " FROM " &
                        "  object_classifications	oc " &
                        "  JOIN object_types		ot	ON (ot.obj_typ_id = oc.obj_typ_id) " &
                 " WHERE " &
                        "  ot.obj_typ_code = 'PARTY'" &
                 " ORDER BY " &
                        "  oc.name "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daAddrType As New OracleDataAdapter(cmd)
        Dim dtAddrType As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daAddrType.Fill(dtAddrType)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtAddrType.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("obj_cls_id").ToString()
                itemData.Text = dtRow("name").ToString()
                itemData.Attributes("name") = dtRow("name").ToString()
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
            dtAddrType.Dispose()
            daAddrType.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function AltKeySave(ByVal mode As String, ByVal objInsClsID As String, ByVal objValueID As String, ByVal effectivaDate As String, ByVal terminationDate As String, ByVal notes As String, ByVal ptyID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, ObjInsID As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            If mode = "Insert" Then
                query = " BEGIN " &
                                    " 		INSERT INTO " &
                                    " 			object_class_instances ( " &
                                    " 				  effective_date " &
                                    " 				, termination_date " &
                                    " 				, notes " &
                                    " 				, pty_id " &
                                    " 				, obj_val_id " &
                                    " 				) " &
                                    " 		VALUES ( " &
                                    " 				  :P_EFFECTIVE_DATE " &
                                    " 				, :P_TERMINATION_DATE " &
                                    " 				, :P_NOTES " &
                                    " 				, :P_PTY_ID " &
                                    " 				, :P_OBJ_VAL_ID " &
                                    " 				) " &
                                    " 		RETURNING  " &
                                    " 				obj_ins_id " &
                                    " 		  INTO " &
                                    " 				:P_OBJ_INS_ID ; " &
                                    "  " &
                                    " 		:P_MESSAGE := 'SUCCESS' ; " &
                         " EXCEPTION " &
                            " 	WHEN OTHERS THEN " &
                                    " 	:P_MESSAGE := SQLERRM ; " &
                        " END ; "

            ElseIf mode = "Update" Then
                query = " BEGIN " &
                                        " 	/* -- Updating the Address */ " &
                                       " UPDATE " &
                                            "  object_class_instances " &
                                       "  SET " &
                                            "   effective_date = :P_EFFECTIVE_DATE " &
                                            " , termination_date = :P_TERMINATION_DATE " &
                                            " , notes = :P_NOTES " &
                                    " WHERE " &
                                        "  obj_ins_id = :P_OBJ_INS_ID; " &
                                 "  " &
                            " 	:P_MESSAGE := 'SUCCESS' ; " &
                                    " EXCEPTION " &
                                            " 	WHEN OTHERS THEN " &
                                                    "  :P_MESSAGE := SQLERRM ; " &
                        " END ; "
            End If


            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            If mode = "Insert" Then
                cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = ptyID
                cmd.Parameters.Add("P_OBJ_VAL_ID", OracleType.Number, 10).Value = objValueID
            End If
            If mode = "Insert" Or mode = "Update" Then
                cmd.Parameters.Add("P_NOTES", OracleType.VarChar, 600).Value = notes
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime, 10).Value = effectivaDate
                If terminationDate = Nothing Then
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime, 10).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime, 10).Value = terminationDate
                End If

                ObjInsID = New OracleParameter("P_OBJ_INS_ID", OracleType.Number, 10)
                ObjInsID.Direction = ParameterDirection.InputOutput
                If objInsClsID = "" Then
                    ObjInsID.Value = DBNull.Value
                Else
                    ObjInsID.Value = objInsClsID
                End If
                cmd.Parameters.Add(ObjInsID)


                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()

                ErrMsg.Value = ErrMsg.Value.ToString().Trim()

                result = String.Format("{0}|{1}", ErrMsg.Value, ObjInsID.Value)
            End If

            If mode = "Delete" Then
                query = " DELETE FROM object_class_instances WHERE obj_ins_id = " & objInsClsID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            End If
        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Public Class AltKeyValues
        Private _objInsID As Int32
        Private _notes As String
        Private _name As String
        Private _objClsValue As String
        Private _effectivaDate As String
        Private _terminationDate As String
        Private _errMsg As String

        Public Property objInsID() As Int32
            Get
                Return Me._objInsID
            End Get
            Set(ByVal value As Int32)
                If Me._objInsID <> value Then
                    Me._objInsID = value
                End If
            End Set
        End Property

        Public Property name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property
        Public Property notes() As String
            Get
                Return Me._notes
            End Get
            Set(ByVal value As String)
                If Me._notes <> value Then
                    Me._notes = value
                End If
            End Set
        End Property
        Public Property objClsValue() As String
            Get
                Return Me._objClsValue
            End Get
            Set(ByVal value As String)
                If Me._objClsValue <> value Then
                    Me._objClsValue = value
                End If
            End Set
        End Property

        Public Property effectivaDate() As String
            Get
                Return Me._effectivaDate
            End Get
            Set(ByVal value As String)
                If Me._effectivaDate <> value Then
                    Me._effectivaDate = value
                End If
            End Set
        End Property

        Public Property terminationDate() As String
            Get
                Return Me._terminationDate
            End Get
            Set(ByVal value As String)
                If Me._terminationDate <> value Then
                    Me._terminationDate = value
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

    Protected Sub rgAltKeys_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAltKeys.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Alt Key"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub


    ''Added Vijayalakshmi-21-Apr-2016-Alt Keys-Tab-End

    'Added by siddharth - 04-18-2016 - Customer Service - BEGIN'

    Protected Sub rgCustServiceCalls_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCustServiceCalls.PreRender
        If Request("Context") = "View" And hfEnrollWindowTitle.Value = "View Enrollment" Then
            rgCustServiceCalls.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ibAddNewRecord").Visible = False
            TryCast(rgCustServiceCalls.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("InitInsertButton"), LinkButton).Text = "Customer Service Calls"
            TryCast(rgCustServiceCalls.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
            TryCast(rgCustServiceCalls.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
        End If
    End Sub

    Protected Sub rgPlanDoc_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlanDoc.ItemCommand
        If e.CommandName = "ViewAttach" Then
            Dim att_id As String = hfAttID.Value
            ViewAttachments(att_id)
        End If
    End Sub

    '' To view attachment when click View link button
    Private Sub ViewAttachments(ByVal att_id As String)
        Dim _FileName As String
        Try
            'Open Database Connecton
            con.Open()
            'Call Oracle Store Procedure to retrieve attachments
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            'Set the INPUT and OUTPUT Parameters
            cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = att_id
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)
            cmd.ExecuteNonQuery()
            Report_file_name.Value = Report_file_name.Value.ToString().Trim()
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "script", "<script type = 'text/javascript'>alert(Problem in viewing details. Please contact administrator);</script>", False)
        Finally
            cmd.Dispose()
            'Close database connections
            con.Close()
        End Try

        If File.Exists(strFilePath & Report_file_name.Value) Then
            _FileName = Report_file_name.Value
        Else
            _FileName = Server.MapPath("EmptyFile.txt")
        End If

        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & _FileName)
        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(_FileName, 4)) = ".PDF" Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(strFilePath & Report_file_name.Value) Then
            Response.TransmitFile(strFilePath & Report_file_name.Value)
        End If
        Response.End()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetMembers(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemdata As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Memberquery As String
        Dim l_SqlConnstr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Session Expired"
            itemdata.Value = "0"
            result.Add(itemdata)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        Memberquery = " SELECT " &
                         " cscp.pty_id                                                     pty_id" &
                         " , cscp.dep_id " &
                         " , DECODE(cscp.gender, 'M', 'MALE', 'F', 'FEMALE', '')           Gender " &
                         " , cscp.first_name                                               first_name " &
                         " , TO_CHAR(cscp.birth_date, 'MM-DD-RRRR')                        birth_date " &
                         " , cscp.name                                                     LastName " &
                         " , cscp.marital_status                                           marital_status " &
                         " , cscp.fid_ssn                                                  fid_ssn " &
                         " , CASE " &
                                " WHEN  cscp.pty_id = '" & context("p_pty_id") & "' THEN " &
                                        " 'EMPLOYEE' " &
                                " ELSE " &
                                        " ( SELECT " &
                                            " rt.rel_code " &
                                        " FROM " &
                                            " party_relationships           pr " &
                                            " JOIN relationship_types rt    ON    ( rt.rel_typ_id = pr.rel_typ_id ) " &
                                        " WHERE " &
                                            " pr.principal_pty_id = '" & context("p_pty_id") & "' " &
                                            " AND pr.related_pty_id = cscp.pty_id ) " &
                            " END || ' - '  " &
                            " || cscp.first_name || ' ' " &
                            " || cscp.name || ', ' " &
                            " || TO_CHAR(cscp.birth_date, 'MM-DD-RRRR') " &
                            " || DECODE(cscp.gender, 'M', ', MALE', 'F', ', FEMALE', '') " &
                            " || ' (' || cscp.pty_id || ') '                                     name " &
                            " , cscp.member_id " &
                    " FROM  " &
                            " parties cscp " &
                    " WHERE " &
                            " cscp.pty_id IN ( " &
                   " SELECT " &
                            " p2.pty_id " &
                     " FROM " &
                            " parties         p " &
                            " JOIN parties      p2                        ON ( 1 = 1) " &
                            " LEFT JOIN party_relationships pr    ON ( p.pty_id = pr.principal_pty_id ) " &
                    " WHERE " &
                            " p.pty_id = '" & context("p_pty_id") & "' " &
                            " AND ( " &
                                " p2.pty_id = p.pty_id " &
                                " OR " &
                                " p2.pty_id = pr.related_pty_id ) " &
                    " ) " &
                    " ORDER BY " &
                          " cscp.dep_id "

        Dim Membercon As New OracleConnection(l_SqlConnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim Membercmd As New OracleCommand(Memberquery, Membercon)
        Dim daMember As New OracleDataAdapter(Membercmd)
        Dim dtMember As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            Membercon.Open()
            daMember.Fill(dtMember)
            Dim i As Integer = 0

            For Each dtRow As DataRow In dtMember.Rows
                itemdata = New RadComboBoxItemData()
                itemdata.Text = dtRow("name").ToString()
                itemdata.Value = dtRow("pty_id").ToString()
                itemdata.Attributes("first_name") = dtRow("first_name").ToString()
                itemdata.Attributes("LastName") = dtRow("LastName").ToString()
                itemdata.Attributes("Gender") = dtRow("Gender").ToString()
                itemdata.Attributes("birth_date") = dtRow("birth_date").ToString()
                itemdata.Attributes("Gender") = dtRow("Gender").ToString()
                itemdata.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                itemdata.Attributes("marital_status") = dtRow("marital_status").ToString()
                itemdata.Attributes("member_id") = dtRow("member_id").ToString()
                result.Add(itemdata)
            Next

            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Error"
            itemdata.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemdata.Value = "0"
            result.Add(itemdata)
            comboData.Items = result.ToArray
        Finally
            dtMember.Dispose()
            daMember.Dispose()
            Membercmd.Dispose()
            Membercon.Close()
        End Try

        Return comboData
    End Function

    'Created by siddharth.R 04-18-2016 - For getting Other Coverage count
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCustOtherCoverage(ByVal rcbMemebers As String) As String
        Dim OthCvg_Count As String = "SUCCESS|"
        Dim l_SqlConnStr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim OthCvgCmd As New OracleCommand
        Dim OthCvgCon As New OracleConnection

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            OthCvgCon.ConnectionString = l_SqlConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            OthCvgCon.Open()
            Dim OthCvg As String = " SELECT " &
                                            " COUNT(*) " &
                                     " FROM " &
                                            " party_other_coverages " &
                                    " WHERE " &
                                            " pty_id = " & rcbMemebers & "" &
                                            " AND OTHER_COVERAGE_TYPE IN ('MEDICARE_A', 'MEDICARE_B', 'STUDENT', 'DISABILITY', 'LATE_ENTRY', 'OTHER')" &
                                            " AND effective_date <= NVL(termination_date, effective_date) "

            OthCvgCmd = New OracleCommand(OthCvg, OthCvgCon)
            OthCvg_Count = OthCvg_Count + OthCvgCmd.ExecuteScalar.ToString()

        Catch ex As Exception
            OthCvg_Count = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            OthCvgCmd.Dispose()
            OthCvgCon.Close()
        End Try
        Return OthCvg_Count
    End Function
    'Created by siddharth - (04-19-2016) for getting a Customer service call record
    ' Modified by Karthik on 11-30-2016
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCustomerServiceCalls(ByVal PtyID As Int32, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GetCustomerServiceListValue)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daCustCalls As New OracleDataAdapter
        Dim dsCustCalls As New DataSet()
        Dim custCallsList As New System.Collections.Generic.List(Of GetCustomerServiceListValue)
        Dim l_cust_calls As New GetCustomerServiceListValue
        Dim query, filterExpressionVal As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_cust_calls = New GetCustomerServiceListValue
            l_cust_calls.ErrorMsg = "Session Expired"
            custCallsList.Add(l_cust_calls)
            Return custCallsList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " call_time DESC ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            If expression.FieldName = "call_time" Or expression.FieldName = "resolved_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next
        If l_filterExpression.ToString.Contains("resol_username") Then
            l_filterExpression = l_filterExpression.ToString.Replace("resol_username", "resol_org_username")
        End If
        If l_filterExpression.ToString.Contains("call_time") Then
            l_filterExpression = l_filterExpression.ToString.Replace("call_time", "TRUNC(call_time)")
        End If
        If l_filterExpression.ToString.Contains("resolved_date") Then
            l_filterExpression = l_filterExpression.ToString.Replace("resolved_date", "TRUNC(resolved_date)")
        End If
        If l_filterExpression.ToString.Contains("provider_name") Then
            l_filterExpression = l_filterExpression.ToString.Replace("provider_name", "UPPER(provider_name)")
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            query = " SELECT * FROM ( " &
                        " SELECT " &
                            " q.* " &
                            " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " &
                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                        " FROM ( " &
                            " SELECT " &
                                    " csc.cst_call_id                                              cst_call_id " &
                                    " , csc.cst_call_typ_id                                        cst_call_typ_id " &
                                    " , csc.cs_org_usr_id                                          cs_org_usr_id " &
                                    " , csc.resolv_org_usr_id                                      resolv_org_usr_id " &
                                    " , csc.patient_pty_id                                         patient_pty_id " &
                                    " , csc.clm_hdr_id                                             clm_hdr_id " &
                                    " , csc.emp_pty_id                                             emp_pty_id " &
                                    " , csc.called_by                                              called_by " &
                                    " , csc.provider_name                                          provider_name " &
                                    " , csc.contact_info                                           contact_info " &
                                    " , csc.call_time                                              call_time " &
                                    " , csc.cst_source                                             cst_source " &
                                    " , csc.cst_status                                             cst_status " &
                                    " , csc.needs_resolution_flag                                  needs_resolution_flag " &
                                    " , csc.needs_out_corr_flag                                    needs_out_corr_flag " &
                                    " , csc.resolved_date                                          resolved_date " &
                                    " , csc.resolver_comment                                       resolver_comment " &
                                    " , csc.cs_type                                                cs_type " &
                                    " , cs_ou.username                                             cs_org_username " &
                                    " , ch.claim_ref                                               claim_ref " &
                                    " , res_ou.username                                            resol_org_username " &
                                    " , csct.cst_call_typ_code                                     cst_call_typ_code " &
                                    " , csc.cs_rep_comment                                         cs_rep_comment " &
                            " FROM " &
                                    " customer_service_calls             csc  " &
                                    " JOIN cust_service_call_types       csct     ON ( csct.cst_call_typ_id = csc.cst_call_typ_id ) " &
                                    " JOIN organization_users            cs_ou    ON ( cs_ou.org_usr_id = csc.cs_org_usr_id ) " &
                                    " LEFT JOIN organization_users       res_ou   ON ( res_ou.org_usr_id = csc.resolv_org_usr_id ) " &
                                    " LEFT JOIN claim_hdrs               ch       ON ( ch.clm_hdr_id = csc.clm_hdr_id ) " &
                            " WHERE " &
                                    " csc.patient_pty_id = :P_PTY_ID " &
                            " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number).Value = PtyID
            daCustCalls.SelectCommand = cmd
            daCustCalls.Fill(dsCustCalls)

            For Each drCustomerCalls As DataRow In dsCustCalls.Tables(0).Rows
                l_cust_calls = New GetCustomerServiceListValue()
                l_cust_calls.cst_call_id = drCustomerCalls.Item("cst_call_id").ToString
                l_cust_calls.cst_call_typ_id = drCustomerCalls.Item("cst_call_typ_id").ToString
                l_cust_calls.cs_org_usr_id = drCustomerCalls.Item("cs_org_usr_id").ToString
                l_cust_calls.resolv_org_usr_id = drCustomerCalls.Item("resolv_org_usr_id").ToString
                l_cust_calls.patient_pty_id = drCustomerCalls.Item("patient_pty_id").ToString
                l_cust_calls.cs_rep_comment = drCustomerCalls.Item("cs_rep_comment").ToString
                l_cust_calls.emp_pty_id = drCustomerCalls.Item("emp_pty_id").ToString
                l_cust_calls.called_by = drCustomerCalls.Item("called_by").ToString
                l_cust_calls.provider_name = drCustomerCalls.Item("provider_name").ToString
                l_cust_calls.contact_info = drCustomerCalls.Item("contact_info").ToString
                l_cust_calls.call_time = Format(drCustomerCalls.Item("call_time"), "MM-dd-yyyy hh:mm:ss tt").ToString
                l_cust_calls.cst_source = drCustomerCalls.Item("cst_source").ToString
                l_cust_calls.cst_status = drCustomerCalls.Item("cst_status").ToString
                l_cust_calls.needs_resolution_flag = drCustomerCalls.Item("needs_resolution_flag").ToString
                l_cust_calls.needs_out_corr_flag = drCustomerCalls.Item("needs_out_corr_flag").ToString
                l_cust_calls.resolved_date = If(drCustomerCalls.Item("resolved_date") Is DBNull.Value, "", Format(drCustomerCalls.Item("resolved_date"), "MM-dd-yyyy").ToString)
                l_cust_calls.resolver_comment = drCustomerCalls.Item("resolver_comment").ToString
                l_cust_calls.cs_type = drCustomerCalls.Item("cs_type").ToString
                l_cust_calls.cs_org_username = drCustomerCalls.Item("cs_org_username").ToString
                l_cust_calls.claim_ref = drCustomerCalls.Item("claim_ref").ToString
                l_cust_calls.resol_username = drCustomerCalls.Item("resol_org_username").ToString
                l_cust_calls.cst_call_typ_code = drCustomerCalls.Item("cst_call_typ_code").ToString

                If drCustomerCalls.Item("clm_hdr_id").ToString <> "" Then
                    l_cust_calls.clm_hdr_id = drCustomerCalls.Item("clm_hdr_id").ToString
                End If
                l_cust_calls.RowCount = drCustomerCalls.Item("rows_count").ToString
                l_cust_calls.ErrorMsg = "SUCCESS"
                custCallsList.Add(l_cust_calls)
            Next

            If custCallsList.Count = 0 Then
                l_cust_calls = New GetCustomerServiceListValue
                l_cust_calls.ErrorMsg = "NO RECORD"
                custCallsList.Add(l_cust_calls)
            End If
        Catch ex As Exception
            l_cust_calls = New GetCustomerServiceListValue
            l_cust_calls.ErrorMsg = ex.Message.ToString.Replace("""", "'")
            custCallsList.Add(l_cust_calls)
        Finally
            dsCustCalls.Clear()
            daCustCalls.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return custCallsList
    End Function

    'Created by siddharth - (04-19-2016) for getting a Customer service call type record
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCallTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemdata As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim CallTypquery As String
        Dim l_SqlConnstr As New ConnString
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Session Expired"
            itemdata.Value = "0"
            result.Add(itemdata)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        If context("matchStr").ToString <> "" Then
            EnterKeyCond = String.Format(" ( csct.cst_call_typ_code like '{0}' ) AND ", matchStr)
        End If

        CallTypquery = " SELECT " &
                                " csct.cst_call_typ_id               cst_call_typ_id " &
                                " , csct.cst_call_typ_code           cst_call_typ_code " &
                                " , csct.description                 description " &
                                " , csct.needs_resolution_flag       needs_resolution_flag " &
                                " , csct.needs_out_corr_flag         needs_out_corr_flag " &
                                " , ou.org_usr_id                    org_usr_id " &
                                " , ou.username                      username " &
                         " FROM " &
                                " cust_service_call_types          csct " &
                                " LEFT JOIN organization_users     ou  ON(ou.org_usr_id = csct.def_supr_usr_id) " &
                        " WHERE " &
                                EnterKeyCond &
                                " csct.cs_type = 'MEMBER' " &
                     " ORDER BY " &
                                " csct.cst_call_typ_code "

        Dim CallTypecon As New OracleConnection(l_SqlConnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim CallTypecmd As New OracleCommand(CallTypquery, CallTypecon)
        Dim daCallType As New OracleDataAdapter(CallTypecmd)
        Dim dtCallType As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            CallTypecon.Open()
            daCallType.Fill(dtCallType)
            Dim i As Integer = 0

            For Each dtRow As DataRow In dtCallType.Rows
                itemdata = New RadComboBoxItemData()
                itemdata.Text = dtRow("cst_call_typ_code").ToString()
                itemdata.Value = dtRow("cst_call_typ_id").ToString()
                itemdata.Attributes("cst_call_typ_code") = dtRow("cst_call_typ_code").ToString
                itemdata.Attributes("description") = dtRow("description").ToString
                itemdata.Attributes("needs_resolution_flag") = dtRow("needs_resolution_flag").ToString
                itemdata.Attributes("needs_out_corr_flag") = dtRow("needs_out_corr_flag").ToString
                itemdata.Attributes("org_usr_id") = dtRow("org_usr_id").ToString
                itemdata.Attributes("username") = dtRow("username").ToString
                result.Add(itemdata)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Error"
            itemdata.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemdata.Value = "0"
            result.Add(itemdata)
            comboData.Items = result.ToArray
        Finally
            dtCallType.Dispose()
            daCallType.Dispose()
            CallTypecmd.Dispose()
            CallTypecon.Close()
        End Try

        Return comboData
    End Function

    'Created by siddharth (05-02-2016) Manage_customer_service
    <WebMethod(EnableSession:=True)>
    Public Shared Function Manage_CustomerService(ByVal mode As String, ByVal cst_call_id As String, ByVal p_cst_call_typ_id As String, ByVal p_resolv_org_usr_id As String, ByVal p_patient_pty_id As String, ByVal p_clm_hdr_id As String, ByVal p_employee_id As String, ByVal p_called_by As String, ByVal p_prov_name As String, ByVal p_con_info As String, ByVal p_cst_source As String, ByVal p_cst_status As String, ByVal p_comment As String, ByVal p_need_resolv_flag As String, ByVal p_need_out_flag As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_SqlConnStr As New ConnString
        Dim ManageQuery As String = ""
        Dim p_msg, p_cst_call_id As New OracleParameter
        Dim Result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.ConnectionString = l_SqlConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()

            ManageQuery = " DECLARE " &
                                    " l_cst_call_id   NUMBER; " &
                          " BEGIN " &
                                  " IF :P_MODE = 'INSERT' THEN " &
                                    " INSERT INTO " &
                                                  " customer_service_calls " &
                                              " ( " &
                                                  " cst_call_typ_id " &
                                                  " , cs_org_usr_id " &
                                                  " , resolv_org_usr_id " &
                                                  " , patient_pty_id " &
                                                  " , clm_hdr_id " &
                                                  " , emp_pty_id " &
                                                  " , called_by " &
                                                  " , provider_name " &
                                                  " , contact_info " &
                                                  " , call_time " &
                                                  " , cst_source " &
                                                  " , cs_rep_comment " &
                                                  " , cst_status " &
                                                  " , needs_resolution_flag " &
                                                  " , needs_out_corr_flag " &
                                                  " , cs_type " &
                                                  " ) " &
                                       " VALUES ( " &
                                                  " :P_CST_CALL_TYP_ID " &
                                                  " , ecs_pkg.get_org_usr_id(user) " &
                                                  " , :P_RESOLV_ORG_USR_ID " &
                                                  " , :P_PATIENT_PTY_ID " &
                                                  " , :P_CLM_HDR_ID " &
                                                  " , :P_EMPLOYEES_PTY_ID " &
                                                  " , :P_CALLED_BY " &
                                                  " , :P_PROVIDER_NAME " &
                                                  " , :P_CONTACT_INFO " &
                                                  " , TO_DATE(TO_CHAR(sysdate, 'MM-DD-RRRR HH:MI:SS AM'), 'MM-DD-RRRR HH:MI:SS AM') " &
                                                  " , :P_CST_SOURCE " &
                                                  " , :P_CS_REP_COMMENT " &
                                                  " , :P_CST_STATUS " &
                                                  " , :P_NEEDS_RESOLUTION_FLAG " &
                                                  " , :P_NEEDS_OUT_CORR_FLAG " &
                                                  " , 'MEMBER' " &
                                                  " )  " &
                                      " RETURNING " &
                                                  " cst_call_id " &
                                           " INTO " &
                                                  " l_cst_call_id; " &
                                                  " :P_CST_CALL_ID := l_cst_call_id; " &
                   " ELSIF :P_MODE = 'UPDATE' THEN " &
                                         " UPDATE " &
                                                  " customer_service_calls " &
                                            " SET " &
                                                  " called_by = :P_CALLED_BY " &
                                                  " , provider_name = :P_PROVIDER_NAME " &
                                                  " , contact_info = :P_CONTACT_INFO " &
                                                  " , needs_resolution_flag = :P_NEEDS_RESOLUTION_FLAG " &
                                                  " , needs_out_corr_flag = :P_NEEDS_OUT_CORR_FLAG " &
                                                  " , cs_rep_comment  = :P_CS_REP_COMMENT " &
                                                  " , cst_call_typ_id = :P_CST_CALL_TYP_ID " &
                                                  " , clm_hdr_id = :P_CLM_HDR_ID" &
                                                  " , cst_status = :P_CST_STATUS " &
                                                  " , resolv_org_usr_id = :P_RESOLV_ORG_USR_ID " &
                                          " WHERE " &
                                                  " cst_call_id = :P_CST_CALL_ID; " &
                   " ELSIF :P_MODE = 'DELETE' THEN " &
                                                   " DELETE FROM customer_service_calls WHERE cst_call_id = :P_CST_CALL_ID; " &
                                         " END IF; " &
                                         " :P_MESSAGE := 'SUCCESS'; " &
                            " EXCEPTION  " &
                                         " WHEN OTHERS THEN " &
                                         " :P_MESSAGE := 'Problem in saving customer service calls -' || SQLERRM ;" &
                                         " ROLLBACK ;" &
                                  " END ;"


            cmd = New OracleCommand(ManageQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 250).Value = mode

            If p_cst_call_typ_id = "" Then
                cmd.Parameters.Add("P_CST_CALL_TYP_ID", OracleType.Number).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_CST_CALL_TYP_ID", OracleType.Number).Value = p_cst_call_typ_id
            End If


            If p_resolv_org_usr_id = "" Then
                cmd.Parameters.Add("P_RESOLV_ORG_USR_ID", OracleType.Number).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_RESOLV_ORG_USR_ID", OracleType.Number).Value = p_resolv_org_usr_id
            End If

            If p_patient_pty_id = "" Then
                cmd.Parameters.Add("P_PATIENT_PTY_ID", OracleType.Number).Value = DBNull.Value
            Else

                cmd.Parameters.Add("P_PATIENT_PTY_ID", OracleType.Number).Value = p_patient_pty_id
            End If

            If p_clm_hdr_id = "" Then
                cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = p_clm_hdr_id
            End If

            If p_employee_id = "" Then
                cmd.Parameters.Add("P_EMPLOYEES_PTY_ID", OracleType.Number).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_EMPLOYEES_PTY_ID", OracleType.Number).Value = p_employee_id
            End If

            If p_called_by = "" Then
                cmd.Parameters.Add("P_CALLED_BY", OracleType.VarChar).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_CALLED_BY", OracleType.VarChar).Value = p_called_by
            End If
            If p_prov_name = "" Then
                cmd.Parameters.Add("P_PROVIDER_NAME", OracleType.VarChar).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_PROVIDER_NAME", OracleType.VarChar).Value = p_prov_name
            End If
            If p_con_info = "" Then
                cmd.Parameters.Add("P_CONTACT_INFO", OracleType.VarChar).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_CONTACT_INFO", OracleType.VarChar).Value = p_con_info
            End If

            If p_cst_source = "" Then
                cmd.Parameters.Add("P_CST_SOURCE", OracleType.VarChar).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_CST_SOURCE", OracleType.VarChar).Value = p_cst_source
            End If

            If p_cst_status = "" Then
                cmd.Parameters.Add("P_CST_STATUS", OracleType.VarChar).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_CST_STATUS", OracleType.VarChar).Value = p_cst_status
            End If

            If p_comment = "" Then
                cmd.Parameters.Add("P_CS_REP_COMMENT", OracleType.VarChar).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_CS_REP_COMMENT", OracleType.VarChar).Value = p_comment
            End If

            If p_need_resolv_flag = "" Then
                cmd.Parameters.Add("P_NEEDS_RESOLUTION_FLAG", OracleType.VarChar).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_NEEDS_RESOLUTION_FLAG", OracleType.VarChar).Value = p_need_resolv_flag
            End If

            If p_need_out_flag = "" Then
                cmd.Parameters.Add("P_NEEDS_OUT_CORR_FLAG", OracleType.VarChar).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_NEEDS_OUT_CORR_FLAG", OracleType.VarChar).Value = p_need_out_flag
            End If

            p_cst_call_id = New OracleParameter("P_CST_CALL_ID", OracleType.Number, 10)
            p_cst_call_id.Direction = Data.ParameterDirection.InputOutput
            p_cst_call_id.Value = IIf(cst_call_id <> "", cst_call_id, DBNull.Value)
            cmd.Parameters.Add(p_cst_call_id)


            p_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            p_msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(p_msg)

            cmd.ExecuteNonQuery()

            p_msg.Value = p_msg.Value.ToString().Trim()

            If p_msg.Value.ToString = "SUCCESS" Then
                If mode <> "DELETE" Then
                    Result = "SUCCESS" + "|" + p_cst_call_id.Value.ToString
                End If
            Else
                Result = "ERROR" + "|" + p_msg.Value
            End If
        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return Result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAccumulator(ByVal p_py_id As String, ByVal p_year As String, ByVal filterExplist As List(Of GridFilterExpression)) As Generic.List(Of GetAccumulatorListValue)
        Dim l_SqlConnstr As New ConnString
        Dim AccumCon As New OracleConnection
        AccumCon.ConnectionString = l_SqlConnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim AccumCmd As New OracleCommand
        Dim dsAccum As New Data.DataSet
        Dim daAccum As New OracleDataAdapter
        Dim AccumList As New Generic.List(Of GetAccumulatorListValue)()
        Dim AccumData As New GetAccumulatorListValue
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        If HttpContext.Current.Session("username") Is Nothing Then
            Dim l_Accum As New GetAccumulatorListValue
            l_Accum.ErrMsg = "Session Expired"
            l_Accum.Row_count = 0
            AccumList.Add(l_Accum)
            Return AccumList
        End If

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
            Dim AccumQuery As String = " SELECT " &
                                            " q.* " &
                                       " FROM ( " &
                                        " SELECT " &
                                            " veas.acc_name || DECODE(ind_fam_type,'F',' (FAM)','I','','')            acc_name " &
                                            " , LTRIM(TO_CHAR(NVL(veas.limit, 0), '$999,999.00')) || '/ ' || " &
                                            " LTRIM(TO_CHAR(NVL(veas.satisfied, 0), '$999,999.00')) || '/ ' ||" &
                                            " LTRIM(TO_CHAR(NVL(veas.remaining, 0), '$999,999.00'))    Limit " &
                                            " , veas.plan_type                                         plan_type " &
                                            " , veas.acc_year                                          acc_year " &
                                            " , veas.acc_type                                          acc_type " &
                                            " , veas.acc_desc                                          acc_desc " &
                                     " FROM " &
                                            " vw_ecs_accum_summary           veas " &
                                    " WHERE " &
                                            " veas.pty_id = '" & p_py_id & "' " &
                                            " AND  veas.acc_year = '" & p_year & "' " &
                                    " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper

            AccumCmd = New OracleCommand(AccumQuery, AccumCon)
            AccumCon.Open()
            daAccum = New OracleDataAdapter(AccumCmd)
            daAccum.Fill(dsAccum)

            Dim i As Integer = 0

            For Each drAccumRow As DataRow In dsAccum.Tables(0).Rows
                AccumData = New GetAccumulatorListValue()
                AccumData.acc_name = drAccumRow.Item("acc_name").ToString
                AccumData.plan_type = drAccumRow.Item("plan_type").ToString
                AccumData.acc_desc = drAccumRow.Item("acc_desc").ToString
                AccumData.Limit = drAccumRow.Item("Limit").ToString
                AccumData.acc_year = drAccumRow.Item("acc_year").ToString
                AccumData.acc_type = drAccumRow.Item("acc_type").ToString
                AccumData.Row_count = dsAccum.Tables(0).Rows.Count
                AccumData.ErrMsg = "SUCCESS"
                AccumList.Add(AccumData)
            Next


            If AccumList.Count = 0 Then
                AccumData = New GetAccumulatorListValue
                AccumData.ErrMsg = "NO RECORD"
                AccumList.Add(AccumData)
            End If
        Catch ex As Exception
            AccumData = New GetAccumulatorListValue
            AccumData.ErrMsg = ex.Message.Replace("""", "'")
            AccumList.Add(AccumData)
        Finally
            If CBool(AccumCon.State) Then
                daAccum.Dispose()
                dsAccum.Dispose()
                AccumCmd.Dispose()
                AccumCon.Close()
            End If
        End Try

        Return AccumList
    End Function

    'Created by siddharth.R - (04-22-2016) for getting Plan Docs record
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPlanDocs(ByVal p_pty_id As String, ByVal p_year As String, ByVal pageIndex As Int32) As Generic.List(Of GetPlanDocsListValue)
        Dim l_SqlConnstr As New ConnString
        Dim PlanCon As New OracleConnection
        PlanCon.ConnectionString = l_SqlConnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim PlanCmd As New OracleCommand
        Dim daPlanDoc As New OracleDataAdapter
        Dim dsPlanDoc As New Data.DataSet
        Dim PlanList As New Generic.List(Of GetPlanDocsListValue)()
        Dim PlanData As New GetPlanDocsListValue
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            Dim l_plan As New GetPlanDocsListValue
            l_plan.ErrMsg = "Session Expired"
            l_plan.Row_Count = 0
            PlanList.Add(l_plan)
            Return PlanList
        End If

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9

        Try
            Dim planQuery As String = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER (ORDER BY pln_id DESC, att_id DESC) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                        " FROM ( " &
                                            " SELECT " &
                                                   "   att.att_id                                                                                           att_id " &
                                                   " , att.description                                                                                      description " &
                                                   " , att.pln_id                                                                                           pln_id " &
                                                   " , (SELECT aty.att_typ_code FROM attachment_types aty WHERE aty.att_typ_id = att.att_typ_id)            att_typ_code " &
                                                   " , pln.pln_num                                                                                          pln_num " &
                                                   " , TO_CHAR(pln.effective_date, 'MM-DD-RRRR') || ' TO ' || TO_CHAR(pln.termination_date, 'MM-DD-RRRR')   pln_dates " &
                                            " FROM " &
                                                   " attachments   att " &
                                                   " JOIN plans    pln ON (pln.pln_id = att.pln_id) " &
                                           " WHERE " &
                                                   " att.pln_id IN " &
                                               " ( " &
                                                   " SELECT " &
                                                            " pp.pln_id " &
                                                     " FROM " &
                                                            " plan_participants   pp " &
                                                            " JOIN plans          pln ON (pln.pln_id = pp.pln_id) " &
                                                    " WHERE " &
                                                            " pp.pty_id = '" & p_pty_id & "'" &
                                                            " AND NOT EXISTS  " &
                                                       " (  " &
                                                            " SELECT " &
                                                                     " 1 " &
                                                              " FROM " &
                                                                     " plan_carriers  " &
                                                             " WHERE " &
                                                                     " pln_id = pln.pln_id  " &
                                                       " )  " &
                                                            " AND '" & p_year & "' IN (TO_CHAR(pln.effective_date, 'RRRR') , TO_CHAR(pln.termination_date, 'RRRR'))  " &
                                                  " )  " &
                                                " ) q " &
                                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            PlanCmd = New OracleCommand(planQuery, PlanCon)
            PlanCon.Open()
            daPlanDoc = New OracleDataAdapter(PlanCmd)
            daPlanDoc.Fill(dsPlanDoc)

            For Each drPlanRow As DataRow In dsPlanDoc.Tables(0).Rows
                PlanData = New GetPlanDocsListValue()
                PlanData.att_id = drPlanRow.Item("att_id").ToString
                PlanData.pln_id = drPlanRow.Item("pln_id").ToString
                PlanData.description = drPlanRow.Item("description").ToString
                PlanData.att_typ_code = drPlanRow.Item("att_typ_code").ToString
                PlanData.pln_num = drPlanRow.Item("pln_num").ToString
                PlanData.pln_dates = drPlanRow.Item("pln_dates").ToString
                PlanData.Row_Count = drPlanRow.Item("rows_count")
                PlanData.ErrMsg = "SUCCESS"
                PlanList.Add(PlanData)
            Next


            If PlanList.Count = 0 Then
                PlanData = New GetPlanDocsListValue
                PlanData.ErrMsg = "NO RECORD"
                PlanList.Add(PlanData)
            End If

        Catch ex As Exception
            PlanData = New GetPlanDocsListValue
            PlanData.ErrMsg = ex.Message.Replace("""", "'")
            PlanList.Add(PlanData)
        Finally
            If CBool(PlanCon.State) Then
                daPlanDoc.Dispose()
                dsPlanDoc.Dispose()
                PlanCmd.Dispose()
                PlanCon.Close()
            End If
        End Try

        Return PlanList
    End Function

    'Created by siddharth.R - (04-25-2016) for allow call type column
    <WebMethod(EnableSession:=True)>
    Public Shared Function AllowEditCallType() As String
        Dim con As New OracleConnection
        Dim l_SqlConnstr As New ConnString
        con.ConnectionString = l_SqlConnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim AllowQuery As String
        Dim AllowCount As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.Open()
            AllowQuery = " SELECT " &
                                  " COUNT(*) " &
                           " FROM " &
                                  " user_role_privs  u " &
                          " WHERE " &
                                  " username = USER " &
                                  " AND granted_role in ('ECS_SUPER_USER', 'ECS_CLAIM_SUPERVISOR', 'ECS_CLAIM_ADMIN') "

            cmd = New OracleCommand(AllowQuery, con)
            AllowCount = AllowCount + cmd.ExecuteScalar.ToString()

        Catch ex As Exception
            AllowCount = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return AllowCount
    End Function

    'Created by siddharth - (04-26-2016) 
    <WebMethod(EnableSession:=True)>
    Public Shared Function Manage_cust_call_editing() As String
        Dim Con As New OracleConnection
        Dim l_SqlConnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim ManageQuery As String = ""
        Dim Cust_call As String = "SUCCESS|"
        Dim drEditing As OracleDataReader

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            Con.ConnectionString = l_SqlConnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()

            ManageQuery = String.Format(" SELECT " &
                                                 " ECS_PKG.GET_ORG_USR_ID('{0}')   OrgID  " &
                                                 " , TRUNC(SYSDATE)     sys_date" &
                                          " FROM " &
                                                 " dual ", HttpContext.Current.Session("Username"))

            cmd = New OracleCommand(ManageQuery, Con)
            drEditing = cmd.ExecuteReader()

            If drEditing.HasRows Then
                drEditing.Read()
                Cust_call = Cust_call + String.Format("{0}|{1}", drEditing("OrgID").ToString, Format(drEditing("sys_date"), "MM-dd-yyyy").ToString)
                drEditing.Close()
            End If
        Catch ex As Exception
            Cust_call = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try

        Return Cust_call
    End Function

    'Created by siddharth - (04-19-2016) for getting a Customer service call record
    Public Class GetCustomerServiceListValue
        Private _cst_call_id, _cst_call_typ_id, _cs_org_usr_id, _resolv_org_usr_id, _patient_pty_id, _clm_hdr_id, _emp_pty_id, _called_by, _provider_name, _contact_info, _call_time, _cst_source, _cst_status, _needs_resolution_flag, _needs_out_corr_flag, _resolved_date, _resolver_comment, _cs_type, _cs_org_username, _claim_ref, _resol_username, _cst_call_typ_code, _ErrorMsg, _row_Count, _cs_rep_comment As String

        Public Property cst_call_id As String
            Get
                Return Me._cst_call_id
            End Get
            Set(ByVal value As String)
                If Me._cst_call_id <> value Then
                    Me._cst_call_id = value
                End If
            End Set
        End Property

        Public Property cst_call_typ_id As String
            Get
                Return Me._cst_call_typ_id
            End Get
            Set(ByVal value As String)
                If Me._cst_call_typ_id <> value Then
                    Me._cst_call_typ_id = value
                End If
            End Set
        End Property

        Public Property cs_org_usr_id As String
            Get
                Return Me._cs_org_usr_id
            End Get
            Set(ByVal value As String)
                If Me._cs_org_usr_id <> value Then
                    Me._cs_org_usr_id = value
                End If
            End Set
        End Property

        Public Property resolv_org_usr_id As String
            Get
                Return Me._resolv_org_usr_id
            End Get
            Set(ByVal value As String)
                If Me._resolv_org_usr_id <> value Then
                    Me._resolv_org_usr_id = value
                End If
            End Set
        End Property

        Public Property patient_pty_id As String
            Get
                Return Me._patient_pty_id
            End Get
            Set(ByVal value As String)
                If Me._patient_pty_id <> value Then
                    Me._patient_pty_id = value
                End If
            End Set
        End Property

        Public Property clm_hdr_id As String
            Get
                Return Me._clm_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._clm_hdr_id <> value Then
                    Me._clm_hdr_id = value
                End If
            End Set
        End Property

        Public Property emp_pty_id As String
            Get
                Return Me._emp_pty_id
            End Get
            Set(ByVal value As String)
                If Me._emp_pty_id <> value Then
                    Me._emp_pty_id = value
                End If
            End Set
        End Property

        Public Property called_by As String
            Get
                Return Me._called_by
            End Get
            Set(ByVal value As String)
                If Me._called_by <> value Then
                    Me._called_by = value
                End If
            End Set
        End Property

        Public Property provider_name As String
            Get
                Return Me._provider_name
            End Get
            Set(ByVal value As String)
                If Me._provider_name <> value Then
                    Me._provider_name = value
                End If
            End Set
        End Property

        Public Property contact_info As String
            Get
                Return Me._contact_info
            End Get
            Set(ByVal value As String)
                If Me._contact_info <> value Then
                    Me._contact_info = value
                End If
            End Set
        End Property

        Public Property call_time As String
            Get
                Return Me._call_time
            End Get
            Set(ByVal value As String)
                If Me._call_time <> value Then
                    Me._call_time = value
                End If
            End Set
        End Property

        Public Property cst_source As String
            Get
                Return Me._cst_source
            End Get
            Set(ByVal value As String)
                If Me._cst_source <> value Then
                    Me._cst_source = value
                End If
            End Set
        End Property

        Public Property cst_status As String
            Get
                Return Me._cst_status
            End Get
            Set(ByVal value As String)
                If Me._cst_status <> value Then
                    Me._cst_status = value
                End If
            End Set
        End Property

        Public Property needs_resolution_flag As String
            Get
                Return Me._needs_resolution_flag
            End Get
            Set(ByVal value As String)
                If Me._needs_resolution_flag <> value Then
                    Me._needs_resolution_flag = value
                End If
            End Set
        End Property

        Public Property needs_out_corr_flag As String
            Get
                Return Me._needs_out_corr_flag
            End Get
            Set(ByVal value As String)
                If Me._needs_out_corr_flag <> value Then
                    Me._needs_out_corr_flag = value
                End If
            End Set
        End Property

        Public Property resolved_date As String
            Get
                Return Me._resolved_date
            End Get
            Set(ByVal value As String)
                If Me._resolved_date <> value Then
                    Me._resolved_date = value
                End If
            End Set
        End Property

        Public Property resolver_comment As String
            Get
                Return Me._resolver_comment
            End Get
            Set(ByVal value As String)
                If Me._resolver_comment <> value Then
                    Me._resolver_comment = value
                End If
            End Set
        End Property

        Public Property cs_type As String
            Get
                Return Me._cs_type
            End Get
            Set(ByVal value As String)
                If Me._cs_type <> value Then
                    Me._cs_type = value
                End If
            End Set
        End Property

        Public Property cs_org_username As String
            Get
                Return Me._cs_org_username
            End Get
            Set(ByVal value As String)
                If Me._cs_org_username <> value Then
                    Me._cs_org_username = value
                End If
            End Set
        End Property

        Public Property claim_ref As String
            Get
                Return Me._claim_ref
            End Get
            Set(ByVal value As String)
                If Me._claim_ref <> value Then
                    Me._claim_ref = value
                End If
            End Set
        End Property

        Public Property resol_username As String
            Get
                Return Me._resol_username
            End Get
            Set(ByVal value As String)
                If Me._resol_username <> value Then
                    Me._resol_username = value
                End If
            End Set
        End Property

        Public Property cst_call_typ_code As String
            Get
                Return Me._cst_call_typ_code
            End Get
            Set(ByVal value As String)
                If Me._cst_call_typ_code <> value Then
                    Me._cst_call_typ_code = value
                End If
            End Set
        End Property

        Public Property ErrorMsg As String
            Get
                Return _ErrorMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrorMsg <> value Then
                    Me._ErrorMsg = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._row_Count
            End Get
            Set(ByVal value As String)
                If Me._row_Count <> value Then
                    Me._row_Count = value
                End If
            End Set
        End Property

        Public Property cs_rep_comment() As String
            Get
                Return Me._cs_rep_comment
            End Get
            Set(ByVal value As String)
                If Me._cs_rep_comment <> value Then
                    Me._cs_rep_comment = value
                End If
            End Set
        End Property
    End Class

    'Created by siddharth.R - (04-21-2016) 
    Public Class GetAccumulatorListValue
        Private _acc_name, _Limit, _plan_type, _acc_year, _acc_type, _acc_desc, _ErrMsg, _Row_count As String

        Public Property acc_name As String
            Get
                Return Me._acc_name
            End Get
            Set(ByVal value As String)
                If Me._acc_name <> value Then
                    Me._acc_name = value
                End If
            End Set
        End Property

        Public Property Limit As String
            Get
                Return Me._Limit
            End Get
            Set(ByVal value As String)
                If Me._Limit <> value Then
                    Me._Limit = value
                End If
            End Set
        End Property

        Public Property plan_type As String
            Get
                Return Me._plan_type
            End Get
            Set(ByVal value As String)
                If Me._plan_type <> value Then
                    Me._plan_type = value
                End If
            End Set
        End Property

        Public Property acc_year As String
            Get
                Return Me._acc_year
            End Get
            Set(ByVal value As String)
                If Me._acc_year <> value Then
                    Me._acc_year = value
                End If
            End Set
        End Property

        Public Property acc_type As String
            Get
                Return Me._acc_type
            End Get
            Set(ByVal value As String)
                If Me._acc_type <> value Then
                    Me._acc_type = value
                End If
            End Set
        End Property

        Public Property acc_desc As String
            Get
                Return Me._acc_desc
            End Get
            Set(ByVal value As String)
                If Me._acc_desc <> value Then
                    Me._acc_desc = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

        Public Property Row_count As String
            Get
                Return Me._Row_count
            End Get
            Set(ByVal value As String)
                If Me._Row_count <> value Then
                    Me._Row_count = value
                End If
            End Set
        End Property
    End Class

    Public Class GetPlanDocsListValue
        Private _att_id, _description, _pln_id, _att_typ_code, _pln_num, _pln_dates, _ErrMsg, _Row_Count As String

        Public Property att_id As Int32
            Get
                Return Me._att_id
            End Get
            Set(ByVal value As Int32)
                If Me._att_id <> value Then
                    Me._att_id = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property pln_id As Int32
            Get
                Return Me._pln_id
            End Get
            Set(ByVal value As Int32)
                If Me._pln_id <> value Then
                    Me._pln_id = value
                End If
            End Set
        End Property

        Public Property att_typ_code As String
            Get
                Return Me._att_typ_code
            End Get
            Set(ByVal value As String)
                If Me._att_typ_code <> value Then
                    Me._att_typ_code = value
                End If
            End Set
        End Property

        Public Property pln_num As String
            Get
                Return Me._pln_num
            End Get
            Set(ByVal value As String)
                If Me._pln_num <> value Then
                    Me._pln_num = value
                End If
            End Set
        End Property

        Public Property pln_dates As String
            Get
                Return Me._pln_dates
            End Get
            Set(ByVal value As String)
                If Me._pln_dates <> value Then
                    Me._pln_dates = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

        Public Property Row_Count As String
            Get
                Return Me._Row_Count
            End Get
            Set(ByVal value As String)
                If Me._Row_Count <> value Then
                    Me._Row_Count = value
                End If
            End Set
        End Property
    End Class

    'Added by siddharth - 04-18-2016 - END'   

    ''Added Vijayalakshmi-26-Apr-2016-Beneficiaries Window-Begin

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBeneficiaries(ByVal prtBnfID As String, ByVal plnPrtID As String, ByVal selectMode As String) As System.Collections.Generic.IList(Of Beneficiaries)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAltKeyValue As New OracleDataAdapter
        Dim dsAltKeyValue As New DataSet
        Dim Beneficiaries As New Beneficiaries
        Dim query As String = String.Empty
        Dim BeneficiariesList As New System.Collections.Generic.List(Of Beneficiaries)

        If HttpContext.Current.Session("username") Is Nothing Then
            Beneficiaries = New Beneficiaries
            Beneficiaries.ErrMsg = "Session Expired"
            BeneficiariesList.Add(Beneficiaries)
        End If

        Try
            con.Open()

            If selectMode = "Select" Then

                query = " SELECT " &
                                        "   prt_bnf_id                            prtBnfID" &
                                        " , primary_beneficiary_flag              primaryBenFlag" &
                                        " , relation                              relation" &
                                        " , percentage                            percentage" &
                                        " , title                                 title" &
                                        " , last_name                             LastName" &
                                        " , middle_initial                        middleInitial" &
                                        " , first_name                            firstName" &
                                        " , gender                                gender" &
                                        " , birth_date                            birthDate" &
                                        " , birth_date                            birth_date" &
                                        " , addr_line_1                           addrLine1" &
                                        " , addr_line_2                           addrLine2" &
                                        " , city                                  city" &
                                        " , state                                 state" &
                                        " , zip                                   zip" &
                                        " , home_phone_num                        homePhoNum" &
                                        " , work_phone_num                        workPhoNum" &
                                        " , cell_phone_num                        cellPhoNum" &
                                        " , email                                 email" &
                        " FROM " &
                                        " part_beneficiaries " &
                        " WHERE " &
                                        "  pln_prt_id = " & plnPrtID

            ElseIf selectMode = "Edit" Then

                query = " SELECT " &
                                        "   prt_bnf_id                            prtBnfID" &
                                        " , primary_beneficiary_flag              primaryBenFlag" &
                                        " , relation                              relation" &
                                        " , percentage                            percentage" &
                                        " , title                                 title" &
                                        " , last_name                             LastName" &
                                        " , middle_initial                        middleInitial" &
                                        " , first_name                            firstName" &
                                        " , gender                                gender" &
                                        " , birth_date                            birthDate" &
                                        " , birth_date                            birth_date" &
                                        " , addr_line_1                           addrLine1" &
                                        " , addr_line_2                           addrLine2" &
                                        " , city                                  city" &
                                        " , state                                 state" &
                                        " , zip                                   zip" &
                                        " , home_phone_num                        homePhoNum" &
                                        " , work_phone_num                        workPhoNum" &
                                        " , cell_phone_num                        cellPhoNum" &
                                        " , email                                 email" &
                        " FROM " &
                                        " part_beneficiaries " &
                        " WHERE " &
                                        " prt_bnf_id= " & prtBnfID

            End If

            cmd = New OracleCommand(query, con)
            daAltKeyValue.SelectCommand = cmd
            daAltKeyValue.Fill(dsAltKeyValue)

            For Each dr As DataRow In dsAltKeyValue.Tables(0).Rows
                Beneficiaries = New Beneficiaries

                Beneficiaries.prtBnfID = dr("prtBnfID").ToString
                Beneficiaries.primaryBenFlag = dr("primaryBenFlag").ToString
                Beneficiaries.relation = dr("relation").ToString
                Beneficiaries.percentage = dr("percentage").ToString
                Beneficiaries.title = dr("title").ToString
                Beneficiaries.LastName = dr("LastName").ToString
                Beneficiaries.middleInitial = dr("middleInitial").ToString
                Beneficiaries.firstName = dr("firstName").ToString
                Beneficiaries.gender = dr("gender").ToString
                If dr("birthDate").ToString <> "" Then
                    Beneficiaries.birthDate = Format(dr("birthDate"), "MM-dd-yyyy")
                End If
                Beneficiaries.addrLine1 = dr("addrLine1").ToString
                Beneficiaries.addrLine2 = dr("addrLine2").ToString
                Beneficiaries.city = dr("city").ToString
                Beneficiaries.state = dr("state").ToString
                Beneficiaries.zip = dr("zip").ToString
                Beneficiaries.homePhoNum = dr("homePhoNum").ToString
                Beneficiaries.workPhoNum = dr("workPhoNum").ToString
                Beneficiaries.cellPhoNum = dr("cellPhoNum").ToString
                Beneficiaries.email = dr("email").ToString
                Beneficiaries.ErrMsg = "SUCCESS"
                BeneficiariesList.Add(Beneficiaries)
            Next
        Catch ex As Exception
            Beneficiaries = New Beneficiaries
            Beneficiaries.ErrMsg = ex.Message.Replace("""", "'")
            BeneficiariesList.Add(Beneficiaries)
        Finally
            dsAltKeyValue.Clear()
            daAltKeyValue.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return BeneficiariesList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function BeneficiariesSave(ByVal mode As String, ByVal prtBenefitID As String, ByVal pri As String, ByVal relation As String, ByVal percentage As String, ByVal title As String, ByVal benLastName As String, ByVal benMI As String, ByVal firstName As String, ByVal gender As String, ByVal birthDate As String, ByVal benAddress1 As String, ByVal benAddress2 As String, ByVal city As String, ByVal state As String, ByVal zip As String, ByVal homePhoNum As String, ByVal workPhoNunm As String, ByVal cellPhoNum As String, ByVal email As String, ByVal plnPrtID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, PrtBenID As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            If mode = "Insert" Then
                query = "BEGIN " &
                            " INSERT INTO part_beneficiaries ( " &
                                            " pln_prt_id " &
                                            " , primary_beneficiary_flag " &
                                            " , relation " &
                                            " , percentage " &
                                           "  , title " &
                                           "  , last_name " &
                                           "  , middle_initial " &
                                           "  , first_name " &
                                           "  , gender " &
                                            " , birth_date " &
                                            " , addr_line_1 " &
                                           "  , addr_line_2 " &
                                            " , city " &
                                           "  , state " &
                                            " , zip " &
                                            " , home_phone_num " &
                                            " , work_phone_num " &
                                            " , cell_phone_num " &
                                            " , email " &
                           "  ) " &
                            " VALUES ( " &
                                           "   :P_PLN_PRT_ID " &
                                           "  , :P_PRIMARY_BENEFICIARY_FLAG " &
                                           "  , :P_RELATION " &
                                           "  , :P_PERCENTAGE " &
                                           "  , :P_TITLE " &
                                           "  , :P_LAST_NAME " &
                                           "  , :P_MIDDLE_INITIAL " &
                                           "  , :P_FIRST_NAME " &
                                           "  , :P_GENDER " &
                                           "  , :P_BIRTH_DATE " &
                                           "  , :P_ADDR_LINE_1 " &
                                           "  , :P_ADDR_LINE_2 " &
                                           "  , :P_CITY " &
                                           "  , :P_STATE " &
                                            " , :P_ZIP " &
                                           "  , :P_HOME_PHONE_NUM " &
                                           "  , :P_WORK_PHONE_NUM " &
                                           "  , :P_CELL_PHONE_NUM " &
                                           "  , :P_EMAIL " &
                           "  )  " &
                       " RETURNING  " &
                                       " 	prt_bnf_id " &
                         " 	 INTO " &
                                      " 	:P_PRT_BNF_ID ; " &
                               "  " &
                           " :P_MESSAGE := 'SUCCESS' ; " &
" EXCEPTION " &
               "  WHEN OTHERS THEN " &
                                " :P_MESSAGE := SQLERRM ; " &
" END ;"

            ElseIf mode = "Update" Then
                query = " BEGIN " &
                                        " UPDATE " &
                                                        " part_beneficiaries " &
                                        " SET " &
                                                        " primary_beneficiary_flag = :P_PRIMARY_BENEFICIARY_FLAG " &
                                                       "  , relation = :P_RELATION " &
                                                        " , percentage = :P_PERCENTAGE " &
                                                        " , title = :P_TITLE " &
                                                       "  , last_name = :P_LAST_NAME " &
                                                       "  , middle_initial = :P_MIDDLE_INITIAL " &
                                                        " , first_name = :P_FIRST_NAME " &
                                                        " , gender = :P_GENDER " &
                                                        " , birth_date = :P_BIRTH_DATE " &
                                                        " , addr_line_1 = :P_ADDR_LINE_1 " &
                                                        " , addr_line_2 = :P_ADDR_LINE_2 " &
                                                        " , city = :P_CITY " &
                                                        " , state = :P_STATE " &
                                                        " , zip = :P_ZIP " &
                                                        " , home_phone_num = :P_HOME_PHONE_NUM " &
                                                        " , work_phone_num = :P_WORK_PHONE_NUM " &
                                                        " , cell_phone_num = :P_CELL_PHONE_NUM " &
                                                        " , email = :P_EMAIL " &
                                        " WHERE  " &
                                                        " prt_bnf_id = :P_PRT_BNF_ID ; " &
                                     "  " &
                                              " :P_MESSAGE := 'SUCCESS' ; " &
                                " EXCEPTION " &
                                       "  WHEN OTHERS THEN " &
                                            "  :P_MESSAGE := SQLERRM ; " &
                        " END ; "
            End If


            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            If mode = "Insert" Then
                cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Number, 10).Value = plnPrtID
            End If
            If mode = "Insert" Or mode = "Update" Then
                cmd.Parameters.Add("P_PRIMARY_BENEFICIARY_FLAG", OracleType.VarChar, 240).Value = pri
                cmd.Parameters.Add("P_RELATION", OracleType.VarChar, 20).Value = relation
                cmd.Parameters.Add("P_PERCENTAGE", OracleType.VarChar, 10).Value = percentage
                cmd.Parameters.Add("P_TITLE", OracleType.VarChar, 60).Value = title
                cmd.Parameters.Add("P_LAST_NAME", OracleType.VarChar, 40).Value = benLastName
                cmd.Parameters.Add("P_MIDDLE_INITIAL", OracleType.VarChar, 10).Value = benMI
                cmd.Parameters.Add("P_FIRST_NAME", OracleType.VarChar, 40).Value = firstName
                cmd.Parameters.Add("P_GENDER", OracleType.VarChar, 600).Value = gender
                If birthDate = Nothing Then
                    cmd.Parameters.Add("P_BIRTH_DATE", OracleType.DateTime, 10).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_BIRTH_DATE", OracleType.DateTime, 10).Value = birthDate
                End If
                cmd.Parameters.Add("P_ADDR_LINE_1", OracleType.VarChar, 60).Value = benAddress1
                cmd.Parameters.Add("P_ADDR_LINE_2", OracleType.VarChar, 60).Value = benAddress2
                cmd.Parameters.Add("P_CITY", OracleType.VarChar, 30).Value = city
                cmd.Parameters.Add("P_STATE", OracleType.VarChar, 20).Value = state
                cmd.Parameters.Add("P_ZIP", OracleType.VarChar, 20).Value = zip
                cmd.Parameters.Add("P_HOME_PHONE_NUM", OracleType.VarChar, 60).Value = homePhoNum
                cmd.Parameters.Add("P_WORK_PHONE_NUM", OracleType.VarChar, 60).Value = workPhoNunm
                cmd.Parameters.Add("P_CELL_PHONE_NUM", OracleType.VarChar, 60).Value = cellPhoNum
                cmd.Parameters.Add("P_EMAIL", OracleType.VarChar, 60).Value = email
                PrtBenID = New OracleParameter("P_PRT_BNF_ID", OracleType.Number, 10)
                PrtBenID.Direction = ParameterDirection.InputOutput
                If prtBenefitID = "" Then
                    PrtBenID.Value = DBNull.Value
                Else
                    PrtBenID.Value = prtBenefitID
                End If
                cmd.Parameters.Add(PrtBenID)


                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()

                ErrMsg.Value = ErrMsg.Value.ToString().Trim()

                result = String.Format("{0}|{1}", ErrMsg.Value, PrtBenID.Value)
            End If

            If mode = "Delete" Then
                query = " DELETE FROM part_beneficiaries WHERE prt_bnf_id = " & prtBenefitID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            End If

        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Public Class Beneficiaries
        Private _prtBnfID As Int32
        Private _primaryBenFlag As String
        Private _relation As String
        Private _title As String
        Private _LastName As String
        Private _middleInitial As String
        Private _firstName As String
        Private _percentage As String
        Private _gender As String
        Private _addrLine1 As String
        Private _addrLine2 As String
        Private _city As String
        Private _state As String
        Private _zip As String
        Private _homePhoNum As String
        Private _workPhoNum As String
        Private _cellPhoNum As String
        Private _email As String
        Private _birthDate As String
        Private _errMsg As String

        Public Property prtBnfID() As Int32
            Get
                Return Me._prtBnfID
            End Get
            Set(ByVal value As Int32)
                If Me._prtBnfID <> value Then
                    Me._prtBnfID = value
                End If
            End Set
        End Property

        Public Property primaryBenFlag() As String
            Get
                Return Me._primaryBenFlag
            End Get
            Set(ByVal value As String)
                If Me._primaryBenFlag <> value Then
                    Me._primaryBenFlag = value
                End If
            End Set
        End Property

        Public Property relation() As String
            Get
                Return Me._relation
            End Get
            Set(ByVal value As String)
                If Me._relation <> value Then
                    Me._relation = value
                End If
            End Set
        End Property

        Public Property title() As String
            Get
                Return Me._title
            End Get
            Set(ByVal value As String)
                If Me._title <> value Then
                    Me._title = value
                End If
            End Set
        End Property

        Public Property LastName() As String
            Get
                Return Me._LastName
            End Get
            Set(ByVal value As String)
                If Me._LastName <> value Then
                    Me._LastName = value
                End If
            End Set
        End Property

        Public Property middleInitial() As String
            Get
                Return Me._middleInitial
            End Get
            Set(ByVal value As String)
                If Me._middleInitial <> value Then
                    Me._middleInitial = value
                End If
            End Set
        End Property

        Public Property firstName() As String
            Get
                Return Me._firstName
            End Get
            Set(ByVal value As String)
                If Me._firstName <> value Then
                    Me._firstName = value
                End If
            End Set
        End Property

        Public Property percentage() As String
            Get
                Return Me._percentage
            End Get
            Set(ByVal value As String)
                If Me._percentage <> value Then
                    Me._percentage = value
                End If
            End Set
        End Property

        Public Property gender() As String
            Get
                Return Me._gender
            End Get
            Set(ByVal value As String)
                If Me._gender <> value Then
                    Me._gender = value
                End If
            End Set
        End Property

        Public Property addrLine1() As String
            Get
                Return Me._addrLine1
            End Get
            Set(ByVal value As String)
                If Me._addrLine1 <> value Then
                    Me._addrLine1 = value
                End If
            End Set
        End Property

        Public Property addrLine2() As String
            Get
                Return Me._addrLine2
            End Get
            Set(ByVal value As String)
                If Me._addrLine2 <> value Then
                    Me._addrLine2 = value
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

        Public Property homePhoNum() As String
            Get
                Return Me._homePhoNum
            End Get
            Set(ByVal value As String)
                If Me._homePhoNum <> value Then
                    Me._homePhoNum = value
                End If
            End Set
        End Property

        Public Property workPhoNum() As String
            Get
                Return Me._workPhoNum
            End Get
            Set(ByVal value As String)
                If Me._workPhoNum <> value Then
                    Me._workPhoNum = value
                End If
            End Set
        End Property

        Public Property cellPhoNum() As String
            Get
                Return Me._cellPhoNum
            End Get
            Set(ByVal value As String)
                If Me._cellPhoNum <> value Then
                    Me._cellPhoNum = value
                End If
            End Set
        End Property

        Public Property email() As String
            Get
                Return Me._email
            End Get
            Set(ByVal value As String)
                If Me._email <> value Then
                    Me._email = value
                End If
            End Set
        End Property

        Public Property birthDate() As String
            Get
                Return Me._birthDate
            End Get
            Set(ByVal value As String)
                If Me._birthDate <> value Then
                    Me._birthDate = value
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

    Protected Sub rgBeneficiaries_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBeneficiaries.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgBeneficiaries.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Beneficiaries"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    ''Added Vijayalakshmi-26-Apr-2016-Beneficiaries Window-End

    '' Added by Yogesh - customer service - More button - Begin

    Protected Sub rgBenefit_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBenefit.PreRender
        If Request("Context") = "View" And hfEnrollWindowTitle.Value = "View Enrollment" Then
            rgBenefit.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton").Visible = False
            TryCast(rgBenefit.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("InitInsertButton"), LinkButton).Text = "Benefit Verification"
            TryCast(rgBenefit.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
            TryCast(rgBenefit.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBenefitSel(ByVal CustBeneFitId As String) As System.Collections.Generic.IList(Of BenefitVerifications)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdBenVer As New OracleCommand
        Dim daBenVer As New OracleDataAdapter
        Dim dsBenVer As New DataSet()
        Dim CustBenVerification As New System.Collections.Generic.List(Of BenefitVerifications)
        Dim query As String = String.Empty
        Dim whereCond As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            Dim l_BenVerification As New BenefitVerifications
            l_BenVerification.ErrMsg = "Session Experied"
            CustBenVerification.Add(l_BenVerification)
            Return CustBenVerification
        End If

        If CustBeneFitId <> "" Then
            query = " SELECT " &
                                    " cbv.ben_ver_id " &
                                    " , cbv.question " &
                                    " , cbv.entered_proc_code " &
                                    " , cbv.entered_pos_code " &
                                    " , cbv.entered_dx_code " &
                                    " , cbv.ben_id " &
                                    " , cbv.acc_lvl_id " &
                                    " , cbv.copay " &
                                    " , cbv.deductible " &
                                    " , cbv.co_insurance " &
                                    " , cbv.oop " &
                                    " , cbv.max_limits " &
                                    " , cbv.cs_rep_comment " &
                                    " , cbv.cst_resp_id " &
                                    " , cbv.cst_call_id " &
                                    " , csrc.cst_response_code " &
                                    " , csrc.description " &
                                    " , al.acc_lvl_code " &
                                    " , bc.ben_code " &
                                    " , bc.ben_id " &
                                    " , DECODE( " &
                                            " ( SELECT COUNT(*) FROM cs_sugg_ben_codes WHERE ben_ver_id = cbv.ben_ver_id ) " &
                                            " , 0 " &
                                            " , 'GUI_ITEM_FONT' " &
                                            " , 'BLACK_ON_YELLOW' " &
                           " ) color_cs_sugg_ben_button " &
                    " FROM " &
                                    " cust_benefit_verifications cbv " &
                                    " LEFT JOIN cust_service_response_codes csrc ON ( csrc.cst_resp_id = cbv.cst_resp_id ) " &
                                    " LEFT JOIN accrual_levels al ON ( al.acc_lvl_id = cbv.acc_lvl_id ) " &
                                    " LEFT JOIN benefit_codes bc ON ( bc.ben_id = cbv.ben_id ) " &
                    " WHERE " &
                                    " cbv.cst_call_id = " & CustBeneFitId
            Try
                cmdBenVer = New OracleCommand(query, con)
                daBenVer.SelectCommand = cmdBenVer
                daBenVer.Fill(dsBenVer)
                For Each drBenVerif As DataRow In dsBenVer.Tables(0).Rows
                    Dim l_BenVerification = New BenefitVerifications
                    l_BenVerification = New BenefitVerifications
                    l_BenVerification.ben_ver_id = drBenVerif("ben_ver_id")
                    l_BenVerification.question = drBenVerif("question").ToString
                    l_BenVerification.entered_proc_code = drBenVerif("entered_proc_code").ToString
                    l_BenVerification.entered_pos_code = drBenVerif("entered_pos_code").ToString
                    l_BenVerification.entered_dx_code = drBenVerif("entered_dx_code").ToString
                    l_BenVerification.copay = drBenVerif("copay").ToString
                    l_BenVerification.deductible = drBenVerif("deductible").ToString
                    l_BenVerification.co_insurance = drBenVerif("co_insurance").ToString
                    l_BenVerification.oop = drBenVerif("oop").ToString
                    l_BenVerification.max_limits = drBenVerif("max_limits").ToString
                    l_BenVerification.cs_rep_comment = drBenVerif("cs_rep_comment").ToString
                    l_BenVerification.cst_response_code = drBenVerif("cst_response_code").ToString
                    If drBenVerif("cst_resp_id").ToString <> "" Then
                        l_BenVerification.cst_resp_id = drBenVerif("cst_resp_id").ToString
                    Else
                        l_BenVerification.cst_resp_id = ""
                    End If
                    l_BenVerification.description = drBenVerif("description").ToString
                    l_BenVerification.acc_lvl_code = drBenVerif("acc_lvl_code").ToString
                    If drBenVerif("acc_lvl_id").ToString <> "" Then
                        l_BenVerification.acc_lvl_id = drBenVerif("acc_lvl_id").ToString
                    Else
                        l_BenVerification.acc_lvl_id = ""
                    End If
                    l_BenVerification.ben_code = drBenVerif("ben_code").ToString
                    If drBenVerif("ben_id").ToString <> "" Then
                        l_BenVerification.ben_id = drBenVerif("ben_id").ToString
                    Else
                        l_BenVerification.ben_id = ""
                    End If
                    l_BenVerification.color_cs_sugg_ben_button = drBenVerif("color_cs_sugg_ben_button").ToString
                    l_BenVerification.ErrMsg = "SUCCESS"
                    CustBenVerification.Add(l_BenVerification)
                Next

                If CustBenVerification.Count = 0 Then
                    Dim l_BenVerification = New BenefitVerifications
                    l_BenVerification.ErrMsg = "NO RECORD"
                    CustBenVerification.Add(l_BenVerification)
                End If
            Catch ex As Exception
                Dim l_BenVerification = New BenefitVerifications
                l_BenVerification.ErrMsg = ex.Message.ToString.Replace("""", "'")
                CustBenVerification.Add(l_BenVerification)
            Finally
                dsBenVer.Clear()
                daBenVer.Dispose()
                cmdBenVer.Dispose()
                con.Close()
            End Try
        Else
            query = ""
        End If

        Return CustBenVerification
    End Function

    Public Class BenefitVerifications
        Private _ben_ver_id As Int32
        Private _question As String
        Private _entered_proc_code As String
        Private _entered_pos_code As String
        Private _entered_dx_code As String
        Private _ben_id As String
        Private _acc_lvl_id As String
        Private _copay As String
        Private _deductible As String
        Private _co_insurance As String
        Private _oop As String
        Private _max_limits As String
        Private _cs_rep_comment As String
        Private _cst_resp_id As String
        Private _cst_call_id As Int32
        Private _cst_response_code As String
        Private _description As String
        Private _acc_lvl_code As String
        Private _ben_code As String
        Private _color_cs_sugg_ben_button As String
        Private _errMsg As String

        Public Property ben_ver_id() As Int32
            Get
                Return Me._ben_ver_id
            End Get
            Set(ByVal value As Int32)
                If Me._ben_ver_id <> value Then
                    Me._ben_ver_id = value
                End If
            End Set
        End Property

        Public Property question() As String
            Get
                Return Me._question
            End Get
            Set(ByVal value As String)
                If Me._question <> value Then
                    Me._question = value
                End If
            End Set
        End Property

        Public Property entered_proc_code() As String
            Get
                Return Me._entered_proc_code
            End Get
            Set(ByVal value As String)
                If Me._entered_proc_code <> value Then
                    Me._entered_proc_code = value
                End If
            End Set
        End Property

        Public Property entered_pos_code() As String
            Get
                Return Me._entered_pos_code
            End Get
            Set(ByVal value As String)
                If Me._entered_pos_code <> value Then
                    Me._entered_pos_code = value
                End If
            End Set
        End Property

        Public Property entered_dx_code() As String
            Get
                Return Me._entered_dx_code
            End Get
            Set(ByVal value As String)
                If Me._entered_dx_code <> value Then
                    Me._entered_dx_code = value
                End If
            End Set
        End Property

        Public Property ben_id() As String
            Get
                Return Me._ben_id
            End Get
            Set(ByVal value As String)
                If Me._ben_id <> value Then
                    Me._ben_id = value
                End If
            End Set
        End Property

        Public Property acc_lvl_id() As String
            Get
                Return Me._acc_lvl_id
            End Get
            Set(ByVal value As String)
                If Me._acc_lvl_id <> value Then
                    Me._acc_lvl_id = value
                End If
            End Set
        End Property

        Public Property copay() As String
            Get
                Return Me._copay
            End Get
            Set(ByVal value As String)
                If Me._copay <> value Then
                    Me._copay = value
                End If
            End Set
        End Property

        Public Property deductible() As String
            Get
                Return Me._deductible
            End Get
            Set(ByVal value As String)
                If Me._deductible <> value Then
                    Me._deductible = value
                End If
            End Set
        End Property

        Public Property co_insurance() As String
            Get
                Return Me._co_insurance
            End Get
            Set(ByVal value As String)
                If Me._co_insurance <> value Then
                    Me._co_insurance = value
                End If
            End Set
        End Property

        Public Property oop() As String
            Get
                Return Me._oop
            End Get
            Set(ByVal value As String)
                If Me._oop <> value Then
                    Me._oop = value
                End If
            End Set
        End Property

        Public Property max_limits() As String
            Get
                Return Me._max_limits
            End Get
            Set(ByVal value As String)
                If Me._max_limits <> value Then
                    Me._max_limits = value
                End If
            End Set
        End Property

        Public Property cs_rep_comment() As String
            Get
                Return Me._cs_rep_comment
            End Get
            Set(ByVal value As String)
                If Me._cs_rep_comment <> value Then
                    Me._cs_rep_comment = value
                End If
            End Set
        End Property

        Public Property cst_resp_id() As String
            Get
                Return Me._cst_resp_id
            End Get
            Set(ByVal value As String)
                If Me._cst_resp_id <> value Then
                    Me._cst_resp_id = value
                End If
            End Set
        End Property

        Public Property cst_call_id() As Int32
            Get
                Return Me._cst_call_id
            End Get
            Set(ByVal value As Int32)
                If Me._cst_call_id <> value Then
                    Me._cst_call_id = value
                End If
            End Set
        End Property

        Public Property cst_response_code() As String
            Get
                Return Me._cst_response_code
            End Get
            Set(ByVal value As String)
                If Me._cst_response_code <> value Then
                    Me._cst_response_code = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property acc_lvl_code() As String
            Get
                Return Me._acc_lvl_code
            End Get
            Set(ByVal value As String)
                If Me._acc_lvl_code <> value Then
                    Me._acc_lvl_code = value
                End If
            End Set
        End Property

        Public Property ben_code() As String
            Get
                Return Me._ben_code
            End Get
            Set(ByVal value As String)
                If Me._ben_code <> value Then
                    Me._ben_code = value
                End If
            End Set
        End Property

        Public Property color_cs_sugg_ben_button() As String
            Get
                Return Me._color_cs_sugg_ben_button
            End Get
            Set(ByVal value As String)
                If Me._color_cs_sugg_ben_button <> value Then
                    Me._color_cs_sugg_ben_button = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function InsertUpdDelBenefitVerification(ByVal mode As String, ByVal question As String, ByVal entered_proc_code As String, ByVal entered_pos_code As String, ByVal entered_dx_code As String, ByVal ben_id As String, ByVal acc_lvl_id As String, ByVal copay As String, ByVal deductible As String, ByVal co_insurance As String, ByVal oop As String, ByVal max_limits As String, ByVal cs_rep_comment As String, ByVal cst_resp_id As String, ByVal cst_call_id As String, ByVal deletBerVenId As Int32, ByVal benverid As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_SqlConnStr As New ConnString
        Dim InsertBenVerificationQuery As String = ""
        Dim msg As New OracleParameter
        Dim ben_ver_id As New OracleParameter
        Dim proc_code As New OracleParameter
        Dim pros_code As New OracleParameter
        Dim dx_code As New OracleParameter

        Dim BenVerificationInsert As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Experied"
        End If


        Try
            con.ConnectionString = l_SqlConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()

            InsertBenVerificationQuery = " BEGIN " &
                                            " IF :P_MODE = 'INSERT' THEN " &
                                                  " INSERT INTO " &
                                         " cust_benefit_verifications ( " &
                                                                         " question " &
                                                                         " , entered_proc_code " &
                                                                         " , entered_pos_code " &
                                                                         " , entered_dx_code " &
                                                                         " , ben_id " &
                                                                         " , acc_lvl_id " &
                                                                         " , copay " &
                                                                         " , deductible " &
                                                                         " , co_insurance " &
                                                                         " , oop " &
                                                                         " , max_limits " &
                                                                         " , cs_rep_comment " &
                                                                         " , cst_resp_id " &
                                                                         " , cst_call_id " &
                                                                        " ) " &
                                             " VALUES ( " &
                                                                    " :P_QUESTION " &
                                                                 " , :P_ENTERED_PROC_CODE " &
                                                                 " , :P_ENTERED_POS_CODE " &
                                                                 " , :P_ENTERED_DX_CODE " &
                                                                 " , :P_BEN_ID " &
                                                                 " , :P_ACC_LVL_ID " &
                                                                 " , :P_COPAY " &
                                                                 " , :P_DEDUCTIBLE " &
                                                                 " , :P_CO_INSURANCE " &
                                                                 " , :P_OOP " &
                                                                 " , :P_MAX_LIMITS " &
                                                                 " , :P_CS_REP_COMMENT " &
                                                                 " , :P_CST_RESP_ID " &
                                                                 " , :P_CST_CALL_ID " &
                                                                  " )" &
                                          " RETURNING " &
                                                            "  BEN_VER_ID " &
                                                         "  , entered_proc_code " &
                                                         " , entered_pos_code " &
                                                         " , entered_dx_code " &
                                    " INTO " &
                                                     "  :P_BEN_VER_ID " &
                                                     " , :P_ENTERED_PROC_CODE " &
                                                     " , :P_ENTERED_POS_CODE " &
                                                     " , :P_ENTERED_DX_CODE ;" &
                                 " ELSIF :P_MODE = 'UPDATE' THEN " &
                                             " UPDATE " &
                                                     " cust_benefit_verifications " &
                                             " SET " &
                                                         " question                 = :P_QUESTION " &
                                                         " , entered_proc_code       = :P_ENTERED_PROC_CODE " &
                                                         " , entered_pos_code        = :P_ENTERED_POS_CODE " &
                                                         " , entered_dx_code         = :P_ENTERED_DX_CODE " &
                                                         " , ben_id                  = :P_BEN_ID " &
                                                         " , acc_lvl_id              = :P_ACC_LVL_ID " &
                                                         " , copay                   = :P_COPAY " &
                                                         " , deductible              = :P_DEDUCTIBLE " &
                                                         " , co_insurance            = :P_CO_INSURANCE " &
                                                         " , oop                     = :P_OOP " &
                                                         " , max_limits              = :P_MAX_LIMITS " &
                                                         " , cs_rep_comment          = :P_CS_REP_COMMENT " &
                                                         " , cst_resp_id             = :P_CST_RESP_ID " &
                                                         " , cst_call_id             = :P_CST_CALL_ID " &
                                             " WHERE " &
                                                           " ben_ver_id = :P_BEN_VER_ID ; " &
                                    " END IF; " &
                                        " :P_MESSAGE := 'SUCCESS' ;" &
                                    " Exception " &
                                 " WHEN OTHERS THEN " &
                                         " :P_MESSAGE := SQLERRM ; " &
                                       " END; "


            cmd = New OracleCommand(InsertBenVerificationQuery, con)

            cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = mode





            If mode = "INSERT" Or mode = "UPDATE" Then
                If question = "" Then
                    cmd.Parameters.Add("P_QUESTION", OracleType.VarChar).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_QUESTION", OracleType.VarChar).Value = question
                End If




                proc_code = New OracleParameter("P_ENTERED_PROC_CODE", OracleType.Char, 60)
                If entered_proc_code <> "" Then
                    proc_code.Value = entered_proc_code
                Else
                    proc_code.Value = DBNull.Value
                End If
                proc_code.Direction = Data.ParameterDirection.InputOutput
                cmd.Parameters.Add(proc_code)

                pros_code = New OracleParameter("P_ENTERED_POS_CODE", OracleType.Char, 20)
                If entered_pos_code <> "" Then
                    pros_code.Value = entered_pos_code
                Else
                    pros_code.Value = DBNull.Value
                End If
                pros_code.Direction = Data.ParameterDirection.InputOutput
                cmd.Parameters.Add(pros_code)

                dx_code = New OracleParameter("P_ENTERED_DX_CODE", OracleType.Char, 60)
                If entered_dx_code <> "" Then
                    dx_code.Value = entered_dx_code
                Else
                    dx_code.Value = DBNull.Value
                End If
                dx_code.Direction = Data.ParameterDirection.InputOutput
                cmd.Parameters.Add(dx_code)

                If ben_id = "" Then
                    cmd.Parameters.Add("P_BEN_ID", OracleType.Number).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_BEN_ID", OracleType.Number).Value = ben_id
                End If


                If acc_lvl_id = "" Then
                    cmd.Parameters.Add("P_ACC_LVL_ID", OracleType.Number).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_ACC_LVL_ID", OracleType.Number).Value = acc_lvl_id
                End If


                If copay = "" Then
                    cmd.Parameters.Add("P_COPAY", OracleType.VarChar).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_COPAY", OracleType.VarChar).Value = copay
                End If


                If deductible = "" Then
                    cmd.Parameters.Add("P_DEDUCTIBLE", OracleType.VarChar).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_DEDUCTIBLE", OracleType.VarChar).Value = deductible
                End If

                If co_insurance = "" Then
                    cmd.Parameters.Add("P_CO_INSURANCE", OracleType.VarChar).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_CO_INSURANCE", OracleType.VarChar).Value = co_insurance
                End If

                If oop = "" Then
                    cmd.Parameters.Add("P_OOP", OracleType.VarChar).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_OOP", OracleType.VarChar).Value = oop
                End If

                If max_limits = "" Then
                    cmd.Parameters.Add("P_MAX_LIMITS", OracleType.VarChar).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_MAX_LIMITS", OracleType.VarChar).Value = max_limits
                End If

                If cs_rep_comment = "" Then
                    cmd.Parameters.Add("P_CS_REP_COMMENT", OracleType.VarChar).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_CS_REP_COMMENT", OracleType.VarChar).Value = cs_rep_comment
                End If

                If cst_resp_id = "" Then
                    cmd.Parameters.Add("P_CST_RESP_ID", OracleType.Number).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_CST_RESP_ID", OracleType.Number).Value = cst_resp_id
                End If

                cmd.Parameters.Add("P_CST_CALL_ID", OracleType.Number).Value = cst_call_id

                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                msg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(msg)

                ben_ver_id = New OracleParameter("P_BEN_VER_ID", OracleType.Number, 10)
                ben_ver_id.Direction = Data.ParameterDirection.InputOutput
                If benverid = "" Then
                    ben_ver_id.Value = DBNull.Value
                Else
                    ben_ver_id.Value = benverid
                End If
                cmd.Parameters.Add(ben_ver_id)

                cmd.ExecuteNonQuery()

                proc_code.Value = proc_code.Value.ToString().Trim()
                pros_code.Value = pros_code.Value.ToString().Trim()
                dx_code.Value = dx_code.Value.ToString().Trim()
                msg.Value = msg.Value.ToString().Trim()

                BenVerificationInsert = String.Format("{0}|{1}|{2}|{3}", ben_ver_id.Value, pros_code.Value, dx_code.Value, proc_code.Value).ToString
            End If


            If mode = "DELETE" Then
                InsertBenVerificationQuery = " DELETE FROM cust_benefit_verifications WHERE ben_ver_id =  " & deletBerVenId
                cmd = New OracleCommand(InsertBenVerificationQuery, con)
                cmd.ExecuteNonQuery()
            End If
        Catch ex As Exception
            BenVerificationInsert = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return BenVerificationInsert
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function Pop_cs_sugg_ben_codes(ByVal Ben_ver_id As String, ByVal pos_code As String, ByVal Dx_code As String, ByVal proc_code As String, ByVal cust_type_id As String, ByVal pty_id As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection

        Dim cmd As New OracleCommand

        Dim l_allow_benefit As String = ""
        Dim Query As String = ""
        Dim Ben_id As OracleParameter
        Dim Ben_code As OracleParameter
        Dim Count As OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Experied"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()

            Query = " DECLARE " &
                                                " l_rel_code	relationship_types.rel_code%TYPE ; " &
                                                           " l_age               NUMBER ; " &
                                                           " l_pln_clm_info_id   NUMBER ; " &
                                                           " l_ben_sch_id        NUMBER ; " &
                                                           " l_cnt               NUMBER ; " &
                                                           " l_gender           VARCHAR2(5) ;" &
                                               " BEGIN " &
                                                           " DELETE FROM cs_sugg_ben_codes WHERE ben_ver_id = :P_BEN_VER_ID; " &
                                                           " /* Find the age of the party */ " &
                                                           " l_age := bil_pkg.get_age_pty ( :P_CUST_PTY_ID, TRUNC(SYSDATE)); " &
                                                           " /* Get the Current Medical Plan ID for this party */ " &
                                                              " FOR rec IN  " &
                                                                            " (SELECT " &
                                                                                      " pci.pln_clm_info_id " &
                                                                                      " , pci.ben_sch_id " &
                                                                               " FROM " &
                                                                                      " plan_participants            pp " &
                                                                                      " , plans                      p " &
                                                                                      " , plan_types                 pt " &
                                                                                      " , plan_claim_info            pci " &
                                                                              " WHERE " &
                                                                                      " pp.pty_id = :P_CUST_PTY_ID " &
                                                                                      " AND pp.pln_id = p.pln_id " &
                                                                                      " AND p.pln_typ_id = pt.pln_typ_id " &
                                                                                      " AND pt.pln_typ_code = 'MEDICAL' " &
                                                                                      " AND p.pln_id = pci.pln_id " &
                                                                                      " AND pp.effective_date <= NVL(pp.termination_date, pp.effective_date) " &
                                                                                      " AND TRUNC(SYSDATE) BETWEEN pp.effective_date AND NVL(pp.termination_date, p.termination_date) " &
                                                                           " ORDER BY " &
                                                                                      " pp.effective_date DESC ) LOOP " &
                                                                                      " l_pln_clm_info_id := rec.pln_clm_info_id ; " &
                                                                                      " l_ben_sch_id := rec.ben_sch_id ; " &
                                                                                      " EXIT; " &
                                                                      " END LOOP rec; " &
                                                                                      " IF :P_CUST_PTY_ID = :P_PTY_ID THEN " &
                                                                                                 " l_rel_code := 'SELF' ; " &
                                                                                          " ELSE " &
                                                                                                 " SELECT rt.rel_code INTO l_rel_code " &
                                                                                                 " FROM party_relationships pr, relationship_types rt " &
                                                                                                 " WHERE pr.principal_pty_id = :P_PTY_ID " &
                                                                                                 " AND pr.related_pty_id = :P_CUST_PTY_ID " &
                                                                                                 " AND pr.rel_typ_id = rt.rel_typ_id ; " &
                                                                                      " END IF ; " &
                                                    " SELECT pty.gender INTO l_gender FROM parties pty WHERE pty.pty_id = :P_PTY_ID ; " &
                                                    " ben_rul_pkg.cs_benefit_coder " &
                                                                                     " ( P_BEN_VER_ID      => :P_BEN_VER_ID " &
                                                                                     " , P_PRC_CODE        => :P_PROC_CODE " &
                                                                                     " , P_POS_CODE        => :P_POS_CODE " &
                                                                                     " , P_DX_CODE         => :P_DX_CODES " &
                                                                                     " , P_AGE             => l_age " &
                                                                                     " , P_GENDER          => l_gender " &
                                                                                     " , P_REL_CODE        => l_rel_code " &
                                                                                     " , P_PLN_CLM_INFO_ID => l_pln_clm_info_id " &
                                                                                     " , P_BEN_SCH_ID      => l_ben_sch_id); " &
                                                                          " /* If there is only one benefit code, update the benefit code */ " &
                                                                                        " SELECT " &
                                                                                                 " count(*) " &
                                                                                          " INTO " &
                                                                                                 " l_cnt " &
                                                                                          " FROM " &
                                                                                                 " cs_sugg_ben_codes " &
                                                                                         " WHERE " &
                                                                                                 " ben_ver_id = :P_BEN_VER_ID ; " &
                                                                                         " IF l_cnt = 1 THEN " &
                                                                                                 " SELECT " &
                                                                                                          " csbc.ben_id " &
                                                                                                          " , bc.ben_code " &
                                                                                                   " INTO " &
                                                                                                          " :P_BEN_ID " &
                                                                                                          " , :P_BEN_CODE " &
                                                                                                   " FROM " &
                                                                                                          " cs_sugg_ben_codes csbc " &
                                                                                                          " , benefit_codes bc " &
                                                                                                  " WHERE " &
                                                                                                          " ben_ver_id = :P_BEN_VER_ID " &
                                                                                                          " AND bc.ben_id = csbc.ben_id ; " &
                                                                                        " END IF ; " &
                                              " /* Apply color to the button based on the count */ " &
                                              " :P_CLR_CNT := l_cnt ; " &
                                    " EXCEPTION " &
                                                " WHEN OTHERS THEN " &
                                                    " ROLLBACK ; " &
                                              " END ; "

            cmd = New OracleCommand(Query, con)

            cmd.Parameters.Add("P_CUST_PTY_ID", OracleType.Int32).Value = cust_type_id
            cmd.Parameters.Add("P_PTY_ID", OracleType.Int32).Value = pty_id
            cmd.Parameters.Add("P_BEN_VER_ID", OracleType.VarChar, 10).Value = Ben_ver_id
            cmd.Parameters.Add("P_PROC_CODE", OracleType.VarChar).Value = proc_code
            cmd.Parameters.Add("P_POS_CODE", OracleType.VarChar).Value = pos_code
            cmd.Parameters.Add("P_DX_CODES", OracleType.VarChar).Value = Dx_code


            Ben_id = New OracleParameter("P_BEN_ID", OracleType.Char, 20)
            Ben_id.Direction = ParameterDirection.Output
            cmd.Parameters.Add(Ben_id)

            Ben_code = New OracleParameter("P_BEN_CODE", OracleType.Char, 20)
            Ben_code.Direction = ParameterDirection.Output
            cmd.Parameters.Add(Ben_code)

            Count = New OracleParameter("P_CLR_CNT", OracleType.Int32, 20)
            Count.Direction = ParameterDirection.Output
            cmd.Parameters.Add(Count)

            cmd.ExecuteNonQuery()
            Ben_id.Value = Ben_id.Value.ToString().Trim()
            Ben_code.Value = Ben_code.Value.ToString().Trim()

            l_allow_benefit = String.Format("{0}|{1}|{2}", Ben_id.Value, Ben_code.Value, Count.Value).ToString()

        Catch ex As Exception
            l_allow_benefit = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_allow_benefit
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPosCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " &
                         " pos_code " &
                         " , description " &
                  " FROM " &
                         " place_of_services " &
              " ORDER BY " &
                         " pos_code "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daPosCode As New OracleDataAdapter(cmd)
        Dim dtPoscode As New DataTable()

        Try
            con.Open()
            daPosCode.Fill(dtPoscode)
            For Each dtRow As DataRow In dtPoscode.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pos_code").ToString()
                itemData.Value = dtRow("pos_code").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                itemData.Attributes("pos_code") = dtRow("pos_code").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtPoscode.Dispose()
            daPosCode.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAccLevel(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString


        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " &
                         " acc_lvl_id " &
                         " , acc_lvl_code " &
                  " FROM " &
                         " accrual_levels  " &
              " ORDER BY " &
                         " acc_lvl_code "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daAccLevel As New OracleDataAdapter(cmd)
        Dim dtAccLevel As New DataTable()

        Try

            con.Open()
            daAccLevel.Fill(dtAccLevel)
            For Each dtRow As DataRow In dtAccLevel.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("acc_lvl_code").ToString()
                itemData.Value = dtRow("acc_lvl_id").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtAccLevel.Dispose()
            daAccLevel.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBenefitCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " &
                         " ben_id " &
                         " , ben_code " &
                         " , description " &
                  " FROM " &
                         " benefit_codes  " &
              " ORDER BY " &
                         " ben_code "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daBenefitCodes As New OracleDataAdapter(cmd)
        Dim dtBenefitCodes As New DataTable()

        Try

            con.Open()
            daBenefitCodes.Fill(dtBenefitCodes)
            For Each dtRow As DataRow In dtBenefitCodes.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("ben_code").ToString()
                itemData.Value = dtRow("ben_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtBenefitCodes.Dispose()
            daBenefitCodes.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function

    '<WebMethod(EnableSession:=True)> _
    'Public Shared Function GetCsSuggBenCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
    '    Dim comboData As New RadComboBoxData()
    '    Dim itemData As RadComboBoxItemData
    '    Dim result As New Generic.List(Of RadComboBoxItemData)
    '    Dim query As String
    '    Dim l_sqlConnStr As New ConnString

    '    If HttpContext.Current.Session("UserName") Is Nothing Then
    '        itemData = New RadComboBoxItemData()
    '        itemData.Text = "Session Expired"
    '        itemData.Value = "0"
    '        result.Add(itemData)
    '        comboData.Items = result.ToArray()
    '        Return comboData
    '    End If

    '    query = " SELECT " & _
    '                     " csbc.cs_sugg_ben_id " & _
    '                     " , bc.ben_id " & _
    '                     " , bc.ben_code " & _
    '                     " , bc.description " & _
    '              " FROM " & _
    '                    "  cs_sugg_ben_codes    	csbc " & _
    '                    " JOIN benefit_codes     bc    ON  (csbc.ben_id=bc.ben_id) " & _
    '             " WHERE " & _
    '                     " csbc.ben_ver_id = " & context("BenVerId")


    '    Dim con As New OracleConnection
    '    con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
    '    Dim cmd As New OracleCommand(query, con)
    '    Dim daCsSuggBenCodes As New OracleDataAdapter(cmd)
    '    Dim dtCsSuggBenCodes As New DataTable()

    '    Try

    '        con.Open()
    '        daCsSuggBenCodes.Fill(dtCsSuggBenCodes)
    '        For Each dtRow As DataRow In dtCsSuggBenCodes.Rows
    '            itemData = New RadComboBoxItemData()
    '            itemData.Text = dtRow("ben_code").ToString()
    '            itemData.Value = dtRow("ben_id").ToString()
    '            itemData.Attributes("description") = dtRow("description").ToString()
    '            result.Add(itemData)
    '        Next
    '        comboData.Items = result.ToArray()
    '    Catch ex As Exception
    '        itemData = New RadComboBoxItemData()
    '        itemData.Text = "Error"
    '        itemData.Value = "0"
    '        itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
    '        result.Add(itemData)
    '        comboData.Items = result.ToArray()
    '    Finally
    '        dtCsSuggBenCodes.Dispose()
    '        daCsSuggBenCodes.Dispose()
    '        con.Close()
    '        cmd.Dispose()
    '    End Try

    '    Return comboData
    'End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetResponseCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " &
                         " cst_resp_id " &
                         " , cst_response_code " &
                         " , description " &
                  " FROM " &
                         " cust_service_response_codes  " &
              " ORDER BY " &
                         " cst_response_code "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daResponseCodes As New OracleDataAdapter(cmd)
        Dim dtResponseCodes As New DataTable()

        Try
            con.Open()
            daResponseCodes.Fill(dtResponseCodes)
            For Each dtRow As DataRow In dtResponseCodes.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("cst_response_code").ToString()
                itemData.Value = dtRow("cst_resp_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtResponseCodes.Dispose()
            daResponseCodes.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function
    '' Added by Yogesh - customer service - More button - End

    '***************************Malathy - Flex - Begin ********************
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetFlexContribution(ByVal pln_prt_id As Int32) As System.Collections.Generic.IList(Of FlexContribution)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daFlxCon As New OracleDataAdapter
        Dim dsFlxCon As New DataSet()
        Dim FlexContributionList As New System.Collections.Generic.List(Of FlexContribution)
        Dim l_FlexContribution As New FlexContribution
        Dim query As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_FlexContribution = New FlexContribution
            l_FlexContribution.ErrMsg = "Session Expired"
            FlexContributionList.Add(l_FlexContribution)
        End If

        Try
            query = " SELECT " &
                                " pca.prt_con_amt_id " &
                                " , pca.amount " &
                                " , pca.effective_date " &
                                " , pca.termination_date " &
                                " , pca.remarks " &
                                " , pca.pln_prt_id " &
                                " , pca.flx_ben_id " &
                                " , fbt.flx_ben_type " &
                " FROM " &
                                " part_contribution_amounts pca " &
                                " JOIN flex_benefit_types fbt ON ( fbt.flx_ben_id = pca.flx_ben_id ) " &
                " WHERE " &
                                " pca.pln_prt_id = :P_PLN_PRT_ID " &
                " ORDER BY " &
                                " pca.effective_date DESC, pca.termination_date DESC "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Number).Value = pln_prt_id
            daFlxCon.SelectCommand = cmd
            daFlxCon.Fill(dsFlxCon)

            For Each drFlxcon As DataRow In dsFlxCon.Tables(0).Rows
                l_FlexContribution = New FlexContribution
                l_FlexContribution.prt_con_amt_id = drFlxcon("prt_con_amt_id").ToString
                l_FlexContribution.amount = String.Format("{0:n}", drFlxcon("amount"))
                If drFlxcon("effective_date").ToString <> "" Then
                    l_FlexContribution.effective_date = Format(drFlxcon("effective_date"), "MM-dd-yyyy")
                Else
                    l_FlexContribution.effective_date = ""
                End If
                If drFlxcon("termination_date").ToString <> "" Then
                    l_FlexContribution.termination_date = Format(drFlxcon("termination_date"), "MM-dd-yyyy")
                Else
                    l_FlexContribution.termination_date = ""
                End If
                l_FlexContribution.remarks = drFlxcon("remarks").ToString
                l_FlexContribution.pln_prt_id = drFlxcon("pln_prt_id").ToString
                l_FlexContribution.flx_ben_id = drFlxcon("flx_ben_id").ToString
                l_FlexContribution.flx_ben_type = drFlxcon("flx_ben_type").ToString
                l_FlexContribution.ErrMsg = "SUCCESS"
                FlexContributionList.Add(l_FlexContribution)
            Next
        Catch ex As Exception
            l_FlexContribution = New FlexContribution
            l_FlexContribution.ErrMsg = ex.Message.ToString.Replace("""", "'")
            FlexContributionList.Add(l_FlexContribution)
        Finally
            dsFlxCon.Clear()
            daFlxCon.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return FlexContributionList
    End Function

    Public Class FlexContribution
        Private _prt_con_amt_id As String
        Private _amount As String
        Private _effective_date As String
        Private _termination_date As String
        Private _remarks As String
        Private _pln_prt_id As String
        Private _flx_ben_id As String
        Private _flx_ben_type As String
        Private _errMsg As String

        Public Property prt_con_amt_id() As String
            Get
                Return Me._prt_con_amt_id
            End Get
            Set(ByVal value As String)
                If Me._prt_con_amt_id <> value Then
                    Me._prt_con_amt_id = value
                End If
            End Set
        End Property

        Public Property amount() As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property

        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property

        Public Property remarks() As String
            Get
                Return Me._remarks
            End Get
            Set(ByVal value As String)
                If Me._remarks <> value Then
                    Me._remarks = value
                End If
            End Set
        End Property

        Public Property pln_prt_id() As String
            Get
                Return Me._pln_prt_id
            End Get
            Set(ByVal value As String)
                If Me._pln_prt_id <> value Then
                    Me._pln_prt_id = value
                End If
            End Set
        End Property

        Public Property flx_ben_id() As String
            Get
                Return Me._flx_ben_id
            End Get
            Set(ByVal value As String)
                If Me._flx_ben_id <> value Then
                    Me._flx_ben_id = value
                End If
            End Set
        End Property

        Public Property flx_ben_type() As String
            Get
                Return Me._flx_ben_type
            End Get
            Set(ByVal value As String)
                If Me._flx_ben_type <> value Then
                    Me._flx_ben_type = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetFlexConPrt(ByVal pln_prt_id As Int32) As System.Collections.Generic.IList(Of FlexConPrt)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daFlxConPrt As New OracleDataAdapter
        Dim dsFlxConPrt As New DataSet()
        Dim FlexConPrtList As New System.Collections.Generic.List(Of FlexConPrt)
        Dim l_FlexConPrt As New FlexConPrt
        Dim query As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_FlexConPrt = New FlexConPrt
            l_FlexConPrt.ErrMsg = "Session Expired"
            FlexConPrtList.Add(l_FlexConPrt)
        End If


        Try
            query = " SELECT * FROM ( " &
                                                        " SELECT " &
                                                                        " q.* " &
                                                                        ", rownum row_num " &
                                                        " FROM ( " &
                                                                 " SELECT " &
                                                                        " pc.prt_con_id " &
                                                                        " , pc.pln_prt_id " &
                                                                        " , pc.pln_pay_id " &
                                                                        " , pc.flx_ben_id " &
                                                                        " , pc.contribution_date " &
                                                                        " , pc.amount " &
                                                                        " , pc.memo " &
                                                                        " , pc.auto_generated_flag " &
                                                                        " , fbt.flx_ben_type " &
                                                                " FROM " &
                                                                        " participant_contributions pc " &
                                                                        " JOIN flex_benefit_types fbt ON ( fbt.flx_ben_id = pc.flx_ben_id  " & " ) " &
                                                                " WHERE " &
                                                                        " pc.pln_prt_id = :P_PLN_PRT_ID " &
                                                                " ORDER BY " &
                                                                        " pc.contribution_date " &
                                                            " ) q " &
                                                    " ) "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Number).Value = pln_prt_id
            daFlxConPrt.SelectCommand = cmd
            daFlxConPrt.Fill(dsFlxConPrt)

            For Each drFlxcon As DataRow In dsFlxConPrt.Tables(0).Rows
                l_FlexConPrt = New FlexConPrt
                l_FlexConPrt.prt_con_id = drFlxcon("prt_con_id").ToString
                l_FlexConPrt.pln_prt_id = drFlxcon("pln_prt_id").ToString
                l_FlexConPrt.pln_pay_id = drFlxcon("pln_pay_id").ToString
                l_FlexConPrt.flx_ben_id = drFlxcon("flx_ben_id").ToString
                If drFlxcon("contribution_date").ToString <> "" Then
                    l_FlexConPrt.contribution_date = Format(drFlxcon("contribution_date"), "MM-dd-yyyy")
                End If
                l_FlexConPrt.amount = String.Format("{0:n}", drFlxcon("amount"))
                l_FlexConPrt.memo = drFlxcon("memo").ToString
                l_FlexConPrt.auto_generated_flag = drFlxcon("auto_generated_flag").ToString
                l_FlexConPrt.flx_ben_type = drFlxcon("flx_ben_type").ToString
                l_FlexConPrt.row_num = drFlxcon("row_num").ToString
                l_FlexConPrt.ErrMsg = "SUCCESS"
                FlexConPrtList.Add(l_FlexConPrt)
            Next
        Catch ex As Exception
            l_FlexConPrt = New FlexConPrt
            l_FlexConPrt.ErrMsg = ex.Message.ToString.Replace("""", "'")
            FlexConPrtList.Add(l_FlexConPrt)
        Finally
            dsFlxConPrt.Clear()
            daFlxConPrt.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return FlexConPrtList
    End Function

    Public Class FlexConPrt
        Private _prt_con_id As String
        Private _pln_prt_id As String
        Private _pln_pay_id As String
        Private _flx_ben_id As String
        Private _contribution_date As String
        Private _amount As String
        Private _memo As String
        Private _auto_generated_flag As String
        Private _flx_ben_type As String
        Private _row_num As String
        Private _errMsg As String

        Public Property prt_con_id() As String
            Get
                Return Me._prt_con_id
            End Get
            Set(ByVal value As String)
                If Me._prt_con_id <> value Then
                    Me._prt_con_id = value
                End If
            End Set
        End Property

        Public Property pln_prt_id() As String
            Get
                Return Me._pln_prt_id
            End Get
            Set(ByVal value As String)
                If Me._pln_prt_id <> value Then
                    Me._pln_prt_id = value
                End If
            End Set
        End Property

        Public Property pln_pay_id() As String
            Get
                Return Me._pln_pay_id
            End Get
            Set(ByVal value As String)
                If Me._pln_pay_id <> value Then
                    Me._pln_pay_id = value
                End If
            End Set
        End Property

        Public Property flx_ben_id() As String
            Get
                Return Me._flx_ben_id
            End Get
            Set(ByVal value As String)
                If Me._flx_ben_id <> value Then
                    Me._flx_ben_id = value
                End If
            End Set
        End Property

        Public Property contribution_date() As String
            Get
                Return Me._contribution_date
            End Get
            Set(ByVal value As String)
                If Me._contribution_date <> value Then
                    Me._contribution_date = value
                End If
            End Set
        End Property

        Public Property amount() As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property

        Public Property memo() As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
                End If
            End Set
        End Property

        Public Property auto_generated_flag() As String
            Get
                Return Me._auto_generated_flag
            End Get
            Set(ByVal value As String)
                If Me._auto_generated_flag <> value Then
                    Me._auto_generated_flag = value
                End If
            End Set
        End Property

        Public Property flx_ben_type() As String
            Get
                Return Me._flx_ben_type
            End Get
            Set(ByVal value As String)
                If Me._flx_ben_type <> value Then
                    Me._flx_ben_type = value
                End If
            End Set
        End Property

        Public Property row_num() As String
            Get
                Return Me._row_num
            End Get
            Set(ByVal value As String)
                If Me._row_num <> value Then
                    Me._row_num = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageFlxConPrt(ByVal l_PrtConId As String, ByVal pln_prt_id As String, ByVal flx_ben_id As String, ByVal contribution_date As String, ByVal amount As String, ByVal memo As String, ByVal auto_generated_flag As String, ByVal Mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim PrtConId As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            Dim query As String = " BEGIN " &
                                        " IF :P_MODE = 'INSERT' THEN " &
                                                " INSERT INTO " &
                                                        " participant_contributions  " &
                                                        " ( " &
                                                                " pln_prt_id " &
                                                                " , flx_ben_id " &
                                                                " , contribution_date " &
                                                                " , amount " &
                                                                " , memo " &
                                                                " , auto_generated_flag " &
                                                          " ) " &
                                                        " VALUES ( " &
                                                                " :P_PLN_PRT_ID " &
                                                                " , :P_FLX_BEN_ID " &
                                                                " , :P_CONTRIBUTION_DATE " &
                                                                " , :P_AMOUNT " &
                                                                " , :P_MEMO " &
                                                                ", :P_AUTO_GENERATED_FLAG " &
                                                            " ) " &
                                                              " RETURNING prt_con_id INTO :P_PRT_CON_ID ; " &
                                        " ELSIF :P_MODE = 'UPDATE' THEN " &
                                                " UPDATE " &
                                                            " participant_contributions " &
                                                " SET " &
                                                            " contribution_date = :P_CONTRIBUTION_DATE " &
                                                            " , amount = :P_AMOUNT " &
                                                            " , memo = :P_MEMO " &
                                                " WHERE " &
                                                            " prt_con_id = :P_PRT_CON_ID ; " &
                                        " ELSIF :P_MODE = 'DELETE' THEN " &
                                                " DELETE FROM participant_contributions WHERE prt_con_id = :P_PRT_CON_ID ;  " &
                                        " END IF ; " &
                                        " :P_MESSAGE := 'SUCCESS';  " &
                                    " EXCEPTION " &
                                                " WHEN OTHERS THEN " &
                                                        " :P_MESSAGE :=  SQLERRM ; " &
                                    " END ;  "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            PrtConId = New OracleParameter("P_PRT_CON_ID", OracleType.Number, 10)
            PrtConId.Direction = ParameterDirection.InputOutput
            If l_PrtConId = "" Then
                PrtConId.Value = DBNull.Value
            Else
                PrtConId.Value = l_PrtConId
            End If
            cmd.Parameters.Add(PrtConId)
            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Number, 10).Value = IIf(pln_prt_id <> "", pln_prt_id, DBNull.Value)
            cmd.Parameters.Add("P_FLX_BEN_ID", OracleType.Number, 10).Value = IIf(flx_ben_id <> "", flx_ben_id, DBNull.Value)
            cmd.Parameters.Add("P_CONTRIBUTION_DATE", OracleType.DateTime).Value = IIf(contribution_date <> "", contribution_date, DBNull.Value)
            cmd.Parameters.Add("P_AMOUNT", OracleType.VarChar, 20).Value = IIf(amount <> "", amount, DBNull.Value)
            cmd.Parameters.Add("P_MEMO", OracleType.VarChar, 80).Value = IIf(memo <> "", memo, DBNull.Value)
            cmd.Parameters.Add("P_AUTO_GENERATED_FLAG", OracleType.VarChar, 1).Value = auto_generated_flag
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value <> "SUCCESS" Then
                result = ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + PrtConId.Value.ToString
                End If
            End If
        Catch ex As Exception
            Return ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageFlex(ByVal l_PrtConAmtId As String, ByVal pln_prt_id As String, ByVal flx_ben_id As String, ByVal plnEffDate As String, ByVal plnTermDate As String, ByVal EffDate As String, ByVal TermDate As String, ByVal amount As String, ByVal remark As String, ByVal plnPartEffDate As String, ByVal plnPartTermDate As String, ByVal Mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim PrtConAmtId As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim query As String = ""
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            If Mode = "INSERT" Then
                query = " DECLARE " &
                               "  l_pln_eff_date 	date ; " &
                               " l_pln_term_date    date ; " &
                               " l_term_date     	date ;     " &
                        " BEGIN " &
                        " /* -- WHEN-VALIDATE-RECORD - validate contribution amount */ " &
                                    " BEGIN " &
                                            " flex_pkg.validate_allowed_amt(:P_PLN_PRT_ID, " &
                                                                            " :P_AMOUNT, " &
                                                                            " :P_FLX_BEN_ID) ; " &
                        " EXCEPTION " &
                                " WHEN OTHERS THEN " &
                                               " :P_MESSAGE := SQLERRM ; " &
                                               " RETURN ; " &
                        " END; " &
                            " /* -- WHEN-VALIDATE-RECORD - Validate Dates */ " &
                        " BEGIN " &
                                " l_pln_eff_date  := :P_PLN_EFFECTIVE_DATE ; " &
                                " l_pln_term_date := :P_PLN_TERMINATION_DATE ; " &
                                "  /* -- get the default termination date for reporting locations  */  " &
                                " IF  :P_TERMINATION_DATE IS NOT NULL THEN " &
                                               " l_term_date := :P_PLN_PART_TERMINATION_DATE ; " &
                                " ELSE " &
                                               " l_term_date := l_pln_term_date ; " &
                               " END IF ; " &
                                " /* -- Participants dates should not be overlapping the  */ " &
                                " /* -- plan dates  */ " &
                                " IF ecs_pkg.dates_within_range(:P_EFFECTIVE_DATE,  " &
                                              "  NVL(:P_TERMINATION_DATE, l_term_date), " &
                                              " :P_PLN_PART_EFFECTIVE_DATE,  " &
                                              "  NVL(:P_PLN_PART_TERMINATION_DATE, l_pln_term_date)) = ecs_pkg.const_false THEN " &
                                               " :P_MESSAGE :=  'The Contribution dates should be effective and termed with in the Participant dates' ; " &
                                               " RETURN ; " &
                               " END IF ; " &
               " END; " &
                                " INSERT INTO part_contribution_amounts ( " &
                                                " amount " &
                                                " , effective_date " &
                                                " , termination_date " &
                                                " , remarks " &
                                                " , pln_prt_id " &
                                                " , flx_ben_id " &
                               " ) " &
                                " VALUES ( " &
                                                " :P_AMOUNT " &
                                                " , :P_EFFECTIVE_DATE " &
                                                " , :P_TERMINATION_DATE " &
                                                " , :P_REMARKS " &
                                                " , :P_PLN_PRT_ID " &
                                                " ,  :P_FLX_BEN_ID " &
                                " )" &
                                "RETURNING " &
                                       " prt_con_amt_id " &
                                 " INTO" &
                                       " :P_PRT_CON_AMT_ID ; " &
                                  " :P_MESSAGE := 'SUCCESS';  " &
            " EXCEPTION " &
               " WHEN OTHERS THEN " &
                                " :P_MESSAGE := SQLERRM ; " &
                                " ROLLBACK ; " &
            " END ; "

            ElseIf Mode = "UPDATE" Then
                query = " DECLARE " &
                                    " l_pln_eff_date                date ; " &
                                    " l_pln_term_date               date ; " &
                                    " l_term_date                   date ; " &
                                    " l_old_term_date               date ; " &
                                    " l_old_eff_date                date ; " &
                                    " l_old_amount                  number ; " &
                                    " l_tot_cont_amt                number; " &
                                    " l_tot_paid_amt                number; " &
                                    " l_count                       number;  " &
                        " BEGIN " &
                                " /* -- WHEN-VALIDATE-RECORD - validate contribution amount */ " &
                                " BEGIN " &
                                        " flex_pkg.validate_allowed_amt(:P_PLN_PRT_ID, " &
                                                                        " :P_AMOUNT, " &
                                                                        " :P_FLX_BEN_ID) ; " &
                                " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := SQLERRM ; " &
                                                " RETURN ; " &
                                        " END; " &
                                        " /* -- WHEN-VALIDATE-RECORD - Validate Dates  */ " &
                                " BEGIN " &
                                        " l_pln_eff_date  := :P_PLN_EFFECTIVE_DATE ; " &
                                        " l_pln_term_date := :P_PLN_TERMINATION_DATE ; " &
                                        " /* -- get the default termination date for reporting locations  */ " &
                                        " IF  :P_TERMINATION_DATE IS NOT NULL THEN " &
                                                " l_term_date := :P_PLN_PART_TERMINATION_DATE ; " &
                                        " ELSE " &
                                                " l_term_date := l_pln_term_date ; " &
                                        " END IF ; " &
                                        " /* -- Participants dates should not be overlapping the  */  " &
                                        " /* -- plan dates  */ " &
                                        " IF ecs_pkg.dates_within_range(:P_EFFECTIVE_DATE,  " &
                                                                        " NVL(:P_TERMINATION_DATE, l_term_date), " &
                                                                        " :P_PLN_PART_EFFECTIVE_DATE,  " &
                                                                        " NVL(:P_PLN_PART_TERMINATION_DATE, l_pln_term_date)) = ecs_pkg.const_false THEN " &
                                                                        " :P_MESSAGE :=  'The Contribution dates should be effective and termed with in the Participant dates' ; " &
                                                                        " RETURN ; " &
                                        " END IF ; " &
                                " END; " &
                                " /* -- Getting old database values  */ " &
                                " SELECT " &
                                        " amount " &
                                        " , effective_date " &
                                        " , termination_date " &
                                " INTO " &
                                        " l_old_amount " &
                                        " , l_old_eff_date " &
                                        " , l_old_term_date " &
                                " FROM " &
                                        " part_contribution_amounts " &
                                " WHERE " &
                                        " prt_con_amt_id = :P_PRT_CON_AMT_ID ; " &
                                " /* -- Update statement  */ " &
                                " UPDATE " &
                                        " part_contribution_amounts " &
                                " SET " &
                                        " amount =:P_AMOUNT " &
                                        " , effective_date = :P_EFFECTIVE_DATE	 " &
                                        " , termination_date = :P_TERMINATION_DATE " &
                                        " , remarks =:P_REMARKS " &
                                " WHERE " &
                                        " prt_con_amt_id = :P_PRT_CON_AMT_ID ; " &
                                " /*    -- Event -> POST-UPDATE -> Cleanup any contributions after term date  */ " &
                                " BEGIN " &
                                " /* -- This routine will update the amount if changed */ " &
                                " /* -- Delete contribution records when retro-actively terminated */ " &
                                " /* -- */ " &
                                " /* -- */ " &
                                " /* -- Delete contribution record */ " &
                                " /* -- Commented below line since this value is taken using query before updating */ " &
                                " /* --l_old_term_date := GET_ITEM_PROPERTY('part_contribution_amounts.termination_date', DATABASE_VALUE) ; */ " &
                                " /* -- Check if the termination date changed */ " &
                                " IF NVL( :P_TERMINATION_DATE, ecs_pkg.infinite_date) <>  " &
                                        " NVL(l_old_term_date, ecs_pkg.infinite_date) THEN " &
                                " /* -- Do not allow removing of a termination date */ " &
                                                " IF :P_TERMINATION_DATE IS NULL THEN " &
                                                                " ROLLBACK ; " &
                                                                " :P_MESSAGE :=  'Can not undo a termination date' ; " &
                                                                " RETURN ; " &
                                                " ELSE " &
                                                            " /* -- Delete any MBI Debit Card Txns for this Plan Participant for FSA -- begin - kksri added on 09-26-2006 */ " &
                                                            " DELETE FROM " &
                                                                    " mbi_elig_txn_events     mete " &
                                                            " WHERE " &
                                                                    " mete.prt_con_id IN (     " &
                                                                                " SELECT " &
                                                                                            " pc.prt_con_id " &
                                                                                " FROM " &
                                                                                            " participant_contributions   pc     " &
                                                                                            " , flex_benefit_types        fbt " &
                                                                                " WHERE " &
                                                                                            " pc.pln_prt_id = :P_PLN_PRT_ID " &
                                                                                            " AND pc.flx_ben_id = :P_FLX_BEN_ID " &
                                                                                            " AND pc.auto_generated_flag = 'Y'  " &
                                                                                            " AND EXISTS ( " &
                                                                                                        " SELECT  " &
                                                                                                                    " 1  " &
                                                                                                        " FROM  " &
                                                                                                                    " plan_payroll_schedules  pps " &
                                                                                                        " WHERE  " &
                                                                                                                    " pps.pln_pay_id = pc.pln_pay_id " &
                                                                                                                    " AND pps.calendar_date > TRUNC(:P_TERMINATION_DATE) " &
                                                                                                        " )  " &
                                                                                    " AND pc.flx_ben_id = fbt.flx_ben_id " &
                                                                                    " AND fbt.mbi_plan_type = 'FSA' " &
                                                                                    " ); " &
                                                        " /* -- Delete any MBI Debit Card Txns for this Plan Participant for FSA -- end - kksri added on 09-26-2006 */ " &
                                                        " /* -- Delete all payroll contributions made after the term date */ " &
                                                        " DELETE FROM participant_contributions pc " &
                                                        " WHERE pln_prt_id = :P_PLN_PRT_ID " &
                                                                " AND flx_ben_id = :P_FLX_BEN_ID " &
                                                                " AND auto_generated_flag = 'Y'  " &
                                                                " AND EXISTS (SELECT 1 FROM plan_payroll_schedules " &
                                                                            " WHERE pln_pay_id = pc.pln_pay_id " &
                                                                                    " AND calendar_date > TRUNC(:P_TERMINATION_DATE)) ; " &
                                                    " END IF ; " &
                                        " END IF ; " &
                                        " /* -- Commented below line since this value is taken using query before updating */ " &
                                        " /* --l_old_eff_date := GET_ITEM_PROPERTY('part_contribution_amounts.effective_date', DATABASE_VALUE) ; */ " &
                                        " /* -- Check if the termination date changed */ " &
                                        " IF NVL(:P_EFFECTIVE_DATE, ecs_pkg.infinite_date) <>  " &
                                                " NVL(l_old_eff_date, ecs_pkg.infinite_date) THEN " &
                                        " /* -- Do not allow removing of a termination date */ " &
                                                " IF :P_EFFECTIVE_DATE IS NULL THEN " &
                                                        " ROLLBACK ; " &
                                                        " :P_MESSAGE :=  'Can not undo a effective date' ; " &
                                                        " RETURN ; " &
                                                " ELSE " &
                                                        " /* -- Delete any MBI Debit Card Txns for this Plan Participant for FSA -- begin - kksri added on 09-26-2006 */ " &
                                                        " DELETE FROM " &
                                                                    " mbi_elig_txn_events     mete " &
                                                        " WHERE " &
                                                                    " mete.prt_con_id IN (     " &
                                                                                        " SELECT " &
                                                                                                " pc.prt_con_id " &
                                                                                        " FROM " &
                                                                                                " participant_contributions   pc     " &
                                                                                                " , flex_benefit_types        fbt " &
                                                                                        " WHERE " &
                                                                                                " pc.pln_prt_id =  :P_PLN_PRT_ID " &
                                                                                                " AND pc.flx_ben_id = :P_FLX_BEN_ID " &
                                                                                                " AND pc.auto_generated_flag = 'Y'  " &
                                                                                                " AND EXISTS ( " &
                                                                                                                " SELECT  " &
                                                                                                                        " 1  " &
                                                                                                                " FROM  " &
                                                                                                                        " plan_payroll_schedules  pps " &
                                                                                                                " WHERE  " &
                                                                                                                        " pps.pln_pay_id = pc.pln_pay_id " &
                                                                                                                        " AND pps.calendar_date < TRUNC(:P_EFFECTIVE_DATE) " &
                                                                                                                " )  " &
                                                                                                " AND pc.flx_ben_id = fbt.flx_ben_id " &
                                                                                                " AND fbt.mbi_plan_type = 'FSA' " &
                                                                                        " ); " &
                                            " /* -- Delete any MBI Debit Card Txns for this Plan Participant for FSA -- end - kksri added on 09-26-2006 */ " &
                                            " /* -- Delete all payroll contributions made after the term date */ " &
                                            " DELETE FROM participant_contributions pc " &
                                            " WHERE pln_prt_id = :P_PLN_PRT_ID " &
                                                    " AND flx_ben_id = :P_FLX_BEN_ID " &
                                                    " AND auto_generated_flag = 'Y'  " &
                                                    " AND EXISTS (SELECT 1 FROM plan_payroll_schedules " &
                                                                " WHERE pln_pay_id = pc.pln_pay_id " &
                                                                        " AND calendar_date < TRUNC(:P_EFFECTIVE_DATE)) ; " &
                                        " END IF ; " &
                                    " END IF ; " &
                                    " /* -- update contribution amount */ " &
                                    " /* -- Commented below line since this value is taken using query before updating */ " &
                                    " /* --l_old_amount := GET_ITEM_PROPERTY('part_contribution_amounts.amount', DATABASE_VALUE) ; */ " &
                                    " /* -- Check if the termination date changed */ " &
                                    " IF NVL(:P_AMOUNT, 0) <> NVL(l_old_amount, 0) THEN " &
                                    " /* -- Delete all payroll contributions made after the term date   */  " &
                                            " SELECT pln.termination_date " &
                                            " INTO   l_pln_term_date " &
                                            " FROM   plan_participants pp, plans pln " &
                                            " WHERE  pp.pln_prt_id =  :P_PLN_PRT_ID " &
                                                    " AND    pp.pln_id     = pln.pln_id; " &
                                            " SELECT count(*) " &
                                            " INTO   l_count " &
                                            " FROM   participant_contributions pc " &
                                            " WHERE  pln_prt_id =  :P_PLN_PRT_ID " &
                                                    " AND    flx_ben_id = :P_FLX_BEN_ID " &
                                                    " AND    EXISTS (SELECT 1 FROM plan_payroll_schedules " &
                                                                    " WHERE pln_pay_id = pc.pln_pay_id " &
                                                                            " AND  trunc(calendar_date) between :P_EFFECTIVE_DATE " &
                                                                            " AND     nvl(:P_TERMINATION_DATE,l_pln_term_date) ); " &
                                            " l_tot_cont_amt :=  :P_AMOUNT* l_count; " &
                                            " l_tot_paid_amt :=   flex_pkg.get_flx_ben_paid(:P_PLN_PRT_ID,:P_FLX_BEN_ID,:P_EFFECTIVE_DATE,nvl(:P_TERMINATION_DATE,l_pln_term_date)+90); " &
                                            " IF l_tot_cont_amt >= l_tot_paid_amt then " &
                                                    " UPDATE participant_contributions pc " &
                                                    " SET amount = :P_AMOUNT " &
                                                        " WHERE pln_prt_id = :P_PLN_PRT_ID " &
                                                                " AND flx_ben_id = :P_FLX_BEN_ID " &
                                                                " AND TRUNC(contribution_date) <= TRUNC(:P_TERMINATION_DATE) " &
                                                                " AND auto_generated_flag = 'Y' ; " &
                                            " ELSE " &
                                                    " ROLLBACK ; " &
                                                    " :P_MESSAGE :=  'Contribution ('||to_char(l_tot_cont_amt)||') should be greater than or equal to Claims paid so far ('||to_char(l_tot_paid_amt)||')' ; " &
                                                    " RETURN ; " &
                                            " END IF; " &
                                    " END IF ; " &
                            " END ; " &
                                    " :P_MESSAGE := 'SUCCESS';  " &
                    " EXCEPTION " &
                                    " WHEN OTHERS THEN " &
                                            " :P_MESSAGE :=  SQLERRM ;  " &
                                            " ROLLBACK ; " &
                    " END; "
            ElseIf Mode = "DELETE" Then
                query = " BEGIN " &
                            " DELETE FROM part_contribution_amounts WHERE prt_con_amt_id =  :P_PRT_CON_AMT_ID ; " &
                            " :P_MESSAGE := 'SUCCESS';  " &
                        " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                            " :P_MESSAGE := SQLERRM ; " &
                            " ROLLBACK ; " &
                        " END ; "

            End If

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            If Mode = "UPDATE" Or Mode = "INSERT" Then
                PrtConAmtId = New OracleParameter("P_PRT_CON_AMT_ID", OracleType.Number, 10)
                PrtConAmtId.Direction = ParameterDirection.InputOutput
                If l_PrtConAmtId = "" Then
                    PrtConAmtId.Value = DBNull.Value
                Else
                    PrtConAmtId.Value = l_PrtConAmtId
                End If
                cmd.Parameters.Add(PrtConAmtId)
                cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Number, 10).Value = IIf(pln_prt_id <> "", pln_prt_id, DBNull.Value)
                cmd.Parameters.Add("P_AMOUNT", OracleType.Number, 12).Value = IIf(amount <> "", amount, DBNull.Value)
                cmd.Parameters.Add("P_REMARKS", OracleType.VarChar, 30).Value = IIf(remark <> "", remark, DBNull.Value)
                cmd.Parameters.Add("P_FLX_BEN_ID", OracleType.Number, 10).Value = IIf(flx_ben_id <> "", flx_ben_id, DBNull.Value)
                cmd.Parameters.Add("P_PLN_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(plnEffDate <> "", plnEffDate, DBNull.Value)
                cmd.Parameters.Add("P_PLN_TERMINATION_DATE", OracleType.DateTime).Value = IIf(plnTermDate <> "", plnTermDate, DBNull.Value)
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(EffDate <> "", EffDate, DBNull.Value)
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = IIf(TermDate <> "", TermDate, DBNull.Value)
                cmd.Parameters.Add("P_PLN_PART_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(plnPartEffDate <> "", plnPartEffDate, DBNull.Value)
                cmd.Parameters.Add("P_PLN_PART_TERMINATION_DATE", OracleType.DateTime).Value = IIf(plnPartTermDate <> "", plnPartTermDate, DBNull.Value)
            End If

            If Mode = "DELETE" Then
                cmd.Parameters.Add("P_PRT_CON_AMT_ID", OracleType.Number, 10).Value = IIf(l_PrtConAmtId <> "", l_PrtConAmtId, DBNull.Value)
            End If
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value <> "SUCCESS" Then
                result = ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + PrtConAmtId.Value.ToString
                End If
            End If
        Catch ex As Exception
            Return ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function


    '***************************Malathy - Flex - End ********************

    '***************************Nandhini R - Guardian Class - Start **********************

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGuardianClass(ByVal GrpInsID As Int32) As System.Collections.Generic.IList(Of GuardianClassList)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daGuardClass As New OracleDataAdapter
        Dim dsGuardClass As New DataSet()
        Dim GuardianClassList As New System.Collections.Generic.List(Of GuardianClassList)
        Dim l_GuardianClass As GuardianClassList
        Dim query As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GuardianClass = New GuardianClassList
            l_GuardianClass.ErrMsg = "Session Expired"
            GuardianClassList.Add(l_GuardianClass)
            Return GuardianClassList
        End If

        Try
            con.Open()
            query = " SELECT " &
                            "   gc.guar_cls_id " &
                            " , gc.class_code " &
                            " , gc.description " &
                            " , gigc.grp_ins_guar_cls_id " &
                            " , TO_CHAR ( gigc.effective_date,'MM-DD-YYYY' )   effective_date " &
                            " , TO_CHAR ( gigc.termination_date,'MM-DD-YYYY' ) termination_date " &
                            " , gigc.grp_ins_id " &
                     " FROM " &
                            " grp_ins_guar_classes  gigc " &
                            " JOIN guardian_classes gc ON ( gc.guar_cls_id = gigc.guar_cls_id ) " &
                    " WHERE " &
                            " gigc.grp_ins_id =   " & GrpInsID &
                    " ORDER BY  effective_date desc, termination_date desc "

            cmd = New OracleCommand(query, con)
            daGuardClass.SelectCommand = cmd
            daGuardClass.Fill(dsGuardClass)

            For Each drGuardClass As DataRow In dsGuardClass.Tables(0).Rows
                l_GuardianClass = New GuardianClassList
                l_GuardianClass.grp_ins_guar_cls_id = drGuardClass("grp_ins_guar_cls_id").ToString
                l_GuardianClass.guar_cls_id = drGuardClass("guar_cls_id").ToString
                l_GuardianClass.grp_ins_id = drGuardClass("grp_ins_id").ToString
                l_GuardianClass.class_code = drGuardClass("class_code").ToString
                l_GuardianClass.description = drGuardClass("description").ToString
                l_GuardianClass.effective_date = drGuardClass("effective_date").ToString
                If Not drGuardClass("termination_date").ToString Is DBNull.Value Then
                    l_GuardianClass.termination_date = drGuardClass("termination_date").ToString
                Else
                    l_GuardianClass.termination_date = " "
                End If
                l_GuardianClass.ErrMsg = "SUCCESS"
                GuardianClassList.Add(l_GuardianClass)
            Next
        Catch ex As Exception
            l_GuardianClass = New GuardianClassList
            l_GuardianClass.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GuardianClassList.Add(l_GuardianClass)
        Finally
            dsGuardClass.Clear()
            daGuardClass.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GuardianClassList
    End Function

    Public Class GuardianClassList
        Private _grp_ins_guar_cls_id As String
        Private _guar_cls_id As String
        Private _grp_ins_id As String
        Private _class_code As String
        Private _description As String
        Private _effective_date As String
        Private _termination_date As String
        Private _ErrMsg As String

        Public Property grp_ins_guar_cls_id As String
            Get
                Return Me._grp_ins_guar_cls_id
            End Get
            Set(ByVal value As String)
                If Me._grp_ins_guar_cls_id <> value Then
                    Me._grp_ins_guar_cls_id = value
                End If
            End Set
        End Property

        Public Property guar_cls_id As String
            Get
                Return Me._guar_cls_id
            End Get
            Set(ByVal value As String)
                If Me._guar_cls_id <> value Then
                    Me._guar_cls_id = value
                End If
            End Set
        End Property

        Public Property grp_ins_id As String
            Get
                Return Me._grp_ins_id
            End Get
            Set(ByVal value As String)
                If Me._grp_ins_id <> value Then
                    Me._grp_ins_id = value
                End If
            End Set
        End Property

        Public Property class_code As String
            Get
                Return Me._class_code
            End Get
            Set(ByVal value As String)
                If Me._class_code <> value Then
                    Me._class_code = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property effective_date As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property termination_date As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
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
    Public Shared Function GuardianClassSave(ByVal Grp_Ins_Guar_Cls_Id As String, ByVal GrpInsId As String, ByVal Guar_Cls_Id As String, ByVal Eff_Date As String, ByVal Term_Date As String, ByVal Mode As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim message, P_GrpInsGuarClsId As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "ERROR|Session Expired"
            Return retVal
        End If

        Try
            con.Open()

            query = " DECLARE " &
                            " l_err_point	NUMBER := 0 ; " &
                    " BEGIN " &
                            " IF :P_MODE = 'INSERT' THEN " &
                                    " l_err_point := 1 ; " &
                                    " INSERT INTO " &
                                            " grp_ins_guar_classes " &
                                                "( " &
                                                    " grp_ins_id " &
                                                    " , guar_cls_id " &
                                                    " , effective_date " &
                                                    " , termination_date " &
                                                " ) " &
                                    " VALUES " &
                                                " ( " &
                                                    "   :P_GRP_INS_ID " &
                                                    " , :P_GUAR_CLS_ID " &
                                                    " , :P_EFFECTIVE_DATE " &
                                                    " , :P_TERMINATION_DATE " &
                                                "  ) " &
                                    " RETURNING " &
                                                " grp_ins_guar_cls_id " &
                                    " INTO " &
                                                " :P_GRP_INS_GUAR_CLS_ID ; " &
                            " ELSIF :P_MODE = 'UPDATE' THEN " &
                                    " l_err_point := 2 ; " &
                                    " UPDATE " &
                                            " grp_ins_guar_classes " &
                                    " SET " &
                                            " effective_date	    = :P_EFFECTIVE_DATE " &
                                            " , termination_date	= :P_TERMINATION_DATE " &
                                    " WHERE " &
                                            " grp_ins_guar_cls_id   = :P_GRP_INS_GUAR_CLS_ID ; " &
                            " ELSIF :P_MODE = 'DELETE' THEN " &
                                    " l_err_point := 3 ; " &
                                    " DELETE FROM grp_ins_guar_classes WHERE grp_ins_guar_cls_id = :P_GRP_INS_GUAR_CLS_ID ; " &
                            " END IF ; " &
                            " :P_MESSAGE:= 'SUCCESS' ; " &
                    " EXCEPTION " &
                            " WHEN OTHERS THEN " &
                                " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE GRP_INS_GUAR_CLASSES -  ' || SQLERRM ; " &
                            " ROLLBACK ; " &
                    " END ; "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_GRP_INS_ID", OracleType.Number, 10).Value = IIf(GrpInsId <> "", GrpInsId, DBNull.Value)
            cmd.Parameters.Add("P_GUAR_CLS_ID", OracleType.Number, 10).Value = IIf(Guar_Cls_Id <> "", Guar_Cls_Id, DBNull.Value)
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(Eff_Date <> "", Eff_Date, DBNull.Value)
            If Term_Date = "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = Term_Date
            End If
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode

            P_GrpInsGuarClsId = New OracleParameter("P_GRP_INS_GUAR_CLS_ID", OracleType.Number, 10)
            P_GrpInsGuarClsId.Direction = Data.ParameterDirection.InputOutput
            If Grp_Ins_Guar_Cls_Id = "" Then
                P_GrpInsGuarClsId.Value = DBNull.Value
            Else
                P_GrpInsGuarClsId.Value = Grp_Ins_Guar_Cls_Id
            End If
            cmd.Parameters.Add(P_GrpInsGuarClsId)
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            If message.Value.ToString <> "SUCCESS" Then
                retVal = "ERROR|" + message.Value.ToString
            Else
                retVal = retVal + "|" + P_GrpInsGuarClsId.Value.ToString
            End If

        Catch ex As Exception
            retVal = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetClassCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim l_sqlconnstr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " &
                            " guar_cls_id                                           " &
                            " , class_code                                          " &
                            " , description                                         " &
                " FROM                                                              " &
                            " guardian_classes     gc                               " &
                " WHERE                                                             " &
                        " grp_id = " & context("GrpId") &
                        " AND NOT EXISTS (                                              " &
                                        " SELECT                                    " &
                                                " 1                                 " &
                                        " FROM                                      " &
                                                "  grp_ins_guar_classes    gigc     " &
                                        " WHERE                                     " &
                                                " gigc.guar_cls_id =gc.guar_cls_id  " &
                                                " AND gigc.grp_ins_id =   " & context("GrpInsId") &
                                    " ) " &
                " ORDER BY class_code "

        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daGroup As New OracleDataAdapter(cmd)
        Dim dtGroup As New DataTable()

        Try
            con.Open()
            daGroup.Fill(dtGroup)
            For Each dtRow As DataRow In dtGroup.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("class_code").ToString()
                itemData.Value = dtRow("guar_cls_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtGroup.Dispose()
            daGroup.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageGuardianClass(ByVal GrpId As String, ByVal GrpInsId As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        Dim query As String = ""
        Dim message As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()

            query = " DECLARE " &
                            " l_cnt                      NUMBER ; " &
                            " l_grp_ins_cnt              NUMBER ; " &
                    " BEGIN " &
                            " SELECT " &
                                    " COUNT(*)               " &
                            " INTO  " &
                                    " l_cnt      " &
                            " FROM " &
                                    " guardian_eligible_carriers   gec  " &
                                    "  JOIN plan_carriers          pc   ON ( pc.pty_id = gec.pty_id )  " &
                                    "  JOIN plans                  p   ON ( p.pln_id = pc.pln_id )  " &
                            " WHERE " &
                                    " p.grp_id = " & GrpId &
                                    " AND TRUNC(SYSDATE) BETWEEN TRUNC(p.effective_date) AND TRUNC(p.termination_date)  " &
                                    " AND TRUNC(SYSDATE) BETWEEN TRUNC(gec.effective_date) AND TRUNC(NVL(gec.termination_date, SYSDATE)) ;  " &
                            " IF l_cnt  <> 0 THEN  " &
                                " SELECT " &
                                    " COUNT(*) " &
                                " INTO " &
                                    " l_grp_ins_cnt " &
                                " FROM " &
                                    " group_insured gi " &
                                " WHERE " &
                                    " grp_ins_id = " & GrpInsId &
                                    " AND ( SELECT COUNT(*) FROM guardian_classes WHERE grp_id =  " & GrpId & " ) > 1 " &
                                    " AND NOT EXISTS  " &
                                                " ( " &
                                                    " SELECT  " &
                                                            " 1  " &
                                                    " FROM  " &
                                                            " grp_ins_guar_classes ggc " &
                                                    " WHERE  " &
                                                            " ggc.grp_ins_id = " & GrpInsId &
                                                            " AND TRUNC(SYSDATE) BETWEEN TRUNC(ggc.effective_date) AND TRUNC(NVL(ggc.termination_date, SYSDATE)) " &
                                    " ) ; " &
                                " IF l_grp_ins_cnt = 1 THEN  " &
                                    " :P_MESSAGE := 'If you enroll this person in any Guardian plan, you should select the Guardian classes' ;  " &
                                    " RETURN ;" &
                                " END IF;  " &
                            " END IF; " &
                            " :P_MESSAGE :='SUCCESS';" &
                    " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                            " :P_MESSAGE := 'ERROR IN GETTING ACTIVE GUARDIAN CLASSSES - ' || SQLERRM ; " &
                    " END ;  "

            cmd = New OracleCommand(query, con)
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteScalar()
            message.Value = message.Value.ToString().Trim()
            result = result + "|" + message.Value.ToString

        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function


    <WebMethod(EnableSession:=True)>
    Public Shared Function DxcodeDesc(ByVal Dxcode As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS" + "|"
        Dim dr As OracleDataReader
        Dim Dxcodeval As String = ""
        Dim Dxcodesplitlen As String = ""
        Dim Dxcodesplit As String = ""

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Dxcodesplitlen = Dxcode.Split(",").Length
        For Dxcoderow As Integer = 0 To (Dxcodesplitlen - 1)
            Dxcodesplit = Dxcode.Split(",").GetValue(Dxcoderow)
            If Dxcodesplit <> "" Then
                Try
                    con.Open()
                    Dim query As String = " SELECT " &
                                                " (  display_dx_code || ' - ' || description ) dx_description" &
                                          " FROM " &
                                                " diagnosis_codes " &
                                          " WHERE " &
                                                " UPPER(display_dx_code) LIKE UPPER(TRIM('" & Dxcodesplit & "'))"
                    cmd = New OracleCommand(query, con)
                    dr = cmd.ExecuteReader

                    If dr.HasRows Then
                        While dr.Read()
                            If Dxcodeval = "" Then
                                Dxcodeval = dr("dx_description").ToString
                            Else
                                Dxcodeval = Dxcodeval + "; " + dr("dx_description").ToString
                            End If
                        End While

                        dr.Close()
                    Else
                        If Dxcodeval = "" Then
                            Dxcodeval = Dxcodesplit + " - INVALID "
                        Else
                            Dxcodeval = Dxcodeval + "; " + Dxcodesplit + " - INVALID "
                        End If
                    End If
                    dr.Dispose()

                Catch ex As Exception
                    result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
            End If
        Next
        result = result + Dxcodeval
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ProccodeDesc(ByVal ProcCodeVal As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS" + "|"
        Dim dr As OracleDataReader
        Dim ProcCodeValue As String = ""
        Dim Proccodesplitlen As String = ""
        Dim Proccodesplit As String = ""

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Proccodesplitlen = ProcCodeVal.Split(",").Length
        For Proccoderow As Integer = 0 To (Proccodesplitlen - 1)
            Proccodesplit = ProcCodeVal.Split(",").GetValue(Proccoderow)
            If Proccodesplit <> "" Then
                Try
                    con.Open()
                    Dim query As String = " SELECT " &
                                                " ( prc_code || ' - ' || description )  prc_description " &
                                          " FROM " &
                                                " procedure_codes " &
                                          " WHERE " &
                                                " prc_code LIKE UPPER(TRIM('" & Proccodesplit & "'))"
                    cmd = New OracleCommand(query, con)
                    dr = cmd.ExecuteReader

                    If dr.HasRows Then
                        While dr.Read()
                            If ProcCodeValue = "" Then
                                ProcCodeValue = dr("prc_description").ToString
                            Else
                                ProcCodeValue = ProcCodeValue + " ; " + dr("prc_description").ToString
                            End If
                        End While

                        dr.Close()
                    Else
                        If ProcCodeValue = "" Then
                            ProcCodeValue = Proccodesplit.Replace("'", "") + " - INVALID "
                        Else
                            ProcCodeValue = ProcCodeValue + "; " + Proccodesplit.Replace("'", "") + " - INVALID "
                        End If
                    End If
                    dr.Dispose()

                Catch ex As Exception
                    result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
            End If
        Next
        result = result + ProcCodeValue
        Return result
    End Function

    'Added - Calling TelerikReport (CobraPaymentDetail) From ReportsWS  06-Mar-2020 - Abinaya B
    ' Calling TelerikReport (CobraQualify and CobraCoverage) from ReportsWS 17-Mar-2020 - Monica V K
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunTelerikReport(ByVal fileName As String, ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", fileName, paramList, "PDF")
        Return OutFileName
    End Function

    '' Added by Saranya A on 30-Mar-2020 to check the count of letter 
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetLetterCount(ByVal cbr_out_ID As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim count As String
        Dim retVal As String = "SUCCESS"

        query = " SELECT " &
                        " COUNT(*) " &
                " FROM " &
                        " cobra_outbound_letters        cl  " &
                        " JOIN cobra_letter_types       clt ON ( cl.cbr_let_id = clt.cbr_let_id ) " &
                        " JOIN enroll_term_events       ete ON ( clt.cbr_let_id = ete.cbr_let_id ) " &
                " WHERE " &
                        " cl.cbr_out_id =  " & cbr_out_ID
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            count = cmd.ExecuteScalar
            retVal = "SUCCESS|" + count
        Catch ex As Exception
            retVal = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBenReportingLocation(ByVal context As String)
        Dim l_sqlconnstr As New ConnString
        Dim query As String
        Dim obj As New SelfReferencingData()
        Dim list = New List(Of SelfReferencingData)()

        If HttpContext.Current.Session("UserName") Is Nothing Then
            obj = New SelfReferencingData()
            obj.description = "Session Expired"
            obj.rep_loc_id = "0"
            list.Add(obj)
        End If

        query = " SELECT 																		                                " &
                "	rl.rep_loc_id  			rep_loc_id   										                                " &
                " 	,rl.rep_loc_code		rep_loc_code 										                                " &
                " 	,rl.parent_rep_loc_id	parent_rep_loc_id             						                                " &
                " 	,rl.description    		description           								                                " &
                " 	,LEVEL             		rep_loc_level										                                " &
                " FROM 																			                                " &
                "	reporting_locations 	rl 													                                " &
                " WHERE 																		                                " &
                "	rl.grp_id = :P_GRP_ID														                                " &
                "   AND rl.client_dept_flag = 'N'                                                                               " &
                "   AND rl.interface_pty_num IS NOT NULL                                                                        " &
                " CONNECT BY PRIOR 																                                " &
                " 	rl.rep_loc_id = rl.parent_rep_loc_id  										                                " &
                " START WITH 																	                                " &
                "	( rl.parent_rep_loc_id IS NULL AND rl.interface_pty_num IS NOT NULL AND rl.client_dept_flag =  'N' ) 		" &
                " ORDER BY 																		                                " &
                "	rep_loc_level 																                                " &
                "	, description																                                "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = context
        Dim daBenCls As New OracleDataAdapter(cmd)
        Dim dtBenCls As New DataTable()
        list = New List(Of SelfReferencingData)()
        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daBenCls.Fill(dtBenCls)

            For Each dtRow As DataRow In dtBenCls.Rows
                obj = New SelfReferencingData()
                obj.description = dtRow("description").ToString()
                obj.rep_loc_id = dtRow("rep_loc_id").ToString()
                obj.parent_rep_loc_id = dtRow("parent_rep_loc_id").ToString()
                obj.rep_loc_code = dtRow("rep_loc_code").ToString()
                list.Add(obj)
            Next

        Catch ex As Exception
            obj = New SelfReferencingData()
            obj.description = "ERROR"
            obj.rep_loc_id = "0"
            list.Add(obj)
        Finally
            dtBenCls.Dispose()
            daBenCls.Dispose()
            con.Close()
        End Try
        Return list.ToArray()
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPayReportingLocation(ByVal context As String)
        Dim l_sqlconnstr As New ConnString
        Dim query As String
        Dim obj As New SelfReferencingData()
        Dim list = New List(Of SelfReferencingData)()

        If HttpContext.Current.Session("UserName") Is Nothing Then
            obj = New SelfReferencingData()
            obj.description = "Session Expired"
            obj.rep_loc_id = "0"
            list.Add(obj)
        End If


        query = " SELECT 																							                            " &
                "  	rl.rep_loc_id  			rep_loc_id   															                            " &
                " 	, rl.rep_loc_code		rep_loc_code 															                            " &
                " 	, rl.parent_rep_loc_id	parent_rep_loc_id             											                            " &
                " 	, rl.description    		description           													                        " &
                " 	, LEVEL             		rep_loc_level															                        " &
                "   , DECODE(( SELECT COUNT (*) FROM reporting_locations WHERE parent_rep_loc_id = rl.rep_loc_id ) ,0,'N','Y')  parent_flag     " &
                " FROM 																								                            " &
                " 	reporting_locations 	rl 																		                            " &
                " WHERE 																							                            " &
                "	rl.grp_id = :P_GRP_ID																			                            " &
                "   AND rl.client_dept_flag = 'Y'                                                                                               " &
                " CONNECT BY PRIOR 																					                            " &
                " 	rl.rep_loc_id = rl.parent_rep_loc_id  															                            " &
                " START WITH 																						                            " &
                "	( rl.parent_rep_loc_id IS NULL AND rl.client_dept_flag =  'Y'  ) 	                                                        " &
                " ORDER BY 																							                            " &
                " 	rep_loc_level 																					                            " &
                "	,description																					                            "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = context
        Dim daBenCls As New OracleDataAdapter(cmd)
        Dim dtBenCls As New DataTable()
        list = New List(Of SelfReferencingData)()
        Try

            con.Open()
            daBenCls.Fill(dtBenCls)

            For Each dtRow As DataRow In dtBenCls.Rows
                obj = New SelfReferencingData()
                obj.description = dtRow("description").ToString()
                obj.rep_loc_id = dtRow("rep_loc_id").ToString()
                obj.parent_rep_loc_id = dtRow("parent_rep_loc_id").ToString()
                obj.rep_loc_code = dtRow("rep_loc_code").ToString()
                list.Add(obj)
            Next
        Catch ex As Exception
            obj = New SelfReferencingData()
            obj.description = "ERROR"
            obj.rep_loc_id = "0"
            list.Add(obj)
        Finally
            dtBenCls.Dispose()
            daBenCls.Dispose()
            con.Close()
        End Try
        Return list.ToArray()
    End Function

    Public Class SelfReferencingData
        Private _Name As String
        Private _Value As String
        Private _ID As String
        Private _ParentID As String
        Public Property description As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property
        Public Property rep_loc_code As String
            Get
                Return _Value
            End Get
            Set(ByVal value As String)
                If Me._Value <> value Then
                    Me._Value = value
                End If
            End Set
        End Property
        Public Property rep_loc_id As String
            Get
                Return _ID
            End Get
            Set(ByVal value As String)
                If Me._ID <> value Then
                    Me._ID = value
                End If
            End Set
        End Property
        Public Property parent_rep_loc_id As String
            Get
                Return _ParentID
            End Get
            Set(ByVal value As String)
                If Me._ParentID <> value Then
                    Me._ParentID = value
                End If
            End Set
        End Property
    End Class

    Protected Sub rcbGroup_SelectedIndexChanged(sender As Object, e As RadComboBoxSelectedIndexChangedEventArgs)
        Dim repLoc = rcbGroup.SelectedValue
        GetBenReportingLocation(repLoc)
    End Sub
    Protected Sub rddtbenefitreportinglocation_OnNodeDataBound(sender As Object, e As Telerik.Web.UI.DropDownTreeNodeDataBoundEventArguments)
        If e.DropDownTreeNode.Level = 0 Then
            e.DropDownTreeNode.Checkable = False
        End If
    End Sub
    Protected Sub rddtPayReportingLocation_NodeDataBound(sender As Object, e As Telerik.Web.UI.DropDownTreeNodeDataBoundEventArguments)
        If e.DropDownTreeNode.Level = 0 Then
            e.DropDownTreeNode.Checkable = False
        End If
    End Sub
End Class

