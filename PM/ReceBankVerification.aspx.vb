'=====================================================================================
'' Purpose : Receipt Bank Verification
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Prasanna               25-May-2015          Initial
''  
'' Vigneshwari             24-Aug-2015          Remove MyConnstr in sdsReceiptBankVerify
''
'' Jaiyanthi               18-Sep-2015          Set show filter and hide Filter And did Drop down changes for tab selection
''
'' Jeyashree               09-Oct-2015          Added Page_Unload Event  
''
'' Vijayalakshmi           06-Nov-2015          Added grp_id parameter in get_carrier_name() 
''
'' Vijayalakshmi           11-Nov-2015          Added left join condition in groups table
''
'' Vijayalakshmi           12-Nov-2015          Added confirmation for clicking verify and unverify link button
''
'' Vigneshwari             02-Decc-2015         Addded Carrier Address columns
''
'' Prem                    21-Jan-2016          Added new payment_types in drop down filter 
''                                              Codes added for if Session is out redirect welcomescreen.
''
'' Jaiyanthi               15-Feb-2016          Query Changed in sdsReceiptBankVerify and Show filter and Hide filter width changed.
''
'' Balkis                  29-Jun-2016          Modify this page to verify multiple receipts.
''
'' Vignesh Babu.S.S        15-Dec-2016          To Add F8 Option for rgReceipts Grid.
''
'' Balkis                  21-Feb-2017          Added Export to excel option.
''
''Nathiya                  22-Mar-2018          Added new Payment Type (CREDITCARD).
''
''Miranda, K. Jusmitha     08-Apr-2020          Changed 'Varchar' to 'Char' and doubled the size- Oracle migration
'==========================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Drawing

Partial Class PM_ReceBankVerification
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As OracleCommand
    Dim l_ConnStr As New ConnString
    Dim IsShowVerified As Boolean = False
    Dim PM_REC_ID As String



    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' Added by Prem on 21-Jan-2016 - Begin
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        '' Added by Prem on 21-Jan-2016 - End
        sdsReceiptBankVerify.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        '' Added By Vignesh Babu.S.S on 12-15-2016 
        If Not Page.IsPostBack Then
            BindRecords()
        End If
    End Sub

    '' Modified By Vignesh Babu.S.S on 12-15-2016
    Protected Sub chkShowVerified_OnCheckedChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        IsShowVerified = TryCast(sender, CheckBox).Checked
        If IsShowVerified = True Then
            rgReceipts.GroupingEnabled = False
            If rgReceipts.MasterTableView.FilterExpression = "" Then
                rgReceipts.MasterTableView.GetColumn("PostEditCmdClmn").Visible = False
            Else
                rgReceipts.MasterTableView.GetColumn("PostEditCmdClmn").Visible = False
            End If
            imgExpExcel.Visible = False
        Else
            rgReceipts.GroupingEnabled = True
            rgReceipts.MasterTableView.GetColumn("PostEditCmdClmn").Visible = True
            imgExpExcel.Visible = True
        End If

        'rgReceipts.Rebind()
        BindRecords()
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgReceipts.MasterTableView.GetColumn("pm_rec_bch_date").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("pm_rec_bch_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgReceipts.MasterTableView.GetColumn("grp_name").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("grp_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("ins_carr_name").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("ins_carr_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("payment_type").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("payment_type").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgReceipts.MasterTableView.GetColumn("document_num").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("document_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("amount").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("amount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgReceipts.MasterTableView.GetColumn("billing_memo").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("billing_memo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("grp_num").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("ins_carr_address_1").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("ins_carr_address_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("ins_carr_address_2").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("ins_carr_address_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("ins_carr_city").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("ins_carr_city").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("ins_carr_state").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("ins_carr_state").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("ins_carr_zip").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("ins_carr_zip").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgReceipts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReceipts.ItemCommand
        IsShowVerified = TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("chkShowVerified"), CheckBox).Checked

        If e.CommandName = "VERIFIED" Or e.CommandName = "NEW" Then
            UpdateStatus(rgReceipts.MasterTableView.DataKeyValues(e.Item.ItemIndex)("pm_rec_id"), e.CommandName)
        ElseIf e.CommandName = "VERIFY_ALL" Then
            Dim grpHeaderItem As GridGroupHeaderItem = e.Item

            If grpHeaderItem.HasChildItems Then
                Dim pmRcptID As String = ""
                Dim children As GridItem() = grpHeaderItem.GetChildItems()

                For Each child As GridDataItem In children
                    Dim childItem As GridDataItem = TryCast(child, GridDataItem)
                    If pmRcptID = "" Then
                        pmRcptID = childItem.GetDataKeyValue("pm_rec_id")
                    Else
                        pmRcptID = pmRcptID & ", " & childItem.GetDataKeyValue("pm_rec_id").ToString
                    End If
                Next

                UpdateStatus(pmRcptID, "VERIFIED")
            End If
        ElseIf e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PM_REC_ID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pm_rec_id").ToString
            End If
        ElseIf e.CommandName = "Update" Then
            UpdateAmount(rgReceipts.MasterTableView.DataKeyValues(e.Item.ItemIndex)("pm_rec_id"), TryCast(e.Item.FindControl("rntbAmount"), RadNumericTextBox).Value)
        ElseIf e.CommandName = "Filter" Then
            If IsShowVerified = True Then
                If rgReceipts.MasterTableView.GetColumn("pm_rec_bch_date").CurrentFilterValue = "" And rgReceipts.MasterTableView.GetColumn("grp_name").CurrentFilterValue = "" And rgReceipts.MasterTableView.GetColumn("ins_carr_name").CurrentFilterValue = "" And rgReceipts.MasterTableView.GetColumn("payment_type").CurrentFilterValue = "" And rgReceipts.MasterTableView.GetColumn("document_num").CurrentFilterValue = "" And rgReceipts.MasterTableView.GetColumn("amount").CurrentFilterValue = "" And rgReceipts.MasterTableView.GetColumn("billing_memo").CurrentFilterValue = "" And rgReceipts.MasterTableView.GetColumn("grp_num").CurrentFilterValue = "" And rgReceipts.MasterTableView.GetColumn("ins_carr_address_1").CurrentFilterValue = "" And rgReceipts.MasterTableView.GetColumn("ins_carr_address_2").CurrentFilterValue = "" And rgReceipts.MasterTableView.GetColumn("ins_carr_city").CurrentFilterValue = "" And rgReceipts.MasterTableView.GetColumn("ins_carr_state").CurrentFilterValue = "" And rgReceipts.MasterTableView.GetColumn("ins_carr_zip").CurrentFilterValue = "" Then
                    '' Commented By Vignesh Babu.S.S on 12-15-2016
                    'sdsReceiptBankVerify.SelectParameters("P_SHOW_VERIFIED").DefaultValue = " "
                Else
                    'sdsReceiptBankVerify.SelectParameters("P_SHOW_VERIFIED").DefaultValue = "Y"
                End If
                rgReceipts.MasterTableView.GetColumn("PostEditCmdClmn").Visible = False
            Else
                rgReceipts.MasterTableView.GetColumn("PostEditCmdClmn").Visible = True
            End If
        End If

        If e.CommandName = "Edit" Then
            rgReceipts.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgReceipts.ClientSettings.Selecting.AllowRowSelect = True
        End If

        '' Modified By Vignesh Babu.S.S on 12-15-2016
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            Dim cmdItem As GridCommandItem = DirectCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.CommandName = "ShowFilter" Then
                rgReceipts.AllowFilteringByColumn = True
                ClearFilterExpression(rgReceipts)
                'rgReceipts.Rebind()
                BindRecords()
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

            ElseIf e.CommandName = "RemoveFilter" Then
                rgReceipts.AllowFilteringByColumn = False
                hfFilterExp.Value = ""
                'rgReceipts.Rebind()
                hfERAFlag.Value = ""
                hfpayment_type.Value = ""
                BindRecords()
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            ElseIf e.CommandName = "ClearFilter" Then
                ClearFilterExpression(rgReceipts)
                hfFilterExp.Value = ""
                hfERAFlag.Value = ""
                hfpayment_type.Value = ""
                BindRecords()
            ElseIf e.CommandName <> "RowClick" Then
                If TypeOf e.Item Is GridFilteringItem Then
                    If TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbERAFlag"), RadComboBox).SelectedValue <> "" Then
                        hfERAFlag.Value = ""
                        hfERAFlag.Value = TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbERAFlag"), RadComboBox).SelectedValue
                    End If
                    If TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbImaPaymentType"), RadComboBox).SelectedValue <> "" Then
                        hfpayment_type.Value = ""
                        hfpayment_type.Value = TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbImaPaymentType"), RadComboBox).SelectedValue
                    End If
                End If
                BindRecords()
            End If
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each VerifyCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf VerifyCol Is GridTemplateColumn Then
                Dim VerifyTemp As GridTemplateColumn = TryCast(VerifyCol, GridTemplateColumn)
                VerifyTemp.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    '' Update the Amount
    Public Sub UpdateAmount(ByVal l_pm_rec_id As String, ByVal l_amount As String)
        Dim l_errMsg As OracleParameter
        Try

            con = New OracleConnection(l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            Dim l_query As String = " BEGIN " & _
                                        " UPDATE " & _
                                            " pm_receipts " & _
                                        " SET " & _
                                            " AMOUNT = :P_AMOUNT " & _
                                        " WHERE " & _
                                            " pm_rec_id = :P_PM_REC_ID ; " & _
                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := SQLERRM ;  " & _
                                                " ROLLBACK ; " & _
                                    " END; "

            con.Open()
            cmd = New OracleCommand(l_query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 15).Value = l_pm_rec_id
            cmd.Parameters.Add("P_AMOUNT", OracleType.Number, 15).Value = l_amount
            l_errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            l_errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_errMsg)
            cmd.ExecuteNonQuery()
            l_errMsg.Value = l_errMsg.Value.ToString().Trim()
            If l_errMsg.Value <> "SUCCESS" Then
                ramReceBankVerify.Alert(l_errMsg.Value)
            End If
        Catch ex As Exception
            ramReceBankVerify.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    'Update the status
    Public Sub UpdateStatus(ByVal l_pm_rec_id As String, ByVal l_status As String)
        Dim l_errMsg As OracleParameter
        Try

            con = New OracleConnection(l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            Dim l_query As String = " BEGIN " & _
                                        " UPDATE " & _
                                            " pm_receipts " & _
                                        " SET " & _
                                            " STATUS = :P_STATUS " & _
                                        " WHERE " & _
                                            " pm_rec_id IN ( " & l_pm_rec_id & " ) ; " & _
                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := SQLERRM ;  " & _
                                                " ROLLBACK ; " & _
                                    " END; "

            con.Open()
            cmd = New OracleCommand(l_query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 60).Value = l_status
            l_errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            l_errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_errMsg)
            cmd.ExecuteNonQuery()
            l_errMsg.Value = l_errMsg.Value.ToString().Trim()
            If l_errMsg.Value <> "SUCCESS" Then
                ramReceBankVerify.Alert(l_errMsg.Value)
            End If
        Catch ex As Exception
            ramReceBankVerify.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        'rgReceipts.Rebind()
    End Sub

    '' Modified By Vignesh Babu.S.S on 12-15-2016
    Protected Sub rgReceipts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgReceipts.ItemDataBound
        If TypeOf e.Item Is GridFilteringItem Then
            If hfERAFlag.Value <> "" Then
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbERAFlag"), RadComboBox).SelectedValue = hfERAFlag.Value
            End If
            If hfpayment_type.Value <> "" Then
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbImaPaymentType"), RadComboBox).SelectedValue = hfpayment_type.Value
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            TryCast(e.Item.FindControl("lnkVerified"), LinkButton).OnClientClick = String.Format("return lnkVerified_OnClientClick(this, '{0}');", e.Item.ItemIndex)
            TryCast(e.Item.FindControl("lnkUnverified"), LinkButton).OnClientClick = String.Format("return lnkUnverified_OnClientClick(this, '{0}');", e.Item.ItemIndex)
            TryCast(e.Item.FindControl("imgbtnAttach"), ImageButton).OnClientClick = String.Format("return imgbtnAttach_OnClientClick(this, '{0}');", e.Item.ItemIndex)

            If rgReceipts.EditIndexes.Count > 0 Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("PostEditCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If
        End If

        If TypeOf e.Item Is GridGroupHeaderItem Then
            TryCast(e.Item.FindControl("lnkHdrVerified"), LinkButton).OnClientClick = String.Format("return lnkHdrVerified_OnClientClick(this, '{0}');", TryCast(e.Item.FindControl("lblHdrBatchDateValue"), Label).Text)
        End If

        Dim cmdItem As GridCommandItem = DirectCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.Item.IsInEditMode = True And e.Item.OwnerTableView.IsItemInserted = False Then
            DirectCast(cmdItem.FindControl("lblReceipt"), Label).Text = "Edit Receipt with Document Num : " + DataBinder.Eval(e.Item.DataItem, "document_num").ToString
        End If
    End Sub

    Protected Sub rgReceipts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReceipts.PreRender
        If rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("chkShowVerified"), CheckBox).Checked = IsShowVerified
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgReceipts.AllowFilteringByColumn Then
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgReceipts.AllowFilteringByColumn Then
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        If PM_REC_ID <> "" Then
            If rgReceipts.MasterTableView.FindItemByKeyValue("pm_rec_id", Convert.ToDecimal(PM_REC_ID)) IsNot Nothing Then
                rgReceipts.MasterTableView.FindItemByKeyValue("pm_rec_id", Convert.ToDecimal(PM_REC_ID)).Selected = True
            End If
        End If

        For Each item As GridGroupHeaderItem In rgReceipts.MasterTableView.GetItems(GridItemType.GroupHeader)
            If item.HasChildItems Then
                If TryCast(item.GetChildItems(0), GridDataItem) Is Nothing Then
                    item.FindControl("lblSchoolValue").Visible = False
                    item.FindControl("lblHdrBatchDate").Visible = True
                    item.FindControl("lblHdrBatchDateValue").Visible = True
                    item.FindControl("lnkHdrVerified").Visible = False
                    item.FindControl("lblTotal").Visible = False
                    item.FindControl("lblBankInfo").Visible = False

                Else
                    item.FindControl("lblSchoolValue").Visible = True
                    item.FindControl("lblHdrBatchDate").Visible = False
                    item.FindControl("lblHdrBatchDateValue").Visible = False
                    item.FindControl("lnkHdrVerified").Visible = True
                    item.FindControl("lblTotal").Visible = True
                    item.FindControl("lblBankInfo").Visible = True
                End If
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    '' Added By Vignesh Babu.S.S on 12-15-2016 -- Begin
    Protected Sub rbGetRecord_Click(sender As Object, e As System.EventArgs) Handles rbGetRecord.Click
        If rgReceipts.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each item As GridFilteringItem In rgReceipts.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        Else
            BindRecords()
        End If

    End Sub

    Protected Sub BindRecords()
        Dim P_SHOW_VERIFIED As String
        Dim ERAFlag_where_cond As String = ""
        Dim payment_type_where_cond As String = ""

        If IsShowVerified = True Then
            If hfFilterExp.Value = "" Then
                P_SHOW_VERIFIED = " "
            Else
                P_SHOW_VERIFIED = "Y"
            End If
        Else
            P_SHOW_VERIFIED = "N"
        End If

        If P_SHOW_VERIFIED <> " " Then

            If (hfERAFlag.Value <> "All" And hfERAFlag.Value <> "") Then
                ERAFlag_where_cond = " AND vpr.era_flag = '" + hfERAFlag.Value + "' "
            End If
            If (hfpayment_type.Value <> "All" And hfpayment_type.Value <> "") Then
                payment_type_where_cond = " AND vpr.payment_type = '" + hfpayment_type.Value + "' "
            End If

            Try
                Dim Query As String = String.Format(" SELECT " & _
                                                                " vpr.pm_rec_id " & _
                                                                " , vpr.status " & _
                                                                " , vpr.pm_rec_bch_date " & _
                                                                " , vpr.amount " & _
                                                                " , vpr.payment_type " & _
                                                                " , vpr.era_flag " & _
                                                                " , vpr.document_num " & _
                                                                " , vpr.billing_memo " & _
                                                                " , vpr.grp_name " & _
                                                                " , vpr.grp_num " & _
                                                                " , vpr.ins_carr_name " & _
                                                                " , vpr.ins_carr_address_1 " & _
                                                                " , vpr.ins_carr_address_2 " & _
                                                                " , vpr.ins_carr_city " & _
                                                                " , vpr.ins_carr_state " & _
                                                                " , vpr.ins_carr_zip " & _
                                                                " , vpr.grp_id " & _
                                                                " , vpr.bank_info " & _
                                                " FROM " & _
                                                                " vw_pm_receipts vpr " & _
                                                " WHERE " & _
                                                            " ( " & _
                                                                        " ( '" & P_SHOW_VERIFIED & "' = 'Y' AND vpr.status = 'VERIFIED' ) " & _
                                                                " OR " & _
                                                                        " ( '" & P_SHOW_VERIFIED & "' = 'N' AND vpr.status = 'NEW' ) " & _
                                                                " OR " & _
                                                                        " ( '" & P_SHOW_VERIFIED & "' = ' ' AND 1=2 ) " & _
                                                            " ) " & _
                                                            ERAFlag_where_cond & _
                                                            payment_type_where_cond & _
                                                " ORDER BY " & _
                                                                " vpr.pm_rec_bch_date , vpr.grp_name ")

                sdsReceiptBankVerify.SelectCommand = Query
                rgReceipts.DataSourceID = "sdsReceiptBankVerify"
                rgReceipts.Rebind()

            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            End Try
        Else
            rgReceipts.DataSourceID = ""
            rgReceipts.DataSource = String.Empty
            rgReceipts.Rebind()
        End If
    End Sub
    '' Added By Vignesh Babu.S.S on 12-15-2016 -- End

    '' Added by Balkis on 23-Feb-2016 - Begin
    Protected Sub rbExpExcel_Click(sender As Object, e As System.EventArgs) Handles rbExpExcel.Click
        Dim dtExcel As New DataTable
        Dim sw As New System.IO.StringWriter
        Dim htw As New System.Web.UI.HtmlTextWriter(sw)
        Dim style As String = "<style>.text {mso-number-format:\@; } </style>"

        Dim P_SHOW_VERIFIED As String
        Dim ERAFlag_where_cond As String = ""
        Dim payment_type_where_cond As String = ""

        If IsShowVerified = True Then
            If hfFilterExp.Value = "" Then
                P_SHOW_VERIFIED = " "
            Else
                P_SHOW_VERIFIED = "Y"
            End If
        Else
            P_SHOW_VERIFIED = "N"
        End If

        If P_SHOW_VERIFIED <> " " Then

            If (hfERAFlag.Value <> "All" And hfERAFlag.Value <> "") Then
                ERAFlag_where_cond = " AND vpr.era_flag = '" + hfERAFlag.Value + "' "
            End If
            If (hfpayment_type.Value <> "All" And hfpayment_type.Value <> "") Then
                payment_type_where_cond = " AND vpr.payment_type = '" + hfpayment_type.Value + "' "
            End If

            Try
                con = New OracleConnection(l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
                con.Open()
                Dim da As New OracleDataAdapter
                Dim ds As New DataSet

                Dim Query As String = String.Format(" SELECT " & _
                                                                " vpr.pm_rec_bch_date " & _
                                                                " , TO_CHAR(vpr.pm_rec_bch_date,'MM-dd-yyyy')  ""Batch Date"" " & _
                                                                " , vpr.grp_name " & _
                                                                " , vpr.bank_info " & _
                                                                " , vpr.ins_carr_name " & _
                                                                " , vpr.status " & _
                                                                " , vpr.amount " & _
                                                                " , vpr.payment_type " & _
                                                                " , DECODE(vpr.era_flag,'Y','Yes','N','No')       ""ERA?"" " & _
                                                                " , vpr.document_num " & _
                                                                " , vpr.billing_memo " & _
                                                " FROM " & _
                                                                " vw_pm_receipts vpr " & _
                                                " WHERE " & _
                                                            " ( " & _
                                                                        " ( '" & P_SHOW_VERIFIED & "' = 'Y' AND vpr.status = 'VERIFIED' ) " & _
                                                                " OR " & _
                                                                        " ( '" & P_SHOW_VERIFIED & "' = 'N' AND vpr.status = 'NEW' ) " & _
                                                                " OR " & _
                                                                        " ( '" & P_SHOW_VERIFIED & "' = ' ' AND 1=2 ) " & _
                                                            " ) " & _
                                                            ERAFlag_where_cond & _
                                                            payment_type_where_cond & _
                                                " ORDER BY " & _
                                                                " vpr.pm_rec_bch_date , vpr.grp_name ")
                cmd = New OracleCommand(Query, con)
                dtExcel.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
                cmd.ExecuteNonQuery()
                dtExcel.DefaultView.RowFilter = rgReceipts.MasterTableView.FilterExpression
                dtExcel.Columns.Remove("pm_rec_bch_date")
                dtExcel.Columns("bank_info").ColumnName = "Bank Name"
                dtExcel.Columns("grp_name").ColumnName = "School"
                dtExcel.Columns("ins_carr_name").ColumnName = "Carrier Name"
                dtExcel.Columns("status").ColumnName = "Status"
                dtExcel.Columns("amount").ColumnName = "Amount"
                dtExcel.Columns("payment_type").ColumnName = "Payment Type"
                dtExcel.Columns("document_num").ColumnName = "Doc Num"
                dtExcel.Columns("billing_memo").ColumnName = "Memo"

                Dim dgExcelGrid As New DataGrid
                dgExcelGrid.DataSource = dtExcel
                '   Get the HTML for the control.
                dgExcelGrid.HeaderStyle.Font.Bold = True
                dgExcelGrid.BackColor = Drawing.Color.White
                dgExcelGrid.Font.Size = 10
                dgExcelGrid.Caption = "<div align='center' style='font-size: 12pt'><b>Receipt Bank Verification </b></div>"
                'dgExcelGrid.Caption = "<div align='center' style='font-size: 12pt'><b>Receipt Bank Verification </b></div><div align='center' style='font-size: 10pt'><b>" + rcbGroup.Text + "</b></div>" + "<div align='center' style='font-size: 10pt'><b>" + rtbGroupName.Text + "</b></div>" + "<div align='center' style='font-size: 9pt'><b> Reminder Date : </b>" + rdpReminderDate.SelectedDate
                dgExcelGrid.HeaderStyle.HorizontalAlign = HorizontalAlign.Center
                dgExcelGrid.DataBind()
                dgExcelGrid.RenderControl(htw)

                '   Write the HTML back to the browser.
                Response.AddHeader("content-disposition", "attachment; filename=Rec_Bank_Verification.xls")
                Response.ContentType = "application/excel"
                Me.EnableViewState = False
                Response.Write(style.ToString)
                Response.Write(sw.ToString())
                Response.End()

            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                dtExcel.Clear()
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    '' Added by Balkis on 23-Feb-2016 - End

End Class
