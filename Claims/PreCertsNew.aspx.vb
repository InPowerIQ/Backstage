'=====================================================================================
'' Purpose : Setup the PerCerts .

''   Who                    When                What  
'' ----------            -----------           -------
''  Santhi             20-Dec-2016           Initial
'=====================================================================================
Imports Telerik
Imports Telerik.Web.UI
Imports System.Globalization
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Partial Class Claims_PreCertsNew
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim DiagID, ProcID As String


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsPreCerts.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimPrecertModel")
        edsAccDiagnosis.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimPrecertModel")
        edsProcedureCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimPrecertModel")
        sdsPrecertsNew.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
        TryCast(ucPartySearch.FindControl("hfShowAllParty"), HiddenField).Value = "Y"
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        ''Diagnosis
        If rgDiagnosis.MasterTableView.GetColumn("DIAGNOSIS_CODES.ICD_TYPE").CurrentFilterValue = "" Then
            rgDiagnosis.MasterTableView.GetColumn("DIAGNOSIS_CODES.ICD_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDiagnosis.MasterTableView.GetColumn("DIAGNOSIS_CODES.DX_CODE").CurrentFilterValue = "" Then
            rgDiagnosis.MasterTableView.GetColumn("DIAGNOSIS_CODES.DX_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDiagnosis.MasterTableView.GetColumn("DIAGNOSIS_CODES.DESCRIPTION").CurrentFilterValue = "" Then
            rgDiagnosis.MasterTableView.GetColumn("DIAGNOSIS_CODES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        ''Procedure Codes
        If rgProcedure.MasterTableView.GetColumn("PROCEDURE_CODES.PRC_CODE").CurrentFilterValue = "" Then
            rgProcedure.MasterTableView.GetColumn("PROCEDURE_CODES.PRC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgProcedure.MasterTableView.GetColumn("PROCEDURE_CODES.DESCRIPTION").CurrentFilterValue = "" Then
            rgProcedure.MasterTableView.GetColumn("PROCEDURE_CODES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    ''rdfPrecerts-Begin
    Protected Sub rdpPrecertDate_OnLoad(ByVal sender As Object, ByVal e As System.EventArgs)
        If Page.IsPostBack = False Then
            sender.SelectedDate = DateAndTime.Now.Date
        End If
    End Sub

    Protected Sub rdfPreCerts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfPreCerts.ItemCommand


        If e.CommandName = "PerformInsert" Then
            Dim cbNoAuthorization As CheckBox = TryCast(e.DataFormItem.FindControl("cbNoAuthorization"), CheckBox)
            Dim cbLateAuthorization As CheckBox = TryCast(e.DataFormItem.FindControl("cbLateAuthorization"), CheckBox)
            Dim cbSameDayAdmission As CheckBox = TryCast(e.DataFormItem.FindControl("cbSameDayAdmission"), CheckBox)
            Dim cbSSORequired As CheckBox = TryCast(e.DataFormItem.FindControl("cbSSORequired"), CheckBox)
            edsPreCerts.InsertParameters("NO_AUTH_FLAG").DefaultValue = IIf(cbNoAuthorization.Checked = True, "Y", "N")
            edsPreCerts.InsertParameters("LATE_AUTH_FLAG").DefaultValue = IIf(cbLateAuthorization.Checked = True, "Y", "N")
            edsPreCerts.InsertParameters("SAME_DAY_ADMISSION_FLAG").DefaultValue = IIf(cbSameDayAdmission.Checked = True, "Y", "N")
            edsPreCerts.InsertParameters("SSO_REQUIRED_FLAG").DefaultValue = IIf(cbSSORequired.Checked = True, "Y", "N")
            edsPreCerts.InsertParameters("PATIENT_PTY_ID").DefaultValue = hfPatientPtyID.Value

        ElseIf e.CommandName = "Update" Then
            Dim cbNoAuthorization As CheckBox = TryCast(e.DataFormItem.FindControl("cbNoAuthorization"), CheckBox)
            Dim cbLateAuthorization As CheckBox = TryCast(e.DataFormItem.FindControl("cbLateAuthorization"), CheckBox)
            Dim cbSameDayAdmission As CheckBox = TryCast(e.DataFormItem.FindControl("cbSameDayAdmission"), CheckBox)
            Dim cbSSORequired As CheckBox = TryCast(e.DataFormItem.FindControl("cbSSORequired"), CheckBox)
            edsPreCerts.UpdateParameters("NO_AUTH_FLAG").DefaultValue = IIf(cbNoAuthorization.Checked = True, "Y", "N")
            edsPreCerts.UpdateParameters("LATE_AUTH_FLAG").DefaultValue = IIf(cbLateAuthorization.Checked = True, "Y", "N")
            edsPreCerts.UpdateParameters("SAME_DAY_ADMISSION_FLAG").DefaultValue = IIf(cbSameDayAdmission.Checked = True, "Y", "N")
            edsPreCerts.UpdateParameters("SSO_REQUIRED_FLAG").DefaultValue = IIf(cbSSORequired.Checked = True, "Y", "N")
        End If

        If e.CommandName = "InitInsert" Then
            hfPrecertID.Value = ""
            rgDiagnosis.Rebind()
            rgProcedure.Rebind()
            rdfPreCerts.IsItemInserted = True
            rdfPreCerts.Rebind()
        End If

    End Sub

    Protected Sub rdfPreCerts_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfPreCerts.ItemCreated

        If hfSSN.Value <> "" Then
            If TypeOf e.Item Is RadDataFormEditableItem Then
                Dim editItem As RadDataFormEditableItem = TryCast(e.Item, RadDataFormEditableItem)
                DirectCast(editItem.FindControl("rdpPrecertDate"), RadDatePicker).Focus()
            End If
        End If

        If TypeOf e.Item Is RadDataFormInsertItem Then
            Dim InsertItem As RadDataFormInsertItem = TryCast(e.Item, RadDataFormInsertItem)

            Dim rdpPrecertDate As RadDatePicker = TryCast(InsertItem.FindControl("rdpPrecertDate"), RadDatePicker)
            rdpPrecertDate.SelectedDate = Date.Today

            Dim rtbEstimatedCost As RadNumericTextBox = TryCast(InsertItem.FindControl("rtbEstimatedCost"), RadNumericTextBox)
            rtbEstimatedCost.Value = "0.00"

            DirectCast(InsertItem.FindControl("rcbPatientSSN"), RadComboBox).TabIndex = "1"
            DirectCast(InsertItem.FindControl("rcbPatientSSN"), RadComboBox).Focus()
            DirectCast(InsertItem.FindControl("rdpPrecertDate"), RadDatePicker).SelectedDate = DateAndTime.Now.Date
        End If
    End Sub

    Protected Sub rdfPreCerts_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfPreCerts.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rdfPreCerts_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfPreCerts.ItemInserted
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

    Protected Sub rdfPreCerts_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfPreCerts.ItemUpdated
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

    Protected Sub rdfPreCerts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfPreCerts.PreRender
        If rdfPreCerts.Items.Count > 0 Then
            rdfPreCerts.Items(0).FireCommandEvent("Edit", "")
        Else
            rdfPreCerts.IsItemInserted = True
        End If
        rdfPreCerts.Rebind()
    End Sub

    Protected Sub edsPreCerts_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPreCerts.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsPreCerts_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPreCerts.Inserted
        If e.Exception Is Nothing Then
            hfPrecertID.Value = TryCast(e.Entity, ClaimPrecertModel.PRE_CERTS).PRE_CERT_ID
        End If
    End Sub

    Protected Sub edsPreCerts_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPreCerts.Inserting
        TryCast(e.Entity, ClaimPrecertModel.PRE_CERTS).PRE_CERT_CODE = hfPrecertID.Value
    End Sub

    Protected Sub edsPreCerts_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPreCerts.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        e.DataSource.Where += "it.PRE_CERT_ID=" & If(hfPrecertID.Value = "", "0", hfPrecertID.Value)
    End Sub

    Protected Sub btnSelPerCert_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSelPerCert.Click
        rdfPreCerts.IsItemInserted = False
        rdfPreCerts.Rebind()
        rgDiagnosis.Rebind()
        rgProcedure.Rebind()
    End Sub

    ''rdfPrecerts-End

    ''Diagnosis-Begin

    Protected Sub edsAccDiagnosis_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAccDiagnosis.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            DiagID = DirectCast(e.Entity, ClaimPrecertModel.PRE_CERT_DIAGNOSIS).PRE_DX_ID
        End If
    End Sub

    Protected Sub edsAccDiagnosis_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsAccDiagnosis.Updating
        If TryCast(e.Entity, ClaimPrecertModel.PRE_CERT_DIAGNOSIS) IsNot Nothing Then
            TryCast(e.Entity, ClaimPrecertModel.PRE_CERT_DIAGNOSIS).PRE_CERT_ID = hfPrecertID.Value
        End If
    End Sub

    Protected Sub edsAccDiagnosis_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsAccDiagnosis.Inserting
        If TryCast(e.Entity, ClaimPrecertModel.PRE_CERT_DIAGNOSIS) IsNot Nothing Then
            TryCast(e.Entity, ClaimPrecertModel.PRE_CERT_DIAGNOSIS).PRE_CERT_ID = hfPrecertID.Value
        End If
    End Sub

    Protected Sub edsAccDiagnosis_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAccDiagnosis.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        '' Filter Case sensitive changes
        If rgDiagnosis.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgDiagnosis, e.DataSource.Where).ToUpper
        End If

        e.DataSource.Where += "it.PRE_CERT_ID = " & If(hfPrecertID.Value = "", "0", hfPrecertID.Value)
    End Sub

    Protected Sub edsAccDiagnosis_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAccDiagnosis.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            DiagID = DirectCast(e.Entity, ClaimPrecertModel.PRE_CERT_DIAGNOSIS).PRE_DX_ID
        End If
    End Sub

    Protected Sub edsAccDiagnosis_Deleted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAccDiagnosis.Deleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgDiagnosis_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDiagnosis.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                DiagID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PRE_DX_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            DiagID = ""
        End If
        If e.CommandName = "RowClick" Then
            DiagID = ""
        End If

        ''While init insert filter need to off
        If e.CommandName = "InitInsert" Then
            rgDiagnosis.AllowFilteringByColumn = False
            ClearFilterExpression(rgDiagnosis)
            rgDiagnosis.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "PerformInsert" Then
            edsAccDiagnosis.InsertParameters("DX_ID").DefaultValue = hfDxID.Value
        ElseIf e.CommandName = "Update" Then
            edsAccDiagnosis.UpdateParameters("DX_ID").DefaultValue = hfDxID.Value
        End If



        If e.CommandName = "ShowFilter" Then
            rgDiagnosis.AllowFilteringByColumn = True
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgDiagnosis.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgDiagnosis.AllowFilteringByColumn = False
            ClearFilterExpression(rgDiagnosis)
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgDiagnosis.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgDiagnosis)
            rgDiagnosis.Rebind()
            rgDiagnosis.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgDiagnosis.Rebind()
        End If

    End Sub

    Protected Sub rgDiagnosis_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgDiagnosis.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then

            Dim cmdItem As GridCommandItem = DirectCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then

                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If


            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Diagnosis Code : " + DataBinder.Eval(e.Item.DataItem, "DIAGNOSIS_CODES.DX_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgDiagnosis.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbIcdType As RadComboBox = TryCast(edititem("DIAGNOSIS_CODES.ICD_TYPE").FindControl("rcbIcdType"), RadComboBox)
                    rcbIcdType.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 102
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 103
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgDiagnosis.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbDxCode As RadComboBox = TryCast(edititem("DIAGNOSIS_CODES.DX_CODE").FindControl("rcbDxCode"), RadComboBox)
                    rcbDxCode.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 102
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 103
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If

    End Sub

    Protected Sub rgDiagnosis_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgDiagnosis.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgDiagnosis_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgDiagnosis.ItemInserted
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

    Protected Sub rgDiagnosis_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgDiagnosis.ItemUpdated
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

    Protected Sub rgDiagnosis_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDiagnosis.PreRender
        If DiagID = "" Then
            If rgDiagnosis.Items.Count > 0 And rgDiagnosis.EditIndexes.Count = 0 And Not rgDiagnosis.MasterTableView.IsItemInserted And rgDiagnosis.SelectedIndexes.Count = 0 Then
                rgDiagnosis.Items(0).Selected = True
                rgDiagnosis.SelectedIndexes.Add(0)
                rgDiagnosis.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgDiagnosis.MasterTableView.FindItemByKeyValue("PRE_DX_ID", Convert.ToInt32(DiagID)) IsNot Nothing Then
                rgDiagnosis.MasterTableView.FindItemByKeyValue("PRE_DX_ID", Convert.ToInt32(DiagID)).Selected = True
            End If
        End If

        If rgDiagnosis.AllowFilteringByColumn Then
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgDiagnosis.AllowFilteringByColumn Then
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If rgDiagnosis.EditIndexes.Count = 1 Or rgDiagnosis.MasterTableView.IsItemInserted Then
            rgDiagnosis.ClientSettings.Selecting.AllowRowSelect = False
            rgDiagnosis.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgDiagnosis.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub


    ''Diagnosis-End

    ''Procedure-Begin
    Protected Sub edsProcedureCodes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProcedureCodes.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            ProcID = DirectCast(e.Entity, ClaimPrecertModel.PRE_CERT_PROC_CODES).PRE_PRC_ID
        End If
    End Sub

    Protected Sub edsProcedureCodes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsProcedureCodes.Inserting
        If TryCast(e.Entity, ClaimPrecertModel.PRE_CERT_PROC_CODES) IsNot Nothing Then
            TryCast(e.Entity, ClaimPrecertModel.PRE_CERT_PROC_CODES).PRE_CERT_ID = hfPrecertID.Value
        End If
    End Sub

    Protected Sub edsProcedureCodes_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsProcedureCodes.Updating
        If TryCast(e.Entity, ClaimPrecertModel.PRE_CERT_PROC_CODES) IsNot Nothing Then
            TryCast(e.Entity, ClaimPrecertModel.PRE_CERT_PROC_CODES).PRE_CERT_ID = hfPrecertID.Value
        End If
    End Sub

    Protected Sub edsProcedureCodes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProcedureCodes.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            ProcID = DirectCast(e.Entity, ClaimPrecertModel.PRE_CERT_PROC_CODES).PRE_PRC_ID
        End If
    End Sub

    Protected Sub edsProcedureCodes_Deleted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProcedureCodes.Deleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsProcedureCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsProcedureCodes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        '' Filter Case sensitive changes
        If rgProcedure.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgProcedure, e.DataSource.Where).ToUpper
        End If

        e.DataSource.Where += "it.PRE_CERT_ID =" & If(hfPrecertID.Value = "", "0", hfPrecertID.Value)
    End Sub

    Protected Sub rgProcedure_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgProcedure.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                ProcID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PRE_PRC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ProcID = ""
        End If
        If e.CommandName = "RowClick" Then
            ProcID = ""
        End If

        If e.CommandName = "PerformInsert" Then
            edsProcedureCodes.InsertParameters("PRC_ID").DefaultValue = hfPrcID.Value
        ElseIf e.CommandName = "Update" Then
            edsProcedureCodes.UpdateParameters("PRC_ID").DefaultValue = hfPrcID.Value
        End If

        ''While init insert filter need to off
        If e.CommandName = "InitInsert" Then
            rgProcedure.AllowFilteringByColumn = False
            ClearFilterExpression(rgProcedure)
            rgProcedure.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgProcedure.AllowFilteringByColumn = True
            TryCast(rgProcedure.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgProcedure.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgProcedure.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgProcedure.AllowFilteringByColumn = False
            ClearFilterExpression(rgProcedure)
            TryCast(rgProcedure.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgProcedure.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgProcedure.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgProcedure)
            rgProcedure.Rebind()
            rgProcedure.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgDiagnosis.Rebind()
        End If

    End Sub

    Protected Sub rgProcedure_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgProcedure.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim cmdItem As GridCommandItem = DirectCast(rgProcedure.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Procedure Code : " + DataBinder.Eval(e.Item.DataItem, "PROCEDURE_CODES.PRC_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then

                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgProcedure.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbPrcCode As RadComboBox = TryCast(edititem("PROCEDURE_CODES.PRC_CODE").FindControl("rcbPrcCode"), RadComboBox)
                    rcbPrcCode.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 107
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 108
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgProcedure.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbPrcCode As RadComboBox = TryCast(edititem("PROCEDURE_CODES.PRC_CODE").FindControl("rcbPrcCode"), RadComboBox)
                    rcbPrcCode.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 107
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 108
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If
    End Sub

    Protected Sub rgProcedure_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgProcedure.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgProcedure_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgProcedure.ItemInserted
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

    Protected Sub rgProcedure_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgProcedure.ItemUpdated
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

    Protected Sub rgProcedure_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgProcedure.PreRender

        If ProcID = "" Then
            If rgProcedure.Items.Count > 0 And rgProcedure.EditIndexes.Count = 0 And Not rgProcedure.MasterTableView.IsItemInserted And rgProcedure.SelectedIndexes.Count = 0 Then
                rgProcedure.Items(0).Selected = True
                rgProcedure.SelectedIndexes.Add(0)
                rgProcedure.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgProcedure.MasterTableView.FindItemByKeyValue("PRE_PRC_ID", Convert.ToInt32(ProcID)) IsNot Nothing Then
                rgProcedure.MasterTableView.FindItemByKeyValue("PRE_PRC_ID", Convert.ToInt32(ProcID)).Selected = True
            End If
        End If

        If rgProcedure.AllowFilteringByColumn Then
            TryCast(rgProcedure.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgProcedure.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgProcedure.AllowFilteringByColumn Then
            TryCast(rgProcedure.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgProcedure.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgProcedure.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    ''Procedure-End

    Protected Sub ClearFilterExpression(ByVal filtergrid As RadGrid)
        For Each Precert As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Precert Is GridBoundColumn Then
                Dim PrecertClm As GridBoundColumn = TryCast(Precert, GridBoundColumn)
                PrecertClm.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rgInsideGrid_OnDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs)
        If TypeOf e.Item Is GridDataItem Then
            Dim cbSelect As CheckBox = TryCast(e.Item.FindControl("cbSelect"), CheckBox)
            cbSelect.Attributes.Add("onclick", String.Format("javascript: return cbSelect_onclick(this,'{0}');", e.Item.ItemIndex))
        End If
    End Sub

    Protected Sub rcbHospital_OnItemsRequested(sender As Object, e As Telerik.Web.UI.RadComboBoxItemsRequestedEventArgs)
        Dim rgInsideGrid As RadGrid = sender.items(0).findcontrol("rgInsideGrid")
        If e.Text <> "" Or e.Text.Length > 2 Then
            sdsPrecertsNew.SelectCommand = " SELECT " & _
                                "   pav.pty_id " & _
                                " , pav.pty_name " & _
                                " , pav.fid_ssn " & _
                                " , pav.address " & _
                                " , pav.effective_date " & _
                                " , pav.termination_date " & _
                                " , pav.address_type " & _
                                " , SUBSTR(pty_pkg.get_pty_name(pav.pty_id), 1, 30)	ptyName " & _
                    " FROM  " & _
                                " party_address_view    pav " & _
                                " JOIN party_usages     pu ON (pav.pty_id = pu.pty_id ) " & _
                                " JOIN party_types      pt ON (pu.pty_typ_id = pt.pty_typ_id )" & _
                    " WHERE " & _
                                " pav.fid_ssn like '%" & e.Text & "%'" & _
                                " AND pt.pty_typ_code = 'PRO' " & _
                    " ORDER BY " & _
                                " pav.name, pav.first_name "
            Try
                rgInsideGrid.DataSourceID = sdsPrecertsNew.ID
                rgInsideGrid.Rebind()
            Catch ex As Exception

            End Try
        Else
            ' rcbHospital.Items.Clear()
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetSSN(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of SSNList)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daSSN As New OracleDataAdapter
        Dim dsSSN As New DataSet()
        Dim SSNList As New System.Collections.Generic.List(Of SSNList)
        Dim l_SSN As New SSNList
        Dim query As String = String.Empty

        If HttpContext.Current.Session("username") Is Nothing Then
            l_SSN = New SSNList
            l_SSN.ErrMsg = "Session Expired"
            SSNList.Add(l_SSN)
            Return SSNList
        End If
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "pav.name, pav.first_name", sortExpression)

        If filterExpression <> "" Then
            Try
                query = " SELECT " & _
                                "   pav.pty_id " & _
                                " , pav.pty_name " & _
                                " , pav.fid_ssn " & _
                                " , pav.address " & _
                                " , pav.effective_date " & _
                                " , pav.termination_date " & _
                                " , pav.address_type " & _
                                " , SUBSTR(pty_pkg.get_pty_name(pav.pty_id), 1, 30)	ptyName " & _
                    " FROM  " & _
                                " party_address_view    pav " & _
                                " JOIN party_usages     pu ON (pav.pty_id = pu.pty_id ) " & _
                                " JOIN party_types      pt ON (pu.pty_typ_id = pt.pty_typ_id )" & _
                    " WHERE " & _
                                filterExpression.ToUpper & _
                                " AND pt.pty_typ_code = 'PRO' " & _
                                sortExpression

                cmd = New OracleCommand(query, con)
                daSSN.SelectCommand = cmd
                daSSN.Fill(dsSSN)

                For Each drSSN As DataRow In dsSSN.Tables(0).Rows
                    l_SSN = New SSNList
                    l_SSN.pty_id = drSSN("pty_id").ToString
                    l_SSN.fid_ssn = drSSN("fid_ssn").ToString
                    l_SSN.pty_name = drSSN("pty_name").ToString
                    l_SSN.address = drSSN("address").ToString
                    If drSSN("effective_date").ToString <> "" Then
                        l_SSN.effective_date = Format(drSSN("effective_date"), "MM-dd-yyyy").ToUpper
                    End If
                    If drSSN("termination_date").ToString <> "" Then
                        l_SSN.termination_date = Format(drSSN("termination_date"), "MM-dd-yyyy").ToUpper
                    End If
                    l_SSN.address_type = drSSN("address_type").ToString
                    l_SSN.ErrMsg = "SUCCESS"
                    SSNList.Add(l_SSN)
                Next
            Catch ex As Exception
                l_SSN = New SSNList
                l_SSN.ErrMsg = "Problem in retriving List. Please contact Administrator"
                SSNList.Add(l_SSN)
            Finally
                dsSSN.Clear()
                daSSN.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return SSNList
    End Function
End Class

Public Class SSNList
    Private _pty_id As Int32
    Private _fid_ssn As String
    Private _pty_name As String
    Private _address As String
    Private _effective_date As String
    Private _termination_date As String
    Private _address_type As String
    Private _errMsg As String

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

    Public Property fid_ssn() As String
        Get
            Return Me._fid_ssn
        End Get
        Set(ByVal value As String)
            If Me._fid_ssn <> value Then
                Me._fid_ssn = value
            End If
        End Set
    End Property

    Public Property pty_name() As String
        Get
            Return Me._pty_name
        End Get
        Set(ByVal value As String)
            If Me._pty_name <> value Then
                Me._pty_name = value
            End If
        End Set
    End Property

    Public Property address() As String
        Get
            Return Me._address
        End Get
        Set(ByVal value As String)
            If Me._address <> value Then
                Me._address = value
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

    Public Property address_type() As String
        Get
            Return Me._address_type
        End Get
        Set(ByVal value As String)
            If Me._address_type <> value Then
                Me._address_type = value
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