'========================================================================
' Purpose : Network Filling Address
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
''Saranya       06-Oct-14      Initial 
''   
''Vigneshwari   06-Oct-2015    Change the Entity AdminModel to AdmPartiesModel 
''
''Saranya A     02-Nov-2015    Made Changes for filter
''
''Arantxa J     21-Jul-2016    Revisit
''
''Freeda S N    05-Jan-2017    Added F8 options.
''
''Sridevi K R   25-Mar-2020     Changed OracleOutputParameter datatype from Varchar To Char For Cloud migration
''
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_Network_Filling_Address
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim rejInelID As String

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgNetworkFillingAddress.MasterTableView.GetColumn("PATIENT_NETWORK").CurrentFilterValue = "" Then
            rgNetworkFillingAddress.MasterTableView.GetColumn("PATIENT_NETWORK").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgNetworkFillingAddress.MasterTableView.GetColumn("INE_CODE_GROUP").CurrentFilterValue = "" Then
            rgNetworkFillingAddress.MasterTableView.GetColumn("INE_CODE_GROUP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgNetworkFillingAddress.MasterTableView.GetColumn("FUNDING_TYPE").CurrentFilterValue = "" Then
            rgNetworkFillingAddress.MasterTableView.GetColumn("FUNDING_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgNetworkFillingAddress.MasterTableView.GetColumn("NETWORK_FILING_ADDRESS").CurrentFilterValue = "" Then
            rgNetworkFillingAddress.MasterTableView.GetColumn("NETWORK_FILING_ADDRESS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsNetworkFilingAddress.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each NetworkFillingAddressCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf NetworkFillingAddressCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(NetworkFillingAddressCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgNetworkFillingAddress_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgNetworkFillingAddress.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                rejInelID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("rej_inel_id").ToString
            End If
            If e.CommandName = "RebindGrid" Then
                rejInelID = ""
            End If
        End If

        If e.CommandName = "Update" Then
            Dim l_msg As OracleParameter
            Dim con As New OracleConnection
            Dim cmd As OracleCommand
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            Try

                Dim query As String = "BEGIN " & _
                                          " UPDATE " & _
                                              " vw_edi_auto_ine_codes " & _
                                          " SET " & _
                                              " network_filing_address=:P_NETWORK_FILING_ADDRESS " & _
                                          " WHERE " & _
                                              " rej_inel_id=:P_REJ_INEL_ID;" & _
                                        " :P_MESSAGE := 'SUCCESS'; " & _
                                        " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                        "   :P_MESSAGE := 'PROBLEM IN UPDATING ADDRESS - ' || SQLERRM ; " & _
                                        " END; "
                con.Open()
                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_NETWORK_FILING_ADDRESS", OracleType.VarChar, 1024).Value = TryCast(e.Item.FindControl("rtbFillingAddress"), RadTextBox).Text
                cmd.Parameters.Add("P_REJ_INEL_ID", OracleType.Int32, 10).Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("rej_inel_id").ToString
                l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                l_msg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(l_msg)
                cmd.ExecuteNonQuery()

                '' Added by Sridevi On 03-27-2020
                l_msg.Value = l_msg.Value.ToString().Trim()

                con.Close()
            Catch ex As Exception
                ramNetworkFillingAddress.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            rgNetworkFillingAddress.Rebind()
            rgNetworkFillingAddress.MasterTableView.ClearEditItems()
            rejInelID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("rej_inel_id").ToString
        End If

        If e.CommandName = "ShowFilter" Then
            rgNetworkFillingAddress.AllowFilteringByColumn = True
            ClearFilterExpression(rgNetworkFillingAddress)
            rgNetworkFillingAddress.Rebind()
            TryCast(rgNetworkFillingAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgNetworkFillingAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgNetworkFillingAddress.AllowFilteringByColumn = False
            rgNetworkFillingAddress.Rebind()
            TryCast(rgNetworkFillingAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgNetworkFillingAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgNetworkFillingAddress)
        End If

    End Sub

    Protected Sub rgNetworkFillingAddress_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgNetworkFillingAddress.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            'Hide edit button while edit
            If rgNetworkFillingAddress.EditIndexes.Count > 0 Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                End If

            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("NETWORK_FILING_ADDRESS").FindControl("rtbFillingAddress"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgNetworkFillingAddress_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgNetworkFillingAddress.ItemUpdated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgNetworkFillingAddress_PreRender(sender As Object, e As System.EventArgs) Handles rgNetworkFillingAddress.PreRender
        If rejInelID = "" Then
            If rgNetworkFillingAddress.MasterTableView.Items.Count <> 0 And rgNetworkFillingAddress.SelectedIndexes.Count = 0 And rgNetworkFillingAddress.EditIndexes.Count = 0 And Not rgNetworkFillingAddress.MasterTableView.IsItemInserted Then
                rgNetworkFillingAddress.SelectedIndexes.Add(0)
                rgNetworkFillingAddress.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgNetworkFillingAddress.MasterTableView.FindItemByKeyValue("rej_inel_id", Convert.ToDecimal(rejInelID)) IsNot Nothing Then
                rgNetworkFillingAddress.MasterTableView.FindItemByKeyValue("rej_inel_id", Convert.ToDecimal(rejInelID)).Selected = True
            End If
        End If

        If rgNetworkFillingAddress.AllowFilteringByColumn Then
            TryCast(rgNetworkFillingAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgNetworkFillingAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgNetworkFillingAddress.AllowFilteringByColumn Then
            TryCast(rgNetworkFillingAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgNetworkFillingAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgNetworkFillingAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgNetworkFillingAddress_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbNetworkFillingAddress.Click
        If rgNetworkFillingAddress.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each item As GridFilteringItem In rgNetworkFillingAddress.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
