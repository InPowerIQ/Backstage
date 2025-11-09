<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ConfirmPayDraft.aspx.vb"
    Inherits="ASO_ConfirmPayDraft" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmConfirmPayDraft" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmConfirmPayDraft" runat="server" EnablePageMethods="true"
            AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpConfirmPayDraft" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbConfirmPayDraft" runat="server">
            <script type="text/javascript" language="javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                    var rgConfirmPayDraft = $find("<%= rgConfirmPayDraft.ClientID %>");
                    rgConfirmPayDraft.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgConfirmPayDraft.get_element(), "lnkHdrClearFilter").style.display = "none";
                    BindAsoServiceHdrsGrid();

                    if ($telerik.findElement($find("<%= rgDetails.ClientID%>").get_element(), "lnkTxnShowHideFilter").innerHTML == "Hide Filter") {
                        $telerik.findElement($find("<%= rgDetails.ClientID%>").get_element(), "lnkTxnShowHideFilter").click();
                    }
                }

                // Redirect to WelcomeScreen.aspx
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charCode || evt.keyCode;
                            if (keyCode === 8) {
                                if (evt.preventDefault) {
                                    evt.preventDefault();
                                } else {
                                    evt.returnValue = false;
                                }
                            }
                        }
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rgRadGrid_OnGridCreated(sender, args) {
                    var browserWinHeight;

                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }
                    browserWinHeight = (browserWinHeight - 370);

                    var scrollArea = sender.GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.56;

                    if (provdecidedHt < 50)
                        provdecidedHt = 50;

                    if (scrollArea != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            sender.GridHeaderDiv.style.marginRight = "17px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                // ----- rgConfirmPayDraft - Aso Service Hdrs Part Begin -----
                function BindEmptyAsoHdrsGrid() {
                    var rgConfirmPayDraft = $find("<%= rgConfirmPayDraft.ClientID %>").get_masterTableView();
                    rgConfirmPayDraft.clearSelectedItems();
                    rgConfirmPayDraft.set_virtualItemCount(0);
                    rgConfirmPayDraft.set_dataSource(new Array());
                    rgConfirmPayDraft.dataBind();
                    $find("<%= rtbRemarks.ClientID %>").set_value("");
                    $find("<%= rntbAmount.ClientID %>").set_value("");
                    rgRadGrid_OnGridCreated($find("<%= rgConfirmPayDraft.ClientID %>"), '');
                }

                function BindAsoServiceHdrsGrid() {
                    $find("<%= ralpConfirmPayDraft.ClientID %>").show("<%= tblConfirmPayDraft.ClientID %>");
                    var rgConfirmPayDraft = $find("<%= rgConfirmPayDraft.ClientID %>");
                    rgConfirmPayDraft.get_masterTableView().clearSelectedItems();
                    var filterExpressions = rgConfirmPayDraft.get_masterTableView().get_filterExpressions();

                    PageMethods.GetAsoServiceHdrs(filterExpressions.toString(), rgConfirmPayDraft.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindAsoHdrsSuccess, GetBindAsoHdrsFailure);
                }

                function GetBindAsoHdrsSuccess(result) {
                    var rgConfirmPayDraft = $find("<%= rgConfirmPayDraft.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgConfirmPayDraft.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgConfirmPayDraft.get_masterTableView().set_dataSource(result);
                            rgConfirmPayDraft.get_masterTableView().dataBind();
                            rgRadGrid_OnGridCreated(rgConfirmPayDraft, '');
                            rgConfirmPayDraft.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                        else {
                            $find("<%= rtbRemarks.ClientID %>").set_value("");
                            $find("<%= rntbAmount.ClientID %>").set_value("");
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyAsoHdrsGrid();
                        BindEmptyAsoTxnsGrid();
                    }
                    $find("<%= ralpConfirmPayDraft.ClientID %>").hide("<%= tblConfirmPayDraft.ClientID %>");
                }

                function GetBindAsoHdrsFailure(result) {
                    $find("<%= ralpConfirmPayDraft.ClientID %>").hide("<%= tblConfirmPayDraft.ClientID %>");
                    alert(result.get_message());
                }

                function lnkHdrClearFilter_OnClientClick(sender) {
                    ClearAsoServiceHdrFilter();
                    return false;
                }

                function rgConfirmPayDraft_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        BindAsoServiceHdrsGrid();
                    }
                }

                function rgConfirmPayDraft_OnRowSelected(sender, args) {
                    var remarks = $find("<%= rgConfirmPayDraft.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("remarks");
                    $find("<%= rtbRemarks.ClientID %>").set_value(remarks);
                    $find("<%=rntbAmount.ClientID%>").set_value("");
                    BindAsoServiceTxnsGrid();
                }

                function lnkHdrShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgConfirmPayDraft.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgConfirmPayDraft.ClientID %>").get_element(), "lnkHdrClearFilter").style.display = "";
                        rgRadGrid_OnGridCreated($find("<%= rgConfirmPayDraft.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgConfirmPayDraft.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgConfirmPayDraft.ClientID %>").get_element(), "lnkHdrClearFilter").style.display = "none";
                        ClearAsoServiceHdrFilter();
                    }
                    return false;
                }

                function ClearAsoServiceHdrFilter() {
                    var rgConfirmPayDraft = $find("<%= rgConfirmPayDraft.ClientID %>");
                    var filterHdrRow = $telerik.$(rgConfirmPayDraft.get_element()).find(".rgFilterRow");
                    rgConfirmPayDraft.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterHdrRow[0], "grp_name").value = "";
                    $telerik.findElement(filterHdrRow[0], "grp_num").value = "";
                    $telerik.findElement(filterHdrRow[0], "payroll_date").value = "";
                    $telerik.findElement(filterHdrRow[0], "edas_draft_date").value = "";
                    $telerik.findElement(filterHdrRow[0], "pay_prov_draft_date").value = "";
                    $telerik.findElement(filterHdrRow[0], "description").value = "";
                    $telerik.findElement(filterHdrRow[0], "status").value = "";

                    BindAsoServiceHdrsGrid();
                }

                function imgHdrRefresh_OnClientClick(sender) {
                    BindAsoServiceHdrsGrid();
                    return false;
                }

                // ----- rgConfirmPayDraft - Aso Service Hdrs Part End -----

                // ----- Confirm Pay Part Begin -----

                function rbConfirm_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valPAY") || ($find("<%= rgConfirmPayDraft.ClientID %>").get_masterTableView().get_dataItems().length == 0)) {
                        return false;
                    }
                    else {
                        var Amount = $find("<%=rntbAmount.clientID%>").get_value();
                        if (Amount.toString() == "" || (parseFloat(($find("<%= rgDetails.ClientID%>").get_masterTableView().get_dataItems()[0].getDataKeyValue("TotalAmount")).replace(/,/g, "")) != Amount)) {
                            alert("Please enter correct draft amount");
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%= ralpConfirmPayDraft.ClientID %>").show("<%= tblConfirmPayDraft.ClientID %>");
                            var grp_aso_hdr_id = $find("<%= rgConfirmPayDraft.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_aso_hdr_id");
                            PageMethods.ConfirmPayDraft(grp_aso_hdr_id, GetConfirmPayDraftSuccess, GetConfirmPayDraftFailure);
                            args.set_cancel(true);
                        }
                    }
                }

                function GetConfirmPayDraftSuccess(result) {
                    if (result == "SUCCESS") {
                        BindAsoServiceHdrsGrid();
                        $find("<%=rntbAmount.ClientID%>").set_value("");
                    }
                    else {
                        alert(result);
                    }
                    $find("<%= ralpConfirmPayDraft.ClientID %>").hide("<%= tblConfirmPayDraft.ClientID %>");
                }

                function GetConfirmPayDraftFailure(result) {
                    $find("<%= ralpConfirmPayDraft.ClientID %>").hide("<%= tblConfirmPayDraft.ClientID %>");
                    alert(result.get_message());
                }

                function ibUpdate_OnClientClick(sender) {
                    if (!Page_ClientValidate("valPAY")) {
                        return false;
                    }
                    else if ($find("<%= rgConfirmPayDraft.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        $find("<%= ralpConfirmPayDraft.ClientID %>").show("<%= tblConfirmPayDraft.ClientID %>");
                        var grp_aso_hdr_id = $find("<%= rgConfirmPayDraft.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_aso_hdr_id");
                        var rtbRemarks = $find("<%= rtbRemarks.ClientID %>").get_value();
                        PageMethods.UpdateRemarks(grp_aso_hdr_id, rtbRemarks, GetUpdateRemarksSuccess, GetUpdateRemarksFailure);
                    }
                    return false;
                }

                function GetUpdateRemarksSuccess(result) {
                    if (result == "SUCCESS") {
                        BindAsoServiceHdrsGrid();
                    }
                    else {
                        alert(result);
                    }
                    $find("<%= ralpConfirmPayDraft.ClientID %>").hide("<%= tblConfirmPayDraft.ClientID %>");
                }

                function GetUpdateRemarksFailure(result) {
                    $find("<%= ralpConfirmPayDraft.ClientID %>").hide("<%= tblConfirmPayDraft.ClientID %>");
                    alert(result.get_message());
                }

                function ibCancel_OnClientClick(sender) {
                    if ($find("<%= rgConfirmPayDraft.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        var remarks = $find("<%= rgConfirmPayDraft.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("remarks");
                        $find("<%= rtbRemarks.ClientID %>").set_value(remarks);
                    }
                    return false;
                }

                // ----- Confirm Aso Part End -----

                // ----- rgDetails - Aso Service Txns Part Begin -----

                function BindEmptyAsoTxnsGrid() {
                    var rgDetails = $find("<%= rgDetails.ClientID %>").get_masterTableView();
                    rgDetails.clearSelectedItems();
                    rgDetails.set_virtualItemCount(0);
                    rgDetails.set_dataSource(new Array());
                    rgDetails.dataBind();
                    rgRadGrid_OnGridCreated($find("<%= rgDetails.ClientID %>"), '');
                    $telerik.findElement(document, "lblFooterServiceAmt").innerHTML = "";
                }

                function BindAsoServiceTxnsGrid() {
                    if ($find("<%= rgConfirmPayDraft.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                        $find("<%= ralpConfirmPayDraft.ClientID %>").show("<%= tblConfirmPayDraft.ClientID %>");
                        var rgDetails = $find("<%= rgDetails.ClientID %>");
                        rgDetails.get_masterTableView().clearSelectedItems();
                        var grp_aso_hdr_id = $find("<%= rgConfirmPayDraft.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_aso_hdr_id");
                        var filterExpressions = rgDetails.get_masterTableView().get_filterExpressions();

                        PageMethods.GetAsoServiceTxns(rgDetails.get_masterTableView().get_currentPageIndex(), rgDetails.get_masterTableView().get_pageSize(), grp_aso_hdr_id, filterExpressions.toString(), rgDetails.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindAsoTxnsSuccess, GetBindAsoTxnsFailure);
                    }
                }

                function GetBindAsoTxnsSuccess(result) {
                    var rgDetails = $find("<%= rgDetails.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgDetails.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgDetails.get_masterTableView().set_dataSource(result);
                            rgDetails.get_masterTableView().dataBind();
                            rgRadGrid_OnGridCreated(rgDetails, '');
                            rgDetails.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                        else {
                            $telerik.findElement(document, "lblFooterServiceAmt").innerHTML = "";
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        $telerik.findElement(document, "lblFooterServiceAmt").innerHTML = "";
                        BindEmptyAsoTxnsGrid();
                    }
                    $find("<%= ralpConfirmPayDraft.ClientID %>").hide("<%= tblConfirmPayDraft.ClientID %>");
                }

                function GetBindAsoTxnsFailure(result) {
                    $find("<%= ralpConfirmPayDraft.ClientID %>").hide("<%= tblConfirmPayDraft.ClientID %>");
                    alert(result.get_message());
                }

                function rgDetails_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        BindAsoServiceTxnsGrid();
                    }
                }

                function rgDetails_OnRowDataBound(sender, args) {
                    var cbASODraftFlag = args.get_item().findElement("cbASODraftFlag");
                    var cbPayDraftFlag = args.get_item().findElement("cbPayDraftFlag");
                    var cbPaidOutFlag = args.get_item().findElement("cbPaidOutFlag");
                    var lblFooterServiceAmt = $telerik.findElement(document, "lblFooterServiceAmt");

                    lblFooterServiceAmt.innerHTML = args.get_dataItem()["TotalAmount"];

                    if (cbASODraftFlag != null) {
                        if (args.get_dataItem()["draft_by_edas"] == "N")
                            cbASODraftFlag.checked = false;
                        else
                            cbASODraftFlag.checked = true;
                    }

                    if (cbPayDraftFlag != null) {
                        if (args.get_dataItem()["draft_by_payroll_provider"] == "N")
                            cbPayDraftFlag.checked = false;
                        else
                            cbPayDraftFlag.checked = true;
                    }

                    if (cbPaidOutFlag != null) {
                        if (args.get_dataItem()["paid_out"] == "N")
                            cbPaidOutFlag.checked = false;
                        else
                            cbPaidOutFlag.checked = true;
                    }
                }

                function lnkTxnClearFilter_OnClientClick(sender) {
                    ClearAsoServiceTxnsFilter();
                    return false;
                }

                function lnkTxnShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgDetails.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgDetails.ClientID %>").get_element(), "lnkTxnClearFilter").style.display = "";
                        rgRadGrid_OnGridCreated($find("<%= rgDetails.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgDetails.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgDetails.ClientID %>").get_element(), "lnkTxnClearFilter").style.display = "none";
                        ClearAsoServiceTxnsFilter();
                    }
                    return false;
                }

                function ClearAsoServiceTxnsFilter() {
                    var rgDetails = $find("<%= rgDetails.ClientID %>");
                    var filterTxnRow = $telerik.$(rgDetails.get_element()).find(".rgFilterRow");
                    rgDetails.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterTxnRow[0], "service_amount").value = "";
                    $telerik.findElement(filterTxnRow[0], "remarks").value = "";
                    $telerik.findElement(filterTxnRow[0], "aso_code").value = "";
                    $telerik.findElement(filterTxnRow[0], "aso_status_code").value = "";
                    $telerik.findControl(document, "rcbASODraft").set_text("All");
                    $telerik.findControl(document, "rcbPayDraft").set_text("All");
                    $telerik.findControl(document, "rcbPaidOut").set_text("All");

                    BindAsoServiceTxnsGrid();
                }

                function imgTxnsRefresh_OnClientClick(sender) {
                    BindAsoServiceTxnsGrid();
                    return false;
                }

                // ----- rgDetails - Aso Service Txns Part End -----

            </script>
        </telerik:RadScriptBlock>
        <table id="tblConfirmPayDraft" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgConfirmPayDraft" runat="server" AllowFilteringByColumn="true"
                        AllowSorting="True" Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="1"></Scrolling>
                            <ClientEvents OnGridCreated="rgRadGrid_OnGridCreated" OnCommand="rgConfirmPayDraft_OnCommand"
                                OnRowSelected="rgConfirmPayDraft_OnRowSelected" />
                        </ClientSettings>
                        <MasterTableView DataKeyNames="grp_aso_hdr_id" ClientDataKeyNames="grp_aso_hdr_id,remarks"
                            AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="white-space: nowrap">
                                            <asp:Label ID="lblPAY" runat="server" Text="Confirm Pay Draft" SkinID="NoBold" />
                                        </td>
                                        <td align="right" width="70px" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkHdrClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lnkHdrClearFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="63px" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkHdrShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                OnClientClick="return lnkHdrShowHideFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgHdrRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgHdrRefresh_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <NoRecordsTemplate>
                                <div style="text-align: center">
                                    No records to display.
                                </div>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="grp_name" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    FilterControlAltText="Filter grp_name column" HeaderText="Group" SortExpression="grp_name"
                                    UniqueName="grp_name" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="230px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="230px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="grp_num" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    FilterControlAltText="Filter grp_num column" HeaderText="Group Num" SortExpression="grp_num"
                                    UniqueName="grp_num" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="120px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="payroll_date" FilterControlAltText="Filter payroll_date column"
                                    AndCurrentFilterFunction="EqualTo" AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo"
                                    HeaderText="Payroll Date" SortExpression="payroll_date" UniqueName="payroll_date"
                                    FilterControlWidth="70%" DataFormatString="{0:MM-dd-yyyy}">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="edas_draft_date" FilterControlAltText="Filter edas_draft_date column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                    HeaderText="ASO Draft Date" SortExpression="edas_draft_date" UniqueName="edas_draft_date"
                                    DataFormatString="{0:MM-dd-yyyy}">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="pay_prov_draft_date" FilterControlAltText="Filter pay_prov_draft_date column"
                                    AndCurrentFilterFunction="EqualTo" AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo"
                                    FilterControlWidth="70%" HeaderText="Pay Draft Date" SortExpression="pay_prov_draft_date"
                                    UniqueName="pay_prov_draft_date" DataFormatString="{0:MM-dd-yyyy}">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                    HeaderText="Description" SortExpression="description" UniqueName="description">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="220px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="status" FilterControlAltText="Filter status column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                    HeaderText="Status" SortExpression="status" UniqueName="status">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="false" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblRemarks" runat="server" Text="Remarks"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbRemarks" runat="server" MaxLength="255" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);" Width="380px" Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblMandRemarks" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvRemarks" runat="server" ControlToValidate="rtbRemarks"
                                    Display="Dynamic" ErrorMessage="Please enter Remarks" ForeColor="Red" ValidationGroup="valPAY">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <asp:ImageButton ID="ibUpdate" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/Update.gif"
                                    ValidationGroup="valPAY" OnClientClick="return ibUpdate_OnClientClick(this);"
                                    ToolTip="Update" />
                            </td>
                            <td valign="top">
                                <asp:ImageButton ID="ibCancel" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/Cancel.gif"
                                    ToolTip="Cancel" OnClientClick="return ibCancel_OnClientClick(this);" />
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblAmount" runat="server" Text="Amount"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadNumericTextBox ID="rntbAmount" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-DecimalDigits="2"
                                    Width="90px" Style="text-align: right" MaxLength="9">
                                </telerik:RadNumericTextBox>
                                <asp:RangeValidator ID="rvAmount" runat="server" Display="Dynamic" ValidationGroup="valPAY"
                                    Font-Size="Small" ErrorMessage="<br />Field must be of form 999999.99" MaximumValue="999999.99"
                                    MinimumValue="-999999.99" Type="Currency" ForeColor="Red" ControlToValidate="rntbAmount">
                                </asp:RangeValidator>
                            </td>
                            <td width="20px">
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbConfirm" runat="server" Text="Confirm" OnClientClicking="rbConfirm_OnClientClicking"
                                    ValidationGroup="valPAY" AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgDetails" runat="server" AllowSorting="True" AllowPaging="true"
                                    PageSize="100" Width="100%" AllowFilteringByColumn="true" ShowFooter="true" GroupPanelPosition="Top"
                                    ResolvedRenderMode="Classic">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgRadGrid_OnGridCreated" OnCommand="rgDetails_OnCommand"
                                            OnRowDataBound="rgDetails_OnRowDataBound" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" ClientDataKeyNames="grp_aso_txn_id,TotalAmount"
                                        DataKeyNames="grp_aso_txn_id" CommandItemDisplay="Top" ShowGroupFooter="true">
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblDetails" runat="server" Text="Details" SkinID="NoBold" />
                                                    </td>
                                                    <td align="right" width="70px" style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkTxnClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkTxnClearFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="63px" style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkTxnShowHideFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkTxnShowHideFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgTxnsRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgTxnsRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                No records to display.
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="aso_code" FilterControlAltText="Filter aso_code column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Service"
                                                SortExpression="aso_code" UniqueName="aso_code" FilterControlWidth="70%" FooterText="Sum:">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="150px" />
                                                <FooterStyle HorizontalAlign="Right" Font-Bold="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="service_amount" FilterControlAltText="Filter service_amount column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" HeaderText="Service Amount"
                                                SortExpression="service_amount" UniqueName="service_amount" FilterControlWidth="70%">
                                                <ClientItemTemplate>
                                                    #=service_amount#
                                                </ClientItemTemplate>
                                                <FooterTemplate>
                                                    <asp:Label ID="lblFooterServiceAmt" runat="server"></asp:Label>
                                                </FooterTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Right" Wrap="false" VerticalAlign="Top" Width="120px" />
                                                <FooterStyle HorizontalAlign="Right" Font-Bold="true" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="aso_status_code" FilterControlAltText="Filter aso_status_code column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                HeaderText="Status" SortExpression="aso_status_code" UniqueName="aso_status_code">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="remarks" FilterControlAltText="Filter remarks column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                HeaderText="Remarks" SortExpression="remarks" UniqueName="remarks">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="250px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="draft_by_edas" FilterControlAltText="Filter draft_by_edas column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                                HeaderText="ASO Draft?" SortExpression="draft_by_edas" UniqueName="draft_by_edas">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbASODraft" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("draft_by_edas").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbASODraft_OnClientSelectedIndexChanged" Width="70%"
                                                        Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                        ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbAsoDraft" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbASODraft_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("draft_by_edas", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("draft_by_edas", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbASODraftFlag" runat="server" Enabled="false" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="80px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="draft_by_payroll_provider" FilterControlAltText="Filter draft_by_payroll_provider column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                                HeaderText="Pay Draft?" SortExpression="draft_by_payroll_provider" UniqueName="draft_by_payroll_provider">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbPayDraft" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("draft_by_payroll_provider").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbPayDraft_OnClientSelectedIndexChanged" Width="70%"
                                                        Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true"
                                                        ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbPayDraft" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbPayDraft_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("draft_by_payroll_provider", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("draft_by_payroll_provider", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbPayDraftFlag" runat="server" Enabled="false" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="80px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="paid_out" FilterControlAltText="Filter paid_out column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                                HeaderText="Paid Out?" SortExpression="paid_out" UniqueName="paid_out">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbPaidOut" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("paid_out").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbPaidOut_OnClientSelectedIndexChanged" Width="70%"
                                                        Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true"
                                                        ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbPaidOut" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbPaidOut_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("paid_out", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("paid_out", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbPaidOutFlag" runat="server" Enabled="false" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="80px" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
