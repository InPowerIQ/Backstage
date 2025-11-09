<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ConsolidatedBillingQuery.aspx.vb"
    Inherits="Enroll_ConsolidatedBillingQuery" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmConsolBillQuery" runat="server">
    <telerik:RadScriptManager ID="rsmConsol" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCBQuery" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbConsolBillQuery" runat="server">
        <script type="text/javascript" language="javascript">
            var alertFlag = "YES";
            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

            function pageLoad() {
                if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                    BindEmptyConsBillQuery();
                    var rgConsBillQuery = $find("<%= rgConsBillQuery.ClientID %>");
                    rgConsBillQuery.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgConsBillQuery.get_element(), "LnkcbClearFilter").style.display = "none";
                }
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

            function BindEmptyConsBillQuery() {
                var rgConsBillQuery = $find("<%= rgConsBillQuery.ClientID %>").get_masterTableView();
                rgConsBillQuery.clearSelectedItems();
                rgConsBillQuery.set_virtualItemCount(0);
                rgConsBillQuery.set_dataSource(new Array());
                rgConsBillQuery.dataBind();
                rgConsBillQuery_OnGridCreated($find("<%= rgConsBillQuery.ClientID %>"), '');
            }

            function rgConsBillQuery_OnRowDataBound(sender, args) {
                var cbCobra = args.get_item().findElement("cbCobra");
                if (cbCobra != null) {
                    if (args.get_dataItem()["cobra_flag"] == "Y")
                        cbCobra.checked = true;
                    else
                        cbCobra.checked = false;
                }
            }

            function rgConsBillQuery_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    BindConsBillQuery();
                }
            }

            function BindConsBillQuery() {
                if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                    alert("Please select Group");
                }
                if (document.getElementById("<%= hfGrpID.ClientID %>").value != "" && document.getElementById("<%= hfBilldate.ClientID %>").value != "") {
                    $find("<%= ralpCBQuery.ClientID %>").show("<%= tblConsolBillQuery.ClientID %>");
                    PageMethods.GetConsBillQuery(document.getElementById("<%= hfGrpID.ClientID %>").value, document.getElementById("<%= hfBilldate.ClientID %>").value, $find("<%= rgConsBillQuery.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgConsBillQuery.ClientID %>").get_masterTableView().get_pageSize(), $find("<%= rgConsBillQuery.ClientID %>").get_masterTableView().get_sortExpressions().toString(), $find("<%= rgConsBillQuery.ClientID %>").get_masterTableView().get_filterExpressions().toList(), GetConsBillQuerySuccess, GetConsBillQueryFailure);
                }
                else {
                    BindEmptyConsBillQuery();
                }

                return false;
            }

            function GetConsBillQuerySuccess(result) {
                var rgConsBillQuery = $find("<%= rgConsBillQuery.ClientID %>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgConsBillQuery.set_virtualItemCount(result[0].RowCount);
                        rgConsBillQuery.set_dataSource(result);
                        rgConsBillQuery.dataBind();
                        rgConsBillQuery_OnGridCreated($find("<%= rgConsBillQuery.ClientID %>"), '');
                        rgConsBillQuery.selectItem(rgConsBillQuery.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyConsBillQuery();
                }
                $find("<%= ralpCBQuery.ClientID %>").hide("<%= tblConsolBillQuery.ClientID %>");
                return false;
            }

            function GetConsBillQueryFailure(result) {
                $find("<%= ralpCBQuery.ClientID %>").hide("<%= tblConsolBillQuery.ClientID %>");
                alert(result.get_message());
            }

            function LnkcbShowFilter_OnClientClick(sender, args) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgConsBillQuery.ClientID%>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgConsBillQuery.ClientID%>").get_element(), "LnkcbClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgConsBillQuery.ClientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgConsBillQuery.ClientID%>").get_element(), "LnkcbClearFilter").style.display = "none";
                    ClearFilterGroups();
                }
                return false;
            }

            function LnkcbClearFilter_OnClientClick(sender) {
                ClearFilterGroups();
                return false;
            }

            function ClearFilterGroups() {
                var rgConsBillQuery = $find("<%= rgConsBillQuery.ClientID%>");
                var filterRow = $telerik.$(rgConsBillQuery.get_element()).find(".rgFilterRow");
                var carrier = $telerik.findElement(filterRow[0], "carrier");
                var plan_type = $telerik.findElement(filterRow[0], "plan_type");
                var last_name = $telerik.findElement(filterRow[0], "last_name");
                var first_name = $telerik.findElement(filterRow[0], "first_name");
                var billed_amt = $telerik.findElement(filterRow[0], "billed_amt");
                var received_amt = $telerik.findElement(filterRow[0], "received_amt");
                var coverage = $telerik.findElement(filterRow[0], "coverage");
                var bill_num = $telerik.findElement(filterRow[0], "bill_num");
                var rcbCobraFlag = $telerik.findControl(filterRow[0], "rcbCobraFlag");
                var bill_date = $telerik.findElement(filterRow[0], "bill_date");
                var fid_ssn = $telerik.findElement(filterRow[0], "fid_ssn");
                var member_id = $telerik.findElement(filterRow[0], "member_id");
                var division = $telerik.findElement(filterRow[0], "division");
                var pln_num = $telerik.findElement(filterRow[0], "pln_num");
                var pln_desc = $telerik.findElement(filterRow[0], "pln_desc");
                var grp_num = $telerik.findElement(filterRow[0], "grp_num");
                var grp_name = $telerik.findElement(filterRow[0], "grp_name");
                var rate_schedule_type = $telerik.findElement(filterRow[0], "rate_schedule_type");
                var policy_number = $telerik.findElement(filterRow[0], "policy_number");

                rgConsBillQuery.get_masterTableView().get_filterExpressions().clear();

                if (carrier.value != "" || plan_type.value != "" || last_name.value != "" || first_name.value != "" || billed_amt.value != "" || received_amt.value != "" || coverage.value != "" || bill_num.value != "" || rcbCobraFlag.get_value != "All" || bill_date.value != "" || fid_ssn.value != "" || member_id.value != "" || division.value != "" || pln_num.value != "" || pln_desc.value != "" || grp_num.value != "" || grp_name.value != "" || rate_schedule_type.value != "" || policy_number.value != "") {
                    if (document.getElementById("<%= hfGrpID.ClientID %>").value != "") {
                        BindConsBillQuery();
                    }
                }
                carrier.value = "";
                plan_type.value = "";
                last_name.value = "";
                first_name.value = "";
                billed_amt.value = "";
                received_amt.value = "";
                coverage.value = "";
                bill_num.value = "";
                bill_date.value = "";
                fid_ssn.value = "";
                member_id.value = "";
                division.value = "";
                pln_num.value = "";
                pln_desc.value = "";
                grp_num.value = "";
                grp_name.value = "";
                rate_schedule_type.value = "";
                policy_number.value = "";
                if (rcbCobraFlag.get_value() != "All") {
                    rcbCobraFlag.findItemByText("All").select();
                }
            }

            function imgRefresh_OnClientClick(sender, args) {
                if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                    BindEmptyConsBillQuery();
                }
                else {
                    BindConsBillQuery();
                }
                return false;
            }

            function imgbtnFind_OnClientClick(sender, args) {
                ucSearchGroup("", "N");
                return false;
            }

            function rcbGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["grpUniversity"] = "N";
                args.get_context()["Corporate"] = "N";
            }

            function rcbcombobox_OnClientItemsRequested(sender, args) {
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
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                    $find("<%= rtbGrpNum.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    getDate();
                }
            }

            function rdpBillDate_OnValueChanged(sender, args) {
                if (sender.get_selectedDate() != null) {
                    document.getElementById("<%= hfBilldate.ClientID %>").value = sender.get_selectedDate().format("dd-MMM-yyyy");
                    BindConsBillQuery();
                }
                return false;
            }

            function rcbGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    document.getElementById("<%= hfBilldate.ClientID %>").value = "";
                    $find("<%= rtbGrpNum.ClientID %>").set_value("");
                    $find("<%=rdpBillDate.ClientID %>").set_selectedDate(null);
                    BindEmptyConsBillQuery();
                }
            }

            function ucSearchGroupResult(grp_num, grp_id, aca_rep_basis, grp_name) {
                $find("<%= rtbGrpNum.ClientID %>").set_value(grp_name);
                document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                $find("<%= rcbGroup.ClientID %>").set_value(grp_id);
                $find("<%= rcbGroup.ClientID %>").set_text(grp_num);
                getDate();
                BindConsBillQuery();
            }

            function getDate() {
                wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                    var billdate = new Date(retDate.getFullYear(), retDate.getMonth() - 1, 1);
                    $telerik.findControl(document, "rdpBillDate").set_selectedDate(new Date(billdate));
                    document.getElementById("<%= hfBilldate.ClientID %>").value = billdate.format("dd-MMM-yyyy");
                }, function GetServerCurrentDateFailure(retVal) {
                    alert(retVal.get_message());
                });
            }

            function rgConsBillQuery_OnGridCreated(sender, args) {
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
                var decideHt = browserWinHeight - 270;
                if (decideHt < 50)
                    decideHt = 50;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = decideHt + "px";
                }
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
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

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblConsolBillQuery" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table width="100%">
                        <tr>
                            <td colspan="4">
                                <UC:ucSearchGroup ID="SearchGroupGrid" runat="server" />
                                <asp:HiddenField ID="hfGrpID" runat="server" />
                                <asp:HiddenField ID="hfBilldate" runat="server" />
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                                <table width="640px">
                                    <tr>
                                        <td align="left" style="width: 40px">
                                        </td>
                                        <td align="left" style="width: 150px">
                                            <asp:Label ID="lblHdrGroup" runat="server" Text="Group Num"></asp:Label>
                                        </td>
                                        <td align="left" style="width: 280px">
                                            <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
                                        </td>
                                        <td align="left" style="width: 120px">
                                            <asp:Label ID="lblBillDate" runat="server" Text="Bill Date"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                                <table width="640px">
                                    <tr>
                                        <td style="width: 40px">
                                            <asp:ImageButton ID="imgFindbtn" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Group" Width="20px" Height="20px" OnClientClick="return imgbtnFind_OnClientClick(this);" />
                                        </td>
                                        <td align="left" style="width: 150px">
                                            <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                                TabIndex="1" Width="150px" DropDownWidth="400px" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                                                OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                OnClientItemsRequested="rcbcombobox_OnClientItemsRequested" EnableTextSelection="true"
                                                OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" AutoPostBack="false"
                                                EnableLoadOnDemand="true" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                                Filter="StartsWith">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                                <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblGroupName" runat="server" Text="Name">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                                           <table >
                                                                            <tr>
                                                                                <td align="left" style="width: 80px;">
                                                                                   #= Text #
                                                                                </td>
                                                                                <td align="left" >
                                                                                    #= Attributes.name #     
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td align="left" style="width: 280px">
                                            <telerik:RadTextBox ID="rtbGrpNum" runat="server" ReadOnly="true" Width="280px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td align="left" style="width: 100px">
                                            <telerik:RadDatePicker ID="rdpBillDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                Width="100px">
                                                <DateInput ID="diBillDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                                    <ClientEvents OnValueChanged="rdpBillDate_OnValueChanged" OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblErrBillDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 40px">
                                        </td>
                                        <td align="left" style="width: 150px">
                                        </td>
                                        <td align="left" style="width: 280px">
                                        </td>
                                        <td align="left" style="width: 120px">
                                            <asp:RequiredFieldValidator ID="rfvBillDate" runat="server" ForeColor="Red" ControlToValidate="rdpBillDate"
                                                ErrorMessage="Please select Bill Date" ValidationGroup="vgCBQuery"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table id="tblConsBillQuery" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgConsBillQuery" runat="server" AllowSorting="true" GridLines="None"
                                    GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                                    Width="100%" PageSize="100" AllowPaging="True" PagerStyle-AlwaysVisible="true">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgConsBillQuery_OnGridCreated" OnCommand="rgConsBillQuery_OnCommand"
                                            OnRowDataBound="rgConsBillQuery_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                        <CommandItemTemplate>
                                            <table id="tblcmd" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px; white-space: nowrap">
                                                        <asp:Label ID="lblBillDetails" runat="server" Text="Bill Details" SkinID="NoBold"></asp:Label>
                                                    </td>
                                                    <td>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="LnkcbClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return LnkcbClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="LnkcbShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return LnkcbShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="carrier" HeaderText="Carrier" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" UniqueName="carrier" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" DataType="System.String" HeaderStyle-Font-Bold="true"
                                                FilterControlWidth="70%" FilterControlAltText="Filter carrier column" SortExpression="carrier"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="plan_type" HeaderText="Plan Type" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" UniqueName="plan_type" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" DataType="System.String" HeaderStyle-Font-Bold="true"
                                                FilterControlWidth="70%" FilterControlAltText="Filter plan_type column" SortExpression="plan_type"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="last_name" HeaderText="Last Name" HeaderStyle-Width="150px"
                                                ItemStyle-Width="150px" UniqueName="last_name" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" DataType="System.String" HeaderStyle-Font-Bold="true"
                                                FilterControlWidth="80%" FilterControlAltText="Filter last_name column" SortExpression="last_name"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="first_name" HeaderText="First Name" HeaderStyle-Width="150px"
                                                ItemStyle-Width="150px" UniqueName="first_name" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" DataType="System.String" HeaderStyle-Font-Bold="true"
                                                FilterControlWidth="80%" FilterControlAltText="Filter first_name column" SortExpression="first_name"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="billed_amt" HeaderText="Billed Amt" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" UniqueName="billed_amt" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Right" FilterControlAltText="Filter billed_amt column"
                                                HeaderStyle-Font-Bold="true" DataType="System.Decimal" DataFormatString="{0:n2}"
                                                FilterControlWidth="70%" SortExpression="billed_amt" AutoPostBackOnFilter="true"
                                                CurrentFilterFunction="EqualTo" ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="received_amt" HeaderText="Received Amt" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" UniqueName="received_amt" DataType="System.Decimal" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Right" HeaderStyle-Font-Bold="true" DataFormatString="{0:n2}"
                                                FilterControlWidth="70%" FilterControlAltText="Filter received_amt column" SortExpression="received_amt"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" ItemStyle-Wrap="false"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="coverage" HeaderText="Coverage" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" UniqueName="coverage" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" DataType="System.String" HeaderStyle-Font-Bold="true"
                                                FilterControlWidth="70%" FilterControlAltText="Filter coverage column" SortExpression="coverage"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="bill_num" HeaderText="Bill Num" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" UniqueName="bill_num" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" DataType="System.String" HeaderStyle-Font-Bold="true"
                                                FilterControlWidth="70%" FilterControlAltText="Filter bill_num column" SortExpression="bill_num"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="cobra_flag" HeaderText="Cobra?" HeaderStyle-Width="80px"
                                                ItemStyle-Width="80px" UniqueName="cobra_flag" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Center" DataType="System.String" HeaderStyle-Font-Bold="true"
                                                FilterControlWidth="56%" FilterControlAltText="Filter cobra_flag column" SortExpression="cobra_flag"
                                                AllowFiltering="true" ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Top">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbCobraFlag" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                                        SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("cobra_flag").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbCobraFlag_OnClientSelectedIndexChanged" Width="50px"
                                                        MarkFirstMatch="true" Filter="StartsWith">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbCobraFlag" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbCobraFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All") {
                                                                    tableView.filter("cobra_flag", args.get_item().get_value(), "NoFilter");
                                                                }
                                                                else {
                                                                    tableView.filter("cobra_flag", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbCobra" runat="server" Enabled="false" />
                                                </ItemTemplate>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridDateTimeColumn DataField="bill_date" HeaderText="Bill Date" DataFormatString="{0:MM-dd-yyyy}"
                                                FilterControlWidth="75%" HeaderStyle-Width="120px" DataType="System.DateTime"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                SortExpression="bill_date" FilterDateFormat="MM-dd-yyyy" UniqueName="bill_date"
                                                ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="150px"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                ItemStyle-Wrap="false">
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="fid_ssn" HeaderText="Fid Ssn" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" UniqueName="fid_ssn" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" DataType="System.String" HeaderStyle-Font-Bold="true"
                                                FilterControlWidth="70%" FilterControlAltText="Filter fid_ssn column" SortExpression="fid_ssn"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                             <telerik:GridBoundColumn DataField="member_id" HeaderText="Member ID" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" UniqueName="member_id" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" DataType="System.String" HeaderStyle-Font-Bold="true"
                                                FilterControlWidth="70%" FilterControlAltText="Filter member_id column" SortExpression="member_id"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="division" HeaderText="Division" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" UniqueName="division" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" DataType="System.String" HeaderStyle-Font-Bold="true"
                                                FilterControlWidth="70%" FilterControlAltText="Filter division column" SortExpression="division"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="pln_num" HeaderText="Pln Num" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" UniqueName="pln_num" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" DataType="System.String" HeaderStyle-Font-Bold="true"
                                                FilterControlWidth="70%" FilterControlAltText="Filter pln_num column" SortExpression="pln_num"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="pln_desc" HeaderText="Pln Desc" HeaderStyle-Width="250px"
                                                ItemStyle-Width="250px" UniqueName="pln_desc" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" DataType="System.String" HeaderStyle-Font-Bold="true"
                                                FilterControlWidth="90%" FilterControlAltText="Filter pln_desc column" SortExpression="pln_desc"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="grp_num" HeaderText="Grp Num" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" UniqueName="grp_num" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" DataType="System.String" HeaderStyle-Font-Bold="true"
                                                FilterControlWidth="70%" FilterControlAltText="Filter grp_num column" SortExpression="grp_num"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="grp_name" HeaderText="Group Name" HeaderStyle-Width="250px"
                                                ItemStyle-Width="250px" UniqueName="grp_name" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" DataType="System.String" HeaderStyle-Font-Bold="true"
                                                FilterControlWidth="90%" FilterControlAltText="Filter grp_name column" SortExpression="grp_name"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="rate_schedule_type" HeaderText="Rate Type" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" UniqueName="rate_schedule_type" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" DataType="System.String" HeaderStyle-Font-Bold="true"
                                                FilterControlWidth="70%" FilterControlAltText="Filter rate_schedule_type column"
                                                SortExpression="rate_schedule_type" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="policy_number" HeaderText="Policy Num" HeaderStyle-Width="130px"
                                                ItemStyle-Width="130px" UniqueName="policy_number" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" DataType="System.String" HeaderStyle-Font-Bold="true"
                                                FilterControlWidth="70%" FilterControlAltText="Filter policy_number column" SortExpression="policy_number"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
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
