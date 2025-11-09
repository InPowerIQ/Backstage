'====================================================================================================
''Purpose : To View MBIInterface Records

''Who               When                What
''--------        -------         -----------------------
'' Shahithya       22-Dec-2015      Initial
'' Sethu. A        12-Feb-2016      Implemented RedirectWelcomeScreen script,filter functionality and modified sdsFlxManualClaims Query
''poorna.K         13-Sep-2016      Add StyleSheeet
''===================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services

Partial Class Flex_MBIInterfaceRecords
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsMBIExportBatches.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsVWMBIPosTxnReqImp.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsVWMBIPosImpTxns.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsMBIEligibilityTxns.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsFlxManualClaims.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsFlxManualClmResults.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If hfMBIExpBchID.Value = "" Then
            rgMBIEligibilityTxns.DataSourceID = ""
            rgMBIEligibilityTxns.DataSource = String.Empty
            rgMBIEligibilityTxns.DataBind()
        End If

        If hfMBIExpBchID.Value <> "" Then
            rgMBIEligibilityTxns.DataSourceID = sdsMBIEligibilityTxns.ID
        End If

        If Not Page.IsPostBack Then
            rtsMBIInterfaceRecords_TabClick(rtsMBIInterfaceRecords, New Telerik.Web.UI.RadTabStripEventArgs(rtsMBIInterfaceRecords.SelectedTab))
        End If

        rbFind.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub btnClick_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnClick.Click
        rdfMBIInterfaceRecords.Rebind()
        If hfFileType.Value = "pos" Then
            rtsMBIInterfaceRecords.Tabs.FindTabByValue("POS").Selected = True
            rpvPOS.Selected = True
            rtsMBIInterfaceRecords_TabClick(rtsMBIInterfaceRecords, New Telerik.Web.UI.RadTabStripEventArgs(rtsMBIInterfaceRecords.SelectedTab))
        ElseIf hfFileType.Value = "elg" Then
            rtsMBIInterfaceRecords.Tabs.FindTabByValue("ELIGIBILITY").Selected = True
            rpvEligibility.Selected = True
            rtsMBIInterfaceRecords_TabClick(rtsMBIInterfaceRecords, New Telerik.Web.UI.RadTabStripEventArgs(rtsMBIInterfaceRecords.SelectedTab))
        ElseIf hfFileType.Value = "clm" Then
            rtsMBIInterfaceRecords.Tabs.FindTabByValue("MANUAL").Selected = True
            rpvManual.Selected = True
            rtsMBIInterfaceRecords_TabClick(rtsMBIInterfaceRecords, New Telerik.Web.UI.RadTabStripEventArgs(rtsMBIInterfaceRecords.SelectedTab))
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetExportBatches(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of ExportBatches)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daExpBatch As New OracleDataAdapter
        Dim dsExpBatch As New DataSet()
        Dim ExportBatches As New System.Collections.Generic.List(Of ExportBatches)
        Dim l_ExpBatch As New ExportBatches
        Dim GetExportBatchesquery As String = String.Empty
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "BatchDate Desc,FileType,filename", sortExpression)
        filterExpression = " WHERE 1 = 1 " & filterExpression

        If filterExpression <> "" Then
            Try
                GetExportBatchesquery = " SELECT " & _
                                " mbi_exp_bch_id          MBIExpBchID " & _
                                " , mbi.batch_date        BatchDate " & _
                                " , mbi.file_type         FileType " & _
                                " , mbi.filename          FileName " & _
                                " , mbi.export_date       ExportDate " & _
                                " , mbi.filename_wo_ext   FileNameWoExt " & _
                         " FROM " & _
                                " mbi_export_batches mbi " & _
                                filterExpression & _
                                sortExpression


                cmd = New OracleCommand(GetExportBatchesquery, con)
                daExpBatch.SelectCommand = cmd
                daExpBatch.Fill(dsExpBatch)

                For Each drExpBatch As DataRow In dsExpBatch.Tables(0).Rows
                    l_ExpBatch = New ExportBatches
                    l_ExpBatch.MBIExpBchID = drExpBatch("MBIExpBchID").ToString

                    If drExpBatch("BatchDate").ToString <> "" Then
                        l_ExpBatch.BatchDate = Format(drExpBatch("BatchDate"), "dd-MMM-yy").ToUpper
                    End If

                    l_ExpBatch.FileType = drExpBatch("FileType").ToString
                    l_ExpBatch.FileName = drExpBatch("FileName").ToString

                    If drExpBatch("ExportDate").ToString <> "" Then
                        l_ExpBatch.ExportDate = Format(drExpBatch("ExportDate"), "dd-MMM-yy").ToUpper
                    End If
                    l_ExpBatch.FileNameWoExt = drExpBatch("FileNameWoExt").ToString
                    l_ExpBatch.ErrMsg = "SUCCESS"
                    ExportBatches.Add(l_ExpBatch)
                Next
            Catch ex As Exception
                l_ExpBatch = New ExportBatches
                l_ExpBatch.ErrMsg = "Problem in retrieving Export Batches. Please contact Administrator"
                ExportBatches.Add(l_ExpBatch)
            Finally
                dsExpBatch.Clear()
                daExpBatch.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return ExportBatches
    End Function

    Public Class ExportBatches
        Private _MBIExpBchID As Int32
        Private _BatchDate As String
        Private _FileType As String
        Private _FileName As String
        Private _ExportDate As String
        Private _FileNameWoExt As String
        Private _errMsg As String

        Public Property MBIExpBchID As Int32
            Get
                Return _MBIExpBchID
            End Get
            Set(ByVal value As Int32)
                If Me._MBIExpBchID <> value Then
                    Me._MBIExpBchID = value
                End If
            End Set
        End Property

        Public Property BatchDate() As String
            Get
                Return Me._BatchDate
            End Get
            Set(ByVal value As String)
                If Me._BatchDate <> value Then
                    Me._BatchDate = value
                End If
            End Set
        End Property

        Public Property FileType() As String
            Get
                Return Me._FileType
            End Get
            Set(ByVal value As String)
                If Me._FileType <> value Then
                    Me._FileType = value
                End If
            End Set
        End Property

        Public Property FileName() As String
            Get
                Return Me._FileName
            End Get
            Set(ByVal value As String)
                If Me._FileName <> value Then
                    Me._FileName = value
                End If
            End Set
        End Property

        Public Property ExportDate() As String
            Get
                Return Me._ExportDate
            End Get
            Set(ByVal value As String)
                If Me._ExportDate <> value Then
                    Me._ExportDate = value
                End If
            End Set
        End Property

        Public Property FileNameWoExt() As String
            Get
                Return Me._FileNameWoExt
            End Get
            Set(ByVal value As String)
                If Me._FileNameWoExt <> value Then
                    Me._FileNameWoExt = value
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

    Public Sub POSTxns()
        If hfMBIExpBchID.Value <> "" Then
            Try
                sdsVWMBIPosImpTxns.SelectCommand = "SELECT " & _
                                                            " mbi_imp_bch_id " & _
                                                            " , imp_rec_status          RecStatus " & _
                                                            " , settlement_date         SettlementDate " & _
                                                            " , settlement_seq_number   SettlementSeqNum " & _
                                                            " , status_pos_txn_status   TxnStatus " & _
                                                            " , claim_ref               ClaimRef " & _
                                                  " FROM " & _
                                                            " vw_mbi_pos_imp_txns " & _
                                                  " WHERE " & _
                                                           " mbi_imp_bch_id = " & hfMBIImpBchId.Value & _
                                                  " ORDER BY " & _
                                                            " imp_rec_status, settlement_seq_number "
                rgVWMBIPosImpTxns.DataSourceID = sdsVWMBIPosImpTxns.ID
                rgVWMBIPosImpTxns.DataBind()

            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
            End Try
        End If

    End Sub

    Protected Sub rgVWMBIPosTxnReqImp_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgVWMBIPosTxnReqImp.ItemCommand
        If e.CommandName = "RowClick" Then
            hfMBIImpBchId.Value = IIf(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("mbi_imp_bch_id").ToString = "", "0", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("mbi_imp_bch_id").ToString)
            POSTxns()
        End If
    End Sub

    Protected Sub rgVWMBIPosTxnReqImp_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgVWMBIPosTxnReqImp.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim Item As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim visible As String = DataBinder.Eval(e.Item.DataItem, "visible").ToString
            If visible = "NO IMPORT RECORDS" Then
                rgVWMBIPosTxnReqImp.MasterTableView.GetColumn("visible").Display = True
                Dim lblItFileName As Label = TryCast(e.Item.FindControl("lblItFileName"), Label)
                lblItFileName.Text = "&lt;&lt; NOT IMPORTED &gt;&gt;"
            ElseIf visible = "" Then
                rgVWMBIPosTxnReqImp.MasterTableView.GetColumn("visible").Display = False
            End If
        End If
    End Sub

    Protected Sub rgVWMBIPosTxnReqImp_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgVWMBIPosTxnReqImp.PreRender
        If rgVWMBIPosTxnReqImp.MasterTableView.Items.Count <> 0 Then
            rgVWMBIPosTxnReqImp.SelectedIndexes.Add(0)
            rgVWMBIPosTxnReqImp.MasterTableView.Items(0).Selected = True
            rgVWMBIPosTxnReqImp.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If
    End Sub

    Protected Sub rtsMBIInterfaceRecords_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsMBIInterfaceRecords.TabClick
        If rtsMBIInterfaceRecords.SelectedTab.Value = "POS" Then
            rtsMBIInterfaceRecords.FindTabByValue("POS").Visible = True
            rtsMBIInterfaceRecords.FindTabByValue("ELIGIBILITY").Visible = False
            rtsMBIInterfaceRecords.FindTabByValue("MANUAL").Visible = False
            rgVWMBIPosTxnReqImp.Rebind()
            rgVWMBIPosImpTxns.Rebind()
        ElseIf rtsMBIInterfaceRecords.SelectedTab.Value = "ELIGIBILITY" Then
            rtsMBIInterfaceRecords.FindTabByValue("ELIGIBILITY").Visible = True
            rtsMBIInterfaceRecords.FindTabByValue("POS").Visible = False
            rtsMBIInterfaceRecords.FindTabByValue("MANUAL").Visible = False
            rgMBIEligibilityTxns.Rebind()
        ElseIf rtsMBIInterfaceRecords.SelectedTab.Value = "MANUAL" Then
            rtsMBIInterfaceRecords.FindTabByValue("MANUAL").Visible = True
            rtsMBIInterfaceRecords.FindTabByValue("ELIGIBILITY").Visible = False
            rtsMBIInterfaceRecords.FindTabByValue("POS").Visible = False
            rgFlxManualClms.Rebind()
            rgFlxManualClmResults.Rebind()
        End If
    End Sub

    Protected Sub rgFlxManualClms_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFlxManualClms.ItemCommand
        If e.CommandName = "RowClick" Then
            hfFlxClmDetId.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("flx_clm_det_id")
            ClmResults()
        End If

        'To hide & show Filter
        Dim cmdItem As GridCommandItem = DirectCast(rgFlxManualClms.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgFlxManualClms.AllowFilteringByColumn = True
            ClearFilterExpression(rgFlxManualClms)
            rgFlxManualClms.Rebind()
            TryCast(rgFlxManualClms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgFlxManualClms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgFlxManualClms.AllowFilteringByColumn = False
            rgFlxManualClms.Rebind()
            TryCast(rgFlxManualClms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgFlxManualClms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgFlxManualClms)
            rgFlxManualClms.Rebind()
            rgFlxManualClms.AllowFilteringByColumn = True
        End If

    End Sub

    Protected Sub rgFlxManualClms_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFlxManualClms.PreRender
        If rgFlxManualClms.MasterTableView.Items.Count <> 0 And rgFlxManualClms.SelectedIndexes.Count = 0 Then
            rgFlxManualClms.SelectedIndexes.Add(0)
            rgFlxManualClms.MasterTableView.Items(0).Selected = True
            rgFlxManualClms.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgFlxManualClms.MasterTableView.Items.Count = 0 Then
            rgFlxManualClmResults.DataSourceID = ""
            rgFlxManualClmResults.DataSource = String.Empty
        End If

        'To Hide/Show filter
        If rgFlxManualClms.AllowFilteringByColumn Then
            TryCast(rgFlxManualClms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFlxManualClms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgFlxManualClms.AllowFilteringByColumn Then
            TryCast(rgFlxManualClms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgFlxManualClms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFlxManualClms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub rgFlxManualClmResults_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFlxManualClmResults.PreRender
        If rgFlxManualClmResults.MasterTableView.Items.Count <> 0 And rgFlxManualClmResults.SelectedIndexes.Count = 0 Then
            rgFlxManualClmResults.SelectedIndexes.Add(0)
            rgFlxManualClmResults.MasterTableView.Items(0).Selected = True
        End If
    End Sub

    Protected Sub rgMBIEligibilityTxns_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMBIEligibilityTxns.ItemCommand
        'To hide & show Filter
        Dim cmdItem As GridCommandItem = DirectCast(rgMBIEligibilityTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgMBIEligibilityTxns.AllowFilteringByColumn = True
            ClearFilterExpression(rgMBIEligibilityTxns)
            rgMBIEligibilityTxns.Rebind()
            TryCast(rgMBIEligibilityTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgMBIEligibilityTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgMBIEligibilityTxns.AllowFilteringByColumn = False
            rgMBIEligibilityTxns.Rebind()
            TryCast(rgMBIEligibilityTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgMBIEligibilityTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgMBIEligibilityTxns)
            rgMBIEligibilityTxns.Rebind()
            rgMBIEligibilityTxns.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgMBIEligibilityTxns_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgMBIEligibilityTxns.PreRender
        'To Hide/Show filter
        If rgMBIEligibilityTxns.AllowFilteringByColumn Then
            TryCast(rgMBIEligibilityTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMBIEligibilityTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgMBIEligibilityTxns.AllowFilteringByColumn Then
            TryCast(rgMBIEligibilityTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgMBIEligibilityTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMBIEligibilityTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgVWMBIPosImpTxns_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgVWMBIPosImpTxns.ItemCommand
        'To hide & show Filter
        Dim cmdItem As GridCommandItem = DirectCast(rgVWMBIPosImpTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgVWMBIPosImpTxns.AllowFilteringByColumn = True
            ClearFilterExpression(rgVWMBIPosImpTxns)
            POSTxns()
            TryCast(rgVWMBIPosImpTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPOSShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgVWMBIPosImpTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPOSShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgVWMBIPosImpTxns.AllowFilteringByColumn = False
            POSTxns()
            TryCast(rgVWMBIPosImpTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPOSShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgVWMBIPosImpTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPOSShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgVWMBIPosImpTxns)
            POSTxns()
            rgVWMBIPosImpTxns.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgVWMBIPosImpTxns_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgVWMBIPosImpTxns.PreRender
        If rgVWMBIPosImpTxns.MasterTableView.Items.Count <> 0 And rgVWMBIPosImpTxns.SelectedIndexes.Count = 0 Then
            rgVWMBIPosImpTxns.SelectedIndexes.Add(0)
            rgVWMBIPosImpTxns.MasterTableView.Items(0).Selected = True
        End If

        'To Hide/Show filter
        If rgVWMBIPosImpTxns.AllowFilteringByColumn Then
            TryCast(rgVWMBIPosImpTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPOSShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgVWMBIPosImpTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPOSShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgVWMBIPosImpTxns.AllowFilteringByColumn Then
            TryCast(rgVWMBIPosImpTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPOSShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgVWMBIPosImpTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPOSShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgVWMBIPosImpTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPOSClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each GridCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf GridCol Is GridColumn Then
                Dim GridClmn As GridColumn = TryCast(GridCol, GridColumn)
                GridClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Public Sub ClmResults()
        If hfMBIExpBchID.Value <> "" Then
            Try
                sdsFlxManualClmResults.SelectCommand = "SELECT " & _
                                                            " fmcr.flx_clm_det_id " & _
                                                            " , fmcr.flx_clm_det_res_id " & _
                                                            " , fmcr.status " & _
                                                            " , fmcr.mbi_resp_code " & _
                                                            " , mbi_pkg.mbi_get_resp_desc(fmcr.mbi_resp_code)         RespDesc " & _
                                                            " , mrb.filename " & _
                                                            " , mrb.result_date " & _
                                                   " FROM " & _
                                                            " flex_manual_claim_results fmcr " & _
                                                            " JOIN mbi_result_records 	mrr ON (mrr.mbi_res_txn_rec_id = fmcr.mbi_res_txn_rec_id) " & _
                                                            " JOIN mbi_result_batches 	mrb ON (mrb.mbi_res_bch_id = mrr.mbi_res_bch_id) " & _
                                                    " WHERE " & _
                                                            " fmcr.flx_clm_det_id = " & hfFlxClmDetId.Value
                rgFlxManualClmResults.DataSourceID = sdsFlxManualClmResults.ID
                rgFlxManualClmResults.DataBind()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
            End Try
        End If

    End Sub

    Protected Sub OnLoad_focus(ByVal sender As Object, ByVal e As System.EventArgs)
        sender.focus()
        sender.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class


