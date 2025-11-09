<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FeeTypeCaptions.aspx.vb"
    Inherits="Bill_FeeTypeCaptions" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmFeeTypeCaptions" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpFeeTypeCaptions" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptManager ID="rsmFeeTypeCaptions" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadScriptBlock ID="rsbFeeTypeCaptions" runat="server">
        <script type="text/javascript">
            var alertFlag = "YES";
            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                if ($telerik.findElement($find("<%= rgFeeTypeCaptions.ClientID %>").get_element(), "lnkShowHideFilter").innerHTML == "Hide Filter")
                    $telerik.findElement($find("<%= rgFeeTypeCaptions.ClientID %>").get_element(), "lnkShowHideFilter").click();
                BindrgFeeTypeCaptions();
            }

            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }

            // create a grid
            function rgFeeTypeCaptions_OnGridCreated(sender, args) {
                var browserWinHeight;
                if (typeof (window.innerWidth) == 'number') {
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    browserWinHeight = document.body.clientHeight;
                }

                var scrollArea = $find("<%= rgFeeTypeCaptions.ClientID %>").GridDataDiv;
                var Height = browserWinHeight - 120;
                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgFeeTypeCaptions.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (Height > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = Height + "px";
                    }
                }
            }

            window.onresize = function () {
                rgFeeTypeCaptions_OnGridCreated($find("<%= rgFeeTypeCaptions.ClientID %>"), '');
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

            //filter,sort,edit
            function rgFeeTypeCaptions_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                    BindrgFeeTypeCaptions();
                }
                if (args.get_commandName() == "Edit") {
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    document.getElementById("<%= hfFeeCapID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fee_cap_id");
                    $telerik.findControl(document, "rcbCode").disable();
                    ValidatorEnable(document.getElementById("<%= rfvCode.ClientID %>"), false);
                    $telerik.findElement(document, "lblval").innerHTML = "";
                    $telerik.findControl(document, "rcbCode").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fee_code"));
                    $telerik.findControl(document, "rcbCode").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fee_typ_id"));
                    $telerik.findControl(document, "rntbSummaryOrder").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("summary_order"));
                    $telerik.findControl(document, "rtbSummaryCaption").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("summary_caption"));
                    $telerik.findControl(document, "rntbBreakupOrder").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("breakup_order"));
                    $telerik.findControl(document, "rtbBreakupCaption").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("breakup_caption"));
                    $telerik.findControl(document, "rntbVolumeOrder").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("volume_order"));
                    $telerik.findControl(document, "rtbVolumeCaption").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("volume_caption"));
                    $find("<%= rwFeeTypeCaptions.ClientID %>").set_title("Edit Fee Caption : " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("summary_caption"));
                    $find("<%= rwFeeTypeCaptions.ClientID%>").show();
                    $telerik.findControl(document, "rntbSummaryOrder").focus();
                }
                if (args.get_commandName() == "Delete") {
                    var feecode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fee_code");
                    var feecapid = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fee_cap_id");
                    if (confirm(" Are you sure you want to delete the Code - " + feecode + "?")) {
                        PageMethods.GetFeeTypes("DELETE", feecapid, "", "", "", "", "", "", "", GetFeeTypeSuccess, GetFeeTypeFailure);
                    }
                }
                return false;
            }
            //to add new record
            function AddFeeTypeCaption_OnclientClick(sender) {
                var masterTableView = $find("<%=rgFeeTypeCaptions.ClientID %>").get_masterTableView();
                document.getElementById("<%= hfFeeCapID.ClientID%>").value = "";
                ValidatorEnable(document.getElementById("<%=rfvCode.ClientID %>"), true);
                $telerik.findElement(document, "lblval").innerHTML = "*";
                $telerik.findControl(document, "rcbCode").enable();
                $telerik.findControl(document, "rcbCode").set_text("");
                $telerik.findControl(document, "rcbCode").set_value("");
                $telerik.findControl(document, "rcbCode").clearItems();
                $telerik.findControl(document, "rntbSummaryOrder").set_value("0");
                $telerik.findControl(document, "rtbSummaryCaption").set_value("");
                $telerik.findControl(document, "rntbBreakupOrder").set_value("0");
                $telerik.findControl(document, "rtbBreakupCaption").set_value("");
                $telerik.findControl(document, "rntbVolumeOrder").set_value("");
                $telerik.findControl(document, "rtbVolumeCaption").set_value("");
                $find("<%= rwFeeTypeCaptions.ClientID %>").set_title("Add Fee Caption");
                $find("<%= rwFeeTypeCaptions.ClientID %>").show();
                $find("<%= rcbCode.ClientID %>").get_inputDomElement().focus();
                return false;
            }

            function BindrgFeeTypeCaptions() {
                $find("<%=ralpFeeTypeCaptions.ClientID %>").show("<%=tblFeeTypeCaptions.ClientID %>");
                var rgFeeTypeCaptions = $find("<%=rgFeeTypeCaptions.ClientID %>").get_masterTableView();
                PageMethods.GetFeeTypeCaptions(rgFeeTypeCaptions.get_sortExpressions().toString(), rgFeeTypeCaptions.get_filterExpressions().toList(),
                                                      getFeeTypeCaptionsSuccess, getFeeTypeCaptionsFailure);
                return false;
            }

            //success event
            function getFeeTypeCaptionsSuccess(result) {
                var rgFeeTypeCaptions = $find("<%= rgFeeTypeCaptions.ClientID%>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgFeeTypeCaptions.set_dataSource(result);
                        rgFeeTypeCaptions.clearSelectedItems();
                        rgFeeTypeCaptions.dataBind();
                        rgFeeTypeCaptions_OnGridCreated($find("<%= rgFeeTypeCaptions.ClientID%>"), '');
                        $find("<%=ralpFeeTypeCaptions.ClientID %>").hide("<%=tblFeeTypeCaptions.ClientID %>");
                        if (rgFeeTypeCaptions.get_selectedItems().length == 0) {
                            rgFeeTypeCaptions.selectItem(rgFeeTypeCaptions.get_dataItems()[0].get_element());
                        }
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                }
                else {
                    EmptyrgFeeTypeCaptions();

                }
                $find("<%=ralpFeeTypeCaptions.ClientID %>").hide("<%=tblFeeTypeCaptions.ClientID %>");
                return false;
            }

            //failure event
            function getFeeTypeCaptionsFailure(result) {
                $find('<%= ralpFeeTypeCaptions.ClientID %>').hide('<%= tblFeeTypeCaptions.ClientID %>');
                alert(result.get_message());
            }

            //empty Grid
            function EmptyrgFeeTypeCaptions() {
                var rgFeeTypeCaptions = $find("<%= rgFeeTypeCaptions.ClientID %>").get_masterTableView();
                rgFeeTypeCaptions.clearSelectedItems();
                rgFeeTypeCaptions.set_virtualItemCount(0);
                rgFeeTypeCaptions.set_dataSource(new Array());
                rgFeeTypeCaptions.dataBind();
                rgFeeTypeCaptions_OnGridCreated($find("<%= rgFeeTypeCaptions.ClientID %>"), '');
                return false;
            }

            //for clear filter
            function clearFilter() {
                var rgFeeTypeCaptions = $find("<%=rgFeeTypeCaptions.ClientID %>");
                var filterRow = $telerik.$(rgFeeTypeCaptions.get_element()).find(".rgFilterRow");
                var fee_code = $telerik.findElement(filterRow[0], "fee_code");
                var summary_order = $telerik.findElement(filterRow[0], "summary_order");
                var summary_caption = $telerik.findElement(filterRow[0], "summary_caption");
                var breakup_order = $telerik.findElement(filterRow[0], "breakup_order");
                var breakup_caption = $telerik.findElement(filterRow[0], "breakup_caption");
                var volume_order = $telerik.findElement(filterRow[0], "volume_order");
                var volume_caption = $telerik.findElement(filterRow[0], "volume_caption");

                rgFeeTypeCaptions.get_masterTableView().get_filterExpressions().clear();
                if (fee_code.value != "" || summary_order.value != "" || summary_caption.value != "" || breakup_order.value != "" || breakup_caption.value != "" || volume_order.value != "" || volume_caption.value != "") {
                    BindrgFeeTypeCaptions();
                }
                fee_code.value = "";
                summary_order.value = "";
                summary_caption.value = "";
                breakup_order.value = "";
                breakup_caption.value = "";
                volume_order.value = "";
                volume_caption.value = "";
                return false;
            }
            //show filter
            function lnkShowHideFilter_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgFeeTypeCaptions.ClientID%>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgFeeTypeCaptions.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgFeeTypeCaptions.ClientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgFeeTypeCaptions.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                    clearFilter();
                }
                return false;
            }
            //clear filter
            function lnkClearFilter_OnClientClick(Sender) {
                clearFilter();
                return false;
            }
            // refresh
            function imgRefresh_OnClientClick(sender, args) {
                BindrgFeeTypeCaptions();
                return false;
            }
            // for save
            function rbSaveCaption_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgFeeTypeCaptions")) {
                    args.set_cancel(true);
                }
                else {
                    $find("<%= ralpFeeTypeCaptions.ClientID %>").show("<%= rwFeeTypeCaptions.ClientID%>_C");
                    var feetypid = $telerik.findControl(document, "rcbCode").get_value();
                    var summaryorder = $telerik.findControl(document, "rntbSummaryOrder").get_value();
                    var summarycaption = $telerik.findControl(document, "rtbSummaryCaption").get_value();
                    var breakuporder = $telerik.findControl(document, "rntbBreakupOrder").get_value();
                    var breakupcaption = $telerik.findControl(document, "rtbBreakupCaption").get_value();
                    var volumeorder = $telerik.findControl(document, "rntbVolumeOrder").get_value();
                    var volumecaption = $telerik.findControl(document, "rtbVolumeCaption").get_value();
                    if (document.getElementById("<%=hfFeeCapID.ClientID %>").value == "") {
                        PageMethods.GetFeeTypes("INSERT", "", feetypid, summaryorder, summarycaption, breakuporder, breakupcaption, volumeorder, volumecaption, GetFeeTypeSuccess, GetFeeTypeFailure);
                    }
                    else {
                        PageMethods.GetFeeTypes("UPDATE", document.getElementById("<%=hfFeeCapID.ClientID%>").value, feetypid, summaryorder, summarycaption, breakuporder, breakupcaption, volumeorder, volumecaption, GetFeeTypeSuccess, GetFeeTypeFailure);
                    }
                }
                return false;
            }

            //success event for save
            function GetFeeTypeSuccess(result) {
                $find("<%= ralpFeeTypeCaptions.ClientID %>").hide("<%= rwFeeTypeCaptions.ClientID%>_C");
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfFeeCapID.ClientID%>").value = result.split("|")[1];
                    $find("<%= rwFeeTypeCaptions.ClientID%>").close();
                    BindrgFeeTypeCaptions();
                    return false;
                }
                else {
                    alert(result.split("|")[1]);
                }
            }

            //failure event for save
            function GetFeeTypeFailure(result) {
                $find("<%= ralpFeeTypeCaptions.ClientID %>").hide("<%= tblFeeTypeCaptions.ClientID%>");
                alert(result.get_message());
            }
            function rgFeeTypeCaptions_OnRowDataBound(sender, args) {
                if (document.getElementById("<%=hfFeeCapID.ClientID%>").value == args.get_dataItem()["fee_cap_id"]) {
                    sender.get_masterTableView().selectItem(args.get_item().get_element());
                    document.getElementById("<%=hfFeeCapID.ClientID%>").value = "";
                }
                return false;
            }

            //close or cancel the window
            function rbCancelCaption_OnClientClicked(sender, args) {
                $find("<%=rwFeeTypeCaptions.ClientID %>").close();
                return false;
            }


            function rcbCode_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Session Expired");
                            return false;
                        }
                    }
                    else {
                        if (sender.get_items().getItem(0).get_text() == "Error") {
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function rcbCode_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblFeeTypeCaptions" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <asp:HiddenField ID="hfFeeCapID" runat="server" />
                    <telerik:RadGrid ID="rgFeeTypeCaptions" runat="server" AllowSorting="true" Width="100%"
                        AllowFilteringByColumn="true" AutoGenerateColumns="false" onkeydown="PreventBackSpaceTemp(this, event);">
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgFeeTypeCaptions_OnGridCreated" OnCommand="rgFeeTypeCaptions_OnCommand"
                                OnRowDataBound="rgFeeTypeCaptions_OnRowDataBound" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="True" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="vgFeeTypeCaptions" />
                        <MasterTableView AllowSorting="true" AutoGenerateColumns="False" CommandItemDisplay="Top"
                            AllowMultiColumnSorting="true" TableLayout="Fixed" ClientDataKeyNames="fee_cap_id,fee_typ_id,fee_code,summary_order,summary_caption,breakup_order,breakup_caption,volume_order,volume_caption">
                            <CommandItemTemplate>
                                <table id="Table1" width="100%" runat="server">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="ibAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" SkinID="noBold" Visible="true" ToolTip="Add Fee Caption"
                                                OnClientClick="return AddFeeTypeCaption_OnclientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkFeeTypeCaption" runat="server" Text="Add Fee Caption" CommandName="InitInsert"
                                                SkinID="NoBold" Visible="true" OnClientClick="return AddFeeTypeCaption_OnclientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="70px" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="63px" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="30px">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <NoRecordsTemplate>
                                <div style="text-align: center">
                                No Records to Display.
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommand">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="center" VerticalAlign="Top" Width="50px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridBoundColumn DataField="fee_code" HeaderText="Code" UniqueName="fee_code"
                                    SortExpression="fee_code" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                    FilterControlAltText="Filter fee_code column" CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="left" Width="200px" VerticalAlign="Top" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Summary Order" DataField="summary_order" UniqueName="summary_order"
                                    SortExpression="summary_order" AutoPostBackOnFilter="true" FilterControlAltText="filter summary_order column "
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="right" Width="120px" VerticalAlign="Top" />
                                    <HeaderStyle HorizontalAlign="center" Font-Bold="true" Width="120px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Summary Caption" DataField="summary_caption"
                                    UniqueName="summary_caption" SortExpression="summary_caption" AutoPostBackOnFilter="true"
                                    FilterControlAltText="filter summary_caption column" FilterControlWidth="80%"
                                    CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="left" Width="250px" VerticalAlign="Top" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="250px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Breakup Order" DataField="breakup_order" UniqueName="breakup_order"
                                    SortExpression="breakup_order" AutoPostBackOnFilter="true" FilterControlAltText="filter breakup_order column"
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="right" Width="120px" VerticalAlign="Top" />
                                    <HeaderStyle HorizontalAlign="center" Font-Bold="true" Width="120px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Breakup Caption" DataField="breakup_caption"
                                    UniqueName="breakup_caption" SortExpression="breakup_caption" AutoPostBackOnFilter="true"
                                    FilterControlAltText="filter breakup_caption column" FilterControlWidth="80%"
                                    CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="left" Width="200px" VerticalAlign="Top" />
                                    <HeaderStyle HorizontalAlign="center" Font-Bold="true" Width="200px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Volume Order" DataField="volume_order" UniqueName="volume_order"
                                    SortExpression="volume_order" AutoPostBackOnFilter="true" FilterControlAltText="filter volume_order column"
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="right" Width="120px" VerticalAlign="Top" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Volume Caption" DataField="volume_caption" UniqueName="volume_caption"
                                    SortExpression="volume_caption" AutoPostBackOnFilter="true" FilterControlAltText="filter volume_caption column"
                                    FilterControlWidth="60%" CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="left" Width="220px" VerticalAlign="Top" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="220px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                    UniqueName="DeleteCommandColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <table id="tblEdit" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwFeeTypeCaptions" runat="server" Modal="true" VisibleOnPageLoad="false"
                        Behaviors="Move,Close" Width="600px" Height="250px" KeepInScreenBounds="true"
                        VisibleStatusbar="false">
                        <ContentTemplate>
                            <table>
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td valign="top" width="100px">
                                                    <asp:Label ID="lbl1code" runat="server" Text="Code"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbCode" runat="server" SkinID="NoBold" AppendDataBoundItems="true"
                                                        EnableLoadOnDemand="true" MarkFirstMatch="true" EmptyMessage="Select" HighlightTemplatedItems="true"
                                                        Width="140px" TabIndex="1" DropDownWidth="540px" Height="250px" OnClientItemsRequested="rcbCode_OnClientItemsRequested"
                                                        OnClientKeyPressing="rcbCode_OnClientKeyPressing" Filter="StartsWith">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td valign="top" style="width: 150px">
                                                                        <asp:Label ID="lblcode" runat="server" Text="Code"></asp:Label>
                                                                    </td>
                                                                    <td valign="top" style="width: 300px">
                                                                        <asp:Label ID="lbldesc" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                         <td align="left" style="width: 150px;">
                                                                 #= Text #

                                                        </td>
                                                        <td ID="tddesc" runat="server" align="left" style="width: 300px; vertical-align:top">
                                                                 #= Attributes.description #
                                                        </td>
                                                    </tr>
                                                </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="FeeTypeCaptions.aspx" Method="GetCodes">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblval" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rcbCode"
                                                        Display="Dynamic" ErrorMessage="Please select Fee Code " ForeColor="red" ValidationGroup="vgFeeTypeCaptions"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td valign="top" width="100px">
                                                    <asp:Label ID="lblSummaryOrder" runat="server" Text="Summay Order"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbSummaryOrder" runat="server" Width="140px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        TabIndex="2" MaxLength="3" NumberFormat-DecimalDigits="0" Style="text-align: right"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblSummaryOrderVal" runat="server" ForeColor="Red" Text="*">
                                                    </asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvSummaryOrder" runat="server" Display="Dynamic"
                                                        ErrorMessage="Please enter Summary Order" ForeColor="red" ValidationGroup="vgFeeTypeCaptions"
                                                        ControlToValidate="rntbSummaryOrder">
                                                    </asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top" width="120px">
                                                    <asp:Label ID="lblSummaryCaption" runat="server" Text="Summary Caption" Width="120px"></asp:Label>
                                                </td>
                                                <td valign="top" width="190px">
                                                    <telerik:RadTextBox ID="rtbSummaryCaption" runat="server" TabIndex="3" Width="180px"
                                                        MaxLength="40" onkeydown="PreventBackSpaceTemp(this, event);" Style="text-transform: uppercase;"
                                                        ClientEvent-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblSummaryCaptionVal" runat="server" Text="*" ForeColor="Red">
                                                    </asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvSummaryCaption" runat="server" Display="Dynamic"
                                                        ErrorMessage="Please enter Summary Caption" ForeColor="red" ValidationGroup="vgFeeTypeCaptions"
                                                        ControlToValidate="rtbSummaryCaption">
                                                    </asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td valign="top" width="100px">
                                                    <asp:Label ID="lblBreakupOrder" runat="server" Text="Breakup Order"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbBreakupOrder" runat="server" Width="140px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        TabIndex="4" MaxLength="3" NumberFormat-DecimalDigits="0" Style="text-align: right"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblBreakupOrderVal" ForeColor="Red" runat="server" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvBreakupOrder" runat="server" Display="Dynamic"
                                                        ErrorMessage="Please enter Breakup Order" ForeColor="red" ValidationGroup="vgFeeTypeCaptions"
                                                        ControlToValidate="rntbBreakupOrder">
                                                    </asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top" width="120px">
                                                    <asp:Label ID="lblBreakupCaption" runat="server" Text="Breakup Caption"></asp:Label>
                                                </td>
                                                <td valign="top" width="190px">
                                                    <telerik:RadTextBox ID="rtbBreakupCaption" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        TabIndex="5" Width="180px" MaxLength="40" Style="text-transform: uppercase;"
                                                        ClientEvent-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblBreakupCaptionVal" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvBreakupCaption" runat="server" Display="Dynamic"
                                                        ErrorMessage="Please enter Breakup Caption" ForeColor="red" ValidationGroup="vgFeeTypeCaptions"
                                                        ControlToValidate="rtbBreakupCaption">
                                                    </asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td valign="top" width="100px">
                                                    <asp:Label ID="lblVolumeOrder" runat="server" Text="Volume Order">
                                                    </asp:Label>
                                                </td>
                                                <td valign="top" width="150px">
                                                    <telerik:RadNumericTextBox ID="rntbVolumeOrder" runat="server" Width="140px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        TabIndex="6" MaxLength="3" NumberFormat-DecimalDigits="0" Style="text-align: right"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td valign="top" width="120px">
                                                    <asp:Label ID="lblVolumeCaption" runat="server" Text="Volume Caption" Width="120px">
                                                    </asp:Label>
                                                </td>
                                                <td valign="top" width="180px">
                                                    <telerik:RadTextBox ID="rtbVolumeCaption" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        TabIndex="7" Width="180px" MaxLength="40" Style="text-transform: uppercase;"
                                                        ClientEvent-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                        <table width="100%">
                                            <tr align="center">
                                                <td>
                                                    <telerik:RadButton ID="rbSaveCaption" runat="server" Text="Save" AutoPostBack="false"
                                                        TabIndex="8" CausesValidation="true" ValidationGroup="vgFeeTypeCaptions" ToolTip="Save"
                                                        OnClientClicking="rbSaveCaption_OnClientClicking">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbCancelCaption" runat="server" Text="Cancel" AutoPostBack="false"
                                                        TabIndex="9" ToolTip="Cancel" OnClientClicked="rbCancelCaption_OnClientClicked">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
