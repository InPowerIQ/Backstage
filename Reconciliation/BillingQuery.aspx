<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BillingQuery.aspx.vb" Inherits="Reconciliation_BillingQuery" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmBillingQuery" runat="server">
    <telerik:RadScriptManager ID="rsmBillingQuery" runat="server" EnablePageMethods ="true" >
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpBillingQuery" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbReinsAdjust" runat="server">
            <script type="text/javascript" language="javascript">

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
                    
                    if ($telerik.findElement($find("<%= rgGroupDetails.ClientID%>").get_element(), "lnkGroupFilter").innerHTML == "Hide Filter") {
                        $telerik.findElement($find("<%= rgGroupDetails.ClientID%>").get_element(), "lnkGroupFilter").click();
                        BindEmptyGroupDetail();
                    }
                    if ($telerik.findElement($find("<%= rgBillDetails.ClientID%>").get_element(), "lnkBillFilter").innerHTML == "Hide Filter") {
                        $telerik.findElement($find("<%= rgBillDetails.ClientID%>").get_element(), "lnkBillFilter").click();
                        BindEmptyBillDetails();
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rcbGrp_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_value(); ;
                        BindGroupDetails();
                    }
                }

                function rcbGrp_OnclientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupId.ClientID%>").value = "";
                        BindEmptyGroupDetail();
                        BindEmptyBillDetails();
                    }
                }

                function radGrid_OnGridCreated(sender, args) {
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
                    browserWinHeight = (browserWinHeight - 320);

                    var scrollArea = sender.GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.52;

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
                }

                // GroupDetails Start

                function rgGroupDetails_OnRowDataBound(sender, args) {
                    var CobraFlag = args.get_dataItem()["CobraFlag"];
                    var cbcobra = args.get_item().findElement("cbcobra");
                    if (cbcobra != null) {
                        if (CobraFlag == "Y") {
                            cbcobra.checked = true;
                        }
                        else {
                            cbcobra.checked = false;
                        }
                    }
                }

                function rgGroupDetails_OnRowSelected(sender, args) {
                    BindBillDetails();
                }

                function rgGroupDetails_OnCommand(sender, args) {
                    args.set_cancel(true);

                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            BindEmptyGroupDetail();
                        }
                        else {
                            BindGroupDetails();
                        }
                    }
                }

                function BindGroupDetails(sender, args) {
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value != "") {
                        $find("<%= ralpBillingQuery.ClientID %>").show("<%= tblBillingQuery.ClientID %>");
                        var rgGroupDetails = $find("<%= rgGroupDetails.ClientID %>").get_masterTableView();
                        PageMethods.GetGroupDetails(document.getElementById("<%= hfGroupId.ClientID %>").value,
                                                rgGroupDetails.get_currentPageIndex(),rgGroupDetails.get_pageSize(),rgGroupDetails.get_filterExpressions().toString(),
                                                rgGroupDetails.get_sortExpressions().toString(),rgGroupDetails.get_filterExpressions().toList(),
                                                GetGroupDetailSuccess, GetGroupDetailFailure);
                        return false;
                    }
                }

                function GetGroupDetailSuccess(result) {
                    var rgGroupDetails = $find("<%= rgGroupDetails.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgGroupDetails.set_virtualItemCount(result[0].RowCount);
                            rgGroupDetails.set_dataSource(result);
                            rgGroupDetails.clearSelectedItems();
                            rgGroupDetails.dataBind();
                            radGrid_OnGridCreated($find("<%= rgGroupDetails.ClientID %>"), '');
                            if (rgGroupDetails.get_selectedItems().length == 0)
                                rgGroupDetails.selectItem(rgGroupDetails.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyGroupDetail();
                        BindEmptyBillDetails();
                        $find("<%= ralpBillingQuery.ClientID %>").hide("<%= tblBillingQuery.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpBillingQuery.ClientID %>").hide("<%= tblBillingQuery.ClientID %>");
                }

                function GetGroupDetailFailure(result) {
                    $find("<%= ralpBillingQuery.ClientID %>").hide("<%= tblBillingQuery.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyGroupDetail() {
                    var rgGroupDetails = $find("<%= rgGroupDetails.ClientID %>").get_masterTableView();
                    rgGroupDetails.clearSelectedItems();
                    rgGroupDetails.set_virtualItemCount(0);
                    rgGroupDetails.set_dataSource(new Array());
                    rgGroupDetails.dataBind();
                    radGrid_OnGridCreated($find("<%= rgGroupDetails.ClientID %>"), '');
                }

                function lnkGroupFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgGroupDetails.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgGroupDetails.ClientID%>").get_element(), "lnkGroupClearFilter").style.display = "";
                        radGrid_OnGridCreated($find("<%= rgGroupDetails.ClientID%>"), '');

                    }
                    else {
                        $find("<%= rgGroupDetails.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgGroupDetails.ClientID%>").get_element(), "lnkGroupClearFilter").style.display = "none";
                        ClearFilterGroups();
                    }
                    return false;
                }

                function lnkGroupClearFilter_OnClientClick(sender) {
                    ClearFilterGroups();
                    return false;
                }

                function ClearFilterGroups(sender, args) {
                    var rgGroupDetails = $find("<%= rgGroupDetails.ClientID%>");
                    var filterRow = $telerik.$(rgGroupDetails.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "Grpnum").value = "";
                    $telerik.findElement(filterRow[0], "Partyname").value = "";
                    $telerik.findElement(filterRow[0], "Firstname").value = "";
                    $telerik.findElement(filterRow[0], "FidSSN").value = "";
                    $telerik.findElement(filterRow[0], "AnnualSalary").value = "";
                    $telerik.findElement(filterRow[0], "Name").value = "";
                    $telerik.findElement(filterRow[0], "HireDate").value = "";
                    $telerik.findElement(filterRow[0], "TerminationDate").value = "";
                    $telerik.findControl(filterRow[0], "rcbcobra_flag").set_text("All");

                    rgGroupDetails.get_masterTableView().get_filterExpressions().clear();
                                        
                    BindGroupDetails();
                }

                function imgRefresh_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "")
                        BindEmptyGroupDetail();
                    else
                        BindGroupDetails();
                    return false;
                }

                // GroupDetails End

                // BillDetails Start

                function rgBillDetails_OnCommand(sender, args) {
                    args.set_cancel(true);

                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if ($find("<%= rgGroupDetails.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            BindEmptyBillDetails();
                        }
                        else {
                            BindBillDetails();
                        }
                    }
                }

                function BindBillDetails() {
                    if ($find("<%= rgGroupDetails.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        $find("<%= ralpBillingQuery.ClientID %>").show("<%= tblBillingQuery.ClientID %>");
                        var rgBillDetails = $find("<%= rgBillDetails.ClientID %>").get_masterTableView()
                        var GrpInsId = $find("<%= rgGroupDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_ins_id");
                        PageMethods.GetBillDetails(GrpInsId, rgBillDetails.get_currentPageIndex(),
                                                rgBillDetails.get_pageSize(),rgBillDetails.get_filterExpressions().toString(),rgBillDetails.get_sortExpressions().toString(),
                                                rgBillDetails.get_filterExpressions().toList(),GetBillDetailsSuccess, GetBillDetailFailure);
                        return false;
                    }
                }

                function GetBillDetailsSuccess(result) {
                    var rgBillDetails = $find("<%= rgBillDetails.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgBillDetails.set_virtualItemCount(result[0].RowCount);
                            rgBillDetails.set_dataSource(result);
                            rgBillDetails.clearSelectedItems();
                            rgBillDetails.dataBind();
                            radGrid_OnGridCreated($find("<%= rgBillDetails.ClientID %>"), '');
                            if (rgBillDetails.get_selectedItems().length == 0)
                                rgBillDetails.selectItem(rgBillDetails.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyBillDetails();
                        $find("<%= ralpBillingQuery.ClientID %>").hide("<%= tblBillingQuery.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpBillingQuery.ClientID %>").hide("<%= tblBillingQuery.ClientID %>");
                }

                function GetBillDetailFailure(result) {
                    $find("<%= ralpBillingQuery.ClientID %>").hide("<%= tblBillingQuery.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyBillDetails() {
                    var rgBillDetails = $find("<%= rgBillDetails.ClientID %>").get_masterTableView();
                    rgBillDetails.clearSelectedItems();
                    rgBillDetails.set_virtualItemCount(0);
                    rgBillDetails.set_dataSource(new Array());
                    rgBillDetails.dataBind();
                    radGrid_OnGridCreated($find("<%= rgBillDetails.ClientID %>"), '');
                }

                function lnkBillFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgBillDetails.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgBillDetails.ClientID%>").get_element(), "lnkBillClearFilter").style.display = "";
                        radGrid_OnGridCreated($find("<%= rgBillDetails.ClientID%>"), '');

                    }
                    else {
                        $find("<%= rgBillDetails.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgBillDetails.ClientID%>").get_element(), "lnkBillClearFilter").style.display = "none";
                        ClearFilterBillDetails();
                    }
                    return false;
                }

                function lnkBillClearFilter_OnClientClick(sender) {                    
                    ClearFilterBillDetails();
                    return false;
                }

                function ClearFilterBillDetails() {
                    var rgBillDetails = $find("<%= rgBillDetails.ClientID%>");
                    var filterRow = $telerik.$(rgBillDetails.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "pty_num").value = "";
                    $telerik.findElement(filterRow[0], "ecs_bill_date").value = "";
                    $telerik.findElement(filterRow[0], "bill_no").value = "";
                    $telerik.findElement(filterRow[0], "bill_type").value = "";
                    $telerik.findElement(filterRow[0], "bill_amount").value = "";
                    $telerik.findElement(filterRow[0], "bill_volume").value = "";
                    $telerik.findElement(filterRow[0], "cvg_typ_code").value = "";
                    $telerik.findElement(filterRow[0], "fee_code").value = "";
                    $telerik.findElement(filterRow[0], "period_start_dt").value = "";
                    $telerik.findElement(filterRow[0], "period_end_dt").value = "";
                    $telerik.findElement(filterRow[0], "bill_status").value = "";
                    $telerik.findElement(filterRow[0], "ptyname").value = "";
                    rgBillDetails.get_masterTableView().get_filterExpressions().clear();                    
                    BindBillDetails();                   
                }

                function imgBillDetailRefresh_OnClientClick(sender, args) {
                    var rgGroupDetails = $find("<%= rgGroupDetails.ClientID %>").get_masterTableView();
                    if (rgGroupDetails.get_selectedItems().length == 0) {
                        BindEmptyBillDetails();
                    }
                    else {
                        BindBillDetails();
                    }
                    return false;
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblBillingQuery" width="100%" runat="server" cellpadding="5" style="table-layout: fixed">
            <tr>
                <td>
                    <table width="60%" runat="server">
                        <tr>
                            <td valign="top" style="width: 50px;">
                                <asp:Label ID="lblGrpNum" runat="server" Text="Group : "></asp:Label>
                            </td>
                            <td valign="top">
                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td valign="top" style="width: 50px;">
                                <asp:Label ID="lblname" runat="server" Text="Name :"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="320px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgGroupDetails" runat="server" AllowPaging="true"
                        PagerStyle-AlwaysVisible="true" Width="100%" AllowSorting="true" AllowFilteringByColumn="true"
                        PageSize="100">
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling UseStaticHeaders="true" AllowScroll="true" ScrollHeight="100px" FrozenColumnsCount="3" />
                            <ClientEvents OnGridCreated="radGrid_OnGridCreated" OnCommand = "rgGroupDetails_OnCommand" 
                            OnRowDataBound="rgGroupDetails_OnRowDataBound" OnRowSelected ="rgGroupDetails_OnRowSelected"/>
                        </ClientSettings>
                        <GroupingSettings CaseSensitive="false" />
                        <MasterTableView ClientDataKeyNames ="grp_ins_id" AutoGenerateColumns="false"
                            CommandItemDisplay="Top" CommandItemSettings-AddNewRecordText="" AllowMultiColumnSorting="true"
                            Width="100%">
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td align="right" style="white-space: nowrap; width: 100%">
                                            <asp:LinkButton ID="lnkGroupClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter" 
                                            OnClientClick = "return lnkGroupClearFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkGroupFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter" 
                                            OnClientClick = "return lnkGroupFilter_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick ="return imgRefresh_OnClientClick(this);"/>
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <NoRecordsTemplate>
                                <div style="text-align: left">
                                    No Records to display
                                </div>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="Grpnum" HeaderText="Group" UniqueName="Grpnum"
                                     FilterControlAltText="Filter Grpnum column" AutoPostBackOnFilter="true"
                                    FilterControlWidth="60%" CurrentFilterFunction="StartsWith" SortExpression="Grpnum"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-Wrap="false" ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="100px"
                                    ItemStyle-Width="100px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Partyname" HeaderText="Name" UniqueName="Partyname"
                                    FilterControlAltText="Filter Partyname column" AutoPostBackOnFilter="true"
                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" SortExpression="Partyname"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-Wrap="false" ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="150px"
                                    ItemStyle-Width="150px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Firstname" HeaderText="First Name" UniqueName="Firstname"
                                    FilterControlAltText="Filter Firstname column" AutoPostBackOnFilter="true"
                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" SortExpression="Firstname"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-Wrap="false" ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="150px"
                                    ItemStyle-Width="150px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="FidSSN" HeaderText="SSN" UniqueName="FidSSN"
                                    FilterControlAltText="Filter FidSSN column" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" SortExpression="FidSSN"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-Wrap="false" ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="80px"
                                    ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="AnnualSalary" HeaderText="Salary" UniqueName="AnnualSalary"
                                    FilterControlAltText="Filter AnnualSalary column" AutoPostBackOnFilter="true"
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" SortExpression="AnnualSalary"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-Wrap="false" ItemStyle-HorizontalAlign="right" HeaderStyle-Width="80px"
                                    DataFormatString="{0:n2}" DataType="System.Decimal" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Name" HeaderText="Group Name" UniqueName="Name"
                                    FilterControlAltText="Filter Name column" AutoPostBackOnFilter="true"
                                    FilterControlWidth="85%" CurrentFilterFunction="StartsWith" SortExpression="Name"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-Wrap="false" ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="250px"
                                    ItemStyle-Width="200px">
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField ="HireDate" DataType ="System.DateTime"  FilterControlAltText ="Filter HireDate column"
                                 HeaderText ="Hire Date" SortExpression ="HireDate" UniqueName ="HireDate" CurrentFilterFunction ="EqualTo" PickerType ="None"
                                 FilterDateFormat ="MM-dd-yyyy" AutoPostBackOnFilter ="true" FilterControlWidth ="75%" DataFormatString="{0:MM-dd-yyyy}"
                                 EnableTimeIndependentFiltering ="true">
                                 <HeaderStyle Font-Bold ="true" HorizontalAlign ="Center" VerticalAlign ="Top" Width ="100px" Wrap ="false" />
                                 <ItemStyle HorizontalAlign ="Center" VerticalAlign ="Top" Width ="100px" Wrap ="false" />
                                 </telerik:GridDateTimeColumn>             
                                 <telerik:GridDateTimeColumn DataField ="TerminationDate" DataType ="System.DateTime"  FilterControlAltText ="Filter TerminationDate column"
                                 HeaderText ="Term Date" SortExpression ="TerminationDate" UniqueName ="TerminationDate" CurrentFilterFunction ="EqualTo" PickerType ="None"
                                 FilterDateFormat ="MM-dd-yyyy" AutoPostBackOnFilter ="true" FilterControlWidth ="75%"
                                 EnableTimeIndependentFiltering ="true">
                                 <HeaderStyle Font-Bold ="true" HorizontalAlign ="Center" VerticalAlign ="Top" Width ="100px" Wrap ="false" />
                                 <ItemStyle HorizontalAlign ="Center" VerticalAlign ="Top" Width ="100px" Wrap ="false" />
                                 </telerik:GridDateTimeColumn>                                                         
                                <telerik:GridTemplateColumn DataField="CobraFlag" HeaderText="Cobra?" UniqueName="CobraFlag"
                                    FilterControlAltText="Filter CobraFlag column" FilterControlWidth="70%" SortExpression="CobraFlag">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbcobra" runat="server" Enabled="false" />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbcobra_flag" runat="server" Width="50px" MarkFirstMatch ="true" HighlightTemplatedItems ="true" 
                                            OnClientSelectedIndexChanged="rcbcobra_flag_OnClientSelectedIndexChanged" AutoPostBack ="false" 
                                            SelectedValue='<%# TryCast(Container,GridItem).OwnertableView.GetColumn("CobraFlag").CurrentFilterValue %>'
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbcobra_flag" runat="server">
                                            <script type="text/javascript">
                                                function rcbcobra_flag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All") {
                                                        tableView.filter("CobraFlag", args.get_item().get_value(), "NoFilter");
                                                    }

                                                    else {
                                                        tableView.filter("CobraFlag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="50px" Font-Bold="true" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="center" Width="50px" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgBillDetails" runat="server"
                        PagerStyle-AlwaysVisible="true" Width="100%" AllowSorting="true" AllowPaging="true"
                        PageSize="100" AllowFilteringByColumn="true">
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling UseStaticHeaders="true" AllowScroll="true" ScrollHeight="100px" FrozenColumnsCount="4" />
                            <ClientEvents OnGridCreated="radGrid_OnGridCreated" OnCommand = "rgBillDetails_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" ClientDataKeyNames ="grp_ins_id"
                            CommandItemDisplay="Top" Width="100%" CommandItemSettings-AddNewRecordText="Billing Details">
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td align="left" style="white-space: nowrap; width: 100%">
                                            <asp:Label ID="lblBillingQuery" runat="server" Text="Billing Details"></asp:Label>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 100%">
                                            <asp:LinkButton ID="lnkBillClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                            OnClientClick = "return lnkBillClearFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkBillFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                            OnClientClick = "return lnkBillFilter_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgBillDetailRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" 
                                                OnClientClick ="return imgBillDetailRefresh_OnClientClick(this);"/>
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <NoRecordsTemplate>
                                <div style="text-align: left">
                                    No Records to display
                                </div>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="pty_num" HeaderText="Carrier" UniqueName="pty_num"
                                    FilterControlAltText="Filter pty_num column" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                    CurrentFilterFunction="StartsWith" SortExpression="pty_num" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField ="ecs_bill_date" DataType ="System.DateTime"  FilterControlAltText ="Filter ecs_bill_date column"
                                 HeaderText ="Ecs Bill Date" SortExpression ="ecs_bill_date" UniqueName ="ecs_bill_date" CurrentFilterFunction ="EqualTo" PickerType ="None"
                                 FilterDateFormat ="MM-dd-yyyy" AutoPostBackOnFilter ="true" FilterControlWidth ="80%"
                                 EnableTimeIndependentFiltering ="true">
                                 <HeaderStyle Font-Bold ="true" HorizontalAlign ="Center" VerticalAlign ="Top" Width ="100px" Wrap ="false" />
                                 <ItemStyle HorizontalAlign ="Center" VerticalAlign ="Top" Width ="100px" Wrap ="false" />
                                 </telerik:GridDateTimeColumn>                                 
                                <telerik:GridBoundColumn DataField="bill_no" HeaderText="Bill No" UniqueName="bill_no"
                                    FilterControlAltText="Filter bill_no column" AutoPostBackOnFilter="true" FilterControlWidth="65%"
                                    CurrentFilterFunction="EqualTo" SortExpression="bill_no" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                    ItemStyle-HorizontalAlign="Right" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="bill_type" HeaderText="Type" UniqueName="bill_type"
                                    FilterControlAltText="Filter bill_type column" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                    CurrentFilterFunction="StartsWith" SortExpression="bill_type" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="bill_amount" HeaderText="Bill Amount" UniqueName="bill_amount"
                                    FilterControlAltText="Filter bill_amount column" AutoPostBackOnFilter="true"
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" SortExpression="bill_amount"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-Wrap="false" ItemStyle-HorizontalAlign="right" HeaderStyle-Width="80px"
                                    ItemStyle-Width="80px" DataFormatString="{0:n2}" DataType="System.Decimal">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="bill_volume" HeaderText="Bill Volume" UniqueName="bill_volume"
                                    FilterControlAltText="Filter bill_volume column" AutoPostBackOnFilter="true"
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" SortExpression="bill_volume"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-Wrap="false" ItemStyle-HorizontalAlign="right" HeaderStyle-Width="80px"
                                    ItemStyle-Width="80px" DataFormatString="{0:n2}" DataType="System.Decimal">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="cvg_typ_code" HeaderText="Coverage" UniqueName="cvg_typ_code"
                                    FilterControlAltText="Filter cvg_typ_code column" AutoPostBackOnFilter="true"
                                    FilterControlWidth="60%" CurrentFilterFunction="StartsWith" SortExpression="cvg_typ_code"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-Wrap="false" ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="80px"
                                    ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="fee_code" HeaderText="Fee Type" UniqueName="fee_code"
                                    FilterControlAltText="Filter fee_code column" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                    CurrentFilterFunction="StartsWith" SortExpression="fee_code" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField ="period_start_dt" DataType ="System.DateTime"  FilterControlAltText ="Filter period_start_dt column"
                                 HeaderText ="Period Start Dt" SortExpression ="period_start_dt" UniqueName ="period_start_dt" CurrentFilterFunction ="EqualTo" PickerType ="None"
                                 FilterDateFormat ="MM-dd-yyyy" AutoPostBackOnFilter ="true" FilterControlWidth ="80%"
                                 EnableTimeIndependentFiltering ="true">
                                 <HeaderStyle Font-Bold ="true" HorizontalAlign ="Center" VerticalAlign ="Top" Width ="100px" Wrap ="false" />
                                 <ItemStyle HorizontalAlign ="Center" VerticalAlign ="Top" Width ="100px" Wrap ="false" />
                                 </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField ="period_end_dt" DataType ="System.DateTime"  FilterControlAltText ="Filter period_end_dt column"
                                 HeaderText ="Period End Dt" SortExpression ="period_end_dt" UniqueName ="period_end_dt" CurrentFilterFunction ="EqualTo" PickerType ="None"
                                 FilterDateFormat ="MM-dd-yyyy" AutoPostBackOnFilter ="true" FilterControlWidth ="80%"
                                 EnableTimeIndependentFiltering ="true">
                                 <HeaderStyle Font-Bold ="true" HorizontalAlign ="Center" VerticalAlign ="Top" Width ="100px" Wrap ="false" />
                                 <ItemStyle HorizontalAlign ="Center" VerticalAlign ="Top" Width ="100px" Wrap ="false" />
                                 </telerik:GridDateTimeColumn>                                
                                <telerik:GridBoundColumn DataField="bill_status" HeaderText="Status" UniqueName="bill_status"
                                    FilterControlAltText="Filter bill_status column" AutoPostBackOnFilter="true"
                                    FilterControlWidth="60%" CurrentFilterFunction="StartsWith" SortExpression="bill_status"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-Wrap="false" ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="80px"
                                    ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ptyname" HeaderText="Carrier Name" UniqueName="ptyname"
                                    FilterControlAltText="Filter ptyname column" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                    CurrentFilterFunction="StartsWith" SortExpression="ptyname" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="200px" ItemStyle-Width="200px">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfGroupId" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
