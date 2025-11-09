'==========================================================================
'' Purpose: To do Create the batch for Request Forward Receipts
'' Who                    When               What
''-----                 ---------          ----------
''Santhi                10-May-2016         Initial
''
''Santhi                03-Aug-2016         Added Additional columns while Creating the Batch and Change the Query for showing the Group
''
''Santhi                29-Aug-2016         Allow Paging for rgBatchUnknownPymt grid.
''
''Santhi                29-Aug-2016         Added Amount column in School DropDown and show Selected Amount in Batch Tab 
''                                          and Added Batch Date and Created By columns in Print/Query Tab.
''
''Santhi                07-Sep-2016         Implement resizing in rgBatches Grid.
''
''Vijaya Vaishnavi.J.M  13-Sep-2016         Add StyleSheet
''
''Nathiya               22-Mar-2018         Added new Payment Type (CREDITCARD).
''
''Poorna K              01-Apr-2020         Change the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                          To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''=========================================================================================
Imports Telerik.Web.UI
Imports System.IO
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports ASPPDFLib
Imports System.Reflection

Partial Class PM_BatchUnknownPymt
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim dtFiles As New DataTable("Files")
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsBatchUnknownPymt.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsRecQuery.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

        If Not Page.IsPostBack Then
            rgBatchUnknownPymt.DataSource = String.Empty
            rgBatchReceipts.DataSource = String.Empty
            rcbReceGroup.Focus()
            lblEdSelRecAmt.Text = "0.00"
        End If
        rwDownloadFileList.VisibleOnPageLoad = False
    End Sub

    Protected Sub rgBatchUnknownPymt_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBatchUnknownPymt.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgBatchUnknownPymt.AllowFilteringByColumn = True
            TryCast(rgBatchUnknownPymt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBatchUnknownPymt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            BindUnknownReceipts()

        ElseIf e.CommandName = "RemoveFilter" Then
            rgBatchUnknownPymt.AllowFilteringByColumn = False
            ClearFilter(rgBatchUnknownPymt)
            TryCast(rgBatchUnknownPymt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBatchUnknownPymt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            BindUnknownReceipts()

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgBatchUnknownPymt)
            BindUnknownReceipts()

        ElseIf e.CommandName = "RebindGrid" Or e.CommandName = "Filter" Or e.CommandName = "Sort" Or e.CommandName = "Page" Or e.CommandName = "ChangePageSize" Then
            BindUnknownReceipts()
        End If
    End Sub

    Protected Sub rgBatchUnknownPymt_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgBatchUnknownPymt.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            TryCast(e.Item.FindControl("imgbtnAttach"), ImageButton).OnClientClick = String.Format("return imgbtnAttach_OnClientClick(this,'rgBatchUnknownPymt', '{0}','{1}')", e.Item.ItemIndex, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pm_rec_id"))
        End If

    End Sub

    Protected Sub ClearFilter(ByVal filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridBoundColumn Then
                Dim column As GridBoundColumn = TryCast(Col, GridBoundColumn)
                column.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgBatchUnknownPymt_PreRender(sender As Object, e As System.EventArgs) Handles rgBatchUnknownPymt.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgBatchUnknownPymt.AllowFilteringByColumn Then
                TryCast(rgBatchUnknownPymt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgBatchUnknownPymt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

            ElseIf Not rgBatchUnknownPymt.AllowFilteringByColumn Then
                TryCast(rgBatchUnknownPymt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgBatchUnknownPymt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgBatchUnknownPymt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClrFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgBatchUnknownPymt.MasterTableView.GetColumn("grp_name").CurrentFilterValue = "" Then
            rgBatchUnknownPymt.MasterTableView.GetColumn("grp_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchUnknownPymt.MasterTableView.GetColumn("ins_carr_name").CurrentFilterValue = "" Then
            rgBatchUnknownPymt.MasterTableView.GetColumn("ins_carr_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchUnknownPymt.MasterTableView.GetColumn("amount").CurrentFilterValue = "" Then
            rgBatchUnknownPymt.MasterTableView.GetColumn("amount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgBatchUnknownPymt.MasterTableView.GetColumn("document_num").CurrentFilterValue = "" Then
            rgBatchUnknownPymt.MasterTableView.GetColumn("document_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchUnknownPymt.MasterTableView.GetColumn("grp_name").CurrentFilterValue = "" Then
            rgBatchUnknownPymt.MasterTableView.GetColumn("grp_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchUnknownPymt.MasterTableView.GetColumn("billing_memo").CurrentFilterValue = "" Then
            rgBatchUnknownPymt.MasterTableView.GetColumn("billing_memo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchUnknownPymt.MasterTableView.GetColumn("grp_num").CurrentFilterValue = "" Then
            rgBatchUnknownPymt.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchUnknownPymt.MasterTableView.GetColumn("ins_carr_address_1").CurrentFilterValue = "" Then
            rgBatchUnknownPymt.MasterTableView.GetColumn("ins_carr_address_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchUnknownPymt.MasterTableView.GetColumn("ins_carr_address_2").CurrentFilterValue = "" Then
            rgBatchUnknownPymt.MasterTableView.GetColumn("ins_carr_address_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchUnknownPymt.MasterTableView.GetColumn("ins_carr_city").CurrentFilterValue = "" Then
            rgBatchUnknownPymt.MasterTableView.GetColumn("ins_carr_city").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchUnknownPymt.MasterTableView.GetColumn("ins_carr_state").CurrentFilterValue = "" Then
            rgBatchUnknownPymt.MasterTableView.GetColumn("ins_carr_state").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchUnknownPymt.MasterTableView.GetColumn("ins_carr_zip").CurrentFilterValue = "" Then
            rgBatchUnknownPymt.MasterTableView.GetColumn("ins_carr_zip").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchReceipts.MasterTableView.GetColumn("grp_name").CurrentFilterValue = "" Then
            rgBatchReceipts.MasterTableView.GetColumn("grp_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchReceipts.MasterTableView.GetColumn("ins_carr_name").CurrentFilterValue = "" Then
            rgBatchReceipts.MasterTableView.GetColumn("ins_carr_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchReceipts.MasterTableView.GetColumn("amount").CurrentFilterValue = "" Then
            rgBatchReceipts.MasterTableView.GetColumn("amount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgBatchReceipts.MasterTableView.GetColumn("document_num").CurrentFilterValue = "" Then
            rgBatchReceipts.MasterTableView.GetColumn("document_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchReceipts.MasterTableView.GetColumn("grp_name").CurrentFilterValue = "" Then
            rgBatchReceipts.MasterTableView.GetColumn("grp_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchReceipts.MasterTableView.GetColumn("billing_memo").CurrentFilterValue = "" Then
            rgBatchReceipts.MasterTableView.GetColumn("billing_memo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchReceipts.MasterTableView.GetColumn("grp_num").CurrentFilterValue = "" Then
            rgBatchReceipts.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchReceipts.MasterTableView.GetColumn("ins_carr_address_1").CurrentFilterValue = "" Then
            rgBatchReceipts.MasterTableView.GetColumn("ins_carr_address_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchReceipts.MasterTableView.GetColumn("ins_carr_address_2").CurrentFilterValue = "" Then
            rgBatchReceipts.MasterTableView.GetColumn("ins_carr_address_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchReceipts.MasterTableView.GetColumn("ins_carr_city").CurrentFilterValue = "" Then
            rgBatchReceipts.MasterTableView.GetColumn("ins_carr_city").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchReceipts.MasterTableView.GetColumn("ins_carr_state").CurrentFilterValue = "" Then
            rgBatchReceipts.MasterTableView.GetColumn("ins_carr_state").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBatchReceipts.MasterTableView.GetColumn("ins_carr_zip").CurrentFilterValue = "" Then
            rgBatchReceipts.MasterTableView.GetColumn("ins_carr_zip").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub BindUnknownReceipts()
        If hfGrpID.Value <> "" Then
            sdsBatchUnknownPymt.SelectCommand = " SELECT " & _
                                                    " vpr.pm_rec_id " & _
                                                    " , vpr.grp_name " & _
                                                    " , vpr.ins_carr_name " & _
                                                    " , vpr.amount " & _
                                                    " , vpr.era_flag " & _
                                                    " , vpr.payment_type " & _
                                                    " , vpr.document_num " & _
                                                    " , vpr.billing_memo " & _
                                                    " , vpr.grp_num " & _
                                                    " , vpr.ins_carr_address_1 " & _
                                                    " , vpr.ins_carr_address_2 " & _
                                                    " , vpr.ins_carr_city " & _
                                                    " , vpr.ins_carr_state " & _
                                                    " , vpr.ins_carr_zip " & _
                                                " FROM " & _
                                                    " vw_pm_receipts    vpr " & _
                                                " WHERE " & _
                                                    " vpr.grp_id = " & hfGrpID.Value & _
                                                    " AND vpr.status = 'REQ_FWD' " & _
                                                    " AND NOT EXISTS ( SELECT 1 FROM pm_forward_receipts pfr WHERE pfr.pm_rec_id = vpr.pm_rec_id ) " & _
                                                " ORDER BY " & _
                                                    " vpr.grp_name,vpr.amount "
            rgBatchUnknownPymt.DataSourceID = sdsBatchUnknownPymt.ID
            rgBatchUnknownPymt.Rebind()
        Else
            rgBatchUnknownPymt.DataSourceID = ""
            rgBatchUnknownPymt.DataSource = String.Empty
            rgBatchUnknownPymt.Rebind()
        End If
        lblEdSelRecAmt.Text = "0.00"
    End Sub

    Protected Sub btnGetReceipts_Click(sender As Object, e As System.EventArgs) Handles btnGetReceipts.Click
        BindUnknownReceipts()
    End Sub

    Protected Sub rbCreateBatch_Click(sender As Object, e As System.EventArgs) Handles rbCreateBatch.Click
        Dim message As New OracleParameter
        Dim l_pm_rec_id As String
        For Each item As GridDataItem In rgBatchUnknownPymt.SelectedItems
            If l_pm_rec_id = "" Then
                l_pm_rec_id = item.GetDataKeyValue("pm_rec_id")
            Else
                l_pm_rec_id = l_pm_rec_id & "," & item.GetDataKeyValue("pm_rec_id")
            End If
        Next
        con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        If l_pm_rec_id <> "" And rtbBatchName.Text <> "" Then
            Try
                Dim query As String = " DECLARE " & _
                                                " l_pm_fwd_rec_bch_id  NUMBER ; " & _
                                      " BEGIN " & _
                                                " /*-- Creating PM Forward Receipt Batch */ " & _
                                                " INSERT INTO " & _
                                                            " pm_forward_rec_batches ( " & _
                                                                                " batch_name " & _
                                                                                " , status " & _
                                                                                " , payee " & _
                                                                                " , attention " & _
                                                                                " , address_1 " & _
                                                                                " , address_2 " & _
                                                                                " , city " & _
                                                                                " , state " & _
                                                                                " , zip " & _
                                                                                " , memo " & _
                                                                                    " ) " & _
                                                            " VALUES ( " & _
                                                                                " :P_BATCH_NAME " & _
                                                                                " , 'NEW' " & _
                                                                                " , :P_PAYEE " & _
                                                                                " , :P_ATTENTION " & _
                                                                                " , :P_ADDRESS_1 " & _
                                                                                " , :P_ADDRESS_2 " & _
                                                                                " , :P_CITY " & _
                                                                                " , :P_STATE " & _
                                                                                " , :P_ZIP " & _
                                                                                " , :P_MEMO " & _
                                                                    " ) " & _
                                                " RETURNING " & _
                                                            " pm_fwd_rec_bch_id " & _
                                                " INTO " & _
                                                            " l_pm_fwd_rec_bch_id ; " & _
                                                " /*-- Creating PM Forward Receipts */ " & _
                                                " FOR pm_rec IN ( " & _
                                                            " SELECT pm_rec_id FROM pm_receipts WHERE pm_rec_id IN ( " & l_pm_rec_id & " ) " & _
                                                " ) " & _
                                                " LOOP " & _
                                                            " INSERT INTO " & _
                                                                        " pm_forward_receipts ( " & _
                                                                                                " pm_fwd_rec_bch_id " & _
                                                                                                " , pm_rec_id " & _
                                                                                              " ) " & _
                                                                        " VALUES ( " & _
                                                                                        " l_pm_fwd_rec_bch_id " & _
                                                                                        " , pm_rec.pm_rec_id " & _
                                                                        " ) ; " & _
                                                " END LOOP ; " & _
                                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                                " WHEN OTHERS THEN " & _
                                                        " :P_MESSAGE := 'PROBLEM IN CREATING FORWARD RECEIPTS BATCH - ' || SQLERRM ; " & _
                                                        " ROLLBACK ; " & _
                                    " END ; "
                con.Open()
                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_BATCH_NAME", OracleType.VarChar, 60).Value = rtbBatchName.Text.ToUpper
                cmd.Parameters.Add("P_PAYEE", OracleType.VarChar, 400).Value = rtbPayeeName.Text.ToUpper
                cmd.Parameters.Add("P_ATTENTION", OracleType.VarChar, 255).Value = rtbAttention.Text
                cmd.Parameters.Add("P_ADDRESS_1", OracleType.VarChar, 60).Value = rtbAddress1.Text
                cmd.Parameters.Add("P_ADDRESS_2", OracleType.VarChar, 60).Value = rtbAddress2.Text
                cmd.Parameters.Add("P_CITY", OracleType.VarChar, 30).Value = rtbCity.Text
                cmd.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = rtbState.Text.ToUpper
                cmd.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = rtbZip.Text
                cmd.Parameters.Add("P_MEMO", OracleType.VarChar, 4000).Value = rtbMemo.Text
                message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                message.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(message)
                cmd.ExecuteNonQuery()
                message.Value = message.Value.ToString().Trim()
                If message.Value = "SUCCESS" Then
                    hfGrpID.Value = ""
                    rcbReceGroup.Text = ""
                    rtbBatchName.Text = ""
                    rtbPayeeName.Text = ""
                    rtbAttention.Text = ""
                    rtbAddress1.Text = ""
                    rtbAddress2.Text = ""
                    rtbCity.Text = ""
                    rtbState.Text = ""
                    rtbZip.Text = ""
                    rtbMemo.Text = ""
                    rgBatchUnknownPymt.DataSourceID = ""
                    rgBatchUnknownPymt.DataSource = String.Empty
                    RadAjaxManager.GetCurrent(Me).Alert("Batch Created Successfully")
                Else
                    RadAjaxManager.GetCurrent(Me).Alert(message.Value.ToString.Replace("""", "'"))
                End If
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
                cmd.Dispose()
                con.Close()
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBatches(ByVal filterExpression As String) As System.Collections.Generic.IList(Of Batches)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daBatch As New OracleDataAdapter
        Dim dsBatch As New DataSet()
        Dim Batches As New System.Collections.Generic.List(Of Batches)
        Dim l_Batch As New Batches
        Dim query As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Batch = New Batches
            l_Batch.ErrMsg = "Session Expired"
            Batches.Add(l_Batch)
            Return Batches
        End If

        If filterExpression <> "" Then
            filterExpression = " WHERE 1 = 1 " & filterExpression
        Else
            filterExpression = " "
        End If

        Try
            query = " SELECT " & _
                            " pm_fwd_rec_bch_id     PMFwdRecBchID " & _
                            " , batch_name          BatchName " & _
                            " , status              Status " & _
                            " , chk_number          ChkNo " & _
                            " , chk_date            ChkDate " & _
                            " , chk_amount          ChkAmt " & _
                            " , payee               Payee" & _
                            " , attention           Attention " & _
                            " , memo                Memo " & _
                            " , address_1 || NVL2(address_2, ', ' || address_2, '') || NVL2(city, ', ' || city, '') || NVL2(state, ', ' || state, '') || NVL2(zip, ' ' || zip, '')     Address " & _
                            " , creation_date       CreationDate " & _
                            " , created_by          CreatedBy " & _
                    "FROM " & _
                            " pm_forward_rec_batches " & _
                            filterExpression.ToUpper() & _
                    " ORDER BY " & _
                            " status, chk_date desc "

            con.Open()
            cmd = New OracleCommand(query, con)
            daBatch.SelectCommand = cmd
            daBatch.Fill(dsBatch)

            For Each drBatch As DataRow In dsBatch.Tables(0).Rows
                l_Batch = New Batches
                l_Batch.PMFwdRecBchID = drBatch("PMFwdRecBchID").ToString
                l_Batch.BatchName = drBatch("BatchName").ToString
                l_Batch.Status = drBatch("Status").ToString
                l_Batch.ChkNo = drBatch("ChkNo").ToString
                If drBatch("ChkDate") Is DBNull.Value Then
                    l_Batch.ChkDate = ""
                Else
                    l_Batch.ChkDate = Format(drBatch("ChkDate"), "MM-dd-yyyy")
                End If
                l_Batch.ChkAmt = String.Format("{0:n}", drBatch("ChkAmt"))
                l_Batch.Payee = drBatch("Payee").ToString
                l_Batch.Attention = drBatch("Attention").ToString
                l_Batch.Memo = drBatch("Memo").ToString
                l_Batch.Address = drBatch("Address").ToString
                l_Batch.CreationDate = Format(drBatch("CreationDate"), "MM-dd-yyyy")
                l_Batch.CreatedBy = drBatch("CreatedBy").ToString()
                l_Batch.ErrMsg = "SUCCESS"
                Batches.Add(l_Batch)
            Next

        Catch ex As Exception
            l_Batch = New Batches
            l_Batch.ErrMsg = ex.Message.ToString.Replace("""", "'")
            Batches.Add(l_Batch)
        Finally
            dsBatch.Clear()
            daBatch.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return Batches
    End Function

    Protected Sub btnReceipts_Click(sender As Object, e As System.EventArgs) Handles btnReceipts.Click
        If hfStatus.Value = "PAID" Then
            rtbChkNo.ReadOnly = True
            rntbChkAmt.ReadOnly = True
            rdpChkDate.DateInput.ReadOnly = True
        Else
            rtbChkNo.ReadOnly = False
            rntbChkAmt.ReadOnly = False
            rdpChkDate.DateInput.ReadOnly = False
        End If
        BindBatchReceipts()
    End Sub

    Protected Sub BindBatchReceipts()
        If hfRecBchID.Value <> "" Then
            sdsRecQuery.SelectCommand = " SELECT " & _
                                                  " vpr.pm_rec_id " & _
                                                  " , vpr.grp_name " & _
                                                  " , vpr.ins_carr_name " & _
                                                  " , vpr.amount " & _
                                                  " , vpr.era_flag " & _
                                                  " , vpr.payment_type " & _
                                                  " , vpr.document_num " & _
                                                  " , vpr.billing_memo " & _
                                                  " , vpr.grp_num " & _
                                                  " , vpr.ins_carr_address_1 " & _
                                                  " , vpr.ins_carr_address_2 " & _
                                                  " , vpr.ins_carr_city " & _
                                                  " , vpr.ins_carr_state " & _
                                                  " , vpr.ins_carr_zip " & _
                                              " FROM " & _
                                                  " vw_pm_receipts    vpr " & _
                                                  " JOIN pm_forward_receipts  pfr  ON  (pfr.pm_rec_id = vpr.pm_rec_id) " & _
                                                  " JOIN pm_forward_rec_batches  pfrb  ON  (pfrb.pm_fwd_rec_bch_id = pfr.pm_fwd_rec_bch_id ) " & _
                                              " WHERE " & _
                                                  " pfrb.pm_fwd_rec_bch_id = " & hfRecBchID.Value & _
                                              " ORDER BY " & _
                                                  " vpr.grp_name,vpr.amount "
            rgBatchReceipts.DataSourceID = sdsRecQuery.ID
            rgBatchReceipts.Rebind()
        Else
            rgBatchReceipts.DataSourceID = ""
            rgBatchReceipts.DataSource = String.Empty
            rgBatchReceipts.Rebind()
        End If
    End Sub

    Protected Sub rgBatchReceipts_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBatchReceipts.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgBatchReceipts.AllowFilteringByColumn = True
            TryCast(rgBatchReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBatchReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            BindBatchReceipts()

        ElseIf e.CommandName = "RemoveFilter" Then
            rgBatchReceipts.AllowFilteringByColumn = False
            ClearFilter(rgBatchReceipts)
            TryCast(rgBatchReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBatchReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            BindBatchReceipts()

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgBatchReceipts)
            BindBatchReceipts()

        ElseIf e.CommandName = "RebindGrid" Or e.CommandName = "Filter" Or e.CommandName = "Sort" Then
            BindBatchReceipts()
        End If
    End Sub

    Protected Sub rgBatchReceipts_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgBatchReceipts.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            TryCast(e.Item.FindControl("imgbtnQueryAttach"), ImageButton).OnClientClick = String.Format("return imgbtnAttach_OnClientClick(this,'rgBatchReceipts', '{0}','{1}')", e.Item.ItemIndex, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pm_rec_id"))
        End If
    End Sub

    Protected Sub rgBatchReceipts_PreRender(sender As Object, e As System.EventArgs) Handles rgBatchReceipts.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgBatchReceipts.AllowFilteringByColumn Then
                TryCast(rgBatchReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgBatchReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

            ElseIf Not rgBatchReceipts.AllowFilteringByColumn Then
                TryCast(rgBatchReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgBatchReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgBatchReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rbPaid_Click(sender As Object, e As System.EventArgs) Handles rbPaid.Click

        Dim message As New OracleParameter

        Try
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            Dim query As String = " DECLARE " & _
                                        " l_amt_to_be_paid          NUMBER ; " & _
                                  " BEGIN " & _
                                        " /*-- Calculating total amount to be paid for this PM Forward Receipt Batch */ " & _
                                        " SELECT " & _
                                              " NVL(SUM(pr.amount), 0) " & _
                                        " INTO " & _
                                              " l_amt_to_be_paid " & _
                                        " FROM " & _
                                              " pm_forward_receipts   pfr " & _
                                              " JOIN pm_receipts            pr            ON ( pfr.pm_rec_id = pr.pm_rec_id ) " & _
                                        " WHERE " & _
                                              " pfr.pm_fwd_rec_bch_id = :P_PM_FWD_REC_BCH_ID ; " & _
                                        " IF l_amt_to_be_paid <> :P_CHK_AMOUNT THEN " & _
                                              " :P_MESSAGE := 'Receipts amount does not match with Check Amount' ; " & _
                                        " RETURN ; " & _
                                        " END IF ; " & _
                                        " /* -- Updating payment info in PM Forward Receipt Batch */ " & _
                                        " UPDATE " & _
                                            " pm_forward_rec_batches " & _
                                        " SET " & _
                                            " chk_number = :P_CHK_NUMBER " & _
                                            " , chk_date = :P_CHK_DATE " & _
                                            " , chk_amount = :P_CHK_AMOUNT " & _
                                            " , status = 'PAID' " & _
                                        " WHERE " & _
                                            " pm_fwd_rec_bch_id = :P_PM_FWD_REC_BCH_ID ; " & _
                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                                  " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'PROBLEM IN UPDATING PM_FORWARD_REC_BATCHES - ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                  " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PM_FWD_REC_BCH_ID", OracleType.Number, 10).Value = hfRecBchID.Value
            cmd.Parameters.Add("P_CHK_NUMBER", OracleType.VarChar, 20).Value = rtbChkNo.Text.ToUpper
            cmd.Parameters.Add("P_CHK_DATE", OracleType.DateTime).Value = rdpChkDate.SelectedDate
            cmd.Parameters.Add("P_CHK_AMOUNT", OracleType.Number, 20).Value = rntbChkAmt.Text
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            If message.Value = "SUCCESS" Then
                rtbStatus.Text = "PAID"
                RadAjaxManager.GetCurrent(Me).Alert("Receipt status is Paid Successfully.")
            Else
                RadAjaxManager.GetCurrent(Me).Alert(message.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        CallReport()
        'rwBatch.Visible = False
        'rwBatch.VisibleOnPageLoad = False
    End Sub

    Protected Sub rbPrint_Click(sender As Object, e As System.EventArgs) Handles rbPrint.Click
        CallReport()
    End Sub

    Public Sub CallReport()
        Dim l_pm_rec_id As String
        For Each item As GridDataItem In rgBatchReceipts.Items
            If l_pm_rec_id = "" Then
                l_pm_rec_id = item.GetDataKeyValue("pm_rec_id")
            Else
                l_pm_rec_id = l_pm_rec_id & "," & item.GetDataKeyValue("pm_rec_id")
            End If
        Next

        Dim l_fileNames As String = GetAttachFileNames(l_pm_rec_id)
        dtFiles.Columns.Add(New DataColumn("FileName"))

        If l_fileNames <> "" Then
            rgDownloadFile.DataSource = GetPrintFileList(l_fileNames)
            rgDownloadFile.Rebind()
        Else
            rgDownloadFile.DataSource = New ArrayList()
            rgDownloadFile.Rebind()
        End If

        rwDownloadFileList.VisibleOnPageLoad = True
        dtFiles.Dispose()
    End Sub

    Public Function GetAttachFileNames(ByVal l_pm_rec_id As String) As String
        Dim l_files As String = ""
        Dim l_fileNames As New OracleParameter

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            Dim query As String = " DECLARE " & _
                                            " l_file_name       CLOB ; " & _
                                  " BEGIN " & _
                                            " DBMS_LOB.CREATETEMPORARY(:P_FILE_NAMES, true); " & _
                                            " FOR att_rec IN ( " & _
                                                    " SELECT " & _
                                                            " att.att_id " & _
                                                    " FROM " & _
                                                            " attachments   att " & _
                                                            " JOIN attachment_types     att_typ ON (att_typ.att_typ_id = att.att_typ_id) " & _
                                                    " WHERE " & _
                                                            " att.pm_rec_id IN(" & l_pm_rec_id & " ) " & _
                                                    " ORDER BY " & _
                                                            " att.pm_rec_id , att_typ.att_typ_code, att.att_id " & _
                                                    " ) " & _
                                 " LOOP " & _
                                            " /* Copying file to blob directory */ " & _
                                            " att_pkg.export_attachment ( att_rec.att_id, l_file_name ) ; " & _
                                            " IF DBMS_LOB.GETLENGTH(:P_FILE_NAMES) = 0 THEN " & _
                                                " :P_FILE_NAMES := l_file_name ; " & _
                                            " ELSE " & _
                                                " :P_FILE_NAMES := :P_FILE_NAMES || '|' || l_file_name ; " & _
                                            " END IF ;" & _
                                 " END LOOP; " & _
                                 " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " RAISE_APPLICATION_ERROR(-20001, SQLERRM); " & _
                                 " END; "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            l_fileNames = New OracleParameter("P_FILE_NAMES", OracleType.Clob)
            l_fileNames.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_fileNames)
            con.Open()
            cmd.ExecuteNonQuery()
            l_files = TryCast(l_fileNames.Value, OracleLob).Value
        Catch ex As Exception
            ramBatchUnknownPymt.Alert(ex.Message.Replace("""", "'"))
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_files
    End Function

    Public Function GetPrintFileList(ByVal l_attfiles As String) As DataTable
        Dim l_files As String
        Dim fileName As String = ""
        Dim pdf As New PdfManager
        Dim parentDoc As IPdfDocument = pdf.CreateDocument
        Dim childDoc As IPdfDocument = pdf.CreateDocument
        Dim drFile As DataRow
        Dim concatString As String
        Dim GrpNum As String = rgBatchReceipts.MasterTableView.DataKeyValues(0)("grp_num")
        If l_attfiles.Split("|").Length = 1 Then
            concatString = DateTime.Now.Year.ToString + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString
            If l_attfiles.Split(".")(1) = "PDF" Then
                parentDoc = pdf.OpenDocument(Session("blob_dir") & l_attfiles)
                fileName = GrpNum + "_BatchPymt_" & concatString & ".pdf"
                parentDoc.Save(Session("blob_dir") & fileName)
                parentDoc = pdf.OpenDocument(Session("blob_dir") & fileName)
            ElseIf l_attfiles.Split(".")(1) = "TXT" Then
                parentDoc = pdf.OpenDocument(Session("blob_dir") & ConvertTxtToPdf(l_attfiles))
                fileName = GrpNum + "_BatchPymt_" & concatString & ".pdf"
                parentDoc.Save(Session("blob_dir") & fileName)
                parentDoc = pdf.OpenDocument(Session("blob_dir") & fileName)
            ElseIf l_attfiles.Split(".")(1) = "DOCX" Then
                drFile = dtFiles.NewRow()
                drFile("FileName") = l_attfiles
                dtFiles.Rows.Add(drFile)
            ElseIf l_attfiles.Split(".")(1) = "DOC" Then
                drFile = dtFiles.NewRow()
                drFile("FileName") = l_attfiles
                dtFiles.Rows.Add(drFile)
            End If
            drFile = dtFiles.NewRow()
            drFile("FileName") = fileName
            dtFiles.Rows.InsertAt(drFile, 0)
        Else
            l_files = l_attfiles.Split("|")(0)

            If l_files.Split(".")(1) = "PDF" Then
                parentDoc = pdf.OpenDocument(Session("blob_dir") & l_files)
            ElseIf l_files.Split(".")(1) = "TXT" Then
                parentDoc = pdf.OpenDocument(Session("blob_dir") & ConvertTxtToPdf(l_files))
            ElseIf l_files.Split(".")(1) = "DOCX" Then
                drFile = dtFiles.NewRow()
                drFile("FileName") = l_files
                dtFiles.Rows.Add(drFile)
            ElseIf l_files.Split(".")(1) = "DOC" Then
                drFile = dtFiles.NewRow()
                drFile("FileName") = l_files
                dtFiles.Rows.Add(drFile)
            End If

            For fileIndex As Integer = 1 To l_attfiles.Split("|").Length - 1
                l_files = l_attfiles.Split("|")(fileIndex)
                concatString = DateTime.Now.Year.ToString + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString

                If l_files.Split(".")(1) = "PDF" Then
                    childDoc = pdf.OpenDocument(Session("blob_dir") & l_files)
                    parentDoc.AppendDocument(childDoc)
                    fileName = GrpNum + "_BatchPymt_" & concatString & ".pdf"
                    parentDoc.Save(Session("blob_dir") & fileName)
                    parentDoc = pdf.OpenDocument(Session("blob_dir") & fileName)
                ElseIf l_files.Split(".")(1) = "TXT" Then
                    childDoc = pdf.OpenDocument(Session("blob_dir") & ConvertTxtToPdf(l_files))
                    parentDoc.AppendDocument(childDoc)
                    fileName = GrpNum + "_BatchPymt_" & concatString & ".pdf"
                    parentDoc.Save(Session("blob_dir") & fileName)
                    parentDoc = pdf.OpenDocument(Session("blob_dir") & fileName)
                ElseIf l_files.Split(".")(1) = "DOCX" Then
                    drFile = dtFiles.NewRow()
                    drFile("FileName") = l_files
                    dtFiles.Rows.Add(drFile)
                ElseIf l_files.Split(".")(1) = "DOC" Then
                    drFile = dtFiles.NewRow()
                    drFile("FileName") = l_files
                    dtFiles.Rows.Add(drFile)
                End If

            Next

            drFile = dtFiles.NewRow()
            drFile("FileName") = fileName
            dtFiles.Rows.InsertAt(drFile, 0)
        End If
        Return dtFiles
    End Function

    Public Function ConvertTxtToPdf(ByVal inputFN As String) As String
        Dim outputFN As String = ""
        Dim pdf As New PdfManager

        Dim txtDoc As IPdfDocument = pdf.CreateDocument
        txtDoc.Title = "Receipt"
        txtDoc.Creator = "Santhi"
        Dim page As IPdfPage = txtDoc.Pages.Add(612, 792)
        Dim str As String = pdf.LoadTextFromFile(Session("blob_dir") & inputFN)

        Dim pageParam As IPdfParam = pdf.CreateParam("x=10, y=782;")

        Do While Len(str) > 0
            Dim count As Integer = page.Canvas.DrawText(str, pageParam, txtDoc.Fonts("Segoe UI"))
            If count = Len(str) Then Exit Do

            page = page.NextPage
            str = Right(str, Len(str) - count)
        Loop
        Dim concatString1 As String = DateTime.Now.Year.ToString + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString
        outputFN = "BatchPymt_" & concatString1 & ".pdf"
        txtDoc.Save(Session("blob_dir") & outputFN, False)
        txtDoc.Close()
        Return outputFN
    End Function

    Public Sub DownloadFile(ByVal fileName As String)

        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & fileName)

        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(fileName, 4) = ".PDF") Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(Session("blob_dir") & fileName) Then
            HttpContext.Current.Response.TransmitFile(Session("blob_dir") & fileName)
        End If

        HttpContext.Current.Response.End()


    End Sub

    Protected Sub rgDownloadFile_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDownloadFile.ItemCommand
        If e.CommandName = "ViewAttach" Then
            DownloadFile(TryCast(sender, RadGrid).MasterTableView.Items(e.Item.ItemIndex).GetDataKeyValue("FileName"))
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Dim query As String
        Dim matchStr As String = ""
        Dim whereCond As String = ""

        If context("matchStr") <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            whereCond = " AND " & _
                        " ( " & _
                                " g.grp_num LIKE '" & matchStr & "'" & _
                                " OR " & _
                                " g.name LIKE '" & matchStr & "' " & _
                        " ) "
        End If



        query = " SELECT " & _
                        " g.grp_id " & _
                        " , g.grp_num " & _
                        " , g.name " & _
                        " , SUM(pr.amount)  tot_rcpt_amt " & _
                " FROM " & _
                        " pm_receipts                   pr " & _
                        " JOIN groups                   g    ON (pr.grp_id = g.grp_id ) " & _
                        " JOIN group_amd_billing_info   gabi ON (g.grp_id = gabi.grp_id) " & _
                " WHERE " & _
                        " pr.status = 'REQ_FWD' " & _
                        " AND " & _
                                " ( " & _
                                        " gabi.ads_billing_method <> 'NONE' " & _
                                  " OR " & _
                                        " gabi.counsel_billing_method <> 'NONE' " & _
                                  " OR " & _
                                        " gabi.medical_billing_method <> 'NONE' " & _
                                " ) " & _
                        " AND NOT EXISTS ( SELECT 1 FROM pm_forward_receipts pfr WHERE pfr.pm_rec_id = pr.pm_rec_id )" & _
                        whereCond & _
                 " GROUP BY " & _
                        " g.grp_id " & _
                        " , g.grp_num " & _
                        " , g.name " & _
                " ORDER BY " & _
                        "tot_rcpt_amt asc, g.grp_num "



        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daStud As New OracleDataAdapter(cmd)
        Dim dtStud As New DataTable()

        Try
            con.Open()
            daStud.Fill(dtStud)
            For Each dtRow As DataRow In dtStud.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("name").ToString()
                itemData.Value = dtRow("grp_id").ToString()
                itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                itemData.Attributes("name") = dtRow("name").ToString()
                itemData.Attributes("tot_rcpt_amt") = String.Format("{0:F}", dtRow("tot_rcpt_amt"))
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtStud.Dispose()
            daStud.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    Public Class ComboBoxItem
        Private _text As String
        Private _value As String

        Public Property Text() As String
            Get
                Return _text
            End Get
            Set(ByVal value As String)
                _text = value
            End Set
        End Property

        Public Property Value() As String
            Get
                Return _value
            End Get
            Set(ByVal value As String)
                _value = value
            End Set
        End Property

    End Class
End Class

Public Class Batches
    Private _PMFwdRecBchID As Int32
    Private _BatchName As String
    Private _Status As String
    Private _ChkNo As String
    Private _ChkDate As String
    Private _ChkAmt As String
    Private _Payee As String
    Private _Attention As String
    Private _Memo As String
    Private _Address As String
    Private _CreationDate As String
    Private _CreatedBy As String
    Private _ErrMsg As String

    Public Property PMFwdRecBchID As Int32
        Get
            Return _PMFwdRecBchID
        End Get
        Set(ByVal value As Int32)
            If Me._PMFwdRecBchID <> value Then
                Me._PMFwdRecBchID = value
            End If
        End Set
    End Property

    Public Property BatchName() As String
        Get
            Return Me._BatchName
        End Get
        Set(ByVal value As String)
            If Me._BatchName <> value Then
                Me._BatchName = value
            End If
        End Set
    End Property

    Public Property Status() As String
        Get
            Return Me._Status
        End Get
        Set(ByVal value As String)
            If Me._Status <> value Then
                Me._Status = value
            End If
        End Set
    End Property

    Public Property ChkNo() As String
        Get
            Return Me._ChkNo
        End Get
        Set(ByVal value As String)
            If Me._ChkNo <> value Then
                Me._ChkNo = value
            End If
        End Set
    End Property

    Public Property ChkDate() As String
        Get
            Return Me._ChkDate
        End Get
        Set(ByVal value As String)
            If Me._ChkDate <> value Then
                Me._ChkDate = value
            End If
        End Set
    End Property

    Public Property ChkAmt() As String
        Get
            Return Me._ChkAmt
        End Get
        Set(ByVal value As String)
            If Me._ChkAmt <> value Then
                Me._ChkAmt = value
            End If
        End Set
    End Property

    Public Property Payee() As String
        Get
            Return Me._Payee
        End Get
        Set(ByVal value As String)
            If Me._Payee <> value Then
                Me._Payee = value
            End If
        End Set
    End Property

    Public Property Attention() As String
        Get
            Return Me._Attention
        End Get
        Set(ByVal value As String)
            If Me._Attention <> value Then
                Me._Attention = value
            End If
        End Set
    End Property

    Public Property Memo() As String
        Get
            Return Me._Memo
        End Get
        Set(ByVal value As String)
            If Me._Memo <> value Then
                Me._Memo = value
            End If
        End Set
    End Property

    Public Property Address() As String
        Get
            Return Me._Address
        End Get
        Set(ByVal value As String)
            If Me._Address <> value Then
                Me._Address = value
            End If
        End Set
    End Property

    Public Property CreationDate() As String
        Get
            Return Me._CreationDate
        End Get
        Set(ByVal value As String)
            If Me._CreationDate <> value Then
                Me._CreationDate = value
            End If
        End Set
    End Property

    Public Property CreatedBy() As String
        Get
            Return Me._CreatedBy
        End Get
        Set(ByVal value As String)
            If Me._CreatedBy <> value Then
                Me._CreatedBy = value
            End If
        End Set
    End Property

    Public Property ErrMsg() As String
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
