'================================================================================================================================
' Purpose : To Setup Network Card Details.

' Who             When           What
''--------        -------        -------
''Revathi.G        09-Oct-15      Intial
''Revathi.G        02-Nov-2015     To change the Filter Condition for Upper and Lower Case  
'' Yogesh R        12-Jan-2016     Fix the issue by updating the PTY_NUM column.
'' Palani R        27-Apr-2016     msg Parameter removed in global and moved to rbUpdate_Click event.
''Vignesh          12-Sep-2016     Added Stylesheet link.
'' Divya V         31-Mar-2020     Cloud Migration - Changed Varchar as char with size 2000
'' Priyadharshini P  15-Jan-2021   Changed char size as 500 for Cloud Migration

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient

Partial Class Cards_SetupNetworkCardDetails
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim SNkey As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsImages.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        edsNetworkCardDetails.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "CardsModel")
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsCards.asmx"))

        If hfPtyId.Value <> "" Then
            tdUpdateCancel.Style.Add("visibility", "visible")
        Else
            tdUpdateCancel.Style.Add("visibility", "hidden")
        End If
    End Sub

    Protected Sub edsNetworkCardDetails_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsNetworkCardDetails.Inserted, edsNetworkCardDetails.Updated
        If e.Exception Is Nothing Then
            SNkey = TryCast(e.Entity, CardsModel.NETWORK_CARD_DETAILS).NET_CRD_DET_ID
        End If
    End Sub

    Protected Sub edsNetworkCardDetails_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsNetworkCardDetails.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgNetworkCardDetails.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgNetworkCardDetails, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.PTY_ID = " & If(hfPtyId.Value = "", "0", hfPtyId.Value)
    End Sub

    Protected Sub rgNetworkCardDetails_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgNetworkCardDetails.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                SNkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("NET_CRD_DET_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            SNkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgNetworkCardDetails.ClientSettings.Selecting.AllowRowSelect = False
            rgNetworkCardDetails.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgNetworkCardDetails.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgNetworkCardDetails.AllowFilteringByColumn = False
            ClearFilterExpression(rgNetworkCardDetails)
            rgNetworkCardDetails.MasterTableView.ClearSelectedItems()
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If e.CommandName = "ShowFilter" Then
                rgNetworkCardDetails.AllowFilteringByColumn = True
                ClearFilterExpression(rgNetworkCardDetails)
                rgNetworkCardDetails.Rebind()
                TryCast(rgNetworkCardDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
                TryCast(rgNetworkCardDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf e.CommandName = "RemoveFilter" Then
                rgNetworkCardDetails.AllowFilteringByColumn = False
                rgNetworkCardDetails.Rebind()
                TryCast(rgNetworkCardDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
                TryCast(rgNetworkCardDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            ElseIf e.CommandName = "ClearFilter" Then
                ClearFilterExpression(rgNetworkCardDetails)
            End If
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each NetworkCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf NetworkCol Is GridTemplateColumn Then
                Dim NetworkClmn As GridTemplateColumn = TryCast(NetworkCol, GridTemplateColumn)
                NetworkClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgNetworkCardDetails_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgNetworkCardDetails.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
            Dim cmdItem As GridCommandItem = DirectCast(rgNetworkCardDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim btnDelete As ImageButton = TryCast(dataitem("DeleteColumn").Controls(0), ImageButton)

            'Hide edit and delete button while insert/edit           
            If rgNetworkCardDetails.EditIndexes.Count > 0 Or rgNetworkCardDetails.MasterTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkNetinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                lnkNetinsBtn.OnClientClick = "return false"
                lnkNetinsBtn.Style.Add("Cursor", "default")
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False

                If rgNetworkCardDetails.EditIndexes.Count > 0 Then
                    If rgNetworkCardDetails.EditIndexes(0) = e.Item.ItemIndex Then
                        lnkNetinsBtn.Text = "Edit Network Card Detail: " + DataBinder.Eval(e.Item.DataItem, "IMAGES.DESCRIPTION").ToString
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    btnDelete.Visible = False
                End If
            End If

            If Not e.Item.IsInEditMode Then
                Dim lblInfo1 As Label = TryCast(e.Item.FindControl("lblInfo1"), Label)
                Dim lnkInfo1Description As LinkButton = TryCast(e.Item.FindControl("lnkInfo1Description"), LinkButton)
                lnkInfo1Description.OnClientClick = String.Format("return lnkInfo1Description_OnClientClick(this, '{0}');", e.Item.ItemIndex)
                If lblInfo1.Text <> "" Then
                    lnkInfo1Description.Attributes.Add("NetInfo1Desc", DataBinder.Eval(e.Item.DataItem, "NET_INFO_1").ToString)
                    Dim NetInfo1Desc As String = DataBinder.Eval(e.Item.DataItem, "NET_INFO_1").ToString

                    If NetInfo1Desc.Length > 40 Then
                        lnkInfo1Description.Text = NetInfo1Desc.Substring(0, 40) + " ..."
                        lblInfo1.Visible = False
                    Else
                        lnkInfo1Description.Visible = False
                        lblInfo1.Visible = True
                    End If

                End If


                Dim lblInfo2 As Label = TryCast(e.Item.FindControl("lblInfo2"), Label)
                Dim lnkInfo2Description As LinkButton = TryCast(e.Item.FindControl("lnkInfo2Description"), LinkButton)
                lnkInfo2Description.OnClientClick = String.Format("return lnkInfo2Description_OnClientClick(this, '{0}');", e.Item.ItemIndex)
                If lblInfo2.Text <> "" Then
                    lnkInfo2Description.Attributes.Add("NetInfo2Desc", DataBinder.Eval(e.Item.DataItem, "NET_INFO_2").ToString)
                    Dim NetInfo2Desc As String = DataBinder.Eval(e.Item.DataItem, "NET_INFO_2").ToString

                    If NetInfo2Desc.Length > 40 Then
                        lnkInfo2Description.Text = NetInfo2Desc.Substring(0, 40) + " ..."
                        lblInfo2.Visible = False
                    Else
                        lnkInfo2Description.Visible = False
                        lblInfo2.Visible = True
                    End If
                End If



                Dim lblInfo3 As Label = TryCast(e.Item.FindControl("lblInfo3"), Label)
                Dim lnkInfo3Description As LinkButton = TryCast(e.Item.FindControl("lnkInfo3Description"), LinkButton)
                lnkInfo3Description.OnClientClick = String.Format("return lnkInfo3Description_OnClientClick(this, '{0}');", e.Item.ItemIndex)
                If lblInfo3.Text <> "" Then
                    lnkInfo3Description.Attributes.Add("NetInfo3Desc", DataBinder.Eval(e.Item.DataItem, "NET_INFO_3").ToString)
                    Dim NetInfo3Desc As String = DataBinder.Eval(e.Item.DataItem, "NET_INFO_3").ToString

                    If NetInfo3Desc.Length > 40 Then
                        lnkInfo3Description.Text = NetInfo3Desc.Substring(0, 40) + " ..."
                        lblInfo3.Visible = False
                    Else
                        lnkInfo3Description.Visible = False
                        lblInfo3.Visible = True
                    End If
                End If



                Dim lblInfo4 As Label = TryCast(e.Item.FindControl("lblInfo4"), Label)
                Dim lnkInfo4Description As LinkButton = TryCast(e.Item.FindControl("lnkInfo4Description"), LinkButton)
                lnkInfo4Description.OnClientClick = String.Format("return lnkInfo4Description_OnClientClick(this, '{0}');", e.Item.ItemIndex)
                If lblInfo4.Text <> "" Then
                    lnkInfo4Description.Attributes.Add("NetInfo4Desc", DataBinder.Eval(e.Item.DataItem, "NET_INFO_4").ToString)
                    Dim NetInfo4Desc As String = DataBinder.Eval(e.Item.DataItem, "NET_INFO_4").ToString

                    If NetInfo4Desc.Length > 40 Then
                        lnkInfo4Description.Text = NetInfo4Desc.Substring(0, 40) + " ..."
                        lblInfo4.Visible = False
                    Else
                        lnkInfo4Description.Visible = False
                        lblInfo4.Visible = True
                    End If
                End If


                Dim lblInfo5 As Label = TryCast(e.Item.FindControl("lblInfo5"), Label)
                Dim lnkInfo5Description As LinkButton = TryCast(e.Item.FindControl("lnkInfo5Description"), LinkButton)
                lnkInfo5Description.OnClientClick = String.Format("return lnkInfo5Description_OnClientClick(this, '{0}');", e.Item.ItemIndex)
                If lblInfo5.Text <> "" Then
                    lnkInfo5Description.Attributes.Add("NetInfo5Desc", DataBinder.Eval(e.Item.DataItem, "NET_INFO_5").ToString)
                    Dim NetInfo5Desc As String = DataBinder.Eval(e.Item.DataItem, "NET_INFO_5").ToString
                    If NetInfo5Desc.Length > 40 Then
                        lnkInfo5Description.Text = NetInfo5Desc.Substring(0, 40) + " ..."
                        lblInfo5.Visible = False
                    Else
                        lnkInfo5Description.Visible = False
                        lblInfo5.Visible = True
                    End If
                End If
            End If

        ElseIf TypeOf e.Item Is GridEditFormItem Then
            Dim editdataItem As GridEditFormItem = TryCast(e.Item, GridEditFormItem)
            If TryCast(editdataItem.FindControl("btnInsert"), ImageButton) IsNot Nothing Then
                TryCast(editdataItem.FindControl("btnInsert"), ImageButton).TabIndex = 16
                TryCast(editdataItem.FindControl("btnCancel"), ImageButton).TabIndex = 17
            End If

        ElseIf TypeOf e.Item Is GridCommandItem Then
            Dim cmdItem As GridCommandItem = DirectCast(rgNetworkCardDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkNetinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                lnkNetinsBtn.OnClientClick = "return false"
                lnkNetinsBtn.Style.Add("Cursor", "default")
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If
        End If

    End Sub

    Protected Sub rgNetworkCardDetails_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgNetworkCardDetails.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgNetworkCardDetails_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgNetworkCardDetails.ItemInserted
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

    Protected Sub rgNetworkCardDetails_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgNetworkCardDetails.ItemUpdated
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

    Protected Sub rgNetworkCardDetails_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgNetworkCardDetails.PreRender
        If SNkey = "" Then
            If rgNetworkCardDetails.Items.Count > 0 And rgNetworkCardDetails.EditIndexes.Count = 0 And Not rgNetworkCardDetails.MasterTableView.IsItemInserted And rgNetworkCardDetails.SelectedIndexes.Count = 0 Then
                rgNetworkCardDetails.Items(0).Selected = True
                rgNetworkCardDetails.SelectedIndexes.Add(0)
            End If
        Else
            If rgNetworkCardDetails.MasterTableView.FindItemByKeyValue("NET_CRD_DET_ID", Convert.ToInt32(SNkey)) IsNot Nothing Then
                rgNetworkCardDetails.MasterTableView.FindItemByKeyValue("NET_CRD_DET_ID", Convert.ToInt32(SNkey)).Selected = True
            End If
        End If

        If rgNetworkCardDetails.AllowFilteringByColumn Then
            TryCast(rgNetworkCardDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgNetworkCardDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgNetworkCardDetails.AllowFilteringByColumn Then
            TryCast(rgNetworkCardDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgNetworkCardDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgNetworkCardDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgNetworkCardDetails.MasterTableView.GetColumn("IMAGES.DESCRIPTION").CurrentFilterValue = "" Then
            rgNetworkCardDetails.MasterTableView.GetColumn("IMAGES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgNetworkCardDetails.MasterTableView.GetColumn("NET_INFO_1").CurrentFilterValue = "" Then
            rgNetworkCardDetails.MasterTableView.GetColumn("NET_INFO_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgNetworkCardDetails.MasterTableView.GetColumn("NET_INFO_2").CurrentFilterValue = "" Then
            rgNetworkCardDetails.MasterTableView.GetColumn("NET_INFO_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgNetworkCardDetails.MasterTableView.GetColumn("NET_INFO_3").CurrentFilterValue = "" Then
            rgNetworkCardDetails.MasterTableView.GetColumn("NET_INFO_3").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgNetworkCardDetails.MasterTableView.GetColumn("NET_INFO_4").CurrentFilterValue = "" Then
            rgNetworkCardDetails.MasterTableView.GetColumn("NET_INFO_4").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgNetworkCardDetails.MasterTableView.GetColumn("NET_INFO_5").CurrentFilterValue = "" Then
            rgNetworkCardDetails.MasterTableView.GetColumn("NET_INFO_5").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbUpdate_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbUpdate.Click
        Dim msg As OracleParameter
        If rtbPtyNum.Text <> "" Then
            Try
                Dim PtyNumQuery As String = " BEGIN " & _
                                                " UPDATE " & _
                                                      " parties " & _
                                                " SET " & _
                                                      " pty_num = :P_PTY_NUM " & _
                                                " WHERE " & _
                                                   " pty_id = :P_PTY_ID ; " & _
                                                  " :P_MESSAGE := 'SUCCESS' ; " & _
                                                " EXCEPTION " & _
                                                    " WHEN OTHERS THEN " & _
                                                        " :P_MESSAGE := 'ERROR IN UPDATION '|| SQLERRM ; " & _
                                                " END ;"
                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(PtyNumQuery, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_PTY_NUM", OracleType.VarChar, 12).Value = rtbPtyNum.Text
                cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = hfPtyId.Value

                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                msg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(msg)
                cmd.ExecuteNonQuery()

                msg.Value = msg.Value.ToString().Trim()
                If msg.Value <> "SUCCESS" Then
                    ramSetupNetworkCardDetails.Alert(msg.Value)
                End If

            Catch ex As Exception
                ramSetupNetworkCardDetails.Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub rbCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCancel.Click
        Dim sdr As OracleDataReader
        Try
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            cmd.Connection = con
            cmd.CommandText = " SELECT " & _
                                          " pty_num " & _
                               " FROM " & _
                                        " parties " & _
                               " WHERE " & _
                                        " pty_id=" & hfPtyId.Value
            con.Open()
            sdr = cmd.ExecuteReader()
            sdr.Read()
            If sdr.HasRows Then
                rtbPtyNum.Text = sdr("pty_num").ToString
                sdr.Close()
            End If
            sdr.Dispose()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub
End Class
