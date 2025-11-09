'=======================================================================================================================================================
'' Purpose :Add and Find The ACA Info .

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   17-May-2015          Initial
''
''  Saravanan Thangaraj   11-Sep-2015          Added Contact_Person,Contact_Number for 1095 And AutoGenerate flag
''
''  Saravanan Thangaraj   06-Oct-2015          Model name changed GroupModel as GroupACAInfoModel 
''
''  Saravanan Thangaraj   02-Nov-2015          Filter insensitive Implemented
''
''  Saravanan Thangaraj   02-Nov-2015          ReFresh button alignment fixed for Single Group Grid
''
''  Saravanan Thangaraj   22-Dec-2015          Disallow editing while editing any grid, check box filter changed , 
'                                              added and expose 8 columns( CON_FIRST_NAME_1094,CON_LAST_NAME_1094,CON_MIDDLE_INITIAL_1094,CON_SUFFIX_1094
'                                              CON_FIRST_NAME_1095,CON_LAST_NAME_1095,CON_MIDDLE_INITIAL_1095,CON_SUFFIX_1095) in  aca_reporting_info
'                                              Newly Added and exposed the ACA_REP_SAFE_HARBOR table and changed state column RadTextBox to RadComboBox
''
''  Dhamu                   21-Mar-2016         Getting Safe Harbor code from system level table
''
''  Dhamu                   21-Mar-2016         Hard coded Safe Harbor code for requirement
''
''  Saravanan Thangaraj     04-Apr-2016         rgLocation GridCreated Changed into new format , 7 record above show the paging else remove the paging
''
''  Arantxa                 13-Sep-2016         Added Style Sheet
''
''  Vijayalakshmi           10-Oct-2016         FEIN grid changed to Batch edit and added new grid Fund Type and Plan Start Month.
''                                              Removed Group and Location basis.Added additional info.
''
''  Vijayalakshmi           02-Dec-2016         Added 00 – NONE in the Plan Start Month List
''
''  Vijayalakshmi           07-Dec-2016         Added mindate,maxdate in RadDatePicker
''
''  Vijayalakshmi           19-Jan-2017         Changed from entityDataSource to SQLDatasource
''
''  Vijayalakshmi           14-Mar-2017         Added Regenerate button and Apply query changed.
''
''  Vijayalakshmi           30-Mar-2017         Changed AffectedRecords() query and removed script
''
''  Jusmitha.K              09-Oct-2017         Added new column Max Limit in grid(rgLowestPremium).
''
''  Jusmitha.K              26-Oct-2017         Added Validation for lowest premium and maxlimit.
''
''  Sahimeenal.K            05-Dec-2017         Added KeyCode in rcbPremiumType_OnClientKeyPressing
''
'' M.Ushanandhini           08-Dec-2017         Added code for copying the notes in additional Info link
''
'' Malathy                  03-Dec-2018         Added paging option for rgLowestPremium and changed the order by
''
'' Sruthi G                 14-Jan-2019         Added new column Report only 1094  in rgLocation 
''
'' Divya V              03-Mar-2020            Cloud Migration - Changed Varchar as char with size 2000
''
''  Padmanaban R            13-Nov-2020         Added new column Origin Health Cvg in grid(rgLocation) for ACA 2020 Changes.
'=======================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data

Partial Class Groups_GROUPACAINFO
    Inherits System.Web.UI.Page
    Dim ACAREPORT As String
    Dim l_connstr As New ConnString
    Dim l_AcaRepInfoId As String
    Dim l_AccFteEquId As String
    Dim l_AcaLowPreId As String
    Dim l_AcaWaitPerId As String
    Dim l_AcaRepSafeHarId As String
    Dim l_AcaRepFundTypeId As String
    Dim l_AcaPlanStaetMonthId As String
    Dim l_AcaOfferedCoverageId As String
    Dim l_sqlconnstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim batchEditCount As Integer
    Dim aca_location_xml As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        sdsLocation.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsFTEEquivalents.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsACACovearge.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsLowestPremium.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsWaitingPeriod.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsSafeHarbor.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsRepFundType.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsPlanStartMonth.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        
        sdsPayrollStates.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsAcaCoverages.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsACASafeHarbors.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroupSelectedIndexChanged"
        rcbGroup.OnClientSelectedIndexChanging = "rcbGroup_OnClientSelectedIndexChanging"
        rcbGroup.Width = System.Web.UI.WebControls.Unit.Percentage(100)
        If IsPostBack = False Then
            rcbGroup.Focus()
        End If
        TryCast(ucGroupForGrid.FindControl("hfCorporate"), HiddenField).Value = "Y"
        TryCast(TryCast(ucSearchGroup.FindControl("rwFindGroup"), RadWindow).Controls(0).FindControl("rgFindGroup"), RadGrid).MasterTableView.GetColumn("TaxID").Display = False
        hfSaveChanges.Value = ""

        Dim grpCount As String = ""
        con = New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try
            Dim query As String = String.Format("SELECT " & _
                                                       " count(*) " & _
                                                " FROM " & _
                                                       " aca_group_addl_info " & _
                                                " WHERE " & _
                                                        "grp_id= " & hfSelGrpID.Value)

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            grpCount = cmd.ExecuteScalar().ToString()
            If grpCount > 0 Then
                lnkGroupInfo.Text = "Additional Info"
            Else
                lnkGroupInfo.Text = "Add Additional Info"
            End If
        Catch ex As Exception
            grpCount = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub


    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgLocation.MasterTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("ACTIVE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("EMPLOYER_NAME").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("EMPLOYER_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("EIN").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("EIN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("CITY").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("STATE_CODE").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("STATE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("ZIP").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("CON_FIRST_NAME_1094").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("CON_FIRST_NAME_1094").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("CON_MIDDLE_INITIAL_1094").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("CON_MIDDLE_INITIAL_1094").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("CON_LAST_NAME_1094").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("CON_LAST_NAME_1094").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("CON_SUFFIX_1094").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("CON_SUFFIX_1094").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("CONTACT_NUMBER").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("CONTACT_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("CON_FIRST_NAME_1095").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("CON_FIRST_NAME_1095").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("CON_MIDDLE_INITIAL_1095").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("CON_MIDDLE_INITIAL_1095").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("CON_LAST_NAME_1095").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("CON_LAST_NAME_1095").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("CON_SUFFIX_1095").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("CON_SUFFIX_1095").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("CONTACT_NUMBER_1095").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("CONTACT_NUMBER_1095").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("AUTHOR_TRANS_FLAG").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("AUTHOR_TRANS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("AGG_ALE_GROUP_FLAG").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("AGG_ALE_GROUP_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("QOM_FLAG").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("QOM_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("QOM_TRANS_RELIEF_FLAG").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("QOM_TRANS_RELIEF_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("SEC_4980H_TRANS_RELIEF_FLAG").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("SEC_4980H_TRANS_RELIEF_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("PER_OFFER_METH_FLAG").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("PER_OFFER_METH_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgLocation.MasterTableView.GetColumn("ORIGIN_HEALTH_CVG").CurrentFilterValue = "" Then
            rgLocation.MasterTableView.GetColumn("ORIGIN_HEALTH_CVG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgFTEEquivalents.MasterTableView.GetColumn("FTE_EQUIVALENT_TYPE").CurrentFilterValue = "" Then
            rgFTEEquivalents.MasterTableView.GetColumn("FTE_EQUIVALENT_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgFTEEquivalents.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgFTEEquivalents.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgFTEEquivalents.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgFTEEquivalents.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgLowestPremium.MasterTableView.GetColumn("PREMIUM_TYPE").CurrentFilterValue = "" Then
            rgLowestPremium.MasterTableView.GetColumn("PREMIUM_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgLowestPremium.MasterTableView.GetColumn("LOWEST_PREMIUM").CurrentFilterValue = "" Then
            rgLowestPremium.MasterTableView.GetColumn("LOWEST_PREMIUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgLowestPremium.MasterTableView.GetColumn("MAX_LIMIT").CurrentFilterValue = "" Then
            rgLowestPremium.MasterTableView.GetColumn("MAX_LIMIT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgLowestPremium.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgLowestPremium.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgLowestPremium.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgLowestPremium.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If


        If rgWaitingPeriod.MasterTableView.GetColumn("WAITING_DURATION").CurrentFilterValue = "" Then
            rgWaitingPeriod.MasterTableView.GetColumn("WAITING_DURATION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgWaitingPeriod.MasterTableView.GetColumn("WAITING_PERIOD").CurrentFilterValue = "" Then
            rgWaitingPeriod.MasterTableView.GetColumn("WAITING_PERIOD").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgWaitingPeriod.MasterTableView.GetColumn("RULE_ON_PERIOD").CurrentFilterValue = "" Then
            rgWaitingPeriod.MasterTableView.GetColumn("RULE_ON_PERIOD").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgWaitingPeriod.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgWaitingPeriod.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgWaitingPeriod.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgWaitingPeriod.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgSafeHarbor.MasterTableView.GetColumn("SAFE_HARBOR_CODE").CurrentFilterValue = "" Then
            rgSafeHarbor.MasterTableView.GetColumn("SAFE_HARBOR_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSafeHarbor.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgSafeHarbor.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgSafeHarbor.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgSafeHarbor.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        ''ACA Offered Coverages
        If rgACACoverage.MasterTableView.GetColumn("ACA_CVG_TYP_CODE").CurrentFilterValue = "" Then
            rgACACoverage.MasterTableView.GetColumn("ACA_CVG_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgACACoverage.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgACACoverage.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgACACoverage.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgACACoverage.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If



        ''Fund Type
        If rgACARepFundType.MasterTableView.GetColumn("ACA_FUND_TYP_CODE").CurrentFilterValue = "" Then
            rgACARepFundType.MasterTableView.GetColumn("ACA_FUND_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACARepFundType.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgACARepFundType.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgACARepFundType.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgACARepFundType.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If


        ''Plan Start Month
        If rgPlanStartMonth.MasterTableView.GetColumn("MONTH").CurrentFilterValue = "" Then
            rgPlanStartMonth.MasterTableView.GetColumn("MONTH").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPlanStartMonth.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgPlanStartMonth.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPlanStartMonth.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgPlanStartMonth.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

    End Sub

    Protected Sub rgLocation_BatchEditCommand(sender As Object, e As Telerik.Web.UI.GridBatchEditingEventArgs) Handles rgLocation.BatchEditCommand
        batchEditCount = e.Commands.Count
    End Sub

    ''==============Location grid-Begin==============''

    Protected Sub rgLocation_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgLocation.ItemCommand
        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Then
            Dim l_aca_rep_info_id As String = ""
            Dim l_mode As String = ""
            Dim l_active_flag As String = ""
            Dim l_employer_name As String = ""
            Dim l_ein As String = ""
            Dim l_address_1 As String = ""
            Dim l_address_2 As String = ""
            Dim l_city As String = ""
            Dim l_state_code As String = ""
            Dim l_zip As String = ""
            Dim l_con_first_name_1094 As String = ""
            Dim l_con_middle_initial_1094 As String = ""
            Dim l_con_last_name_1094 As String = ""
            Dim l_con_suffix_1094 As String = ""
            Dim l_contact_number_1094 As String = ""
            Dim l_con_first_name_1095 As String = ""
            Dim l_con_middle_initial_1095 As String = ""
            Dim l_con_last_name_1095 As String = ""
            Dim l_con_suffix_1095 As String = ""
            Dim l_contact_number_1095 As String = ""
            Dim l_author_trans_flag As String = ""
            Dim l_agg_ale_group_flag As String = ""
            Dim l_qom_flag As String = ""
            Dim l_qom_trans_relief_flag As String = ""
            Dim l_sec_4980h_trans_relief_flag As String = ""
            Dim l_per_offer_meth_flag As String = ""
            Dim l_grp_id As String = ""
            Dim l_report_only_1094_flag As String = ""
            Dim l_origin_health_cvg As String = ""

            If e.CommandName = "InitInsert" Then
                l_aca_rep_info_id = ""

            ElseIf e.CommandName = "Update" Then
                l_aca_rep_info_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_REP_INFO_ID").ToString
            End If

            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newvalues As Hashtable = argument.NewValues

            l_active_flag = IIf(newvalues("ACTIVE_FLAG") = "true", "Y", "N")
            l_employer_name = argument.NewValues("EMPLOYER_NAME").ToString().Replace("<", "~CHR(60)~").Replace(">", "~CHR(62)~").Replace("&", "~CHR(38)~").Replace("""", "~CHR(34)~").Replace("'", "~CHR(39)~")
            l_ein = argument.NewValues("EIN").ToString().Replace("<", "~CHR(60)~").Replace(">", "~CHR(62)~").Replace("&", "~CHR(38)~").Replace("""", "~CHR(34)~").Replace("'", "~CHR(39)~")
            l_address_1 = argument.NewValues("ADDRESS_1").ToString().Replace("<", "~CHR(60)~").Replace(">", "~CHR(62)~").Replace("&", "~CHR(38)~").Replace("""", "~CHR(34)~").Replace("'", "~CHR(39)~")
            l_address_2 = argument.NewValues("ADDRESS_2").ToString().Replace("<", "~CHR(60)~").Replace(">", "~CHR(62)~").Replace("&", "~CHR(38)~").Replace("""", "~CHR(34)~").Replace("'", "~CHR(39)~")
            l_city = argument.NewValues("CITY").ToString().Replace("<", "~CHR(60)~").Replace(">", "~CHR(62)~").Replace("&", "~CHR(38)~").Replace("""", "~CHR(34)~").Replace("'", "~CHR(39)~")
            l_state_code = argument.NewValues("STATE_CODE").ToString()
            l_zip = argument.NewValues("ZIP").ToString().Replace("<", "~CHR(60)~").Replace(">", "~CHR(62)~").Replace("&", "~CHR(38)~").Replace("""", "~CHR(34)~").Replace("'", "~CHR(39)~")
            l_con_first_name_1094 = argument.NewValues("CON_FIRST_NAME_1094").ToString().Replace("<", "~CHR(60)~").Replace(">", "~CHR(62)~").Replace("&", "~CHR(38)~").Replace("""", "~CHR(34)~").Replace("'", "~CHR(39)~")
            l_con_middle_initial_1094 = argument.NewValues("CON_MIDDLE_INITIAL_1094").ToString().Replace("<", "~CHR(60)~").Replace(">", "~CHR(62)~").Replace("&", "~CHR(38)~").Replace("""", "~CHR(34)~").Replace("'", "~CHR(39)~")
            l_con_last_name_1094 = argument.NewValues("CON_LAST_NAME_1094").ToString().Replace("<", "~CHR(60)~").Replace(">", "~CHR(62)~").Replace("&", "~CHR(38)~").Replace("""", "~CHR(34)~").Replace("'", "~CHR(39)~")
            l_con_suffix_1094 = argument.NewValues("CON_SUFFIX_1094").ToString().Replace("<", "~CHR(60)~").Replace(">", "~CHR(62)~").Replace("&", "~CHR(38)~").Replace("""", "~CHR(34)~").Replace("'", "~CHR(39)~")
            l_contact_number_1094 = argument.NewValues("CONTACT_NUMBER").ToString().Replace("<", "~CHR(60)~").Replace(">", "~CHR(62)~").Replace("&", "~CHR(38)~").Replace("""", "~CHR(34)~").Replace("'", "~CHR(39)~")
            l_con_first_name_1095 = argument.NewValues("CON_FIRST_NAME_1095").ToString().Replace("<", "~CHR(60)~").Replace(">", "~CHR(62)~").Replace("&", "~CHR(38)~").Replace("""", "~CHR(34)~").Replace("'", "~CHR(39)~")
            l_con_middle_initial_1095 = argument.NewValues("CON_MIDDLE_INITIAL_1095").ToString().Replace("<", "~CHR(60)~").Replace(">", "~CHR(62)~").Replace("&", "~CHR(38)~").Replace("""", "~CHR(34)~").Replace("'", "~CHR(39)~")
            l_con_last_name_1095 = argument.NewValues("CON_LAST_NAME_1095").ToString().Replace("<", "~CHR(60)~").Replace(">", "~CHR(62)~").Replace("&", "~CHR(38)~").Replace("""", "~CHR(34)~").Replace("'", "~CHR(39)~")
            l_con_suffix_1095 = argument.NewValues("CON_SUFFIX_1095").ToString().Replace("<", "~CHR(60)~").Replace(">", "~CHR(62)~").Replace("&", "~CHR(38)~").Replace("""", "~CHR(34)~").Replace("'", "~CHR(39)~")
            l_contact_number_1095 = argument.NewValues("CONTACT_NUMBER_1095").ToString().Replace("<", "~CHR(60)~").Replace(">", "~CHR(62)~").Replace("&", "~CHR(38)~").Replace("""", "~CHR(34)~").Replace("'", "~CHR(39)~")
            l_author_trans_flag = IIf(newvalues("AUTHOR_TRANS_FLAG") = "true", "Y", "N")
            l_agg_ale_group_flag = IIf(newvalues("AGG_ALE_GROUP_FLAG") = "true", "Y", "N")
            l_qom_flag = IIf(newvalues("QOM_FLAG") = "true", "Y", "N")
            l_qom_trans_relief_flag = IIf(newvalues("QOM_TRANS_RELIEF_FLAG") = "true", "Y", "N")
            l_sec_4980h_trans_relief_flag = IIf(newvalues("SEC_4980H_TRANS_RELIEF_FLAG") = "true", "Y", "N")
            l_per_offer_meth_flag = IIf(newvalues("PER_OFFER_METH_FLAG") = "true", "Y", "N")
            l_grp_id = hfSelGrpID.Value
            l_report_only_1094_flag = IIf(newvalues("REPORT_ONLY_1094_FLAG") = "true", "Y", "N")
            l_origin_health_cvg = argument.NewValues("ORIGIN_HEALTH_CVG").ToString()

            aca_location_xml = aca_location_xml + "<aca_info_hdr>"
            aca_location_xml = aca_location_xml + "<aca_rep_info_id>" + l_aca_rep_info_id + "</aca_rep_info_id>"
            aca_location_xml = aca_location_xml + "<grp_id>" + l_grp_id + "</grp_id>"
            aca_location_xml = aca_location_xml + "<active_flag>" + l_active_flag + "</active_flag>"
            aca_location_xml = aca_location_xml + "<employer_name>" + l_employer_name + "</employer_name>"
            aca_location_xml = aca_location_xml + "<ein>" + l_ein + "</ein>"
            aca_location_xml = aca_location_xml + "<address_1>" + l_address_1 + "</address_1>"
            aca_location_xml = aca_location_xml + "<address_2>" + l_address_2 + "</address_2>"
            aca_location_xml = aca_location_xml + "<city>" + l_city + "</city>"
            aca_location_xml = aca_location_xml + "<state_code>" + l_state_code + "</state_code>"
            aca_location_xml = aca_location_xml + "<zip> " + l_zip + "</zip>"
            aca_location_xml = aca_location_xml + "<con_first_name_1094>" + l_con_first_name_1094 + "</con_first_name_1094>"
            aca_location_xml = aca_location_xml + "<con_middle_initial_1094>" + l_con_middle_initial_1094 + "</con_middle_initial_1094>"
            aca_location_xml = aca_location_xml + "<con_last_name_1094>" + l_con_last_name_1094 + "</con_last_name_1094>"
            aca_location_xml = aca_location_xml + "<con_suffix_1094>" + l_con_suffix_1094 + "</con_suffix_1094>"
            aca_location_xml = aca_location_xml + "<contact_number>" + l_contact_number_1094 + "</contact_number>"
            aca_location_xml = aca_location_xml + "<con_first_name_1095>" + l_con_first_name_1095 + "</con_first_name_1095>"
            aca_location_xml = aca_location_xml + "<con_middle_initial_1095>" + l_con_middle_initial_1095 + "</con_middle_initial_1095>"
            aca_location_xml = aca_location_xml + "<con_last_name_1095>" + l_con_last_name_1095 + "</con_last_name_1095>"
            aca_location_xml = aca_location_xml + "<con_suffix_1095>" + l_con_suffix_1095 + "</con_suffix_1095>"
            aca_location_xml = aca_location_xml + "<contact_number_1095>" + l_contact_number_1095 + "</contact_number_1095>"
            aca_location_xml = aca_location_xml + "<author_trans_flag>" + l_author_trans_flag + "</author_trans_flag>"
            aca_location_xml = aca_location_xml + " <agg_ale_group_flag>" + l_agg_ale_group_flag + "</agg_ale_group_flag>"
            aca_location_xml = aca_location_xml + "<qom_flag>" + l_qom_flag + "</qom_flag>"
            aca_location_xml = aca_location_xml + "<qom_trans_relief_flag>" + l_qom_trans_relief_flag + "</qom_trans_relief_flag>"
            aca_location_xml = aca_location_xml + "<sec_4980h_trans_relief_flag>" + l_sec_4980h_trans_relief_flag + "</sec_4980h_trans_relief_flag>"
            aca_location_xml = aca_location_xml + "<per_offer_meth_flag>" + l_per_offer_meth_flag + "</per_offer_meth_flag>      "
            aca_location_xml = aca_location_xml + "<REPORT_ONLY_1094_FLAG>" + l_report_only_1094_flag + "</REPORT_ONLY_1094_FLAG>"
            aca_location_xml = aca_location_xml + "<origin_health_cvg>" + l_origin_health_cvg + "</origin_health_cvg>"
            aca_location_xml = aca_location_xml + "</aca_info_hdr>"
            batchEditCount = batchEditCount - 1
            If (batchEditCount = 0) Then
                Insert_Update_Delete_Location("<aca_rep_info_hdrs>" + aca_location_xml + "</aca_rep_info_hdrs>")
            End If
        End If


        If e.CommandName = "Delete" Then
            Dim errorMsg As OracleParameter
            Try
                Dim LocationDelQuery As String = " BEGIN " & _
                                                       "  DELETE FROM  aca_reporting_info   WHERE aca_rep_info_id = :P_ACA_REP_INFO_ID ; " & _
                                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                                                    " EXCEPTION " & _
                                                        " WHEN OTHERS THEN " & _
                                                            " :P_MESSAGE := 'ERROR IN DELETING ACA_GROUP_INFO - ' || SQLERRM ; " & _
                                                           "  ROLLBACK ;  " & _
                                                    " END ; "
                con.Open()
                cmd = New OracleCommand(LocationDelQuery, con)
                cmd.CommandType = CommandType.Text
                cmd.Parameters.Add("P_ACA_REP_INFO_ID", OracleType.VarChar).Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_REP_INFO_ID").ToString
                errorMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
                errorMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(errorMsg)
                cmd.ExecuteNonQuery()

                If errorMsg.Value <> "SUCCESS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(errorMsg.Value.Replace("""", "'"))
                End If

            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            End Try
        End If

        If e.CommandName = "RowClick" Then
            rgFTEEquivalents.Rebind()
            rgACACoverage.Rebind()
            rgLowestPremium.Rebind()
            rgWaitingPeriod.Rebind()
            rgSafeHarbor.Rebind()
            rgACARepFundType.Rebind()
            rgPlanStartMonth.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgLocation.ClientSettings.Selecting.AllowRowSelect = False
            rgLocation.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgLocation.ClientSettings.Selecting.AllowRowSelect = True
            rgLocation.ClientSettings.EnablePostBackOnRowClick = True
        End If


        If e.CommandName = "ShowFilter" Then
            rgLocation.AllowFilteringByColumn = True
            TryCast(rgLocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgLocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).CommandName = "RemoveFilter"
            rgLocation.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgLocation.AllowFilteringByColumn = False
            ClearFilterExpression(rgLocation)
            TryCast(rgLocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgLocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgLocation.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgLocation)
            rgLocation.Rebind()
            rgLocation.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgLocation.Rebind()
        End If

    End Sub

    Protected Sub Insert_Update_Delete_Location(ByVal aca_location_xml As String)

        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim query As String = ""
        Try

            query = " BEGIN " &
                                               "  FOR info_rec IN ( " &
                                                    " SELECT " &
                                                       "    TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/aca_rep_info_id'))		  	                                    aca_rep_info_id   " &
                                                       " ,  TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/grp_id'))	  	                                                grp_id   " &
                                                        " , TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/active_flag'))	            	                                active_flag     " &
                                                       "  , backstage_pkg.reset_db_str_xml( TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/employer_name')))		  	    employer_name  " &
                                                       "  , backstage_pkg.reset_db_str_xml( TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/ein'))) 			        	    ein  " &
                                                       "  , backstage_pkg.reset_db_str_xml( TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/address_1')))		  	        address_1  " &
                                                       "  , backstage_pkg.reset_db_str_xml( TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/address_2')))		  	        address_2  " &
                                                       "  , backstage_pkg.reset_db_str_xml( TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/city')))			  	            city   " &
                                                        " , TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/state_code'))		    	                                    state_code   " &
                                                       "  , backstage_pkg.reset_db_str_xml( TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/zip')))			            	zip  " &
                                                       "  , backstage_pkg.reset_db_str_xml( TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/con_first_name_1094')))     	    con_first_name_1094   " &
                                                       "  , backstage_pkg.reset_db_str_xml( TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/con_middle_initial_1094'))) 	    con_middle_initial_1094 " &
                                                       "  , backstage_pkg.reset_db_str_xml( TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/con_last_name_1094')))     		con_last_name_1094  " &
                                                        " , backstage_pkg.reset_db_str_xml( TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/con_suffix_1094')))         	    con_suffix_1094     " &
                                                       "  , backstage_pkg.reset_db_str_xml( TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/contact_number')))          	    contact_number   " &
                                                       "  , backstage_pkg.reset_db_str_xml( TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/con_first_name_1095')))     	    con_first_name_1095   " &
                                                       "  , backstage_pkg.reset_db_str_xml( TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/con_middle_initial_1095'))) 	    con_middle_initial_1095  " &
                                                       "  , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/con_last_name_1095')))	    	con_last_name_1095  " &
                                                       "  , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/con_suffix_1095'))) 	  	        con_suffix_1095  " &
                                                        " , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/contact_number_1095')))	  	    contact_number_1095  " &
                                                        ", TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/author_trans_flag')) 	  	                                        author_trans_flag    " &
                                                       "  , TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/agg_ale_group_flag'))     	                                    agg_ale_group_flag " &
                                                        " , TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/qom_flag'))              	                                    qom_flag   " &
                                                        " , TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/qom_trans_relief_flag'))   	                                    qom_trans_relief_flag   " &
                                                        " , TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/sec_4980h_trans_relief_flag'))                                   sec_4980h_trans_relief_flag   " &
                                                        " , TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/per_offer_meth_flag'))                                           per_offer_meth_flag   " &
                                                        " , TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/REPORT_ONLY_1094_FLAG'))	            	                        REPORT_ONLY_1094_FLAG     " &
                                                        " , TRIM(EXTRACTVALUE(VALUE(X), '/aca_info_hdr/origin_health_cvg'))		    	                                origin_health_cvg   " &
                                                    " FROM " &
                                                       "  TABLE(XMLSEQUENCE(XMLTYPE(:P_ACA_INFO_XML).EXTRACT('/aca_rep_info_hdrs/aca_info_hdr'))) X " &
                                                            " ) " &
                                                " LOOP " &
                                                 "   /*  --Inserting a FEIN record */ " &
                                                    " IF info_rec.aca_rep_info_id IS NULL THEN     " &
                                                        " INSERT INTO " &
                                                           "  aca_reporting_info( " &
                                                                   "  active_flag " &
                                                                   "  , grp_id" &
                                                                   "  , employer_name " &
                                                                   "  , ein " &
                                                                   "  , address_1 " &
                                                                   "  , address_2 " &
                                                                  "   , city " &
                                                                    " , state_code " &
                                                                    " , zip " &
                                                                    " , con_first_name_1094 " &
                                                                   "  , con_middle_initial_1094 " &
                                                                   "  , con_last_name_1094 " &
                                                                   "  , con_suffix_1094 " &
                                                                   "  , contact_number " &
                                                                   "  , con_first_name_1095 " &
                                                                   "  , con_middle_initial_1095 " &
                                                                   "  , con_last_name_1095 " &
                                                                    " , con_suffix_1095 " &
                                                                   "  , contact_number_1095 " &
                                                                   "  , author_trans_flag " &
                                                                   "  , agg_ale_group_flag " &
                                                                   "  , qom_flag " &
                                                                   "  , qom_trans_relief_flag " &
                                                                   "  , sec_4980h_trans_relief_flag " &
                                                                   "  , per_offer_meth_flag " &
                                                                   "  , REPORT_ONLY_1094_FLAG " &
                                                                   "  , origin_health_cvg " &
                                                                   " ) " &
                                                       "  VALUES ( " &
                                                                    " info_rec.active_flag	 " &
                                                                    " , info_rec.grp_id " &
                                                                    " , info_rec.employer_name" &
                                                                   "  , info_rec.ein " &
                                                                   "  , info_rec.address_1 " &
                                                                   "  , info_rec.address_2 " &
                                                                   "  , info_rec.city " &
                                                                   "  , info_rec.state_code " &
                                                                   "  , info_rec.zip " &
                                                                   "  , info_rec.con_first_name_1094 " &
                                                                   "  , info_rec.con_middle_initial_1094 " &
                                                                   "  , info_rec.con_last_name_1094 " &
                                                                   "  , info_rec.con_suffix_1094 " &
                                                                   "  , info_rec.contact_number " &
                                                                    " , info_rec.con_first_name_1095 " &
                                                                   "  , info_rec.con_middle_initial_1095 " &
                                                                    " , info_rec.con_last_name_1095 " &
                                                                    " , info_rec.con_suffix_1095 " &
                                                                    " , info_rec.contact_number_1095 " &
                                                                    " , info_rec.author_trans_flag " &
                                                                   "  , info_rec.agg_ale_group_flag " &
                                                                    " , info_rec.qom_flag " &
                                                                   "  , info_rec.qom_trans_relief_flag " &
                                                                    " , info_rec.sec_4980h_trans_relief_flag " &
                                                                   "  , info_rec.per_offer_meth_flag " &
                                                                   " , info_rec.REPORT_ONLY_1094_FLAG	 " &
                                                                   "  , info_rec.origin_health_cvg " &
                                                                  "   ) ;   " &
                                                          " /* -- Updating a FEIN record */   " &
                                                 " ELSE        " &
                                                        " UPDATE " &
                                                            " aca_reporting_info    " &
                                                       "  SET " &
                                                            " active_flag			        = info_rec.active_flag " &
                                                            " , grp_id                       = info_rec.grp_id" &
                                                            " , employer_name               = info_rec.employer_name" &
                                                           "  , ein				        = info_rec.ein " &
                                                           "  , address_1		        	= info_rec.address_1 " &
                                                            " , address_2			        = info_rec.address_2 " &
                                                           "  , city				        = info_rec.city " &
                                                           "  , state_code		    	= info_rec.state_code " &
                                                            " , zip			        	= info_rec.zip " &
                                                           "  , con_first_name_1094		= info_rec.con_first_name_1094	 " &
                                                           "  , con_middle_initial_1094	= info_rec.con_middle_initial_1094 " &
                                                            " , con_last_name_1094		= info_rec.con_last_name_1094 " &
                                                           "  , con_suffix_1094	    	= info_rec.con_suffix_1094 " &
                                                            " , contact_number	    	= info_rec.contact_number " &
                                                            " , con_first_name_1095		= info_rec.con_first_name_1095 " &
                                                           "  , con_middle_initial_1095	= info_rec.con_middle_initial_1095 " &
                                                           "  , con_last_name_1095		= info_rec.con_last_name_1095	 " &
                                                           "  , con_suffix_1095	    	= info_rec.con_suffix_1095 " &
                                                           "  , contact_number_1095		= info_rec.contact_number_1095 " &
                                                           "  , author_trans_flag	    	= info_rec.author_trans_flag " &
                                                          "   , agg_ale_group_flag		= info_rec.agg_ale_group_flag " &
                                                           "  , qom_flag		        	= info_rec.qom_flag " &
                                                           "  , qom_trans_relief_flag		= info_rec.qom_trans_relief_flag " &
                                                           "  , sec_4980h_trans_relief_flag	= info_rec.sec_4980h_trans_relief_flag " &
                                                            " , per_offer_meth_flag		= info_rec.per_offer_meth_flag " &
                                                           "  , REPORT_ONLY_1094_FLAG   = info_rec.REPORT_ONLY_1094_FLAG	 " &
                                                           "  , origin_health_cvg       = info_rec.origin_health_cvg " &
                                                       "  WHERE " &
                                                          "   aca_rep_info_id = info_rec.aca_rep_info_id ;  " &
                                                " End If ; " &
                                            " End Loop ;  " &
                                              "   :P_MESSAGE := 'SUCCESS' ; " &
                                            " EXCEPTION " &
                                                    " WHEN OTHERS THEN " &
                                                       "  :P_MESSAGE := 'ERROR IN INSERTING/UPDATING ACA_GROUP_INFO - ' || SQLERRM ; " &
                                                   "  ROLLBACK ; " &
                                            " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_ACA_INFO_XML", OracleType.Clob).Value = aca_location_xml
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.Replace("""", "'"))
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

    Protected Sub rgLocation_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgLocation.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgbtnApply As ImageButton = TryCast(e.Item.FindControl("imgbtnApply"), ImageButton)
            imgbtnApply.OnClientClick = String.Format("return imgbtnApply_OnClientClick('{0}','{1}')", e.Item.ItemIndex, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_REP_INFO_ID").ToString())

            Dim imgbtnGenerate As ImageButton = TryCast(e.Item.FindControl("imgbtnGenerate"), ImageButton)
            imgbtnGenerate.OnClientClick = String.Format("return imgbtnGenerate_OnClientClick('{0}','{1}')", e.Item.ItemIndex, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_REP_INFO_ID").ToString())


            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Employer Name - {0}?');", TryCast(dataItem.FindControl("rtbEmployerName"), Label).Text)
            End If
        End If
    End Sub

    Protected Sub rgLocation_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgLocation.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgLocation_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgLocation.ItemInserted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgLocation_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgLocation.ItemUpdated
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgLocation_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgLocation.PreRender

        If rgLocation.Items.Count > 0 And rgLocation.EditIndexes.Count = 0 And Not rgLocation.MasterTableView.IsItemInserted And rgLocation.SelectedIndexes.Count = 0 Then
            rgLocation.Items(0).Selected = True
            rgLocation.SelectedIndexes.Add(0)
            rgLocation.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgLocation.MasterTableView.IsItemInserted Or rgLocation.MasterTableView.Items.Count = 0 Then
            rgFTEEquivalents.Rebind()
            rgACACoverage.Rebind()
            rgLowestPremium.Rebind()
            rgWaitingPeriod.Rebind()
            rgSafeHarbor.Rebind()
            rgACARepFundType.Rebind()
            rgPlanStartMonth.Rebind()
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgLocation.AllowFilteringByColumn Then
                TryCast(rgLocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgLocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgLocation.AllowFilteringByColumn Then
                TryCast(rgLocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgLocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgLocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        If rgLocation.MasterTableView.Items.Count >= 8 Then
            rgLocation.PagerStyle.AlwaysVisible = True
        Else
            rgLocation.PagerStyle.AlwaysVisible = False
        End If

    End Sub

    Protected Sub btnSelLocation_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSelLocation.Click
        rtbGrpName.Text = hfGrpName.Value
        rgLocation.Visible = True
        rgLocation.Rebind()
    End Sub

    ''==============Location grid-End================''

    ''=============FTEE Equivalents-Begin===============''

    Protected Sub rgFTEEquivalents_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFTEEquivalents.ItemCommand
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_mode As String = ""
            Dim l_effective_date As String = ""
            Dim l_termination_date As String = ""
            Dim l_aca_rep_info_id As String = ""
            Dim l_aca_fte_equ_id As String = ""
            Dim l_fte_equ_type As String = ""

            If e.CommandName = "PerformInsert" Then
                l_mode = "INSERT"
                l_aca_fte_equ_id = ""
                l_effective_date = TryCast(e.Item.FindControl("rdpEffectiveDate"), RadDatePicker).SelectedDate
                If TryCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate Is Nothing Then
                    l_termination_date = ""
                Else
                    l_termination_date = TryCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate
                End If
                l_fte_equ_type = TryCast(e.Item.FindControl("rcbFTEType"), RadComboBox).SelectedValue.ToString
                l_aca_rep_info_id = rgLocation.SelectedValue

            ElseIf e.CommandName = "Update" Then
                l_mode = "UPDATE"
                l_effective_date = TryCast(e.Item.FindControl("rdpEffectiveDate"), RadDatePicker).SelectedDate
                If TryCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate Is Nothing Then
                    l_termination_date = ""
                Else
                    l_termination_date = TryCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate
                End If
                l_aca_fte_equ_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_FTE_EQU_ID").ToString

            ElseIf e.CommandName = "Delete" Then
                l_mode = "DELETE"
                l_aca_fte_equ_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_FTE_EQU_ID").ToString
            End If

            Insert_Update_Delete_FTEEquivalent(l_mode, l_aca_fte_equ_id, l_effective_date, l_termination_date, l_fte_equ_type, l_aca_rep_info_id)
        End If

        If e.CommandName = "ShowFilter" Then
            rgFTEEquivalents.AllowFilteringByColumn = True
            TryCast(rgFTEEquivalents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFTEEquivalents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgFTEEquivalents.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgFTEEquivalents.AllowFilteringByColumn = False
            ClearFilterExpression(rgFTEEquivalents)
            TryCast(rgFTEEquivalents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFTEEquivalents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgFTEEquivalents.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgFTEEquivalents)
            rgFTEEquivalents.Rebind()
            rgFTEEquivalents.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgFTEEquivalents.Rebind()
        End If


        If e.CommandName = "InitInsert" Then
            rgFTEEquivalents.AllowFilteringByColumn = False
            ClearFilterExpression(rgFTEEquivalents)
            rgFTEEquivalents.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgFTEEquivalents.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgFTEEquivalents.ClientSettings.Selecting.AllowRowSelect = False
            rgFTEEquivalents.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgFTEEquivalents.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                l_AccFteEquId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_FTE_EQU_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_AccFteEquId = ""
        End If

    End Sub

    Protected Sub Insert_Update_Delete_FTEEquivalent(ByVal mode As String, ByVal acaFteEquID As String, ByVal effectiveDate As String, ByVal termDate As String, ByVal fteEquType As String, ByVal acaRepInfoID As String)
        Dim msg, FTEEquID As OracleParameter
        Try
            Dim FTEQuery As String = "BEGIN " & _
                                            "  IF :P_MODE = 'INSERT' THEN  " & _
                                                " /* Insert the records */ " & _
                                                "  INSERT INTO  " & _
                                                            "   aca_fte_equivalents( " & _
                                                                " effective_date " & _
                                            " ,termination_date " & _
                                            " ,aca_rep_info_id " & _
                                            " ,fte_equivalent_type    " & _
                                                                "  ) " & _
                                                        " VALUES ( " & _
                                            " :P_EFFECTIVE_DATE " & _
                                            " , :P_TERMINATION_DATE " & _
                                            " , :P_ACA_REP_INFO_ID " & _
                                            " , :P_FTE_EQUIVALENT_TYPE " & _
                                                                "  )  " & _
                                            " RETURNING  " & _
                                            "  aca_fte_equ_id " & _
                                            " INTO " & _
                                            " :P_ACA_FTE_EQU_ID ; " & _
                                            " ELSIF :P_MODE = 'UPDATE' THEN  " & _
                                                "   /* Upadte the records */ " & _
                                                    " UPDATE " & _
                                                            "  aca_fte_equivalents	 " & _
                                                        " SET " & _
                                                            "  effective_date	 = :P_EFFECTIVE_DATE " & _
                                                            " , termination_date   = :P_TERMINATION_DATE  " & _
                                                        " WHERE " & _
                                                                " aca_fte_equ_id = :P_ACA_FTE_EQU_ID ; " & _
                                            "  ELSIF :P_MODE = 'DELETE' THEN " & _
                                                " /* Delete the records */ " & _
                                                " DELETE FROM aca_fte_equivalents WHERE aca_fte_equ_id = :P_ACA_FTE_EQU_ID ; " & _
                                            " END IF ; " & _
                                            "  :P_MESSAGE := 'SUCCESS' ;  " & _
                                        " EXCEPTION " & _
                                            "  WHEN OTHERS THEN " & _
                                            "  :P_MESSAGE := 'ERR IN MNG_ACA_FTE_EQUIVALENTS - ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                        " END ;"

            con.Open()
            cmd = New OracleCommand(FTEQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = mode
            cmd.Parameters.Add("P_ACA_REP_INFO_ID", OracleType.Number, 10).Value = IIf(acaRepInfoID <> "", acaRepInfoID, DBNull.Value)
            If effectiveDate <> "" Then
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = effectiveDate
            Else
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            If termDate <> "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = termDate
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            cmd.Parameters.Add("P_FTE_EQUIVALENT_TYPE", OracleType.VarChar, 10).Value = fteEquType

            FTEEquID = New OracleParameter("P_ACA_FTE_EQU_ID", OracleType.Number, 10)
            FTEEquID.Direction = ParameterDirection.InputOutput
            If acaFteEquID = "" Then
                FTEEquID.Value = DBNull.Value
            Else
                FTEEquID.Value = acaFteEquID
            End If
            cmd.Parameters.Add(FTEEquID)

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()
            If msg.Value = "SUCCESS" Then
                If mode <> "DELETE" Then
                    l_AccFteEquId = FTEEquID.Value
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(msg.Value.Replace("""", "'"))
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


    Protected Sub rgFTEEquivalents_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgFTEEquivalents.ItemDataBound
        If TypeOf e.Item Is IGridInsertItem And e.Item.IsInEditMode Then
            Dim rcbFTEType As RadComboBox = DirectCast(e.Item.FindControl("rcbFTEType"), RadComboBox)
            rcbFTEType.TabIndex = "1"
            rcbFTEType.Focus()
        End If

        If TypeOf e.Item Is GridEditableItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgFTEEquivalents.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                'hide edit and delete imagebutton while editing
                If rgFTEEquivalents.EditIndexes.Count > 0 Or rgFTEEquivalents.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                    End If
                    DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                End If
                ' hide add new record button and show edit  imagebutton.

                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit FTE Type : " + DataBinder.Eval(e.Item.DataItem, "FTE_EQUIVALENT_TYPE").ToString
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                End If

                ' hide add new record button and show add  imagebutton.
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                    DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                End If
            End If
        End If

        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgFTEEquivalents.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgFTEEquivalents.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgFTEEquivalents_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgFTEEquivalents.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgFTEEquivalents_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgFTEEquivalents.ItemInserted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgFTEEquivalents_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgFTEEquivalents.ItemUpdated
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgFTEEquivalents_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFTEEquivalents.PreRender
       
        If rgFTEEquivalents.EditIndexes.Count = 1 Or rgFTEEquivalents.MasterTableView.IsItemInserted Then
            rgFTEEquivalents.ClientSettings.Selecting.AllowRowSelect = False
            rgFTEEquivalents.ClientSettings.EnablePostBackOnRowClick = False
        End If
        If l_AccFteEquId = "" Then
            If rgFTEEquivalents.Items.Count > 0 And rgFTEEquivalents.EditIndexes.Count = 0 And Not rgFTEEquivalents.MasterTableView.IsItemInserted And rgFTEEquivalents.SelectedIndexes.Count = 0 Then
                rgFTEEquivalents.Items(0).Selected = True
                rgFTEEquivalents.SelectedIndexes.Add(0)
            End If
        Else
            If rgFTEEquivalents.MasterTableView.FindItemByKeyValue("ACA_FTE_EQU_ID", Convert.ToDecimal(l_AccFteEquId)) IsNot Nothing Then
                rgFTEEquivalents.MasterTableView.FindItemByKeyValue("ACA_FTE_EQU_ID", Convert.ToDecimal(l_AccFteEquId)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgFTEEquivalents.AllowFilteringByColumn Then
                TryCast(rgFTEEquivalents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgFTEEquivalents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgFTEEquivalents.AllowFilteringByColumn Then
                TryCast(rgFTEEquivalents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgFTEEquivalents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgFTEEquivalents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgACACoverage_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACACoverage.ItemCommand

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_mode As String = ""
            Dim l_effective_date As String = ""
            Dim l_termination_date As String = ""
            Dim l_aca_rep_info_id As String = ""
            Dim l_aca_off_cvg_id As String = ""
            Dim l_aca_cvg_code As String = ""

            If e.CommandName = "PerformInsert" Then
                l_mode = "INSERT"
                l_aca_off_cvg_id = ""
                l_effective_date = TryCast(e.Item.FindControl("rdpEffDate"), RadDatePicker).SelectedDate

                If TryCast(e.Item.FindControl("rdpTermDate"), RadDatePicker).SelectedDate Is Nothing Then
                    l_termination_date = ""
                Else
                    l_termination_date = TryCast(e.Item.FindControl("rdpTermDate"), RadDatePicker).SelectedDate
                End If
                l_aca_cvg_code = TryCast(e.Item.FindControl("rcbACACoverageCode"), RadComboBox).SelectedValue.ToString
                l_aca_rep_info_id = rgLocation.SelectedValue

            ElseIf e.CommandName = "Update" Then
                l_mode = "UPDATE"
                l_effective_date = TryCast(e.Item.FindControl("rdpEffDate"), RadDatePicker).SelectedDate
                If TryCast(e.Item.FindControl("rdpTermDate"), RadDatePicker).SelectedDate Is Nothing Then
                    l_termination_date = ""
                Else
                    l_termination_date = TryCast(e.Item.FindControl("rdpTermDate"), RadDatePicker).SelectedDate
                End If
                l_aca_off_cvg_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_REP_OFF_CVG_ID").ToString

            ElseIf e.CommandName = "Delete" Then
                l_mode = "DELETE"
                l_aca_off_cvg_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_REP_OFF_CVG_ID").ToString
            End If

            Insert_Update_Delete_OfferedCoverage(l_mode, l_aca_off_cvg_id, l_effective_date, l_termination_date, l_aca_cvg_code, l_aca_rep_info_id)
        End If


        If e.CommandName = "ShowFilter" Then
            rgACACoverage.AllowFilteringByColumn = True
            TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgACACoverage.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgACACoverage.AllowFilteringByColumn = False
            ClearFilterExpression(rgACACoverage)
            TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgACACoverage.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgACACoverage)
            rgACACoverage.Rebind()
            rgACACoverage.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgACACoverage.Rebind()
        End If


        If e.CommandName = "InitInsert" Then
            rgACACoverage.AllowFilteringByColumn = False
            ClearFilterExpression(rgACACoverage)
            rgACACoverage.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgACACoverage.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgACACoverage.ClientSettings.Selecting.AllowRowSelect = False
            rgACACoverage.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgACACoverage.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                l_AcaOfferedCoverageId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_REP_OFF_CVG_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_AcaOfferedCoverageId = ""
        End If
    End Sub

    Protected Sub Insert_Update_Delete_OfferedCoverage(ByVal mode As String, ByVal acaOffCvgID As String, ByVal effectiveDate As String, ByVal termDate As String, ByVal acaCvgCode As String, ByVal acaRepInfoID As String)
        Dim msg, offCvgID As OracleParameter
        Try
            Dim CvgQuery As String = " BEGIN " & _
                                                " IF :P_MODE = 'INSERT' THEN  " & _
                                                    " /* Insert the records */ " & _
                                                    "  INSERT INTO  " & _
                                                               " aca_rep_off_coverages(   " & _
                                               " aca_cvg_typ_code " & _
                                               " , effective_date " & _
                                               " , termination_date " & _
                                               " , aca_rep_info_id  " & _
                                                                    " ) " & _
                                                            " VALUES ( " & _
                                               " :P_ACA_CVG_TYP_CODE " & _
                                               " , :P_EFFECTIVE_DATE " & _
                                               " , :P_TERMINATION_DATE " & _
                                               " , :P_ACA_REP_INFO_ID  " & _
                                               " ) " & _
                                              " RETURNING  " & _
                                               "  aca_rep_off_cvg_id " & _
                                              " INTO " & _
                                               " :P_ACA_REP_OFF_CVG_ID ; " & _
                                                " ELSIF :P_MODE = 'UPDATE' THEN   " & _
                                                    " /* Upadte the records */ " & _
                                                      " UPDATE " & _
                                                               "  aca_rep_off_coverages " & _
                                                            " SET " & _
                                                                " effective_date	 = :P_EFFECTIVE_DATE " & _
                                                               "  , termination_date   = :P_TERMINATION_DATE  " & _
                                                           "  WHERE " & _
                                                                 "  aca_rep_off_cvg_id = :P_ACA_REP_OFF_CVG_ID ; " & _
                                                " ELSIF :P_MODE = 'DELETE' THEN " & _
                                                   "  /* Delete the records */ " & _
                                                   "  DELETE FROM aca_rep_off_coverages WHERE aca_rep_off_cvg_id = :P_ACA_REP_OFF_CVG_ID ; " & _
                                               "  END IF ; " & _
                                               " :P_MESSAGE := 'SUCCESS' ;  " & _
                                            " EXCEPTION " & _
                                                " WHEN OTHERS THEN " & _
                                               "   :P_MESSAGE := 'ERR IN MNG_ACA_REP_OFF_COVERAGES - ' || SQLERRM ; " & _
                                               "  ROLLBACK ; " & _
                                            " END ; "


            con.Open()
            cmd = New OracleCommand(CvgQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = mode
            cmd.Parameters.Add("P_ACA_REP_INFO_ID", OracleType.Number, 10).Value = IIf(acaRepInfoID <> "", acaRepInfoID, DBNull.Value)
            If effectiveDate <> "" Then
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = effectiveDate
            Else
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            If termDate <> "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = termDate
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            cmd.Parameters.Add("P_ACA_CVG_TYP_CODE", OracleType.VarChar, 10).Value = acaCvgCode

            offCvgID = New OracleParameter("P_ACA_REP_OFF_CVG_ID", OracleType.Number, 10)
            offCvgID.Direction = ParameterDirection.InputOutput
            If acaOffCvgID = "" Then
                offCvgID.Value = DBNull.Value
            Else
                offCvgID.Value = acaOffCvgID
            End If
            cmd.Parameters.Add(offCvgID)

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()
            If msg.Value = "SUCCESS" Then
                If mode <> "DELETE" Then
                    l_AcaOfferedCoverageId = offCvgID.Value
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(msg.Value.Replace("""", "'"))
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


    Protected Sub rgACACoverage_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgACACoverage.ItemDataBound
        If TypeOf e.Item Is IGridInsertItem And e.Item.IsInEditMode Then
            Dim rcbACACoverageCode As RadComboBox = DirectCast(e.Item.FindControl("rcbACACoverageCode"), RadComboBox)
            rcbACACoverageCode.TabIndex = "1"
            rcbACACoverageCode.Focus()
        End If


        If TypeOf e.Item Is GridEditableItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                'hide edit and delete imagebutton while editing
                If rgACACoverage.EditIndexes.Count > 0 Or rgACACoverage.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                    End If
                    DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                End If
                ' hide add new record button and show edit  imagebutton.

                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Offered Coverages : " + DataBinder.Eval(e.Item.DataItem, "ACA_CVG_TYP_CODE").ToString
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                End If

                ' hide add new record button and show add  imagebutton.
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                    DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                End If
            End If
        End If

        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgACACoverage.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgACACoverage.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgACACoverage_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgACACoverage.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgACACoverage_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgACACoverage.ItemInserted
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

    Protected Sub rgACACoverage_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgACACoverage.ItemUpdated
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

    Protected Sub rgACACoverage_PreRender(sender As Object, e As System.EventArgs) Handles rgACACoverage.PreRender

        If l_AcaOfferedCoverageId = "" Then
            If rgACACoverage.Items.Count > 0 And rgACACoverage.EditIndexes.Count = 0 And Not rgACACoverage.MasterTableView.IsItemInserted And rgACACoverage.SelectedIndexes.Count = 0 Then
                rgACACoverage.Items(0).Selected = True
                rgACACoverage.SelectedIndexes.Add(0)
            End If
        Else
            If rgACACoverage.MasterTableView.FindItemByKeyValue("ACA_REP_OFF_CVG_ID", Convert.ToDecimal(l_AcaOfferedCoverageId)) IsNot Nothing Then
                rgACACoverage.MasterTableView.FindItemByKeyValue("ACA_REP_OFF_CVG_ID", Convert.ToDecimal(l_AcaOfferedCoverageId)).Selected = True
            End If
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgACACoverage.AllowFilteringByColumn Then
                TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgACACoverage.AllowFilteringByColumn Then
                TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgLowestPremium_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgLowestPremium.ItemCommand

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_mode As String = ""
            Dim l_effective_date As String = ""
            Dim l_termination_date As String = ""
            Dim l_aca_rep_info_id As String = ""
            Dim l_aca_low_pre_id As String = ""
            Dim l_Premium_type As String = ""
            Dim l_lowest_premium As String = ""
            Dim l_max_limit As String = ""

            If e.CommandName = "PerformInsert" Then
                l_mode = "INSERT"
                l_aca_low_pre_id = ""
                l_effective_date = TryCast(e.Item.FindControl("rdpEffectiveDate"), RadDatePicker).SelectedDate
                If TryCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate Is Nothing Then
                    l_termination_date = ""
                Else
                    l_termination_date = TryCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate
                End If
                l_Premium_type = TryCast(e.Item.FindControl("rcbPremiumType"), RadComboBox).SelectedValue.ToString
                l_aca_rep_info_id = rgLocation.SelectedValue
                l_lowest_premium = TryCast(e.Item.FindControl("rntbLowestPremium"), RadNumericTextBox).Value
                If TryCast(e.Item.FindControl("rntbMaxLimit"), RadNumericTextBox).Value Is Nothing Then
                    l_max_limit = ""
                Else
                    l_max_limit = TryCast(e.Item.FindControl("rntbMaxLimit"), RadNumericTextBox).Value
                End If

            ElseIf e.CommandName = "Update" Then
                l_mode = "UPDATE"
                l_effective_date = TryCast(e.Item.FindControl("rdpEffectiveDate"), RadDatePicker).SelectedDate
                If TryCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate Is Nothing Then
                    l_termination_date = ""
                Else
                    l_termination_date = TryCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate
                End If
                l_lowest_premium = TryCast(e.Item.FindControl("rntbLowestPremium"), RadNumericTextBox).Value
                l_max_limit = TryCast(e.Item.FindControl("rntbMaxLimit"), RadNumericTextBox).Value
                l_aca_low_pre_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_LOW_PRE_ID").ToString

            ElseIf e.CommandName = "Delete" Then
                l_mode = "DELETE"
                l_aca_low_pre_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_LOW_PRE_ID").ToString
            End If

            Insert_Update_Delete_LowestPremium(l_mode, l_aca_low_pre_id, l_effective_date, l_termination_date, l_Premium_type, l_lowest_premium, l_aca_rep_info_id,l_max_limit )
        End If

        If e.CommandName = "ShowFilter" Then
            rgLowestPremium.AllowFilteringByColumn = True
            TryCast(rgLowestPremium.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgLowestPremium.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgLowestPremium.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgLowestPremium.AllowFilteringByColumn = False
            ClearFilterExpression(rgLowestPremium)
            TryCast(rgLowestPremium.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgLowestPremium.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgLowestPremium.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgLowestPremium)
            rgLowestPremium.Rebind()
            rgLowestPremium.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgLowestPremium.Rebind()
        End If
        If e.CommandName = "InitInsert" Then
            rgLowestPremium.AllowFilteringByColumn = False
            ClearFilterExpression(rgLowestPremium)
            rgLowestPremium.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgLowestPremium.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgLowestPremium.ClientSettings.Selecting.AllowRowSelect = False
            rgLowestPremium.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgLowestPremium.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                l_AcaLowPreId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_LOW_PRE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_AcaLowPreId = ""
        End If
    End Sub

    Protected Sub Insert_Update_Delete_LowestPremium(ByVal mode As String, ByVal acaLowPreiumID As String, ByVal effectiveDate As String, ByVal termDate As String, ByVal premiumType As String, ByVal lowestPremium As String, ByVal acaRepInfoID As String, ByVal maxlimit As String)
        Dim msg, LowPreID As OracleParameter
        Try
            Dim FTEQuery As String = " BEGIN " & _
                                            " IF :P_MODE = 'INSERT' THEN " & _
                                               " /* Insert the records */ " & _
                                                 " INSERT INTO " & _
                                                           " aca_lowest_premium ( " & _
                                            " lowest_premium " & _
                                            " , effective_date " & _
                                            " , termination_date " & _
                                           " , aca_rep_info_id " & _
                                           " , premium_type " & _
                                           " , max_limit " & _
                                                                " ) " & _
                                                       " VALUES ( " & _
                                           " :P_LOWEST_PREMIUM " & _
                                           " , :P_EFFECTIVE_DATE " & _
                                           " , :P_TERMINATION_DATE " & _
                                           " , :P_ACA_REP_INFO_ID " & _
                                           " , :P_PREMIUM_TYPE " & _
                                           " , :P_MAX_LIMIT " & _
                                                                " ) " & _
                                          " RETURNING " & _
                                           " aca_low_pre_id " & _
                                          " INTO " & _
                                           " :P_ACA_LOW_PRE_ID ; " & _
                                            " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                                " /* Upadte the records */ " & _
                                                  " UPDATE " & _
                                                           " aca_lowest_premium " & _
                                                        " SET " & _
                                                            " lowest_premium	 = :P_LOWEST_PREMIUM " & _
                                                            " , effective_date     = :P_EFFECTIVE_DATE " & _
                                                            " , max_limit           = :P_MAX_LIMIT " & _
                                              " , termination_date   = :P_TERMINATION_DATE " & _
                                                        " WHERE " & _
                                                              " aca_low_pre_id = :P_ACA_LOW_PRE_ID ; " & _
                                            " ELSIF :P_MODE = 'DELETE' THEN " & _
                                                " /* Delete the records */ " & _
                                                " DELETE FROM aca_lowest_premium WHERE aca_low_pre_id = :P_ACA_LOW_PRE_ID ; " & _
                                            " END IF ; " & _
                                           " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                            " WHEN OTHERS THEN  " & _
                                             " :P_MESSAGE := 'ERR IN MNG_ACA_LOWEST_PREMIUM - ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                        " END ; "

            con.Open()
            cmd = New OracleCommand(FTEQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = mode
            cmd.Parameters.Add("P_ACA_REP_INFO_ID", OracleType.Number, 10).Value = IIf(acaRepInfoID <> "", acaRepInfoID, DBNull.Value)
            If effectiveDate <> "" Then
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = effectiveDate
            Else
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            If termDate <> "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = termDate
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            cmd.Parameters.Add("P_PREMIUM_TYPE", OracleType.VarChar, 10).Value = premiumType
            cmd.Parameters.Add("P_LOWEST_PREMIUM", OracleType.Number).Value = IIf(lowestPremium <> "", lowestPremium, DBNull.Value)
            cmd.Parameters.Add("P_MAX_LIMIT", OracleType.Number).Value = IIf(maxlimit <> "", maxlimit, DBNull.Value)

            LowPreID = New OracleParameter("P_ACA_LOW_PRE_ID", OracleType.Number, 10)
            LowPreID.Direction = ParameterDirection.InputOutput
            If acaLowPreiumID = "" Then
                LowPreID.Value = DBNull.Value
            Else
                LowPreID.Value = acaLowPreiumID
            End If
            cmd.Parameters.Add(LowPreID)

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()
            If msg.Value = "SUCCESS" Then
                If mode <> "DELETE" Then
                    l_AcaLowPreId = LowPreID.Value
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(msg.Value.Replace("""", "'"))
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

    Protected Sub rgLowestPremium_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgLowestPremium.ItemDataBound
        If TypeOf e.Item Is IGridInsertItem And e.Item.IsInEditMode Then
            Dim rcbPremiumType As RadComboBox = DirectCast(e.Item.FindControl("rcbPremiumType"), RadComboBox)
            rcbPremiumType.TabIndex = "1"
            rcbPremiumType.Focus()
        End If

        If TypeOf e.Item Is GridEditableItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgLowestPremium.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                'hide edit and delete imagebutton while editing
                If rgLowestPremium.EditIndexes.Count > 0 Or rgLowestPremium.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                    End If
                    DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                    If TryCast(dataitem.FindControl("rntbMaxLimit"), RadNumericTextBox) IsNot Nothing Then
                        If DataBinder.Eval(e.Item.DataItem, "PREMIUM_TYPE").ToString <> "PERCENT" Then
                            TryCast(dataitem.FindControl("rntbMaxLimit"), RadNumericTextBox).Enabled = False
                        Else
                            TryCast(dataitem.FindControl("rntbMaxLimit"), RadNumericTextBox).Enabled = True
                        End If
                    End If
                End If

                ' hide add new record button and show edit  imagebutton.
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Lowest Premium : " + DataBinder.Eval(e.Item.DataItem, "LOWEST_PREMIUM").ToString
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                End If

                ' hide add new record button and show add  imagebutton.
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                    DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                End If
            End If
        End If
        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgLowestPremium.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rntbMaxLimit"), RadNumericTextBox).Text = "0.0000"
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgLowestPremium.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgLowestPremium_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgLowestPremium.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgLowestPremium_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgLowestPremium.ItemInserted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgLowestPremium_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgLowestPremium.ItemUpdated
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgLowestPremium_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgLowestPremium.PreRender
        'If rgLowestPremium.MasterTableView.Items.Count <> 0 And rgLowestPremium.MasterTableView.IsItemInserted <> True Then
        '    If rgLowestPremium.SelectedIndexes.Count = 0 Then
        '        rgLowestPremium.SelectedIndexes.Add(0)
        '        rgLowestPremium.MasterTableView.Items(0).Selected = True
        '    End If
        'End If
        'If rgLowestPremium.EditIndexes.Count = 1 Or rgLowestPremium.MasterTableView.IsItemInserted Then
        '    rgLowestPremium.ClientSettings.Selecting.AllowRowSelect = False
        '    rgLowestPremium.ClientSettings.EnablePostBackOnRowClick = False
        'End If

        If l_AcaLowPreId = "" Then
            If rgLowestPremium.Items.Count > 0 And rgLowestPremium.EditIndexes.Count = 0 And Not rgLowestPremium.MasterTableView.IsItemInserted And rgLowestPremium.SelectedIndexes.Count = 0 Then
                rgLowestPremium.Items(0).Selected = True
                rgLowestPremium.SelectedIndexes.Add(0)
            End If
        Else
            If rgLowestPremium.MasterTableView.FindItemByKeyValue("ACA_LOW_PRE_ID", Convert.ToDecimal(l_AcaLowPreId)) IsNot Nothing Then
                rgLowestPremium.MasterTableView.FindItemByKeyValue("ACA_LOW_PRE_ID", Convert.ToDecimal(l_AcaLowPreId)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgLowestPremium.AllowFilteringByColumn Then
                TryCast(rgLowestPremium.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgLowestPremium.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgLowestPremium.AllowFilteringByColumn Then
                TryCast(rgLowestPremium.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgLowestPremium.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgLowestPremium.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub rgWaitingPeriod_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgWaitingPeriod.ItemCommand

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_mode As String = ""
            Dim l_effective_date As String = ""
            Dim l_termination_date As String = ""
            Dim l_aca_rep_info_id As String = ""
            Dim l_aca_wait_per_id As String = ""
            Dim l_duration As String = ""
            Dim l_period As String = ""
            Dim l_rule_on_period As String = ""

            If e.CommandName = "PerformInsert" Then
                l_mode = "INSERT"
                l_aca_wait_per_id = ""
                l_effective_date = TryCast(e.Item.FindControl("rdpEffectiveDate"), RadDatePicker).SelectedDate
                If TryCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate Is Nothing Then
                    l_termination_date = ""
                Else
                    l_termination_date = TryCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate
                End If
                l_duration = TryCast(e.Item.FindControl("rcbWaitingDuraion"), RadComboBox).SelectedValue.ToString
                l_aca_rep_info_id = rgLocation.SelectedValue
                l_period = TryCast(e.Item.FindControl("rtbWaitingPeriod"), RadNumericTextBox).Value
                l_rule_on_period = TryCast(e.Item.FindControl("rcbRuleOnPeriod"), RadComboBox).SelectedValue.ToString

            ElseIf e.CommandName = "Update" Then
                l_mode = "UPDATE"
                l_effective_date = TryCast(e.Item.FindControl("rdpEffectiveDate"), RadDatePicker).SelectedDate
                If TryCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate Is Nothing Then
                    l_termination_date = ""
                Else
                    l_termination_date = TryCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate
                End If
                l_duration = TryCast(e.Item.FindControl("rcbWaitingDuraion"), RadComboBox).SelectedValue.ToString
                l_aca_wait_per_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_WAIT_PER_ID").ToString
                l_period = TryCast(e.Item.FindControl("rtbWaitingPeriod"), RadNumericTextBox).Value
                l_rule_on_period = TryCast(e.Item.FindControl("rcbRuleOnPeriod"), RadComboBox).SelectedValue.ToString

            ElseIf e.CommandName = "Delete" Then
                l_mode = "DELETE"
                l_aca_wait_per_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_WAIT_PER_ID").ToString
            End If

            Insert_Update_Delete_WaitingPeriod(l_mode, l_aca_wait_per_id, l_effective_date, l_termination_date, l_duration, l_period, l_rule_on_period, l_aca_rep_info_id)
        End If


        If e.CommandName = "ShowFilter" Then
            rgWaitingPeriod.AllowFilteringByColumn = True
            TryCast(rgWaitingPeriod.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgWaitingPeriod.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgWaitingPeriod.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgWaitingPeriod.AllowFilteringByColumn = False
            ClearFilterExpression(rgWaitingPeriod)
            TryCast(rgWaitingPeriod.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgWaitingPeriod.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgWaitingPeriod.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgWaitingPeriod)
            rgWaitingPeriod.Rebind()
            rgWaitingPeriod.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgWaitingPeriod.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgWaitingPeriod.AllowFilteringByColumn = False
            ClearFilterExpression(rgWaitingPeriod)
            rgWaitingPeriod.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgWaitingPeriod.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgWaitingPeriod.ClientSettings.Selecting.AllowRowSelect = False
            rgWaitingPeriod.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgWaitingPeriod.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                l_AcaWaitPerId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_WAIT_PER_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_AcaWaitPerId = ""
        End If
    End Sub

    Protected Sub Insert_Update_Delete_WaitingPeriod(ByVal mode As String, ByVal acaWaitingPeriodID As String, ByVal effectiveDate As String, ByVal termDate As String, ByVal waitDuration As String, ByVal waitPeriod As String, ByVal ruleOnPeriod As String, ByVal acaRepInfoID As String)
        Dim msg, waitPeriodID As OracleParameter
        Try
            Dim FTEQuery As String = " BEGIN " & _
                                            " IF :P_MODE = 'INSERT' THEN " & _
                                                " /* Insert the records */ " & _
                                                 " INSERT INTO " & _
                                                          " aca_waiting_periods( " & _
                                            " effective_date " & _
                                            " , termination_date " & _
                                            " , aca_rep_info_id " & _
                                            " , rule_on_period " & _
                                           " , waiting_period " & _
                                            " , waiting_duration " & _
                                           " , waiting_period_type " & _
                                                                " ) " & _
                                                        " VALUES ( " & _
                                           " :P_EFFECTIVE_DATE " & _
                                           " , :P_TERMINATION_DATE " & _
                                           " , :P_ACA_REP_INFO_ID " & _
                                           " , :P_RULE_ON_PERIOD " & _
                                           " , :P_WAITING_PERIOD " & _
                                           " , :P_WAITING_DURATION " & _
                                           " , 'WAIT_PERIOD' " & _
                                                                " ) " & _
                                          " RETURNING " & _
                                           " aca_wait_per_id " & _
                                          " INTO " & _
                                           " :P_ACA_WAIT_PER_ID ; " & _
                                            " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                                " /* Upadte the records */ " & _
                                                  " UPDATE " & _
                                                            " aca_waiting_periods " & _
                                                        " SET " & _
                                                            " waiting_duration	 = :P_WAITING_DURATION " & _
                                                            " , waiting_period 	 = :P_WAITING_PERIOD " & _
                                              " , rule_on_period   = :P_RULE_ON_PERIOD " & _
                                              " , effective_date	 = :P_EFFECTIVE_DATE " & _
                                                            " , termination_date = :P_TERMINATION_DATE " & _
                                                        " WHERE " & _
                                                              " aca_wait_per_id = :P_ACA_WAIT_PER_ID ; " & _
                                            " ELSIF :P_MODE = 'DELETE' THEN " & _
                                                " /* Delete the records */ " & _
                                                " DELETE FROM aca_waiting_periods WHERE aca_wait_per_id = :P_ACA_WAIT_PER_ID ; " & _
                                            " END IF ; " & _
                                           " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                             " :P_MESSAGE := 'ERR IN MNG_ACA_WAITING_PERIODS - ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                        " END ; "

            con.Open()
            cmd = New OracleCommand(FTEQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = mode
            cmd.Parameters.Add("P_ACA_REP_INFO_ID", OracleType.Number, 10).Value = IIf(acaRepInfoID <> "", acaRepInfoID, DBNull.Value)
            If effectiveDate <> "" Then
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = effectiveDate
            Else
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            If termDate <> "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = termDate
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            cmd.Parameters.Add("P_WAITING_DURATION", OracleType.VarChar, 10).Value = waitDuration
            cmd.Parameters.Add("P_WAITING_PERIOD", OracleType.Number, 10).Value = IIf(waitPeriod <> "", waitPeriod, DBNull.Value)
            cmd.Parameters.Add("P_RULE_ON_PERIOD", OracleType.VarChar, 30).Value = ruleOnPeriod

            waitPeriodID = New OracleParameter("P_ACA_WAIT_PER_ID", OracleType.Number, 10)
            waitPeriodID.Direction = ParameterDirection.InputOutput
            If acaWaitingPeriodID = "" Then
                waitPeriodID.Value = DBNull.Value
            Else
                waitPeriodID.Value = acaWaitingPeriodID
            End If
            cmd.Parameters.Add(waitPeriodID)

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()
            If msg.Value = "SUCCESS" Then
                If mode <> "DELETE" Then
                    l_AcaWaitPerId = waitPeriodID.Value
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(msg.Value.Replace("""", "'"))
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


    Protected Sub rgWaitingPeriod_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgWaitingPeriod.ItemDataBound

        If TypeOf e.Item Is GridEditableItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgWaitingPeriod.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                'hide edit and delete imagebutton while editing
                If rgWaitingPeriod.EditIndexes.Count > 0 Or rgWaitingPeriod.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                    End If
                    DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                End If
                ' hide add new record button and show edit  imagebutton.

                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Waiting Period : " + DataBinder.Eval(e.Item.DataItem, "WAITING_DURATION").ToString
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                End If

                ' hide add new record button and show add  imagebutton.


                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                    DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                End If
            End If
        End If

        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgWaitingPeriod.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgWaitingPeriod.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgWaitingPeriod_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgWaitingPeriod.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgWaitingPeriod_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgWaitingPeriod.ItemInserted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgWaitingPeriod_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgWaitingPeriod.ItemUpdated
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgWaitingPeriod_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgWaitingPeriod.PreRender
       
        If rgWaitingPeriod.EditIndexes.Count = 1 Or rgWaitingPeriod.MasterTableView.IsItemInserted Then
            rgWaitingPeriod.ClientSettings.Selecting.AllowRowSelect = False
            rgWaitingPeriod.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If l_AcaWaitPerId = "" Then
            If rgWaitingPeriod.Items.Count > 0 And rgWaitingPeriod.EditIndexes.Count = 0 And Not rgWaitingPeriod.MasterTableView.IsItemInserted And rgWaitingPeriod.SelectedIndexes.Count = 0 Then
                rgWaitingPeriod.Items(0).Selected = True
                rgWaitingPeriod.SelectedIndexes.Add(0)
            End If
        Else
            If rgWaitingPeriod.MasterTableView.FindItemByKeyValue("ACA_WAIT_PER_ID", Convert.ToDecimal(l_AcaWaitPerId)) IsNot Nothing Then
                rgWaitingPeriod.MasterTableView.FindItemByKeyValue("ACA_WAIT_PER_ID", Convert.ToDecimal(l_AcaWaitPerId)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgWaitingPeriod.AllowFilteringByColumn Then
                TryCast(rgWaitingPeriod.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgWaitingPeriod.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgWaitingPeriod.AllowFilteringByColumn Then
                TryCast(rgWaitingPeriod.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgWaitingPeriod.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgWaitingPeriod.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub rgSafeHarbor_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSafeHarbor.ItemCommand

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_mode As String = ""
            Dim l_effective_date As String = ""
            Dim l_termination_date As String = ""
            Dim l_aca_rep_info_id As String = ""
            Dim l_aca_rep_safe_har_id As String = ""
            Dim l_safe_harbor_code As String = ""

            If e.CommandName = "PerformInsert" Then
                l_mode = "INSERT"
                l_aca_rep_safe_har_id = ""
                l_effective_date = TryCast(e.Item.FindControl("rdpEffectiveDate"), RadDatePicker).SelectedDate
                If TryCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate Is Nothing Then
                    l_termination_date = ""
                Else
                    l_termination_date = TryCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate
                End If
                l_safe_harbor_code = TryCast(e.Item.FindControl("rcbSafeHarborCode"), RadComboBox).SelectedValue.ToString
                l_aca_rep_info_id = rgLocation.SelectedValue

            ElseIf e.CommandName = "Update" Then
                l_mode = "UPDATE"
                l_effective_date = TryCast(e.Item.FindControl("rdpEffectiveDate"), RadDatePicker).SelectedDate
                If TryCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate Is Nothing Then
                    l_termination_date = ""
                Else
                    l_termination_date = TryCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate
                End If
                l_aca_rep_safe_har_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_REP_SAFE_HAR_ID").ToString

            ElseIf e.CommandName = "Delete" Then
                l_mode = "DELETE"
                l_aca_rep_safe_har_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_REP_SAFE_HAR_ID").ToString
            End If

            Insert_Update_Delete_SafeHarborCode(l_mode, l_aca_rep_safe_har_id, l_effective_date, l_termination_date, l_safe_harbor_code, l_aca_rep_info_id)
        End If

        If e.CommandName = "ShowFilter" Then
            rgSafeHarbor.AllowFilteringByColumn = True
            TryCast(rgSafeHarbor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSafeHarbor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgSafeHarbor.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSafeHarbor.AllowFilteringByColumn = False
            ClearFilterExpression(rgSafeHarbor)
            TryCast(rgSafeHarbor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSafeHarbor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgSafeHarbor.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgSafeHarbor)
            rgSafeHarbor.Rebind()
            rgSafeHarbor.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgSafeHarbor.Rebind()
        End If


        If e.CommandName = "InitInsert" Then
            rgSafeHarbor.AllowFilteringByColumn = False
            ClearFilterExpression(rgSafeHarbor)
            rgSafeHarbor.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgSafeHarbor.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgSafeHarbor.ClientSettings.Selecting.AllowRowSelect = False
            rgSafeHarbor.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgSafeHarbor.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                l_AcaRepSafeHarId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_REP_SAFE_HAR_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_AcaRepSafeHarId = ""
        End If
    End Sub

    Protected Sub Insert_Update_Delete_SafeHarborCode(ByVal mode As String, ByVal acaSafeHarborID As String, ByVal effectiveDate As String, ByVal termDate As String, ByVal acaSafeHarborCode As String, ByVal acaRepInfoID As String)
        Dim msg, safeHarborID As OracleParameter
        Try
            Dim safeHarborQuery As String = " BEGIN " & _
                                                " IF :P_MODE = 'INSERT' THEN " & _
                                                   " /* Insert the records */ " & _
                                                     " INSERT INTO " & _
                                                               " aca_rep_safe_harbor( " & _
                                                                    " safe_harbor_code " & _
                                               " , effective_date " & _
                                               " , termination_date " & _
                                               " , aca_rep_info_id " & _
                                                                    " ) " & _
                                                            " VALUES ( " & _
                                               " :P_SAFE_HARBOR_CODE " & _
                                               " , :P_EFFECTIVE_DATE " & _
                                               " , :P_TERMINATION_DATE " & _
                                               " , :P_ACA_REP_INFO_ID " & _
                                                                    " ) " & _
                                              " RETURNING " & _
                                               " aca_rep_safe_har_id " & _
                                              " INTO " & _
                                               " :P_ACA_REP_SAFE_HAR_ID ; " & _
                                                " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                                    " /* Upadte the records */ " & _
                                                      " UPDATE " & _
                                                                " aca_rep_safe_harbor " & _
                                                            " SET " & _
                                                                " effective_date	 = :P_EFFECTIVE_DATE " & _
                                                                " , termination_date   = :P_TERMINATION_DATE " & _
                                                            " WHERE " & _
                                                                 " aca_rep_safe_har_id = :P_ACA_REP_SAFE_HAR_ID ; " & _
                                               " ELSIF :P_MODE = 'DELETE' THEN " & _
                                                    " /* Delete the records */ " & _
                                                    " DELETE FROM aca_rep_safe_harbor WHERE aca_rep_safe_har_id = :P_ACA_REP_SAFE_HAR_ID ; " & _
                                                " END IF ; " & _
                                               " :P_MESSAGE := 'SUCCESS' ; " & _
                                            " EXCEPTION " & _
                                                " WHEN OTHERS THEN " & _
                                                 " :P_MESSAGE := 'ERR IN MNG_ACA_REP_SAFE_HARBOR - ' || SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                                            " END ; "

            con.Open()
            cmd = New OracleCommand(safeHarborQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = mode
            cmd.Parameters.Add("P_ACA_REP_INFO_ID", OracleType.Number, 10).Value = IIf(acaRepInfoID <> "", acaRepInfoID, DBNull.Value)
            If effectiveDate <> "" Then
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = effectiveDate
            Else
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            If termDate <> "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = termDate
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            cmd.Parameters.Add("P_SAFE_HARBOR_CODE", OracleType.VarChar, 3).Value = acaSafeHarborCode

            safeHarborID = New OracleParameter("P_ACA_REP_SAFE_HAR_ID", OracleType.Number, 10)
            safeHarborID.Direction = ParameterDirection.InputOutput
            If acaSafeHarborID = "" Then
                safeHarborID.Value = DBNull.Value
            Else
                safeHarborID.Value = acaSafeHarborID
            End If
            cmd.Parameters.Add(safeHarborID)

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()
            If msg.Value = "SUCCESS" Then
                If mode <> "DELETE" Then
                    l_AcaRepSafeHarId = safeHarborID.Value
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(msg.Value.Replace("""", "'"))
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

    Protected Sub rgSafeHarbor_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgSafeHarbor.ItemDataBound
        If TypeOf e.Item Is IGridInsertItem And e.Item.IsInEditMode Then
            Dim rcbSafeHarborCode As RadComboBox = DirectCast(e.Item.FindControl("rcbSafeHarborCode"), RadComboBox)
            rcbSafeHarborCode.TabIndex = "1"
            rcbSafeHarborCode.Focus()
        End If
        If TypeOf e.Item Is GridEditableItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgSafeHarbor.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                'hide edit and delete imagebutton while editing
                If rgSafeHarbor.EditIndexes.Count > 0 Or rgSafeHarbor.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                    End If
                    DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                End If
                ' hide add new record button and show edit  imagebutton.

                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Safe Harbor Code : " + DataBinder.Eval(e.Item.DataItem, "SAFE_HARBOR_CODE").ToString
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                End If

                ' hide add new record button and show add  imagebutton.
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                    DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                End If
            End If
        End If
        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSafeHarbor.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSafeHarbor.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgSafeHarbor_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSafeHarbor.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSafeHarbor_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSafeHarbor.ItemInserted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgSafeHarbor_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSafeHarbor.ItemUpdated
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgSafeHarbor_PreRender(sender As Object, e As System.EventArgs) Handles rgSafeHarbor.PreRender
      
        If rgSafeHarbor.EditIndexes.Count = 1 Or rgSafeHarbor.MasterTableView.IsItemInserted Then
            rgSafeHarbor.ClientSettings.Selecting.AllowRowSelect = False
            rgSafeHarbor.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If l_AcaRepSafeHarId = "" Then
            If rgSafeHarbor.Items.Count > 0 And rgSafeHarbor.EditIndexes.Count = 0 And Not rgSafeHarbor.MasterTableView.IsItemInserted And rgSafeHarbor.SelectedIndexes.Count = 0 Then
                rgSafeHarbor.Items(0).Selected = True
                rgSafeHarbor.SelectedIndexes.Add(0)
            End If
        Else
            If rgSafeHarbor.MasterTableView.FindItemByKeyValue("ACA_REP_SAFE_HAR_ID", Convert.ToDecimal(l_AcaRepSafeHarId)) IsNot Nothing Then
                rgSafeHarbor.MasterTableView.FindItemByKeyValue("ACA_REP_SAFE_HAR_ID", Convert.ToDecimal(l_AcaRepSafeHarId)).Selected = True
            End If
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgSafeHarbor.AllowFilteringByColumn Then
                TryCast(rgSafeHarbor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgSafeHarbor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgSafeHarbor.AllowFilteringByColumn Then
                TryCast(rgSafeHarbor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgSafeHarbor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgSafeHarbor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If


    End Sub

    Protected Sub rgACARepFundType_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACARepFundType.ItemCommand

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_mode As String = ""
            Dim l_effective_date As String = ""
            Dim l_termination_date As String = ""
            Dim l_aca_rep_info_id As String = ""
            Dim l_aca_rep_fund_typ_id As String = ""
            Dim l_aca_fund_type_code As String = ""

            If e.CommandName = "PerformInsert" Then
                l_mode = "INSERT"
                l_aca_rep_fund_typ_id = ""
                l_effective_date = TryCast(e.Item.FindControl("rdpFundTypeEffectiveDate"), RadDatePicker).SelectedDate
                If TryCast(e.Item.FindControl("rdpFundTypeTerminationDate"), RadDatePicker).SelectedDate Is Nothing Then
                    l_termination_date = ""
                Else
                    l_termination_date = TryCast(e.Item.FindControl("rdpFundTypeTerminationDate"), RadDatePicker).SelectedDate
                End If
                l_aca_fund_type_code = TryCast(e.Item.FindControl("rcbFundTypeCode"), RadComboBox).SelectedValue.ToString
                l_aca_rep_info_id = rgLocation.SelectedValue

            ElseIf e.CommandName = "Update" Then
                l_mode = "UPDATE"
                l_effective_date = TryCast(e.Item.FindControl("rdpFundTypeEffectiveDate"), RadDatePicker).SelectedDate
                If TryCast(e.Item.FindControl("rdpFundTypeTerminationDate"), RadDatePicker).SelectedDate Is Nothing Then
                    l_termination_date = ""
                Else
                    l_termination_date = TryCast(e.Item.FindControl("rdpFundTypeTerminationDate"), RadDatePicker).SelectedDate
                End If
                l_aca_rep_fund_typ_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_REP_FUND_TYP_ID").ToString

            ElseIf e.CommandName = "Delete" Then
                l_mode = "DELETE"
                l_aca_rep_fund_typ_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_REP_FUND_TYP_ID").ToString
            End If

            Insert_Update_Delete_FundType(l_mode, l_aca_rep_fund_typ_id, l_effective_date, l_termination_date, l_aca_fund_type_code, l_aca_rep_info_id)
        End If

        If e.CommandName = "ShowFilter" Then
            rgACARepFundType.AllowFilteringByColumn = True
            TryCast(rgACARepFundType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgACARepFundType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgACARepFundType.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgACARepFundType.AllowFilteringByColumn = False
            ClearFilterExpression(rgACARepFundType)
            TryCast(rgACARepFundType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgACARepFundType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgACARepFundType.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgACARepFundType)
            rgACARepFundType.Rebind()
            rgACARepFundType.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgACARepFundType.Rebind()
        End If


        If e.CommandName = "InitInsert" Then
            rgACARepFundType.AllowFilteringByColumn = False
            ClearFilterExpression(rgACARepFundType)
            rgACARepFundType.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgACARepFundType.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgACARepFundType.ClientSettings.Selecting.AllowRowSelect = False
            rgACARepFundType.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgACARepFundType.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                l_AcaRepFundTypeId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_REP_FUND_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_AcaRepFundTypeId = ""
        End If
    End Sub

    Protected Sub Insert_Update_Delete_FundType(ByVal mode As String, ByVal acaRepFundTypID As String, ByVal effectiveDate As String, ByVal termDate As String, ByVal acaRepFundTypeCode As String, ByVal acaRepInfoID As String)
        Dim msg, FundTypID As OracleParameter
        Try
            Dim FundTypeQuery As String = " BEGIN " & _
                                            " IF :P_MODE = 'INSERT' THEN " & _
                                                " /* Insert the records */ " & _
                                                    " INSERT INTO " & _
                                                            " aca_rep_fund_types ( " & _
                                                                " aca_fund_typ_code " & _
                                            " , effective_date " & _
                                            " , termination_date " & _
                                            " , aca_rep_info_id " & _
                                                                " ) " & _
                                                        " VALUES ( " & _
                                            " :P_ACA_FUND_TYP_CODE " & _
                                            " , :P_EFFECTIVE_DATE " & _
                                            " , :P_TERMINATION_DATE " & _
                                            " , :P_ACA_REP_INFO_ID " & _
                                                                " ) " & _
                                            " RETURNING " & _
                                            " aca_rep_fund_typ_id " & _
                                            " INTO " & _
                                            " :P_ACA_REP_FUND_TYP_ID ; " & _
                                            " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                                " /* Upadte the records */ " & _
                                                    " UPDATE " & _
                                                            "  aca_rep_fund_types " & _
                                                        " SET " & _
                                                            " effective_date	 = :P_EFFECTIVE_DATE " & _
                                                            " , termination_date   = :P_TERMINATION_DATE " & _
                                                        " WHERE " & _
                                                                " aca_rep_fund_typ_id = :P_ACA_REP_FUND_TYP_ID ; " & _
                                            " ELSIF :P_MODE = 'DELETE' THEN " & _
                                                " /* Delete the records */ " & _
                                                " DELETE FROM aca_rep_fund_types WHERE aca_rep_fund_typ_id = :P_ACA_REP_FUND_TYP_ID ; " & _
                                            " END IF ; " & _
                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := 'ERR IN MNG_ACA_REP_FUND_TYPES - ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                        " END ; "

            con.Open()
            cmd = New OracleCommand(FundTypeQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = mode
            cmd.Parameters.Add("P_ACA_REP_INFO_ID", OracleType.Number, 10).Value = IIf(acaRepInfoID <> "", acaRepInfoID, DBNull.Value)
            If effectiveDate <> "" Then
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = effectiveDate
            Else
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            If termDate <> "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = termDate
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            cmd.Parameters.Add("P_ACA_FUND_TYP_CODE", OracleType.VarChar, 10).Value = acaRepFundTypeCode

            FundTypID = New OracleParameter("P_ACA_REP_FUND_TYP_ID", OracleType.Number, 10)
            FundTypID.Direction = ParameterDirection.InputOutput
            If acaRepFundTypID = "" Then
                FundTypID.Value = DBNull.Value
            Else
                FundTypID.Value = acaRepFundTypID
            End If
            cmd.Parameters.Add(FundTypID)

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()
            If msg.Value = "SUCCESS" Then
                If mode <> "DELETE" Then
                    l_AcaRepFundTypeId = FundTypID.Value
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(msg.Value.Replace("""", "'"))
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

    Protected Sub rgACARepFundType_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgACARepFundType.ItemDataBound
        If TypeOf e.Item Is IGridInsertItem And e.Item.IsInEditMode Then
            Dim rcbFundTypeCode As RadComboBox = DirectCast(e.Item.FindControl("rcbFundTypeCode"), RadComboBox)
            rcbFundTypeCode.TabIndex = "1"
            rcbFundTypeCode.Focus()
        End If

        If TypeOf e.Item Is GridEditableItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgACARepFundType.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                'hide edit and delete imagebutton while editing
                If rgACARepFundType.EditIndexes.Count > 0 Or rgACARepFundType.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                    End If
                    DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                End If
                ' hide add new record button and show edit  imagebutton.

                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Fund Type : " + DataBinder.Eval(e.Item.DataItem, "ACA_FUND_TYP_CODE").ToString
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                End If

                ' hide add new record button and show add  imagebutton.
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                    DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                End If
            End If
        End If
        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgACARepFundType.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgACARepFundType.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgACARepFundType_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgACARepFundType.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgACARepFundType_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgACARepFundType.ItemInserted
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

    Protected Sub rgACARepFundType_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgACARepFundType.ItemUpdated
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

    Protected Sub rgACARepFundType_PreRender(sender As Object, e As System.EventArgs) Handles rgACARepFundType.PreRender

        If l_AcaRepFundTypeId = "" Then
            If rgACARepFundType.Items.Count > 0 And rgACARepFundType.EditIndexes.Count = 0 And Not rgACARepFundType.MasterTableView.IsItemInserted And rgACARepFundType.SelectedIndexes.Count = 0 Then
                rgACARepFundType.Items(0).Selected = True
                rgACARepFundType.SelectedIndexes.Add(0)
            End If
        Else
            If rgACARepFundType.MasterTableView.FindItemByKeyValue("ACA_REP_FUND_TYP_ID", Convert.ToDecimal(l_AcaRepFundTypeId)) IsNot Nothing Then
                rgACARepFundType.MasterTableView.FindItemByKeyValue("ACA_REP_FUND_TYP_ID", Convert.ToDecimal(l_AcaRepFundTypeId)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgACARepFundType.AllowFilteringByColumn Then
                TryCast(rgACARepFundType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgACARepFundType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgACARepFundType.AllowFilteringByColumn Then
                TryCast(rgACARepFundType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgACARepFundType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgACARepFundType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub


    Protected Sub rgPlanStartMonth_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlanStartMonth.ItemCommand

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_mode As String = ""
            Dim l_effective_date As String = ""
            Dim l_termination_date As String = ""
            Dim l_aca_rep_info_id As String = ""
            Dim l_aca_pln_start_mon_id As String = ""
            Dim l_month As String = ""

            If e.CommandName = "PerformInsert" Then
                l_mode = "INSERT"
                l_aca_pln_start_mon_id = ""
                l_effective_date = TryCast(e.Item.FindControl("rdpPlanEffectiveDate"), RadDatePicker).SelectedDate
                If TryCast(e.Item.FindControl("rdpPlanTerminationDate"), RadDatePicker).SelectedDate Is Nothing Then
                    l_termination_date = ""
                Else
                    l_termination_date = TryCast(e.Item.FindControl("rdpPlanTerminationDate"), RadDatePicker).SelectedDate
                End If
                l_month = TryCast(e.Item.FindControl("rcbMonth"), RadComboBox).SelectedValue.ToString
                l_aca_rep_info_id = rgLocation.SelectedValue

            ElseIf e.CommandName = "Update" Then
                l_mode = "UPDATE"
                l_effective_date = TryCast(e.Item.FindControl("rdpPlanEffectiveDate"), RadDatePicker).SelectedDate
                If TryCast(e.Item.FindControl("rdpPlanTerminationDate"), RadDatePicker).SelectedDate Is Nothing Then
                    l_termination_date = ""
                Else
                    l_termination_date = TryCast(e.Item.FindControl("rdpPlanTerminationDate"), RadDatePicker).SelectedDate
                End If
                l_aca_pln_start_mon_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_PLN_START_MON_ID").ToString

            ElseIf e.CommandName = "Delete" Then
                l_mode = "DELETE"
                l_aca_pln_start_mon_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_PLN_START_MON_ID").ToString
            End If

            Insert_Update_Delete_PlanStartMonth(l_mode, l_aca_pln_start_mon_id, l_effective_date, l_termination_date, l_month, l_aca_rep_info_id)
        End If


        If e.CommandName = "ShowFilter" Then
            rgPlanStartMonth.AllowFilteringByColumn = True
            TryCast(rgPlanStartMonth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlanStartMonth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPlanStartMonth.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPlanStartMonth.AllowFilteringByColumn = False
            ClearFilterExpression(rgPlanStartMonth)
            TryCast(rgPlanStartMonth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlanStartMonth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgPlanStartMonth.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPlanStartMonth)
            rgPlanStartMonth.Rebind()
            rgPlanStartMonth.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgPlanStartMonth.Rebind()
        End If


        If e.CommandName = "InitInsert" Then
            rgPlanStartMonth.AllowFilteringByColumn = False
            ClearFilterExpression(rgPlanStartMonth)
            rgPlanStartMonth.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgPlanStartMonth.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgPlanStartMonth.ClientSettings.Selecting.AllowRowSelect = False
            rgPlanStartMonth.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgPlanStartMonth.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                l_AcaPlanStaetMonthId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_PLN_START_MON_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_AcaPlanStaetMonthId = ""
        End If
    End Sub

    Protected Sub Insert_Update_Delete_PlanStartMonth(ByVal mode As String, ByVal acaPlanStartMonID As String, ByVal effectiveDate As String, ByVal termDate As String, ByVal month As String, ByVal acaRepInfoID As String)
        Dim msg, plnMthID As OracleParameter
        Try
            Dim PlanQuery As String = " BEGIN " & _
                                            " IF :P_MODE = 'INSERT' THEN " & _
                                                " /* Insert the records */ " & _
                                                 " INSERT INTO " & _
                                                          " aca_plan_start_month ( " & _
                                                                " month " & _
                                           " , effective_date " & _
                                            " , termination_date " & _
                                           " , aca_rep_info_id " & _
                                                                " ) " & _
                                                        " VALUES ( " & _
                                           " :P_MONTH " & _
                                            " , :P_EFFECTIVE_DATE " & _
                                            " , :P_TERMINATION_DATE " & _
                                            " , :P_ACA_REP_INFO_ID " & _
                                                                " ) " & _
                                          " RETURNING " & _
                                            " aca_pln_start_mon_id " & _
                                          " INTO " & _
                                           " :P_ACA_PLN_START_MON_ID ; " & _
                                            " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                                " /* Upadte the records */ " & _
                                                  " UPDATE " & _
                                                            " aca_plan_start_month " & _
                                                        " SET " & _
                                                            " effective_date	 = :P_EFFECTIVE_DATE " & _
                                                            " , termination_date   = :P_TERMINATION_DATE " & _
                                                        " WHERE " & _
                                                             " aca_pln_start_mon_id = :P_ACA_PLN_START_MON_ID ; " & _
                                            " ELSIF :P_MODE = 'DELETE' THEN " & _
                                                " /* Delete the records */ " & _
                                                " DELETE FROM aca_plan_start_month WHERE aca_pln_start_mon_id = :P_ACA_PLN_START_MON_ID ; " & _
                                           "  END IF ; " & _
                                           " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                             " :P_MESSAGE := 'ERR IN MNG_ACA_PLAN_START_MONTH - ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                        " END ; "

            con.Open()
            cmd = New OracleCommand(PlanQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = mode
            cmd.Parameters.Add("P_ACA_REP_INFO_ID", OracleType.Number, 10).Value = IIf(acaRepInfoID <> "", acaRepInfoID, DBNull.Value)
            If effectiveDate <> "" Then
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = effectiveDate
            Else
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            If termDate <> "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = termDate
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            cmd.Parameters.Add("P_MONTH", OracleType.VarChar, 2).Value = month

            plnMthID = New OracleParameter("P_ACA_PLN_START_MON_ID", OracleType.Number, 10)
            plnMthID.Direction = ParameterDirection.InputOutput
            If acaPlanStartMonID = "" Then
                plnMthID.Value = DBNull.Value
            Else
                plnMthID.Value = acaPlanStartMonID
            End If
            cmd.Parameters.Add(plnMthID)

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()
            If msg.Value = "SUCCESS" Then
                If mode <> "DELETE" Then
                    l_AcaPlanStaetMonthId = plnMthID.Value
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(msg.Value.Replace("""", "'"))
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

    Protected Sub rgPlanStartMonth_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPlanStartMonth.ItemDataBound
      
        If TypeOf e.Item Is GridEditableItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgPlanStartMonth.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                'hide edit and delete imagebutton while editing
                If rgPlanStartMonth.EditIndexes.Count > 0 Or rgPlanStartMonth.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                    End If
                    DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                End If
                ' hide add new record button and show edit  imagebutton.

                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Plan Start Month : " + DataBinder.Eval(e.Item.DataItem, "MONTH").ToString
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                End If

                ' hide add new record button and show add  imagebutton.
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                    DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                End If
            End If
        End If
        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPlanStartMonth.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPlanStartMonth.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgPlanStartMonth_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPlanStartMonth.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlanStartMonth_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPlanStartMonth.ItemInserted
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

    Protected Sub rgPlanStartMonth_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPlanStartMonth.ItemUpdated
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

    Protected Sub rgPlanStartMonth_PreRender(sender As Object, e As System.EventArgs) Handles rgPlanStartMonth.PreRender

        If l_AcaPlanStaetMonthId = "" Then
            If rgPlanStartMonth.Items.Count > 0 And rgPlanStartMonth.EditIndexes.Count = 0 And Not rgPlanStartMonth.MasterTableView.IsItemInserted And rgPlanStartMonth.SelectedIndexes.Count = 0 Then
                rgPlanStartMonth.Items(0).Selected = True
                rgPlanStartMonth.SelectedIndexes.Add(0)
            End If
        Else
            If rgPlanStartMonth.MasterTableView.FindItemByKeyValue("ACA_PLN_START_MON_ID", Convert.ToDecimal(l_AcaPlanStaetMonthId)) IsNot Nothing Then
                rgPlanStartMonth.MasterTableView.FindItemByKeyValue("ACA_PLN_START_MON_ID", Convert.ToDecimal(l_AcaPlanStaetMonthId)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgPlanStartMonth.AllowFilteringByColumn Then
                TryCast(rgPlanStartMonth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgPlanStartMonth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgPlanStartMonth.AllowFilteringByColumn Then
                TryCast(rgPlanStartMonth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgPlanStartMonth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgPlanStartMonth.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    ''==========Plan Start Month-End======''

    <WebMethod(EnableSession:=True)> _
    Public Shared Function AdditionalInfoSave(ByVal alllowTransformFlag As String, ByVal emailID As String, ByVal notes As String, ByVal grpID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        Dim query As String = ""
        Dim ErrMsg As New OracleParameter
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            query = " DECLARE " & _
                        " l_count NUMBER ; " & _
                    " BEGIN " & _
                        " SELECT COUNT (*) INTO l_count FROM aca_group_addl_info WHERE grp_id = :P_GRP_ID ; " & _
                        " IF l_count = 0 THEN " & _
                            " INSERT INTO " & _
                                " aca_group_addl_info ( " & _
                                        " allow_transform_flag " & _
                                        " , email_id " & _
                                        " , notes " & _
                                        " , grp_id " & _
                                        " ) " & _
                                " VALUES ( " & _
                                        " :P_ALLOW_TRANSFORM_FLAG " & _
                                        " , :P_EMAIL_ID " & _
                                        " , :P_NOTES " & _
                                        " , :P_GRP_ID " & _
                                        " ) ; " & _
                        " ELSE " & _
                                " UPDATE " & _
                                        " aca_group_addl_info " & _
                                " SET " & _
                                        "  allow_transform_flag = :P_ALLOW_TRANSFORM_FLAG" & _
                                        " ,email_id= :P_EMAIL_ID" & _
                                        " ,notes= :P_NOTES" & _
                                " WHERE " & _
                                        " grp_id= :P_GRP_ID; " & _
                        " END IF ; " & _
                    " :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION " & _
                            " 	WHEN OTHERS THEN " & _
                                    " :P_MESSAGE := SQLERRM ; " & _
                    " END ;"

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_ALLOW_TRANSFORM_FLAG", OracleType.VarChar, 1).Value = alllowTransformFlag
            cmd.Parameters.Add("P_EMAIL_ID", OracleType.VarChar, 4000).Value = emailID
            cmd.Parameters.Add("P_NOTES", OracleType.VarChar).Value = notes
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = grpID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = String.Format(ErrMsg.Value)
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAdditionalInfo(ByVal grpID As String) As System.Collections.Generic.IList(Of AdditionalInfo)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAddress As New OracleDataAdapter
        Dim dsAddress As New DataSet
        Dim AdditionalInfo As New AdditionalInfo
        Dim query As String = String.Empty
        Dim AddionalInfoList As New System.Collections.Generic.List(Of AdditionalInfo)

        If HttpContext.Current.Session("username") Is Nothing Then
            AdditionalInfo = New AdditionalInfo
            AdditionalInfo.ErrMsg = "Session Expired"
            AddionalInfoList.Add(AdditionalInfo)
        End If
        Try
            query = " SELECT " & _
                                    "  allow_transform_flag                        allowTransformFlag" & _
                                    " , email_id                                   emailID " & _
                                    " , notes                                      notes" & _
                     " FROM " & _
                                    " aca_group_addl_info " & _
                     " WHERE " & _
                                    " grp_id= " & grpID

            con.Open()
            cmd = New OracleCommand(query, con)
            daAddress.SelectCommand = cmd
            daAddress.Fill(dsAddress)

            For Each dr As DataRow In dsAddress.Tables(0).Rows
                AdditionalInfo = New AdditionalInfo
                AdditionalInfo.allowTransformFlag = dr("allowTransformFlag").ToString
                AdditionalInfo.emailID = dr("emailID").ToString
                AdditionalInfo.notes = dr("notes").ToString
                AdditionalInfo.ErrMsg = "SUCCESS"
                AddionalInfoList.Add(AdditionalInfo)
            Next
        Catch ex As Exception
            AdditionalInfo = New AdditionalInfo
            AdditionalInfo.ErrMsg = ex.Message.Replace("""", "'")
            AddionalInfoList.Add(AdditionalInfo)
        Finally
            dsAddress.Clear()
            daAddress.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AddionalInfoList
    End Function

    Public Class AdditionalInfo
        Private _emailID As String
        Private _allowTransformFlag As String
        Private _notes As String
        Private _errMsg As String

        Public Property emailID() As String
            Get
                Return Me._emailID
            End Get
            Set(ByVal value As String)
                If Me._emailID <> value Then
                    Me._emailID = value
                End If
            End Set
        End Property
        Public Property allowTransformFlag() As String
            Get
                Return Me._allowTransformFlag
            End Get
            Set(ByVal value As String)
                If Me._allowTransformFlag <> value Then
                    Me._allowTransformFlag = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ApplyChanges(ByVal acaRepInfoID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result = "SUCCESS"
        Dim errMsg As OracleParameter

        Try
            con.Open()
            cmd = New OracleCommand("aca_rep_pkg.aca_apply_all_forms", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_ACA_REP_INFO_ID", OracleType.VarChar, 10).Value = acaRepInfoID
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            result = String.Format(errMsg.Value)
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function AffectedRecords(ByVal acaRepInfoID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = ""
        Dim drRecords As OracleDataReader

        Try
            con.Open()
            query = " SELECT " & _
                         " ary.report_year														                                CurrentYear  " & _
                         " , aar.report														                                    FormType " & _
                         " , DECODE(NVL(aar.report, '~'), '1095B', '1094B' , '1095C', '1094C')	                                aca94FormType " & _
                         " , DECODE(NVL(aar.report, '~')  " & _
                         " , '1095B', (SELECT COUNT(*) FROM aca_1095b_part1_2_3 WHERE aca_ann_rep_id = aar.aca_ann_rep_id) " & _
                         " , '1095C', (SELECT COUNT(*) FROM aca_1095c_part1 WHERE aca_ann_rep_id = aar.aca_ann_rep_id)) 		 ACACount " & _
                    " FROM " & _
                         " aca_reporting_year ary " & _
                         " LEFT JOIN aca_annual_reports aar ON (aca_rep_info_id = :P_ACA_REP_INFO_ID AND aar.aca_rep_year_id = ary.aca_rep_year_id AND aar.report IN ('1095B', '1095C')) " & _
                    " WHERE " & _
                         " ary.current_year_flag = 'Y' "


            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_ACA_REP_INFO_ID", OracleType.VarChar, 10).Value = acaRepInfoID
            drRecords = cmd.ExecuteReader()
            If drRecords.HasRows Then
                drRecords.Read()
                result = String.Format("{0}|{1}|{2}|{3}", drRecords("ACACount"), drRecords("CurrentYear"), drRecords("FormType"), drRecords("aca94FormType"))
            End If
            drRecords.Close()
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function RegenerateForm(ByVal acaRepInfoID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim errMsg As OracleParameter
        Dim result = "SUCCESS"
        Dim acaReportYear As String = ""

        Try
            Dim query As String = "SELECT " & _
                                        " report_year " & _
                                   " FROM " & _
                                        " aca_reporting_year " & _
                                   " WHERE " & _
                                        "current_year_flag = 'Y'"

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            acaReportYear = cmd.ExecuteScalar().ToString()

        Catch ex As Exception
            acaReportYear = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Try
            con.Open()
            cmd = New OracleCommand("ACA_REP_PKG.ACA_REGENERATE_FORM", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_ACA_REP_INFO_ID", OracleType.VarChar, 10).Value = acaRepInfoID
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            result = String.Format("{0}|{1}", errMsg.Value, acaReportYear)
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function


    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
End Class

