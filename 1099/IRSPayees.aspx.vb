'=====================================================================================
'' Purpose : IRS Payees information for 1099.
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Karthik              02-Feb-2016           Initial
''
''  Vignesh              12-Sep-2016           Added Stylesheet Link.
''
''  Vijayalakshmi        20-Sep-2016           Added LoadingPanel for View Attachment in W9Attachment grid
''
''  Karthik              06-Oct-2016           Changed ucAttachment to ucClientAttachments and related changes.
''
''  Sangeetha M          08-Apr-2020            Change the datatype of oracleparameter from 'varchar' into 'char'. Double the Char size
''                                              , to fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''
''  Nandini R           28-Sep-2022             Added new tabs - Assigned Providers and ACH Agreements for EFT.
'=====================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Partial Class _1099_IRSPayees
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/ws1099.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsIRSPayees.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "IRSPayees")
        edsIRSPayeeProviders.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "IRSPayees")
        edsAttachments.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "IRSPayees")
        sdsACHAttachments.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    Protected Sub rdfIRSPayees_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfIRSPayees.ItemCommand
        If e.CommandName = "InitInsert" Then
            hfIRSPayeeID.Value = ""
        End If
    End Sub

    Protected Sub rdfIRSPayees_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfIRSPayees.PreRender
        If rdfIRSPayees.Items.Count > 0 Then
            rdfIRSPayees.Items(0).FireCommandEvent("Edit", "")
            hfInsYear.Value = TryCast(rdfIRSPayees.Items(0).FindControl("rntbYear"), RadNumericTextBox).Text
        Else
            rdfIRSPayees.IsItemInserted = True
            hfInsYear.Value = ""
        End If
        rdfIRSPayees.Rebind()
        rgIRSPayeeProviders.Rebind()
        rgAttachments.Rebind()
        rgACHAttachments.Rebind()
    End Sub

    Protected Sub rgIRSPayeeProviders_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgIRSPayeeProviders.ItemCommand
        If e.CommandName = "InitInsert" Then
            rgIRSPayeeProviders.AllowFilteringByColumn = False
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues
            newValues.Remove("PARTIES.NAME")
            newValues.Remove("PARTIES.FIRST_NAME")
            newValues.Remove("ADDRESS")
        ElseIf e.CommandName = "ShowFilter" Then
            rgIRSPayeeProviders.AllowFilteringByColumn = True
            rgIRSPayeeProviders.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgIRSPayeeProviders.AllowFilteringByColumn = False
            rgAssProvClearFilter(rgIRSPayeeProviders)
            rgIRSPayeeProviders.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            rgAssProvClearFilter(rgIRSPayeeProviders)
        End If
    End Sub

    Protected Sub rgIRSPayeeProviders_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgIRSPayeeProviders.ItemDataBound

        If TypeOf (e.Item) Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            TryCast(dataItem("Delete").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete - {0}?');", TryCast(dataItem.FindControl("lblName"), Label).Text)
            Dim imgAttachment As ImageButton = TryCast(dataItem.FindControl("imgAttachment"), ImageButton)
            imgAttachment.OnClientClick = String.Format("return imgAttachment_OnClientClick('{0}','{1}')", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PTY_ID").ToString(), e.Item.ItemIndex)

            Dim query As String
            Dim ErrMsg, Address As OracleParameter

            query = " BEGIN " &
                        " FOR rec IN( " &
                            " SELECT " &
                                " SUBSTR(a.address_1,1,40) || ',' || a.city || ',' || a.state || '' || a.zip address_text " &
                            " FROM " &
                                " addresses a " &
                                " JOIN address_types aat ON (aat.add_type_id = a.add_type_id) " &
                            " WHERE " &
                                " aat.add_type_code = 'BILLTO' " &
                                " AND a.pty_id = :P_PTY_ID " &
                                " AND a.effective_date <= NVL(a.termination_date, a.effective_date) " &
                            " ORDER BY " &
                                " a.effective_date DESC " &
                                " ,a.active_flag desc " &
                            " )LOOP " &
                            " :P_ADDRESS := rec.address_text ; " &
                            " EXIT ; " &
                        " END LOOP rec ; " &
                        " :P_MESSAGE := 'SUCCESS' ; " &
                    " EXCEPTION " &
                        " WHEN NO_DATA_FOUND THEN " &
                            " :P_MESSAGE := 'NO_DATA_FOUND' ; " &
                        " WHEN TOO_MANY_ROWS THEN " &
                            " :P_MESSAGE := 'TOO_MANY_ROWS' ; " &
                        " WHEN OTHERS THEN " &
                            " :P_MESSAGE := 'Contact Administartor : ' || SQLERRM ; " &
                    " END ; "
            Try
                con.Open()
                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_PTY_ID", OracleType.Number).Value = TryCast(e.Item, GridDataItem).GetDataKeyValue("PTY_ID")
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                Address = New OracleParameter("P_ADDRESS", OracleType.Char, 2000)
                Address.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(Address)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                Address.Value = Address.Value.ToString().Trim()
                If ErrMsg.Value = "SUCCESS" Then
                    TryCast(e.Item.FindControl("lblAddress"), Label).Text = Address.Value
                ElseIf ErrMsg.Value = "TOO_MANY_ROWS" Then
                    ramIRSPayees.Alert("Too Many Billing Addresses found for this Party ID:" + TryCast(e.Item, GridDataItem).GetDataKeyValue("PTY_ID"))
                Else
                    ramIRSPayees.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
                End If
            Catch ex As Exception
                ramIRSPayees.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub rgAssProvClearFilter(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
            If TypeOf ProviderCol Is GridBoundColumn Then
                Dim ProviderClmn As GridBoundColumn = TryCast(ProviderCol, GridBoundColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsIRSPayees_Deleting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsIRSPayees.Deleting
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            If Not e.Exception.InnerException Is Nothing Then
                ramIRSPayees.Alert(e.Exception.InnerException.Message.ToString.Replace("""", "'"))
            Else
                ramIRSPayees.Alert(e.Exception.Message.ToString.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsIRSPayees_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIRSPayees.Deleted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            If Not e.Exception.InnerException Is Nothing Then
                ramIRSPayees.Alert(e.Exception.InnerException.Message.ToString.Replace("""", "'"))
            Else
                ramIRSPayees.Alert(e.Exception.Message.ToString.Replace("""", "'"))
            End If
        Else
            hfIRSPayeeID.Value = ""
        End If
    End Sub

    Protected Sub edsIRSPayees_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsIRSPayees.Inserting
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            If Not e.Exception.InnerException Is Nothing Then
                ramIRSPayees.Alert(e.Exception.InnerException.Message.ToString.Replace("""", "'"))
            Else
                ramIRSPayees.Alert(e.Exception.Message.ToString.Replace("""", "'"))
            End If
        Else
            TryCast(e.Entity, IRSPayees.IRS_PAYEES).FOREIGN_CORP_FLAG = IIf(TryCast(rdfIRSPayees.InsertItem.FindControl("cbInsForCorp"), CheckBox).Checked = True, "Y", "N")
            TryCast(e.Entity, IRSPayees.IRS_PAYEES).SECOND_TIN_NOTICE = IIf(TryCast(rdfIRSPayees.InsertItem.FindControl("cbInsSecNotice"), CheckBox).Checked = True, "Y", "N")
            TryCast(e.Entity, IRSPayees.IRS_PAYEES).GENERATE_FLAG = IIf(TryCast(rdfIRSPayees.InsertItem.FindControl("cbIns1099"), CheckBox).Checked = True, "Y", "N")
            TryCast(e.Entity, IRSPayees.IRS_PAYEES).W9_VERIFIED = IIf(TryCast(rdfIRSPayees.InsertItem.FindControl("cbInsW9Verified"), CheckBox).Checked = True, "Y", "N")
            TryCast(e.Entity, IRSPayees.IRS_PAYEES).ADDRESS_VERIFIED = IIf(TryCast(rdfIRSPayees.InsertItem.FindControl("cbInsAddVer"), CheckBox).Checked = True, "Y", "N")
            TryCast(e.Entity, IRSPayees.IRS_PAYEES).USER_CAN_UPDATE = "Y"
        End If
    End Sub

    Protected Sub edsIRSPayees_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIRSPayees.Inserted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            If Not e.Exception.InnerException Is Nothing Then
                ramIRSPayees.Alert(e.Exception.InnerException.Message.ToString.Replace("""", "'"))
            Else
                ramIRSPayees.Alert(e.Exception.Message.ToString.Replace("""", "'"))
            End If
        Else
            hfIRSPayeeID.Value = TryCast(e.Entity, IRSPayees.IRS_PAYEES).IRS_PAYEE_ID
            hfInsYear.Value = TryCast(e.Entity, IRSPayees.IRS_PAYEES).IRS_YEAR
        End If
    End Sub

    Protected Sub edsIRSPayees_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsIRSPayees.Updating
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            If Not e.Exception.InnerException Is Nothing Then
                ramIRSPayees.Alert(e.Exception.InnerException.Message.ToString.Replace("""", "'"))
            Else
                ramIRSPayees.Alert(e.Exception.Message.ToString.Replace("""", "'"))
            End If
        Else
            TryCast(e.Entity, IRSPayees.IRS_PAYEES).FOREIGN_CORP_FLAG = IIf(TryCast(rdfIRSPayees.Items(0).FindControl("cbForCorp"), CheckBox).Checked = True, "Y", "N")
            TryCast(e.Entity, IRSPayees.IRS_PAYEES).SECOND_TIN_NOTICE = IIf(TryCast(rdfIRSPayees.Items(0).FindControl("cbSecNotice"), CheckBox).Checked = True, "Y", "N")
            TryCast(e.Entity, IRSPayees.IRS_PAYEES).GENERATE_FLAG = IIf(TryCast(rdfIRSPayees.Items(0).FindControl("cb1099"), CheckBox).Checked = True, "Y", "N")
            TryCast(e.Entity, IRSPayees.IRS_PAYEES).W9_VERIFIED = IIf(TryCast(rdfIRSPayees.Items(0).FindControl("cbW9Verified"), CheckBox).Checked = True, "Y", "N")
            TryCast(e.Entity, IRSPayees.IRS_PAYEES).ADDRESS_VERIFIED = IIf(TryCast(rdfIRSPayees.Items(0).FindControl("cbAddVer"), CheckBox).Checked = True, "Y", "N")
        End If
    End Sub

    Protected Sub edsIRSPayees_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIRSPayees.Updated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            If Not e.Exception.InnerException Is Nothing Then
                ramIRSPayees.Alert(e.Exception.InnerException.Message.ToString.Replace("""", "'"))
            Else
                ramIRSPayees.Alert(e.Exception.Message.ToString.Replace("""", "'"))
            End If
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetProvidersList(ByVal payee_tin As String, ByVal sortExpression As String, ByVal filterCond As String) As Generic.List(Of Providers)
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim ProvidersList As New System.Collections.Generic.List(Of Providers)
        Dim daProviders As New OracleDataAdapter
        Dim dtProviders As New DataTable
        Dim l_prov As New Providers

        If sortExpression = "" Then
            sortExpression = "p.name"
        End If

        query = " SELECT " &
                    " p.name " &
                    " ,p.first_name " &
                    " ,p.pty_id " &
                " FROM " &
                    " parties p " &
                " WHERE " &
                    " p.fid_ssn = '" & payee_tin & "'" &
                    " AND NOT EXISTS (select 1 from irs_payee_providers where pty_id = p.pty_id) " & filterCond.ToUpper &
                " ORDER BY " & sortExpression

        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            daProviders.SelectCommand = cmd
            daProviders.Fill(dtProviders)

            For Each drProv As DataRow In dtProviders.Rows
                l_prov = New Providers
                l_prov.Name = drProv("name").ToString
                l_prov.FirstName = drProv("first_name").ToString
                l_prov.PtyID = drProv("pty_id").ToString
                l_prov.ErrMsg = "SUCCESS"
                ProvidersList.Add(l_prov)
            Next
        Catch ex As Exception
            l_prov = New Providers
            l_prov.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ProvidersList.Add(l_prov)
        Finally
            dtProviders.Dispose()
            daProviders.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ProvidersList
    End Function

    Public Class Providers
        Private _Name As String
        Private _FirstName As String
        Private _PtyID As String
        Private _ErrMsg As String

        Public Property Name As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property

        Public Property FirstName As String
            Get
                Return _FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property

        Public Property PtyID As String
            Get
                Return Me._PtyID
            End Get
            Set(ByVal value As String)
                If Me._PtyID <> value Then
                    Me._PtyID = value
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
    End Class

    Protected Sub rbHiddenForPostBack_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbHiddenForPostBack.Click
        rdfIRSPayees.IsItemInserted = False
        rdfIRSPayees.Rebind()
    End Sub

    Protected Sub edsIRSPayeeProviders_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIRSPayeeProviders.Deleted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            If Not e.Exception.InnerException Is Nothing Then
                ramIRSPayees.Alert(e.Exception.InnerException.Message.ToString.Replace("""", "'"))
            Else
                ramIRSPayees.Alert(e.Exception.Message.ToString.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsIRSPayeeProviders_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIRSPayeeProviders.Updated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            If Not e.Exception.InnerException Is Nothing Then
                ramIRSPayees.Alert(e.Exception.InnerException.Message.ToString.Replace("""", "'"))
            Else
                ramIRSPayees.Alert(e.Exception.Message.ToString.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsIRSPayeeProviders_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIRSPayeeProviders.Inserted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            If Not e.Exception.InnerException Is Nothing Then
                ramIRSPayees.Alert(e.Exception.InnerException.Message.ToString.Replace("""", "'"))
            Else
                ramIRSPayees.Alert(e.Exception.Message.ToString.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsIRSPayeeProviders_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsIRSPayeeProviders.Inserting
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            If Not e.Exception.InnerException Is Nothing Then
                ramIRSPayees.Alert(e.Exception.InnerException.Message.ToString.Replace("""", "'"))
            Else
                ramIRSPayees.Alert(e.Exception.Message.ToString.Replace("""", "'"))
            End If
        Else
            TryCast(e.Entity, IRSPayees.IRS_PAYEE_PROVIDERS).IRS_PAYEE_ID = hfIRSPayeeID.Value
            TryCast(e.Entity, IRSPayees.IRS_PAYEE_PROVIDERS).USER_CAN_UPDATE = "Y"
        End If
    End Sub

    Protected Sub edsAttachments_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAttachments.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgAttachments.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgAttachments, e.DataSource.Where).ToUpper
            End If
        End If
        If rdfIRSPayees.Items.Count = 0 Then
            e.DataSource.Where += "it.ATT_ID = 0"
        Else
            e.DataSource.Where += " EXISTS( " &
                                        " SELECT " &
                                            " p.pty_id " &
                                        " FROM " &
                                            " parties AS p " &
                                        " WHERE " &
                                            " p.pty_id = it.pty_id " &
                                            " AND p.fid_ssn = '" & If(rdfIRSPayees.Items.Count = 0, String.Empty, TryCast(rdfIRSPayees.Items(0).FindControl("rtbTin"), RadTextBox).Text) & "'" &
                                        " ) " &
                                        " AND it.ATTACHMENT_TYPES.att_typ_code = 'PROV_W9' "
        End If
    End Sub

    Protected Sub rgAttachments_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAttachments.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgAttachments.AllowFilteringByColumn = True
            rgAttachments.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAttachments.AllowFilteringByColumn = False
            rgAssProvClearFilter(rgAttachments)
            rgAttachments.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            rgAssProvClearFilter(rgAttachments)
        End If
    End Sub

    Protected Sub rgAttachments_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAttachments.ItemDataBound
        If TypeOf (e.Item) Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim ibViewAttachment As ImageButton = TryCast(dataItem.FindControl("ibViewAttachment"), ImageButton)
            ibViewAttachment.OnClientClick = String.Format("return ibViewAttachmentPayees_OnClientClick('{0}','{1}')", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ATT_ID").ToString(), e.Item.ItemIndex)
        End If
    End Sub

    Protected Sub rgIRSPayeeProviders_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgIRSPayeeProviders.PreRender
        If hfSelItemIndexForAttach.Value <> "" Then
            rgIRSPayeeProviders.MasterTableView.Items(hfSelItemIndexForAttach.Value).Selected = True
        End If
        If rgIRSPayeeProviders.AllowFilteringByColumn Then
            TryCast(rgIRSPayeeProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgIRSPayeeProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgIRSPayeeProviders.AllowFilteringByColumn Then
            TryCast(rgIRSPayeeProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgIRSPayeeProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgIRSPayeeProviders.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecClearFilter"), LinkButton).Visible = False
        End If
        If rgIRSPayeeProviders.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgIRSPayeeProviders.MasterTableView.GetColumn("NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgIRSPayeeProviders.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterValue = "" Then
            rgIRSPayeeProviders.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgIRSPayeeProviders.MasterTableView.GetColumn("PTY_ID").CurrentFilterValue = "" Then
            rgIRSPayeeProviders.MasterTableView.GetColumn("PTY_ID").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub edsIRSPayeeProviders_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsIRSPayeeProviders.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgIRSPayeeProviders.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgIRSPayeeProviders, e.DataSource.Where).ToUpper
            End If
        End If
        If hfIRSPayeeID.Value <> "" Then
            e.DataSource.Where += "it.IRS_PAYEE_ID =" + hfIRSPayeeID.Value
        Else
            e.DataSource.Where += "it.IRS_PAYEE_ID=0"
        End If
    End Sub

    Protected Sub rgAttachments_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAttachments.PreRender
        If rgAttachments.AllowFilteringByColumn Then
            TryCast(rgAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAttFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAttFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAttachments.AllowFilteringByColumn Then
            TryCast(rgAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAttFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAttFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAttClearFilter"), LinkButton).Visible = False
        End If
        If rgAttachments.MasterTableView.GetColumn("PTY_ID").CurrentFilterValue = "" Then
            rgAttachments.MasterTableView.GetColumn("PTY_ID").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAttachments.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgAttachments.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgAttachments.MasterTableView.GetColumn("CREATION_DATE").CurrentFilterValue = "" Then
            rgAttachments.MasterTableView.GetColumn("CREATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function EditACHAgreements(ByVal achID As String) As String
        Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim retVal As String = ""
        Dim query As String = ""
        Try
            con.Open()
            If achID <> "" Then
                query = " SELECT COUNT(*) FROM era_transactions WHERE cli_ach_agr_id = :P_ACH_AGR_ID OR prov_ach_agr_id = :P_ACH_AGR_ID  "
                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_ACH_AGR_ID", OracleType.Number, 10).Value = achID
                retVal = cmd.ExecuteScalar
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal
    End Function

    Public Class ACHAgreements
        Private _achID As String
        Public Property achID() As String
            Get
                Return Me._achID
            End Get
            Set(ByVal value As String)
                If Me._achID <> value Then
                    Me._achID = value
                End If
            End Set
        End Property
    End Class

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each RoutingCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf RoutingCol Is GridTemplateColumn Then
                Dim RoutingTemp As GridTemplateColumn = TryCast(RoutingCol, GridTemplateColumn)
                RoutingTemp.CurrentFilterValue = String.Empty
            End If
            If TypeOf RoutingCol Is GridBoundColumn Then
                Dim RoutingTemp As GridBoundColumn = TryCast(RoutingCol, GridBoundColumn)
                RoutingTemp.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgACHAttachments_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgACHAttachments.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgACHAttachments.AllowFilteringByColumn Then
                TryCast(rgACHAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbACHAttFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgACHAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbACHAttFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgACHAttachments.AllowFilteringByColumn Then
                TryCast(rgACHAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbACHAttFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgACHAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbACHAttFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgACHAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbACHAttClearFilter"), LinkButton).Visible = False
            End If
        End If
        If rgACHAttachments.MasterTableView.GetColumn("ach_agr_id").CurrentFilterValue = "" Then
            rgACHAttachments.MasterTableView.GetColumn("ach_agr_id").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgACHAttachments.MasterTableView.GetColumn("description").CurrentFilterValue = "" Then
            rgACHAttachments.MasterTableView.GetColumn("description").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgACHAttachments.MasterTableView.GetColumn("creation_date").CurrentFilterValue = "" Then
            rgACHAttachments.MasterTableView.GetColumn("creation_date").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub rgACHAttachments_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgACHAttachments.ItemDataBound
        If TypeOf (e.Item) Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim ibViewACHAttachment As ImageButton = TryCast(dataItem.FindControl("ibViewACHAttachment"), ImageButton)
            ibViewACHAttachment.OnClientClick = String.Format("return ibViewACHAttachment_OnClientClick('{0}','{1}')", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("att_id").ToString(), e.Item.ItemIndex)
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgACHAttachments.AllowFilteringByColumn Then
                TryCast(rgACHAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbACHAttFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgACHAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbACHAttFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgACHAttachments.AllowFilteringByColumn Then
                TryCast(rgACHAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbACHAttFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgACHAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbACHAttFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgACHAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbACHAttClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgACHAttachments_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACHAttachments.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgACHAttachments.AllowFilteringByColumn = True
            rgACHAttachments.Rebind()
            TryCast(rgACHAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbACHAttFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgACHAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbACHAttFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgACHAttachments.AllowFilteringByColumn = False
            ClearFilterExpression(rgACHAttachments)
            rgACHAttachments.Rebind()
            TryCast(rgACHAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbACHAttFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgACHAttachments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbACHAttFilter"), LinkButton).CommandName = "RemoveFilter"
            rgACHAttachments.AllowFilteringByColumn = False
        ElseIf e.CommandName = "ClearFilter" Or e.CommandName = "RebindGrid" Then
            ClearFilterExpression(rgACHAttachments)
        End If
    End Sub
End Class