'=================================================================================================
''Purpose : To Update Parties and Dependents

''Who             When           What
''--------        -------        -----------------------
'' Shahithya       24-Dec-2014      Initial
'' Shahithya       17-Sep-2015      RadComboBox Changes (Added Filter="Startswith" Property)
'' Shahithya       23-Sep-2015      To add Cancel Image Button 
'' Shahithya       07-Oct-2015      Model Name = PartyModel
'' Shahithya       07-Oct-2015      Model Name = EmploymentModel
'' Shahithya       02-Nov-2015      Filter Changes MixedCase
'' Sridevi K R     27-May-2016      Revisit
'' Santhi          23-Feb-2017      Added Party Num column in Persons Search Window.
'' Santhi          11-Apr-2017      Set the party Num value as null while Opening the Persons window.
'' Rubina          16-Dec-2019      Added member_id column in GetPtyList,GetParties functions-Member ID changes. 
'' Poorna K        19-Mar-2020      Removed add and delete option for Dependent.
''================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services

Partial Class Admin_PartyMaster
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim l_Ptytyp As String
    Dim l_PtyDep As String
    Dim l_PtyGrpIns As String
    Dim PartyTypCount As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsparties.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PartyModel")
        edsPartyUsage.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PartyModel")
        edsPartyTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PartyModel")
        edsGroupInsured.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "EmploymentModel")
        ''  edsGroups.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "EmploymentModel")
        sdsContactOf.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsRelatedTo.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPartyPlans.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsPtyMasDependent.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "PartyModel")
        edsPtyMasRelat.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "PartyModel")
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        'rgPartyPlans.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.Top
        'rgRelatedTo.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.Top

        If rtsPartyMaster.SelectedTab.Value = "PtyAddress" Then
            Dim ucAddress As UserControl = DirectCast(Page.LoadControl("~/Tools/ucAddress.ascx"), Web.UI.UserControl)
            TryCast(ucAddress.FindControl("hfAdrContextId"), HiddenField).Value = "PTY_ID"
            TryCast(ucAddress.FindControl("hfAdrContextValue"), HiddenField).Value = hfMstPtyID.Value
            divPtyAddress.Controls.Add(ucAddress)
        ElseIf rtsPartyMaster.SelectedTab.Value = "PtyContactInfo" Then
            Dim ucPartyContactInfo As UserControl = DirectCast(Page.LoadControl("~/Tools/ucPartyContactInfo.ascx"), Web.UI.UserControl)
            TryCast(ucPartyContactInfo.FindControl("hfContactPtyId"), HiddenField).Value = hfMstPtyID.Value
            divPtyContacts.Controls.Add(ucPartyContactInfo)
        End If

        If Not Page.IsPostBack Then
            rtsPartyMaster_TabClick(rtsPartyMaster, New Telerik.Web.UI.RadTabStripEventArgs(rtsPartyMaster.SelectedTab))
        End If

    End Sub

    Protected Sub rtsPartyMaster_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsPartyMaster.TabClick
        If rtsPartyMaster.SelectedTab.Value = "PtyAddress" Then
            TryCast(divPtyAddress.Controls(1).FindControl("hfAdrContextValue"), HiddenField).Value = hfMstPtyID.Value
            TryCast(divPtyAddress.Controls(1).FindControl("rgAddress"), RadGrid).Rebind()
        ElseIf rtsPartyMaster.SelectedTab.Value = "PtyContactInfo" Then
            TryCast(divPtyContacts.Controls(1).FindControl("hfContactPtyId"), HiddenField).Value = hfMstPtyID.Value
            TryCast(divPtyContacts.Controls(1).FindControl("rgContactInfo"), RadGrid).Rebind()
        ElseIf rtsPartyMaster.SelectedTab.Value = "PtyTypes" Then
            rgPtyTyp.DataSourceID = "edsPartyUsage"
            rgPtyTyp.Rebind()
        ElseIf rtsPartyMaster.SelectedTab.Value = "PtyContactOf" Then
            rgContactOf.DataSourceID = "sdsContactOf"
            rgContactOf.Rebind()
        ElseIf rtsPartyMaster.SelectedTab.Value = "PtyPlans" Then
            rgPartyPlans.DataSourceID = "sdsPartyPlans"
            rgPartyPlans.Rebind()
        End If
    End Sub

    Protected Sub rgPtyTyp_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPtyTyp.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Ptytyp = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PTY_USG_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Ptytyp = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgPtyTyp.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPtyTyp.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgPtyTyp.AllowFilteringByColumn = False
            PtyMstClearFilter(rgPtyTyp)
            rgPtyTyp.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgPtyTyp.AllowFilteringByColumn = True
            rgPtyTyp.Rebind()
            TryCast(rgPtyTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPtyTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyLnkFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPtyTyp.AllowFilteringByColumn = False
            PtyMstClearFilter(rgPtyTyp)
            TryCast(rgPtyTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPtyTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyLnkFilter"), LinkButton).CommandName = "ShowFilter"
            rgPtyTyp.Rebind()
        ElseIf e.CommandName = "ClearFilter" Or e.CommandName = "Filter" Then
            rgPtyTyp.MasterTableView.FilterExpression = ""
            PtyMstClearFilter(rgPtyTyp)
            rgPtyTyp.Rebind()
            rgPtyTyp.AllowFilteringByColumn = True
        End If


    End Sub

    Protected Sub PtyMstClearFilter(filtergrid As RadGrid)
        For Each PtyMstCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf PtyMstCol Is GridColumn Then
                'Dim PtyMstClumn As GridTemplateColumn = TryCast(PtyMstCol, GridTemplateColumn)
                PtyMstCol.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPtyTyp_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPtyTyp.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPtyTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("PtyTypEditColumn").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgPtyTyp.EditIndexes.Count > 0 Or rgPtyTyp.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("PtyTypDelColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Party Type : " + DataBinder.Eval(e.Item.DataItem, "PARTY_TYPES.DESCRIPTION").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPtyLnkFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPtyClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkPtyLnkFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPtyClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''For Tab key Purpose while inserting 

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPtyTyp.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PARTY_TYPES.DESCRIPTION").FindControl("rcbDescription"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 22
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 23
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            ''For Tab key Purpose while updating

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPtyTyp.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PARTY_TYPES.DESCRIPTION").FindControl("rcbDescription"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 22
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 23
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgPtyTyp_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPtyTyp.ItemInserted
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim TypCode As String = TryCast(editItem.FindControl("rcbDescription"), RadComboBox).Text

        If PartyTypCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            rampPartyMaster.Alert(TypCode.ToUpper + " - Party Type already exists. ")
        Else
            If e.Exception IsNot Nothing Then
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

    Protected Sub rgPtyTyp_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPtyTyp.ItemUpdated

        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim TypCode As String = TryCast(editItem.FindControl("rcbDescription"), RadComboBox).Text

        If PartyTypCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            rampPartyMaster.Alert(TypCode.ToUpper + " - Party Type Already Exists. ")
        Else
            If e.Exception IsNot Nothing Then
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

    Protected Sub rgPtyTyp_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPtyTyp.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsPartyUsage_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPartyUsage.Inserted
        If e.Exception Is Nothing Then
            l_Ptytyp = TryCast(e.Entity, Model.PARTY_USAGES).PTY_USG_ID
        End If
    End Sub

    Protected Sub edsPartyUsage_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPartyUsage.Inserting
        Dim paraminsert = TryCast(e.Entity, Model.PARTY_USAGES)
        If paraminsert IsNot Nothing Then
            Try
                con.Open()
                Dim TypeQuery As String = " SELECT " & _
                                                " COUNT(*) " & _
                                            " FROM " & _
                                                " party_usages " & _
                                            " WHERE " & _
                                                " pty_typ_id = " & paraminsert.PTY_TYP_ID & _
                                                " AND pty_id = " & hfMstPtyID.Value

                cmd = New OracleCommand(TypeQuery, con)
                PartyTypCount = cmd.ExecuteScalar()
                If PartyTypCount <> "0" Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                rampPartyMaster.Alert(ex.Message)
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If
    End Sub

    Protected Sub edsPartyUsage_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPartyUsage.Updating
        Dim paramUpd = TryCast(e.Entity, Model.PARTY_USAGES)
        If paramUpd IsNot Nothing Then
            Try
                con.Open()
                Dim TypeQuery As String = " SELECT " & _
                                                " COUNT(*) " & _
                                            " FROM " & _
                                                " party_usages " & _
                                            " WHERE " & _
                                                " pty_typ_id = " & paramUpd.PTY_TYP_ID & _
                                                " AND pty_id = " & hfMstPtyID.Value

                cmd = New OracleCommand(TypeQuery, con)
                PartyTypCount = cmd.ExecuteScalar()
                If PartyTypCount <> "0" Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                rampPartyMaster.Alert(ex.Message)
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If
    End Sub

    Protected Sub edsPartyUsage_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPartyUsage.Updated
        If e.Exception Is Nothing Then
            l_Ptytyp = TryCast(e.Entity, Model.PARTY_USAGES).PTY_USG_ID
        End If
    End Sub

    Protected Sub edsPartyUsage_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPartyUsage.Selecting
        If hfMstPtyID.Value <> "" Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it.PTY_ID=" + hfMstPtyID.Value

            If rgPtyTyp.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgPtyTyp, e.DataSource.Where).ToUpper
            End If
        Else
            e.DataSource.Where += "it.PTY_ID=0"
        End If
    End Sub

    Protected Sub rgPtyTyp_PreRender(sender As Object, e As System.EventArgs) Handles rgPtyTyp.PreRender
        If rgPtyTyp.AllowFilteringByColumn Then
            TryCast(rgPtyTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPtyTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyLnkFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPtyTyp.AllowFilteringByColumn Then
            TryCast(rgPtyTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyLnkFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPtyTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPtyTyp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyClearFilter"), LinkButton).Visible = False
        End If

        If l_Ptytyp = "" Then
            If rgPtyTyp.MasterTableView.Items.Count <> 0 And rgPtyTyp.MasterTableView.IsItemInserted <> True Then
                If rgPtyTyp.SelectedIndexes.Count = 0 And rgPtyTyp.EditIndexes.Count = 0 Then
                    rgPtyTyp.SelectedIndexes.Add(0)
                    rgPtyTyp.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgPtyTyp.MasterTableView.FindItemByKeyValue("PTY_USG_ID", Convert.ToInt32(l_Ptytyp)) IsNot Nothing Then
                rgPtyTyp.MasterTableView.FindItemByKeyValue("PTY_USG_ID", Convert.ToInt32(l_Ptytyp)).Selected = True
            End If
        End If
    End Sub

    Protected Sub rgPtyMasDependents_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPtyMasDependents.ItemCommand

        If e.CommandName = "RowClick" Then
            If e.Item.ItemIndex <> -1 Then
                l_PtyDep = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PTY_REL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Then
            l_PtyDep = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgPtyMasDependents.AllowFilteringByColumn = True
            TryCast(rgPtyMasDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyDepLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPtyMasDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyDepLnkFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPtyMasDependents.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPtyMasDependents.AllowFilteringByColumn = False
            PtyMstClearFilter(rgPtyMasDependents)
            TryCast(rgPtyMasDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyDepLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPtyMasDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyDepLnkFilter"), LinkButton).CommandName = "ShowFilter"
            rgPtyMasDependents.Rebind()
        ElseIf e.CommandName = "ClearFilter" Or e.CommandName = "Filter" Then
            rgPtyMasDependents.MasterTableView.FilterExpression = ""
            PtyMstClearFilter(rgPtyMasDependents)
            rgPtyMasDependents.Rebind()
            rgPtyMasDependents.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub edsPtyMasDependent_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPtyMasDependent.Selecting
        If hfMstPtyID.Value <> "" Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it.PRINCIPAL_PTY_ID=" + hfMstPtyID.Value
            If rgPtyMasDependents.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgPtyMasDependents, e.DataSource.Where).ToUpper
            End If
        Else
            e.DataSource.Where += "it.PRINCIPAL_PTY_ID=0"
        End If
    End Sub

    Protected Sub rgPtyMasDependents_PreRender(sender As Object, e As System.EventArgs) Handles rgPtyMasDependents.PreRender

        If rgPtyMasDependents.AllowFilteringByColumn Then
            TryCast(rgPtyMasDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyDepLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPtyMasDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyDepLnkFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPtyMasDependents.AllowFilteringByColumn Then
            TryCast(rgPtyMasDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyDepLnkFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPtyMasDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyDepLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPtyMasDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPtyDepClearFilter"), LinkButton).Visible = False
        End If

        If l_PtyDep = "" Then
            If rgPtyMasDependents.MasterTableView.Items.Count <> 0 And rgPtyMasDependents.MasterTableView.IsItemInserted <> True Then
                If rgPtyMasDependents.SelectedIndexes.Count = 0 And rgPtyMasDependents.EditIndexes.Count = 0 Then
                    rgPtyMasDependents.SelectedIndexes.Add(0)
                    rgPtyMasDependents.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgPtyMasDependents.MasterTableView.FindItemByKeyValue("PTY_REL_ID", Convert.ToInt32(l_PtyDep)) IsNot Nothing Then
                rgPtyMasDependents.MasterTableView.FindItemByKeyValue("PTY_REL_ID", Convert.ToInt32(l_PtyDep)).Selected = True
            End If
        End If
    End Sub

    Protected Sub rgContactOf_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgContactOf.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgContactOf.AllowFilteringByColumn = True
            rgContactOf.Rebind()
            PtyMstClearFilter(rgContactOf)
            TryCast(rgContactOf.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgContactOf.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgContactOf.AllowFilteringByColumn = False
            PtyMstClearFilter(rgContactOf)
            TryCast(rgContactOf.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgContactOf.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            rgContactOf.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            rgContactOf.MasterTableView.FilterExpression = ""
            PtyMstClearFilter(rgContactOf)
            rgContactOf.Rebind()
            rgContactOf.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgContactOf_PreRender(sender As Object, e As System.EventArgs) Handles rgContactOf.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgContactOf.AllowFilteringByColumn Then
                TryCast(rgContactOf.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgContactOf.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgContactOf.AllowFilteringByColumn Then
                TryCast(rgContactOf.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgContactOf.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgContactOf.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContClearFilter"), LinkButton).Visible = False
            End If
        End If

        If rgContactOf.MasterTableView.Items.Count <> 0 And rgContactOf.MasterTableView.IsItemInserted <> True Then
            If rgContactOf.SelectedIndexes.Count = 0 And rgContactOf.EditIndexes.Count = 0 Then
                rgContactOf.SelectedIndexes.Add(0)
                rgContactOf.MasterTableView.Items(0).Selected = True
            End If
        End If

    End Sub

    Protected Sub rgGroupIns_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGroupIns.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_PtyGrpIns = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GRP_INS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_PtyGrpIns = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgGroupIns.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgGroupIns.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgGroupIns.AllowFilteringByColumn = False
            PtyMstClearFilter(rgGroupIns)
            rgGroupIns.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgGroupIns.AllowFilteringByColumn = True
            TryCast(rgGroupIns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgGroupIns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpLnkFilter"), LinkButton).CommandName = "RemoveFilter"
            rgGroupIns.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgGroupIns.AllowFilteringByColumn = False
            PtyMstClearFilter(rgGroupIns)
            TryCast(rgGroupIns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgGroupIns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpLnkFilter"), LinkButton).CommandName = "ShowFilter"
            rgGroupIns.Rebind()
        ElseIf e.CommandName = "ClearFilter" Or e.CommandName = "Filter" Then
            rgGroupIns.MasterTableView.FilterExpression = ""
            PtyMstClearFilter(rgGroupIns)
            rgGroupIns.Rebind()
            rgGroupIns.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgGroupIns_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgGroupIns.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgGroupIns.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("PtyGroupEditColumn").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgGroupIns.EditIndexes.Count > 0 Or rgGroupIns.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("PtyGroupsDelColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddGIBtn"), LinkButton).Text = "Edit Group : " + DataBinder.Eval(e.Item.DataItem, "GROUPS.GRP_NUM").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkGrpLnkFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkGrpClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddGIBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddGIBtn"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddGIBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkGrpLnkFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkGrpClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddGIBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddGIBtn"), LinkButton).Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridDataInsertItem Then
            TryCast(e.Item.FindControl("rntAnnualSalary"), RadNumericTextBox).Text = 0
        End If

        If TypeOf e.Item Is GridEditableItem And e.Item.IsInEditMode And rgGroupIns.MasterTableView.IsItemInserted Then
            Dim rcbGroup As RadComboBox = TryCast(e.Item.FindControl("ucGroupForGrid").FindControl("rcbGroup"), RadComboBox)
            rcbGroup.OnClientSelectedIndexChanged = "rcbGroupSelectedIndexChanged"
            rcbGroup.OnClientSelectedIndexChanging = "rcbGroup_OnClientSelectedIndexChanging"
            rcbGroup.Width = System.Web.UI.WebControls.Unit.Pixel(120)
            rcbGroup.TabIndex = "51"
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgGroupIns.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 55
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 56
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgGroupIns.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 55
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 56
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgGroupIns_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgGroupIns.ItemInserted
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

    Protected Sub rgGroupIns_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgGroupIns.ItemUpdated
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

    Protected Sub rgGroupIns_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgGroupIns.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgGroupIns_PreRender(sender As Object, e As System.EventArgs) Handles rgGroupIns.PreRender
        If rgGroupIns.AllowFilteringByColumn Then
            TryCast(rgGroupIns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgGroupIns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpLnkFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgGroupIns.AllowFilteringByColumn Then
            TryCast(rgGroupIns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpLnkFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgGroupIns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgGroupIns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpClearFilter"), LinkButton).Visible = False
        End If

        If l_PtyGrpIns = "" Then
            If rgGroupIns.MasterTableView.Items.Count <> 0 And rgGroupIns.MasterTableView.IsItemInserted <> True Then
                If rgGroupIns.SelectedIndexes.Count = 0 And rgPtyMasDependents.EditIndexes.Count = 0 Then
                    rgGroupIns.SelectedIndexes.Add(0)
                    rgGroupIns.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgGroupIns.MasterTableView.FindItemByKeyValue("GRP_INS_ID", Convert.ToInt32(l_PtyGrpIns)) IsNot Nothing Then
                rgGroupIns.MasterTableView.FindItemByKeyValue("GRP_INS_ID", Convert.ToInt32(l_PtyGrpIns)).Selected = True
            End If
        End If
    End Sub

    Protected Sub edsGroupInsured_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGroupInsured.Inserted
        If e.Exception Is Nothing Then
            l_PtyGrpIns = TryCast(e.Entity, EmploymentModel.GROUP_INSURED).GRP_INS_ID
        End If
    End Sub

    Protected Sub edsGroupInsured_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGroupInsured.Updated
        If e.Exception Is Nothing Then
            l_PtyGrpIns = TryCast(e.Entity, EmploymentModel.GROUP_INSURED).GRP_INS_ID
        End If
    End Sub

    Protected Sub edsGroupInsured_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsGroupInsured.Selecting
        If hfMstPtyID.Value <> "" Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it.PTY_ID=" + hfMstPtyID.Value
            If rgGroupIns.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgGroupIns, e.DataSource.Where).ToUpper
            End If
        Else
            e.DataSource.Where += "it.PTY_ID=0"
        End If
    End Sub

    Protected Sub rgPartyPlans_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPartyPlans.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgPartyPlans.AllowFilteringByColumn = True
            PtyMstClearFilter(rgPartyPlans)
            TryCast(rgPartyPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPartyPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPartyPlans.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPartyPlans.AllowFilteringByColumn = False
            PtyMstClearFilter(rgPartyPlans)
            TryCast(rgPartyPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPartyPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            rgPartyPlans.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            rgPartyPlans.MasterTableView.FilterExpression = ""
            PtyMstClearFilter(rgPartyPlans)
            rgPartyPlans.AllowFilteringByColumn = True
            rgPartyPlans.Rebind()
        End If

        If e.CommandName = "RebindGrid" Then
            rgPartyPlans.Rebind()
        End If

    End Sub

    Protected Sub rgPartyPlans_PreRender(sender As Object, e As System.EventArgs) Handles rgPartyPlans.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgPartyPlans.AllowFilteringByColumn Then
                TryCast(rgPartyPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgPartyPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgPartyPlans.AllowFilteringByColumn Then
                TryCast(rgPartyPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgPartyPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgPartyPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        If rgPartyPlans.MasterTableView.Items.Count <> 0 And rgPartyPlans.MasterTableView.IsItemInserted <> True Then
            If rgPartyPlans.SelectedIndexes.Count = 0 And rgPartyPlans.EditIndexes.Count = 0 Then
                rgPartyPlans.SelectedIndexes.Add(0)
                rgPartyPlans.MasterTableView.Items(0).Selected = True
            End If
        End If

    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender

        '' Party Types Grid **************************************
        If rgPtyTyp.MasterTableView.GetColumn("PARTY_TYPES.DESCRIPTION").CurrentFilterValue = "" Then
            rgPtyTyp.MasterTableView.GetColumn("PARTY_TYPES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        '' Dependants Grid ***************************************
        If rgPtyMasDependents.MasterTableView.GetColumn("RELATIONSHIP_TYPES.REL_CODE").CurrentFilterValue = "" Then
            rgPtyMasDependents.MasterTableView.GetColumn("RELATIONSHIP_TYPES.REL_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPtyMasDependents.MasterTableView.GetColumn("PARTIES.FID_SSN").CurrentFilterValue = "" Then
            rgPtyMasDependents.MasterTableView.GetColumn("PARTIES.FID_SSN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPtyMasDependents.MasterTableView.GetColumn("PARTIES.MEMBER_ID").CurrentFilterValue = "" Then
            rgPtyMasDependents.MasterTableView.GetColumn("PARTIES.MEMBER_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPtyMasDependents.MasterTableView.GetColumn("PARTIES.NAME").CurrentFilterValue = "" Then
            rgPtyMasDependents.MasterTableView.GetColumn("PARTIES.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPtyMasDependents.MasterTableView.GetColumn("PARTIES.FIRST_NAME").CurrentFilterValue = "" Then
            rgPtyMasDependents.MasterTableView.GetColumn("PARTIES.FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPtyMasDependents.MasterTableView.GetColumn("PARTIES.GENDER").CurrentFilterValue = "" Then
            rgPtyMasDependents.MasterTableView.GetColumn("PARTIES.GENDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPtyMasDependents.MasterTableView.GetColumn("PARTIES.BIRTH_DATE").CurrentFilterValue = "" Then
            rgPtyMasDependents.MasterTableView.GetColumn("PARTIES.BIRTH_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPtyMasDependents.MasterTableView.GetColumn("PARTIES.MARITAL_STATUS").CurrentFilterValue = "" Then
            rgPtyMasDependents.MasterTableView.GetColumn("PARTIES.MARITAL_STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPtyMasDependents.MasterTableView.GetColumn("CREATED_BY").CurrentFilterValue = "" Then
            rgPtyMasDependents.MasterTableView.GetColumn("CREATED_BY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPtyMasDependents.MasterTableView.GetColumn("CREATION_DATE").CurrentFilterValue = "" Then
            rgPtyMasDependents.MasterTableView.GetColumn("CREATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPtyMasDependents.MasterTableView.GetColumn("LAST_UPDATED_BY").CurrentFilterValue = "" Then
            rgPtyMasDependents.MasterTableView.GetColumn("LAST_UPDATED_BY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPtyMasDependents.MasterTableView.GetColumn("LAST_UPDATE_DATE").CurrentFilterValue = "" Then
            rgPtyMasDependents.MasterTableView.GetColumn("LAST_UPDATE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        '' Contact Of Grid *************************************************
        If rgContactOf.MasterTableView.GetColumn("CON_TYP_CODE").CurrentFilterValue = "" Then
            rgContactOf.MasterTableView.GetColumn("CON_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgContactOf.MasterTableView.GetColumn("ENTITY").CurrentFilterValue = "" Then
            rgContactOf.MasterTableView.GetColumn("ENTITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgContactOf.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgContactOf.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgContactOf.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgContactOf.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        '' Group insured Grid *************************************************
        If rgGroupIns.MasterTableView.GetColumn("GROUPS.GRP_NUM").CurrentFilterValue = "" Then
            rgGroupIns.MasterTableView.GetColumn("GROUPS.GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgGroupIns.MasterTableView.GetColumn("ANNUAL_SALARY").CurrentFilterValue = "" Then
            rgGroupIns.MasterTableView.GetColumn("ANNUAL_SALARY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgGroupIns.MasterTableView.GetColumn("HIRE_DATE").CurrentFilterValue = "" Then
            rgGroupIns.MasterTableView.GetColumn("HIRE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgGroupIns.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgGroupIns.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        '' Party Plans Grid ***************************************
        If rgPartyPlans.MasterTableView.GetColumn("GRP_NUM").CurrentFilterValue = "" Then
            rgPartyPlans.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPartyPlans.MasterTableView.GetColumn("PLN_NUM").CurrentFilterValue = "" Then
            rgPartyPlans.MasterTableView.GetColumn("PLN_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPartyPlans.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgPartyPlans.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPartyPlans.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgPartyPlans.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPartyPlans.MasterTableView.GetColumn("CREATED_BY").CurrentFilterValue = "" Then
            rgPartyPlans.MasterTableView.GetColumn("CREATED_BY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPartyPlans.MasterTableView.GetColumn("CREATION_DATE").CurrentFilterValue = "" Then
            rgPartyPlans.MasterTableView.GetColumn("CREATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPartyPlans.MasterTableView.GetColumn("LAST_UPDATED_BY").CurrentFilterValue = "" Then
            rgPartyPlans.MasterTableView.GetColumn("LAST_UPDATED_BY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPartyPlans.MasterTableView.GetColumn("LAST_UPDATE_DATE").CurrentFilterValue = "" Then
            rgPartyPlans.MasterTableView.GetColumn("LAST_UPDATE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

    End Sub

    Protected Sub rdfParties_ItemCommand(sender As Object, e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfParties.ItemCommand
        If e.CommandName = "Edit" Then
            rgPtyMasDependents.Rebind()
            rgGroupIns.Rebind()
        End If
    End Sub

    Protected Sub rdfParties_ItemDeleted(sender As Object, e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfParties.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
            End If
        End If
    End Sub

    Protected Sub rdfParties_ItemInserted(sender As Object, e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfParties.ItemInserted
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

    Protected Sub rdfParties_ItemUpdated(sender As Object, e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfParties.ItemUpdated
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

    Protected Sub rdfParties_PreRender(sender As Object, e As System.EventArgs) Handles rdfParties.PreRender
        If rdfParties.Items.Count > 0 Then
            rdfParties.Items(0).FireCommandEvent("Edit", "")
            rdfParties.Rebind()
        End If
    End Sub

    Protected Sub btnSelPtyMst_Click(sender As Object, e As System.EventArgs) Handles btnSelPtyMst.Click
        rdfParties.Rebind()
        rtsPartyMaster_TabClick(rtsPartyMaster, New Telerik.Web.UI.RadTabStripEventArgs(rtsPartyMaster.SelectedTab))
    End Sub

    Protected Sub edsparties_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsparties.Inserted
        Dim l_PtyMst = TryCast(e.Entity, Model.PARTIES)
        If Not l_PtyMst Is Nothing Then
            hfMstPtyID.Value = TryCast(e.Entity, Model.PARTIES).PTY_ID
        End If
    End Sub

    Protected Sub edsparties_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsparties.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        If hfMstPtyID.Value <> "" Then
            rdfParties.IsItemInserted = False
        End If
        e.DataSource.Where += "it.PTY_ID=" & If(hfMstPtyID.Value = "", "0", hfMstPtyID.Value)
    End Sub

    Protected Sub edsparties_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsparties.Updated
        Dim l_PtyMst = TryCast(e.Entity, Model.PARTIES)
        If Not l_PtyMst Is Nothing Then
            hfMstPtyID.Value = TryCast(e.Entity, Model.PARTIES).PTY_ID
        End If
    End Sub

    Protected Sub imgInsAddEmp_OnClick(sender As Object, e As System.EventArgs)
        hfMstPtyID.Value = ""
        rtsPartyMaster_TabClick(rtsPartyMaster, New Telerik.Web.UI.RadTabStripEventArgs(rtsPartyMaster.SelectedTab))
    End Sub

    '' Sridevi Added on 06-03-2016
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPtyList(ByVal pageIndex As String, ByVal sortExpression As String, ByVal filterExpression As String, ByVal grpID As String) As System.Collections.Generic.IList(Of Party)
        Dim conPty As New OracleConnection
        Dim l_connStr As New ConnString
        conPty.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdPty As New OracleCommand
        Dim daPty As New OracleDataAdapter
        Dim dsPty As New Data.DataSet
        Dim ptyList As New System.Collections.Generic.List(Of Party)
        Dim l_party As New Party
        Dim ErrMsg As String = ""
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " PtyNum, LastName, FirstName", sortExpression)
        fromRecNo = (pageIndex * 50) + 1
        toRecNo = fromRecNo + 49

        Try
            conPty.Open()
            query = " SELECT * FROM ( " &
                                                    " SELECT " &
                                                            " q.* " &
                                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                    " FROM ( " &
                                                            " SELECT " &
                                                                     " p.name	            LastName " &
                                                                     " , p.first_name	    FirstName	 " &
                                                                     " , p.fid_ssn	        SSN " &
                                                                     " , p.middle_initial   MI " &
                                                                     " , p.suffix           Suffix " &
                                                                     " , p.birth_date       DOB " &
                                                                     " , p.pty_id	        PtyID " &
                                                                     " , p.pty_num          PtyNum" &
                                                                     " , p.member_id        MemberID" &
                                                            " FROM " &
                                                                     " parties              p " &
                                                            " ORDER BY " &
                                                                     " PtyNum, LastName, FirstName " &
                                                        " ) q  WHERE  1 = 1 " & filterExpression.ToUpper &
                              " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo



            cmdPty = New OracleCommand(query, conPty)
            daPty.SelectCommand = cmdPty
            daPty.Fill(dsPty)

            cmdPty.Dispose()

            query = " SELECT COUNT(*) FROM ( " &
                                    " SELECT " &
                                            " q.* " &
                                    " FROM ( " &
                                            " SELECT " &
                                                     " p.name	            LastName " &
                                                     " , p.first_name	    FirstName	 " &
                                                     " , p.fid_ssn	        SSN " &
                                                     " , p.middle_initial   MI " &
                                                     " , p.suffix           Suffix " &
                                                     " , p.birth_date       DOB " &
                                                     " , p.pty_id	        PtyID " &
                                                     " , p.pty_num          PtyNum" &
                                                     " , p.member_id        MemberID" &
                                            " FROM " &
                                                     " parties              p " &
                                            " ORDER BY " &
                                                     " PtyNum, LastName, FirstName " &
                                        " ) q  WHERE  1 = 1 " & filterExpression.ToUpper &
              " ) "
            cmdPty = New OracleCommand(query, conPty)
            Dim partyCnt As Integer = cmdPty.ExecuteScalar

            For Each drPty As Data.DataRow In dsPty.Tables(0).Rows
                l_party = New Party
                l_party.LastName = drPty("LastName").ToString
                l_party.FirstName = drPty("FirstName").ToString
                l_party.SSN = drPty("SSN").ToString
                l_party.MI = drPty("MI").ToString
                l_party.Suffix = drPty("Suffix").ToString
                If drPty("DOB").ToString <> "" Then
                    l_party.DOB = Format(drPty("DOB"), "MM-dd-yyyy")
                End If
                l_party.PtyID = drPty("PtyID").ToString
                l_party.PtyNum = drPty("PtyNum").ToString
                l_party.MemberID = drPty("MemberID").ToString
                l_party.RowCount = partyCnt
                l_party.ErrMsg = "SUCCESS"
                ptyList.Add(l_party)
            Next
        Catch ex As Exception
            l_party = New Party
            l_party.ErrMsg = "Problem in retrieving party List. Please contact Administrator"
            ptyList.Add(l_party)
        Finally
            dsPty.Clear()
            daPty.Dispose()
            cmdPty.Dispose()
            conPty.Close()
        End Try

        Return ptyList
    End Function

    Public Class Party
        Private _LastName As String
        Private _FirstName As String
        Private _SSN As String
        Private _MI As String
        Private _Suffix As String
        Private _DOB As String
        Private _ptyID As String
        Private _STU_ID As String
        Private _StudentId As String
        Private _PtyNum As String
        Private _MemberID As String
        Private _RowCount As Integer
        Private _errMsg As String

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

        Public Property FirstName() As String
            Get
                Return Me._FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property

        Public Property SSN() As String
            Get
                Return Me._SSN
            End Get
            Set(ByVal value As String)
                If Me._SSN <> value Then
                    Me._SSN = value
                End If
            End Set
        End Property

        Public Property MI() As String
            Get
                Return Me._MI
            End Get
            Set(ByVal value As String)
                If Me._MI <> value Then
                    Me._MI = value
                End If
            End Set
        End Property

        Public Property Suffix() As String
            Get
                Return Me._Suffix
            End Get
            Set(ByVal value As String)
                If Me._Suffix <> value Then
                    Me._Suffix = value
                End If
            End Set
        End Property

        Public Property DOB() As String
            Get
                Return Me._DOB
            End Get
            Set(ByVal value As String)
                If Me._DOB <> value Then
                    Me._DOB = value
                End If
            End Set
        End Property

        Public Property PtyID() As String
            Get
                Return Me._ptyID
            End Get
            Set(ByVal value As String)
                If Me._ptyID <> value Then
                    Me._ptyID = value
                End If
            End Set
        End Property

        Public Property stu_id() As String
            Get
                Return Me._STU_ID
            End Get
            Set(ByVal value As String)
                If Me._STU_ID <> value Then
                    Me._STU_ID = value
                End If
            End Set
        End Property

        Public Property Student_id() As String
            Get
                Return Me._StudentId
            End Get
            Set(ByVal value As String)
                If Me._StudentId <> value Then
                    Me._StudentId = value
                End If
            End Set
        End Property

        Public Property PtyNum() As String
            Get
                Return Me._PtyNum
            End Get
            Set(ByVal value As String)
                If Me._PtyNum <> value Then
                    Me._PtyNum = value
                End If
            End Set
        End Property

        Public Property MemberID() As String
            Get
                Return Me._MemberID
            End Get
            Set(ByVal value As String)
                If Me._MemberID <> value Then
                    Me._MemberID = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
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

    '' Sridevi Added on 06-14-2016
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim l_connstr As New ConnString
        Dim matchStr As String = ""
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper

            If context("matchStr").ToString.StartsWith("%") Or context("matchStr").ToString.EndsWith("%") Then
                EnterKeyCond = String.Format(" ( p.fid_ssn like '{0}' OR p.member_id like '{0}' OR p.name like '{0}%' OR p.first_name like '{0}%' OR p.pty_num like '{0}%')", matchStr)
            Else
                EnterKeyCond = String.Format(" ( p.fid_ssn like '%{0}%' OR p.member_id like '%{0}%' OR p.name like '{0}%' OR p.first_name like '{0}%' OR p.pty_num like '{0}%')", matchStr)
            End If

            whereCond = " EXISTS ( " &
                                           " SELECT " &
                                               " 1 " &
                                           " FROM " &
                                               " party_usages              pu " &
                                               " JOIN party_types          pt  ON         ( pt.pty_typ_id = pu.pty_typ_id ) " &
                                           " WHERE " &
                                               " pu.pty_id = p.pty_id " &
                                               " AND pt.pty_typ_code = 'INS'" &
                                       " ) " &
                                       " AND p.pty_type = 'PER' " &
                                       " AND " &
                                           EnterKeyCond


        End If

        If whereCond <> "" Then
            query = " SELECT " &
                                        " p.name || NVL2(p.first_name, ', ' || p.first_name, '') || ' (' || p.pty_num || ') ' PartyName " &
                                        " , p.fid_ssn " &
                                        " , p.member_id " &
                                        " , p.name  " &
                                        " , p.first_name   " &
                                        " , DECODE(p.gender,'M','Male','F','Female') gender   " &
                                        " , TO_CHAR(p.birth_date,'MM-dd-yyyy')  birth_date " &
                                        " , p.marital_status   " &
                                        " , p.pty_id   " &
                                " FROM  " &
                                        " parties                  p  " &
                                " WHERE " &
                                        whereCond


            Dim con As New OracleConnection
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daParty As New OracleDataAdapter(cmd)
            Dim dtParty As New Data.DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daParty.Fill(dtParty)

                If endOffset > dtParty.Rows.Count Then
                    endOffset = dtParty.Rows.Count
                End If

                If endOffset = dtParty.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtParty.Rows(DataItem)("fid_ssn").ToString()
                    itemData.Value = dtParty.Rows(DataItem)("pty_id").ToString()
                    itemData.Attributes.Add("fid_ssn", dtParty.Rows(DataItem)("fid_ssn").ToString())
                    itemData.Attributes.Add("member_id", dtParty.Rows(DataItem)("member_id").ToString())
                    itemData.Attributes.Add("name", dtParty.Rows(DataItem)("name").ToString())
                    itemData.Attributes.Add("first_name", dtParty.Rows(DataItem)("first_name").ToString())
                    itemData.Attributes.Add("gender", dtParty.Rows(DataItem)("gender").ToString())
                    itemData.Attributes.Add("birth_date", dtParty.Rows(DataItem)("birth_date").ToString())
                    itemData.Attributes.Add("marital_status", dtParty.Rows(DataItem)("marital_status").ToString())
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("err_msg") = ex.Message.ToString.Remove("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtParty.Dispose()
                daParty.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class