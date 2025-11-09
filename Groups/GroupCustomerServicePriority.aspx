<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GroupCustomerServicePriority.aspx.vb"
    Inherits="Groups_GroupCustomerServicePriority" %>

<%@ Register Src="~/Tools/ucHistory.ascx" TagName="ucHistory" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        div.RadGrid .rgRow > td, div.RadGrid .rgAltRow > td, div.RadGrid .rgEditRow > td, div.RadGrid .rgFooter > td
        {
            padding-top: 2px;
            padding-bottom: 2px;
        }
    </style>
</head>
<body>
    <form id="frmGrpCustServPriority" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmGrpCustServPriority" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsb" runat="server">
            <script language="javascript" type="text/javascript">
                var alertFlag = "YES";
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    EmptyrgGrpCusSerPriority();
                    $find("<%= rgGrpCusSerPriority.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgGrpCusSerPriority.ClientID %>").get_element(), "lnkGrpCustSerClearFilter").style.display = "none";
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
                function rgGrpCusSerPriority_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 200;
                    var usableHt = browserWinHeight - otherCtrlHt;
                    var scrollArea = $find("<%= rgGrpCusSerPriority.ClientID %>").GridDataDiv;
                    var dhCustService = $find("<%= rgGrpCusSerPriority.ClientID %>").get_masterTableView().get_element().clientHeight;

                    if (usableHt > dhCustService) {
                        scrollArea.style.height = dhCustService + 0 + "px";
                    }
                    else {
                        scrollArea.style.height = usableHt + "px";
                    }

                }
                function clearFilter() {
                    var rgGrpCusSerPriority = $find("<%= rgGrpCusSerPriority.ClientID %>");
                    var filterRow = $telerik.$(rgGrpCusSerPriority.get_element()).find(".rgFilterRow");
                    var Group_Num = $telerik.findElement(filterRow[0], "Group_Num");
                    var Type = $telerik.findElement(filterRow[0], "Type");
                    var Cust_Serv_Comment = $telerik.findElement(filterRow[0], "Cust_Serv_Comment");
                    var Resolver = $telerik.findElement(filterRow[0], "Resolver");
                    var Resolver_Comment = $telerik.findElement(filterRow[0], "Resolver_Comment");
                    var Status = $telerik.findElement(filterRow[0], "Status");
                    var Resolved_On = $telerik.findElement(filterRow[0], "Resolved_On");
                    var Call_Time = $telerik.findElement(filterRow[0], "Call_Time");
                    var Cust_Serv_Name = $telerik.findElement(filterRow[0], "Cust_Serv_Name");
                    var Group_Name = $telerik.findElement(filterRow[0], "Group_Name");

                    rgGrpCusSerPriority.get_masterTableView().get_filterExpressions().clear();
                    if (Group_Num.value != "" || Type.value != "" || Cust_Serv_Comment.value != "" || Resolver.value != "" || Resolver_Comment.value != "" || Status.value != "" || Resolved_On.value != "" || Call_Time.value != "" || Cust_Serv_Name.value != "" || Group_Name.value != "") {
                        BindrgGrpCusSerPriority();
                    }
                    Group_Num.value = "";
                    Type.value = "";
                    Cust_Serv_Comment.value = "";
                    Resolver.value = "";
                    Resolver_Comment.value = "";
                    Status.value = "";
                    Resolved_On.value = "";
                    Call_Time.value = "";
                    Cust_Serv_Name.value = "";
                    Group_Name.value = "";
                }
                function lnkGrpCustShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgGrpCusSerPriority.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgGrpCusSerPriority.ClientID%>").get_element(), "lnkGrpCustSerClearFilter").style.display = "";

                    }
                    else {
                        $find("<%= rgGrpCusSerPriority.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgGrpCusSerPriority.ClientID%>").get_element(), "lnkGrpCustSerClearFilter").style.display = "none";
                        clearFilter();
                    }

                    return false;
                }
                function lnkGrpCustSerClearFilter_OnClientClick(Sender) {
                    clearFilter();
                    return false;
                }
                function imgRefresh_OnClientClick(sender, args) {
                    BindrgGrpCusSerPriority();
                    return false;
                }
                function rgGrpCusSerPriority_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var rgGrpCusSerPriority = $find("<%= rgGrpCusSerPriority.ClientID %>").get_masterTableView();
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindrgGrpCusSerPriority();
                    }
                    if (args.get_commandName() == "Edit") {
                        rgGrpCusSerPriority.clearSelectedItems();
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        var editedIndex = args.get_commandArgument();
                        document.getElementById("<%=hfCustCalId.ClientID %>").value = rgGrpCusSerPriority.get_dataItems()[editedIndex].getDataKeyValue("cst_call_id");
                        var resolver = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Resolver");
                        if (resolver == null) {
                            $telerik.findControl(document, "rcbResolver").set_text("");
                            $telerik.findControl(document, "rcbResolver").set_value("");
                        }
                        else {
                            $telerik.findControl(document, "rcbResolver").set_text(resolver);
                            $telerik.findControl(document, "rcbResolver").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Org_User"));
                        }
                        $telerik.findControl(document, "rtbResolverComment").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Resolver_Comment"));
                        $telerik.findControl(document, "rcbStatus").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Status"));
                        $telerik.findControl(document, "rcbStatus").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Status"));
                        $find("<%= rwGrpCustServPrio.ClientID %>").set_title("Edit Group Customer Service Priority-Transactions: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Type"));
                        $find("<%= rwGrpCustServPrio.ClientID %>").show();
                        $find("<%= rcbResolver.ClientID %>").get_inputDomElement().focus();
                    }
                    return false;
                }
                function rgGrpCusSerPriority_OnRowDataBound(sender, args) {
                    var lnkResolveComment = args.get_item().findElement("lnkResolveComment");
                    if (args.get_item().get_dataItem().Resolver_Comment != null) {
                        if (args.get_item().get_dataItem().Resolver_Comment.length > 40) {
                            if (lnkResolveComment != null) {
                                args.get_item().findElement("lnkResolveComment").innerHTML = args.get_dataItem()["Resolver_Comment"];
                                args.get_item().findElement("lnkResolveComment").style.cursor = "";
                                args.get_item().findElement("lnkResolveComment").style.color = "blue";
                                args.get_item().findElement("lnkResolveComment").style.textDecoration = "underline";
                            }
                        }
                        else {
                            args.get_item().findElement("lnkResolveComment").innerHTML = args.get_dataItem()["Resolver_Comment"];
                            args.get_item().findElement("lnkResolveComment").style.cursor = "default";
                            args.get_item().findElement("lnkResolveComment").style.textDecoration = "none";
                            args.get_item().findElement("lnkResolveComment").style.color = "black";
                        }
                    }

                    else {
                        args.get_item().findElement("lnkResolveComment").innerHTML = "";
                    }
                    if (args.get_item().get_dataItem().Status == "RESOLVED") {
                        $telerik.findElement($find("rgGrpCusSerPriority").get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()].get_element(), "EditButton").style.display = "none";
                    }
                    else {
                        $telerik.findElement($find("rgGrpCusSerPriority").get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()].get_element(), "EditButton").style.display = ""
                    }
                    if (document.getElementById("<%=hfCustCalId.ClientID %>").value == args.get_dataItem()["cst_call_id"]) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                        document.getElementById("<%=hfCustCalId.ClientID %>").value = "";
                    }
                    return false;
                }
                function lnkResolveComment_OnClientClick(sender) {
                    if (sender.innerHTML.length > 40) {
                        document.getElementById("rwShowMessage_C_lblMessage").innerHTML = sender.innerHTML.toUpperCase();
                        $find("<%= rwShowMessage.ClientID %>").show();
                        $find("<%= rwShowMessage.ClientID %>").set_height(document.getElementById("<%= tblDispMessage.ClientID %>").clientHeight + 50);
                        $find("<%= rwShowMessage.ClientID %>").set_width(document.getElementById("<%= tblDispMessage.ClientID %>").clientWidth + 20);
                    }
                    return false;
                }
                function BindrgGrpCusSerPriority() {
                    $find("<%= ralpGrpCustServPrio.ClientID%>").show("<%=tblGrpCustServPriority.ClientID %>");
                    var rgGrpCusSerPriority = $find("<%= rgGrpCusSerPriority.ClientID %>").get_masterTableView();
                    var pShowAllFlag = (document.getElementById("<%= cbAllUser.ClientID %>").checked == true) ? 'Y' : 'N';
                    var pShowResolvedFlag = (document.getElementById("<%= cbShowResolved.ClientID %>").checked == true) ? 'Y' : 'N';
                    PageMethods.GetGrpCusSerPriority(rgGrpCusSerPriority.get_filterExpressions().toList(), rgGrpCusSerPriority.get_sortExpressions().toString(), pShowAllFlag, pShowResolvedFlag,
                                                           rgGrpCusSerPriority.get_currentPageIndex(), rgGrpCusSerPriority.get_pageSize(), GetGrpCusSerPrioritySuccess, GetGrpCusSerPrioFailure);
                }
                function GetGrpCusSerPrioritySuccess(GetGrpCusSerPriority) {
                    var rgGrpCusSerPriority = $find("<%= rgGrpCusSerPriority.ClientID%>").get_masterTableView();
                    if (GetGrpCusSerPriority.length > 0) {
                        if (GetGrpCusSerPriority[0].ErrMsg == "SUCCESS") {
                            rgGrpCusSerPriority.set_virtualItemCount(GetGrpCusSerPriority[0].RowCount);
                            rgGrpCusSerPriority.set_dataSource(GetGrpCusSerPriority);
                            rgGrpCusSerPriority.clearSelectedItems();
                            rgGrpCusSerPriority.dataBind();
                            rgGrpCusSerPriority_OnGridCreated($find("<%= rgGrpCusSerPriority.ClientID%>"), '');
                            $find("<%= ralpGrpCustServPrio.ClientID%>").hide("<%= tblGrpCustServPriority.ClientID %>");
                            if (rgGrpCusSerPriority.get_selectedItems().length == 0)
                                rgGrpCusSerPriority.selectItem(rgGrpCusSerPriority.get_dataItems()[0].get_element());
                            $find("<%= rgGrpCusSerPriority.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                        else {
                            alert(GetGrpCusSerPriority[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyrgGrpCusSerPriority();
                    }
                    rgGrpCusSerPriority_OnGridCreated($find("<%= rgGrpCusSerPriority.ClientID%>"), '');
                    $find("<%= ralpGrpCustServPrio.ClientID%>").hide("<%= tblGrpCustServPriority.ClientID %>");
                    return false;
                }
                function GetGrpCusSerPrioFailure(result) {
                    $find("<%= ralpGrpCustServPrio.ClientID%>").hide("<%= tblGrpCustServPriority.ClientID %>");
                    alert(result.get_message());
                }
                function CheckboxChanged(sender) {
                    BindrgGrpCusSerPriority();
                }
                function EmptyrgGrpCusSerPriority() {
                    var rgGrpCusSerPriority = $find("<%=rgGrpCusSerPriority.ClientID%>").get_masterTableView();
                    rgGrpCusSerPriority.set_virtualItemCount(0);
                    rgGrpCusSerPriority.set_dataSource(new Array());
                    rgGrpCusSerPriority.dataBind();
                    rgGrpCusSerPriority_OnGridCreated($find("<%= rgGrpCusSerPriority.ClientID %>"), "");
                    return false;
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
                            if (keyCode == 8) {
                                if (evt.preventDefault) {
                                    evt.preventDefault();
                                }
                                else {
                                    evt.returnValue = false;
                                }
                            }
                        }
                    }
                }
                function rbSave_OnClientClicking(sender, args) {
                    var ResolverId = $find("<%= rcbResolver.ClientID %>").get_value();
                    var Resolver = $find("<%= rcbResolver.ClientID  %>").get_text();
                    var Resolver_Comment = $find("<%= rtbResolverComment.ClientID %>").get_value();
                    var Status = $find("<%= rcbStatus.ClientID %>").get_value();
                    if ((ResolverId == "") || (Resolver == "")) {
                        alert("Please select resolver");
                        $find("<%= rcbResolver.ClientID %>").set_text("");
                    }
                    if ((ResolverId != "") && (Status != "")) {
                        if (Status == "RESOLVED") {
                            if (Resolver_Comment == "") {
                                alert("Please Enter  Resolver Comments and then Change the Status to RESOLVED");
                                $find("<%= rtbResolverComment.ClientID %>").focus();
                                return false;
                            }
                        }
                        $find("<%= ralpGrpCustServPrio.ClientID %>").show("<%= rwGrpCustServPrio.ClientID%>_C");
                        PageMethods.getGrpCustPrioEdit("UPDATE", document.getElementById("<%= hfCustCalId.ClientID %>").value, ResolverId, Resolver_Comment, Status, GetGrpCustPrioSuccess, GetGrpCusSerPrioFailure);
                    }
                    return false;
                }


                function GetGrpCustPrioSuccess(result) {
                    $find("<%= ralpGrpCustServPrio.ClientID %>").hide("<%= rwGrpCustServPrio.ClientID%>_C");
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfCustCalId.ClientID%>").value = result.split("|")[1];
                        $find("<%= rwGrpCustServPrio.ClientID%>").close();
                        BindrgGrpCusSerPriority();
                        return false;
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                }
                function rbCancel_OnClientClicked(sender, args) {
                    $find("<%= rcbResolver.ClientID %>").get_value("");
                    $find("<%= rcbResolver.ClientID %>").clearItems();
                    $find("<%= rcbStatus.ClientID %>").get_value("");
                    $find("<%= rcbStatus.ClientID %>").clearItems();
                    $find("<%= rtbResolverComment.ClientID %>").get_value("");
                    $find("<%= rwGrpCustServPrio.ClientID %>").close();
                }
                function imgHistory_OnClientClick(sender) {
                    var rowindex = sender.parentNode.parentNode.rowIndex;
                    var rgGrpCusSerPriority = $find("<%=rgGrpCusSerPriority.ClientID %>").get_masterTableView();
                    if (rgGrpCusSerPriority.get_dataItems().length > 0) {
                        rgGrpCusSerPriority.selectItem(rowindex - 1);
                    }
                    if (rgGrpCusSerPriority.get_selectedItems()[0].getDataKeyValue("cst_call_id") == null) {
                        alert("Please Select a Transaction ");
                    }
                    else {
                        ucHistory(rgGrpCusSerPriority.get_selectedItems()[0].getDataKeyValue("cst_call_id"));
                    }
                    return false;
                }
                function rcbResolver_OnClientDropDownOpening(sender, args) {
                    sender.requestItems(sender.get_text());
                }
                function rcbResolver_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }
                function rcbCombox_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }
                function rcbResolver_OnClientItemRequested(sender, args) {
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

                function rwGrpCustServPrio_OnClientClose(sender, args) {
                    $find("<%= rcbResolver.ClientID %>").get_value("");
                    $find("<%= rcbResolver.ClientID %>").clearItems();
                    $find("<%= rcbStatus.ClientID %>").get_value("");
                    $find("<%= rcbStatus.ClientID %>").clearItems();
                    $find("<%= rtbResolverComment.ClientID %>").get_value("");
                    $find("<%= rwGrpCustServPrio.ClientID %>").close();
                }
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpGrpCustServPrio" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <UC:ucHistory ID="ucHistory" runat="server" />
        <asp:HiddenField ID="hfCustCalId" runat="server" />
        <table id="tblGrpCustServPriority" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table width="100%">
                        <tr>
                            <td style="width: 30%" valign="top">
                                <asp:Label ID="lblSortBy" runat="server" Text="Sort By :">
                                </asp:Label>
                                <asp:Label ID="lblSortOrderBy" runat="server" Text="Call Time (Desc)" SkinID="NoBold"></asp:Label>
                            </td>
                            <td align="left" valign="top" style="width: 35%">
                                <asp:CheckBox ID="cbAllUser" runat="server" AutoPostBack="false" Text="All Users"
                                    OnClick="return CheckboxChanged(this);" Checked="false" />
                            </td>
                            <td align="left" valign="top" style="width: 35%">
                                <asp:CheckBox ID="cbShowResolved" runat="server" AutoPostBack="false" Text="Show Resolved"
                                    onclick="return CheckboxChanged(this);" Checked="false" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td colspan="2" valign="top">
                    <telerik:RadGrid ID="rgGrpCusSerPriority" runat="server" AllowSorting="true" AllowPaging="true"
                        AutoGenerateColumns="false" PageSize="50" Width="100%" PagerStyle-AlwaysVisible="true"
                        AllowFilteringByColumn="true" PagerStyle-Mode="NextPrevAndNumeric">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings EnablePostBackOnRowClick="false">
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                            <ClientEvents OnGridCreated="rgGrpCusSerPriority_OnGridCreated" OnCommand="rgGrpCusSerPriority_OnCommand"
                                OnRowDataBound="rgGrpCusSerPriority_OnRowDataBound" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="vgGrpCusSerPriority" />
                        <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                            ClientDataKeyNames="Type,Org_User,Resolver,Resolver_Comment,Status,cst_call_id">
                            <CommandItemTemplate>
                                <table id="tblGrpCustCmItmTmplte" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td align="left" style="white-space: nowrap;" valign="top">
                                            <asp:Label ID="lblCmdItemTempl" runat="server" Text="Group Customer Service Priority - Transactions"></asp:Label>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;" valign="top">
                                            <asp:LinkButton ID="lnkGrpCustSerClearFilter" runat="server" Text="Clear Filter"
                                                CommandName="ClearFilter" OnClientClick="return lnkGrpCustSerClearFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                            <asp:LinkButton ID="lnkGrpCustShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                OnClientClick="return lnkGrpCustShowHideFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="30px" style="white-space: nowrap;" valign="top">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <NoRecordsTemplate>
                                No records to display.
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ServiceEdit">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn ItemStyle-VerticalAlign="Top" UniqueName="History" AllowFiltering="false">
                                    <ItemTemplate>
                                        <asp:ImageButton ID="imgHistory" runat="server" ToolTip="History" Width="18px" Height="18px"
                                            CommandName="HistoryClick" ImageUrl="~/Picture/History.jpg" OnClientClick="return imgHistory_OnClientClick(this);" />
                                    </ItemTemplate>
                                    <HeaderStyle VerticalAlign="Top" Wrap="false" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="Group_Num" FilterControlAltText="Filter Group_Num column"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" DataType="System.String"
                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" HeaderText="Group" SortExpression="Group_Num"
                                    UniqueName="Group_Num">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                        Wrap="false" />
                                    <ItemStyle Wrap="false" Width="130px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Type" UniqueName="Type" HeaderText="Type" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" SortExpression="Type" CurrentFilterFunction="StartsWith"
                                    FilterControlAltText="Filter Type column">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="160px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Cust_Serv_Comment" FilterControlAltText="Filter Cust_Serv_Comment Column"
                                    HeaderText="Cust Serv Comment" SortExpression="Cust_Serv_Comment" UniqueName="Cust_Serv_Comment"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="80%" AllowFiltering="true"
                                    AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Resolver" UniqueName="Resolver" HeaderText="Resolver"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" SortExpression="Resolver"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter Resolver column">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="170px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="170px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="Resolver_Comment" FilterControlAltText="Filter Resolver_Comment Column"
                                    HeaderText="Resolver Comment" FilterControlWidth="80%" SortExpression="Resolver_Comment"
                                    UniqueName="Resolver_Comment" CurrentFilterFunction="StartsWith" AllowFiltering="true"
                                    AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkResolveComment" runat="server" Width="20px" ForeColor="Blue"
                                            OnClientClick="return lnkResolveComment_OnClientClick(this);"></asp:LinkButton>
                                    </ItemTemplate>
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="320px" />
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="320px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="Status" FilterControlAltText="Filter Status Column"
                                    HeaderText="Status" SortExpression="Status" UniqueName="Status" AllowFiltering="true"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="125px" />
                                    <ItemStyle Wrap="False" Width="125px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField="Resolved_On" HeaderText="Resolved On" ReadOnly="true"
                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%" DataType="System.DateTime"
                                    FilterControlAltText="Filter Resolved_On column" PickerType="None" SortExpression="Resolved_On"
                                    AutoPostBackOnFilter="true" FilterDateFormat="MM-dd-yyyy" UniqueName="Resolved_On"
                                    CurrentFilterFunction="EqualTo">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" Width="130px" Wrap="false" VerticalAlign="Top"/>
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="Call_Time" HeaderText="Call Time" DataFormatString="{0:MM-dd-yyyy hh:mm:ss tt}"
                                    FilterControlWidth="90%" HeaderStyle-Width="170px" DataType="System.DateTime"
                                    CurrentFilterFunction="GreaterThan" ReadOnly="true" PickerType="None" FilterDateFormat="MM-dd-yyyy hh:mm:ss tt"
                                    SortExpression="Call_Time" UniqueName="Call_Time" AllowFiltering="true" FilterControlAltText="filter Call_Time column"
                                    AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="220px" />
                                    <ItemStyle HorizontalAlign="Center" Wrap="False" Width="220px" VerticalAlign="Top" />
                                </telerik:GridDateTimeColumn>
                                <telerik:GridBoundColumn DataField="Cust_Serv_Name" UniqueName="Cust_Serv_Name" FilterControlAltText="Filter Cust_serv_Name column"
                                    HeaderText="Cust Serv Name" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                    AllowFiltering="true" SortExpression="Cust_Serv_Name" CurrentFilterFunction="StartsWith">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="115px"
                                        Wrap="False" />
                                    <ItemStyle Wrap="False" Width="115px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Group_Name" FilterControlAltText="Filter Group_Name column"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" AllowFiltering="true" SortExpression="Group_Name"
                                    HeaderText="Group Name" CurrentFilterFunction="StartsWith" UniqueName="Group_Name">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="250px" />
                                    <ItemStyle Wrap="False" Width="250px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <table id="tblEdit" runat="server" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwGrpCustServPrio" runat="server" Modal="true" VisibleOnPageLoad="false"
                        Behaviors="Move,Close" Width="520px" Height="180px" KeepInScreenBounds="true"
                        VisibleStatusbar="false" OnClientClose="rwGrpCustServPrio_OnClientClose">
                        <ContentTemplate>
                            <table>
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td valign="top" width="70px">
                                                    <asp:Label ID="lblResolver" runat="server" Text="Resolver" Width="70px"></asp:Label>
                                                </td>
                                                <td valign="top" width="180px">
                                                    <telerik:RadComboBox ID="rcbResolver" runat="server" SkinID="NoBold" HighlightTemplatedItems="true"
                                                        Width="140px" Height="200px" DropDownWidth="450px" AppendDataBoundItems="true"
                                                        EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientDropDownOpening="rcbResolver_OnClientDropDownOpening"
                                                        OnClientItemsRequesting="rcbResolver_OnClientItemsRequesting" OnClientKeyPressing="rcbCombox_OnClientKeyPressing"
                                                        OnClientItemsRequested="rcbResolver_OnClientItemRequested" Filter="StartsWith"
                                                        TabIndex="1" ChangeTextOnKeyBoardNavigation="true">
                                                        <HeaderTemplate>
                                                            <table width="420px" cellspacing="0" cellpadding="0">
                                                                <tr>
                                                                    <td style="width: 120px;" align="left" valign="top">
                                                                        <asp:Label ID="lblUsername" runat="server" Text="Username" Width="70px"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 150px;" align="left" valign="top">
                                                                        <asp:Label ID="lblLastname" runat="server" Text="Last Name" Width="70px"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 150px" align="left" valign="top">
                                                                        <asp:Label ID="lblFirstname" runat="server" Text="First Name" Width="70px"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                         <table width="420px" cellspacing="0" cellpadding="0">
                                                           <tr>
                                                           <td valign="top" style="width: 120px" >
                                                                     #= Text #
                                                           </td>
                                                           <td  style="width: 150px; vertical-align:top" >
                                                                     #= Attributes.lastname #
                                                           </td>
                                                           <td  style="width: 150px; vertical-align:top">
                                                                     #= Attributes.firstname #
                                                           </td>                                 
                                                         </tr>
                                                        </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="GroupCustomerServicePriority.aspx" Method="GetResolver">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblrfvResolver" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvResolver" runat="server" ControlToValidate="rcbResolver"
                                                        Display="Dynamic" ForeColor="Red" ValidationGroup="vgGrpCusSerPriority">
                                                    </asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top" align="left" width="60px">
                                                    <asp:Label ID="lblStatus" runat="server" Text="Status" />
                                                </td>
                                                <td valign="top" width="180px">
                                                    <telerik:RadComboBox ID="rcbStatus" runat="server" HighlightTemplatedItems="true"
                                                        EnableLoadOnDemand="true" Width="140px" Filter="StartsWith" MarkFirstMatch="true"
                                                        OnClientKeyPressing="rcbCombox_OnClientKeyPressing" TabIndex="2">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="INITIATED" Value="INITIATED" />
                                                            <telerik:RadComboBoxItem Text="RESOLVED" Value="RESOLVED" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblrfvStatus" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvStatus" runat="server" ControlToValidate="rcbStatus"
                                                        Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Status"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td valign="top" width="70px">
                                                    <asp:Label ID="lblResolverComment" runat="server" Text="Resolver Comment" Width="70px" />
                                                </td>
                                                <td valign="top" width="140px">
                                                    <telerik:RadTextBox ID="rtbResolverComment" TabIndex="3" runat="server" TextMode="MultiLine"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Style="text-transform: uppercase" Width="390px" MaxLength="4000">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                                <tr>
                                </tr>
                                <tr>
                                    <td>
                                        <table align="center">
                                            <tr>
                                                <td colspan="4" align="center" valign="top">
                                                    <telerik:RadButton ID="rbSave" runat="server" Text="Save" TabIndex="4" AutoPostBack="false"
                                                        CausesValidation="true" ToolTip="Save" OnClientClicking="rbSave_OnClientClicking">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" TabIndex="5" AutoPostBack="false"
                                                        ToolTip="Cancel" OnClientClicked="rbCancel_OnClientClicked">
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
        <telerik:RadWindow ID="rwShowMessage" runat="server" VisibleStatusbar="false" Title="Resolver Comment"
            KeepInScreenBounds="true" Behaviors="Close,Move" Modal="true" Height="150px"
            Width="750px">
            <ContentTemplate>
                <table id="tblDispMessage" runat="server" width="750px">
                    <tr>
                        <td id="Td1" runat="server" width="750px">
                            <asp:Label ID="lblMessage" runat="server" SkinID="NoBold" Height="150px" Width="750px"></asp:Label>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
