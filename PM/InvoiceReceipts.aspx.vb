'=========================================================================================================================================
'' Purpose : PM Invoice Receipts

''   Who                    When                What  
'' ----------            -----------           -------
'' Jaiyanthi P H         25-May-2015          Initial
''
'' Jaiyanthi P H         24_Aug_2015          In Receipt Batches tab Alignment Changes done,Mozilla Browser Issues solved by using onfocus event
''                                            Set focus during Onchange in Apply Receipt tab
''
'' Jaiyanthi P H         28_Aug_2015          Set green colour In Apply receipt tab for receipt applied amount when its value changes.
''
'' Jaiyanthi P H         11-Sep-2015          In all Combo Box, did changes for dropdown selection using tab
''
'' Jaiyanthi P H         05-Sep-2015          Model Changed
''
'' Jaiyanthi P H         06-Sep-2015          set ajax for search in Receipt tab
''
'' Jaiyanthi P H         07-Sep-2015          Model Changed,Imaging Tab Changed to SqlDataSource,Updating Issue solved in Receipt Batch tab
''
'' Prasanna              09-Oct-2015          Added Page_Unload Event 
''
'' Jaiyanthi P H         20-Oct-2015          Added Delete RadButton in EditItemTemplate in Receipt Batches tab,In Apply Receipt Group selection problem fixed for IE 9 browser
''
'' Jaiyanthi P H         05-Sep-2015          Show Filter-Hide Filter modified ,Set no case sensitive for filter in Receipt Batches tab.
''
'' Jaiyanthi P H         03-May-2016          Allignment changes done in Receipt Batches tab.Show Filter-Hide Filter width modified in Query Receipt and Query Invoice Tab
''                                            In Imaging Tab added Grid Rebind while Attachment window close.Maximum length for Applied Amount is set to 13 in Applied Tab
''
'' Jaiyanthi P H         03-May-2016          Maximum length for Applied Amount is set to 16 in Applied Tab
''
'' Vijaya Vaishnavi.J.M  13-Sep-2016          Added Ajax Loading Panel
''
'' Karthik               06-Oct-2016          Changed ucAttachment to ucClientAttachments.
''
'' Nandhinidevi          04-oct-2016          Which receipts have a exp_bat_id , in that receipts don’t Allow to Enter a Applied Amount.
''
'' Nandhinidevi          30-Nov-2016          To Fixed the script Error in IE.
''
'' Vignesh Babu.S.S      03-Jan-2017          To Add F8 Option in Imaging, Query Receipt, Query Invoice Tab
''
'' Sushmitha S.R         21-Jun-2018          Moved "Show All?" into grid in Imaging tab.

'' Bilal J               17-Jan-2019          Added a New Memo Textbox in Apply Receipts Tab.

'' Yogeshkumar KG        06-June-2019         To allow -ve open amount also in apply receipt tab.

'' Madhumitha M          18-Oct-2019          Added Print Button in Receipt Batches Tab to Print PMReceiptsList Report.
''
'' Madhumitha M          24-Dec-2019          Changed the PMReceiptsList Report Name  to PMInvoiceRecList Report.
''
'' Poorna K              13-Apr-2020          Changed the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                            To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
'===========================================================================================================================================================
Imports Telerik.Web.UI
Imports System.IO
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class PM_InvoiceReceipts
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim report As New wsBackStage
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim sdr As OracleDataReader
    Dim msg As OracleParameter
    Dim cbShowAllChk As Boolean = False

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load


        TryCast(TryCast(ucReceiptBatch.FindControl("rwReceipts"), RadWindow).Controls(0).FindControl("rgReceiptBatch"), RadGrid).MasterTableView.GetColumn("STATUS").Visible = False
        TryCast(ucReceiptBatch.FindControl("hfMode"), HiddenField).Value = "Invoice"
        edsInvoiceReceiptBatch.ConnectionString = l_connStr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "PMInvoieReceipts")
        edsInvoiceReceipts.ConnectionString = l_connStr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "PMInvoieReceipts")
        sdsInvoiceImagingReceipt.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsDummyImagingReceipt.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsAppliedReceipt.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsQueryReceipt.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsQueryInvoice.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        sdsQueryInvoiceReceipt.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsAppliedInvReceipt.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsPMSystem.asmx"))
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))


        If hfRecpBatchId.Value <> "" Then
            rgInvoiceReceipts.MasterTableView.EditMode = GridEditMode.Batch
        Else
            rgInvoiceReceipts.MasterTableView.EditMode = GridEditMode.InPlace
        End If

        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"

        Dim rcbPMGrp As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        AddHandler rcbPMGrp.SelectedIndexChanged, AddressOf rcbPMGrp_SelectedIndexChanged
        rcbPMGrp.OnClientDropDownOpening = "GrpNum_OnClientDropDownOpening"
        rcbPMGrp.OnClientSelectedIndexChanged = "GrpNumSelectedIndexChanged"
        rcbPMGrp.OnClientTextChange = "GrpNum_OnClientTextChange"
        rcbPMGrp.Width = System.Web.UI.WebControls.Unit.Pixel(150)

        If Page.Request.Params("__EVENTTARGET") IsNot Nothing Then
            If Page.Request.Params("__EVENTTARGET").Contains("rbAttachSave") Then
                TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow).Visible = True
                TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow).VisibleOnPageLoad = True
            End If
        End If

        '' Added By Vignesh Babu.S.S on 01-03-2017
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

    End Sub

    Protected Sub rcbPMGrp_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        Dim rcbPMGrp As RadComboBox = TryCast(sender, RadComboBox)
        If sender.SelectedValue <> "" Then
            rcbPMGrp.Focus()
        End If
    End Sub

    Protected Sub rdfInvoiceReceiptBatch_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfInvoiceReceiptBatch.PreRender
        If rdfInvoiceReceiptBatch.Items.Count > 0 Then
            rdfInvoiceReceiptBatch.Items(0).FireCommandEvent("Edit", "")
        Else
            rdfInvoiceReceiptBatch.IsItemInserted = True
        End If
        rdfInvoiceReceiptBatch.Rebind()
    End Sub

    Protected Sub rdfInvoiceReceiptBatch_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfInvoiceReceiptBatch.ItemCommand
        If e.CommandName = "InitInsert" Then
            hfRecpBatchId.Value = ""
        End If

    End Sub

    Protected Sub rdfReceiptBatch_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfInvoiceReceiptBatch.ItemCreated
        If TypeOf e.Item Is RadDataFormInsertItem Then
            Dim insertitem As RadDataFormInsertItem = DirectCast(e.Item, RadDataFormInsertItem)
            Dim rdpDate As RadDatePicker = TryCast(insertitem.FindControl("rdpDate"), RadDatePicker)
            rdpDate.SelectedDate = Date.Today
        End If


    End Sub

    Protected Sub rgInvoiceReceipts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInvoiceReceipts.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgInvoiceReceipts.AllowFilteringByColumn = True
            TryCast(rgInvoiceReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInvoiceReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgInvoiceReceipts.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgInvoiceReceipts.AllowFilteringByColumn = False
            ReceiptPostingClearFilter(rgInvoiceReceipts)
            TryCast(rgInvoiceReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInvoiceReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgInvoiceReceipts.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ReceiptPostingClearFilter(rgInvoiceReceipts)
            rgInvoiceReceipts.Rebind()
            rgInvoiceReceipts.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgInvoiceReceipts.Rebind()
        End If

        Dim groupValue As String

        If e.CommandName = "Update" Then
            edsInvoiceReceipts.UpdateParameters("PM_INV_REC_BCH_ID").DefaultValue = hfRecpBatchId.Value
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues
            Dim oldValues As Hashtable = argument.OldValues
            newValues.Remove("GROUPS.NAME")
            newValues.Remove("GROUPS.GRP_NUM")
            Dim GroupID As String = False

            If (newValues("GRP_ID") <> "") Then
                groupValue = argument.NewValues("GRP_ID").ToString
                For CheckValue As Integer = 0 To groupValue.Length - 1
                    If Char.IsLetter(groupValue.Chars(CheckValue)) Then
                        CheckValue = groupValue.Length
                        GroupID = True
                    End If
                Next
                If GroupID = True Then
                    newValues.Remove("GRP_ID")
                End If
            End If

        End If


        If e.CommandName = "InitInsert" Then
            edsInvoiceReceipts.InsertParameters("PM_INV_REC_BCH_ID").DefaultValue = hfRecpBatchId.Value
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues
            newValues.Remove("GROUPS.NAME")
            newValues.Remove("GROUPS.GRP_NUM")
        End If



    End Sub

    Protected Sub btnSelRecepBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSelRecepBatch.Click
        rdfInvoiceReceiptBatch.IsItemInserted = False
        rdfInvoiceReceiptBatch.Rebind()
        rgInvoiceReceipts.Rebind()

        If hfRecpBatchId.Value <> "" Then
            rgInvoiceReceipts.MasterTableView.EditMode = GridEditMode.Batch
        Else
            rgInvoiceReceipts.MasterTableView.EditMode = GridEditMode.InPlace
        End If

        TryCast(ucReceiptBatch.FindControl("rwReceipts"), RadWindow).VisibleOnPageLoad = False


    End Sub

    Protected Sub edsInvoiceReceiptBatch_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInvoiceReceiptBatch.Inserted
        hfRecpBatchId.Value = TryCast(e.Entity, PMInvoiceReceiptsModel.PM_INV_REC_BATCHES).PM_INV_REC_BCH_ID
    End Sub

    Protected Sub edsInvoiceReceiptBatch_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInvoiceReceiptBatch.Updated
        hfRecpBatchId.Value = TryCast(e.Entity, PMInvoiceReceiptsModel.PM_INV_REC_BATCHES).PM_INV_REC_BCH_ID

    End Sub

    Protected Sub edsInvoiceReceipts_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsInvoiceReceipts.Selecting
        If e.DataSource.Where <> "" Then
            e.DataSource.Where += " AND "
            If rgInvoiceReceipts.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connStr.GenerateWhereClause(rgInvoiceReceipts, e.DataSource.Where).ToUpper
            End If
        End If

        If rgInvoiceReceipts.MasterTableView.AllowFilteringByColumn Then
            e.DataSource.Where = e.DataSource.Where.Replace("GRP_ID", "GROUPS.GRP_NUM")
        End If

        e.DataSource.Where += "it.PM_INV_REC_BCH_ID= " & IIf(hfRecpBatchId.Value = "", "0", hfRecpBatchId.Value)
    End Sub

    Protected Sub rgInvoiceReceipts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInvoiceReceipts.PreRender

        If hfRecpBatchId.Value <> "" Then
            rgInvoiceReceipts.MasterTableView.EditMode = GridEditMode.Batch
        Else
            rgInvoiceReceipts.MasterTableView.EditMode = GridEditMode.InPlace
        End If

        rgInvoiceReceipts.Rebind()
        If hfRecpBatchId.Value <> "" Then

            TryCast(rgInvoiceReceipts.MasterTableView.GetBatchEditorContainer("GRP_ID").FindControl("ucGroupForGrid").FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
            Dim rcbGroup As RadComboBox = TryCast(rgInvoiceReceipts.MasterTableView.GetBatchEditorContainer("GRP_ID").FindControl("ucGroupForGrid").FindControl("rcbGroup"), RadComboBox)
            rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
            rcbGroup.Width = System.Web.UI.WebControls.Unit.Pixel(140)
            rcbGroup.Filter = RadComboBoxFilter.None
        End If
        'TryCast(DirectCast(rgInvoiceReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("RefreshButton"), Button).Visible = False


        'TryCast(DirectCast(rgInvoiceReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("RebindGridButton"), LinkButton).OnClientClick = "return RebindGridButton_OnClientClick(this);"




        If rgInvoiceReceipts.AllowFilteringByColumn Then
            TryCast(rgInvoiceReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInvoiceReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgInvoiceReceipts.AllowFilteringByColumn Then
            TryCast(rgInvoiceReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgInvoiceReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInvoiceReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsClrFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgInvoiceReceipts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInvoiceReceipts.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            'TryCast(DirectCast(rgInvoiceReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("InitInsertButton"), LinkButton).OnClientClick = String.Format("return ReceiptInsert_Click(this);")
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("DelCmdClmn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Group  - {0}?');", TryCast(dataItem.FindControl("lblGrpNum"), Label).Text)
            End If
            TryCast(e.Item.FindControl("lblItHidden"), Label).Text = GetAppliedReceipt(rgInvoiceReceipts.MasterTableView.DataKeyValues(e.Item.ItemIndex)("PM_INV_REC_ID"))
        End If
        'TryCast(e.Item.FindControl("txtGrpIDHidden"), TextBox).TabIndex = 1




    End Sub

    '' Modified By Vignesh Babu.S.S on 12-30-2016 To Add Conditional Statement 
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgInvoiceReceipts.MasterTableView.GetColumn("GRP_ID").CurrentFilterValue = "" Then
            rgInvoiceReceipts.MasterTableView.GetColumn("GRP_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoiceReceipts.MasterTableView.GetColumn("DOCUMENT_TYPE").CurrentFilterValue = "" Then
            rgInvoiceReceipts.MasterTableView.GetColumn("DOCUMENT_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoiceReceipts.MasterTableView.GetColumn("DOCUMENT_NUMBER").CurrentFilterValue = "" Then
            rgInvoiceReceipts.MasterTableView.GetColumn("DOCUMENT_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoiceReceipts.MasterTableView.GetColumn("AMOUNT").CurrentFilterValue = "" Then
            rgInvoiceReceipts.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInvoiceReceipts.MasterTableView.GetColumn("MEMO").CurrentFilterValue = "" Then
            rgInvoiceReceipts.MasterTableView.GetColumn("MEMO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoiceReceipts.MasterTableView.GetColumn("GROUPS.NAME").CurrentFilterValue = "" Then
            rgInvoiceReceipts.MasterTableView.GetColumn("GROUPS.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgInvoiceReceiptImaging.MasterTableView.GetColumn("BATCH_DATE").CurrentFilterValue = "" Then
            rgInvoiceReceiptImaging.MasterTableView.GetColumn("BATCH_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInvoiceReceiptImaging.MasterTableView.GetColumn("GRP_NUM").CurrentFilterValue = "" Then
            rgInvoiceReceiptImaging.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgInvoiceReceiptImaging.MasterTableView.GetColumn("DOCUMENT_TYPE").CurrentFilterValue = "" Then
            rgInvoiceReceiptImaging.MasterTableView.GetColumn("DOCUMENT_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoiceReceiptImaging.MasterTableView.GetColumn("DOCUMENT_NUMBER").CurrentFilterValue = "" Then
            rgInvoiceReceiptImaging.MasterTableView.GetColumn("DOCUMENT_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInvoiceReceiptImaging.MasterTableView.GetColumn("AMOUNT").CurrentFilterValue = "" Then
            rgInvoiceReceiptImaging.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInvoiceReceiptImaging.MasterTableView.GetColumn("MEMO").CurrentFilterValue = "" Then
            rgInvoiceReceiptImaging.MasterTableView.GetColumn("MEMO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoiceReceiptImaging.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgInvoiceReceiptImaging.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoiceReceiptImaging.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgInvoiceReceiptImaging.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgInvoiceReceiptQuery.MasterTableView.GetColumn("GRP_NUM").CurrentFilterValue = "" Then
            rgInvoiceReceiptQuery.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoiceReceiptQuery.MasterTableView.GetColumn("AMOUNT").CurrentFilterValue = "" Then
            rgInvoiceReceiptQuery.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInvoiceReceiptQuery.MasterTableView.GetColumn("APPLIED_AMOUNT").CurrentFilterValue = "" Then
            rgInvoiceReceiptQuery.MasterTableView.GetColumn("APPLIED_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInvoiceReceiptQuery.MasterTableView.GetColumn("OPEN_AMOUNT").CurrentFilterValue = "" Then
            rgInvoiceReceiptQuery.MasterTableView.GetColumn("OPEN_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInvoiceReceiptQuery.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgInvoiceReceiptQuery.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoiceReceiptQuery.MasterTableView.GetColumn("DOCUMENT_TYPE").CurrentFilterValue = "" Then
            rgInvoiceReceiptQuery.MasterTableView.GetColumn("DOCUMENT_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoiceReceiptQuery.MasterTableView.GetColumn("DOCUMENT_NUMBER").CurrentFilterValue = "" Then
            rgInvoiceReceiptQuery.MasterTableView.GetColumn("DOCUMENT_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInvoiceReceiptQuery.MasterTableView.GetColumn("BATCH_DATE").CurrentFilterValue = "" Then
            rgInvoiceReceiptQuery.MasterTableView.GetColumn("BATCH_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If


        If rgAppliedQuery.MasterTableView.GetColumn("INV_NUM").CurrentFilterValue = "" Then
            rgAppliedQuery.MasterTableView.GetColumn("INV_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAppliedQuery.MasterTableView.GetColumn("LAST_UPDATE_DATE").CurrentFilterValue = "" Then
            rgAppliedQuery.MasterTableView.GetColumn("LAST_UPDATE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAppliedQuery.MasterTableView.GetColumn("INVOICE_AMOUNT").CurrentFilterValue = "" Then
            rgAppliedQuery.MasterTableView.GetColumn("INVOICE_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAppliedQuery.MasterTableView.GetColumn("APPLIED_AMOUNT").CurrentFilterValue = "" Then
            rgAppliedQuery.MasterTableView.GetColumn("APPLIED_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAppliedQuery.MasterTableView.GetColumn("OPEN_AMOUNT").CurrentFilterValue = "" Then
            rgAppliedQuery.MasterTableView.GetColumn("OPEN_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAppliedQuery.MasterTableView.GetColumn("HC_NAME").CurrentFilterValue = "" Then
            rgAppliedQuery.MasterTableView.GetColumn("HC_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgQueryInvApplied.MasterTableView.GetColumn("INV_NUM").CurrentFilterValue = "" Then
            rgQueryInvApplied.MasterTableView.GetColumn("INV_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgQueryInvApplied.MasterTableView.GetColumn("INVOICE_AMOUNT").CurrentFilterValue = "" Then
            rgQueryInvApplied.MasterTableView.GetColumn("INVOICE_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgQueryInvApplied.MasterTableView.GetColumn("APPLIED_AMOUNT").CurrentFilterValue = "" Then
            rgQueryInvApplied.MasterTableView.GetColumn("APPLIED_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgQueryInvApplied.MasterTableView.GetColumn("OPEN_AMOUNT").CurrentFilterValue = "" Then
            rgQueryInvApplied.MasterTableView.GetColumn("OPEN_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgQueryInvApplied.MasterTableView.GetColumn("HC_NAME").CurrentFilterValue = "" Then
            rgQueryInvApplied.MasterTableView.GetColumn("HC_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgQueryInvApplied.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgQueryInvApplied.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgQueryInvApplied.MasterTableView.GetColumn("GRP_NUM").CurrentFilterValue = "" Then
            rgQueryInvApplied.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAppliedInvReceipt.MasterTableView.GetColumn("GRP_NUM").CurrentFilterValue = "" Then
            rgAppliedInvReceipt.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAppliedInvReceipt.MasterTableView.GetColumn("APPLIED_AMOUNT").CurrentFilterValue = "" Then
            rgAppliedInvReceipt.MasterTableView.GetColumn("APPLIED_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAppliedInvReceipt.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgAppliedInvReceipt.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAppliedInvReceipt.MasterTableView.GetColumn("DOCUMENT_TYPE").CurrentFilterValue = "" Then
            rgAppliedInvReceipt.MasterTableView.GetColumn("DOCUMENT_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAppliedInvReceipt.MasterTableView.GetColumn("DOCUMENT_NUMBER").CurrentFilterValue = "" Then
            rgAppliedInvReceipt.MasterTableView.GetColumn("DOCUMENT_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAppliedInvReceipt.MasterTableView.GetColumn("BATCH_DATE").CurrentFilterValue = "" Then
            rgAppliedInvReceipt.MasterTableView.GetColumn("BATCH_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If hfFilter.Value = "Yes" Then
            rgInvoiceReceipts.MasterTableView.CommandItemSettings.RefreshText = "Show Filter"
        Else
            rgInvoiceReceipts.MasterTableView.CommandItemSettings.RefreshText = "Hide Filter"
        End If

    End Sub

    Protected Sub ReceiptPostingClearFilter(ByVal filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clumn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rdfInvoiceReceiptBatch_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfInvoiceReceiptBatch.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rdfInvoiceReceiptBatch_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfInvoiceReceiptBatch.ItemInserted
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

    Protected Sub rdfInvoiceReceiptBatch_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfInvoiceReceiptBatch.ItemUpdated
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

    Protected Sub rgInvoiceReceipts_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgInvoiceReceipts.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInvoiceReceipts_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgInvoiceReceipts.ItemInserted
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

    Protected Sub rgInvoiceReceipts_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgInvoiceReceipts.ItemUpdated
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

    '' Modified By Vignesh Babu.S.S on 01-03-2017 To rebind the Grid When closing Attachment Usercontrol
    Protected Sub btnAttachmentClose_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnAttachmentClose.Click
        ''rgInvoiceReceiptImaging.Rebind()
        BindRecordInvoiceReceiptImaging()
    End Sub

    '' Modified By Vignesh Babu.S.S on 01-03-2017
    Protected Sub rgInvoiceReceiptImaging_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInvoiceReceiptImaging.ItemCommand
        cbShowAllChk = TryCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("cbShowAll"), CheckBox).Checked
        Dim cmdItem As GridCommandItem = DirectCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgInvoiceReceiptImaging.AllowFilteringByColumn = True
            ClearFilterExpression(rgInvoiceReceiptImaging)
            hfDocTypeInvoiceReceiptImaging.Value = ""
            'rgInvoiceReceiptImaging.Rebind()
            'If rgInvoiceReceiptImaging.DataSourceID = "sdsInvoiceImagingReceipt" Then
            '    BindRecordInvoiceReceiptImaging()
            'Else
            '    BindRecordInvoiceReceiptImagingDummy()
            'End If
            If cbShowAllChk = True Then
                BindRecordInvoiceReceiptImagingDummy()
            Else
                BindRecordInvoiceReceiptImaging()
            End If

            If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                TryCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            End If
        ElseIf e.CommandName = "RemoveFilter" Then
            rgInvoiceReceiptImaging.AllowFilteringByColumn = False
            hfDocTypeInvoiceReceiptImaging.Value = ""
            'rgInvoiceReceiptImaging.Rebind()
            'If rgInvoiceReceiptImaging.DataSourceID = "sdsInvoiceImagingReceipt" Then
            '    BindRecordInvoiceReceiptImaging()
            'Else
            '    BindRecordInvoiceReceiptImagingDummy()
            'End If
            If cbShowAllChk = True Then
                BindRecordInvoiceReceiptImagingDummy()
            Else
                BindRecordInvoiceReceiptImaging()
            End If

            If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                TryCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "Show Filter"
            End If
        ElseIf e.CommandName = "ClearFilter" Then
            hfDocTypeInvoiceReceiptImaging.Value = ""
            ClearFilterExpression(rgInvoiceReceiptImaging)
            'rgInvoiceReceiptImaging.Rebind()
            'If rgInvoiceReceiptImaging.DataSourceID = "sdsInvoiceImagingReceipt" Then
            '    BindRecordInvoiceReceiptImaging()
            'Else
            '    BindRecordInvoiceReceiptImagingDummy()
            'End If
            If cbShowAllChk = True Then
                BindRecordInvoiceReceiptImagingDummy()
            Else
                BindRecordInvoiceReceiptImaging()
            End If


        ElseIf e.CommandName = "RebindGrid" Then
            'rgInvoiceReceiptImaging.Rebind()
            If rgInvoiceReceiptImaging.DataSourceID = "sdsInvoiceImagingReceipt" Then
                BindRecordInvoiceReceiptImaging()
            Else
                BindRecordInvoiceReceiptImagingDummy()
            End If
        ElseIf e.CommandName <> "RowClick" Then
            'rgInvoiceReceiptImaging.DataSourceID = sdsInvoiceImagingReceipt.ID
            'rgInvoiceReceiptImaging.Rebind()
            If TypeOf e.Item Is GridFilteringItem Then
                hfDocTypeInvoiceReceiptImaging.Value = ""
                hfDocTypeInvoiceReceiptImaging.Value = TryCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbDocumentType"), RadComboBox).SelectedValue
            End If
            If e.CommandName = "Sort" Then
                If rgInvoiceReceiptImaging.DataSourceID = "sdsInvoiceImagingReceipt" Then
                    BindRecordInvoiceReceiptImaging()
                Else
                    BindRecordInvoiceReceiptImagingDummy()
                End If
            Else
                BindRecordInvoiceReceiptImaging()
            End If
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each InvCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf InvCol Is GridTemplateColumn Then
                Dim InvClmn As GridTemplateColumn = TryCast(InvCol, GridTemplateColumn)
                InvClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    '' Modified By Vignesh Babu.S.S on 01-03-2017
    Protected Sub rgInvoiceReceiptImaging_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInvoiceReceiptImaging.ItemDataBound
        If TypeOf (e.Item) Is GridDataItem Then
            TryCast(e.Item.FindControl("imgbtnAttach"), ImageButton).OnClientClick = String.Format("return imgbtnAttach_OnClientClick(this,'{0}')", e.Item.ItemIndex)
        End If
        If TypeOf e.Item Is GridFilteringItem Then
            If hfDocTypeInvoiceReceiptImaging.Value <> "" Then
                TryCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbDocumentType"), RadComboBox).SelectedValue = hfDocTypeInvoiceReceiptImaging.Value
            End If
        End If
    End Sub

    '' Modified By Vignesh Babu.S.S on 01-03-2017
    Protected Sub rgInvoiceReceiptImaging_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInvoiceReceiptImaging.PreRender
        TryCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("cbShowAll"), CheckBox).Checked = cbShowAllChk
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgInvoiceReceiptImaging.AllowFilteringByColumn Then
                TryCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgInvoiceReceiptImaging.AllowFilteringByColumn Then
                TryCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    '' Modified By Vignesh Babu.S.S on 01-03-2017
    Protected Sub rtsInvoiceReceiptBatch_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsInvoiceReceiptBatch.TabClick
        If rtsInvoiceReceiptBatch.SelectedIndex = 1 Then
            'rgInvoiceReceiptImaging.DataSourceID = "sdsInvoiceImagingReceipt"
            'rgInvoiceReceiptImaging.Rebind()
            If cbShowAllChk = True Then
                If rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
                    If rgInvoiceReceiptImaging.MasterTableView.FilterExpression <> "" Or TryCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbDocumentType"), RadComboBox).SelectedValue <> "All" Then
                        BindRecordInvoiceReceiptImaging()
                    Else
                        BindRecordInvoiceReceiptImagingDummy()
                    End If
                Else
                    BindRecordInvoiceReceiptImagingDummy()
                End If
            Else
                BindRecordInvoiceReceiptImaging()
            End If

        End If

        If rtsInvoiceReceiptBatch.SelectedIndex = 2 Then
            Dim rcbPMGrp As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
            rcbPMGrp.ClearSelection()
            rcbPMGrp.Text = ""
            rgApplication.Rebind()
        End If

        If rtsInvoiceReceiptBatch.SelectedIndex = 3 Then
            BindRecordInvoiceReceiptQuery()
        End If

    End Sub

    '' Modified By Vignesh Babu.S.S on 01-03-2017
    Protected Sub cbShowAll_CheckedChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        'sdsInvoiceImagingReceipt.SelectParameters("P_SHOW_ALL").DefaultValue = If(cbShowAll.Checked, "Y", "N")
        cbShowAllChk = TryCast(sender, CheckBox).Checked
        ClearFilterExpression(rgInvoiceReceiptImaging)
        If cbShowAllChk = True Then
            rgInvoiceReceiptImaging.AllowFilteringByColumn = True
            BindRecordInvoiceReceiptImagingDummy()
            'rgInvoiceReceiptImaging.DataSourceID = "sdsDummyImagingReceipt"
            'rgInvoiceReceiptImaging.Rebind()
            If rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.FilteringItem).Length > 0 Then
                TryCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbDocumentType"), RadComboBox).SelectedValue = "All"
                hfDocTypeInvoiceReceiptImaging.Value = "All"
            End If

        Else
            'rgInvoiceReceiptImaging.DataSourceID = "sdsInvoiceImagingReceipt"
            'rgInvoiceReceiptImaging.Rebind()
            If rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.FilteringItem).Length > 0 Then
                TryCast(rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbDocumentType"), RadComboBox).SelectedValue = "All"
                hfDocTypeInvoiceReceiptImaging.Value = "All"
            End If
            BindRecordInvoiceReceiptImaging()
        End If

    End Sub

    Protected Sub rgApplication_BatchEditCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridBatchEditingEventArgs) Handles rgApplication.BatchEditCommand
        Dim l_appliedAmtXML As String = ""
        Dim txtApplAmt As TextBox

        For Each dataItem As GridDataItem In rgApplication.MasterTableView.Items
            txtApplAmt = TryCast(dataItem.FindControl("txtApplAmt"), TextBox)


            If dataItem.GetDataKeyValue("APPLIED_AMOUNT").ToString <> txtApplAmt.Text Then
                If txtApplAmt.BackColor <> Drawing.Color.White Then
                    If txtApplAmt.Text = "" Then
                        txtApplAmt.Text = "0.00"
                    End If

                    l_appliedAmtXML = String.Format("{0}<invoice_application><pm_inv_id>{1}</pm_inv_id><applied_amount>{2}</applied_amount></invoice_application>", l_appliedAmtXML, dataItem.GetDataKeyValue("inv_num").ToString, txtApplAmt.Text)

                End If
            End If


        Next

        'For Each item As GridBatchEditingCommand In e.Commands
        '    l_appliedAmtXML = String.Format("{0}<invoice_application><pm_inv_id>{1}</pm_inv_id><applied_amount>{2}</applied_amount></invoice_application>", l_appliedAmtXML, item.NewValues("inv_num"), item.NewValues("APPLIED_AMOUNT"))
        'Next
        l_appliedAmtXML = String.Format("<invoice_applications>{0}</invoice_applications>", l_appliedAmtXML)

        Try

            Dim Query As String = " DECLARE " &
                                            " l_pm_inv_rec_appl_id	NUMBER  ; " &
                           " BEGIN " &
                                          "  FOR inv_appl_rec IN ( " &
                                                       "  SELECT   " &
                                                              "  EXTRACTVALUE(VALUE(X), '/invoice_application/pm_inv_id')		pm_inv_id  " &
                                                              " , EXTRACTVALUE(VALUE(X), '/invoice_application/applied_amount')	applied_amount  " &
                                                         "  FROM   " &
                                                              "  TABLE(XMLSEQUENCE(XMLTYPE(:P_INV_XML).EXTRACT('/invoice_applications/invoice_application'))) X " &
                                                              " )   " &
                                                       " LOOP     " &
  "  /*  Checks whether this invoice is already applied  */  " &
                    " BEGIN " &
                              " SELECT " &
                                                 " pm_inv_rec_appl_id     " &
                              " INTO   " &
                                                 " l_pm_inv_rec_appl_id   " &
                               " FROM  " &
                                                 " pm_inv_rec_applications    picr    " &
                               " WHERE   " &
                                                 " picr.pm_inv_rec_id  = :P_PM_INV_REC_ID   " &
                                                 " AND picr.pm_inv_id = inv_appl_rec.pm_inv_id ;     " &
                    " EXCEPTION " &
                            " WHEN OTHERS THEN " &
                                " l_pm_inv_rec_appl_id := NULL ; " &
                    " END ; " &
 "  /*  If record does not exist */  " &
                          " IF l_pm_inv_rec_appl_id	IS NULL THEN      " &
                                              " INSERT INTO pm_inv_rec_applications (    " &
                                              " applied_amount    " &
                                              " , pm_inv_rec_id     " &
                                              " , pm_inv_id                " &
                                              " )  " &
                              " VALUES (    " &
                                              " inv_appl_rec.applied_amount     " &
                                              " , :P_PM_INV_REC_ID    " &
                                              " , inv_appl_rec.pm_inv_id         " &
                                              " ) ;  " &
 "  /*  If record exists  */   " &
                            " ELSE      " &
                            " UPDATE    " &
                                               " pm_inv_rec_applications  " &
                            " SET       " &
                                               " applied_amount = inv_appl_rec.applied_amount  " &
                            " WHERE     " &
                                               " pm_inv_rec_appl_id = l_pm_inv_rec_appl_id ;   " &
        " END IF ;		" &
        " END LOOP ;              " &
        " :P_MESSAGE := 'SUCCESS' ;    " &
      " END ; "

            con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PM_INV_REC_ID", OracleType.Number).Value = hfSelBatchId.Value
            cmd.Parameters.Add("P_INV_XML", OracleType.Clob).Value = l_appliedAmtXML

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()
            rgApplication.Rebind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in saving records")
        Finally
            con.Close()
            cmd.Dispose()
        End Try


    End Sub

    Protected Sub rgApplication_InsertCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgApplication.InsertCommand

    End Sub

    Protected Sub rgApplication_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgApplication.ItemCommand
        If e.CommandName = "RebindGrid" Then
            rgApplication.Rebind()

            'btnInvReceipt_Click(btnInvReceipt, Nothing)
        End If
    End Sub

    Protected Sub btnInvReceipt_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnInvReceipt.Click
        rgApplication.Visible = False
        rgApplication.Rebind()

    End Sub

    Protected Sub btnInvQueryReceipt_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnInvQueryReceipt.Click
        rgAppliedQuery.Rebind()
    End Sub

    Protected Sub rgAppliedQuery_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAppliedQuery.ItemCommand
        If e.CommandName = "RebindGrid" Then
            btnInvQueryReceipt_Click(btnInvQueryReceipt, Nothing)
        End If


        Dim cmdItem As GridCommandItem = DirectCast(rgAppliedQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgAppliedQuery.AllowFilteringByColumn = True
            ClearFilterExpression(rgAppliedQuery)
            rgAppliedQuery.Rebind()
            TryCast(rgAppliedQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgAppliedQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgAppliedQuery.AllowFilteringByColumn = False
            rgAppliedQuery.Rebind()
            TryCast(rgAppliedQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgAppliedQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAppliedQuery)
        End If



    End Sub

    Protected Sub rgAppliedQuery_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAppliedQuery.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgAppliedQuery.AllowFilteringByColumn Then
                TryCast(rgAppliedQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgAppliedQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgAppliedQuery.AllowFilteringByColumn Then
                TryCast(rgAppliedQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgAppliedQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgAppliedQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgApplication_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgApplication.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim txtApplAmt As TextBox = TryCast(e.Item.FindControl("txtApplAmt"), TextBox)
            '  txtApplAmt.Text = If(e.Item.DataItem("APPLIED_AMOUNT").ToString <> "", String.Format("{0:###0.00;}", Double.Parse(e.Item.DataItem("APPLIED_AMOUNT").ToString)), "")
            txtApplAmt.Attributes.Add("OldValue", If(e.Item.DataItem("APPLIED_AMOUNT").ToString <> "", String.Format("{0:###0.00;}", Double.Parse(e.Item.DataItem("APPLIED_AMOUNT").ToString)), ""))
            txtApplAmt.Attributes.Add("onmousedown", String.Format("javascript:return txtApplAmt_onmousedown(this, '{0}')", e.Item.ItemIndex))
            txtApplAmt.Attributes.Add("onkeydown", String.Format("javascript:return txtApplAmt_OnKeyDown(this, event, {0});", e.Item.ItemIndex))
            txtApplAmt.Attributes.Add("onfocus", String.Format("javascript:return txtApplAmt_onfocus(this, '{0}')", e.Item.ItemIndex))
            txtApplAmt.Attributes.Add("onchange", String.Format("javascript:return txtApplAmt_onchange(this, event, {0});", e.Item.ItemIndex))
            If e.Item.DataItem("EXP_BCH_ID").ToString <> "" Then
                txtApplAmt.ReadOnly = True
            Else
                txtApplAmt.ReadOnly = False
            End If

        End If
    End Sub

    '' Modified By Vignesh Babu.S.S on 01-03-2017
    Protected Sub rgInvoiceReceiptQuery_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInvoiceReceiptQuery.ItemCommand
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            Dim cmdItem As GridCommandItem = DirectCast(rgInvoiceReceiptQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.CommandName = "ShowFilter" Then
                rgInvoiceReceiptQuery.AllowFilteringByColumn = True
                ClearFilterExpression(rgInvoiceReceiptQuery)
                ''rgInvoiceReceiptQuery.Rebind()
                hfDocTypeInvoiceReceiptQuery.Value = ""
                BindRecordInvoiceReceiptQuery()
                TryCast(rgInvoiceReceiptQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
                TryCast(rgInvoiceReceiptQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

            ElseIf e.CommandName = "RemoveFilter" Then
                rgInvoiceReceiptQuery.AllowFilteringByColumn = False
                ''rgInvoiceReceiptQuery.Rebind()
                hfDocTypeInvoiceReceiptQuery.Value = ""
                BindRecordInvoiceReceiptQuery()
                TryCast(rgInvoiceReceiptQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
                TryCast(rgInvoiceReceiptQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"

            ElseIf e.CommandName = "ClearFilter" Then
                hfDocTypeInvoiceReceiptQuery.Value = ""
                ClearFilterExpression(rgInvoiceReceiptQuery)
                BindRecordInvoiceReceiptQuery()

            ElseIf e.CommandName = "RowClick" Then
                rgAppliedQuery.Rebind()
                ''BindRecordInvoiceReceiptQuery()

            ElseIf e.CommandName <> "RowClick" Then
                If TypeOf e.Item Is GridFilteringItem Then
                    hfDocTypeInvoiceReceiptQuery.Value = ""
                    hfDocTypeInvoiceReceiptQuery.Value = TryCast(rgInvoiceReceiptQuery.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbDocumentType"), RadComboBox).SelectedValue
                End If
                BindRecordInvoiceReceiptQuery()
            End If
        End If

    End Sub

    '' Added By Vignesh Babu.S.S on 01-03-2017
    Protected Sub rgInvoiceReceiptQuery_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgInvoiceReceiptQuery.ItemDataBound
        If TypeOf e.Item Is GridFilteringItem Then
            If hfDocTypeInvoiceReceiptQuery.Value <> "" Then
                TryCast(rgInvoiceReceiptQuery.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbDocumentType"), RadComboBox).SelectedValue = hfDocTypeInvoiceReceiptQuery.Value
            End If
        End If
    End Sub

    Protected Sub rgInvoiceReceiptQuery_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInvoiceReceiptQuery.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgInvoiceReceiptQuery.AllowFilteringByColumn Then
                TryCast(rgInvoiceReceiptQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgInvoiceReceiptQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgInvoiceReceiptQuery.AllowFilteringByColumn Then
                TryCast(rgInvoiceReceiptQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgInvoiceReceiptQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgInvoiceReceiptQuery.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        If rgInvoiceReceiptQuery.MasterTableView.Items.Count <> 0 And rgInvoiceReceiptQuery.SelectedItems.Count = 0 And Not rgInvoiceReceiptQuery.MasterTableView.IsItemInserted Then
            rgInvoiceReceiptQuery.SelectedIndexes.Add(0)
            rgInvoiceReceiptQuery.Items(0).Selected = True
            rgInvoiceReceiptQuery.Items(0).FireCommandEvent("RowClick", "")
            rgAppliedQuery.Rebind()
        End If

    End Sub

    Protected Sub rgApplication_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgApplication.PreRender
        If rgApplication.MasterTableView.Items.Count <> 0 And rgApplication.SelectedItems.Count = 0 And Not rgApplication.MasterTableView.IsItemInserted Then
            rgApplication.SelectedIndexes.Add(0)
            rgApplication.Items(0).Selected = True
            rgApplication.Items(0).FireCommandEvent("RowClick", "")
            rgApplication.Rebind()
        End If


    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAppliedReceipt(ByVal invRecID As String) As String
        Dim ConRec As OracleConnection
        Dim CmdRec As New OracleCommand
        Dim l_Count As String = ""
        Dim l_ConnStr As New ConnString

        ConRec = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try

            Dim RecQuery As String = String.Format(" SELECT  " &
                                                    "  count(*) " &
                                                  " FROM  " &
                                                    "  pm_inv_rec_applications " &
                                                  "  WHERE  " &
                                                    "  pm_inv_rec_id = " & invRecID)
            ConRec.Open()
            CmdRec = New OracleCommand(RecQuery, ConRec)
            l_Count = CmdRec.ExecuteScalar.ToString

        Catch ex As Exception
            l_Count = "Error"
        Finally
            CmdRec.Dispose()
            ConRec.Close()
        End Try
        Return l_Count

    End Function

    Protected Sub rgQueryInvApplied_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgQueryInvApplied.ItemCommand
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            Dim cmdItem As GridCommandItem = DirectCast(rgQueryInvApplied.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.CommandName = "ShowFilter" Then
                rgQueryInvApplied.AllowFilteringByColumn = True
                ClearFilterExpression(rgQueryInvApplied)
                rgQueryInvApplied.Rebind()
                TryCast(rgQueryInvApplied.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
                TryCast(rgQueryInvApplied.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

            ElseIf e.CommandName = "RemoveFilter" Then
                rgQueryInvApplied.AllowFilteringByColumn = False
                rgQueryInvApplied.Rebind()
                TryCast(rgQueryInvApplied.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
                TryCast(rgQueryInvApplied.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"

            ElseIf e.CommandName = "ClearFilter" Then
                ClearFilterExpression(rgQueryInvApplied)

            ElseIf e.CommandName = "RowClick" Then
                rgAppliedInvReceipt.Rebind()
            End If
        End If

    End Sub

    Protected Sub rgQueryInvApplied_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgQueryInvApplied.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgQueryInvApplied.AllowFilteringByColumn Then
                TryCast(rgQueryInvApplied.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgQueryInvApplied.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgQueryInvApplied.AllowFilteringByColumn Then
                TryCast(rgQueryInvApplied.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgQueryInvApplied.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgQueryInvApplied.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
        If rgQueryInvApplied.MasterTableView.Items.Count <> 0 And rgQueryInvApplied.SelectedItems.Count = 0 And Not rgQueryInvApplied.MasterTableView.IsItemInserted Then
            rgQueryInvApplied.SelectedIndexes.Add(0)
            rgQueryInvApplied.Items(0).Selected = True
            rgQueryInvApplied.Items(0).FireCommandEvent("RowClick", "")
            rgAppliedInvReceipt.Rebind()
        End If

    End Sub

    Protected Sub rgAppliedInvReceipt_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAppliedInvReceipt.ItemCommand

        Dim cmdItem As GridCommandItem = DirectCast(rgQueryInvApplied.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgAppliedInvReceipt.AllowFilteringByColumn = True
            ClearFilterExpression(rgAppliedInvReceipt)
            rgAppliedInvReceipt.Rebind()
            TryCast(rgAppliedInvReceipt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgAppliedInvReceipt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgAppliedInvReceipt.AllowFilteringByColumn = False
            rgAppliedInvReceipt.Rebind()
            TryCast(rgAppliedInvReceipt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgAppliedInvReceipt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAppliedInvReceipt)
        End If

    End Sub

    Protected Sub rgAppliedInvReceipt_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAppliedInvReceipt.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgAppliedInvReceipt.AllowFilteringByColumn Then
                TryCast(rgAppliedInvReceipt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgAppliedInvReceipt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgAppliedInvReceipt.AllowFilteringByColumn Then
                TryCast(rgAppliedInvReceipt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgAppliedInvReceipt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgAppliedInvReceipt.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub btnApplyVisible_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnApplyVisible.Click
        rgApplication.Visible = True
        rgApplication.Rebind()
    End Sub

    '' Added By Vignesh Babu.S.S on 12-30-2016 To Call Item Command For Get Record Button in Query Invoice Tab For Filter 
    Protected Sub rbGetRecordQueryInvApplied_Click(sender As Object, e As System.EventArgs) Handles rbGetRecordQueryInvApplied.Click, rbGetRecordInvoiceReceiptQuery.Click, rbGetRecordInvoiceReceiptImaging.Click

        '' To call the item command or grid rebind for Query Invoice Tab
        If sender.ID.ToString = "rbGetRecordQueryInvApplied" Then
            '' If the filter is avilable then it will fire item command otherwise just rebind the grid
            If rgQueryInvApplied.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
                For Each item As GridFilteringItem In rgQueryInvApplied.MasterTableView.GetItems(GridItemType.FilteringItem)
                    item.FireCommandEvent("Filter", New Pair("", ""))
                Next
            Else
                rgQueryInvApplied.DataSourceID = "sdsQueryInvoiceReceipt"
                rgQueryInvApplied.Rebind()
            End If

            '' To call the item command or grid rebind for Query Receipt Tab
        ElseIf sender.ID.ToString = "rbGetRecordInvoiceReceiptQuery" Then
            '' If the filter is avilable then it will fire item command otherwise just rebind the grid
            If rgInvoiceReceiptQuery.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
                For Each item As GridFilteringItem In rgInvoiceReceiptQuery.MasterTableView.GetItems(GridItemType.FilteringItem)
                    item.FireCommandEvent("Filter", New Pair("", ""))
                Next
            Else
                BindRecordInvoiceReceiptQuery()
            End If

        ElseIf sender.ID.ToString = "rbGetRecordInvoiceReceiptImaging" Then
            '' If the filter is avilable then it will fire item command otherwise just rebind the grid
            If rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
                For Each item As GridFilteringItem In rgInvoiceReceiptImaging.MasterTableView.GetItems(GridItemType.FilteringItem)
                    item.FireCommandEvent("Filter", New Pair("", ""))
                Next
            Else
                BindRecordInvoiceReceiptImaging()
            End If

        End If

    End Sub

    '' Added By Vignesh Babu.S.S on 01-03-2017 -- Begin
    Protected Sub BindRecordInvoiceReceiptQuery()
        Dim whereCond As String = ""

        If hfDocTypeInvoiceReceiptQuery.Value <> "All" And hfDocTypeInvoiceReceiptQuery.Value <> "" Then
            whereCond = " WHERE pir.document_type = '" & hfDocTypeInvoiceReceiptQuery.Value & "' "
        End If
        Try
            Dim Query As String = String.Format(" SELECT " &
                                                        " pir.document_number " &
                                                        " , pir.pm_inv_rec_bch_id   " &
                                                        " , pir.document_type " &
                                                        " , g.grp_num " &
                                                        " , g.name " &
                                                        " , pir.amount  " &
                                                        " , pir.pm_inv_rec_id   ReceiptID " &
                                                        " , pirb.batch_date " &
                                                        " , pir.pm_inv_rec_id " &
                                                        " , (pir.amount - NVL(SUM(pira.APPLIED_AMOUNT), 0))   open_amount " &
                                                        " , NVL(SUM(pira.APPLIED_AMOUNT), 0)	applied_amount " &
                                                " FROM " &
                                                        " pm_invoice_receipts   pir " &
                                                        " JOIN  pm_inv_rec_batches           pirb    ON  ( pirb.pm_inv_rec_bch_id = pir.pm_inv_rec_bch_id ) " &
                                                        " JOIN  groups                       g       ON  ( g.grp_id = pir.grp_id ) " &
                                                        " LEFT  JOIN pm_inv_rec_applications pira    ON  ( pira.pm_inv_rec_id = pir.pm_inv_rec_id ) " &
                                                whereCond &
                                                " GROUP BY " &
                                                        " pir.document_number " &
                                                        " , pir.pm_inv_rec_bch_id  " &
                                                        " , pir.document_type " &
                                                        " , g.grp_num " &
                                                        " , g.name " &
                                                        " , pir.amount " &
                                                        " , pirb.batch_date " &
                                                        " , pir.pm_inv_rec_id " &
                                                " ORDER BY " &
                                                        " pirb.batch_date Desc ")
            sdsQueryInvoice.SelectCommand = Query
            rgInvoiceReceiptQuery.DataSourceID = "sdsQueryInvoice"
            rgInvoiceReceiptQuery.Rebind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub

    Protected Sub BindRecordInvoiceReceiptImaging()
        Dim whereCond As String = ""
        Dim P_SHOW_ALL As String = "N"

        If cbShowAllChk = True Then
            P_SHOW_ALL = "Y"
        End If

        If hfDocTypeInvoiceReceiptImaging.Value <> "All" And hfDocTypeInvoiceReceiptImaging.Value <> "" Then
            whereCond = " AND pir.document_type = '" & hfDocTypeInvoiceReceiptImaging.Value & "' "
        End If

        Try
            Dim Query As String = String.Format(" SELECT " &
                                                        " pirb.batch_date " &
                                                        " , g.grp_num " &
                                                        " , g.name " &
                                                        " , pir.amount " &
                                                        " , pir.document_type " &
                                                        " , pir.document_number " &
                                                        " , pir.memo " &
                                                        " , pirb.description " &
                                                        " , pir.pm_inv_rec_id " &
                                                " FROM " &
                                                        " pm_invoice_receipts     pir " &
                                                        " JOIN  pm_inv_rec_batches      pirb    ON  ( pirb.pm_inv_rec_bch_id = pir.pm_inv_rec_bch_id ) " &
                                                        " JOIN  groups                  g       ON  ( g.grp_id = pir.grp_id ) " &
                                                " WHERE ( ( '" & P_SHOW_ALL & "' = 'Y' ) OR " &
                                                        " ( '" & P_SHOW_ALL & "' = 'N' AND NOT EXISTS (SELECT 1 FROM attachments att WHERE att.pm_inv_rec_id = pir.pm_inv_rec_id) ) ) " &
                                                        whereCond)

            sdsInvoiceImagingReceipt.SelectCommand = Query
            rgInvoiceReceiptImaging.DataSourceID = "sdsInvoiceImagingReceipt"
            rgInvoiceReceiptImaging.Rebind()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try

    End Sub

    Protected Sub BindRecordInvoiceReceiptImagingDummy()

        Try
            Dim Query As String = String.Format(" SELECT " &
                                                        " pirb.batch_date  " &
                                                        " , g.grp_num " &
                                                        " , g.name " &
                                                        " , pir.amount " &
                                                        " , pir.document_type " &
                                                        " , pir.document_number " &
                                                        " , pir.memo " &
                                                        " , pirb.description " &
                                                        " , pir.pm_inv_rec_id " &
                                                " FROM " &
                                                        " pm_invoice_receipts  pir  " &
                                                        " JOIN  pm_inv_rec_batches   pirb    ON  ( pirb.pm_inv_rec_bch_id = pir.pm_inv_rec_bch_id ) " &
                                                        " JOIN  groups               g       ON  ( g.grp_id = pir.grp_id) " &
                                                " WHERE " &
                                                        " pir.pm_inv_rec_id=0 ")

            sdsDummyImagingReceipt.SelectCommand = Query
            rgInvoiceReceiptImaging.DataSourceID = "sdsDummyImagingReceipt"
            rgInvoiceReceiptImaging.Rebind()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try

    End Sub
    '' Added By Vignesh Babu.S.S on 01-03-2017 -- End

    ''Added By Madhumitha M on 18-Oct 2019---- Start
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPMInvReceiptReport(ByVal Paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "PMInvoiceRecList", Paramlist, "pdf")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class

