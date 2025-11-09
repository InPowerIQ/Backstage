'========================================================================================================================
'' Purpose : Routing rules for organization users

''   Who                    When                What  
'' ----------            -----------           -------
'' Vigneshwari            06-Apr-2015           Initial
''
'' Vigneshwari            28-Aug-2015           Allow Row selection for rgRoutingRules
''
'' Jaiyanthi              11-Sep-2015           Set show Filter and Hide Filter for Organization Users
''
'' Jaiyanthi              02-Oct-2015           Added active flag,Claim Inbox Count column
''                                              and disttribute button,Inj PreAuth 
''                                              Change Entity PMModel to PMAdminModel
''
'' Vigneshwari           02-Oct-2015            Change Entity PMModel to PMAdminModel
''
'' Vigneshwari           05-Oct-2015            Fix focus and tab index problem
''
'' Jaiyanthi             16-Oct-2015            Added Get Claims Image button to distribute claims
'' 
''
'' Jaiyanthi             02-Nov-2015            Filter Set to Not Case Sensitive,Show Filte-Hide Filter Width changed
''
'' Jaiyanthi             13-Nov-2015            While filtering if we click add means, Hide the filter.
''
'' Jaiyanthi             24-Nov-2015            Added a AR Category RadGrid:rgCategory,added Pre Auth Count and AR Count in Organization User and Get Claims name modified to Get Transaction.
''
'' Jaiyanthi             03-Feb-2016            Query Changed-Added to modify Role.
''
'' Jaiyanthi            17-Feb-2016             Query Changed-sdsOrganizationUsers for carrier name

'' Yogesh               07-Apr-2016             VOI_USER_FLAG colmn added in rgRoutingRules grid.
''
'' Vijaya Vaishnavi.J.M  13-Sep-2016            Add StyleSheet
''
'' R.MANOHARAN          26-10-2016              Add s.ads_bill_pay_option = 'INSURANCE', NVL(sii.pre_auth_req_flag, 'Y') = 'Y' in WHERE clause in sdsOrganizationUsers
''
'' Rajaganapathy P      17-Jan-2019             Query Changed-sdsOrganizationUsers for Pre auth changes made for active treatments (30 days)
''
'' Poorna K             06-Apr-2020             Change the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                              To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
'=======================================================================================================================


Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services

Partial Class PM_ClaimRoutingRules
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim RoutingKey As String
    Dim con As OracleConnection
    Dim cmd As OracleCommand
    Dim Organisationkey As String
    Dim CategoryKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        EDSClaimRoutingRules.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PMAdminModel")
        sdsOrganizationUsers.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsRoutingCategories.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMAdminModel")
        sdsRoutingCategory.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        hfSaveChanges.Value = ""
    End Sub

    Protected Sub rgOrganizationUsers_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgOrganizationUsers.ItemCommand

        If e.CommandName = "Update" Then
            con = New OracleConnection(l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            Dim l_msg As OracleParameter
            Dim chkActiveflag As CheckBox = TryCast(e.Item.FindControl("cbACTIVE_FLAG"), CheckBox)

            Try
                Dim l_UpdateQuery As String = " BEGIN " & _
                                                        " UPDATE " & _
                                                              " organization_users  " & _
                                                              " SET " & _
                                                              " active_flag = :P_ACTIVE_FLAG " & _
                                                        " WHERE " & _
                                                              " org_usr_id = :P_ORG_USR_ID ; " & _
                                                        " EXCEPTION " & _
                                                              " WHEN OTHERS THEN " & _
                                                              " :P_MESSAGE := 'Contact Administrator -' || SQLERRM ; " & _
                                                        " END ; "

                con.Open()
                cmd = New OracleCommand(l_UpdateQuery, con)
                cmd.CommandType = CommandType.Text
                cmd.Parameters.Add("P_ACTIVE_FLAG", OracleType.VarChar, 10).Value = IIf(chkActiveflag.Checked, "Y", "N")
                cmd.Parameters.Add("P_ORG_USR_ID", OracleType.Number, 10).Value = rgOrganizationUsers.MasterTableView.DataKeyValues(e.Item.ItemIndex)("ORG_USR_ID")
                l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                l_msg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_msg)
                cmd.ExecuteNonQuery()
                l_msg.Value = l_msg.Value.ToString().Trim()
                Organisationkey = rgOrganizationUsers.MasterTableView.DataKeyValues(e.Item.ItemIndex)("ORG_USR_ID")
            Catch ex As Exception
                ramClaimRouting.Alert(ex.Message)
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If



        If e.CommandName = "RowClick" Then
            RoutingKey = ""
            rgRoutingRules.Rebind()
        End If
        If e.CommandName = "Edit" Then
            hfSaveChanges.Value = "yes"
            rgOrganizationUsers.ClientSettings.Selecting.AllowRowSelect = False
            rgOrganizationUsers.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgOrganizationUsers.ClientSettings.Selecting.AllowRowSelect = True
            rgOrganizationUsers.ClientSettings.EnablePostBackOnRowClick = True
        End If
        If e.CommandName = "Update" Then
            'rgOrganizationUsers.ClientSettings.Selecting.AllowRowSelect = False
            'rgOrganizationUsers.ClientSettings.EnablePostBackOnRowClick = False
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            Dim cmdItem As GridCommandItem = DirectCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.CommandName = "ShowFilter" Then
                rgOrganizationUsers.AllowFilteringByColumn = True
                ClearFilterExpression(rgOrganizationUsers)
                rgOrganizationUsers.Rebind()
                TryCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
                TryCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

            ElseIf e.CommandName = "RemoveFilter" Then
                rgOrganizationUsers.AllowFilteringByColumn = False
                rgOrganizationUsers.Rebind()
                TryCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
                TryCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            ElseIf e.CommandName = "ClearFilter" Then
                ClearFilterExpression(rgOrganizationUsers)
            End If
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Or e.CommandName = "RowClick" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                Organisationkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ORG_USR_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Organisationkey = ""
        End If
        If e.CommandName = "GetClaims" Then
            GetClaimsto(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ORG_USR_ID").ToString)
        End If
    End Sub

    Protected Sub rgOrganizationUsers_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgOrganizationUsers.ItemDataBound


        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing

            If rgOrganizationUsers.EditIndexes.Count > 0 Then
                Dim imgEdit As ImageButton = TryCast(dataitem("ClaimRoutingRulesEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False

                End If
            End If

            If e.Item.IsInEditMode Then '' Edit
                DirectCast(cmdItem.FindControl("lnkClaimroutingrules"), LinkButton).Text = "Edit Organization users: " + DataBinder.Eval(e.Item.DataItem, "USERNAME").ToString
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkClaimroutingrules"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkClaimroutingrules"), LinkButton).Style.Add("Cursor", "default")

            End If
            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgOrganizationUsers.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim ActiveFlag As CheckBox = TryCast(edititem("ACTIVE_FLAG").FindControl("cbACTIVE_FLAG"), CheckBox)
                    ActiveFlag.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If
        End If
    End Sub

    Protected Sub rgOrganizationUsers_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgOrganizationUsers.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgOrganizationUsers.AllowFilteringByColumn Then
                TryCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgOrganizationUsers.AllowFilteringByColumn Then
                TryCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If


        If rgOrganizationUsers.EditItems.Count > 0 Then
            rgOrganizationUsers.SelectedIndexes.Add(rgOrganizationUsers.EditItems.Item(0).ItemIndex)

        End If

        If rgOrganizationUsers.MasterTableView.Items.Count = 0 Then
            rgRoutingRules.Rebind()
            rgCategory.Rebind()
        End If

        If Organisationkey = "" Then
            If rgOrganizationUsers.Items.Count > 0 And rgOrganizationUsers.EditIndexes.Count = 0 And Not rgOrganizationUsers.MasterTableView.IsItemInserted And rgOrganizationUsers.SelectedIndexes.Count = 0 Then
                rgOrganizationUsers.Items(0).Selected = True
                rgOrganizationUsers.SelectedIndexes.Add(0)
                rgOrganizationUsers.Items(0).FireCommandEvent("RowClick", "")
                rgRoutingRules.Rebind()
            End If
        Else
            If rgOrganizationUsers.MasterTableView.FindItemByKeyValue("ORG_USR_ID", Convert.ToDecimal(Organisationkey)) IsNot Nothing Then
                rgOrganizationUsers.MasterTableView.FindItemByKeyValue("ORG_USR_ID", Convert.ToDecimal(Organisationkey)).Selected = True
                rgRoutingRules.Rebind()

                'rgOrganizationUsers.MasterTableView.FindItemByKeyValue("ORG_USR_ID", Convert.ToDecimal(Organisationkey)).FireCommandEvent("RowClick", "")

            End If

        End If
    End Sub

    Protected Sub rgRoutingRules_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRoutingRules.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgRoutingRules.AllowFilteringByColumn = True
            ClearFilterExpression(rgRoutingRules)
            rgRoutingRules.Rebind()
            TryCast(rgRoutingRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRoutingRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgRoutingRules.AllowFilteringByColumn = False
            rgRoutingRules.Rebind()
            TryCast(rgRoutingRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRoutingRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgRoutingRules)
        End If

        If e.CommandName = "InitInsert" Then
            rgRoutingRules.AllowFilteringByColumn = False
            ClearFilterExpression(rgRoutingRules)
            rgRoutingRules.MasterTableView.ClearSelectedItems()
            rgCategory.Rebind()
        End If

        If e.CommandName = "RowClick" Then
            rgCategory.Rebind()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkEditClaimFlag As CheckBox = DirectCast(e.Item.FindControl("chkEditClaimFlag"), CheckBox)
            Dim chkEditExternalFlag As CheckBox = DirectCast(e.Item.FindControl("chkEditExternalFlag"), CheckBox)
            Dim chkCounselFlag As CheckBox = DirectCast(e.Item.FindControl("chkCounselFlag"), CheckBox)
            Dim chkADSFlag As CheckBox = DirectCast(e.Item.FindControl("chkADSFlag"), CheckBox)
            Dim chkEditClaimUserFlag As CheckBox = DirectCast(e.Item.FindControl("chkEditClaimUserFlag"), CheckBox)
            Dim chkEditARUserFlag As CheckBox = DirectCast(e.Item.FindControl("chkEditARUserFlag"), CheckBox)
            Dim cbADSPreAuthFlag As CheckBox = DirectCast(e.Item.FindControl("cbADSPreAuthFlag"), CheckBox)
            Dim cbVoiUserFlag As CheckBox = DirectCast(e.Item.FindControl("cbVoiUserFlag"), CheckBox)
            EDSClaimRoutingRules.InsertParameters("PM_CLAIMS_FLAG").DefaultValue = IIf(chkEditClaimFlag.Checked, "Y", "N")
            EDSClaimRoutingRules.InsertParameters("EXTERNAL_CLAIMS_FLAG").DefaultValue = IIf(chkEditExternalFlag.Checked, "Y", "N")
            EDSClaimRoutingRules.InsertParameters("COUNSEL_CLAIMS_FLAG").DefaultValue = IIf(chkCounselFlag.Checked, "Y", "N")
            EDSClaimRoutingRules.InsertParameters("ADS_CLAIMS_FLAG").DefaultValue = IIf(chkADSFlag.Checked, "Y", "N")
            EDSClaimRoutingRules.InsertParameters("CLAIMS_ENTRY_USER_FLAG").DefaultValue = IIf(chkEditClaimUserFlag.Checked, "Y", "N")
            EDSClaimRoutingRules.InsertParameters("AR_USER_FLAG").DefaultValue = IIf(chkEditARUserFlag.Checked, "Y", "N")
            EDSClaimRoutingRules.InsertParameters("ADS_PRE_AUTH_FLAG").DefaultValue = IIf(cbADSPreAuthFlag.Checked = True, "Y", "N")
            EDSClaimRoutingRules.InsertParameters("VOI_USER_FLAG").DefaultValue = IIf(cbVoiUserFlag.Checked = True, "Y", "N")

            EDSClaimRoutingRules.UpdateParameters("PM_CLAIMS_FLAG").DefaultValue = IIf(chkEditClaimFlag.Checked, "Y", "N")
            EDSClaimRoutingRules.UpdateParameters("EXTERNAL_CLAIMS_FLAG").DefaultValue = IIf(chkEditExternalFlag.Checked, "Y", "N")
            EDSClaimRoutingRules.UpdateParameters("COUNSEL_CLAIMS_FLAG").DefaultValue = IIf(chkCounselFlag.Checked, "Y", "N")
            EDSClaimRoutingRules.UpdateParameters("ADS_CLAIMS_FLAG").DefaultValue = IIf(chkADSFlag.Checked, "Y", "N")
            EDSClaimRoutingRules.UpdateParameters("CLAIMS_ENTRY_USER_FLAG").DefaultValue = IIf(chkEditClaimUserFlag.Checked, "Y", "N")
            EDSClaimRoutingRules.UpdateParameters("AR_USER_FLAG").DefaultValue = IIf(chkEditARUserFlag.Checked, "Y", "N")
            EDSClaimRoutingRules.UpdateParameters("ADS_PRE_AUTH_FLAG").DefaultValue = IIf(cbADSPreAuthFlag.Checked = True, "Y", "N")
            EDSClaimRoutingRules.UpdateParameters("VOI_USER_FLAG").DefaultValue = IIf(cbVoiUserFlag.Checked = True, "Y", "N")
        End If

        If e.CommandName = "PerformInsert" Then
            Dim rcbGroup As RadComboBox = TryCast(e.Item.FindControl("ucGroupForGrid").FindControl("rcbGroup"), RadComboBox)
            EDSClaimRoutingRules.InsertParameters("GRP_ID").DefaultValue = rcbGroup.SelectedValue

        End If

      
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                RoutingKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("AMD_ROU_RUL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            RoutingKey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgRoutingRules.ClientSettings.Selecting.AllowRowSelect = False
            rgRoutingRules.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgRoutingRules.ClientSettings.Selecting.AllowRowSelect = True
            rgRoutingRules.ClientSettings.EnablePostBackOnRowClick = True
        End If



    End Sub

    Protected Sub rgRoutingRules_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgRoutingRules.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then

            Dim cmdItem As GridCommandItem = DirectCast(rgRoutingRules.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)


            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRoutingRules.MasterTableView.IsItemInserted Then
                Dim rcb As New Telerik.Web.UI.RadComboBox
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim ucGroupForGrid As UserControl = TryCast(item.FindControl("ucGroupForGrid"), UserControl)
                Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
                TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
                rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
            End If


            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkClaimRouting"), LinkButton).Text = "Edit Routing Rule : " + DataBinder.Eval(e.Item.DataItem, "GROUPS.GRP_NUM").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkClaimRouting"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkClaimRouting"), LinkButton).Style.Add("Cursor", "default")
            End If

            If (e.Item.IsInEditMode And rgRoutingRules.MasterTableView.IsItemInserted) Or e.Item.IsInEditMode Then

                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkClaimRouting As LinkButton = DirectCast(cmdItem.FindControl("lnkClaimRouting"), LinkButton)
                    DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                    lnkClaimRouting.OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                    TryCast(e.Item.FindControl("ucGroupForGrid").FindControl("rcbGroup"), RadComboBox).Width = 120
                    DirectCast(cmdItem.FindControl("lnkClaimRouting"), LinkButton).OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("lnkClaimRouting"), LinkButton).Style.Add("Cursor", "default")
                End If

            End If
         
            If rgRoutingRules.EditIndexes.Count > 0 Or rgRoutingRules.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteColumn").Controls(0), ImageButton).Visible = False
                End If

            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRoutingRules.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("ucGroupForGrid").FindControl("rcbGroup"), RadComboBox).TabIndex = 1
                    TryCast(e.Item.FindControl("ucGroupForGrid").FindControl("rcbGroup"), RadComboBox).Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 10
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 11
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRoutingRules.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    'Dim ClaimUserFlag As CheckBox = TryCast(edititem("CLAIMS_ENTRY_USER_FLAG").FindControl("chkEditClaimUserFlag"), CheckBox)
                    'ClaimUserFlag.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 10
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 11
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If
        End If

    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetOfficeKey(ByVal Grpid As String) As String
        Dim ConOfficekey As OracleConnection
        Dim CmdOffKey As New OracleCommand
        Dim l_Officekey As String = ""
        Dim l_ConnStr As New ConnString

        ConOfficekey = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Dim OfficeKey As String = String.Format(" SELECT " & _
                                                         " AMD_OFFICE_KEY " & _
                                                    " FROM " & _
                                                          " GROUPS " & _
                                                    " WHERE " & _
                                                          "GRP_ID ={0} ", Grpid)


            ConOfficekey.Open()
            CmdOffKey = New OracleCommand(OfficeKey, ConOfficekey)
            l_Officekey = CmdOffKey.ExecuteScalar().ToString

        Catch ex As Exception

        Finally
            CmdOffKey.Dispose()
            ConOfficekey.Close()
        End Try
        Return l_Officekey

    End Function

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgOrganizationUsers.MasterTableView.GetColumn("USERNAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOrganizationUsers.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOrganizationUsers.MasterTableView.GetColumn("LAST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRoutingRules.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRoutingRules.MasterTableView.GetColumn("AMD_OFFICE_KEY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRoutingRules.MasterTableView.GetColumn("CLAIMS_ENTRY_USER_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRoutingRules.MasterTableView.GetColumn("AR_USER_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRoutingRules.MasterTableView.GetColumn("PM_CLAIMS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRoutingRules.MasterTableView.GetColumn("EXTERNAL_CLAIMS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRoutingRules.MasterTableView.GetColumn("COUNSEL_CLAIMS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRoutingRules.MasterTableView.GetColumn("ADS_CLAIMS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRoutingRules.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub EDSClaimRoutingRules_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSClaimRoutingRules.Deleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub EDSClaimRoutingRules_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSClaimRoutingRules.Inserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If

        Else
            RoutingKey = DirectCast(e.Entity, PMAdmin.AMD_ROUTING_RULES).AMD_ROU_RUL_ID

        End If

    End Sub


    Protected Sub EDSClaimRoutingRules_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles EDSClaimRoutingRules.Selecting

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgRoutingRules.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgRoutingRules, e.DataSource.Where).ToUpper
            End If
        End If

        e.DataSource.Where += "it.ORG_USR_ID=" & If(rgOrganizationUsers.SelectedValue Is Nothing, "0", rgOrganizationUsers.SelectedValue)

    End Sub


    Protected Sub EDSClaimRoutingRules_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSClaimRoutingRules.Updated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            RoutingKey = DirectCast(e.Entity, PMAdmin.AMD_ROUTING_RULES).AMD_ROU_RUL_ID

        End If

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each RoutingCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf RoutingCol Is GridTemplateColumn Then
                Dim RoutingTemp As GridTemplateColumn = TryCast(RoutingCol, GridTemplateColumn)
                RoutingTemp.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgRoutingRules_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRoutingRules.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
        End If
    End Sub

    Protected Sub rgRoutingRules_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgRoutingRules.PreRender
        If rgRoutingRules.AllowFilteringByColumn Then
            TryCast(rgRoutingRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRoutingRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRoutingRules.AllowFilteringByColumn Then
            TryCast(rgRoutingRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRoutingRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRoutingRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
        If RoutingKey = "" Then
            If rgRoutingRules.Items.Count > 0 And rgRoutingRules.EditIndexes.Count = 0 And Not rgRoutingRules.MasterTableView.IsItemInserted And rgRoutingRules.SelectedIndexes.Count = 0 Then
                rgRoutingRules.Items(0).Selected = True
                rgRoutingRules.SelectedIndexes.Add(0)
                rgRoutingRules.Items(0).FireCommandEvent("RowClick", "")
                rgCategory.Rebind()
            End If
        Else
            If rgRoutingRules.MasterTableView.FindItemByKeyValue("AMD_ROU_RUL_ID", Convert.ToInt32(RoutingKey)) IsNot Nothing Then
                rgRoutingRules.MasterTableView.FindItemByKeyValue("AMD_ROU_RUL_ID", Convert.ToInt32(RoutingKey)).Selected = True
                rgCategory.Rebind()
            End If
        End If
        If rgRoutingRules.MasterTableView.Items.Count = 0 Then
            rgCategory.Rebind()
        End If
    End Sub

    Protected Sub rbDistribute_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbDistribute.Click
        con = New OracleConnection(l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim l_msg As OracleParameter

        Try
            con.Open()
            cmd = New OracleCommand("pm_claim_pkg.mng_distribute_txns", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 1040)
            l_msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_msg)
            cmd.ExecuteNonQuery()

            l_msg.Value = l_msg.Value.ToString().Trim()
            If l_msg.Value.ToString <> "SUCCESS" Then
                ramClaimRouting.Alert(l_msg.Value.ToString())
            Else
                ramClaimRouting.Alert("Successfully distributed to Active Users")
            End If

        Catch ex As Exception
            ramClaimRouting.Alert(ex.Message.ToString)
        Finally
            cmd.Dispose()
            con.Close()

        End Try
        rgOrganizationUsers.Rebind()
    End Sub

    Public Sub GetClaimsto(ByVal OrgID As String)
        Dim l_ConnStr As New ConnString
        Dim conGetClaim As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdGetClaim As New OracleCommand
        Dim l_msg As OracleParameter
        Dim result = ""


        Try
            conGetClaim.Open()
            cmdGetClaim = New OracleCommand("pm_claim_pkg.get_usr_txns", conGetClaim)
            cmdGetClaim.CommandType = Data.CommandType.StoredProcedure
            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 1040)
            cmdGetClaim.Parameters.Add("P_ORG_USR_ID", OracleType.Number).Value = OrgID
            l_msg.Direction = Data.ParameterDirection.Output
            cmdGetClaim.Parameters.Add(l_msg)
            cmdGetClaim.ExecuteNonQuery()
            l_msg.Value = l_msg.Value.ToString().Trim()
            result = l_msg.Value.ToString
            If result = "SUCCESS" Then
                ramClaimRouting.Alert("Transactions collected successfully from Users")
            ElseIf result = "INACTIVE_USER" Then
                ramClaimRouting.Alert("Please make the User active, for collecting the Transactions")
            Else
                ramClaimRouting.Alert(l_msg.Value.ToString())
            End If
        Catch ex As Exception
            ramClaimRouting.Alert(result)
        Finally
            cmdGetClaim.Dispose()
            conGetClaim.Close()
        End Try
        If result = "SUCCESS" Then
            rgOrganizationUsers.MasterTableView.FindItemByKeyValue("ORG_USR_ID", Convert.ToDecimal(OrgID)).Selected = True
            rgOrganizationUsers.MasterTableView.FindItemByKeyValue("ORG_USR_ID", Convert.ToDecimal(OrgID)).FireCommandEvent("RowClick", "")
            rgOrganizationUsers.Rebind()
        End If

    End Sub


    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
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
            CategoryKey = DirectCast(e.Entity, PMAdmin.PM_AR_CAT_ROUTE_USERS).PM_AR_CAT_ROU_USR_ID
        End If
    End Sub

    Protected Sub edsRoutingCategories_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRoutingCategories.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgCategory.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgCategory, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.AMD_ROU_RUL_ID=" & If(rgRoutingRules.SelectedValue Is Nothing, "0", rgRoutingRules.SelectedValue)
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
            hfSaveChanges.Value = "yes"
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
            CategoryKey = DirectCast(e.Entity, PMAdmin.PM_AR_CAT_ROUTE_USERS).PM_AR_CAT_ROU_USR_ID
        End If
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
End Class
