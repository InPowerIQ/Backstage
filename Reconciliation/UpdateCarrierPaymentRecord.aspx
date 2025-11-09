<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UpdateCarrierPaymentRecord.aspx.vb"
    Inherits="Reconciliation_UpdateCarrierPaymentRecord" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmUpdateCarrier" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmUpdateCarrierPayment" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpUpdateCarrierPayment" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbCarrierPayments" runat="server">
            <script language="javascript" type="text/javascript">
                var CarrPayXML;

                // Redirect to WelcomeScreen.aspx
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function pageLoad() {
                    var rgUpdateCarrier = $find("<%= rgUpdateCarrier.ClientID %>");
                    rgUpdateCarrier.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgUpdateCarrier.get_element(), "lnkCarPayClrFilter").style.display = "none";
                    BindUpdCarrPayRecord();
                }


                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rgUpdateCarrier_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if ($find("<%= rgUpdateCarrier.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgUpdateCarrier.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel Changes.");
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%= rgUpdateCarrier.ClientID %>").get_masterTableView().clearSelectedItems();
                            BindUpdCarrPayRecord();
                        }
                    }
                }

                function rgUpdateCarrier_OnRowDataBound(sender, args) {
                    var cbAudit = args.get_item().findElement("cbAudit");
                    var lblTermDate = args.get_item().findElement("lblTermDate");
                    var lblPaySchDay = args.get_item().findElement("lblPaySchDay");
                    var lblChkDrawnFrom = args.get_item().findElement("lblChkDrawnFrom");

                    if (args.get_item().get_dataItem().audit_flag == "Y")
                        cbAudit.checked = true;
                    else
                        cbAudit.checked = false;

                    if (args.get_item().get_dataItem().term_date != null)
                        lblTermDate.innerHTML = args.get_dataItem()["term_date"];
                    else
                        lblTermDate.innerHTML = "";

                    if (args.get_item().get_dataItem().pay_sch_day != null)
                        lblPaySchDay.innerHTML = args.get_dataItem()["pay_sch_day"];
                    else
                        lblPaySchDay.innerHTML = "";

                    if (args.get_item().get_dataItem().chk_drawn_from != null)
                        lblChkDrawnFrom.innerHTML = args.get_dataItem()["chk_drawn_from"];
                    else
                        lblChkDrawnFrom.innerHTML = "";
                }

                function rgUpdateCarrier_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_columnUniqueName() == "audit_flag" || args.get_columnUniqueName() == "term_date") {
                        var dataItem = args.get_row().control;
                        var car_pay_id = dataItem.getDataKeyValue("car_pay_id");
                        var OldAuditFlag = dataItem.getDataKeyValue("audit_flag");
                        var OldTermDate;
                        if (dataItem.getDataKeyValue("term_date") != "")
                            OldTermDate = new Date(dataItem.getDataKeyValue("term_date")).format("MM-dd-yyyy");
                        else
                            OldTermDate = "";

                        if (args.get_columnUniqueName() == "audit_flag") {
                            if (args.get_editorValue() == true)
                                NewAuditFlag = "Y"
                            else
                                NewAuditFlag = "N";
                            var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                        }
                        else {
                            var NewTermDate = args.get_editorValue();
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "audit_flag")) == true)
                                NewAuditFlag = "Y";
                            else
                                NewAuditFlag = "N";
                        }

                        var rlUpCarrPayRec = $find("<%= rlUpCarrPayRec.ClientID %>");
                        var matchItem = rlUpCarrPayRec.findItemByValue(car_pay_id);
                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(NewAuditFlag + "|" + NewTermDate);
                            item.set_value(car_pay_id);
                            rlUpCarrPayRec.trackChanges();
                            rlUpCarrPayRec.get_items().add(item);
                            rlUpCarrPayRec.commitChanges();
                        }
                        else {
                            if (NewAuditFlag != OldAuditFlag || NewTermDate != OldTermDate) {
                                matchItem.set_text(NewAuditFlag + "|" + NewTermDate);
                            }
                            else {
                                rlUpCarrPayRec.trackChanges();
                                rlUpCarrPayRec.get_items().remove(matchItem);
                                rlUpCarrPayRec.commitChanges();
                            }
                        }
                    }
                }

                function ibSaveChanges_OnClientClick(sender, args) {
                    var rgUpdateCarrier = $find("<%= rgUpdateCarrier.ClientID %>");
                    if (!rgUpdateCarrier.get_batchEditingManager().hasChanges(rgUpdateCarrier.get_masterTableView())) {
                        alert("No Changes to save.");
                        return false;
                    }
                    if (rgUpdateCarrier.get_batchEditingManager().hasChanges(rgUpdateCarrier.get_masterTableView()) == true) {
                        FormUpdCarrPayRecXML();
                        PageMethods.UpdCarrPayRec("<CARR_PAY_REC>" + CarrPayXML + "</CARR_PAY_REC>", UpdCarrPayRecSuccess, UpdCarrPayRecFailure);
                        return false;
                    }
                }

                function UpdCarrPayRecSuccess(result) {
                    if (result.split("|")[0] == "ERROR")
                        alert(result.split("|")[1]);
                    else if (result.split("|")[0] == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgUpdateCarrier.ClientID %>"));
                        BindUpdCarrPayRecord();
                    }
                }

                function UpdCarrPayRecFailure(result) {
                    alert(result.get_message());
                }

                function FormUpdCarrPayRecXML() {
                    CarrPayXML = "";
                    // Update Items
                    var rlUpCarrPayRec = $find("<%= rlUpCarrPayRec.ClientID %>");
                    var listBoxItemCount = rlUpCarrPayRec.get_items().get_count();
                    for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlUpCarrPayRec.getItem(listItemIndex);
                        AppendUpdCarrPayRec(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1]);
                    }
                }

                function AppendUpdCarrPayRec(car_pay_id, audit_flag, term_date, mode) {
                    if (term_date != "")
                        term_date = new Date(term_date).format("dd-MMM-yy");
                    CarrPayXML = CarrPayXML + "<UPD_CARR_PAY_REC><CAR_PAY_ID>" + car_pay_id + "</CAR_PAY_ID>";
                    CarrPayXML = CarrPayXML + "<AUDIT_COMPLETED_FLAG>" + audit_flag + "</AUDIT_COMPLETED_FLAG>";
                    CarrPayXML = CarrPayXML + "<TERMINATION_DATE>" + term_date + "</TERMINATION_DATE></UPD_CARR_PAY_REC>";
                }

                function ClearBatchEditingChanges(sender) {
                    $find("<%= rlUpCarrPayRec.ClientId %>").get_items().clear();
                    CarrPayXML = "";
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                    sender.repaint();
                    return false;
                }

                function ibCancelChanges_OnClientClick() {
                    var rgUpdateCarrier = $find("<%= rgUpdateCarrier.ClientID %>");
                    if (rgUpdateCarrier.get_batchEditingManager().hasChanges(rgUpdateCarrier.get_masterTableView()) == true) {
                        if (!confirm("There are Unsaves Changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    ClearBatchEditingChanges(rgUpdateCarrier);
                    BindUpdCarrPayRecord();
                    return false;
                }

                function BindUpdCarrPayRecord() {
                    $find("<%= ralpUpdateCarrierPayment.ClientID %>").show("<%= tblCarrier.ClientID %>");
                    var rgUpdateCarrier = $find("<%= rgUpdateCarrier.ClientID %>").get_masterTableView();
                    PageMethods.GetPaymentRec(rgUpdateCarrier.get_currentPageIndex(), rgUpdateCarrier.get_pageSize()
                                              , rgUpdateCarrier.get_filterExpressions().toString()
                                              , rgUpdateCarrier.get_sortExpressions().toString(), rgUpdateCarrier.get_filterExpressions().toList()
                                              , GetPaymentRecordSuccess, GetPaymentRecordFailure);
                    return false;
                }

                function GetPaymentRecordSuccess(result) {
                    var rgUpdateCarrier = $find("<%= rgUpdateCarrier.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgUpdateCarrier.set_virtualItemCount(result[0].RowCount);
                            rgUpdateCarrier.set_dataSource(result);
                            rgUpdateCarrier.clearSelectedItems();
                            rgUpdateCarrier.dataBind();
                            rgUpdateCarrier_OnGridCreated($find("<%= rgUpdateCarrier.ClientID %>"), '');
                            if (rgUpdateCarrier.get_selectedItems().length == 0)
                                rgUpdateCarrier.selectItem(rgUpdateCarrier.get_dataItems()[0].get_element());
                        }
                        else
                            alert(result[0].ErrMsg);
                    }
                    else {
                        BindEmptyUpdCarrPayRecord();
                        $find("<%= ralpUpdateCarrierPayment.ClientID %>").hide("<%= tblCarrier.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpUpdateCarrierPayment.ClientID %>").hide("<%= tblCarrier.ClientID %>");
                }

                function GetPaymentRecordFailure(result) {
                    $find("<%= ralpUpdateCarrierPayment.ClientID %>").hide("<%= tblCarrier.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyUpdCarrPayRecord() {
                    var rgUpdateCarrier = $find("<%= rgUpdateCarrier.ClientID %>").get_masterTableView();
                    rgUpdateCarrier.clearSelectedItems();
                    rgUpdateCarrier.set_virtualItemCount(0);
                    rgUpdateCarrier.set_dataSource(new Array());
                    rgUpdateCarrier.dataBind();
                    rgUpdateCarrier_OnGridCreated($find("<%= rgUpdateCarrier.ClientID %>"), '');
                }

                function lnkCarPayShowFilter_OnClientClick(sender) {
                    if ($find("<%= rgUpdateCarrier.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgUpdateCarrier.ClientID %>").get_masterTableView())) {
                        alert("Please save or cancel Changes.");
                        return false;
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgUpdateCarrier.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgUpdateCarrier.ClientID %>").get_element(), "lnkCarPayClrFilter").style.display = "";
                        rgUpdateCarrier_OnGridCreated($find("<%= rgUpdateCarrier.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgUpdateCarrier.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgUpdateCarrier.ClientID %>").get_element(), "lnkCarPayClrFilter").style.display = "none";
                        ClearFilter();
                    }
                    return false;
                }

                function lnkCarPayClrFilter_OnClientClick(sender, args) {
                    var rgUpdateCarrier = $find("<%= rgUpdateCarrier.ClientID %>");
                    if (rgUpdateCarrier.get_batchEditingManager().hasChanges(rgUpdateCarrier.get_masterTableView())) {
                        alert("Please save or cancel Changes.");
                    }
                    else
                        ClearFilter();
                    return false;
                }

                function ClearFilter() {
                    var rgUpdateCarrier = $find("<%= rgUpdateCarrier.ClientID %>");
                    var filterRow = $telerik.$(rgUpdateCarrier.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "grp_num").value = "";
                    $telerik.findElement(filterRow[0], "grp_name").value = "";
                    $telerik.findElement(filterRow[0], "pty_num").value = "";
                    $telerik.findElement(filterRow[0], "gl_account").value = "";
                    $telerik.findElement(filterRow[0], "bnk_acc_code").value = "";
                    $telerik.findElement(filterRow[0], "eff_date").value = "";
                    $telerik.findElement(filterRow[0], "term_date").value = "";
                    $telerik.findElement(filterRow[0], "pay_amt_type").value = "";
                    $telerik.findElement(filterRow[0], "pay_process_type").value = "";
                    $telerik.findElement(filterRow[0], "pay_sch_day").value = "";
                    $telerik.findElement(filterRow[0], "chk_drawn_from").value = "";
                    $telerik.findControl(filterRow[0], "rcbAudit").set_text("All");

                    rgUpdateCarrier.get_masterTableView().get_filterExpressions().clear();
                    BindUpdCarrPayRecord();
                    return false;
                }

                function imgRefresh_OnClientClick(sender, args) {
                    var rgUpdateCarrier = $find("<%= rgUpdateCarrier.ClientID %>");
                    if (rgUpdateCarrier.get_batchEditingManager().hasChanges(rgUpdateCarrier.get_masterTableView())) {
                        alert("Please save or cancel Changes.");
                    }
                    else
                        BindUpdCarrPayRecord();
                    return false;
                }

                function rgUpdateCarrier_OnGridCreated(sender, args) {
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
                    browserWinHeight = (browserWinHeight - 30);

                    var scrollArea = sender.GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.74;

                    if (provdecidedHt < 50)
                        provdecidedHt = 50;

                    if (scrollArea != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }
                    }

                    if (sender != undefined) {

                        var frozenScroll = $get(sender.get_id() + "_Frozen");
                        var allColumns = sender.get_masterTableView().get_columns();
                        var scrollLeftOffset = 0;
                        var allColumnsWidth = new Array;

                        for (var i = 0; i < allColumns.length; i++) {
                            allColumnsWidth[i] = allColumns[i].get_element().offsetWidth;
                        }

                        $get(sender.get_id() + "_GridData").onscroll = function (e) {
                            for (var i = 0; i < allColumns.length; i++) {
                                if (!allColumns[i].get_visible()) {
                                    scrollLeftOffset += allColumnsWidth[i];
                                }
                            }
                            var thisScrollLeft = this.scrollLeft;
                            this.scrollLeft = 0;
                            if (thisScrollLeft > 0) {
                                if ($find("rgUpdateCarrier").GridDataDiv.clientWidth > 1000) {
                                    frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 200;
                                }
                                else {
                                    frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 330;
                                }

                            }
                            scrollLeftOffset = 0;
                        }
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCarrier" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgUpdateCarrier" runat="server" Width="100%" AllowFilteringByColumn="true"
                        AllowSorting="true" AllowPaging="true" PageSize="100" PagerStyle-AlwaysVisible="true">
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="3" />
                            <ClientEvents OnGridCreated="rgUpdateCarrier_OnGridCreated" OnCommand="rgUpdateCarrier_OnCommand"
                                OnRowDataBound="rgUpdateCarrier_OnRowDataBound" OnBatchEditCellValueChanged="rgUpdateCarrier_OnBatchEditCellValueChanged" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" EditMode="Batch"
                            ClientDataKeyNames="car_pay_id,audit_flag,term_date" BatchEditingSettings-EditType="Row"
                            AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText=""></CommandItemSettings>
                            <CommandItemTemplate>
                                <table id="tb1CarPayTemplate" runat="server">
                                    <tr>
                                        <td style="white-space: nowrap; width: 10px">
                                            <asp:Label ID="lblUpdateCarrier" runat="server" Text="Carrier Payment Record" SkinID="NoBold">
                                            </asp:Label>
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                        </td>
                                        <td style="white-space: nowrap; width: 10px;">
                                            <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td style="white-space: nowrap; width: 10px;">
                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                OnClientClick="return ibCancelChanges_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 900px;">
                                            <asp:LinkButton ID="lnkCarPayClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                Visible="true" OnClientClick="return lnkCarPayClrFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkCarPayShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                Visible="true" OnClientClick="return lnkCarPayShowFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                    HeaderText="Group Num" SortExpression="grp_num" UniqueName="grp_num" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblGrpNum" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #= grp_num #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle Width="150px" VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="grp_name" FilterControlAltText="Filter grp_name column"
                                    CurrentFilterFunction="StartsWith" HeaderText="Group Name" SortExpression="grp_name"
                                    UniqueName="grp_name" AutoPostBackOnFilter="True" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblName" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #= grp_name #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                    <ItemStyle Width="350px" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="pty_num" FilterControlAltText="Filter pty_num column"
                                    CurrentFilterFunction="StartsWith" HeaderText="Carrier" SortExpression="pty_num"
                                    UniqueName="pty_num" AutoPostBackOnFilter="True" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblPtyNum" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #= pty_num #
                                    </ClientItemTemplate>
                                    <ItemStyle Width="150px" VerticalAlign="Top" HorizontalAlign="Left" />
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                        Wrap="False" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="audit_flag" FilterControlAltText="Filter audit_flag column"
                                    HeaderText="Audit?" SortExpression="audit_flag" UniqueName="audit_flag" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbAudit" runat="server" Width="70%" OnClientSelectedIndexChanged="rcbAudit_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbAudit" runat="server">
                                            <script type="text/javascript">
                                                function rcbAudit_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("audit_flag", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("audit_flag", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbAudit" runat="server" TabIndex="1" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbAudit" runat="server" Enabled="false" Height ="10px" Width ="12px" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Wrap="True" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="gl_account" FilterControlAltText="Filter gl_account column"
                                    HeaderText="GL Num" SortExpression="gl_account" UniqueName="gl_account" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblGl_Acconut" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #= gl_account #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                    <ItemStyle Width="160px" VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="bnk_acc_code" FilterControlAltText="Filter bnk_acc_code column"
                                    HeaderText="Bank Account" SortExpression="bnk_acc_code" UniqueName="bnk_acc_code"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblBankAcc" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #= bnk_acc_code #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle Width="150px" VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="pay_amt_type" FilterControlAltText="Filter pay_amt_type column"
                                    HeaderText="Payable Amt" SortExpression="pay_amt_type" UniqueName="pay_amt_type"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblPayableAmt" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #= pay_amt_type #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle Width="150px" VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="eff_date" DataType="System.DateTime" FilterControlAltText="Filter eff_date column"
                                    HeaderText="Eff Date" SortExpression="eff_date" UniqueName="eff_date" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #= eff_date #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                    <ItemStyle Width="130px" VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="term_date" DataType="System.DateTime" FilterControlAltText="Filter term_date column"
                                    HeaderText="Term Date" SortExpression="term_date" UniqueName="term_date" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="100px" MinDate="01-01-1900"
                                            MaxDate="01-01-3000">
                                            <DateInput ID="diTermDate" runat="server" TabIndex="2" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle Width="150px" VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="pay_process_type" FilterControlAltText="Filter pay_process_type column"
                                    HeaderText="Payment Type" SortExpression="pay_process_type" UniqueName="pay_process_type"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblPaymentType" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #= pay_process_type #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                    <ItemStyle Width="130px" VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="pay_sch_day" FilterControlAltText="Filter pay_sch_day column"
                                    HeaderText="Payment Schedule Day" SortExpression="pay_sch_day" UniqueName="pay_sch_day"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="True" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblPaymentDay" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPaySchDay" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle VerticalAlign="Top" Width="150px" HorizontalAlign="Right" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="chk_drawn_from" FilterControlAltText="Filter chk_drawn_from column"
                                    HeaderText="Check Drawn From" SortExpression="chk_drawn_from" UniqueName="chk_drawn_from"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblCheckDrawnFrom" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblChkDrawnFrom" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                        Width="200px" />
                                    <ItemStyle VerticalAlign="Top" Width="200px" Wrap="false" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>                                
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <telerik:RadListBox ID="rlUpCarrPayRec" runat="server" Style="display: none;">
                    </telerik:RadListBox>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
