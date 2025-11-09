'==========================================================================
'' Purpose: To do Approve/Cancel Invoice
'' Who                             When                         What
''-----                         ---------                    ----------
''Santhi                       26-May-15                   Initial
''
''Santhi                       24-Aug-15                   Remove MyConnStr in sdsApproveInvoice
''
''Santhi                       18-Sep-15                   Set ShowFilter and HideFilter and did Dropdown changes for tab selection
''
'' Prasanna                    09-Oct-2015                 Added Page_Unload Event  
''
'' Vigneshwari                 07-Dec-2015                 Added new Columm Claim Source,and query Changes in rbCancel_Click function
''
'' Prasanna                    14-Jan-2015                 Updated the last_billed_date column in pm_hc_misc_charges table while canceling the Invoice.

'' Yogesh R                    18-Mar-2016                 Commented the PL-SQL block used for Approving and Cancelling the Invoices and changed them to Procedures.
''
'' Prasanna                    07-Apr-2016                 Exposed creation_date column.
''
'' Vijaya Vaishnavi.J.M        13-Sep-2016                 Add StyleSheet
''
'' Nandhinidevi                28-Dec-2016                 Added a F8 option and added Ajax Loading Panel.
''
'' Abinaya, Jone Selas N       24-Sep-2018                 Added new column (School Can View?) in rgApproveInvoice grid. 
''
'' Ramsekar.K                  30-Nov-2018                 Fixed F8 rebind production issue without any filter condition and vertical align = 'top' to claim source column.

'' Naveen Kumar K              20-Feb-2019                 Changed Report calling path via New web service
''
'' Poorna K                    30-Mar-2020                 Change the datatype of oracleparameter from 'varchar' into 'char' and double the Char size.
''                                                         To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''=====================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services

Partial Class PM_ApproveInvoice
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_oracleConnStr As New ConnString
    Dim ErrMsg As OracleParameter
    Dim wsBackstage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsApproveInvoice.ConnectionString = l_oracleConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Not Page.IsPostBack Then
            BindApproveInv()
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    Protected Sub rbApprove_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbApprove.Click

        '' Commented by Yogesh on 18-Mar-2016

        'Dim l_invoice_id As String
        'If rgApproveInvoice.MasterTableView.GetSelectedItems.Length <> 0 Then
        '    For Each item As GridDataItem In rgApproveInvoice.SelectedItems
        '        If l_invoice_id = "" Then
        '            l_invoice_id = item.GetDataKeyValue("pm_inv_id")
        '        Else
        '            l_invoice_id = l_invoice_id & "," & item.GetDataKeyValue("pm_inv_id")
        '        End If
        '    Next

        '    Try
        '        con = New OracleConnection(l_oracleConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        '        con.Open()

        '        Dim query As String = " UPDATE " & _
        '                                    " pm_invoices " & _
        '                              " SET " & _
        '                                    " status = 'APPROVED' " & _
        '                              " WHERE " & _
        '                                    " pm_inv_id IN ( " & l_invoice_id & ")"
        '        cmd = New OracleCommand(query, con)
        '        cmd.ExecuteNonQuery()
        '    Catch ex As Exception
        '        RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString)
        '    Finally
        '        cmd.Dispose()
        '        con.Close()
        '    End Try
        '    rgApproveInvoice.Rebind()
        'End If


        If rgApproveInvoice.MasterTableView.GetSelectedItems.Length <> 0 Then
            Try
                For Each item As GridDataItem In rgApproveInvoice.SelectedItems
                    Dim l_invoice_id As String = item.GetDataKeyValue("pm_inv_id")
                    Dim cbPortal_view_flag As CheckBox = TryCast(item.FindControl("cbPortal_view_flag"), CheckBox)

                    Dim l_portal_view_flag As String = item.GetDataKeyValue("portal_view_flag")

                    con = New OracleConnection(l_oracleConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
                    con.Open()
                    cmd = New OracleCommand("pm_inv_pkg.approve_invoice", con)
                    cmd.CommandType = CommandType.StoredProcedure
                    cmd.Parameters.Add("P_PM_INV_ID", OracleType.Number, 10).Value = l_invoice_id
                    If (cbPortal_view_flag.Checked = True) Then
                        l_portal_view_flag = "Y"
                    Else
                        l_portal_view_flag = "N"
                    End If

                    cmd.Parameters.Add("P_PORTAL_VIEW_FLAG", OracleType.VarChar, 10).Value = l_portal_view_flag
                    ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                    ErrMsg.Direction = ParameterDirection.Output
                    cmd.Parameters.Add(ErrMsg)
                    cmd.ExecuteNonQuery()
                    ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                    If ErrMsg.Value <> "SUCCESS" Then
                        ramApproveInvoice.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
                    End If
                Next

            Catch ex As Exception
                ramApproveInvoice.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try

            BindApproveInv()
        End If

    End Sub

    Protected Sub rgApproveInvoice_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgApproveInvoice.ItemCommand

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            Dim cmdItem As GridCommandItem = DirectCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.CommandName = "ShowFilter" Then
                rgApproveInvoice.AllowFilteringByColumn = True
                ClearFilterExpression(rgApproveInvoice)
                BindApproveInv()
                TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
                TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

            ElseIf e.CommandName = "RemoveFilter" Then
                hfInvoiceType.Value = ""
                hfincludedrevshare.Value = ""
                hfSchoolCanView.Value = ""
                rgApproveInvoice.AllowFilteringByColumn = False
                ClearFilterExpression(rgApproveInvoice)
                TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
                TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                BindApproveInv()

            ElseIf e.CommandName = "ClearFilter" Then
                hfInvoiceType.Value = ""
                hfincludedrevshare.Value = ""
                hfSchoolCanView.Value = ""
                ClearFilterExpression(rgApproveInvoice)
                BindApproveInv()

            ElseIf e.CommandName = "RebindGrid" Then
                BindApproveInv()

            ElseIf e.CommandName <> "RowClick" Then
                If TypeOf e.Item Is GridFilteringItem Then
                    If TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbInvoiceType"), RadComboBox).SelectedValue <> "" Then
                        hfInvoiceType.Value = ""
                        hfInvoiceType.Value = TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbInvoiceType"), RadComboBox).SelectedValue
                    End If
                    If TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbIncRevShareFlag"), RadComboBox).SelectedValue <> "" Then
                        hfincludedrevshare.Value = ""
                        hfincludedrevshare.Value = TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbIncRevShareFlag"), RadComboBox).SelectedValue
                    End If
                    If TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbSchlCanViewFlag"), RadComboBox).SelectedValue <> "" Then
                        hfSchoolCanView.Value = ""
                        hfSchoolCanView.Value = TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbSchlCanViewFlag"), RadComboBox).SelectedValue
                    End If

                End If
                BindApproveInv()
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgApproveInvoice.MasterTableView.GetColumn("grp_num").CurrentFilterValue = "" Then
            rgApproveInvoice.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgApproveInvoice.MasterTableView.GetColumn("hc_name").CurrentFilterValue = "" Then
            rgApproveInvoice.MasterTableView.GetColumn("hc_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgApproveInvoice.MasterTableView.GetColumn("ClaimSource").CurrentFilterValue = "" Then
            rgApproveInvoice.MasterTableView.GetColumn("ClaimSource").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgApproveInvoice.MasterTableView.GetColumn("pm_inv_id").CurrentFilterValue = "" Then
            rgApproveInvoice.MasterTableView.GetColumn("pm_inv_id").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgApproveInvoice.MasterTableView.GetColumn("invoice_date").CurrentFilterValue = "" Then
            rgApproveInvoice.MasterTableView.GetColumn("invoice_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgApproveInvoice.MasterTableView.GetColumn("invoicing_type").CurrentFilterValue = "" Then
            rgApproveInvoice.MasterTableView.GetColumn("invoicing_type").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgApproveInvoice.MasterTableView.GetColumn("invoice_amount").CurrentFilterValue = "" Then
            rgApproveInvoice.MasterTableView.GetColumn("invoice_amount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgApproveInvoice.MasterTableView.GetColumn("status").CurrentFilterValue = "" Then
            rgApproveInvoice.MasterTableView.GetColumn("status").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgApproveInvoice.MasterTableView.GetColumn("period_from").CurrentFilterValue = "" Then
            rgApproveInvoice.MasterTableView.GetColumn("period_from").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgApproveInvoice.MasterTableView.GetColumn("period_to").CurrentFilterValue = "" Then
            rgApproveInvoice.MasterTableView.GetColumn("period_to").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgApproveInvoice.MasterTableView.GetColumn("included_rev_share_flag").CurrentFilterValue = "" Then
            rgApproveInvoice.MasterTableView.GetColumn("included_rev_share_flag").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgApproveInvoice.MasterTableView.GetColumn("mailing_instructions").CurrentFilterValue = "" Then
            rgApproveInvoice.MasterTableView.GetColumn("mailing_instructions").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgApproveInvoice.MasterTableView.GetColumn("memo").CurrentFilterValue = "" Then
            rgApproveInvoice.MasterTableView.GetColumn("memo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgApproveInvoice.MasterTableView.GetColumn("creation_date").CurrentFilterValue = "" Then
            rgApproveInvoice.MasterTableView.GetColumn("creation_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub rbCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCancel.Click

        '' Commented by Yogesh on 18-Mar-2016
        'Dim l_invoice_id As String
        'If rgApproveInvoice.MasterTableView.GetSelectedItems.Length <> 0 Then
        '    For Each item As GridDataItem In rgApproveInvoice.SelectedItems
        '        If l_invoice_id = "" Then
        '            l_invoice_id = item.GetDataKeyValue("pm_inv_id")
        '        Else
        '            l_invoice_id = l_invoice_id & "," & item.GetDataKeyValue("pm_inv_id")
        '        End If
        '    Next
        'End If

        'Try
        '    con = New OracleConnection(l_oracleConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        '    con.Open()

        '    Dim cmdStr As String = " DECLARE " & _
        '                                " l_last_billed_date    DATE ; " & _
        '                            " BEGIN " & _
        '                             "/* -- include your previous update statement here*/ " & _
        '                                " UPDATE " & _
        '                                    " pm_invoices " & _
        '                                  " SET " & _
        '                                        " status = 'CANCELLED' " & _
        '                                  " WHERE " & _
        '                                        " pm_inv_id IN (" & l_invoice_id & ") ; " & _
        '                             "/* -- To update the miscellaneous charges billed_amount*/ " & _
        '                             " FOR misc_chg IN ( " & _
        '                                      " SELECT " & _
        '                                                " pid.pm_hc_misc_charge_id " & _
        '                                                " , pid.amount " & _
        '                                        " FROM " & _
        '                                                " pm_invoice_details pid " & _
        '                                        " WHERE " & _
        '                                                " pid.pm_inv_id IN (" & l_invoice_id & ") " & _
        '                                                " AND pid.pm_hc_misc_charge_id IS NOT NULL " & _
        '                             " ) " & _
        '                             " LOOP " & _
        '                                    " /* To get last_billed_date by looking at the latest invoice that includes this misc charge */ " & _
        '                                    " BEGIN " & _
        '                                        " SELECT " & _
        '                                            " MAX(pi.invoice_date) " & _
        '                                        " INTO " & _
        '                                            " l_last_billed_date " & _
        '                                        " FROM " & _
        '                                            " pm_invoice_details pid " & _
        '                                            " JOIN pm_invoices pi ON ( pi.pm_inv_id = pid.pm_inv_id ) " & _
        '                                        " WHERE " & _
        '                                            " pid.pm_hc_misc_charge_id = misc_chg.pm_hc_misc_charge_id " & _
        '                                            " AND pi.status <> 'CANCELLED' ; " & _
        '                                    " EXCEPTION " & _
        '                                        " WHEN OTHERS THEN " & _
        '                                            " l_last_billed_date := NULL ; " & _
        '                                    " END ; " & _
        '                                    " /* Updating billed_amount and last_billed_date of misc charge */ " & _
        '                                    " UPDATE " & _
        '                                            " pm_hc_misc_charges " & _
        '                                    " SET " & _
        '                                            " billed_amount = billed_amount - misc_chg.amount " & _
        '                                            " , last_billed_date = l_last_billed_date " & _
        '                                    " WHERE " & _
        '                                            " pm_hc_misc_charge_id = misc_chg.pm_hc_misc_charge_id ; " & _
        '                              " END LOOP ; " & _
        '                                 " /*-- Check whether this invoice has balance forward history*/ " & _
        '                               " FOR bal_fwd_rec IN ( " & _
        '                                      " SELECT " & _
        '                                                " pibfh.bal_fwd_for_pm_inv_id " & _
        '                                                 " , pibfh.bal_fwd_amount " & _
        '                                        " FROM " & _
        '                                               " pm_invoices pi " & _
        '                                               " JOIN pm_inv_bal_fwd_histories pibfh ON (pibfh.pm_inv_id = pi.pm_inv_id) " & _
        '                                        " WHERE " & _
        '                                              " pi.pm_inv_id IN (" & l_invoice_id & ") " & _
        '                                               " AND pi.invoicing_type = 'DUE_TO' " & _
        '                               " ) " & _
        '                               " LOOP " & _
        '                                  " UPDATE pm_invoices SET open_amount = bal_fwd_rec.bal_fwd_amount, applied_amount = applied_amount - bal_fwd_rec.bal_fwd_amount WHERE pm_inv_id = bal_fwd_rec.bal_fwd_for_pm_inv_id ; " & _
        '                               " END LOOP ; " & _
        '                        " END ; "


        '    cmd = New OracleCommand(cmdStr, con)
        '    cmd.ExecuteNonQuery()
        'Catch ex As Exception
        '    RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString)
        'Finally
        '    cmd.Dispose()
        '    con.Close()
        'End Try
        'rgApproveInvoice.Rebind()


        If rgApproveInvoice.MasterTableView.GetSelectedItems.Length <> 0 Then
            Try
                For Each item As GridDataItem In rgApproveInvoice.SelectedItems
                    Dim l_invoice_id As String = item.GetDataKeyValue("pm_inv_id")

                    con = New OracleConnection(l_oracleConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
                    con.Open()
                    cmd = New OracleCommand("pm_inv_pkg.cancel_invoice", con)
                    cmd.CommandType = CommandType.StoredProcedure
                    cmd.Parameters.Add("P_PM_INV_ID", OracleType.Number, 10).Value = l_invoice_id
                    ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                    ErrMsg.Direction = ParameterDirection.Output
                    cmd.Parameters.Add(ErrMsg)
                    cmd.ExecuteNonQuery()
                    ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                    If ErrMsg.Value <> "SUCCESS" Then
                        ramApproveInvoice.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
                    End If
                Next
            Catch ex As Exception
                ramApproveInvoice.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try

            BindApproveInv()
        End If


    End Sub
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

    Protected Sub rgApproveInvoice_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgApproveInvoice.ItemDataBound
        If TypeOf e.Item Is GridFilteringItem Then
            If hfInvoiceType.Value <> "" Then
                TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbInvoiceType"), RadComboBox).SelectedValue = hfInvoiceType.Value
            End If
            If hfincludedrevshare.Value <> "" Then
                TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbIncRevShareFlag"), RadComboBox).SelectedValue = hfincludedrevshare.Value
            End If
            If hfSchoolCanView.Value <> "" Then
                TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbSchlCanViewFlag"), RadComboBox).SelectedValue = hfSchoolCanView.Value
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            TryCast(dataItem.FindControl("lnkView"), LinkButton).OnClientClick = String.Format("return lnkView_OnClientClick(this, '{0}')", e.Item.ItemIndex)
        End If

    End Sub

    Protected Sub rgApproveInvoice_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgApproveInvoice.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgApproveInvoice.AllowFilteringByColumn Then
                TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgApproveInvoice.AllowFilteringByColumn Then
                TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgApproveInvoice.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rbgetRecords_Click(sender As Object, e As System.EventArgs) Handles rbgetRecords.Click
        ClearFilterExpression(rgApproveInvoice)
        If rgApproveInvoice.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each item As GridFilteringItem In rgApproveInvoice.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        Else
            BindApproveInv()
        End If
    End Sub

    Protected Sub BindApproveInv()
        Dim whereCond_FilterExp As String = ""

        If hfInvoiceType.Value <> "All" And hfInvoiceType.Value <> "" Then
            whereCond_FilterExp = whereCond_FilterExp + " AND pi.invoicing_type = '" + hfInvoiceType.Value + "'"
        End If

        If hfincludedrevshare.Value <> "All" And hfincludedrevshare.Value <> "" Then
            whereCond_FilterExp = whereCond_FilterExp + "AND pi.included_rev_share_flag = '" + hfincludedrevshare.Value + "'"
        End If

        If hfSchoolCanView.Value <> "All" And hfSchoolCanView.Value <> "" Then
            whereCond_FilterExp = whereCond_FilterExp + "AND pi.portal_view_flag = '" + hfSchoolCanView.Value + "'"
        End If

        Try
            Dim Query As String = String.Format(" SELECT " &
                                                       " g.grp_num " &
                                                       " , hc.hc_name " &
                                                       " , pi.pm_inv_id " &
                                                       " , pi.invoice_date " &
                                                       " , pi.invoicing_type " &
                                                       " , pi.invoice_amount " &
                                                       " , pi.status " &
                                                       " , pi.period_from " &
                                                       " , pi.period_to " &
                                                       " , pi.included_rev_share_flag " &
                                                       " , pi.mailing_instructions " &
                                                       " , pi.memo " &
                                                       " , pi.portal_view_flag " &
                                                       "  , DECODE(hc.athletic_billing_center_flag " &
                                                                " , 'Y' " &
                                                                 " , 'ADS' " &
                                                        " , DECODE(hc.counseling_center_flag " &
                                                            " ,'Y' " &
                                                                " ,'COUNSEL' " &
                                                            " ,'PM' " &
                                                               "  ) " &
                                                        "  )                                      ClaimSource " &
                                                " , pi.creation_date " &
                                        " FROM " &
                                               " pm_invoices pi " &
                                               " JOIN health_centers hc ON (hc.hc_id = pi.hc_id) " &
                                               " JOIN groups g ON (g.grp_id = hc.grp_id) " &
                                        " WHERE " &
                                                " pi.status = 'NEW' " &
                                                  whereCond_FilterExp &
                                        " ORDER BY " &
                                            " pi.invoice_date, g.grp_num, hc.hc_name")

            sdsApproveInvoice.SelectCommand = Query
            rgApproveInvoice.DataSourceID = "sdsApproveInvoice"
            rgApproveInvoice.Rebind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunApproveInvoiceReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "PMInvoice", ParamList, "PDF")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackstage.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
