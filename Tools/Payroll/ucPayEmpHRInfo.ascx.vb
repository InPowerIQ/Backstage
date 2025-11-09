'' Purpose : To  set up the Employee HR Information

''      Who                   When                What  
''   ----------             -----------           -------
''  Palani                  04-Dec-2015          Initial (Changed the page aspx to ascx)
''  Palani                  01-Apr-2016         Need to fix Training tab - tab index problem
''  Palani                  08-Apr-2016         Minimal the code as per comments on (08-Apr-16)
''  Palani                  20-Apr-2016         Change the code as per Testing comments (19-Apr-16)
''  Ramsekar.K              02-Sep-2016         In Reviews Tab, Comments column value sends to Upper case.
''                                              In Trainings Tab, Fixed Format mask in hours column.
''
'' Dhamu                    08-Feb-2019             Added ORDER BY Active Payroll Group, TermDate Desc, HireDate Desc for Employment Record
''
''=======================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Partial Class Tools_Payroll_ucPayEmpHRInfo
    Inherits System.Web.UI.UserControl
    Dim l_conStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim sdr As OracleDataReader
    Dim EmpEduID As String = ""
    Dim EmpSkillSetID As String = ""
    Dim EmpTraID As String = ""
    Dim EmpRevID As String = ""
    Dim EmpCompPropID As String = ""
    Dim EmpHREvtID As String = ""
    Dim EmpTstResID As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        edsPayParties.ConnectionString = l_conStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        edsEmployment.ConnectionString = l_conStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        edsEmpInfo.ConnectionString = l_conStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        edsEducations.ConnectionString = l_conStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        EdsEducationLevels.ConnectionString = l_conStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        edsEmployeeSkills.ConnectionString = l_conStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        edsSkillSets.ConnectionString = l_conStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        edsSkillRatings.ConnectionString = l_conStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        edsEmpTrainings.ConnectionString = l_conStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        edsEmpReviews.ConnectionString = l_conStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        sdsEmpRevInfo.ConnectionString = l_conStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsEmpRevRatings.ConnectionString = l_conStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        edsProperties.ConnectionString = l_conStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        edsEmpHREvents.ConnectionString = l_conStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        edsEmpHREventTypes.ConnectionString = l_conStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        edsTestResults.ConnectionString = l_conStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        sdsMandatoryTrainings.ConnectionString = l_conStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        If Not Page.IsPostBack Then
            rtsEmpHRInfo_TabClick(rtsEmpHRInfo, New Telerik.Web.UI.RadTabStripEventArgs(rtsEmpHRInfo.SelectedTab))
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgEmployment.MasterTableView.GetColumn("GROUPS.GRP_NUM").CurrentFilterValue = "" Then
            rgEmployment.MasterTableView.GetColumn("GROUPS.GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEmployment.MasterTableView.GetColumn("GROUPS.NAME").CurrentFilterValue = "" Then
            rgEmployment.MasterTableView.GetColumn("GROUPS.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEmployment.MasterTableView.GetColumn("HIRE_DATE").CurrentFilterValue = "" Then
            rgEmployment.MasterTableView.GetColumn("HIRE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgEmployment.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgEmployment.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgEducations.MasterTableView.GetColumn("EDU_LEVEL_CODE").CurrentFilterValue = "" Then
            rgEducations.MasterTableView.GetColumn("EDU_LEVEL_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEducations.MasterTableView.GetColumn("INSTITUTION").CurrentFilterValue = "" Then
            rgEducations.MasterTableView.GetColumn("INSTITUTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEducations.MasterTableView.GetColumn("MAJOR_SUBJECT").CurrentFilterValue = "" Then
            rgEducations.MasterTableView.GetColumn("MAJOR_SUBJECT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEducations.MasterTableView.GetColumn("GPA_SCORE").CurrentFilterValue = "" Then
            rgEducations.MasterTableView.GetColumn("GPA_SCORE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgEducations.MasterTableView.GetColumn("FROM_DATE").CurrentFilterValue = "" Then
            rgEducations.MasterTableView.GetColumn("FROM_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgEducations.MasterTableView.GetColumn("TO_DATE").CurrentFilterValue = "" Then
            rgEducations.MasterTableView.GetColumn("TO_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgEducations.MasterTableView.GetColumn("EDUCATION_LEVELS.EDU_LEVEL_CODE").CurrentFilterValue = "" Then
            rgEducations.MasterTableView.GetColumn("EDUCATION_LEVELS.EDU_LEVEL_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSkills.MasterTableView.GetColumn("SKILL_SETS.SKILL_SET_CODE").CurrentFilterValue = "" Then
            rgSkills.MasterTableView.GetColumn("SKILL_SETS.SKILL_SET_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSkills.MasterTableView.GetColumn("SKILL_SET_RATE_CODE").CurrentFilterValue = "" Then
            rgSkills.MasterTableView.GetColumn("SKILL_SET_RATE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSkills.MasterTableView.GetColumn("ESS_COMMENT").CurrentFilterValue = "" Then
            rgSkills.MasterTableView.GetColumn("ESS_COMMENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSkills.MasterTableView.GetColumn("SkillDesc").CurrentFilterValue = "" Then
            rgSkills.MasterTableView.GetColumn("SkillDesc").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSkills.MasterTableView.GetColumn("SkillRateDesc").CurrentFilterValue = "" Then
            rgSkills.MasterTableView.GetColumn("SkillRateDesc").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEmpTrainings.MasterTableView.GetColumn("MANDATORY_TRAININGS.CATEGORY").CurrentFilterValue = "" Then
            rgEmpTrainings.MasterTableView.GetColumn("MANDATORY_TRAININGS.CATEGORY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEmpTrainings.MasterTableView.GetColumn("MANDATORY_TRAININGS.TRAINING_FREQUENCY").CurrentFilterValue = "" Then
            rgEmpTrainings.MasterTableView.GetColumn("MANDATORY_TRAININGS.TRAINING_FREQUENCY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEmpTrainings.MasterTableView.GetColumn("NUMBER_OF_HOURS").CurrentFilterValue = "" Then
            rgEmpTrainings.MasterTableView.GetColumn("NUMBER_OF_HOURS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgEmpTrainings.MasterTableView.GetColumn("DATE_FROM").CurrentFilterValue = "" Then
            rgEmpTrainings.MasterTableView.GetColumn("DATE_FROM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgEmpTrainings.MasterTableView.GetColumn("DATE_TO").CurrentFilterValue = "" Then
            rgEmpTrainings.MasterTableView.GetColumn("DATE_TO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgEmpReviews.MasterTableView.GetColumn("CLIENT_REVIEW_INFO.REVIEW_TYPE").CurrentFilterValue = "" Then
            rgEmpReviews.MasterTableView.GetColumn("CLIENT_REVIEW_INFO.REVIEW_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEmpReviews.MasterTableView.GetColumn("REVIEW_RATINGS.REV_RATING_CODE").CurrentFilterValue = "" Then
            rgEmpReviews.MasterTableView.GetColumn("REVIEW_RATINGS.REV_RATING_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEmpReviews.MasterTableView.GetColumn("REVIEW_DATE").CurrentFilterValue = "" Then
            rgEmpReviews.MasterTableView.GetColumn("REVIEW_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgEmpReviews.MasterTableView.GetColumn("NEXT_REVIEW_DATE").CurrentFilterValue = "" Then
            rgEmpReviews.MasterTableView.GetColumn("NEXT_REVIEW_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgEmpReviews.MasterTableView.GetColumn("ER_COMMENT").CurrentFilterValue = "" Then
            rgEmpReviews.MasterTableView.GetColumn("ER_COMMENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEmpReviews.MasterTableView.GetColumn("CLIENT_REVIEW_INFO.FREQUENCY").CurrentFilterValue = "" Then
            rgEmpReviews.MasterTableView.GetColumn("CLIENT_REVIEW_INFO.FREQUENCY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEmpReviews.MasterTableView.GetColumn("REVIEW_RATINGS.DESCRIPTION").CurrentFilterValue = "" Then
            rgEmpReviews.MasterTableView.GetColumn("REVIEW_RATINGS.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProperties.MasterTableView.GetColumn("ITEM_NAME").CurrentFilterValue = "" Then
            rgProperties.MasterTableView.GetColumn("ITEM_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProperties.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgProperties.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProperties.MasterTableView.GetColumn("CHECK_OUT_DATE").CurrentFilterValue = "" Then
            rgProperties.MasterTableView.GetColumn("CHECK_OUT_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgProperties.MasterTableView.GetColumn("RETURN_DATE").CurrentFilterValue = "" Then
            rgProperties.MasterTableView.GetColumn("RETURN_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgProperties.MasterTableView.GetColumn("NOTES").CurrentFilterValue = "" Then
            rgProperties.MasterTableView.GetColumn("NOTES").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEmpevents.MasterTableView.GetColumn("EVENT_TYPE").CurrentFilterValue = "" Then
            rgEmpevents.MasterTableView.GetColumn("EVENT_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEmpevents.MasterTableView.GetColumn("EVENT_DATE").CurrentFilterValue = "" Then
            rgEmpevents.MasterTableView.GetColumn("EVENT_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgEmpevents.MasterTableView.GetColumn("REGARDING").CurrentFilterValue = "" Then
            rgEmpevents.MasterTableView.GetColumn("REGARDING").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEmpevents.MasterTableView.GetColumn("NOTES").CurrentFilterValue = "" Then
            rgEmpevents.MasterTableView.GetColumn("NOTES").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTests.MasterTableView.GetColumn("TEST_NAME").CurrentFilterValue = "" Then
            rgTests.MasterTableView.GetColumn("TEST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTests.MasterTableView.GetColumn("RESULTS").CurrentFilterValue = "" Then
            rgTests.MasterTableView.GetColumn("RESULTS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTests.MasterTableView.GetColumn("COMPLETED_DATE").CurrentFilterValue = "" Then
            rgTests.MasterTableView.GetColumn("COMPLETED_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub rgEmpHRInfo_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEmpHRInfo.ItemCommand
        If e.CommandName = "RowClick" Then
            rgEmployment.Rebind()
        End If
    End Sub

    Protected Sub rgEmpHRInfo_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEmpHRInfo.PreRender
        If rgEmpHRInfo.MasterTableView.Items.Count > 0 And rgEmpHRInfo.SelectedIndexes.Count = 0 Then
            rgEmpHRInfo.SelectedIndexes.Add(0)
            rgEmpHRInfo.MasterTableView.Items(0).Selected = True
            rgEmpHRInfo.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If
    End Sub

    Protected Sub edsEmployment_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEmployment.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgEmployment.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_conStr.GenerateWhereClause(rgEmployment, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += "it.PTY_ID= " & If(rgEmpHRInfo.SelectedValue Is Nothing, "0", rgEmpHRInfo.SelectedValue)
    End Sub

    Protected Sub rgEmployment_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEmployment.ItemCommand

        If e.CommandName = "RowClick" Then
            DisbleAttachmentButton()
            rgEmpInfo.Rebind()
        End If


        If e.CommandName = "ShowFilter" Then
            rgEmployment.AllowFilteringByColumn = True
            TryCast(rgEmployment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkEmploymentShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEmployment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkEmploymentShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgEmployment.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEmployment.AllowFilteringByColumn = False
            EmpHRClearFilter(rgEmployment)
            TryCast(rgEmployment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkEmploymentShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEmployment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkEmploymentShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgEmployment.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            EmpHRClearFilter(rgEmployment)
            rgEmployment.Rebind()
            rgEmployment.AllowFilteringByColumn = True
        End If
        If e.CommandName = "RebindGrid" Then
            rgEmployment.Rebind()
        End If
    End Sub

    Protected Sub EmpHRClearFilter(ByVal filtergrid As RadGrid)
        For Each EmploymentCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf EmploymentCol Is GridTemplateColumn Then
                Dim EmploymentClumn As GridTemplateColumn = TryCast(EmploymentCol, GridTemplateColumn)
                EmploymentClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgEmployment_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEmployment.PreRender
        If rgEmployment.MasterTableView.Items.Count > 0 And rgEmployment.SelectedIndexes.Count = 0 And Not rgEmployment.MasterTableView.IsItemInserted Then
            rgEmployment.SelectedIndexes.Add(0)
            rgEmployment.MasterTableView.Items(0).Selected = True
            rgEmployment.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgEmployment.MasterTableView.Items.Count = 0 Then
            rgEmpInfo.Rebind()
        End If

        If rgEmployment.AllowFilteringByColumn Then
            TryCast(rgEmployment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkEmploymentShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEmployment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkEmploymentShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEmployment.AllowFilteringByColumn Then
            TryCast(rgEmployment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkEmploymentShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEmployment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkEmploymentShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEmployment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkEmploymentClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub edsEmpInfo_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEmpInfo.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgEmpInfo.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_conStr.GenerateWhereClause(rgEmpInfo, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += "it.grp_ins_id= " & If(rgEmployment.SelectedValue Is Nothing, "0", rgEmployment.SelectedValue)
    End Sub

    Protected Sub rgEmpInfo_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEmpInfo.ItemCommand

        If e.CommandName = "RowClick" Then
            rgEducations.DataSourceID = edsEducations.ID
            rgEducations.Rebind()
            rgSkills.DataSourceID = edsEmployeeSkills.ID
            rgSkills.Rebind()
            rgEmpTrainings.DataSourceID = edsEmpTrainings.ID
            rgEmpTrainings.Rebind()
            rgEmpReviews.DataSourceID = edsEmpReviews.ID
            rgEmpReviews.Rebind()
            rgProperties.DataSourceID = edsProperties.ID
            rgProperties.Rebind()
            rgEmpevents.DataSourceID = edsEmpHREvents.ID
            rgEmpevents.Rebind()
            rgTests.DataSourceID = edsTestResults.ID
            rgTests.Rebind()
            hfCliPayInfoId.Value = rgEmpInfo.MasterTableView.DataKeyValues(e.Item.ItemIndex)("CLIENT_PAY_INFO_ID").ToString
        End If
    End Sub

    Protected Sub rgEmpInfo_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEmpInfo.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim Grp_ins_id As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GRP_INS_ID").ToString()

            If e.Item.ItemIndex >= 0 Then
                Dim imgEmpAttachment As ImageButton = TryCast(dataItem.FindControl("imgEmpAttachment"), ImageButton)
                imgEmpAttachment.OnClientClick = String.Format("return imgEmpAttachment_OnClientClick('{0}')", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EMP_PAY_INFO_ID").ToString())
            End If
        End If

    End Sub

    Protected Sub rgEmpInfo_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEmpInfo.PreRender

        If rgEmpInfo.MasterTableView.Items.Count > 0 And rgEmpInfo.SelectedIndexes.Count = 0 Then
            rgEmpInfo.SelectedIndexes.Add(0)
            rgEmpInfo.MasterTableView.Items(0).Selected = True
            rgEmpInfo.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgEmpInfo.MasterTableView.Items.Count = 0 Then
            rgEducations.DataSourceID = edsEducations.ID
            rgEducations.Rebind()
            rgSkills.DataSourceID = edsEmployeeSkills.ID
            rgSkills.Rebind()
            rgEmpTrainings.DataSourceID = edsEmpTrainings.ID
            rgEmpTrainings.Rebind()
            rgEmpReviews.DataSourceID = edsEmpReviews.ID
            rgEmpReviews.Rebind()
            rgProperties.DataSourceID = edsProperties.ID
            rgProperties.Rebind()
            rgEmpevents.DataSourceID = edsEmpHREvents.ID
            rgEmpevents.Rebind()
            rgTests.DataSourceID = edsTestResults.ID
            rgTests.Rebind()
        End If
    End Sub

    Protected Sub edsEducations_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEducations.Inserted, edsEducations.Updated
        If e.Exception Is Nothing Then
            EmpEduID = DirectCast(e.Entity, PayrollEmpHR.EMP_EDUCATION).EMP_EDU_ID
        End If
    End Sub

    Protected Sub edsEducations_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEducations.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgEducations.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_conStr.GenerateWhereClause(rgEducations, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.emp_pay_info_id= " & If(rgEmpInfo.SelectedValue Is Nothing, "0", rgEmpInfo.SelectedValue)
    End Sub

    Protected Sub rgEducations_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEducations.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEducations_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEducations.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEducations_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEducations.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEducations_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEducations.PreRender
        If EmpEduID = "" Then
            If rgEducations.MasterTableView.Items.Count > 0 And rgEducations.EditItems.Count = 0 And rgEducations.SelectedIndexes.Count = 0 And Not rgEducations.MasterTableView.IsItemInserted Then
                rgEducations.SelectedIndexes.Add(0)
                rgEducations.MasterTableView.Items(0).Selected = True
                rgEducations.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgEducations.MasterTableView.FindItemByKeyValue("EMP_EDU_ID", Convert.ToInt32(EmpEduID)) IsNot Nothing Then
                rgEducations.MasterTableView.FindItemByKeyValue("EMP_EDU_ID", Convert.ToInt32(EmpEduID)).Selected = True
            End If
        End If

        If rgEducations.AllowFilteringByColumn Then
            TryCast(rgEducations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEducationShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEducations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEducationShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEducations.AllowFilteringByColumn Then
            TryCast(rgEducations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEducationShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEducations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEducationShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEducations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEducationClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgEducations_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEducations.ItemCommand

        If e.CommandName = "InitInsert" Then
            EmpHRClearFilter(rgEducations)
            rgEducations.AllowFilteringByColumn = False
            rgEducations.MasterTableView.ClearSelectedItems()
            rgEducations.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgEducations.AllowFilteringByColumn = True
            TryCast(rgEducations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEducationShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEducations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEducationShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgEducations.DataSourceID = edsEducations.ID
            rgEducations.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEducations.AllowFilteringByColumn = False
            EmpHRClearFilter(rgEducations)
            TryCast(rgEducations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEducationShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEducations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEducationShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgEducations.DataSourceID = edsEducations.ID
            rgEducations.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            EmpHRClearFilter(rgEducations)
            rgEducations.DataSourceID = edsEducations.ID
            rgEducations.Rebind()
            rgEducations.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgEducations.DataSourceID = edsEducations.ID
            rgEducations.Rebind()
        End If

        '' Selecting added or Edited Record

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                EmpEduID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EMP_EDU_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            EmpEduID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgEducations.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgEducations.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgEducations_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEducations.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgEducations.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

            If rgEducations.EditIndexes.Count > 0 Or rgEducations.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim InitInsertButton As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                InitInsertButton.OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkEducationShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkEducationClearFilter"), LinkButton).Visible = False

                If rgEducations.EditIndexes.Count > 0 Then
                    If rgEducations.EditIndexes(0) = e.Item.ItemIndex Then
                        InitInsertButton.Text = String.Format("Edit Education : {0}", DataBinder.Eval(e.Item.DataItem, "EDUCATION_LEVELS.EDU_LEVEL_CODE").ToString)
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEducations.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("EDUCATION_LEVELS.EDU_LEVEL_CODE").FindControl("rcbEducationLevels"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEducations.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("EDUCATION_LEVELS.EDU_LEVEL_CODE").FindControl("rcbEducationLevels"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub edsEmployeeSkills_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEmployeeSkills.Inserted, edsEmployeeSkills.Updated
        If e.Exception Is Nothing Then
            EmpSkillSetID = DirectCast(e.Entity, PayrollEmpHR.EMPLOYEE_SKILL_SETS).EMP_SKILL_SET_ID
        End If
    End Sub

    Protected Sub edsEmployeeSkills_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEmployeeSkills.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgSkills.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_conStr.GenerateWhereClause(rgSkills, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.emp_pay_info_id= " & If(rgEmpInfo.SelectedValue Is Nothing, "0", rgEmpInfo.SelectedValue)
    End Sub

    Protected Sub rgSkills_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSkills.ItemCommand

        If e.CommandName = "InitInsert" Then
            EmpHRClearFilter(rgSkills)
            rgSkills.AllowFilteringByColumn = False
            rgSkills.MasterTableView.ClearSelectedItems()
            rgSkills.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgSkills.AllowFilteringByColumn = True
            TryCast(rgSkills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSkillsShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSkills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSkillsShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgSkills.DataSourceID = edsEmployeeSkills.ID
            rgSkills.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSkills.AllowFilteringByColumn = False
            EmpHRClearFilter(rgSkills)
            TryCast(rgSkills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSkillsShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSkills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSkillsShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgSkills.DataSourceID = edsEmployeeSkills.ID
            rgSkills.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            EmpHRClearFilter(rgSkills)
            rgSkills.DataSourceID = edsEmployeeSkills.ID
            rgSkills.Rebind()
            rgSkills.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgSkills.DataSourceID = edsEmployeeSkills.ID
            rgSkills.Rebind()
        End If

        '' Selecting added or Edited Record

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                EmpSkillSetID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EMP_SKILL_SET_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            EmpSkillSetID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgSkills.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgSkills.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgSkills_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSkills.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgSkills.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

            If rgSkills.EditIndexes.Count > 0 Or rgSkills.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim InitInsertButton As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                InitInsertButton.OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkSkillsShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSkillsClearFilter"), LinkButton).Visible = False
                If rgSkills.EditIndexes.Count > 0 Then
                    If rgSkills.EditIndexes(0) = e.Item.ItemIndex Then
                        InitInsertButton.Text = String.Format("Edit Skill : {0}", DataBinder.Eval(e.Item.DataItem, "SKILL_SETS.SKILL_SET_CODE").ToString)
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSkills.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("SKILL_SETS.SKILL_SET_CODE").FindControl("rcbSkillSets"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSkills.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("SKILL_SETS.SKILL_SET_CODE").FindControl("rcbSkillSets"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgSkills_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSkills.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSkills_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSkills.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSkills_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSkills.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSkills_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSkills.PreRender
        If EmpSkillSetID = "" Then
            If rgSkills.MasterTableView.Items.Count > 0 And rgSkills.EditItems.Count = 0 And rgSkills.SelectedIndexes.Count = 0 And Not rgSkills.MasterTableView.IsItemInserted Then
                rgSkills.SelectedIndexes.Add(0)
                rgSkills.MasterTableView.Items(0).Selected = True
                rgSkills.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgSkills.MasterTableView.FindItemByKeyValue("EMP_SKILL_SET_ID", Convert.ToInt32(EmpSkillSetID)) IsNot Nothing Then
                rgSkills.MasterTableView.FindItemByKeyValue("EMP_SKILL_SET_ID", Convert.ToInt32(EmpSkillSetID)).Selected = True
            End If
        End If

        If rgSkills.AllowFilteringByColumn Then
            TryCast(rgSkills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSkillsShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSkills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSkillsShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSkills.AllowFilteringByColumn Then
            TryCast(rgSkills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSkillsShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSkills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSkillsShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSkills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSkillsClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsEmpTrainings_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEmpTrainings.Inserted, edsEmpTrainings.Updated
        If e.Exception Is Nothing Then
            EmpTraID = DirectCast(e.Entity, PayrollEmpHR.EMP_TRAININGS).EMP_TRN_ID
        End If
    End Sub

    Protected Sub edsEmpTrainings_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEmpTrainings.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgEmpTrainings.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_conStr.GenerateWhereClause(rgEmpTrainings, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.emp_pay_info_id= " & If(rgEmpInfo.SelectedValue Is Nothing, "0", rgEmpInfo.SelectedValue)
    End Sub

    Protected Sub rgEmpTrainings_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEmpTrainings.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEmpTrainings_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEmpTrainings.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEmpTrainings_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEmpTrainings.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEmpTrainings_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEmpTrainings.PreRender
        If EmpTraID = "" Then
            If rgEmpTrainings.MasterTableView.Items.Count > 0 And rgEmpTrainings.EditItems.Count = 0 And rgEmpTrainings.SelectedIndexes.Count = 0 And Not rgEmpTrainings.MasterTableView.IsItemInserted Then
                rgEmpTrainings.SelectedIndexes.Add(0)
                rgEmpTrainings.MasterTableView.Items(0).Selected = True
                rgEmpTrainings.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgEmpTrainings.MasterTableView.FindItemByKeyValue("EMP_TRN_ID", Convert.ToInt32(EmpTraID)) IsNot Nothing Then
                rgEmpTrainings.MasterTableView.FindItemByKeyValue("EMP_TRN_ID", Convert.ToInt32(EmpTraID)).Selected = True
            End If
        End If

        If rgEmpTrainings.AllowFilteringByColumn Then
            TryCast(rgEmpTrainings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEmpTrainings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEmpTrainings.AllowFilteringByColumn Then
            TryCast(rgEmpTrainings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEmpTrainings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEmpTrainings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgEmpTrainings_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEmpTrainings.ItemCommand

        If e.CommandName = "InitInsert" Then
            EmpHRClearFilter(rgEmpTrainings)
            rgEmpTrainings.AllowFilteringByColumn = False
            rgEmpTrainings.MasterTableView.ClearSelectedItems()
            rgEmpTrainings.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgEmpTrainings.AllowFilteringByColumn = True
            TryCast(rgEmpTrainings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEmpTrainings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgEmpTrainings.DataSourceID = edsEmpTrainings.ID
            rgEmpTrainings.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEmpTrainings.AllowFilteringByColumn = False
            EmpHRClearFilter(rgEmpTrainings)
            TryCast(rgEmpTrainings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEmpTrainings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrainingShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgEmpTrainings.DataSourceID = edsEmpTrainings.ID
            rgEmpTrainings.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            EmpHRClearFilter(rgEmpTrainings)
            rgEmpTrainings.DataSourceID = edsEmpTrainings.ID
            rgEmpTrainings.Rebind()
            rgEmpTrainings.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgEmpTrainings.DataSourceID = edsEmpTrainings.ID
            rgEmpTrainings.Rebind()
        End If

        '' Selecting added or Edited Record

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                EmpTraID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EMP_TRN_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            EmpTraID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgEmpTrainings.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgEmpTrainings.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgEmpTrainings_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEmpTrainings.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgEmpTrainings.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

            If rgEmpTrainings.EditIndexes.Count > 0 Or rgEmpTrainings.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim InitInsertButton As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                InitInsertButton.OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkTrainingShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTrainingClearFilter"), LinkButton).Visible = False

                If rgEmpTrainings.EditIndexes.Count > 0 Then
                    If rgEmpTrainings.EditIndexes(0) = e.Item.ItemIndex Then
                        'InitInsertButton.Text = "Edit Category: " + categoryCode
                        InitInsertButton.Text = String.Format("Edit Category : {0}", DataBinder.Eval(e.Item.DataItem, "MANDATORY_TRAININGS.CATEGORY").ToString)
                        TryCast(e.Item.FindControl("lblJobDescription"), Label).Text = GetJobTrnDescription(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("MAND_TRN_ID"))
                    End If
                End If
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If
            End If

            If Not e.Item.IsInEditMode And Not e.Item.OwnerTableView.IsItemInserted Then
                TryCast(e.Item.FindControl("lblJobDescr"), Label).Text = GetJobTrnDescription(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("MAND_TRN_ID"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEmpTrainings.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("MANDATORY_TRAININGS.CATEGORY").FindControl("rcbMandatoryTraining"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEmpTrainings.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("MANDATORY_TRAININGS.CATEGORY").FindControl("rcbMandatoryTraining"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Public Function GetJobTrnDescription(ByVal mandTrainingID As String) As String
        Dim l_desc As String = String.Empty
        Dim L_query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        con = New OracleConnection(l_conStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

        Try
            L_query = String.Format(" SELECT " & _
                                            " job_trn_description " & _
                                    " FROM " & _
                                            " client_mandatory_training_view " & _
                                    " WHERE " & _
                                            " mand_trn_id = {0} ", mandTrainingID)
            con.Open()
            cmd = New OracleCommand(L_query, con)
            l_desc = cmd.ExecuteScalar.ToString
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page.Page).Alert("Problem in Job Training Description.")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_desc
    End Function

    Protected Sub edsEmpReviews_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsEmpReviews.Inserting
        Dim ReviewComments = TryCast(e.Entity, PayrollEmpHR.EMPLOYEE_REVIEWS)
        If ReviewComments.ER_COMMENT IsNot Nothing Then
            ReviewComments.ER_COMMENT = ReviewComments.ER_COMMENT.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsEmpReviews_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsEmpReviews.Updating
        Dim ReviewComments = TryCast(e.Entity, PayrollEmpHR.EMPLOYEE_REVIEWS)
        If ReviewComments.ER_COMMENT IsNot Nothing Then
            ReviewComments.ER_COMMENT = ReviewComments.ER_COMMENT.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsEmpReviews_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEmpReviews.Inserted, edsEmpReviews.Updated
        If e.Exception Is Nothing Then
            EmpRevID = DirectCast(e.Entity, PayrollEmpHR.EMPLOYEE_REVIEWS).EMP_REV_ID
        End If
    End Sub

    Protected Sub edsEmpReviews_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEmpReviews.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgEmpReviews.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_conStr.GenerateWhereClause(rgEmpReviews, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.emp_pay_info_id= " & If(rgEmpInfo.SelectedValue Is Nothing, "0", rgEmpInfo.SelectedValue)
    End Sub

    Protected Sub rgEmpReviews_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEmpReviews.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEmpReviews_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEmpReviews.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEmpReviews_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEmpReviews.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEmpReviews_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEmpReviews.PreRender
        If EmpRevID = "" Then
            If rgEmpReviews.MasterTableView.Items.Count > 0 And rgEmpReviews.EditItems.Count = 0 And rgEmpReviews.SelectedIndexes.Count = 0 And Not rgEmpReviews.MasterTableView.IsItemInserted Then
                rgEmpReviews.SelectedIndexes.Add(0)
                rgEmpReviews.MasterTableView.Items(0).Selected = True
                rgEmpReviews.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgEmpReviews.MasterTableView.FindItemByKeyValue("EMP_REV_ID", Convert.ToInt32(EmpRevID)) IsNot Nothing Then
                rgEmpReviews.MasterTableView.FindItemByKeyValue("EMP_REV_ID", Convert.ToInt32(EmpRevID)).Selected = True
            End If
        End If

        If rgEmpReviews.AllowFilteringByColumn Then
            TryCast(rgEmpReviews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkRevShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEmpReviews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkRevShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEmpReviews.AllowFilteringByColumn Then
            TryCast(rgEmpReviews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkRevShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEmpReviews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkRevShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEmpReviews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkRevClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub rgEmpReviews_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEmpReviews.ItemCommand

        If e.CommandName = "InitInsert" Then
            EmpHRClearFilter(rgEmpReviews)
            rgEmpReviews.AllowFilteringByColumn = False
            rgEmpReviews.MasterTableView.ClearSelectedItems()
            rgEmpReviews.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgEmpReviews.AllowFilteringByColumn = True
            TryCast(rgEmpReviews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkRevShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEmpReviews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkRevShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgEmpReviews.DataSourceID = edsEmpReviews.ID
            rgEmpReviews.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEmpReviews.AllowFilteringByColumn = False
            EmpHRClearFilter(rgEmpReviews)
            TryCast(rgEmpReviews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkRevShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEmpReviews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkRevShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgEmpReviews.DataSourceID = edsEmpReviews.ID
            rgEmpReviews.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            EmpHRClearFilter(rgEmpReviews)
            rgEmpReviews.DataSourceID = edsEmpReviews.ID
            rgEmpReviews.Rebind()
            rgEmpReviews.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgEmpReviews.DataSourceID = edsEmpReviews.ID
            rgEmpReviews.Rebind()
        End If

        '' Selecting added or Edited Record

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                EmpRevID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EMP_REV_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            EmpRevID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgEmpReviews.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgEmpReviews.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgEmpReviews_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEmpReviews.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgEmpReviews.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

            If rgEmpReviews.EditIndexes.Count > 0 Or rgEmpReviews.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim InitInsertButton As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                InitInsertButton.OnClientClick = "return false"
                DirectCast(cmditem.FindControl("LnkRevShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("LnkRevClearFilter"), LinkButton).Visible = False

                If rgEmpReviews.EditIndexes.Count > 0 Then
                    If rgEmpReviews.EditIndexes(0) = e.Item.ItemIndex Then
                        'InitInsertButton.Text = "Edit Review Code: " + EmpRevCode
                        InitInsertButton.Text = String.Format("Edit Review Type : {0}", DataBinder.Eval(e.Item.DataItem, "CLIENT_REVIEW_INFO.REVIEW_TYPE").ToString)
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEmpReviews.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CLIENT_REVIEW_INFO.REVIEW_TYPE").FindControl("rcbEmpRevInfo"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEmpReviews.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CLIENT_REVIEW_INFO.REVIEW_TYPE").FindControl("rcbEmpRevInfo"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub edsProperties_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProperties.Inserted, edsProperties.Updated
        If e.Exception Is Nothing Then
            EmpCompPropID = DirectCast(e.Entity, PayrollEmpHR.EMP_COMPANY_PROPERTIES).EMP_COMP_PROP_ID
        End If
    End Sub

    Protected Sub edsProperties_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsProperties.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgProperties.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_conStr.GenerateWhereClause(rgProperties, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.emp_pay_info_id= " & If(rgEmpInfo.SelectedValue Is Nothing, "0", rgEmpInfo.SelectedValue)
    End Sub

    Protected Sub rgProperties_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgProperties.ItemCommand

        If e.CommandName = "InitInsert" Then
            EmpHRClearFilter(rgProperties)
            rgProperties.AllowFilteringByColumn = False
            rgProperties.MasterTableView.ClearSelectedItems()
            rgProperties.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgProperties.AllowFilteringByColumn = True
            TryCast(rgProperties.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPropShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgProperties.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPropShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgProperties.DataSourceID = edsProperties.ID
            rgProperties.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgProperties.AllowFilteringByColumn = False
            EmpHRClearFilter(rgProperties)
            TryCast(rgProperties.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPropShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgProperties.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPropShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgProperties.DataSourceID = edsProperties.ID
            rgProperties.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            EmpHRClearFilter(rgProperties)
            rgProperties.DataSourceID = edsProperties.ID
            rgProperties.Rebind()
            rgProperties.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgProperties.DataSourceID = edsProperties.ID
            rgProperties.Rebind()
        End If

        '' Selecting added or Edited Record

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                EmpCompPropID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EMP_COMP_PROP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            EmpCompPropID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgProperties.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgProperties.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgProperties_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgProperties.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgProperties.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

            If rgProperties.EditIndexes.Count > 0 Or rgProperties.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim InitInsertButton As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                InitInsertButton.OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkPropShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPropClearFilter"), LinkButton).Visible = False

                If rgProperties.EditIndexes.Count > 0 Then
                    If rgProperties.EditIndexes(0) = e.Item.ItemIndex Then
                        InitInsertButton.Text = String.Format("Edit Property : {0}", DataBinder.Eval(e.Item.DataItem, "ITEM_NAME").ToString)
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgProperties.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ITEM_NAME").FindControl("rtbItemName"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgProperties.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                'TryCast(item("ITEM_NAME").FindControl("rtbItemName"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub rgProperties_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgProperties.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgProperties_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgProperties.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgProperties_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgProperties.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgProperties_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgProperties.PreRender
        If EmpCompPropID = "" Then
            If rgProperties.MasterTableView.Items.Count > 0 And rgProperties.EditItems.Count = 0 And rgProperties.SelectedIndexes.Count = 0 And Not rgProperties.MasterTableView.IsItemInserted Then
                rgProperties.SelectedIndexes.Add(0)
                rgProperties.MasterTableView.Items(0).Selected = True
                rgProperties.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgProperties.MasterTableView.FindItemByKeyValue("EMP_COMP_PROP_ID", Convert.ToInt32(EmpCompPropID)) IsNot Nothing Then
                rgProperties.MasterTableView.FindItemByKeyValue("EMP_COMP_PROP_ID", Convert.ToInt32(EmpCompPropID)).Selected = True
            End If
        End If

        If rgProperties.AllowFilteringByColumn Then
            TryCast(rgProperties.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPropShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgProperties.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPropShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgProperties.AllowFilteringByColumn Then
            TryCast(rgProperties.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPropShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgProperties.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPropShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgProperties.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPropClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub edsEmpHREvents_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEmpHREvents.Inserted, edsEmpHREvents.Updated
        If e.Exception Is Nothing Then
            EmpHREvtID = DirectCast(e.Entity, PayrollEmpHR.EMP_HR_EVENTS).EMP_HR_EVT_ID
        End If
    End Sub

    Protected Sub edsEmpHREvents_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEmpHREvents.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgEmpevents.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_conStr.GenerateWhereClause(rgEmpevents, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.emp_pay_info_id= " & If(rgEmpInfo.SelectedValue Is Nothing, "0", rgEmpInfo.SelectedValue)
    End Sub

    Protected Sub rgEmpevents_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEmpevents.ItemCommand

        If e.CommandName = "InitInsert" Then
            EmpHRClearFilter(rgEmpevents)
            rgEmpevents.AllowFilteringByColumn = False
            rgEmpevents.MasterTableView.ClearSelectedItems()
            rgEmpevents.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgEmpevents.AllowFilteringByColumn = True
            TryCast(rgEmpevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEmpevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgEmpevents.DataSourceID = edsEmpHREvents.ID
            rgEmpevents.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEmpevents.AllowFilteringByColumn = False
            EmpHRClearFilter(rgEmpevents)
            TryCast(rgEmpevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEmpevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgEmpevents.DataSourceID = edsEmpHREvents.ID
            rgEmpevents.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            EmpHRClearFilter(rgEmpevents)
            rgEmpevents.DataSourceID = edsEmpHREvents.ID
            rgEmpevents.Rebind()
            rgEmpevents.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgEmpevents.DataSourceID = edsEmpHREvents.ID
            rgEmpevents.Rebind()
        End If

        '' Selecting added or Edited Record

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                EmpHREvtID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EMP_HR_EVT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            EmpHREvtID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgEmpevents.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgEmpevents.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgEmpevents_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEmpevents.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgEmpevents.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

            If rgEmpevents.EditIndexes.Count > 0 Or rgEmpevents.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim InitInsertButton As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                InitInsertButton.OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkEventShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkEventClearFilter"), LinkButton).Visible = False

                If rgEmpevents.EditIndexes.Count > 0 Then
                    If rgEmpevents.EditIndexes(0) = e.Item.ItemIndex Then
                        InitInsertButton.Text = String.Format("Edit Event : {0}", DataBinder.Eval(e.Item.DataItem, "CLIENT_HR_EVENT_TYPES.EVENT_TYPE").ToString)
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEmpevents.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("EVENT_TYPE").FindControl("rcbEventHRTypes"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEmpevents.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("EVENT_TYPE").FindControl("rcbEventHRTypes"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgEmpevents_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEmpevents.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEmpevents_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEmpevents.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEmpevents_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEmpevents.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEmpevents_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEmpevents.PreRender
        If EmpHREvtID = "" Then
            If rgEmpevents.MasterTableView.Items.Count > 0 And rgEmpevents.EditItems.Count = 0 And rgEmpevents.SelectedIndexes.Count = 0 And Not rgEmpevents.MasterTableView.IsItemInserted Then
                rgEmpevents.SelectedIndexes.Add(0)
                rgEmpevents.MasterTableView.Items(0).Selected = True
                rgEmpevents.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgEmpevents.MasterTableView.FindItemByKeyValue("EMP_HR_EVT_ID", Convert.ToInt32(EmpHREvtID)) IsNot Nothing Then
                rgEmpevents.MasterTableView.FindItemByKeyValue("EMP_HR_EVT_ID", Convert.ToInt32(EmpHREvtID)).Selected = True
            End If
        End If

        If rgEmpevents.AllowFilteringByColumn Then
            TryCast(rgEmpevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEmpevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEmpevents.AllowFilteringByColumn Then
            TryCast(rgEmpevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEmpevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEmpevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEventClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsTestResults_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTestResults.Inserted, edsTestResults.Updated
        If e.Exception Is Nothing Then
            EmpTstResID = DirectCast(e.Entity, PayrollEmpHR.EMP_TEST_RESULTS).EMP_TST_RES_ID
        End If
    End Sub

    Protected Sub edsTestResults_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTestResults.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgTests.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_conStr.GenerateWhereClause(rgTests, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.emp_pay_info_id= " & If(rgEmpInfo.SelectedValue Is Nothing, "0", rgEmpInfo.SelectedValue)
    End Sub

    Protected Sub rgTests_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTests.ItemCommand
        Dim cbAnnualReminderFlag As CheckBox = DirectCast(e.Item.FindControl("cbAnnualReminderFlag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsTestResults.InsertParameters("ANNUAL_REMINDER_FLAG").DefaultValue = IIf(cbAnnualReminderFlag.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsTestResults.UpdateParameters("ANNUAL_REMINDER_FLAG").DefaultValue = IIf(cbAnnualReminderFlag.Checked = True, "Y", "N")
        End If

        If e.CommandName = "InitInsert" Then
            EmpHRClearFilter(rgTests)
            rgTests.AllowFilteringByColumn = False
            rgTests.MasterTableView.ClearSelectedItems()
            rgTests.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgTests.AllowFilteringByColumn = True
            TryCast(rgTests.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTests.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgTests.DataSourceID = edsTestResults.ID
            rgTests.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTests.AllowFilteringByColumn = False
            EmpHRClearFilter(rgTests)
            TryCast(rgTests.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTests.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgTests.DataSourceID = edsTestResults.ID
            rgTests.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            EmpHRClearFilter(rgTests)
            rgTests.DataSourceID = edsTestResults.ID
            rgTests.Rebind()
            rgTests.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgTests.DataSourceID = edsTestResults.ID
            rgTests.Rebind()
        End If

        '' Selecting added or Edited Record

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                EmpTstResID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EMP_TST_RES_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            EmpTstResID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgTests.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgTests.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgTests_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTests.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgTests.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

            If rgTests.EditIndexes.Count > 0 Or rgTests.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim InitInsertButton As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                InitInsertButton.OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkTestClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTestShowFilter"), LinkButton).Visible = False
                If rgTests.EditIndexes.Count > 0 Then
                    If rgTests.EditIndexes(0) = e.Item.ItemIndex Then
                        InitInsertButton.Text = String.Format("Edit Test : {0}", DataBinder.Eval(e.Item.DataItem, "TEST_NAME").ToString)
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTests.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("TEST_NAME").FindControl("rtbTestName"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTests.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("TEST_NAME").FindControl("rtbTestName"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgTests_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTests.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTests_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTests.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTests_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTests.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTests_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTests.PreRender
        If EmpTstResID = "" Then
            If rgTests.MasterTableView.Items.Count > 0 And rgTests.EditItems.Count = 0 And rgTests.SelectedIndexes.Count = 0 And Not rgTests.MasterTableView.IsItemInserted Then
                rgTests.SelectedIndexes.Add(0)
                rgTests.MasterTableView.Items(0).Selected = True
                rgTests.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgTests.MasterTableView.FindItemByKeyValue("EMP_TST_RES_ID", Convert.ToInt32(EmpTstResID)) IsNot Nothing Then
                rgTests.MasterTableView.FindItemByKeyValue("EMP_TST_RES_ID", Convert.ToInt32(EmpTstResID)).Selected = True
            End If
        End If

        If rgTests.AllowFilteringByColumn Then
            TryCast(rgTests.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTests.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTests.AllowFilteringByColumn Then
            TryCast(rgTests.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTests.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTests.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    

    Protected Sub rtsEmpHRInfo_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsEmpHRInfo.TabClick
        If rtsEmpHRInfo.SelectedIndex = 0 Then
            rgEducations.DataSourceID = edsEducations.ID
            rgEducations.Rebind()
        ElseIf rtsEmpHRInfo.SelectedIndex = 1 Then
            rgSkills.DataSourceID = edsEmployeeSkills.ID
            rgSkills.Rebind()
        ElseIf rtsEmpHRInfo.SelectedIndex = 2 Then
            rgEmpTrainings.DataSourceID = edsEmpTrainings.ID
            rgEmpTrainings.Rebind()
        ElseIf rtsEmpHRInfo.SelectedIndex = 3 Then
            rgEmpReviews.DataSourceID = edsEmpReviews.ID
            rgEmpReviews.Rebind()
        ElseIf rtsEmpHRInfo.SelectedIndex = 4 Then
            rgProperties.DataSourceID = edsProperties.ID
            rgProperties.Rebind()
        ElseIf rtsEmpHRInfo.SelectedIndex = 5 Then
            rgEmpevents.DataSourceID = edsEmpHREvents.ID
            rgEmpevents.Rebind()
        ElseIf rtsEmpHRInfo.SelectedIndex = 6 Then
            rgTests.DataSourceID = edsTestResults.ID
            rgTests.Rebind()
        End If
    End Sub

    Protected Sub DisbleAttachmentButton()

        If rgEmployment.MasterTableView.GetSelectedItems.Length > 0 Then
            Dim l_count As String = ""
            Dim grp_ins_id As String = rgEmployment.MasterTableView.GetSelectedItems()(0).GetDataKeyValue("GRP_INS_ID")
            Dim Attchquery As String = " SELECT COUNT(*) FROM emp_payroll_info WHERE grp_ins_id =  " & grp_ins_id
            Try
                con.ConnectionString = l_conStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(Attchquery, con)
                l_count = cmd.ExecuteScalar
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page.Page).Alert(ex.InnerException.Message)
            Finally
                con.Close()
                cmd.Dispose()
            End Try

            If l_count.ToString > 0 Then
                rgEmpInfo.MasterTableView.Columns.FindByUniqueName("RepAttachmentColumn").Visible = True
            Else
                rgEmpInfo.MasterTableView.Columns.FindByUniqueName("RepAttachmentColumn").Visible = False
            End If
        End If


    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    
End Class
