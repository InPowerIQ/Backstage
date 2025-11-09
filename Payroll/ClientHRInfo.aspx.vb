'' Purpose : To  Payroll/BillingInfo

''      Who                   When                What  
''   ----------             -----------           -------
''  Palani                  05-06-2015           Initial
''  Palani                  27-08-2015           To hide the controls (copy Questionnaire) for view ClientHRInfo page
''  Palani                  14-09-2015           To remove the rgPayClientInfo and add the groups user control and add the radcombobox functionalities when searching a groups.
''  Ramsekar                05-10-2015           To Change the Model. To Add rtsPayClientInfo_TabClick in vb.
''  Palani                  02-Nov-2015          To change the filter condition in all conditions. 
''  Bala                    16-Nov-2015          Add  all columns sorting, to fix space between clear filter and hide filter and add maxlength in columns.
''                                               Restricted rowclick for add and edit. once copy questionaire then clear group,questionnaire selected text,removed unwanted code.
''  Palani R                06-Apr-2016          Revisit and implemented OrderBy = "it.JOB_TRN_CAT_CODE, it.DESCRIPTION" in edsJobCategory (Discussed with Sridevi and Kumar)
''  Palani R                11-Apr-2016          Minimal code and changes the code as per comments (11-Apr-2016)
''  Palani R                19-Apr-2016          Added new Review Type column values and fixed Testing Excel comments (18-Apr-16)
''  Palani R                22-Apr-2016          Caption change (Months Since Hire) in Review Tab.
''  Palani R                11-Jul-2016          Change the MaxLength - 1024 into rtbRevText and also changed the TextMode - Multiline Text box.
''  Palani R                26-Aug-2016          Added Probation value rcbRevType.
''  Ramsekar.K              02-Sep-2016          In Group Drop down (Exit Questions and Review Questions Tab), if second group is selected, first group Questionnaires are not cleared.
''                                               In Add Question Grid (Exit Questions and Review Questions Tab), Disp Num Alignment issue Fixed.
''  Swathy N                16-Jul-2019          Restricted in rcbAttTypes combobox, For avoiding duplicate attachment type code in rgVirtual grid.
''  Saranya A               25-Mar-2020          Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration
''  Vignesh AB              25-Jul-2022          For HRMS Project (Virtual Tab) changed hfClientGrpId to hfGrpId 
''  Vignesh AB              05-Oct-2022          For HRMS Project (Training, Review & Events tab) changed hfClientGrpId to hfGrpId 
''--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
Imports System.Data
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services

Partial Class Payroll_ClientHRInfo
    Inherits System.Web.UI.Page
    Dim l_constr As New ConnString
    Dim con As New OracleConnection
    Dim ManTraining As String = String.Empty
    Dim RevType As String = String.Empty
    Dim CliTrncatID As String = ""
    Dim MandTrnID As String = ""
    Dim RevTypeID As String = ""
    Dim CliVirFileID As String = ""
    Dim Virtual As String = String.Empty
    Dim ExitQuestionnaires As String = String.Empty
    Dim ExQuestID As String = ""
    Dim EQuest As String = String.Empty
    Dim ExQuesID As String = ""
    Dim EPot As String = String.Empty
    Dim ExPotID As String = ""
    Dim RevQuestionnaire As String = String.Empty
    Dim RevQuestID As String = ""
    Dim RevQuest As String = String.Empty
    Dim RevQuesID As String = ""
    Dim RevPot As String = String.Empty
    Dim RevPotID As String = ""
    Dim EmpEvents As String = String.Empty
    Dim EventTypeID As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsTraining.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollClientHRModel")
        edsMandatory.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollClientHRModel")
        edsReview.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollClientHRModel")
        edsVirtual.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollClientHRModel")
        edsExitQuestionnaires.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollClientHRModel")
        edsExitQuestions.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollClientHRModel")
        edsExitPotAns.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollClientHRModel")
        edsRevQuestionnaires.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollClientHRModel")
        edsRevQuestions.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollClientHRModel")
        edsRevPosAns.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollClientHRModel")
        edsEvents.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollClientHRModel")
        edsAttachments.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollClientHRModel")
        edsJobCategory.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollClientHRModel")
        con.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        hfTraining.Value = ""
        hfExQuestions.Value = ""
        hfRevQuestions.Value = ""
        Dim rcbExQuestPayrollGroups As RadComboBox = TryCast(ucCbPayrollGroups.FindControl("rcbPayrollGroups"), RadComboBox)
        rcbExQuestPayrollGroups.OnClientSelectedIndexChanged = "rcbExQuestPayrollGroups_OnClientSelectedIndexChanged"
        rcbExQuestPayrollGroups.OnClientDropDownClosed = "rcbExQuestPayrollGroups_OnClientDropDownClosed"
        Dim rcbRevPayrollGroups As RadComboBox = TryCast(ucCbPayrollGroups1.FindControl("rcbPayrollGroups"), RadComboBox)
        rcbRevPayrollGroups.OnClientSelectedIndexChanged = "rcbRevPayrollGroups_OnClientSelectedIndexChanged"
        rcbRevPayrollGroups.OnClientDropDownClosed = "rcbRevPayrollGroups_OnClientDropDownClosed"

        If Request("context") = "View" Then
            rgTraining.MasterTableView.GetColumn("DeleteColumn").Visible = False

            rgMandatory.MasterTableView.GetColumn("EditMantra").Visible = False
            rgMandatory.MasterTableView.GetColumn("DeleteColumn").Visible = False

            rgReview.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            rgReview.MasterTableView.GetColumn("DeleteColumn").Visible = False

            rgVirtual.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            rgVirtual.MasterTableView.GetColumn("DeleteColumn").Visible = False

            rgExitQuestionnaires.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            rgExitQuestionnaires.MasterTableView.GetColumn("Delete").Visible = False
            rgExitQuestions.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            rgExitQuestions.MasterTableView.GetColumn("Delete").Visible = False
            rgExitPotAns.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            rgExitPotAns.MasterTableView.GetColumn("Delete").Visible = False
            lblcbGroups.Visible = False
            ucCbPayrollGroups.Visible = False
            rtbcbGrpName.Visible = False
            lblcbExQues.Visible = False
            rcbExQuestionnaire.Visible = False
            rtbCopyExQuesText.Visible = False
            rbCopyExQues.Visible = False

            rgRevQuestionnaires.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            rgRevQuestionnaires.MasterTableView.GetColumn("Delete").Visible = False
            rgRevQuestions.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            rgRevQuestions.MasterTableView.GetColumn("Delete").Visible = False
            rgRevPosAns.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            rgRevPosAns.MasterTableView.GetColumn("Delete").Visible = False
            lblRevcbGroup.Visible = False
            ucCbPayrollGroups1.Visible = False
            rtbRevGrpName.Visible = False
            lblCopyRevQuestion.Visible = False
            rcbCopyRevQuest.Visible = False
            rtbRevQuestionnaire.Visible = False
            rbRevQuestCopy.Visible = False

            rgEvents.MasterTableView.GetColumn("EditCommandColumn").Visible = False
            rgEvents.MasterTableView.GetColumn("Delete").Visible = False
        End If

        Dim rcbPayrollLegal As RadComboBox = TryCast(ucCbPayrollLegal.FindControl("rcbPayrollGroups"), RadComboBox)
        rcbPayrollLegal.OnClientSelectedIndexChanged = "rcbPayrollLegal_OnClientSelectedIndexChanged"
        AddHandler rcbPayrollLegal.SelectedIndexChanged, AddressOf rcbPayrollLegal_SelectedIndexChanged
        rcbPayrollLegal.AutoPostBack = True


        If Not Page.IsPostBack Then
            rtsPayClientInfo_TabClick(rtsPayClientInfo, New Telerik.Web.UI.RadTabStripEventArgs(rtsPayClientInfo.SelectedTab))
        End If

    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub rcbPayrollLegal_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        Dim rcbPayrollLegal As RadComboBox = TryCast(sender, RadComboBox)
        If TryCast(sender, RadComboBox).SelectedValue <> "" Or TryCast(sender, RadComboBox).Text <> "" Then
            rtbGrpNum.Text = hfGrpLegal.Value
            rgTraining.DataSourceID = "edsTraining"
            rgTraining.Rebind()
            rgVirtual.Rebind()
            rgReview.Rebind()
            rgExitQuestionnaires.Rebind()
            rgRevQuestionnaires.Rebind()
            rgEvents.Rebind()
            rcbPayrollLegal.Focus()
        End If
    End Sub

    Protected Sub rgTraining_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTraining.ItemCommand

        If e.CommandName = "RowClick" Then
            rgMandatory.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgTraining.AllowFilteringByColumn = True
            TryCast(rgTraining.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkJobShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTraining.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkJobShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgTraining.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTraining.AllowFilteringByColumn = False
            HCClearFilter(rgTraining)
            TryCast(rgTraining.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkJobShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTraining.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkJobShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgTraining.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgTraining)
            rgTraining.Rebind()
            rgTraining.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgTraining.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            hfTraining.Value = "Training"
            rgTraining.AllowFilteringByColumn = False
            HCClearFilter(rgTraining)
            rgTraining.MasterTableView.ClearSelectedItems()
            rgMandatory.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgTraining.ClientSettings.Selecting.AllowRowSelect = False
            rgTraining.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgTraining.ClientSettings.EnablePostBackOnRowClick = True
            rgTraining.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                CliTrncatID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_TRN_CAT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            CliTrncatID = ""
        End If

    End Sub

    Protected Sub HCClearFilter(ByVal filtergrid As RadGrid)
        For Each JobCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf JobCol Is GridTemplateColumn Then
                Dim JobClumn As GridTemplateColumn = TryCast(JobCol, GridTemplateColumn)
                JobClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgTraining_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTraining.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgTraining.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("DeleteColumn").Controls(0), ImageButton)

            If e.Item.OwnerTableView.IsItemInserted = True Then
                imgEdit.Visible = True
            Else
                imgEdit.Visible = False
            End If

            If rgTraining.EditIndexes.Count > 0 Or rgTraining.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim InitInsertButton As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)

                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                Dim LnkJobShowFilter As LinkButton = DirectCast(cmditem.FindControl("LnkJobShowFilter"), LinkButton)
                LnkJobShowFilter.Visible = False
                Dim LnkJobClearFilter As LinkButton = DirectCast(cmditem.FindControl("LnkJobClearFilter"), LinkButton)
                LnkJobClearFilter.Visible = False
                InitInsertButton.OnClientClick = "return false"
                InitInsertButton.Style.Add("Cursor", "default")
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If


            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTraining.MasterTableView.IsItemInserted Then     '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("JOB_TRAINING_CATEGORIES.JOB_TRN_CAT_CODE").FindControl("rcbJobCat"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgTraining_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTraining.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTraining_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTraining.ItemInserted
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

    Protected Sub rgTraining_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTraining.PreRender
        If CliTrncatID = "" Then
            If rgTraining.MasterTableView.Items.Count > 0 And rgTraining.SelectedIndexes.Count = 0 And Not rgTraining.MasterTableView.IsItemInserted Then
                rgTraining.SelectedIndexes.Add(0)
                rgTraining.MasterTableView.Items(0).Selected = True
                rgTraining.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgTraining.MasterTableView.FindItemByKeyValue("CLI_TRN_CAT_ID", Convert.ToInt32(CliTrncatID)) IsNot Nothing Then
                rgTraining.MasterTableView.FindItemByKeyValue("CLI_TRN_CAT_ID", Convert.ToInt32(CliTrncatID)).Selected = True
            End If
        End If


        If rgTraining.MasterTableView.Items.Count = 0 Then
            rgMandatory.Rebind()
        End If

        If rgTraining.AllowFilteringByColumn Then
            TryCast(rgTraining.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkJobShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTraining.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkJobShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTraining.AllowFilteringByColumn Then
            TryCast(rgTraining.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkJobShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTraining.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkJobShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTraining.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("LnkJobClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then   ''Added on Bala 18-Nov-2015
            BindViewPage(rgTraining, "Training")
        End If

    End Sub

    Protected Sub edsTraining_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTraining.Inserted
        If e.Exception Is Nothing Then
            CliTrncatID = DirectCast(e.Entity, PayrollClientHR.CLIENT_TRAINING_CATEGORIES).CLI_TRN_CAT_ID
        End If
    End Sub

    Protected Sub edsTraining_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTraining.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgTraining.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_constr.GenerateWhereClause(rgTraining, e.DataSource.Where).ToUpper
            End If
        End If

        e.DataSource.Where += "it.GRP_ID = " & IIf(hfGrpId.Value = "", "0", hfGrpId.Value)

    End Sub

    Protected Sub edsMandatory_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsMandatory.Inserted
        If e.Exception Is Nothing Then
            MandTrnID = DirectCast(e.Entity, PayrollClientHR.MANDATORY_TRAININGS).MAND_TRN_ID
        End If
    End Sub

    Protected Sub edsMandatory_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsMandatory.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgMandatory.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_constr.GenerateWhereClause(rgMandatory, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLI_TRN_CAT_ID = " & If(rgTraining.SelectedValue Is Nothing, "0", rgTraining.SelectedValue)
    End Sub

    Protected Sub rgMandatory_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgMandatory.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgMandatory_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgMandatory.ItemInserted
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

    Protected Sub rgMandatory_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgMandatory.ItemUpdated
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

    Protected Sub rgMandatory_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgMandatory.PreRender
        If MandTrnID = "" Then
            If rgMandatory.MasterTableView.Items.Count > 0 And rgMandatory.EditItems.Count = 0 And rgMandatory.SelectedIndexes.Count = 0 And Not rgMandatory.MasterTableView.IsItemInserted Then
                rgMandatory.SelectedIndexes.Add(0)
                rgMandatory.MasterTableView.Items(0).Selected = True
                rgMandatory.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgMandatory.MasterTableView.FindItemByKeyValue("MAND_TRN_ID", Convert.ToInt32(MandTrnID)) IsNot Nothing Then
                rgMandatory.MasterTableView.FindItemByKeyValue("MAND_TRN_ID", Convert.ToInt32(MandTrnID)).Selected = True
            End If
        End If

        If rgMandatory.EditIndexes.Count <> 0 Then
            rgMandatory.SelectedIndexes.Add(rgMandatory.EditItems.Item(0).ItemIndex)
            rgMandatory.MasterTableView.Items(rgMandatory.EditItems.Item(0).ItemIndex).Selected = True
            rgMandatory.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgMandatory.AllowFilteringByColumn Then
            TryCast(rgMandatory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMandatory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgMandatory.AllowFilteringByColumn Then
            TryCast(rgMandatory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgMandatory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMandatory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then   ''Added on Bala 18-Nov-2015
            BindViewPage(rgMandatory, "Mandatory Trainings")
        End If
    End Sub

    Protected Sub rgMandatory_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMandatory.ItemCommand
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        If e.CommandName = "Edit" Then
            If TypeOf e.Item Is GridDataItem Then
                Dim lblManTraining As Label = TryCast(dataitem.FindControl("lblTraFreq"), Label)
                ManTraining = lblManTraining.Text
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgMandatory.AllowFilteringByColumn = True
            TryCast(rgMandatory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMandatory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgMandatory.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgMandatory.AllowFilteringByColumn = False
            HCClearFilter(rgMandatory)
            TryCast(rgMandatory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMandatory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgMandatory.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgMandatory)
            rgMandatory.Rebind()
            rgMandatory.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgMandatory.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgMandatory.AllowFilteringByColumn = False
            HCClearFilter(rgMandatory)
            rgMandatory.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfTraining.Value = "Mandatory"
            rgMandatory.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgMandatory.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                MandTrnID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("MAND_TRN_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            MandTrnID = ""
        End If

    End Sub

    Protected Sub rgMandatory_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgMandatory.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgMandatory.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditMantra").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("DeleteColumn").Controls(0), ImageButton)

            If rgMandatory.EditIndexes.Count > 0 Or rgMandatory.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkManTrainsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                lnkManTrainsBtn.OnClientClick = "return false"
                lnkManTrainsBtn.Style.Add("Cursor", "default")
                Dim lnkManShowFilter As LinkButton = DirectCast(cmditem.FindControl("lnkManShowFilter"), LinkButton)
                lnkManShowFilter.Visible = False
                Dim lnkManClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkManClearFilter"), LinkButton)
                lnkManClearFilter.Visible = False

                If rgMandatory.EditIndexes.Count > 0 Then
                    If rgMandatory.EditIndexes(0) = e.Item.ItemIndex Then
                        lnkManTrainsBtn.Text = "Edit Mandatory Training: " + ManTraining
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgMandatory.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("TraFreq").FindControl("rcbManTraFreq"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgMandatory.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("TraFreq").FindControl("rcbManTraFreq"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub edsReview_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReview.Inserted, edsReview.Updated
        If e.Exception Is Nothing Then
            RevTypeID = DirectCast(e.Entity, PayrollClientHR.CLIENT_REVIEW_INFO).CLI_REV_ID
        End If
    End Sub

    Protected Sub edsReview_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsReview.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgReview.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_constr.GenerateWhereClause(rgReview, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.GRP_ID = " & IIf(hfGrpId.Value = "", "0", hfGrpId.Value)
    End Sub

    Protected Sub rgReview_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgReview.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgReview_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgReview.ItemInserted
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

    Protected Sub rgReview_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgReview.ItemUpdated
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

    Protected Sub rgReview_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReview.PreRender
        If RevTypeID = "" Then
            If rgReview.MasterTableView.Items.Count > 0 And rgReview.EditItems.Count = 0 And rgReview.SelectedIndexes.Count = 0 And Not rgReview.MasterTableView.IsItemInserted Then
                rgReview.SelectedIndexes.Add(0)
                rgReview.MasterTableView.Items(0).Selected = True
                rgReview.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgReview.MasterTableView.FindItemByKeyValue("CLI_REV_ID", Convert.ToInt32(RevTypeID)) IsNot Nothing Then
                rgReview.MasterTableView.FindItemByKeyValue("CLI_REV_ID", Convert.ToInt32(RevTypeID)).Selected = True
            End If
        End If

        If rgReview.EditIndexes.Count <> 0 Then
            rgReview.SelectedIndexes.Add(rgReview.EditItems.Item(0).ItemIndex)
            rgReview.MasterTableView.Items(rgReview.EditItems.Item(0).ItemIndex).Selected = True
            rgReview.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgReview.AllowFilteringByColumn Then
            TryCast(rgReview.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReview.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgReview.AllowFilteringByColumn Then
            TryCast(rgReview.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgReview.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReview.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then   ''Added on Bala 18-Nov-2015
            BindViewPage(rgReview, "Review")
        End If
    End Sub

    Protected Sub rgReview_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReview.ItemCommand
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        If e.CommandName = "Edit" Then
            If TypeOf e.Item Is GridDataItem Then
                Dim lblReview As Label = TryCast(dataitem.FindControl("lblRevType"), Label)
                RevType = lblReview.Text
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgReview.AllowFilteringByColumn = True
            TryCast(rgReview.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReview.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgReview.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgReview.AllowFilteringByColumn = False
            HCClearFilter(rgReview)
            TryCast(rgReview.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReview.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgReview.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgReview)
            rgReview.Rebind()
            rgReview.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgReview.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgReview.AllowFilteringByColumn = False
            HCClearFilter(rgReview)
            rgReview.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgReview.ClientSettings.Selecting.AllowRowSelect = False
            rgReview.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgReview.ClientSettings.Selecting.AllowRowSelect = True
        End If

        '' Selecting added or Edited Record

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                RevTypeID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_REV_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            RevTypeID = ""
        End If

    End Sub

    Protected Sub rgReview_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgReview.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgReview.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("DeleteColumn").Controls(0), ImageButton)

            If rgReview.EditIndexes.Count > 0 Or rgReview.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkRevinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                lnkRevinsBtn.OnClientClick = "return false"
                lnkRevinsBtn.Style.Add("Cursor", "default")
                Dim lnkRevShowFilter As LinkButton = DirectCast(cmditem.FindControl("lnkRevShowFilter"), LinkButton)
                lnkRevShowFilter.Visible = False
                Dim lnkRevClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkRevClearFilter"), LinkButton)
                lnkRevClearFilter.Visible = False

                If rgReview.EditIndexes.Count > 0 Then
                    If rgReview.EditIndexes(0) = e.Item.ItemIndex Then
                        lnkRevinsBtn.Text = "Edit Review: " + RevType
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgReview.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("REVIEW_TYPE").FindControl("rcbRevType"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgReview.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("REVIEW_TYPE").FindControl("rcbRevType"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub edsVirtual_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsVirtual.Inserted, edsVirtual.Updated
        If e.Exception Is Nothing Then
            CliVirFileID = DirectCast(e.Entity, PayrollClientHR.CLIENT_VIRTUAL_FILE_SETUP).CLI_VIR_FILE_ID
        End If
    End Sub

    Protected Sub edsVirtual_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsVirtual.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgVirtual.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_constr.GenerateWhereClause(rgVirtual, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.GRP_ID = " & IIf(hfGrpId.Value = "", "0", hfGrpId.Value)
    End Sub

    Protected Sub rgVirtual_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgVirtual.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgVirtual_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgVirtual.ItemInserted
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

    Protected Sub rgVirtual_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgVirtual.PreRender
        If CliVirFileID = "" Then
            If rgVirtual.MasterTableView.Items.Count > 0 And rgVirtual.SelectedIndexes.Count = 0 And Not rgVirtual.MasterTableView.IsItemInserted Then
                rgVirtual.SelectedIndexes.Add(0)
                rgVirtual.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgVirtual.MasterTableView.FindItemByKeyValue("CLI_VIR_FILE_ID", Convert.ToInt32(CliVirFileID)) IsNot Nothing Then
                rgVirtual.MasterTableView.FindItemByKeyValue("CLI_VIR_FILE_ID", Convert.ToInt32(CliVirFileID)).Selected = True
            End If
        End If

        If rgVirtual.AllowFilteringByColumn Then
            TryCast(rgVirtual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgVirtual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgVirtual.AllowFilteringByColumn Then
            TryCast(rgVirtual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgVirtual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgVirtual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then   ''Added on Bala 18-Nov-2015
            BindViewPage(rgVirtual, "Virtual File")
        End If
    End Sub

    Protected Sub rgVirtual_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgVirtual.ItemCommand

        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        If e.CommandName = "Edit" Then
            If TypeOf e.Item Is GridDataItem Then
                Dim lblVirtual As Label = TryCast(dataitem.FindControl("lblDocType"), Label)
                Virtual = lblVirtual.Text
            End If
        End If

        Dim cbEmployer As CheckBox = DirectCast(e.Item.FindControl("cbEmployer"), CheckBox)
        Dim cbEmployee As CheckBox = DirectCast(e.Item.FindControl("cbEmployee"), CheckBox)
        Dim cbConfidential As CheckBox = DirectCast(e.Item.FindControl("cbConfidential"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsVirtual.InsertParameters("EMPLOYER_VIEW_FLAG").DefaultValue = IIf(cbEmployer.Checked = True, "Y", "N")
            edsVirtual.InsertParameters("EMPLOYEE_VIEW_FLAG").DefaultValue = IIf(cbEmployee.Checked = True, "Y", "N")
            edsVirtual.InsertParameters("CONFIDENTIAL_FLAG").DefaultValue = IIf(cbConfidential.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsVirtual.UpdateParameters("EMPLOYER_VIEW_FLAG").DefaultValue = IIf(cbEmployer.Checked = True, "Y", "N")
            edsVirtual.UpdateParameters("EMPLOYEE_VIEW_FLAG").DefaultValue = IIf(cbEmployee.Checked = True, "Y", "N")
            edsVirtual.UpdateParameters("CONFIDENTIAL_FLAG").DefaultValue = IIf(cbConfidential.Checked = True, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgVirtual.AllowFilteringByColumn = True
            TryCast(rgVirtual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgVirtual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgVirtual.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgVirtual.AllowFilteringByColumn = False
            HCClearFilter(rgVirtual)
            TryCast(rgVirtual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgVirtual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkVirShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgVirtual.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgVirtual)
            rgVirtual.Rebind()
            rgVirtual.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgVirtual.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgVirtual.AllowFilteringByColumn = False
            HCClearFilter(rgVirtual)
            rgVirtual.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgVirtual.ClientSettings.Selecting.AllowRowSelect = False
            rgVirtual.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgVirtual.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                CliVirFileID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_VIR_FILE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            CliVirFileID = ""
        End If

    End Sub

    Protected Sub rgVirtual_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgVirtual.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgVirtual.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("DeleteColumn").Controls(0), ImageButton)

            If rgVirtual.EditIndexes.Count > 0 Or rgVirtual.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkvirtualinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                lnkvirtualinsBtn.OnClientClick = "return false"
                lnkvirtualinsBtn.Style.Add("Cursor", "default")
                Dim lnkVirShowFilter As LinkButton = DirectCast(cmditem.FindControl("lnkVirShowFilter"), LinkButton)
                lnkVirShowFilter.Visible = False
                Dim lnkVirClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkVirClearFilter"), LinkButton)
                lnkVirClearFilter.Visible = False

                If rgVirtual.EditIndexes.Count > 0 Then
                    If rgVirtual.EditIndexes(0) = e.Item.ItemIndex Then
                        lnkvirtualinsBtn.Text = "Edit Virtual File: " + Virtual
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgVirtual.MasterTableView.IsItemInserted Then  '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ATTACHMENT_TYPES.ATT_TYP_CODE").FindControl("rcbAttTypes"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgVirtual.MasterTableView.IsItemInserted Then  '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("EMPLOYER_VIEW_FLAG").FindControl("cbEmployer"), CheckBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub edsExitQuestionnaires_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsExitQuestionnaires.Inserted, edsExitQuestionnaires.Updated
        If e.Exception Is Nothing Then
            ExQuestID = DirectCast(e.Entity, PayrollClientHR.EXIT_QUESTIONNAIRES).EXT_QUES_ID
        End If
    End Sub

    Protected Sub edsExitQuestionnaires_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsExitQuestionnaires.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgExitQuestionnaires.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_constr.GenerateWhereClause(rgExitQuestionnaires, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID = " & If(hfClientGrpId.Value = "", "0", hfClientGrpId.Value)
    End Sub

    Protected Sub rgExitQuestionnaires_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgExitQuestionnaires.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgExitQuestionnaires_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgExitQuestionnaires.ItemInserted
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

    Protected Sub rgExitQuestionnaires_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgExitQuestionnaires.ItemUpdated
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

    Protected Sub rgExitQuestionnaires_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgExitQuestionnaires.PreRender
        If ExQuestID = "" Then
            If rgExitQuestionnaires.MasterTableView.Items.Count > 0 And rgExitQuestionnaires.SelectedIndexes.Count = 0 And rgExitQuestionnaires.EditIndexes.Count = 0 And Not rgExitQuestionnaires.MasterTableView.IsItemInserted Then
                rgExitQuestionnaires.SelectedIndexes.Add(0)
                rgExitQuestionnaires.MasterTableView.Items(0).Selected = True
                rgExitQuestionnaires.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgExitQuestionnaires.MasterTableView.FindItemByKeyValue("EXT_QUES_ID", Convert.ToInt32(ExQuestID)) IsNot Nothing Then
                rgExitQuestionnaires.MasterTableView.FindItemByKeyValue("EXT_QUES_ID", Convert.ToInt32(ExQuestID)).Selected = True
            End If
        End If

        If rgExitQuestionnaires.EditItems.Count <> 0 Then
            rgExitQuestionnaires.SelectedIndexes.Add(rgExitQuestionnaires.EditItems.Item(0).ItemIndex)
            rgExitQuestionnaires.MasterTableView.Items(rgExitQuestionnaires.EditItems.Item(0).ItemIndex).Selected = True
            rgExitQuestionnaires.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgExitQuestionnaires.MasterTableView.Items.Count = 0 Then
            rgExitQuestions.Rebind()
        End If

        If rgExitQuestionnaires.AllowFilteringByColumn Then
            TryCast(rgExitQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestioShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgExitQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestioShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgExitQuestionnaires.AllowFilteringByColumn Then
            TryCast(rgExitQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestioShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgExitQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestioShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgExitQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestioClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then   ''Added on Bala 18-Nov-2015
            BindViewPage(rgExitQuestionnaires, "Exit Questions")
        End If
    End Sub

    Protected Sub rgExitQuestionnaires_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgExitQuestionnaires.ItemCommand
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        If e.CommandName = "RowClick" Then
            ExQuesID = ""
            rgExitQuestions.Rebind()
        ElseIf e.CommandName = "Edit" Then
            If TypeOf e.Item Is GridDataItem Then
                Dim lblEQuestionnaires As Label = TryCast(dataitem.FindControl("lblQuesCode"), Label)
                ExitQuestionnaires = lblEQuestionnaires.Text
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgExitQuestionnaires.AllowFilteringByColumn = True
            TryCast(rgExitQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestioShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgExitQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestioShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgExitQuestionnaires.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgExitQuestionnaires.AllowFilteringByColumn = False
            HCClearFilter(rgExitQuestionnaires)
            TryCast(rgExitQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestioShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgExitQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestioShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgExitQuestionnaires.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgExitQuestionnaires)
            rgExitQuestionnaires.Rebind()
            rgExitQuestionnaires.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgExitQuestionnaires.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ExQuestID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EXT_QUES_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ExQuestID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfExQuestions.Value = "YES"
        End If

        If e.CommandName = "InitInsert" Then
            rgExitQuestionnaires.AllowFilteringByColumn = False
            HCClearFilter(rgExitQuestionnaires)
            rgExitQuestionnaires.MasterTableView.ClearSelectedItems()
            rgExitQuestions.Rebind()
            rgExitPotAns.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgExitQuestionnaires.ClientSettings.Selecting.AllowRowSelect = False
            rgExitQuestionnaires.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgExitQuestionnaires.ClientSettings.EnablePostBackOnRowClick = True
            rgExitQuestionnaires.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgExitQuestionnaires_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgExitQuestionnaires.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgExitQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

            If rgExitQuestionnaires.EditIndexes.Count > 0 Or rgExitQuestionnaires.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkEQuestiolinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                lnkEQuestiolinsBtn.OnClientClick = "return false"
                lnkEQuestiolinsBtn.Style.Add("Cursor", "default")
                Dim lnkEQuestioShowFilter As LinkButton = DirectCast(cmditem.FindControl("lnkEQuestioShowFilter"), LinkButton)
                lnkEQuestioShowFilter.Visible = False
                Dim lnkEQuestioClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkEQuestioClearFilter"), LinkButton)
                lnkEQuestioClearFilter.Visible = False

                If rgExitQuestionnaires.EditIndexes.Count > 0 Then
                    If rgExitQuestionnaires.EditIndexes(0) = e.Item.ItemIndex Then
                        lnkEQuestiolinsBtn.Text = "Edit Exit Question: " + ExitQuestionnaires
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgExitQuestionnaires.MasterTableView.IsItemInserted Then  '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("QUEST_CODE").FindControl("rtbQuesCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgExitQuestionnaires.MasterTableView.IsItemInserted Then  '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("QUEST_CODE").FindControl("rtbQuesCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub edsExitQuestions_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsExitQuestions.Inserted, edsExitQuestions.Updated
        If e.Exception Is Nothing Then
            ExQuesID = DirectCast(e.Entity, PayrollClientHR.EXIT_QUESTIONS).EXT_QUS_ID
        End If
    End Sub

    Protected Sub edsExitQuestions_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsExitQuestions.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgExitQuestions.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_constr.GenerateWhereClause(rgExitQuestions, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.EXT_QUES_ID = " & If(rgExitQuestionnaires.SelectedValue Is Nothing, "0", rgExitQuestionnaires.SelectedValue)
    End Sub

    Protected Sub rgExitQuestions_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgExitQuestions.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgExitQuestions_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgExitQuestions.ItemInserted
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

    Protected Sub rgExitQuestions_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgExitQuestions.ItemUpdated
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

    Protected Sub rgExitQuestions_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgExitQuestions.PreRender

        If ExQuesID = "" Then
            If rgExitQuestions.MasterTableView.Items.Count > 0 And rgExitQuestions.SelectedIndexes.Count = 0 And rgExitQuestions.EditIndexes.Count = 0 And Not rgExitQuestions.MasterTableView.IsItemInserted Then
                rgExitQuestions.SelectedIndexes.Add(0)
                rgExitQuestions.MasterTableView.Items(0).Selected = True
                rgExitQuestions.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgExitQuestions.MasterTableView.FindItemByKeyValue("EXT_QUS_ID", Convert.ToInt32(ExQuesID)) IsNot Nothing Then
                rgExitQuestions.MasterTableView.FindItemByKeyValue("EXT_QUS_ID", Convert.ToInt32(ExQuesID)).Selected = True
            End If
        End If

        If rgExitQuestions.EditItems.Count <> 0 Then
            rgExitQuestions.SelectedIndexes.Add(rgExitQuestions.EditItems.Item(0).ItemIndex)
            rgExitQuestions.MasterTableView.Items(rgExitQuestions.EditItems.Item(0).ItemIndex).Selected = True
            rgExitQuestions.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgExitQuestions.MasterTableView.Items.Count = 0 Or rgExitQuestions.MasterTableView.IsItemInserted Then
            rgExitPotAns.Rebind()
        End If

        If rgExitQuestions.AllowFilteringByColumn Then
            TryCast(rgExitQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgExitQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgExitQuestions.AllowFilteringByColumn Then
            TryCast(rgExitQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgExitQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgExitQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then   ''Added on Bala 18-Nov-2015
            BindViewPage(rgExitQuestions, "Questions")
        End If

    End Sub

    Protected Sub rgExitQuestions_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgExitQuestions.ItemCommand

        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim cbGatherAnsFlag As CheckBox = DirectCast(e.Item.FindControl("cbGatherAnsFlag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsExitQuestions.InsertParameters("GATHER_DETAIL_ANS_FLAG").DefaultValue = IIf(cbGatherAnsFlag.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsExitQuestions.UpdateParameters("GATHER_DETAIL_ANS_FLAG").DefaultValue = IIf(cbGatherAnsFlag.Checked = True, "Y", "N")
        ElseIf e.CommandName = "RowClick" Then
            ExPotID = ""
            rgExitPotAns.Rebind()
        ElseIf e.CommandName = "Edit" Then
            If TypeOf e.Item Is GridDataItem Then
                Dim lblEQuest As Label = TryCast(dataitem.FindControl("lblExtQusCode"), Label)
                EQuest = lblEQuest.Text
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgExitQuestions.AllowFilteringByColumn = True
            TryCast(rgExitQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgExitQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgExitQuestions.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgExitQuestions.AllowFilteringByColumn = False
            HCClearFilter(rgExitQuestions)
            TryCast(rgExitQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgExitQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEQuestShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgExitQuestions.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgExitQuestions)
            rgExitQuestions.Rebind()
            rgExitQuestions.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgExitQuestions.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgExitQuestions.AllowFilteringByColumn = False
            HCClearFilter(rgExitQuestions)
            rgExitQuestions.MasterTableView.ClearSelectedItems()
            rgExitPotAns.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgExitQuestions.ClientSettings.Selecting.AllowRowSelect = False
            rgExitQuestions.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgExitQuestions.ClientSettings.EnablePostBackOnRowClick = True
            rgExitQuestions.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ExQuesID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EXT_QUS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ExQuesID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfExQuestions.Value = "YES"
        End If

    End Sub

    Protected Sub rgExitQuestions_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgExitQuestions.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgExitQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

            If rgExitQuestions.EditIndexes.Count > 0 Or rgExitQuestions.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkEQuestinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                lnkEQuestinsBtn.OnClientClick = "return false"
                lnkEQuestinsBtn.Style.Add("Cursor", "default")
                Dim lnkEQuestShowFilter As LinkButton = DirectCast(cmditem.FindControl("lnkEQuestShowFilter"), LinkButton)
                lnkEQuestShowFilter.Visible = False
                Dim lnkEQuestClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkEQuestClearFilter"), LinkButton)
                lnkEQuestClearFilter.Visible = False

                If rgExitQuestions.EditIndexes.Count > 0 Then
                    If rgExitQuestions.EditIndexes(0) = e.Item.ItemIndex Then
                        lnkEQuestinsBtn.Text = "Edit Question: " + EQuest
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgExitQuestions.MasterTableView.IsItemInserted Then  '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("DISPLAY_SEQ").FindControl("rntDispSeq"), RadNumericTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgExitQuestions.MasterTableView.IsItemInserted Then  '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("DISPLAY_SEQ").FindControl("rntDispSeq"), RadNumericTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub edsExitPotAns_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsExitPotAns.Inserted, edsExitPotAns.Updated
        If e.Exception Is Nothing Then
            ExPotID = DirectCast(e.Entity, PayrollClientHR.EXIT_POTENTIAL_ANSWERS).EXT_ANS_ID
        End If
    End Sub

    Protected Sub edsExitPotAns_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsExitPotAns.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgExitPotAns.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_constr.GenerateWhereClause(rgExitPotAns, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.EXT_QUS_ID = " & If(rgExitQuestions.SelectedValue Is Nothing, "0", rgExitQuestions.SelectedValue)
    End Sub

    Protected Sub rgExitPotAns_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgExitPotAns.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgExitPotAns_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgExitPotAns.ItemInserted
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

    Protected Sub rgExitPotAns_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgExitPotAns.ItemUpdated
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

    Protected Sub rgExitPotAns_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgExitPotAns.PreRender
        If ExPotID = "" Then
            If rgExitPotAns.MasterTableView.Items.Count > 0 And rgExitPotAns.EditItems.Count = 0 And rgExitPotAns.SelectedIndexes.Count = 0 And Not rgExitPotAns.MasterTableView.IsItemInserted Then
                rgExitPotAns.SelectedIndexes.Add(0)
                rgExitPotAns.MasterTableView.Items(0).Selected = True
                rgExitPotAns.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgExitPotAns.MasterTableView.FindItemByKeyValue("EXT_ANS_ID", Convert.ToInt32(ExPotID)) IsNot Nothing Then
                rgExitPotAns.MasterTableView.FindItemByKeyValue("EXT_ANS_ID", Convert.ToInt32(ExPotID)).Selected = True
            End If
        End If

        If rgExitPotAns.EditIndexes.Count <> 0 Then
            rgExitPotAns.SelectedIndexes.Add(rgExitPotAns.EditItems.Item(0).ItemIndex)
            rgExitPotAns.MasterTableView.Items(rgExitPotAns.EditItems.Item(0).ItemIndex).Selected = True
            rgExitPotAns.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If


        If rgExitPotAns.AllowFilteringByColumn Then
            TryCast(rgExitPotAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEPosShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgExitPotAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEPosShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgExitPotAns.AllowFilteringByColumn Then
            TryCast(rgExitPotAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEPosShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgExitPotAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEPosShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgExitPotAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEPosClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then   ''Added on Bala 18-Nov-2015
            BindViewPage(rgExitPotAns, "Possible Answers")
        End If
    End Sub

    Protected Sub rgExitPotAns_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgExitPotAns.ItemCommand
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        If e.CommandName = "Edit" Then
            If TypeOf e.Item Is GridDataItem Then
                Dim lblEPot As Label = TryCast(dataitem.FindControl("lblExtPotAnsCode"), Label)
                EPot = lblEPot.Text
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgExitPotAns.AllowFilteringByColumn = True
            TryCast(rgExitPotAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEPosShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgExitPotAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEPosShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgExitPotAns.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgExitPotAns.AllowFilteringByColumn = False
            HCClearFilter(rgExitPotAns)
            TryCast(rgExitPotAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEPosShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgExitPotAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEPosShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgExitPotAns.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgExitPotAns)
            rgExitPotAns.Rebind()
            rgExitPotAns.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgExitPotAns.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgExitPotAns.AllowFilteringByColumn = False
            HCClearFilter(rgExitPotAns)
            rgExitPotAns.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgExitPotAns.ClientSettings.Selecting.AllowRowSelect = False
            rgExitPotAns.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgExitPotAns.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ExPotID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EXT_ANS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ExPotID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfExQuestions.Value = "YES"
        End If

    End Sub

    Protected Sub rgExitPotAns_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgExitPotAns.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgExitPotAns.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

            If rgExitPotAns.EditIndexes.Count > 0 Or rgExitPotAns.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkEPotinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                lnkEPotinsBtn.OnClientClick = "return false"
                lnkEPotinsBtn.Style.Add("Cursor", "default")
                Dim lnkEPosShowFilter As LinkButton = DirectCast(cmditem.FindControl("lnkEPosShowFilter"), LinkButton)
                lnkEPosShowFilter.Visible = False
                Dim lnkEPosClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkEPosClearFilter"), LinkButton)
                lnkEPosClearFilter.Visible = False

                If rgExitPotAns.EditIndexes.Count > 0 Then
                    If rgExitPotAns.EditIndexes(0) = e.Item.ItemIndex Then
                        lnkEPotinsBtn.Text = "Edit Possible Answer: " + EPot
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgExitPotAns.MasterTableView.IsItemInserted Then  '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("DISPLAY_SEQ").FindControl("rntExtPotSeq"), RadNumericTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgExitPotAns.MasterTableView.IsItemInserted Then  '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("DISPLAY_SEQ").FindControl("rntExtPotSeq"), RadNumericTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub edsRevQuestionnaires_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRevQuestionnaires.Inserted, edsRevQuestionnaires.Updated
        If e.Exception Is Nothing Then
            RevQuestID = DirectCast(e.Entity, PayrollClientHR.REVIEW_QUESTIONNAIRES).REV_QUES_ID
        End If
    End Sub

    Protected Sub edsRevQuestionnaires_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRevQuestionnaires.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgRevQuestionnaires.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_constr.GenerateWhereClause(rgRevQuestionnaires, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID = " & If(hfClientGrpId.Value = "", "0", hfClientGrpId.Value)
    End Sub

    Protected Sub rgRevQuestionnaires_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRevQuestionnaires.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRevQuestionnaires_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRevQuestionnaires.ItemInserted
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

    Protected Sub rgRevQuestionnaires_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRevQuestionnaires.ItemUpdated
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

    Protected Sub rgRevQuestionnaires_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgRevQuestionnaires.PreRender
        If RevQuestID = "" Then
            If rgRevQuestionnaires.MasterTableView.Items.Count > 0 And rgRevQuestionnaires.SelectedIndexes.Count = 0 And rgRevQuestionnaires.EditIndexes.Count = 0 And Not rgRevQuestionnaires.MasterTableView.IsItemInserted Then
                rgRevQuestionnaires.SelectedIndexes.Add(0)
                rgRevQuestionnaires.MasterTableView.Items(0).Selected = True
                rgRevQuestionnaires.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgRevQuestionnaires.MasterTableView.FindItemByKeyValue("REV_QUES_ID", Convert.ToInt32(RevQuestID)) IsNot Nothing Then
                rgRevQuestionnaires.MasterTableView.FindItemByKeyValue("REV_QUES_ID", Convert.ToInt32(RevQuestID)).Selected = True
            End If
        End If

        If rgRevQuestionnaires.EditIndexes.Count <> 0 Then
            rgRevQuestionnaires.SelectedIndexes.Add(rgRevQuestionnaires.EditItems.Item(0).ItemIndex)
            rgRevQuestionnaires.MasterTableView.Items(rgRevQuestionnaires.EditItems.Item(0).ItemIndex).Selected = True
            rgRevQuestionnaires.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgRevQuestionnaires.MasterTableView.Items.Count = 0 Then
            rgRevQuestions.Rebind()
        End If

        If rgRevQuestionnaires.AllowFilteringByColumn Then
            TryCast(rgRevQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestioShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRevQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestioShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRevQuestionnaires.AllowFilteringByColumn Then
            TryCast(rgRevQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestioShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRevQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestioShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRevQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestioClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then   ''Added on Bala 18-Nov-2015
            BindViewPage(rgRevQuestionnaires, "Review Questions")
        End If
    End Sub

    Protected Sub rgRevQuestionnaires_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRevQuestionnaires.ItemCommand
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        If e.CommandName = "RowClick" Then
            RevQuesID = ""
            rgRevQuestions.Rebind()
        ElseIf e.CommandName = "Edit" Then
            If TypeOf e.Item Is GridDataItem Then
                Dim lblRevCode As Label = TryCast(dataitem.FindControl("lblRevCode"), Label)
                RevQuestionnaire = lblRevCode.Text
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgRevQuestionnaires.AllowFilteringByColumn = True
            TryCast(rgRevQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestioShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRevQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestioShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgRevQuestionnaires.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRevQuestionnaires.AllowFilteringByColumn = False
            HCClearFilter(rgRevQuestionnaires)
            TryCast(rgRevQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestioShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRevQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestioShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgRevQuestionnaires.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgRevQuestionnaires)
            rgRevQuestionnaires.Rebind()
            rgRevQuestionnaires.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgRevQuestionnaires.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                RevQuestID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("REV_QUES_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            RevQuestID = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgRevQuestionnaires.AllowFilteringByColumn = False
            HCClearFilter(rgRevQuestionnaires)
            rgRevQuestionnaires.MasterTableView.ClearSelectedItems()
            rgRevQuestions.Rebind()
            rgRevPosAns.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgRevQuestionnaires.ClientSettings.Selecting.AllowRowSelect = False
            rgRevQuestionnaires.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgRevQuestionnaires.ClientSettings.EnablePostBackOnRowClick = True
            rgRevQuestionnaires.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRevQuestions.Value = "YES"
        End If

    End Sub

    Protected Sub rgRevQuestionnaires_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgRevQuestionnaires.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgRevQuestionnaires.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

            If rgRevQuestionnaires.EditIndexes.Count > 0 Or rgRevQuestionnaires.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkRevQuestiinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                lnkRevQuestiinsBtn.OnClientClick = "return false"
                lnkRevQuestiinsBtn.Style.Add("Cursor", "default")
                Dim lnkRQuestioShowFilter As LinkButton = DirectCast(cmditem.FindControl("lnkRQuestioShowFilter"), LinkButton)
                lnkRQuestioShowFilter.Visible = False
                Dim lnkRQuestioClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkRQuestioClearFilter"), LinkButton)
                lnkRQuestioClearFilter.Visible = False

                If rgRevQuestionnaires.EditIndexes.Count > 0 Then
                    If rgRevQuestionnaires.EditIndexes(0) = e.Item.ItemIndex Then
                        lnkRevQuestiinsBtn.Text = "Edit Review Question: " + RevQuestionnaire
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRevQuestionnaires.MasterTableView.IsItemInserted Then  '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("REV_CODE").FindControl("rtbRevCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRevQuestionnaires.MasterTableView.IsItemInserted Then  '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("REV_CODE").FindControl("rtbRevCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub edsRevQuestions_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRevQuestions.Inserted, edsRevQuestions.Updated
        If e.Exception Is Nothing Then
            RevQuesID = DirectCast(e.Entity, PayrollClientHR.REVIEW_QUESTIONS).REV_QUS_ID
        End If
    End Sub

    Protected Sub edsRevQuestions_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRevQuestions.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgRevQuestions.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_constr.GenerateWhereClause(rgRevQuestions, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.REV_QUES_ID = " & If(rgRevQuestionnaires.SelectedValue Is Nothing, "0", rgRevQuestionnaires.SelectedValue)
    End Sub

    Protected Sub rgRevQuestions_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRevQuestions.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRevQuestions_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRevQuestions.ItemInserted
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

    Protected Sub rgRevQuestions_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRevQuestions.ItemUpdated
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

    Protected Sub rgRevQuestions_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgRevQuestions.PreRender
        If RevQuesID = "" Then
            If rgRevQuestions.MasterTableView.Items.Count > 0 And rgRevQuestions.SelectedIndexes.Count = 0 And rgRevQuestions.EditIndexes.Count = 0 And Not rgRevQuestions.MasterTableView.IsItemInserted Then
                rgRevQuestions.SelectedIndexes.Add(0)
                rgRevQuestions.MasterTableView.Items(0).Selected = True
                rgRevQuestions.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgRevQuestions.MasterTableView.FindItemByKeyValue("REV_QUS_ID", Convert.ToInt32(RevQuesID)) IsNot Nothing Then
                rgRevQuestions.MasterTableView.FindItemByKeyValue("REV_QUS_ID", Convert.ToInt32(RevQuesID)).Selected = True
            End If
        End If

        If rgRevQuestions.EditItems.Count <> 0 Then
            rgRevQuestions.SelectedIndexes.Add(rgRevQuestions.EditItems.Item(0).ItemIndex)
            rgRevQuestions.MasterTableView.Items(rgRevQuestions.EditItems.Item(0).ItemIndex).Selected = True
            rgRevQuestions.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgRevQuestions.MasterTableView.Items.Count = 0 Or rgRevQuestions.MasterTableView.IsItemInserted Then
            rgRevPosAns.Rebind()
        End If

        If rgRevQuestions.AllowFilteringByColumn Then
            TryCast(rgRevQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRevQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRevQuestions.AllowFilteringByColumn Then
            TryCast(rgRevQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRevQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRevQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then   ''Added on Bala 18-Nov-2015
            BindViewPage(rgRevQuestions, "Questions")
        End If
    End Sub

    Protected Sub rgRevQuestions_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRevQuestions.ItemCommand

        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim cbRevGatherFlag As CheckBox = DirectCast(e.Item.FindControl("cbRevGatherFlag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsRevQuestions.InsertParameters("REV_GATHER_DET_ANS_FLG").DefaultValue = IIf(cbRevGatherFlag.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsRevQuestions.UpdateParameters("REV_GATHER_DET_ANS_FLG").DefaultValue = IIf(cbRevGatherFlag.Checked = True, "Y", "N")
        ElseIf e.CommandName = "RowClick" Then
            RevPotID = ""
            rgRevPosAns.Rebind()
        ElseIf e.CommandName = "Edit" Then
            If TypeOf e.Item Is GridDataItem Then
                Dim lblRevQusCode As Label = TryCast(dataItem.FindControl("lblRevQusCode"), Label)
                RevQuest = lblRevQusCode.Text
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgRevQuestions.AllowFilteringByColumn = True
            TryCast(rgRevQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRevQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgRevQuestions.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRevQuestions.AllowFilteringByColumn = False
            HCClearFilter(rgRevQuestions)
            TryCast(rgRevQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRevQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRQuestShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgRevQuestions.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgRevQuestions)
            rgRevQuestions.Rebind()
            rgRevQuestions.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgRevQuestions.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgRevQuestions.AllowFilteringByColumn = False
            HCClearFilter(rgRevQuestions)
            rgRevQuestions.MasterTableView.ClearSelectedItems()
            rgRevPosAns.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgRevQuestions.ClientSettings.Selecting.AllowRowSelect = False
            rgRevQuestions.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgRevQuestions.ClientSettings.EnablePostBackOnRowClick = True
            rgRevQuestions.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                RevQuesID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("REV_QUS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            RevQuesID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRevQuestions.Value = "YES"
        End If

    End Sub

    Protected Sub rgRevQuestions_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgRevQuestions.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgRevQuestions.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

            If rgRevQuestions.EditIndexes.Count > 0 Or rgRevQuestions.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkRevQuestinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                lnkRevQuestinsBtn.OnClientClick = "return false"
                lnkRevQuestinsBtn.Style.Add("Cursor", "default")
                Dim lnkRQuestShowFilter As LinkButton = DirectCast(cmditem.FindControl("lnkRQuestShowFilter"), LinkButton)
                lnkRQuestShowFilter.Visible = False
                Dim lnkRQuestClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkRQuestClearFilter"), LinkButton)
                lnkRQuestClearFilter.Visible = False

                If rgRevQuestions.EditIndexes.Count > 0 Then
                    If rgRevQuestions.EditIndexes(0) = e.Item.ItemIndex Then
                        lnkRevQuestinsBtn.Text = "Edit Question: " + RevQuest
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRevQuestions.MasterTableView.IsItemInserted Then  '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("REV_DISPLAY_SEQ").FindControl("rntRevDisSeq"), RadNumericTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRevQuestions.MasterTableView.IsItemInserted Then  '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("REV_DISPLAY_SEQ").FindControl("rntRevDisSeq"), RadNumericTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub edsRevPosAns_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRevPosAns.Inserted, edsRevPosAns.Updated
        If e.Exception Is Nothing Then
            RevPotID = DirectCast(e.Entity, PayrollClientHR.REVIEW_POTENTIAL_ANSWERS).REV_POTEN_ANS_ID
        End If
    End Sub

    Protected Sub edsRevPosAns_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRevPosAns.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgRevPosAns.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_constr.GenerateWhereClause(rgRevPosAns, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.REV_QUS_ID = " & If(rgRevQuestions.SelectedValue Is Nothing, "0", rgRevQuestions.SelectedValue)
    End Sub

    Protected Sub rgRevPosAns_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRevPosAns.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRevPosAns_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRevPosAns.ItemInserted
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

    Protected Sub rgRevPosAns_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRevPosAns.ItemUpdated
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

    Protected Sub rgRevPosAns_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgRevPosAns.PreRender
        If RevPotID = "" Then
            If rgRevPosAns.MasterTableView.Items.Count > 0 And rgRevPosAns.EditItems.Count = 0 And rgRevPosAns.SelectedIndexes.Count = 0 And Not rgRevPosAns.MasterTableView.IsItemInserted Then
                rgRevPosAns.SelectedIndexes.Add(0)
                rgRevPosAns.MasterTableView.Items(0).Selected = True
                rgRevPosAns.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgRevPosAns.MasterTableView.FindItemByKeyValue("REV_POTEN_ANS_ID", Convert.ToInt32(RevPotID)) IsNot Nothing Then
                rgRevPosAns.MasterTableView.FindItemByKeyValue("REV_POTEN_ANS_ID", Convert.ToInt32(RevPotID)).Selected = True
            End If
        End If

        If rgRevPosAns.EditIndexes.Count <> 0 Then
            rgRevPosAns.SelectedIndexes.Add(rgRevPosAns.EditItems.Item(0).ItemIndex)
            rgRevPosAns.MasterTableView.Items(rgRevPosAns.EditItems.Item(0).ItemIndex).Selected = True
            rgRevPosAns.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgRevPosAns.AllowFilteringByColumn Then
            TryCast(rgRevPosAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRPosShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRevPosAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRPosShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRevPosAns.AllowFilteringByColumn Then
            TryCast(rgRevPosAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRPosShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRevPosAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRPosShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRevPosAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRPosClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then   ''Added on Bala 18-Nov-2015
            BindViewPage(rgRevPosAns, "Possible Answers")
        End If
    End Sub

    Protected Sub rgRevPosAns_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRevPosAns.ItemCommand
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        If e.CommandName = "Edit" Then
            If TypeOf e.Item Is GridDataItem Then
                Dim lblRevAnsCode As Label = TryCast(dataItem.FindControl("lblRevAnsCode"), Label)
                RevPot = lblRevAnsCode.Text
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgRevPosAns.AllowFilteringByColumn = True
            TryCast(rgRevPosAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRPosShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRevPosAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRPosShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgRevPosAns.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRevPosAns.AllowFilteringByColumn = False
            HCClearFilter(rgRevPosAns)
            TryCast(rgRevPosAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRPosShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRevPosAns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRPosShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgRevPosAns.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgRevPosAns)
            rgRevPosAns.Rebind()
            rgRevPosAns.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgRevQuestions.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgRevPosAns.AllowFilteringByColumn = False
            HCClearFilter(rgRevPosAns)
            rgRevPosAns.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgRevPosAns.ClientSettings.Selecting.AllowRowSelect = False
            rgRevPosAns.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgRevPosAns.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                RevPotID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("REV_POTEN_ANS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            RevPotID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRevQuestions.Value = "YES"
        End If

    End Sub

    Protected Sub rgRevPosAns_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgRevPosAns.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgRevPosAns.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

            If rgRevPosAns.EditIndexes.Count > 0 Or rgRevPosAns.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkRevPosinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                lnkRevPosinsBtn.OnClientClick = "return false"
                lnkRevPosinsBtn.Style.Add("Cursor", "default")
                Dim lnkRPosShowFilter As LinkButton = DirectCast(cmditem.FindControl("lnkRPosShowFilter"), LinkButton)
                lnkRPosShowFilter.Visible = False
                Dim lnkRPosClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkRPosClearFilter"), LinkButton)
                lnkRPosClearFilter.Visible = False

                If rgRevPosAns.EditIndexes.Count > 0 Then
                    If rgRevPosAns.EditIndexes(0) = e.Item.ItemIndex Then
                        lnkRevPosinsBtn.Text = "Edit Possible Answer: " + RevPot
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRevPosAns.MasterTableView.IsItemInserted Then  '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("REV_DISPLAY_SEQ").FindControl("rntRevDispSeq"), RadNumericTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRevPosAns.MasterTableView.IsItemInserted Then  '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("REV_DISPLAY_SEQ").FindControl("rntRevDispSeq"), RadNumericTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub edsEvents_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEvents.Inserted, edsEvents.Updated
        If e.Exception Is Nothing Then
            EventTypeID = DirectCast(e.Entity, PayrollClientHR.CLIENT_HR_EVENT_TYPES).CLI_HR_EVT_TYP_ID
        End If
    End Sub

    Protected Sub edsEvents_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEvents.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgEvents.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_constr.GenerateWhereClause(rgEvents, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.GRP_ID = " & IIf(hfGrpId.Value = "", "0", hfGrpId.Value)
    End Sub

    Protected Sub rgEvents_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEvents.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEvents_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEvents.ItemInserted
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

    Protected Sub rgEvents_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEvents.ItemUpdated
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

    Protected Sub rgEvents_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEvents.PreRender
        If EventTypeID = "" Then
            If rgEvents.MasterTableView.Items.Count > 0 And rgEvents.EditItems.Count = 0 And rgEvents.SelectedIndexes.Count = 0 And Not rgEvents.MasterTableView.IsItemInserted Then
                rgEvents.SelectedIndexes.Add(0)
                rgEvents.MasterTableView.Items(0).Selected = True
                rgEvents.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgEvents.MasterTableView.FindItemByKeyValue("CLI_HR_EVT_TYP_ID", Convert.ToInt32(EventTypeID)) IsNot Nothing Then
                rgEvents.MasterTableView.FindItemByKeyValue("CLI_HR_EVT_TYP_ID", Convert.ToInt32(EventTypeID)).Selected = True
            End If
        End If

        If rgEvents.EditIndexes.Count <> 0 Then
            rgEvents.SelectedIndexes.Add(rgEvents.EditItems.Item(0).ItemIndex)
            rgEvents.MasterTableView.Items(rgEvents.EditItems.Item(0).ItemIndex).Selected = True
            rgEvents.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgEvents.AllowFilteringByColumn Then
            TryCast(rgEvents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEveShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEvents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEveShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEvents.AllowFilteringByColumn Then
            TryCast(rgEvents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEveShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEvents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEveShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEvents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEveClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then   ''Added on Bala 18-Nov-2015
            BindViewPage(rgEvents, "EmpEvents")
        End If
    End Sub

    Protected Sub rgEvents_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEvents.ItemCommand
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        If e.CommandName = "Edit" Then
            If TypeOf e.Item Is GridDataItem Then
                Dim lblEventType As Label = TryCast(dataItem.FindControl("lblEventType"), Label)
                EmpEvents = lblEventType.Text
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgEvents.AllowFilteringByColumn = True
            TryCast(rgEvents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEveShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEvents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEveShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgEvents.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEvents.AllowFilteringByColumn = False
            HCClearFilter(rgEvents)
            TryCast(rgEvents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEveShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEvents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEveShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgEvents.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgEvents)
            rgEvents.Rebind()
            rgEvents.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgEvents.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgEvents.AllowFilteringByColumn = False
            HCClearFilter(rgEvents)
            rgEvents.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgEvents.ClientSettings.Selecting.AllowRowSelect = False
            rgEvents.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgEvents.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                EventTypeID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_HR_EVT_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            EventTypeID = ""
        End If

    End Sub

    Protected Sub rgEvents_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEvents.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgEvents.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

            If rgEvents.EditIndexes.Count > 0 Or rgEvents.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkEventinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                lnkEventinsBtn.OnClientClick = "return false"
                lnkEventinsBtn.Style.Add("Cursor", "default")
                Dim lnkEveShowFilter As LinkButton = DirectCast(cmditem.FindControl("lnkEveShowFilter"), LinkButton)
                lnkEveShowFilter.Visible = False
                Dim lnkEveClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkEveClearFilter"), LinkButton)
                lnkEveClearFilter.Visible = False

                If rgEvents.EditIndexes.Count > 0 Then
                    If rgEvents.EditIndexes(0) = e.Item.ItemIndex Then
                        lnkEventinsBtn.Text = "Edit Event Type: " + EmpEvents
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEvents.MasterTableView.IsItemInserted Then  '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("EVENT_TYPE").FindControl("rtbEventType"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEvents.MasterTableView.IsItemInserted Then  '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("EVENT_TYPE").FindControl("rtbEventType"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function getExitQuestionnaire(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_sqlconnstr As New ConnString
        Dim Query As String = ""
        Dim l_SortExperssion As String

        If context("matchStr") <> "" Then
            l_SortExperssion = context("matchStr").ToString.ToUpper & "%"
        Else
            l_SortExperssion = "%"
        End If

        If context("clientPayInfoID") <> "" Then
            Query = " SELECT " &
                            " eq.ext_ques_id " &
                            " , eq.quest_code " &
                            " , eq.quest_name " &
                    " FROM " &
                            " exit_questionnaires eq " &
                    " WHERE " &
                            " eq.client_pay_info_id = " & context("clientPayInfoID") & "" &
                            " AND eq.quest_code LIKE '" & l_SortExperssion & "'"


            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(Query, con)
            Dim daExQuest As New OracleDataAdapter(cmd)
            Dim dtExQuest As New DataTable()
            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daExQuest.Fill(dtExQuest)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtExQuest.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("ext_ques_id").ToString()
                    itemData.Text = dtRow("quest_code").ToString()
                    itemData.Attributes("questCode") = dtRow("quest_code").ToString()
                    itemData.Attributes("questName") = dtRow("quest_name").ToString()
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
                dtExQuest.Dispose()
                daExQuest.Dispose()
                con.Close()
            End Try
        End If
        Return comboData

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function getRevQuestionnaire(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_sqlconnstr As New ConnString
        Dim Query As String = ""
        Dim l_SortExperssion As String

        If context("matchStr") <> "" Then
            l_SortExperssion = context("matchStr").ToString.ToUpper & "%"
        Else
            l_SortExperssion = "%"
        End If

        If context("clientPayInfoID") <> "" Then

            Query = " SELECT " &
                            " rq.rev_ques_id " &
                            " , rq.rev_code " &
                            " , rq.rev_name " &
                    " FROM " &
                            " review_questionnaires rq " &
                    " WHERE " &
                            " rq.client_pay_info_id = " & context("clientPayInfoID") & "" &
                            " AND rq.rev_code LIKE '" & l_SortExperssion & "'"


            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(Query, con)
            Dim daRevQuest As New OracleDataAdapter(cmd)
            Dim dtRevQuest As New DataTable()
            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daRevQuest.Fill(dtRevQuest)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtRevQuest.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("rev_ques_id").ToString()
                    itemData.Text = dtRow("rev_code").ToString()
                    itemData.Attributes("revquestID") = dtRow("rev_ques_id").ToString()
                    itemData.Attributes("revquestCode") = dtRow("rev_code").ToString()
                    itemData.Attributes("revname") = dtRow("rev_name").ToString()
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
                dtRevQuest.Dispose()
                daRevQuest.Dispose()
                con.Close()
            End Try
        End If
        Return comboData

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ExitQuesCount(ByVal CopyCliPayInfoID As String, ByVal ExitQuestionnaireID As String) As String
        Dim ExtResult As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim ExtQuery As String = " SELECT " &
                                         " COUNT(*) " &
                                 " FROM  " &
                                         " exit_questionnaires eq" &
                                 " WHERE " &
                                         " eq.client_pay_info_id = " & CopyCliPayInfoID &
                                         " AND eq.ext_ques_id = " & ExitQuestionnaireID

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Try
            con.Open()
            cmd = New OracleCommand(ExtQuery, con)
            ExtResult = cmd.ExecuteScalar().ToString
        Catch ex As Exception
            ExtResult = ex.Message
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return ExtResult
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function CopyExitQues(ByVal ExitQuestionnaireID As String, ByVal payClientInfoId As String) As String
        Dim ErrorMsg As OracleParameter
        Dim l_validateMessage As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand

        Try
            Dim CopyExitQuestQuery As String = " DECLARE " &
                                                        " l_ext_ques_id NUMBER ; " &
                                                        " l_ext_qus_id  NUMBER ; " &
                                                " BEGIN " &
                                                    " /* -- Copy questionnaire id P_FROM_EXT_QUES_ID to P_TO_CLIENT_PAY_INFO_ID */ " &
                                                    " /* -- First copy exit_questionnaires */ " &
                                                    " SELECT " &
                                                            " CLA_EXIT_QUESTN_SEQ.nextval " &
                                                    " INTO " &
                                                            "  l_ext_ques_id " &
                                                    " FROM " &
                                                            " dual ; " &
                                                    " INSERT INTO " &
                                                            " exit_questionnaires " &
                                                                " (quest_code " &
                                                               " , quest_name " &
                                                               " , effective_date " &
                                                               " , termination_date " &
                                                               " , client_pay_info_id " &
                                                               " , ext_ques_id) " &
                                                    " SELECT " &
                                                                " quest_code " &
                                                                 " , quest_name " &
                                                                 " , TRUNC(sysdate) " &
                                                                 " , NULL " &
                                                                 " , " & payClientInfoId &
                                                                 " , l_ext_ques_id " &
                                                    " FROM " &
                                                                " exit_questionnaires " &
                                                    " WHERE " &
                                                                " ext_ques_id = " & ExitQuestionnaireID & ";" &
                                                    " /* -- Now start copying questions */ " &
                                                    " FOR q IN " &
                                                            " ( SELECT " &
                                                                   " ext_qus_id " &
                                                                   " , ext_qus_code " &
                                                                   " , display_seq " &
                                                                   " , display_ques_num " &
                                                                   " , display_text " &
                                                                   " , answer_type  " &
                                                                   " , ext_ques_id " &
                                                                   " , gather_detail_ans_flag  " &
                                                            " FROM " &
                                                                " exit_questions " &
                                                            " WHERE " &
                                                                " ext_ques_id = " & ExitQuestionnaireID &
                                                            " ORDER BY " &
                                                                " display_seq " &
                                                            " ) " &
                                                    " LOOP " &
                                                        " /* -- Start inserting records */ " &
                                                            " SELECT  " &
                                                                    " CLA_EXIT_QUES_SEQ.nextval " &
                                                            " INTO  " &
                                                                    " l_ext_qus_id  " &
                                                            " FROM  " &
                                                                    " dual ; " &
                                                        " INSERT INTO " &
                                                            " exit_questions " &
                                                              " (ext_qus_code " &
                                                               " , display_seq " &
                                                               " , display_ques_num " &
                                                               " , display_text " &
                                                               " , answer_type " &
                                                               " ,  ext_ques_id " &
                                                               " , ext_qus_id " &
                                                               " ,gather_detail_ans_flag ) " &
                                                        " VALUES " &
                                                              " (q.ext_qus_code " &
                                                               " , q.display_seq " &
                                                               " , q.display_ques_num " &
                                                               " , q.display_text " &
                                                               " , q.answer_type " &
                                                               " , l_ext_ques_id " &
                                                               " , l_ext_qus_id " &
                                                               " ,q.gather_detail_ans_flag ) ; " &
                                                        " /* -- Now copy potential answers  */ " &
                                                        " FOR a IN " &
                                                            " ( " &
                                                             " SELECT " &
                                                                   " ext_ans_code " &
                                                                   " , display_seq " &
                                                                   " , answer_text  " &
                                                             " FROM " &
                                                                    " exit_potential_answers " &
                                                             " WHERE " &
                                                                    " ext_qus_id = q.ext_qus_id  " &
                                                             " ORDER BY " &
                                                                    " display_seq " &
                                                            " ) " &
                                                        " LOOP " &
                                                            " INSERT INTO " &
                                                                " exit_potential_answers " &
                                                                        " (ext_ans_code " &
                                                                        " , display_seq " &
                                                                        " , answer_text  " &
                                                                        " , ext_qus_id) " &
                                                            " VALUES " &
                                                                    " (a.ext_ans_code " &
                                                                    " , a.display_seq " &
                                                                    " , a.answer_text  " &
                                                                    " , l_ext_qus_id) ; " &
                                                        " END LOOP ; " &
                                                    " END LOOP ; " &
                                                    " /* -- q */ " &
                                                    " :P_MESSAGE :='SUCCESS'; " &
                                                " EXCEPTION " &
                                                        " WHEN OTHERS THEN " &
                                                            " :P_MESSAGE := 'Contact Administartor : ' || SQLERRM ; " &
                                                            " ROLLBACK ; " &
                                            " END ; "
            con.Open()
            cmd = New OracleCommand(CopyExitQuestQuery, con)
            cmd.CommandType = Data.CommandType.Text
            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)
            cmd.ExecuteNonQuery()

            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()

            If ErrorMsg.Value <> "SUCCESS" Then
                l_validateMessage = ErrorMsg.Value
            Else
                l_validateMessage = "SUCCESS"
            End If

        Catch ex As Exception
            l_validateMessage = ex.Message
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_validateMessage

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function RevQuesCount(ByVal clientPayInfoID As String, ByVal RevQuestionnaireID As String) As String
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim RevQuery As String = " SELECT " &
                                         " COUNT(*) " &
                                 " FROM  " &
                                         " review_questionnaires rq" &
                                 " WHERE " &
                                         " rq.client_pay_info_id = " & clientPayInfoID &
                                         " AND rq.rev_ques_id = " & RevQuestionnaireID

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Try
            con.Open()
            cmd = New OracleCommand(RevQuery, con)
            Result = cmd.ExecuteScalar().ToString
        Catch ex As Exception
            Result = ex.Message
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return Result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function CopyReviewQuest(ByVal RevQuestionnaireID As String, ByVal payClientInfoId As String) As String
        Dim ErrMsg As OracleParameter
        Dim l_validateMessage As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand

        Try
            Dim CopyRevQuestQuery As String = " DECLARE " &
                                                        " l_rev_ques_id NUMBER ; " &
                                                        " l_rev_qus_id  NUMBER ; " &
                                                " BEGIN " &
                                                        " /* -- Copy questionnaire id P_FROM_EXT_QUES_ID to P_TO_CLIENT_PAY_INFO_ID */ " &
                                                        " /* -- First copy exit_questionnaires */ " &
                                                        " SELECT " &
                                                                " CLA_REVW_QUESTN_SEQ.nextval " &
                                                        " INTO  " &
                                                                " l_rev_ques_id " &
                                                        " FROM " &
                                                                " dual ; " &
                                                        " INSERT INTO " &
                                                                " review_questionnaires " &
                                                                    " (rev_code " &
                                                                    " , rev_name " &
                                                                    " , rev_eff_date " &
                                                                    " , rev_term_date " &
                                                                    " , client_pay_info_id " &
                                                                    " , rev_ques_id) " &
                                                        " SELECT " &
                                                                " rev_code " &
                                                                " , rev_name " &
                                                                " , TRUNC(sysdate) " &
                                                                " , NULL " &
                                                                " , " & payClientInfoId &
                                                                " , l_rev_ques_id " &
                                                        " FROM " &
                                                                " review_questionnaires " &
                                                        " WHERE " &
                                                                " rev_ques_id = " & RevQuestionnaireID & ";" &
                                                    " /* -- Now start copying questions */ " &
                                                        " FOR q IN " &
                                                                    " ( " &
                                                                        " SELECT " &
                                                                                  " rev_qus_id " &
                                                                                  " , rev_qus_code " &
                                                                                  " , rev_display_seq " &
                                                                                  " , rev_display_ques_num " &
                                                                                  " , rev_text " &
                                                                                  " , rev_ans_type " &
                                                                                  " , rev_gather_det_ans_flg " &
                                                                                  " , rev_ques_id " &
                                                                        " FROM " &
                                                                                " review_questions " &
                                                                        " WHERE " &
                                                                                " rev_ques_id = " & RevQuestionnaireID &
                                                                        " ORDER BY " &
                                                                                    " rev_display_seq " &
                                                                    " ) " &
                                                        " LOOP " &
                                                       " /* -- Start inserting records */ " &
                                                                        " SELECT " &
                                                                                " CLA_REVW_QUES_SEQ.nextval " &
                                                                        " INTO " &
                                                                                " l_rev_qus_id FROM dual ; " &
                                                                        " INSERT INTO " &
                                                                                " review_questions " &
                                                                                    " (rev_qus_code " &
                                                                                    " , rev_display_seq " &
                                                                                    " , rev_display_ques_num " &
                                                                                    " , rev_text " &
                                                                                    " , rev_ans_type " &
                                                                                    " , rev_gather_det_ans_flg " &
                                                                                    " , rev_ques_id " &
                                                                                    " , rev_qus_id) " &
                                                                        " VALUES " &
                                                                                " (q.rev_qus_code " &
                                                                                  " , q.rev_display_seq " &
                                                                                  " , q.rev_display_ques_num " &
                                                                                  " , q.rev_text " &
                                                                                  " , q.rev_ans_type " &
                                                                                  " , q.rev_gather_det_ans_flg " &
                                                                                  " , l_rev_ques_id " &
                                                                                  " , l_rev_qus_id) ; " &
                                                        " /* -- Now copy potential answers */ " &
                                                        " FOR a IN " &
                                                                    " ( " &
                                                                        " SELECT " &
                                                                                " rev_ans_code " &
                                                                          " , rev_display_seq " &
                                                                          " , rev_answer_text " &
                                                                        " FROM " &
                                                                                " review_potential_answers " &
                                                                        " WHERE " &
                                                                                " rev_qus_id = q.rev_qus_id " &
                                                                        " ORDER BY " &
                                                                                " rev_display_seq " &
                                                                    "  ) " &
                                                        " LOOP " &
                                                                    " INSERT INTO " &
                                                                        " review_potential_answers " &
                                                                            " (rev_ans_code " &
                                                                            " , rev_display_seq " &
                                                                            " , rev_answer_text " &
                                                                            " , rev_qus_id) " &
                                                                    " VALUES " &
                                                                            " (a.rev_ans_code " &
                                                                            " , a.rev_display_seq " &
                                                                            " , a.rev_answer_text " &
                                                                            " , l_rev_qus_id) ; " &
                                                        " END LOOP ; " &
                                                        " /* -- a */ " &
                                                    " END LOOP ; " &
                                                    " /* -- q */ " &
                                                    " :P_MESSAGE :='SUCCESS'; " &
                                                " EXCEPTION " &
                                                        " WHEN OTHERS THEN " &
                                                            " :P_MESSAGE := 'Contact Administartor : ' || SQLERRM ; " &
                                                            " ROLLBACK ; " &
                                            " END ; "
            con.Open()
            cmd = New OracleCommand(CopyRevQuestQuery, con)
            cmd.CommandType = Data.CommandType.Text
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value <> "SUCCESS" Then
                l_validateMessage = ErrMsg.Value
            Else
                l_validateMessage = "SUCCESS"
            End If

        Catch ex As Exception
            l_validateMessage = ex.Message
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_validateMessage

    End Function

    Protected Sub btnRebind_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRebind.Click
        If hfClientGrpId.Value <> "" And hfGrpId.Value = "" Then
            rtbGrpNum.Text = hfGrpLegal.Value
            rgTraining.DataSourceID = "edsTraining"
            rgTraining.Rebind()
            rgReview.DataSourceID = "edsReview"
            rgReview.Rebind()
            rgVirtual.DataSourceID = "edsVirtual"
            rgVirtual.Rebind()
            rgExitQuestionnaires.DataSourceID = "edsExitQuestionnaires"
            rgExitQuestionnaires.Rebind()
            rgRevQuestionnaires.DataSourceID = "edsRevQuestionnaires"
            rgRevQuestionnaires.Rebind()
            rgEvents.DataSourceID = "edsEvents"
            rgEvents.Rebind()
        End If
    End Sub

    Protected Sub rtsPayClientInfo_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsPayClientInfo.TabClick

        If rtsPayClientInfo.SelectedIndex = 0 Then
            rgTraining.DataSourceID = "edsTraining"
            rgTraining.Rebind()
        ElseIf rtsPayClientInfo.SelectedIndex = 1 Then
            rgReview.Rebind()
        ElseIf rtsPayClientInfo.SelectedIndex = 2 Then
            rgVirtual.Rebind()
        ElseIf rtsPayClientInfo.SelectedIndex = 3 Then
            rgExitQuestionnaires.Rebind()
        ElseIf rtsPayClientInfo.SelectedIndex = 4 Then
            rgRevQuestionnaires.Rebind()
        ElseIf rtsPayClientInfo.SelectedIndex = 5 Then
            rgEvents.Rebind()
        End If
    End Sub

    Protected Sub edsAttachments_Selecting(sender As Object, e As EntityDataSourceSelectingEventArgs) Handles edsAttachments.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where = " NOT EXISTS ( SELECT 1 FROM client_virtual_file_setup AS cv  WHERE cv.att_typ_id = it.att_typ_id  AND cv.grp_id = " & If(hfGrpId.Value = "", "0", hfGrpId.Value) & " ) "

    End Sub
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgTraining.MasterTableView.GetColumn("JOB_TRAINING_CATEGORIES.JOB_TRN_CAT_CODE").CurrentFilterValue = "" Then
            rgTraining.MasterTableView.GetColumn("JOB_TRAINING_CATEGORIES.JOB_TRN_CAT_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTraining.MasterTableView.GetColumn("JOB_TRAINING_CATEGORIES.DESCRIPTION").CurrentFilterValue = "" Then
            rgTraining.MasterTableView.GetColumn("JOB_TRAINING_CATEGORIES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgMandatory.MasterTableView.GetColumn("TraFreq").CurrentFilterValue = "" Then
            rgMandatory.MasterTableView.GetColumn("TraFreq").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgMandatory.MasterTableView.GetColumn("SeqManTra").CurrentFilterValue = "" Then
            rgMandatory.MasterTableView.GetColumn("SeqManTra").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgMandatory.MasterTableView.GetColumn("CateManTra").CurrentFilterValue = "" Then
            rgMandatory.MasterTableView.GetColumn("CateManTra").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReview.MasterTableView.GetColumn("REVIEW_TYPE").CurrentFilterValue = "" Then
            rgReview.MasterTableView.GetColumn("REVIEW_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReview.MasterTableView.GetColumn("MONTHS_SINCE_HIRE").CurrentFilterValue = "" Then
            rgReview.MasterTableView.GetColumn("MONTHS_SINCE_HIRE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgReview.MasterTableView.GetColumn("FREQUENCY").CurrentFilterValue = "" Then
            rgReview.MasterTableView.GetColumn("FREQUENCY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgVirtual.MasterTableView.GetColumn("ATTACHMENT_TYPES.ATT_TYP_CODE").CurrentFilterValue = "" Then
            rgVirtual.MasterTableView.GetColumn("ATTACHMENT_TYPES.ATT_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExitQuestionnaires.MasterTableView.GetColumn("QUEST_CODE").CurrentFilterValue = "" Then
            rgExitQuestionnaires.MasterTableView.GetColumn("QUEST_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExitQuestionnaires.MasterTableView.GetColumn("QUEST_NAME").CurrentFilterValue = "" Then
            rgExitQuestionnaires.MasterTableView.GetColumn("QUEST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExitQuestionnaires.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgExitQuestionnaires.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgExitQuestionnaires.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgExitQuestionnaires.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgExitQuestions.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgExitQuestions.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgExitQuestions.MasterTableView.GetColumn("DISPLAY_QUES_NUM").CurrentFilterValue = "" Then
            rgExitQuestions.MasterTableView.GetColumn("DISPLAY_QUES_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgExitQuestions.MasterTableView.GetColumn("EXT_QUS_CODE").CurrentFilterValue = "" Then
            rgExitQuestions.MasterTableView.GetColumn("EXT_QUS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExitQuestions.MasterTableView.GetColumn("DISPLAY_TEXT").CurrentFilterValue = "" Then
            rgExitQuestions.MasterTableView.GetColumn("DISPLAY_TEXT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExitQuestions.MasterTableView.GetColumn("ANSWER_TYPE").CurrentFilterValue = "" Then
            rgExitQuestions.MasterTableView.GetColumn("ANSWER_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExitPotAns.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgExitPotAns.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgExitPotAns.MasterTableView.GetColumn("EXT_ANS_CODE").CurrentFilterValue = "" Then
            rgExitPotAns.MasterTableView.GetColumn("EXT_ANS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExitPotAns.MasterTableView.GetColumn("ANSWER_TEXT").CurrentFilterValue = "" Then
            rgExitPotAns.MasterTableView.GetColumn("ANSWER_TEXT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRevQuestionnaires.MasterTableView.GetColumn("REV_CODE").CurrentFilterValue = "" Then
            rgRevQuestionnaires.MasterTableView.GetColumn("REV_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRevQuestionnaires.MasterTableView.GetColumn("REV_NAME").CurrentFilterValue = "" Then
            rgRevQuestionnaires.MasterTableView.GetColumn("REV_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRevQuestionnaires.MasterTableView.GetColumn("REV_EFF_DATE").CurrentFilterValue = "" Then
            rgRevQuestionnaires.MasterTableView.GetColumn("REV_EFF_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgRevQuestionnaires.MasterTableView.GetColumn("REV_TERM_DATE").CurrentFilterValue = "" Then
            rgRevQuestionnaires.MasterTableView.GetColumn("REV_TERM_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgRevQuestions.MasterTableView.GetColumn("REV_DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgRevQuestions.MasterTableView.GetColumn("REV_DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgRevQuestions.MasterTableView.GetColumn("REV_DISPLAY_QUES_NUM").CurrentFilterValue = "" Then
            rgRevQuestions.MasterTableView.GetColumn("REV_DISPLAY_QUES_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgRevQuestions.MasterTableView.GetColumn("REV_QUS_CODE").CurrentFilterValue = "" Then
            rgRevQuestions.MasterTableView.GetColumn("REV_QUS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRevQuestions.MasterTableView.GetColumn("REV_TEXT").CurrentFilterValue = "" Then
            rgRevQuestions.MasterTableView.GetColumn("REV_TEXT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRevQuestions.MasterTableView.GetColumn("REV_ANS_TYPE").CurrentFilterValue = "" Then
            rgRevQuestions.MasterTableView.GetColumn("REV_ANS_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRevPosAns.MasterTableView.GetColumn("REV_DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgRevPosAns.MasterTableView.GetColumn("REV_DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgRevPosAns.MasterTableView.GetColumn("REV_ANS_CODE").CurrentFilterValue = "" Then
            rgRevPosAns.MasterTableView.GetColumn("REV_ANS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRevPosAns.MasterTableView.GetColumn("REV_ANSWER_TEXT").CurrentFilterValue = "" Then
            rgRevPosAns.MasterTableView.GetColumn("REV_ANSWER_TEXT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEvents.MasterTableView.GetColumn("EVENT_TYPE").CurrentFilterValue = "" Then
            rgEvents.MasterTableView.GetColumn("EVENT_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEvents.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgEvents.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
