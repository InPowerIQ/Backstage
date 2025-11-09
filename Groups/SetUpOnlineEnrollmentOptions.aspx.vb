'===============================================================================================
''Purpose : To add the Online Enrollment based on Palns

''Who             When           What
''--------        -------        -----------------------
'' Shahithya       24-Dec-2014      Initial
''
'' Shahithya       17-Sep-2015      RadComboBox Changes (Added Filter="Startswith" Property)
''
'' Shahithya       23-Sep-2015      To add Cancel Image Button 
''
'' Shahithya       05-Oct-2015      Model Name = SetUpOnlineEnrollModel
''
'' Shahithya       02-Nov-2015      Filter MixedCase Changes
''
'' Shahithya       03-Nov-2015      To Rebind the Grid
''
'' Arantxa        15-Sep-2016      Added Stylesheet Link and changed model name to SetUpOnlineEnrollModel in functions
''                                  edsSetUpOnlinePlans_Updated and edsSetUpOnlinePlans_Updating
''
'' Surendar       15-Dec-2016      Revisit
''
'' Santhi         17-Mar-2017      Changed the BatchEdit Restricted Condition.
''
'' Karthik,       12-Nov-2018      Added require beneficiary flag for 'LIFE' and 'ADD' plans.
'' Sahemeenal   
''
'' Karthik        13-Dec-2018      Removed datakeyname in rgStUpOnEnrPlans due to error while updating the description.
''
'' Kavitha S      24-Oct-2019      To Add Allow Coverage Election Checkbox for Online Enrollment.
''
'' Kavitha S      21-Nov-2019      To Change Allow Coverage Election Checkbox Default Value.
''
'' Kowsalya C     16-Mar-2020      Added Waive Reason flag for disclosure forms.
''
'' Eileen S       22-Mar-2020      To Add Date Picker Admin access from and Admin access to 
''
'' Eileen S       29-Dec-2020      To disable Admin access from and Admin access to date 

'' Sibiyarasu S   23-Oct-2024      To check the count against the play type in Online Enrollment Info tab.
'' Gajendiran V


''==============================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services

Partial Class Groups_SetUpOnlineEnrollmentOptions
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_Plans As String
    Dim l_Benf As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "N"

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "Group_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.OnClientDropDownOpening = "Group_OnClientDropDownOpening"
        rcbGroup.OnClientKeyPressing = "rcbComboBox_OnClientKeyPressing"
        If Not Page.IsPostBack Then
            rcbGroup.Focus()
        End If
        edsSetUpOnlinePlans.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "SetUpOnlineEnrollModel")
        edsPlanOnlEnrInfo.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "SetUpOnlineEnrollModel")
        edsBenefitClasses.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "SetUpOnlineEnrollModel")
        edsPlnPayrollCycles.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "SetUpOnlineEnrollModel")

        If hfShowBenClass.Value = "SHOW_BEN" Then
            rwBenefitClass.VisibleOnPageLoad = True
            Dim ajaxSetting As New AjaxSetting
            ajaxSetting.AjaxControlID = "tb1Benefit"
            ajaxSetting.UpdatedControls.Add(New AjaxUpdatedControl("tb1Benefit", "ralpSetUpOnEnroll"))
            ramSetUpOnEnroll.AjaxSettings.Add(ajaxSetting)
        End If

        If Request("Context") = "View" Then
            rgStUpOnEnrPlans.MasterTableView.GetColumn("SetUpOnEnrPlansEdit").Display = False
            rgGrpBenefitClass.MasterTableView.GetColumn("GrpBenefClassEdit").Display = False
            rgGrpBenefitClass.MasterTableView.GetColumn("GrpBenfClassDelete").Display = False
        End If

        rdfOnlineEnrollInfo.IsItemInserted = False
    End Sub

    Protected Sub rgStUpOnEnrPlans_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgStUpOnEnrPlans.ItemCommand

        If e.CommandName = "RowClick" Then
            hfPlnID.Value = rgStUpOnEnrPlans.SelectedValue
            rdfOnlineEnrollInfo.Rebind()
            TryCast(ucOnlineEnrollBenefitClasses.FindControl("hfBenfClass"), HiddenField).Value = ""
            TryCast(ucOnlineEnrollBenefitClasses.FindControl("hfContripay"), HiddenField).Value = ""
            TryCast(ucOnlineEnrollBenefitClasses.FindControl("hfCvgPlnID"), HiddenField).Value = hfPlnID.Value
            If rdfOnlineEnrollInfo.Items.Count > 0 Then
                If rdfOnlineEnrollInfo.EditIndex > -1 Then
                    TryCast(ucOnlineEnrollBenefitClasses.FindControl("hfPlnOnlineInfoID"), HiddenField).Value = rdfOnlineEnrollInfo.DataKeyValues(rdfOnlineEnrollInfo.EditIndex)("PLN_ONLINE_INFO_ID")
                    TryCast(ucOnlineEnrollBenefitClasses.FindControl("rgPlnBenefClass"), RadGrid).Rebind()
                End If
            Else
                TryCast(ucOnlineEnrollBenefitClasses.FindControl("hfPlnOnlineInfoID"), HiddenField).Value = ""
            End If
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
                If e.Item.ItemIndex <> -1 Then
                    l_Plans = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PLN_ID").ToString
                End If
            End If

            If e.CommandName = "Edit" Then
                TryCast(ucOnlineEnrollBenefitClasses.FindControl("hfBenedt"), HiddenField).Value = "Y"
            End If

            If e.CommandName = "Cancel" Or e.CommandName = "Update" Then
                TryCast(ucOnlineEnrollBenefitClasses.FindControl("hfBenedt"), HiddenField).Value = "N"
            End If


        If e.CommandName = "ShowFilter" Then
            rgStUpOnEnrPlans.AllowFilteringByColumn = True
            rgStUpOnEnrPlans.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgStUpOnEnrPlans.AllowFilteringByColumn = False
            PlanClassClearFilter(rgStUpOnEnrPlans)
            rgStUpOnEnrPlans.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            rgStUpOnEnrPlans.MasterTableView.FilterExpression = ""
            PlanClassClearFilter(rgStUpOnEnrPlans)
            rgStUpOnEnrPlans.Rebind()
            rgStUpOnEnrPlans.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgStUpOnEnrPlans_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgStUpOnEnrPlans.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgStUpOnEnrPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            ''To hide edit and delete button  while editing
            If rgStUpOnEnrPlans.EditIndexes.Count > 0 Or rgStUpOnEnrPlans.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("SetUpOnEnrPlansEdit").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lblCmdItemTempl"), Label).Text = "Edit Plan Type : " + DataBinder.Eval(e.Item.DataItem, "PLAN_TYPES.PLN_TYP_CODE").ToString
                DirectCast(cmdItem.FindControl("lnkPlansLnkFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPlansClearFilter"), LinkButton).Visible = False
            End If

        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 42
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 43
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgStUpOnEnrPlans_PreRender(sender As Object, e As System.EventArgs) Handles rgStUpOnEnrPlans.PreRender
        If l_Plans = "" Then
            If rgStUpOnEnrPlans.Items.Count > 0 And rgStUpOnEnrPlans.EditIndexes.Count = 0 And Not rgStUpOnEnrPlans.MasterTableView.IsItemInserted And rgStUpOnEnrPlans.SelectedIndexes.Count = 0 Then
                rgStUpOnEnrPlans.Items(0).Selected = True
                rgStUpOnEnrPlans.SelectedIndexes.Add(0)
                rgStUpOnEnrPlans.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgStUpOnEnrPlans.MasterTableView.FindItemByKeyValue("PLN_ID", Convert.ToInt32(l_Plans)) IsNot Nothing Then
                rgStUpOnEnrPlans.MasterTableView.FindItemByKeyValue("PLN_ID", Convert.ToInt32(l_Plans)).Selected = True
            End If
        End If

        If rgStUpOnEnrPlans.AllowFilteringByColumn Then
            TryCast(rgStUpOnEnrPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlansLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgStUpOnEnrPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlansLnkFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgStUpOnEnrPlans.AllowFilteringByColumn Then
            TryCast(rgStUpOnEnrPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlansLnkFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgStUpOnEnrPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlansLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgStUpOnEnrPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlansClearFilter"), LinkButton).Visible = False
        End If

        If rgStUpOnEnrPlans.EditIndexes.Count > 0 Then
            rgStUpOnEnrPlans.EditItems(0).Selected = True
            rgStUpOnEnrPlans.EditItems(0).FireCommandEvent("RowClick", "")
        End If

        If rgStUpOnEnrPlans.EditIndexes.Count = 1 Or rgStUpOnEnrPlans.MasterTableView.IsItemInserted Then
            rgStUpOnEnrPlans.ClientSettings.Selecting.AllowRowSelect = False
            rgStUpOnEnrPlans.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgStUpOnEnrPlans.ClientSettings.Selecting.AllowRowSelect = True
            rgStUpOnEnrPlans.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If rgStUpOnEnrPlans.MasterTableView.Items.Count = 0 Then
            If rtsOnlineEnrollInfo.SelectedTab.Value = "ENROLLINFO" Then
                hfPlnID.Value = ""
                rdfOnlineEnrollInfo.Rebind()
            Else
                hfPlnID.Value = rgStUpOnEnrPlans.SelectedValue
                TryCast(ucOnlineEnrollBenefitClasses.FindControl("hfCvgPlnID"), HiddenField).Value = hfPlnID.Value
                rdfOnlineEnrollInfo.Rebind()
                TryCast(ucOnlineEnrollBenefitClasses.FindControl("rgPlnBenefClass"), RadGrid).Rebind()
                TryCast(ucOnlineEnrollBenefitClasses.FindControl("rgContriPerPayroll"), RadGrid).Rebind()
            End If
        End If

    End Sub

    Protected Sub rgStUpOnEnrPlans_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgStUpOnEnrPlans.ItemUpdated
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

    Protected Sub rdfOnlineEnrollInfo_ItemDataBound(sender As Object, e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfOnlineEnrollInfo.ItemDataBound
        If rdfOnlineEnrollInfo.Items.Count > 0 Then
            If rdfOnlineEnrollInfo.EditIndex > -1 Then
                TryCast(ucOnlineEnrollBenefitClasses.FindControl("hfPlnOnlineInfoID"), HiddenField).Value = rdfOnlineEnrollInfo.DataKeyValues(rdfOnlineEnrollInfo.EditIndex)("PLN_ONLINE_INFO_ID")
            End If
        End If
    End Sub

    Protected Sub rdfOnlineEnrollInfo_ItemCommand(sender As Object, e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfOnlineEnrollInfo.ItemCommand
        If e.CommandName = "PerformInsert" Then
            Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand
            Dim retVal As Int64
            Dim plantype As String = ""
            Dim query As String = ""
            plantype = rgStUpOnEnrPlans.MasterTableView.DataKeyValues(rgStUpOnEnrPlans.SelectedItems(0).ItemIndex)("PLAN_TYPES.PLN_TYP_CODE")
            Dim edititem As RadDataFormEditableItem = DirectCast(e.DataFormItem, RadDataFormEditableItem)
            Try
                con.Open()
                query = " SELECT COUNT(*) FROM plan_online_enroll_info WHERE PLN_ID = :PLN_ID "
                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("PLN_ID", OracleType.Number, 10).Value = Convert.ToInt64(hfPlnID.Value)
                retVal = cmd.ExecuteScalar
                If retVal = 0 Then
                    edsPlanOnlEnrInfo.InsertParameters("PLN_ID").DefaultValue = hfPlnID.Value
                    If Not TryCast(e.DataFormItem.FindControl("cbInsShwEEContri"), CheckBox) Is Nothing Then
                        edsPlanOnlEnrInfo.InsertParameters("SHOW_EE_CONTRIB_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("cbInsShwEEContri"), CheckBox).Checked, "Y", "N")
                    End If

                    If Not TryCast(e.DataFormItem.FindControl("cbInsShwERContri"), CheckBox) Is Nothing Then
                        edsPlanOnlEnrInfo.InsertParameters("SHOW_ER_CONTRIB_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("cbInsShwERContri"), CheckBox).Checked, "Y", "N")
                    End If
                    If Not TryCast(e.DataFormItem.FindControl("cbInsWaiveReason"), CheckBox) Is Nothing Then
                        edsPlanOnlEnrInfo.InsertParameters("WAIVE_REASON_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("cbInsWaiveReason"), CheckBox).Checked, "Y", "N")
                    End If
                    If Not TryCast(e.DataFormItem.FindControl("cbInsWaiveReasons"), CheckBox) Is Nothing Then
                        edsPlanOnlEnrInfo.InsertParameters("WAIVE_REASONS_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("cbInsWaiveReasons"), CheckBox).Checked, "Y", "N")
                    End If
                    If Not TryCast(e.DataFormItem.FindControl("cbInsAutoEnroll"), CheckBox) Is Nothing Then
                        edsPlanOnlEnrInfo.InsertParameters("AUTO_ENROLL_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("cbInsAutoEnroll"), CheckBox).Checked, "Y", "N")
                    End If

                    If Not TryCast(e.DataFormItem.FindControl("cbInsRequiredBeneficiary"), CheckBox) Is Nothing Then
                        edsPlanOnlEnrInfo.InsertParameters("REQ_BENEFICIARY_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("cbInsRequiredBeneficiary"), CheckBox).Checked, "Y", "N")
                    End If

                    If Not TryCast(e.DataFormItem.FindControl("cbInsAllowCoverageElection"), CheckBox) Is Nothing Then
                        edsPlanOnlEnrInfo.InsertParameters("ALLOW_CVG_ELECT_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("cbInsAllowCoverageElection"), CheckBox).Checked, "Y", "N")

                    End If
                Else
                    e.Canceled = True
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Already Record Exist for the Plan:" + plantype)

                End If


            Catch ex As Exception
                retVal = ex.Message.ToString.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try




        ElseIf e.CommandName = "Update" Then
            If Not TryCast(e.DataFormItem.FindControl("cbEditShwEEContri"), CheckBox) Is Nothing Then
                edsPlanOnlEnrInfo.UpdateParameters("SHOW_EE_CONTRIB_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("cbEditShwEEContri"), CheckBox).Checked, "Y", "N")
            End If

            If Not TryCast(e.DataFormItem.FindControl("cbEditShwERContri"), CheckBox) Is Nothing Then
                edsPlanOnlEnrInfo.UpdateParameters("SHOW_ER_CONTRIB_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("cbEditShwERContri"), CheckBox).Checked, "Y", "N")
            End If
            If Not TryCast(e.DataFormItem.FindControl("cbEditWaiveReason"), CheckBox) Is Nothing Then
                edsPlanOnlEnrInfo.UpdateParameters("WAIVE_REASON_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("cbEditWaiveReason"), CheckBox).Checked, "Y", "N")
            End If

            If Not TryCast(e.DataFormItem.FindControl("cbEditWaiveReasons"), CheckBox) Is Nothing Then
                edsPlanOnlEnrInfo.UpdateParameters("WAIVE_REASON_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("cbEditWaiveReason"), CheckBox).Checked, "Y", "N")
            End If

            If Not TryCast(e.DataFormItem.FindControl("cbEditAutoEnroll"), CheckBox) Is Nothing Then
                edsPlanOnlEnrInfo.UpdateParameters("AUTO_ENROLL_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("cbEditAutoEnroll"), CheckBox).Checked, "Y", "N")
            End If

            If Not TryCast(e.DataFormItem.FindControl("cbEditRequiredBeneficiary"), CheckBox) Is Nothing Then
                edsPlanOnlEnrInfo.UpdateParameters("REQ_BENEFICIARY_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("cbEditRequiredBeneficiary"), CheckBox).Checked, "Y", "N")
            End If
            If Not TryCast(e.DataFormItem.FindControl("cbEditAllowCoverageElection"), CheckBox) Is Nothing Then
                edsPlanOnlEnrInfo.UpdateParameters("ALLOW_CVG_ELECT_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("cbEditAllowCoverageElection"), CheckBox).Checked, "Y", "N")
            End If
        End If

    End Sub

    Protected Sub rdfOnlineEnrollInfo_ItemCreated(sender As Object, e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfOnlineEnrollInfo.ItemCreated
        If Request("Context") = "View" Then
            If TypeOf e.Item Is RadDataFormEmptyDataItem Then
                TryCast(DirectCast(e.Item, RadDataFormEmptyDataItem).FindControl("imgEmpNewEmp"), ImageButton).Visible = False
            End If

            If TypeOf e.Item Is RadDataFormEditableItem Then
                Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)
                TryCast(edititem.FindControl("imgbtnSave"), ImageButton).Visible = False
                If Not TryCast(edititem.FindControl("imgbtnCancel"), ImageButton) Is Nothing Then
                    TryCast(edititem.FindControl("imgbtnCancel"), ImageButton).Visible = False
                Else
                    TryCast(edititem.FindControl("imgbtnDelete"), ImageButton).Visible = False

                End If
            End If
        End If

    End Sub

    Protected Sub rdfOnlineEnrollInfo_ItemInserted(sender As Object, e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfOnlineEnrollInfo.ItemInserted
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

    Protected Sub rdfOnlineEnrollInfo_ItemUpdated(sender As Object, e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfOnlineEnrollInfo.ItemUpdated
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

    Protected Sub rdfOnlineEnrollInfo_ItemDeleted(sender As Object, e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfOnlineEnrollInfo.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rdfOnlineEnrollInfo_PreRender(sender As Object, e As System.EventArgs) Handles rdfOnlineEnrollInfo.PreRender
        If rdfOnlineEnrollInfo.Items.Count > 0 Then
            rdfOnlineEnrollInfo.Items(0).FireCommandEvent("Edit", "")
            'rdfOnlineEnrollInfo.Rebind()
            Dim plnTypeCode As String
            If rgStUpOnEnrPlans.EditIndexes.Count > 0 Then
                plnTypeCode = TryCast(rgStUpOnEnrPlans.MasterTableView.GetSelectedItems(0).FindControl("lblStUpOnEnrPlnType"), Label).Text
            Else
                plnTypeCode = TryCast(rgStUpOnEnrPlans.MasterTableView.GetSelectedItems(0).FindControl("lblSetPlanTypes"), Label).Text
            End If
            'Commented By Kavitha S On 29-Oct-2019
            'If TryCast(rdfOnlineEnrollInfo.Items(0).FindControl("cbEditAutoEnroll"), CheckBox).Checked And (plnTypeCode = "LIFE" Or plnTypeCode = "ADD") Then
            '    TryCast(rdfOnlineEnrollInfo.Items(0).FindControl("tdEditRequiredBeneficiary"), HtmlTableCell).Style.Add("display", "")
            'Else
            '    TryCast(rdfOnlineEnrollInfo.Items(0).FindControl("tdEditRequiredBeneficiary"), HtmlTableCell).Style.Add("display", "none")
            'End If
            hfPlnID.Value = rgStUpOnEnrPlans.SelectedValue
                TryCast(ucOnlineEnrollBenefitClasses.FindControl("hfCvgPlnID"), HiddenField).Value = hfPlnID.Value
                TryCast(ucOnlineEnrollBenefitClasses.FindControl("hfPlnOnlineInfoID"), HiddenField).Value = rdfOnlineEnrollInfo.DataKeyValues(rdfOnlineEnrollInfo.EditIndex)("PLN_ONLINE_INFO_ID")
                TryCast(ucOnlineEnrollBenefitClasses.FindControl("rgPlnBenefClass"), RadGrid).Rebind()
            Else
                TryCast(ucOnlineEnrollBenefitClasses.FindControl("hfPlnOnlineInfoID"), HiddenField).Value = ""
            TryCast(ucOnlineEnrollBenefitClasses.FindControl("rgPlnBenefClass"), RadGrid).Rebind()
            hfPlnID.Value = rgStUpOnEnrPlans.SelectedValue
            TryCast(ucOnlineEnrollBenefitClasses.FindControl("hfCvgPlnID"), HiddenField).Value = hfPlnID.Value
            rdfOnlineEnrollInfo.Rebind()
        End If
    End Sub

    Protected Sub rgGrpBenefitClass_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGrpBenefitClass.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgGrpBenefitClass.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgGrpBenefitClass.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Benf = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("BEN_CLS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Benf = ""
        End If

    End Sub

    Protected Sub rgGrpBenefitClass_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgGrpBenefitClass.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgGrpBenefitClass.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            ''To hide edit and delete button  while editing
            If rgGrpBenefitClass.EditIndexes.Count > 0 Or rgGrpBenefitClass.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("GrpBenefClassEdit").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("GrpBenfClassDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Benefit Classes : " + DataBinder.Eval(e.Item.DataItem, "BEN_CLASS_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Benefit Classes"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If


        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgGrpBenefitClass.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbBenefitCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 24
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 25
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgGrpBenefitClass.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbBenefitCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 24
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 25
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgGrpBenefitClass, "Benefit Class")
        End If

    End Sub

    Protected Sub rgGrpBenefitClass_PreRender(sender As Object, e As System.EventArgs) Handles rgGrpBenefitClass.PreRender

        If l_Benf = "" Then
            If rgGrpBenefitClass.MasterTableView.Items.Count <> 0 And rgGrpBenefitClass.MasterTableView.IsItemInserted <> True Then
                rgGrpBenefitClass.SelectedIndexes.Add(0)
                rgGrpBenefitClass.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgGrpBenefitClass.MasterTableView.FindItemByKeyValue("BEN_CLS_ID", Convert.ToInt32(l_Benf)) IsNot Nothing Then
                rgGrpBenefitClass.MasterTableView.FindItemByKeyValue("BEN_CLS_ID", Convert.ToInt32(l_Benf)).Selected = True
            End If
        End If

    End Sub

    Protected Sub rgGrpBenefitClass_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgGrpBenefitClass.ItemInserted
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

    Protected Sub rgGrpBenefitClass_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgGrpBenefitClass.ItemUpdated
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

    Protected Sub rgGrpBenefitClass_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgGrpBenefitClass.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsBenefitClasses_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBenefitClasses.Inserted
        If e.Exception Is Nothing Then
            l_Benf = TryCast(e.Entity, SetUpOnlineEnrollModel.BENEFIT_CLASSES).BEN_CLS_ID
        End If
    End Sub

    Protected Sub edsBenefitClasses_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBenefitClasses.Updated
        If e.Exception Is Nothing Then
            l_Benf = TryCast(e.Entity, SetUpOnlineEnrollModel.BENEFIT_CLASSES).BEN_CLS_ID
        End If
    End Sub

    Protected Sub edsSetUpOnlinePlans_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSetUpOnlinePlans.Selecting
        If hfGrpID.Value <> "" Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it.GRP_ID=" + hfGrpID.Value
            If rgStUpOnEnrPlans.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgStUpOnEnrPlans, e.DataSource.Where).ToUpper
            End If
        Else
            e.DataSource.Where += "it.GRP_ID=0"
        End If
    End Sub

    Protected Sub edsSetUpOnlinePlans_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSetUpOnlinePlans.Updated
        If e.Exception Is Nothing Then
            l_Plans = TryCast(e.Entity, SetUpOnlineEnrollModel.PLANS).PLN_ID
        End If
    End Sub

    Protected Sub edsSetUpOnlinePlans_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsSetUpOnlinePlans.Updating
        Dim l_StUpOnEnrPlanDesc = TryCast(e.Entity, SetUpOnlineEnrollModel.PLANS)
        If Not l_StUpOnEnrPlanDesc Is Nothing Then
            If Not l_StUpOnEnrPlanDesc.PORTAL_DESCRIPTION Is Nothing Then
                l_StUpOnEnrPlanDesc.PORTAL_DESCRIPTION = l_StUpOnEnrPlanDesc.PORTAL_DESCRIPTION.Trim
            End If
        End If
    End Sub

    Protected Sub edsPlanOnlEnrInfo_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPlanOnlEnrInfo.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.PLN_ID=" & If(hfPlnID.Value = "", "0", hfPlnID.Value)
    End Sub

    Protected Sub edsBenefitClasses_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBenefitClasses.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.GRP_ID=" & If(hfGrpID.Value = "", "0", hfGrpID.Value)
    End Sub

    Protected Sub btnGrpSel_Click(sender As Object, e As System.EventArgs) Handles btnGrpSel.Click
        rgStUpOnEnrPlans.Rebind()
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
        Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        lnkinsBtn.Text = heading
        lnkinsBtn.OnClientClick = "return false"
        lnkinsBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub PlanClassClearFilter(ByVal filtergrid As RadGrid)
        For Each BenfClas As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf BenfClas Is GridColumn Then
                Dim BenfClass As GridColumn = TryCast(BenfClas, GridColumn)
                BenfClass.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender

        If rgStUpOnEnrPlans.MasterTableView.GetColumn("PLAN_TYPES.PLN_TYP_CODE").CurrentFilterValue = "" Then
            rgStUpOnEnrPlans.MasterTableView.GetColumn("PLAN_TYPES.PLN_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStUpOnEnrPlans.MasterTableView.GetColumn("PLN_NUM").CurrentFilterValue = "" Then
            rgStUpOnEnrPlans.MasterTableView.GetColumn("PLN_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStUpOnEnrPlans.MasterTableView.GetColumn("PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE").CurrentFilterValue = "" Then
            rgStUpOnEnrPlans.MasterTableView.GetColumn("PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStUpOnEnrPlans.MasterTableView.GetColumn("EffDate").CurrentFilterValue = "" Then
            rgStUpOnEnrPlans.MasterTableView.GetColumn("EffDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgStUpOnEnrPlans.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgStUpOnEnrPlans.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgStUpOnEnrPlans.MasterTableView.GetColumn("PORTAL_DESCRIPTION").CurrentFilterValue = "" Then
            rgStUpOnEnrPlans.MasterTableView.GetColumn("PORTAL_DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStUpOnEnrPlans.MasterTableView.GetColumn("RATE_SCHEDULE_TYPE").CurrentFilterValue = "" Then
            rgStUpOnEnrPlans.MasterTableView.GetColumn("RATE_SCHEDULE_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStUpOnEnrPlans.MasterTableView.GetColumn("SALARY_REQUIRED_FLAG").CurrentFilterValue = "" Then
            rgStUpOnEnrPlans.MasterTableView.GetColumn("SALARY_REQUIRED_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgStUpOnEnrPlans.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgStUpOnEnrPlans.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rtsOnlineEnrollInfo_TabClick(sender As Object, e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsOnlineEnrollInfo.TabClick
        If rtsOnlineEnrollInfo.SelectedTab.Value = "ENROLLINFO" Then
            rdfOnlineEnrollInfo.Rebind()
        Else
            TryCast(ucOnlineEnrollBenefitClasses.FindControl("rgPlnBenefClass"), RadGrid).Rebind()
            TryCast(ucOnlineEnrollBenefitClasses.FindControl("rgContriPerPayroll"), RadGrid).Rebind()
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCoverage(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        query = " SELECT " & _
                    " pct.pln_cvg_id " & _
                    " ,ct.cvg_typ_code " & _
                " FROM " & _
                    " plan_coverage_types   pct " & _
                    " JOIN coverage_types ct ON (ct.cvg_typ_id=pct.cvg_typ_id) " & _
                " WHERE " & _
                    " pct.pln_id=" & context("pln_id") & _
                " ORDER BY " & _
                    " ct.cvg_typ_code "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daCoverage As New OracleDataAdapter(cmd)
        Dim dtCoverage As New DataTable()

        Try
            con.Open()
            daCoverage.Fill(dtCoverage)
            For Each dtRow As DataRow In dtCoverage.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("cvg_typ_code").ToString()
                itemData.Value = dtRow("pln_cvg_id").ToString()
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
            dtCoverage.Dispose()
            daCoverage.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function
End Class
