'========================================================================
''Purpose : To Update the users for claims  

''Who               When           What
''--------         -------        ----------------------
'' Shahithya        09-Oct-15      Initial   
'' Shahithya        09-Oct-2015    Model Name = AdmClaimsModel
'' Shahithya        02-Nov-2015    Filter MixedCase Changes
'' Ramsekar.K       21-Jun-2016    Revisit Page.   
'' Ushanandhini M   22-Nov-2016    To implement BatchEdit in rgIncluClaim Grid 
'' M.Ushanandhini   21-Feb-2017    Convert Combobox as WebMethod in rgIncluClaim Grid
''=======================================================================
' Grid Used
' 1. rdfOrgUsers  - EntityDataSource - edsOrganiztionUsers
' 1. rgIncluClaim  - EntityDataSource - edsClaimRoutingRules
' 1. rgExcluRules  - EntityDataSource - edsExcluClaimRoutingRules
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services

Partial Class Admin_ClaimRoutingRules
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_IncClm As String
    Dim l_ExcClm As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsOrganiztionUsers.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimsModel")
        edsClaimRoutingRules.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimsModel")
        sdsClaimStatus.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        edsExcluClaimRoutingRules.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimsModel")
        edsExcluClmFrmTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimsModel")
        edsExcluPlnTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimsModel")
        edsExcluPlnFudTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimsModel")
        sdsExcClmStatus.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

    End Sub


    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetClaimFormType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT  " & _
                     " cft.frm_typ_code " & _
                     " , cft.frm_typ_id " & _
                     " , cft.description " & _
                " FROM " & _
                      " claim_form_types cft  " & _
                " ORDER BY  " & _
                     " cft.frm_typ_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daTyp As New OracleDataAdapter(cmd)
        Dim dtTyp As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daTyp.Fill(dtTyp)
            For Each dtRow As DataRow In dtTyp.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("frm_typ_id").ToString()
                itemData.Text = dtRow("frm_typ_code").ToString()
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
            dtTyp.Dispose()
            daTyp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData

    End Function


    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT  " & _
                     " pt.pln_typ_code " & _
                     " , pt.pln_typ_id " & _
                     " , pt.description " & _
                " FROM " & _
                      " plan_types pt  " & _
                " ORDER BY  " & _
                     " pt.pln_typ_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daTyp As New OracleDataAdapter(cmd)
        Dim dtTyp As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daTyp.Fill(dtTyp)
            For Each dtRow As DataRow In dtTyp.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("pln_typ_id").ToString()
                itemData.Text = dtRow("pln_typ_code").ToString()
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
            dtTyp.Dispose()
            daTyp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlnFundType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT  " & _
                     " pft.pln_fnd_typ_code " & _
                     " , pft.pln_fnd_id " & _
                     " , pft.description " & _
                " FROM " & _
                      " plan_funding_types pft  " & _
                " ORDER BY  " & _
                     " pft.pln_fnd_typ_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daTyp As New OracleDataAdapter(cmd)
        Dim dtTyp As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daTyp.Fill(dtTyp)
            For Each dtRow As DataRow In dtTyp.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("pln_fnd_id").ToString()
                itemData.Text = dtRow("pln_fnd_typ_code").ToString()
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
            dtTyp.Dispose()
            daTyp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData

    End Function

    Protected Sub rgIncluClaim_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgIncluClaim.ItemCommand
        '  edsClaimRoutingRules.InsertParameters("ORIGINATING_CLM_STA_ID").DefaultValue = TryCast(e.Item.FindControl("rcbOrgiClaimCde"), RadComboBox).SelectedValue
        '  If e.CommandName = "Update" Or e.CommandName = "InitInsert " Then

        If e.CommandName = "InitInsert" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues
            newValues.Remove("CLAIM_STATUS.clm_sta_code")
            newValues.Remove("GROUPS.GRP_NUM")
            newValues.Remove("CLAIM_FORM_TYPES.FRM_TYP_CODE")
            newValues.Remove("PLAN_TYPES.PLN_TYP_CODE")
            newValues.Remove("PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE")
            newValues.Remove("CLAIM_STATUS1.clm_sta_code")
            newValues.Remove("GROUPS.NAME")

            '  edsClaimRoutingRules.UpdateParameters("GRP_ID").DefaultValue = TryCast(e.Item.FindControl("rcbIncluGroup"), RadComboBox).SelectedValue
        End If

        If e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues
            newValues.Remove("CLAIM_STATUS.clm_sta_code")
            newValues.Remove("GROUPS.GRP_NUM")
            newValues.Remove("CLAIM_FORM_TYPES.FRM_TYP_CODE")
            newValues.Remove("PLAN_TYPES.PLN_TYP_CODE")
            newValues.Remove("PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE")
            newValues.Remove("CLAIM_STATUS1.clm_sta_code")
            newValues.Remove("GROUPS.NAME")
        End If

        If e.CommandName = "ShowFilter" Then
            rgIncluClaim.AllowFilteringByColumn = True
            ClearFilterExpression(rgIncluClaim)
            TryCast(rgIncluClaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIncLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgIncluClaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIncLnkFilter"), LinkButton).CommandName = "RemoveFilter"
            rgIncluClaim.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgIncluClaim.AllowFilteringByColumn = False
            TryCast(rgIncluClaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIncLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgIncluClaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIncLnkFilter"), LinkButton).CommandName = "ShowFilter"
            rgIncluClaim.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgIncluClaim)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_IncClm = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLM_ROU_ID").ToString
            End If
        End If


        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_IncClm = ""
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgIncluClaim)
            rgIncluClaim.AllowFilteringByColumn = False
            rgIncluClaim.Rebind()
        End If

    End Sub

    Protected Sub rgIncluClaim_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgIncluClaim.ItemDataBound

        'If TypeOf e.Item Is GridDataItem Then
        '    Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        '    Dim cmdItem As GridCommandItem = DirectCast(rgIncluClaim.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        '    ''To hide edit and delete button  while editing
        '    If rgIncluClaim.EditIndexes.Count > 0 Or rgIncluClaim.MasterTableView.IsItemInserted Then
        '        If Not e.Item.IsInEditMode Then
        '            TryCast(dataItem("InclRoutEdit").Controls(0), ImageButton).Visible = False
        '            TryCast(dataItem("InclRoutDelete").Controls(0), ImageButton).Visible = False
        '        End If
        '    End If

        '    '' hide add button and show edited field
        '    If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
        '        DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Inclusion Routing Rule : " + DataBinder.Eval(e.Item.DataItem, "CLAIM_STATUS.CLM_STA_CODE").ToString
        '        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        '        DirectCast(cmdItem.FindControl("lnkIncLnkFilter"), LinkButton).Visible = False
        '        DirectCast(cmdItem.FindControl("lnkIncClearFilter"), LinkButton).Visible = False
        '        DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
        '        DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
        '    End If

        '    ''hide add button after clicking add new button
        '    If e.Item.OwnerTableView.IsItemInserted Then
        '        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        '        DirectCast(cmdItem.FindControl("lnkIncLnkFilter"), LinkButton).Visible = False
        '        DirectCast(cmdItem.FindControl("lnkIncClearFilter"), LinkButton).Visible = False
        '        DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
        '        DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
        '    End If

        'If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgIncluClaim.MasterTableView.IsItemInserted Then
        '    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
        '    TryCast(item.FindControl("rcbClaimCde"), RadComboBox).Focus()
        '    TryCast(e.Item.FindControl("rntbRouteStart"), RadNumericTextBox).Text = 0
        '    TryCast(e.Item.FindControl("rntbRouteLimit"), RadNumericTextBox).Text = 0
        '    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 19
        '    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 20
        '    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        'End If


        'If TypeOf e.Item Is GridDataItem Then
        '    Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        '    Dim DeleteButton As ImageButton = TryCast(dataItem("InclRoutDelete").Controls(0), ImageButton)
        '    DeleteButton.OnClientClick = String.Format("return Deleterecord_Click(this,{0})", TryCast(dataItem.FindControl("lblClaimCde"), Label).Text.ToString())
        'End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("InclRoutDelete").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete the Inclusion Routing Rule  - {0}?');", TryCast(dataItem.FindControl("lblClaimCde"), Label).Text)
            End If
        End If


        '    If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgIncluClaim.MasterTableView.IsItemInserted Then
        '        Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
        '        TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 19
        '        TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 20
        '        TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        '    End If


        '    If TypeOf e.Item Is GridEditableItem And Not e.Item.OwnerTableView.IsItemInserted Then
        '        If e.Item.IsInEditMode Then
        '            Dim rcbIncluGroup As RadComboBox = TryCast(e.Item.FindControl("rcbIncluGroup"), RadComboBox)
        '            Dim GroupItem As New RadComboBoxItem()
        '            If DirectCast(e.Item.DataItem, AdmClaimsModel.CLAIM_ROUTING_RULES).GROUPS IsNot Nothing Then
        '                GroupItem.Value = DirectCast(e.Item.DataItem, AdmClaimsModel.CLAIM_ROUTING_RULES).GROUPS.GRP_ID
        '                GroupItem.Text = DirectCast(e.Item.DataItem, AdmClaimsModel.CLAIM_ROUTING_RULES).GROUPS.GRP_NUM
        '                GroupItem.Selected = True
        '                rcbIncluGroup.Items.Add(GroupItem)
        '            End If
        '        End If
        '    End If
    End Sub

    Protected Sub rgIncluClaim_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgIncluClaim.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgIncluClaim_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgIncluClaim.ItemInserted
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

    Protected Sub rgIncluClaim_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgIncluClaim.ItemUpdated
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

    Protected Sub rgExcluRules_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgExcluRules.ItemCommand
        If e.CommandName = "PerformInsert" Then
            edsExcluClaimRoutingRules.InsertParameters("ORIGINATING_CLM_STA_ID").DefaultValue = TryCast(e.Item.FindControl("rcbExclOrgiClaimCde"), RadComboBox).SelectedValue
        ElseIf e.CommandName = "Update" Then
            edsExcluClaimRoutingRules.UpdateParameters("GRP_ID").DefaultValue = TryCast(e.Item.FindControl("rcbExcluGroup"), RadComboBox).SelectedValue
        End If

        If e.CommandName = "ShowFilter" Then
            rgExcluRules.AllowFilteringByColumn = True
            ClearFilterExpression(rgExcluRules)
            TryCast(rgExcluRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExcLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgExcluRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExcLnkFilter"), LinkButton).CommandName = "RemoveFilter"
            rgExcluRules.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgExcluRules.AllowFilteringByColumn = False
            ClearFilterExpression(rgExcluRules)
            TryCast(rgExcluRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExcLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgExcluRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExcLnkFilter"), LinkButton).CommandName = "ShowFilter"
            rgExcluRules.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgExcluRules)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_ExcClm = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLM_ROU_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_ExcClm = ""
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgExcluRules)
            rgExcluRules.AllowFilteringByColumn = False
            rgExcluRules.Rebind()
        End If

    End Sub

    Protected Sub rgExcluRules_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgExcluRules.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgExcluRules.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            ''To hide edit and delete button  while editing
            If rgExcluRules.EditIndexes.Count > 0 Or rgExcluRules.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("ExcluRoutEdit").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("ExcluRoutDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Exclusion Routing Rule : " + DataBinder.Eval(e.Item.DataItem, "CLAIM_STATUS.CLM_STA_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkExcLnkFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkExcClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkExcLnkFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkExcClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgExcluRules.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbExcluClaimCde"), RadComboBox).Focus()
                TryCast(e.Item.FindControl("rnbExcluRouteStart"), RadNumericTextBox).Text = 0
                TryCast(e.Item.FindControl("rnbExcluRouteLimit"), RadNumericTextBox).Text = 0
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 39
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 40
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgExcluRules.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 39
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 40
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem And Not e.Item.OwnerTableView.IsItemInserted Then
            If e.Item.IsInEditMode Then
                Dim rcbExcluGroup As RadComboBox = TryCast(e.Item.FindControl("rcbExcluGroup"), RadComboBox)
                Dim GroupItem As New RadComboBoxItem()
                If DirectCast(e.Item.DataItem, AdmClaimsModel.CLAIM_ROUTING_RULES).GROUPS IsNot Nothing Then
                    GroupItem.Value = DirectCast(e.Item.DataItem, AdmClaimsModel.CLAIM_ROUTING_RULES).GROUPS.GRP_ID
                    GroupItem.Text = DirectCast(e.Item.DataItem, AdmClaimsModel.CLAIM_ROUTING_RULES).GROUPS.GRP_NUM
                    GroupItem.Selected = True
                    rcbExcluGroup.Items.Add(GroupItem)
                End If
            End If
        End If

    End Sub

    Protected Sub rgExcluRules_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgExcluRules.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgExcluRules_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgExcluRules.ItemInserted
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

    Protected Sub rgExcluRules_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgExcluRules.ItemUpdated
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

    Protected Sub btnComments_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnComments.Click
        rwComments.VisibleOnPageLoad = True
        rwComments.Visible = True
    End Sub

    Protected Sub rgIncluClaim_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgIncluClaim.PreRender
        If l_IncClm = "" Then
            If rgIncluClaim.MasterTableView.Items.Count <> 0 And rgIncluClaim.SelectedIndexes.Count = 0 And rgIncluClaim.EditIndexes.Count = 0 And Not rgIncluClaim.MasterTableView.IsItemInserted Then
                rgIncluClaim.SelectedIndexes.Add(0)
                rgIncluClaim.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgIncluClaim.MasterTableView.FindItemByKeyValue("CLM_ROU_ID", Convert.ToInt32(l_IncClm)) IsNot Nothing Then
                rgIncluClaim.MasterTableView.FindItemByKeyValue("CLM_ROU_ID", Convert.ToInt32(l_IncClm)).Selected = True
            End If
        End If

        If rgIncluClaim.EditIndexes.Count = 1 Or rgIncluClaim.MasterTableView.IsItemInserted Then
            rgIncluClaim.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgIncluClaim.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgIncluClaim.AllowFilteringByColumn Then
            TryCast(rgIncluClaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIncLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgIncluClaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIncLnkFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgIncluClaim.AllowFilteringByColumn Then
            TryCast(rgIncluClaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIncLnkFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgIncluClaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIncLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgIncluClaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIncClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub rgExcluRules_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgExcluRules.PreRender
        If l_ExcClm = "" Then
            If rgExcluRules.MasterTableView.Items.Count <> 0 And rgExcluRules.SelectedIndexes.Count = 0 And rgExcluRules.EditIndexes.Count = 0 And Not rgExcluRules.MasterTableView.IsItemInserted Then
                rgExcluRules.SelectedIndexes.Add(0)
                rgExcluRules.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgExcluRules.MasterTableView.FindItemByKeyValue("CLM_ROU_ID", Convert.ToInt32(l_ExcClm)) IsNot Nothing Then
                rgExcluRules.MasterTableView.FindItemByKeyValue("CLM_ROU_ID", Convert.ToInt32(l_ExcClm)).Selected = True
            End If
        End If

        If rgExcluRules.EditIndexes.Count = 1 Or rgExcluRules.MasterTableView.IsItemInserted Then
            rgExcluRules.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgExcluRules.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgExcluRules.AllowFilteringByColumn Then
            TryCast(rgExcluRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExcLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgExcluRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExcLnkFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgExcluRules.AllowFilteringByColumn Then
            TryCast(rgExcluRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExcLnkFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgExcluRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExcLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgExcluRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkExcClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub edsClaimRoutingRules_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClaimRoutingRules.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgIncluClaim.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgIncluClaim, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.ORG_USR_ID=" & If(hfOrgUsrID.Value = "", "0", hfOrgUsrID.Value) & " AND it.RULE_TYPE='I' "
    End Sub

    Protected Sub ClearFilterExpression(ByVal filtergrid As RadGrid)
        For Each ClmIncCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf ClmIncCol Is GridTemplateColumn Then
                Dim ClmIncClumn As GridTemplateColumn = TryCast(ClmIncCol, GridTemplateColumn)
                ClmIncClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsClaimRoutingRules_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClaimRoutingRules.Inserted
        If e.Exception Is Nothing Then
            l_IncClm = TryCast(e.Entity, AdmClaimsModel.CLAIM_ROUTING_RULES).CLM_ROU_ID
        End If
    End Sub

    Protected Sub edsClaimRoutingRules_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClaimRoutingRules.Updated
        If e.Exception Is Nothing Then
            l_IncClm = TryCast(e.Entity, AdmClaimsModel.CLAIM_ROUTING_RULES).CLM_ROU_ID
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgIncluClaim.MasterTableView.GetColumn("CLAIM_STATUS.clm_sta_code").CurrentFilterValue = "" Then
            rgIncluClaim.MasterTableView.GetColumn("CLAIM_STATUS.clm_sta_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgIncluClaim.MasterTableView.GetColumn("ROUTING_DOLLAR_START").CurrentFilterValue = "" Then
            rgIncluClaim.MasterTableView.GetColumn("ROUTING_DOLLAR_START").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgIncluClaim.MasterTableView.GetColumn("ROUTING_DOLLAR_LIMIT").CurrentFilterValue = "" Then
            rgIncluClaim.MasterTableView.GetColumn("ROUTING_DOLLAR_LIMIT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgIncluClaim.MasterTableView.GetColumn("GROUPS.GRP_NUM").CurrentFilterValue = "" Then
            rgIncluClaim.MasterTableView.GetColumn("GROUPS.GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgIncluClaim.MasterTableView.GetColumn("CLAIM_FORM_TYPES.FRM_TYP_CODE").CurrentFilterValue = "" Then
            rgIncluClaim.MasterTableView.GetColumn("CLAIM_FORM_TYPES.FRM_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgIncluClaim.MasterTableView.GetColumn("PLAN_TYPES.PLN_TYP_CODE").CurrentFilterValue = "" Then
            rgIncluClaim.MasterTableView.GetColumn("PLAN_TYPES.PLN_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgIncluClaim.MasterTableView.GetColumn("PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE").CurrentFilterValue = "" Then
            rgIncluClaim.MasterTableView.GetColumn("PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgIncluClaim.MasterTableView.GetColumn("CLAIM_STATUS1.clm_sta_code").CurrentFilterValue = "" Then
            rgIncluClaim.MasterTableView.GetColumn("CLAIM_STATUS1.clm_sta_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgIncluClaim.MasterTableView.GetColumn("GROUPS.NAME").CurrentFilterValue = "" Then
            rgIncluClaim.MasterTableView.GetColumn("GROUPS.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExcluRules.MasterTableView.GetColumn("CLAIM_STATUS.clm_sta_code").CurrentFilterValue = "" Then
            rgExcluRules.MasterTableView.GetColumn("CLAIM_STATUS.clm_sta_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExcluRules.MasterTableView.GetColumn("ROUTING_DOLLAR_START").CurrentFilterValue = "" Then
            rgExcluRules.MasterTableView.GetColumn("ROUTING_DOLLAR_START").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgExcluRules.MasterTableView.GetColumn("ROUTING_DOLLAR_LIMIT").CurrentFilterValue = "" Then
            rgExcluRules.MasterTableView.GetColumn("ROUTING_DOLLAR_LIMIT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgExcluRules.MasterTableView.GetColumn("GROUPS.GRP_NUM").CurrentFilterValue = "" Then
            rgExcluRules.MasterTableView.GetColumn("GROUPS.GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExcluRules.MasterTableView.GetColumn("CLAIM_FORM_TYPES.FRM_TYP_CODE").CurrentFilterValue = "" Then
            rgExcluRules.MasterTableView.GetColumn("CLAIM_FORM_TYPES.FRM_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExcluRules.MasterTableView.GetColumn("PLAN_TYPES.PLN_TYP_CODE").CurrentFilterValue = "" Then
            rgExcluRules.MasterTableView.GetColumn("PLAN_TYPES.PLN_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExcluRules.MasterTableView.GetColumn("PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE").CurrentFilterValue = "" Then
            rgExcluRules.MasterTableView.GetColumn("PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExcluRules.MasterTableView.GetColumn("CLAIM_STATUS1.clm_sta_code").CurrentFilterValue = "" Then
            rgExcluRules.MasterTableView.GetColumn("CLAIM_STATUS1.clm_sta_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgExcluRules.MasterTableView.GetColumn("GROUPS.NAME").CurrentFilterValue = "" Then
            rgExcluRules.MasterTableView.GetColumn("GROUPS.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsExcluClaimRoutingRules_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsExcluClaimRoutingRules.Inserted
        If e.Exception Is Nothing Then
            l_ExcClm = TryCast(e.Entity, AdmClaimsModel.CLAIM_ROUTING_RULES).CLM_ROU_ID
        End If
    End Sub

    Protected Sub edsExcluClaimRoutingRules_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsExcluClaimRoutingRules.Updated
        If e.Exception Is Nothing Then
            l_ExcClm = TryCast(e.Entity, AdmClaimsModel.CLAIM_ROUTING_RULES).CLM_ROU_ID
        End If
    End Sub

    Protected Sub edsExcluClaimRoutingRules_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsExcluClaimRoutingRules.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgExcluRules.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgExcluRules, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.ORG_USR_ID=" & If(hfOrgUsrID.Value = "", "0", hfOrgUsrID.Value) & " AND it.RULE_TYPE='E' "
    End Sub

    Protected Sub rdfOrgUsers_ItemCommand(sender As Object, e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfOrgUsers.ItemCommand
        If e.CommandName = "Update" Then
            If TypeOf e.DataFormItem Is RadDataFormEditableItem Then
                edsOrganiztionUsers.UpdateParameters("COMMENTS").DefaultValue = rtbComments.Text
            End If
        End If
    End Sub

    Protected Sub rdfOrgUsers_ItemCreated(sender As Object, e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfOrgUsers.ItemCreated
        If TypeOf e.Item Is RadDataFormEmptyDataItem Then
            Dim DataformItem As RadDataFormEmptyDataItem = DirectCast(e.Item, RadDataFormEmptyDataItem)
            TryCast(DataformItem.FindControl("rntbAuditPer"), RadNumericTextBox).Text = 100
            TryCast(DataformItem.FindControl("rntbAudThre"), RadNumericTextBox).Text = 0
        End If
    End Sub

    Protected Sub rdfOrgUsers_ItemUpdated(sender As Object, e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfOrgUsers.ItemUpdated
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

    Protected Sub rdfOrgUsers_PreRender(sender As Object, e As System.EventArgs) Handles rdfOrgUsers.PreRender
        If rdfOrgUsers.Items.Count > 0 Then
            rdfOrgUsers.Items(0).FireCommandEvent("Edit", "")
            rdfOrgUsers.Rebind()
            rgIncluClaim.Rebind()
            rgExcluRules.Rebind()
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim ErrMsg As String = "SUCCESS"
        Dim Query As String
        Dim match As String = ""
        Dim whereCond As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("match").ToString <> "" Then
            match = context("match").ToString.ToUpper & "%"
            whereCond = String.Format(" ( g.grp_num LIKE '{0}' OR g.name LIKE '{0}' ) ", match)
        End If

        If context("match").ToString <> "" Then
            Query = " SELECT " & _
                             "  g.grp_id " & _
                             " , g.grp_num " & _
                             " , g.name " & _
                      " FROM " & _
                             " groups g " & _
                     " WHERE " & _
                              whereCond &
                  " ORDER BY " & _
                             " g.grp_num "

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(Query, con)
            Dim da As New OracleDataAdapter(cmd)
            Dim dt As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                da.Fill(dt)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dt.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dt.Dispose()
                da.Dispose()
                con.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetOrginatingStatus(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim ErrMsg As String = "SUCCESS"
        Dim Query As String
        Dim match As String = ""
        Dim whereCond As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("clm_sta_code").ToString <> "" Then

            Query = " SELECT " & _
                    "	cs.clm_sta_id " & _
                    "	, cs.clm_sta_code " & _
                    " FROM " & _
                    "	claim_status cs " & _
                    " WHERE " & _
                    "	cs.clm_sta_code IN ( 'PRELOG', 'ADJUDICATE', 'REPRICE') " & _
                    "	AND '" & context("clm_sta_code").ToString & "' = 'AUDIT' " & _
                    " ORDER BY " & _
                    "	cs.clm_sta_code "

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(Query, con)
            Dim da As New OracleDataAdapter(cmd)
            Dim dt As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                da.Fill(dt)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dt.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("clm_sta_code").ToString()
                    itemData.Value = dtRow("clm_sta_id").ToString()
                    itemData.Attributes("clm_sta_code") = dtRow("clm_sta_code").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dt.Dispose()
                da.Dispose()
                con.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Protected Sub edsClaimRoutingRules_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClaimRoutingRules.Updating
    '    If hfOrgClmStaID.Value <> "" Then
    '        TryCast(e.Entity, AdmClaimsModel.CLAIM_ROUTING_RULES).ORIGINATING_CLM_STA_ID = hfOrgClmStaID.Value
    '    End If
    'End Sub

    Protected Sub edsExcluClaimRoutingRules_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsExcluClaimRoutingRules.Updating
        If hfExcluOrgClmStaID.Value <> "" Then
            TryCast(e.Entity, AdmClaimsModel.CLAIM_ROUTING_RULES).ORIGINATING_CLM_STA_ID = hfExcluOrgClmStaID.Value
        End If
    End Sub

    Protected Sub edsOrganiztionUsers_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsOrganiztionUsers.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.ORG_USR_ID=" & If(hfOrgUsrID.Value = "", "0", hfOrgUsrID.Value)
    End Sub

    Protected Sub btnOrganizationUser_Click(sender As Object, e As System.EventArgs) Handles btnOrganizationUser.Click
        rdfOrgUsers.Rebind()
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
