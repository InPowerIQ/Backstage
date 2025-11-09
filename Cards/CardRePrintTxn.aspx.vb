'' Purpose : To Reprint Card Txns

''      Who                   When                What  
''   ----------             -----------           -------
''  Palani                  15-10-2015          Initial
''  Palani                  02-11-2015          To changed filter condition in all format.
''  Manimaran               12-Jan-2016         To Testing and modifing filter in Page_PreRender
''  Saranya. A              27-Apr-2016         Revisit with new documentation
''  Vignesh                 12-Sep-2016         Added Stylesheet Link.
''  B.Renuka                02-Jan-2020         Implemented member_id column and removed no_of_cards column.
''  Divya V                 31-Mar-2020         Cloud Migration - Changed Varchar as char with size 2000

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Cards_CardRePrintTxn
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Cards_CardRePrintTxn_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsCardRePrintTxns.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroupSelectedIndexChanged"
        rcbGroup.AutoPostBack = True
        AddHandler rcbGroup.SelectedIndexChanged, AddressOf rcbGroup_SelectedIndexChanged
        rcbGroup.OnClientTextChange = "rcbGroupTextChange"
    End Sub

    Protected Sub rcbGroup_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        Dim rcbGroup As RadComboBox = TryCast(sender, RadComboBox)
        If sender.SelectedValue <> "" Then
            rgReCardPrintTxn.Rebind()
            rcbGroup.Focus()
        Else
            rgReCardPrintTxn.Rebind()
        End If
    End Sub

    Protected Sub rbRePrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbRePrint.Click

        Dim ErrorMsg As OracleParameter
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim cardTxnID As String = ""

        For Each item As GridDataItem In rgReCardPrintTxn.SelectedItems
            If cardTxnID = "" Then
                cardTxnID = item.GetDataKeyValue("crd_txn_id")
            Else
                cardTxnID = cardTxnID & "," & item.GetDataKeyValue("crd_txn_id")
            End If
        Next

        Try
            Dim cardQuery As String = " BEGIN	" & _
                                                " INSERT INTO " & _
                                                            " card_txns ( " & _
                                                                        " CRD_TXN_ID   " & _
                                                                        " , COBRA_FLAG " & _
                                                                        " , PLAN_TYPES " & _
                                                                        " , NO_OF_CARDS " & _
                                                                        " , MAILTO_NAME " & _
                                                                        " , MAILTO_FIRST_NAME " & _
                                                                        " , MAILTO_ADDRESS1  " & _
                                                                        " , MAILTO_ADDRESS2 " & _
                                                                        " , MAILTO_ADDRESS3 " & _
                                                                        " , MAILTO_CITY  " & _
                                                                        " , MAILTO_STATE " & _
                                                                        " , MAILTO_ZIP  " & _
                                                                        " , RELATED_PTY_ID    " & _
                                                                        " , PRINCIPAL_PTY_ID " & _
                                                                        " , PLN_ID " & _
                                                                        " , TXN_SOURCE_TYPE " & _
                                                                        " , GRP_EMP_ADDRESS " & _
                                                                        " , REP_LOC_ID " & _
                                                                        " , CRD_TEMP_ID  " & _
                                                                        " , SOURCE_TXN_ID " & _
                                                                        " , GRP_ID " & _
                                                                        " , CARD_EFF_DATE " & _
                                                                        " , NETWORK_PTY_ID " & _
                                                                        " ) " & _
                                                            " SELECT  " & _
                                                                        " cla_crd_txn_seq.nextval " & _
                                                                        " , COBRA_FLAG " & _
                                                                        " , PLAN_TYPES " & _
                                                                        " , NO_OF_CARDS  " & _
                                                                        " , MAILTO_NAME  " & _
                                                                        " , MAILTO_FIRST_NAME " & _
                                                                        " , MAILTO_ADDRESS1 " & _
                                                                        " , MAILTO_ADDRESS2 " & _
                                                                        " , MAILTO_ADDRESS3 " & _
                                                                        " , MAILTO_CITY  " & _
                                                                        " , MAILTO_STATE " & _
                                                                        " , MAILTO_ZIP " & _
                                                                        " , RELATED_PTY_ID   " & _
                                                                        " , PRINCIPAL_PTY_ID " & _
                                                                        " , PLN_ID  " & _
                                                                        " , 'R' " & _
                                                                        " , GRP_EMP_ADDRESS " & _
                                                                        " , REP_LOC_ID " & _
                                                                        " , CRD_TEMP_ID   " & _
                                                                        " , CRD_TXN_ID " & _
                                                                        " , GRP_ID   " & _
                                                                        " , CARD_EFF_DATE " & _
                                                                        " , NETWORK_PTY_ID " & _
                                                                " FROM " & _
                                                                        " card_Txns " & _
                                                                " WHERE " & _
                                                                        " crd_txn_id IN ( " & cardTxnID & " ); " & _
                                                        " :P_MESSAGE :='SUCCESS'; " & _
                                            " EXCEPTION " & _
                                                " WHEN OTHERS THEN " & _
                                                        " :P_MESSAGE := 'Contact Administartor : ' || SQLERRM ; " & _
                                                        " ROLLBACK ; " & _
                                " END; "

            con.Open()
            cmd = New OracleCommand(cardQuery, con)
            cmd.CommandType = Data.CommandType.Text
            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)
            cmd.ExecuteNonQuery()
            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
            If ErrorMsg.Value <> "SUCCESS" Then
                ramralpCardReprintTxn.Alert(ErrorMsg.Value)
            Else
                ramralpCardReprintTxn.Alert("RePrint Card Txns Created ..")
                rgReCardPrintTxn.Rebind()
            End If
        Catch ex As Exception
            ramralpCardReprintTxn.Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rgReCardPrintTxn_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReCardPrintTxn.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgReCardPrintTxn.AllowFilteringByColumn = True
            CardTxnClearFilter(rgReCardPrintTxn)
            rgReCardPrintTxn.Rebind()
            TryCast(rgReCardPrintTxn.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCardTxnShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReCardPrintTxn.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCardTxnShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgReCardPrintTxn.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgReCardPrintTxn.AllowFilteringByColumn = False
            CardTxnClearFilter(rgReCardPrintTxn)
            rgReCardPrintTxn.Rebind()
            TryCast(rgReCardPrintTxn.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCardTxnShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReCardPrintTxn.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCardTxnShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            rgReCardPrintTxn.Rebind()
        End If
    End Sub

    Protected Sub CardTxnClearFilter(ByVal filtergrid As RadGrid)
        For Each CardTxnCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf CardTxnCol Is GridBoundColumn Then
                Dim CardTxnClumn As GridBoundColumn = TryCast(CardTxnCol, GridBoundColumn)
                CardTxnClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgReCardPrintTxn_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReCardPrintTxn.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgReCardPrintTxn.AllowFilteringByColumn Then
                TryCast(rgReCardPrintTxn.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCardTxnShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgReCardPrintTxn.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCardTxnShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgReCardPrintTxn.AllowFilteringByColumn Then
                TryCast(rgReCardPrintTxn.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCardTxnShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgReCardPrintTxn.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCardTxnShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgReCardPrintTxn.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCardTxnClearFilter"), LinkButton).Visible = False
            End If
        End If
        If rgReCardPrintTxn.MasterTableView.Items.Count <> 0 And rgReCardPrintTxn.SelectedItems.Count = 0 And Not rgReCardPrintTxn.MasterTableView.IsItemInserted Then
            rgReCardPrintTxn.SelectedIndexes.Add(0)
            rgReCardPrintTxn.Items(0).Selected = True
        End If
    End Sub

    Protected Sub btnGrpSelect_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnGrpSelect.Click
        rgReCardPrintTxn.Rebind()
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgReCardPrintTxn.MasterTableView.GetColumn("SSN").CurrentFilterValue = "" Then
            rgReCardPrintTxn.MasterTableView.GetColumn("SSN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReCardPrintTxn.MasterTableView.GetColumn("member_id").CurrentFilterValue = "" Then
            rgReCardPrintTxn.MasterTableView.GetColumn("member_id").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReCardPrintTxn.MasterTableView.GetColumn("dep").CurrentFilterValue = "" Then
            rgReCardPrintTxn.MasterTableView.GetColumn("dep").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReCardPrintTxn.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgReCardPrintTxn.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReCardPrintTxn.MasterTableView.GetColumn("first_Name").CurrentFilterValue = "" Then
            rgReCardPrintTxn.MasterTableView.GetColumn("first_Name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReCardPrintTxn.MasterTableView.GetColumn("network").CurrentFilterValue = "" Then
            rgReCardPrintTxn.MasterTableView.GetColumn("network").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReCardPrintTxn.MasterTableView.GetColumn("cardeffdate").CurrentFilterValue = "" Then
            rgReCardPrintTxn.MasterTableView.GetColumn("cardeffdate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgReCardPrintTxn.MasterTableView.GetColumn("grp_emp_address").CurrentFilterValue = "" Then
            rgReCardPrintTxn.MasterTableView.GetColumn("grp_emp_address").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReCardPrintTxn.MasterTableView.GetColumn("txn_src_type").CurrentFilterValue = "" Then
            rgReCardPrintTxn.MasterTableView.GetColumn("txn_src_type").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReCardPrintTxn.MasterTableView.GetColumn("grp_emp_address").CurrentFilterValue = "" Then
            rgReCardPrintTxn.MasterTableView.GetColumn("grp_emp_address").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReCardPrintTxn.MasterTableView.GetColumn("card_batch_id").CurrentFilterValue = "" Then
            rgReCardPrintTxn.MasterTableView.GetColumn("card_batch_id").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgReCardPrintTxn.MasterTableView.GetColumn("grp_emp_address").CurrentFilterValue = "" Then
            rgReCardPrintTxn.MasterTableView.GetColumn("grp_emp_address").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReCardPrintTxn.MasterTableView.GetColumn("rep_loc_code").CurrentFilterValue = "" Then
            rgReCardPrintTxn.MasterTableView.GetColumn("rep_loc_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReCardPrintTxn.MasterTableView.GetColumn("pln_num").CurrentFilterValue = "" Then
            rgReCardPrintTxn.MasterTableView.GetColumn("pln_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReCardPrintTxn.MasterTableView.GetColumn("emp_name").CurrentFilterValue = "" Then
            rgReCardPrintTxn.MasterTableView.GetColumn("emp_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReCardPrintTxn.MasterTableView.GetColumn("emp_first_name").CurrentFilterValue = "" Then
            rgReCardPrintTxn.MasterTableView.GetColumn("emp_first_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
