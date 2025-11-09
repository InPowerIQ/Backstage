'========================================================================
''Purpose : To add Diagnosis Verification Rules

''Who             When           What
''--------        -------        ----------------------
''Revathy       05-Oct-15     Initial   
'' Malathy      17-Jun-2016     Revisit
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services

Partial Class Admin_DiagnosisVerificationRules
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim Bendx As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsBenDxVerifyRules.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
        edsIneligibleCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
    End Sub

    Protected Sub rgBenDxVryRules_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBenDxVryRules.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Bendx = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("BENDX_VER_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Bendx = ""
        End If

        If e.CommandName = "PerformInsert" Then
            edsBenDxVerifyRules.InsertParameters("UPTO_DX_ID").DefaultValue = TryCast(e.Item.FindControl("hfUptoDxID"), HiddenField).Value
            edsBenDxVerifyRules.InsertParameters("FROM_DX_ID").DefaultValue = TryCast(e.Item.FindControl("hfFrmDxID"), HiddenField).Value
        ElseIf e.CommandName = "Update" Then
            edsBenDxVerifyRules.UpdateParameters("UPTO_DX_ID").DefaultValue = TryCast(e.Item.FindControl("hfUptoDxID"), HiddenField).Value
            edsBenDxVerifyRules.UpdateParameters("FROM_DX_ID").DefaultValue = TryCast(e.Item.FindControl("hfFrmDxID"), HiddenField).Value
        End If

        If e.CommandName = "InitInsert" Then
            rgBenDxVryRules.AllowFilteringByColumn = False
            ClearFilterExpression(rgBenDxVryRules)
            rgBenDxVryRules.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgBenDxVryRules.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgBenDxVryRules.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgBenDxVryRules.AllowFilteringByColumn = True
            TryCast(rgBenDxVryRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBenDxVryRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "RemoveFilter"
            rgBenDxVryRules.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBenDxVryRules.AllowFilteringByColumn = False
            ClearFilterExpression(rgBenDxVryRules)
            TryCast(rgBenDxVryRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBenDxVryRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            rgBenDxVryRules.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgBenDxVryRules)
            rgBenDxVryRules.Rebind()
            rgBenDxVryRules.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgBenDxVryRules_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgBenDxVryRules.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgBenDxVryRules.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            ''To hide edit and delete button  while editing
            If rgBenDxVryRules.EditIndexes.Count > 0 Or rgBenDxVryRules.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("DgVrtRulesEdit").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DgVrtRulesDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkDiagnosisRules"), LinkButton)
                lnkinsBtn.Text = "Edit Icd Type : " + DataBinder.Eval(e.Item.DataItem, "DIAGNOSIS_CODES.ICD_TYPE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkDiagnosisRules"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBenDxVryRules.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("DIAGNOSIS_CODES.ICD_TYPE").FindControl("rcbIcdType"), RadComboBox).Focus()
                TryCast(edititem("UPTO_THIS_AGE").FindControl("rntbUpThisAge"), RadNumericTextBox).Text = "0"
                TryCast(edititem("AFTER_THIS_AGE").FindControl("rntbAftAge"), RadNumericTextBox).Text = "0"
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 8
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 9
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBenDxVryRules.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbDxCde As RadComboBox = TryCast(edititem("DIAGNOSIS_CODES1.DX_CODE").FindControl("rcbDxCde"), RadComboBox)
                rcbDxCde.Text = DataBinder.Eval(e.Item.DataItem, "DIAGNOSIS_CODES1.DX_CODE")
                TryCast(edititem("DIAGNOSIS_CODES.DX_CODE").FindControl("rcbUpCde"), RadComboBox).Text = DataBinder.Eval(e.Item.DataItem, "DIAGNOSIS_CODES.DX_CODE")
                rcbDxCde.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 8
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 9
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgBenDxVryRules_PreRender(sender As Object, e As System.EventArgs) Handles rgBenDxVryRules.PreRender
        If Bendx = "" Then
            If rgBenDxVryRules.Items.Count > 0 And rgBenDxVryRules.EditIndexes.Count = 0 And Not rgBenDxVryRules.MasterTableView.IsItemInserted And rgBenDxVryRules.SelectedIndexes.Count = 0 Then
                rgBenDxVryRules.Items(0).Selected = True
                rgBenDxVryRules.SelectedIndexes.Add(0)
                rgBenDxVryRules.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgBenDxVryRules.MasterTableView.FindItemByKeyValue("BENDX_VER_ID", Convert.ToInt32(Bendx)) IsNot Nothing Then
                rgBenDxVryRules.MasterTableView.FindItemByKeyValue("BENDX_VER_ID", Convert.ToInt32(Bendx)).Selected = True
            End If
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgBenDxVryRules.AllowFilteringByColumn Then
                TryCast(rgBenDxVryRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgBenDxVryRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgBenDxVryRules.AllowFilteringByColumn Then
                TryCast(rgBenDxVryRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgBenDxVryRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgBenDxVryRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub edsBenDxVerifyRules_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBenDxVerifyRules.Selecting
        If rgBenDxVryRules.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgBenDxVryRules, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsBenDxVerifyRules_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBenDxVerifyRules.Inserted
        If e.Exception Is Nothing Then
            Bendx = DirectCast(e.Entity, ClaimCodeModel.BEN_DX_VERIFY_RULES).BENDX_VER_ID
        End If
    End Sub

    Protected Sub edsBenDxVerifyRules_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBenDxVerifyRules.Updated
        If e.Exception Is Nothing Then
            Bendx = DirectCast(e.Entity, ClaimCodeModel.BEN_DX_VERIFY_RULES).BENDX_VER_ID
        End If
    End Sub

    Protected Sub rgBenDxVryRules_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBenDxVryRules.ItemUpdated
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
    
    Protected Sub rgBenDxVryRules_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBenDxVryRules.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBenDxVryRules_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBenDxVryRules.ItemInserted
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

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgBenDxVryRules.MasterTableView.GetColumn("DIAGNOSIS_CODES.ICD_TYPE").CurrentFilterValue = "" Then
            rgBenDxVryRules.MasterTableView.GetColumn("DIAGNOSIS_CODES.ICD_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBenDxVryRules.MasterTableView.GetColumn("DIAGNOSIS_CODES1.DX_CODE").CurrentFilterValue = "" Then
            rgBenDxVryRules.MasterTableView.GetColumn("DIAGNOSIS_CODES1.DX_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBenDxVryRules.MasterTableView.GetColumn("DIAGNOSIS_CODES.DX_CODE").CurrentFilterValue = "" Then
            rgBenDxVryRules.MasterTableView.GetColumn("DIAGNOSIS_CODES.DX_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBenDxVryRules.MasterTableView.GetColumn("UPTO_THIS_AGE").CurrentFilterValue = "" Then
            rgBenDxVryRules.MasterTableView.GetColumn("UPTO_THIS_AGE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgBenDxVryRules.MasterTableView.GetColumn("AFTER_THIS_AGE").CurrentFilterValue = "" Then
            rgBenDxVryRules.MasterTableView.GetColumn("AFTER_THIS_AGE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgBenDxVryRules.MasterTableView.GetColumn("INELIGIBLE_CODES.INE_CODE").CurrentFilterValue = "" Then
            rgBenDxVryRules.MasterTableView.GetColumn("INELIGIBLE_CODES.INE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBenDxVryRules.MasterTableView.GetColumn("INELIGIBLE_CODES.INE_COMMENT").CurrentFilterValue = "" Then
            rgBenDxVryRules.MasterTableView.GetColumn("INELIGIBLE_CODES.INE_COMMENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBenDxVryRules.MasterTableView.GetColumn("DIAGNOSIS_CODES1.DESCRIPTION").CurrentFilterValue = "" Then
            rgBenDxVryRules.MasterTableView.GetColumn("DIAGNOSIS_CODES1.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBenDxVryRules.MasterTableView.GetColumn("DIAGNOSIS_CODES.DESCRIPTION").CurrentFilterValue = "" Then
            rgBenDxVryRules.MasterTableView.GetColumn("DIAGNOSIS_CODES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function FromGetDiagnosis(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim matchstr As String = ""
        Dim l_sqlConnStr As New ConnString
        Dim query As String = ""
        Dim uptoDXID As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        If context("uptoDXID").ToString <> "" Then
            uptoDXID = context("uptoDXID").ToString
        Else
            uptoDXID = "null"
        End If

        If context("matchStr").ToString <> "" Then
            query = "SELECT " & _
                            " dx.dx_id " & _
                            " , dx.dx_code " & _
                            " , dx.description " & _
                    " FROM " & _
                            " diagnosis_codes dx " & _
                    " WHERE  " &
                            " ((dx_code <= (select dx_code from diagnosis_codes where dx_id = " & uptoDXID & ") and " & uptoDXID & " is not null) " & _
                            " or " & _
                              uptoDXID & " is null " & _
                            " ) " & _
                            " AND dx.icd_type = '" & context("IcdType") & "' " & _
                            "AND dx.dx_code LIKE '" & context("matchStr").ToString.ToUpper & "%'" & _
                    " ORDER BY " & _
                            " dx.dx_code "

            Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daDx As New OracleDataAdapter(cmd)
            Dim dtDX As New DataTable()

            Try
                con.Open()
                daDx.Fill(dtDX)
                For Each dtRow As DataRow In dtDX.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("dx_code").ToString()
                    itemData.Value = dtRow("dx_id").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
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
                dtDX.Dispose()
                daDx.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function UptoDiagnosis(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim matchstr As String = ""
        Dim l_sqlConnStr As New ConnString
        Dim query As String = ""
        Dim FromDXID As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("FromDXID").ToString <> "" Then
            FromDXID = context("FromDXID").ToString
        Else
            FromDXID = "null"
        End If

        If context("matchStr").ToString <> "" Then
            query = "SELECT " & _
                            " dx.dx_id " & _
                            " , dx.dx_code " & _
                            " , dx.description " & _
                    " FROM " & _
                            " diagnosis_codes dx " & _
                    " WHERE  " &
                            " dx_code >= (select dx_code from diagnosis_codes where dx_id = " & context("FromDXID") & ") " & _
                            " AND dx.icd_type = '" & context("IcdType") & "' " & _
                            " AND dx.dx_code LIKE '" & context("matchStr").ToString.ToUpper & "%'" & _
                    " ORDER BY " & _
                            " dx.dx_code "

            Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daDx As New OracleDataAdapter(cmd)
            Dim dtDX As New DataTable()

            Try
                con.Open()
                daDx.Fill(dtDX)
                For Each dtRow As DataRow In dtDX.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("dx_code").ToString()
                    itemData.Value = dtRow("dx_id").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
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
                dtDX.Dispose()
                daDx.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

End Class