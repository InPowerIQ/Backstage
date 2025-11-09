<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ParentLetter.aspx.vb" Inherits="ADS_ParentLetter" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmParentLetter" runat="server" EnablePageMethods="true">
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
        <telerik:RadAjaxLoadingPanel ID="ralpParentLetter" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbParentLetter" runat="server">
            <script language="javascript" type="text/javascript">

                var browserWinHeight = "";
                var LastName, FirstName, Status, Batch_Date, Group_Num, Grp_Name;

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    BindEmptyParentLetter();
                }

                function imgRefresh_OnClientClick(sender) {
                    if ($find("<%= rgParentLetter.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                        BindRecordParentLetter();
                    }
                    else {
                        BindEmptyParentLetter();
                    }
                    return false;
                }

                function rgParentLetter_OnGridCreated(sender, args) {
                    if (typeof (window.innerWidth) == 'number') {
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        browserWinHeight = document.body.clientHeight;
                    }

                    var scrollArea = sender.GridDataDiv;
                    var GenerateBillHeight = browserWinHeight - 350;
                    if (scrollArea != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (GenerateBillHeight > dataHeight) {
                            scrollArea.style.height = dataHeight + 0 + "px";
                        }
                        else {
                            scrollArea.style.height = GenerateBillHeight + "px";
                        }
                    }
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
                window.onresize = function () {
                    rgParentLetter_OnGridCreated($find("<%= rgParentLetter.ClientID%>"), '');
                }

                function rgParentLetter_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindRecordParentLetter();
                    }
                }

                function BindEmptyParentLetter() {
                    var masterTableView = $find("<%=rgParentLetter.ClientID %>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgParentLetter_OnGridCreated($find("<%= rgParentLetter.ClientID %>"), "");
                    BindEmptyDependent();
                    return false;
                }

                function BindRecordParentLetter() {
                    var masterTableView = $find("<%=rgParentLetter.ClientID %>").get_masterTableView();
                    var filterExpression = getFilterExpression();
                    if (masterTableView != null) {
                        $find("<%= ralpParentLetter.ClientID%>").show("<%= tblParentLetter.ClientID %>");
                        PageMethods.GetRecordParentLetter(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), filterExpression, GetRecordParentLetterSuccess, GetRecordParentLetterFailure);
                    }
                    else {
                        BindEmptyParentLetter();
                    }
                    return false;
                }

                function GetRecordParentLetterSuccess(retList) {
                    var masterTableView = $find("<%= rgParentLetter.ClientID %>").get_masterTableView();
                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            $find("<%= ralpParentLetter.ClientID %>").hide("<%= tblParentLetter.ClientID %>");
                            masterTableView.set_virtualItemCount(retList[0].ParentLetterRowCount);
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                            masterTableView.clearSelectedItems();
                            masterTableView.get_dataItems()[0].set_selected(true);
                            rgParentLetter_OnGridCreated($find("<%= rgParentLetter.ClientID %>"), "");
                        }
                        else {
                            $find("<%= ralpParentLetter.ClientID %>").hide("<%= tblParentLetter.ClientID %>");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        $find("<%= ralpParentLetter.ClientID %>").hide("<%= tblParentLetter.ClientID %>");
                        BindEmptyParentLetter();
                    }
                    return false;
                }

                function GetRecordParentLetterFailure(result) {
                    $find("<%= ralpParentLetter.ClientID %>").hide("<%= tblParentLetter.ClientID %>");
                    alert(result.get_message());
                    BindEmptyParentLetter();
                    return false;
                }

                function rcbStatus_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13") || (args.get_domEvent().keyCode == "10")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rgDependent_OnGridCreated(sender, args) {
                    if (sender != null) {
                        var scrollArea = sender.GridDataDiv;
                        browserWinHeight = window.innerHeight;
                        var providecideHt = browserWinHeight - 200;
                        if (scrollArea != null) {
                            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                            if (providecideHt > dataHeight)
                                scrollArea.style.height = dataHeight + 17 + "px";
                            else
                                scrollArea.style.height = providecideHt + "px";
                        }
                    }
                }

                function rgDependent_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var editedIndex = args.get_commandArgument();
                    var selectedItemIndex = "";
                        BindRecordDependent();
                }
                function rgParentLetter_OnRowSelected() {
                    $find("<%= ralpParentLetter.ClientID %>").show("<%= tblParentLetter.ClientID %>");
                    BindRecordDependent();
                }

                function BindRecordDependent() {
                    var masterTableView = $find("<%= rgDependent.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        PageMethods.GetRecordDependent($find("<%= rgParentLetter.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("par_guar_id"), GetRecordDependentSuccess, GetRecordDependentFailure);
                    }
                    return false;
                }

                function GetRecordDependentSuccess(retList) {
                    var masterTableView = $find("<%= rgDependent.ClientID %>").get_masterTableView();
                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(retList[0].DependentRowCount);
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                        }
                        else {
                            $find("<%= ralpParentLetter.ClientID %>").hide("<%= tblParentLetter.ClientID %>");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyDependent();
                    }
                    rgDependent_OnGridCreated($find("<%= rgDependent.ClientID %>"), "");
                    $find("<%= ralpParentLetter.ClientID %>").hide("<%= tblParentLetter.ClientID %>");
                    return false;
                }

                function GetRecordDependentFailure(result) {
                    $find("<%= ralpParentLetter.ClientID %>").hide("<%= tblParentLetter.ClientID %>");
                    alert(result.get_message());
                    BindEmptyDependent();
                    return false;
                }

                function BindEmptyDependent() {
                    var masterTableView = $find("<%= rgDependent.ClientID %>").get_masterTableView();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgDependent_OnGridCreated($find("<%= rgDependent.ClientID %>"), "");
                    return false;
                }

                function rgParentLetter_OnRowDataBound(sender, args) {
                    if (args.get_dataItem()["Status"] == "PRINTED") {
                        args.get_item().findElement("lnkReprint").innerHTML = "REPRINT";
                        args.get_item().findElement("lblNew").innerHTML = "";
                    }
                    else if (args.get_dataItem()["Status"] == "READY") {
                        args.get_item().findElement("lblNew").innerHTML = "READY";
                        args.get_item().findElement("lnkReprint").innerHTML = "";
                    }
                    else {
                        args.get_item().findElement("lblNew").innerHTML = "";
                        args.get_item().findElement("lnkReprint").innerHTML = "";
                    }
                }

                function lnkReprint_OnClientClick(sender, Index) {
                    $find("<%= ralpParentLetter.ClientID %>").show("<%= tblParentLetter.ClientID %>");
                    PageMethods.GetSaveStatus($find("<%= rgParentLetter.ClientID %>").get_masterTableView().get_dataItems()[Index].getDataKeyValue("par_guar_id"), GetSaveStatusSuccess, GetSaveStatusFailure);
                    return false;
                }

                function GetSaveStatusSuccess(result) {
                    if (result == "SUCCESS") {
                        $find("<%= ralpParentLetter.ClientID %>").hide("<%= tblParentLetter.ClientID %>");
                        BindRecordParentLetter();
                    }
                    else if (result.split("|")[0] == "ERROR") {
                        $find("<%= ralpParentLetter.ClientID %>").hide("<%= tblParentLetter.ClientID %>");
                        alert(result.split("|")[1]);
                    }
                }

                function GetSaveStatusFailure(result) {
                    $find("<%= ralpParentLetter.ClientID %>").hide("<%= tblParentLetter.ClientID %>");
                    alert(result.get_message());
                }

                // To GetRecord 
                function rbGetRecord_OnClientClicking(sender, args) {

                    var rgParentLetter = $find("<%=rgParentLetter.ClientID%>");
                    var filterRow = $telerik.$(rgParentLetter.get_element()).find(".rgFilterRow");
                    LastName = $telerik.findElement(filterRow[0], "LastName").value;
                    FirstName = $telerik.findElement(filterRow[0], "FirstName").value;
                    Status = $telerik.findControl(filterRow[0], "Status").get_value();
                    Batch_Date = $telerik.findElement(filterRow[0], "Batch_Date").control.get_selectedDate();
                    Group_Num = $telerik.findElement(filterRow[0], "Group_Num").value;
                    Grp_Name = $telerik.findElement(filterRow[0], "Grp_Name").value;
                    if (LastName == "" && FirstName == "" && Status == "ALL" && Batch_Date == null && Group_Num == "" && Grp_Name == "") {
                        alert("Please enter any one filter criteria.");
                        args.set_cancel(true);
                    }
                    else {
                        BindRecordParentLetter();
                    }
                    return false;
                }

                //F8
                function gridKeyDown(evt) {
                    if (evt.keyCode == 119) {
                        evt.preventDefault();
                        document.activeElement.blur();
                        setTimeout(function () { rbGetRecord.click(); }, 50);
                        return false;
                    }
                }

                function ClrFiltr_OnClientClick(sender, args) {
                    var rgParentLetter = $find("<%= rgParentLetter.ClientID %>");
                    var filterRow = $telerik.$(rgParentLetter.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "LastName").value = "";
                    $telerik.findElement(filterRow[0], "FirstName").value = "";
                    $telerik.findControl(filterRow[0], "rcbStatus").clearSelection();
                    $telerik.findElement(filterRow[0], "Batch_Date").control.set_selectedDate(null);
                    $telerik.findElement(filterRow[0], "Group_Num").value = "";
                    $telerik.findElement(filterRow[0], "Grp_Name").value = "";
                    $find("<%=rgParentLetter.ClientID %>").get_masterTableView().get_filterExpressions().clear();
                    BindEmptyParentLetter();
                    if ($telerik.findControl(filterRow[0], "rcbStatus").get_value() != "READY") {
                        $telerik.findControl(filterRow[0], "rcbStatus").findItemByText("READY").select();
                    }
                    return false;
                }

                function getFilterQuery(fieldName, FieldValue, filterFunction) {
                    var FilterExpressionVal = "";
                    var strExpression;
                    switch (filterFunction) {
                        case "NoFilter":
                            FilterExpressionVal = "1 = 1";
                            break;
                        case "Contains":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '%{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "DoesNotContain":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} NOT LIKE '%{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "StartsWith":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "EndsWith":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '%{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "EqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "NotEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "GreaterThan":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} > '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "LessThan":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} < '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "GreaterThanOrEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} >= '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "LessThanOrEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <= '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "Between":
                            if (FieldValue != "") {
                                strExpression = FieldValue.split(" ")
                                FilterExpressionVal = String.format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression[0], strExpression[1]);
                                break;
                            }
                        case "NotBetween":
                            if (FieldValue != "") {
                                strExpression = FieldValue.split(" ")
                                FilterExpressionVal = String.format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression[0], strExpression[1]);
                                break;
                            }
                        case "IsEmpty":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "NotIsEmpty":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "IsNull":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} IS NULL ", fieldName);
                                break;
                            }
                        case "NotIsNull":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" NOT {0} IS NULL ", fieldName);
                                break;
                            }
                    }
                    return FilterExpressionVal;
                }

                function getFilterExpression(sender) {
                    var FilterExpressionQuery = "";
                    var l_filterExpression = "";
                    var rgParentLetter = $find("<%=rgParentLetter.ClientID %>");
                    var filterRow = $telerik.$(rgParentLetter.get_element()).find(".rgFilterRow");
                    LastName = $telerik.findElement(filterRow[0], "LastName");
                    FirstName = $telerik.findElement(filterRow[0], "FirstName");
                    var rcbStatus = $telerik.findControl(filterRow[0], "rcbStatus");
                    Batch_Date = $telerik.findElement(filterRow[0], "Batch_Date");
                    Group_Num = $telerik.findElement(filterRow[0], "Group_Num");
                    Grp_Name = $telerik.findElement(filterRow[0], "Grp_Name");
                    if (LastName.value != "") {
                        FilterExpressionQuery = getFilterQuery("LastName", LastName.value, rgParentLetter.get_masterTableView().getColumnByUniqueName("LastName").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (FirstName.value != "") {
                        FilterExpressionQuery = getFilterQuery("FirstName", FirstName.value, rgParentLetter.get_masterTableView().getColumnByUniqueName("FirstName").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (rcbStatus.get_value() != "ALL") {
                        var rcbStatusFlag = "";
                        if (rcbStatus.get_value() == "READY") {
                            rcbStatusFlag = "READY";
                        }
                        else {
                            rcbStatusFlag = "PRINTED";
                        }
                        l_filterExpression = l_filterExpression + " AND Status = '" + rcbStatusFlag + "'";
                    }

                    if (Batch_Date.value != "") {
                        FilterExpressionQuery = getFilterQuery("Batch_Date", new Date(Batch_Date.value).format("dd-MMM-yyyy"), rgParentLetter.get_masterTableView().getColumnByUniqueName("Batch_Date").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (Group_Num.value != "") {
                        FilterExpressionQuery = getFilterQuery("Group_Num", Group_Num.value, rgParentLetter.get_masterTableView().getColumnByUniqueName("Group_Num").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (Grp_Name.value != "") {
                        FilterExpressionQuery = getFilterQuery("Grp_Name", Grp_Name.value, rgParentLetter.get_masterTableView().getColumnByUniqueName("Grp_Name").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    return l_filterExpression;
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblParentLetter" runat="server"  width="100%">
            <tr>
                <td>
                    <table id="tblParent" runat="server">
                        <tr>
                            <td>
                                <telerik:RadButton ID="rbGetRecord" runat="server" Text="Get Record (F8)" OnClientClicking="rbGetRecord_OnClientClicking"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr id="Tr1" runat="server">
                            <td>
                                <telerik:RadGrid ID="rgParentLetter" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                    AutoGenerateColumns="False" Width="100%" AllowFilteringByColumn="true" HeaderStyle-HorizontalAlign="Center"
                                    AllowSorting="True" AllowPaging="true" PageSize="50" AllowMultiColumnSorting="true"
                                    AllowMultiRowSelection="true" HeaderStyle-Font-Bold="true" PagerStyle-AlwaysVisible="true"
                                    ItemStyle-VerticalAlign="Top" OnkeyDown="gridKeyDown(event);">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="false">
                                        <ClientEvents OnGridCreated="rgParentLetter_OnGridCreated" OnCommand="rgParentLetter_OnCommand"
                                            OnRowSelected="rgParentLetter_OnRowSelected" OnRowDataBound="rgParentLetter_OnRowDataBound" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                        Width="100%" ClientDataKeyNames="par_guar_id, Group_Num, Grp_Name, LastName, FirstName, Status, Batch_Date"
                                        AutoGenerateColumns="false" HeaderStyle-Wrap="false" AllowMultiColumnSorting="True"
                                        CommandItemDisplay="Top" TableLayout="Fixed">
                                        <FilterItemStyle HorizontalAlign="Left" VerticalAlign="Top" BorderWidth="100px" />
                                        <CommandItemSettings RefreshText="" />
                                        <CommandItemTemplate>
                                            <table id="Table2" runat="server" width="100%">
                                                <tr>
                                                    <td align="left" style="white-space: nowrap;">
                                                        <asp:Label ID="lblTitParent" runat="server" Text="Parents"></asp:Label>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap;">
                                                        <asp:LinkButton ID="ClrFiltr" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return  ClrFiltr_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <NoRecordsTemplate>
                                            <center style="text-align: left; font-weight: normal;">
                                                No Records to display.
                                            </center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn HeaderText="Last Name" DataField="LastName" SortExpression="LastName"
                                                DataType="System.String" UniqueName="LastName" AllowFiltering="true" FilterControlWidth="85%"
                                                CurrentFilterFunction="StartsWith" FilterControlAltText="Filter LastName column"
                                                AutoPostBackOnFilter="false">
                                                <ItemStyle Width="60px" VerticalAlign="Top" />
                                                <HeaderStyle Width="60px" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="First Name" DataField="FirstName" SortExpression="FirstName"
                                                DataType="System.String" UniqueName="FirstName" AllowFiltering="true" FilterControlWidth="85%"
                                                CurrentFilterFunction="StartsWith" FilterControlAltText="Filter FirstName column"
                                                AutoPostBackOnFilter="false">
                                                <ItemStyle Width="60px" VerticalAlign="Top" />
                                                <HeaderStyle Width="60px" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn HeaderText="Status" DataField="Status" DataType="System.String"
                                                FilterControlAltText="Filter Status column" SortExpression="Status" UniqueName="Status"
                                                AllowFiltering="true" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblNew" runat="server" SkinID="NoBold"></asp:Label>
                                                    <asp:LinkButton ID="lnkReprint" runat="server" ForeColor="#0000ff" SkinID="lnktxt"></asp:LinkButton>
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbStatus" runat="server" Width="120px" MarkFirstMatch="true"
                                                        AutoPostBack="false" ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith"
                                                        OnClientKeyPressing="rcbStatus_OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="ALL" Value="ALL" />
                                                            <telerik:RadComboBoxItem Text="READY" Value="READY" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="PRINTED" Value="PRINTED" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </FilterTemplate>
                                                <ItemStyle Width="30px" VerticalAlign="Top    " />
                                                <HeaderStyle Width="30px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridDateTimeColumn HeaderText="Last Printed Date" DataField="Batch_Date"
                                                DataType="System.String" SortExpression="Batch_Date" UniqueName="Batch_Date"
                                                FilterDateFormat="MM-dd-yyyy" AllowFiltering="true" FilterControlAltText="Filter Batch_Date column"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false">
                                                <ItemStyle Width="30px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                <HeaderStyle Width="30px" VerticalAlign="Top" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn HeaderText="Group Num" DataField="Group_Num" DataType="System.String"
                                                FilterControlAltText="Filter Group_Num column" UniqueName="Group_Num" SortExpression="Group_Num"
                                                AllowFiltering="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%"
                                                AutoPostBackOnFilter="false">
                                                <ItemStyle Width="40px" VerticalAlign="Top" />
                                                <HeaderStyle Width="40px" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Group Name" DataField="Grp_Name" DataType="System.String"
                                                AutoPostBackOnFilter="false" SortExpression="Grp_Name" UniqueName="Grp_Name"
                                                AllowFiltering="true" FilterControlWidth="85%" FilterControlAltText="Filter Grp_Name column"
                                                CurrentFilterFunction="StartsWith">
                                                <ItemStyle Width="60px" VerticalAlign="Top" />
                                                <HeaderStyle Width="60px" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                    <table id="tblDependent" runat="server" width="70%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgDependent" runat="server" AutoGenerateColumns="false">
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgDependent_OnGridCreated" OnCommand="rgDependent_OnCommand" />
                                    </ClientSettings>
                                    <MasterTableView CommandItemDisplay="Top" TableLayout="Fixed">
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td align="left" style="white-space: nowrap;">
                                                        <asp:Label ID="lblTitDependent" runat="server" Text="Active Dependents"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <NoRecordsTemplate>
                                            <center style="text-align: left; font-weight: normal;">
                                                No Records to display.
                                            </center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn HeaderText="Last Name" UniqueName="lastName" DataField="lastName"
                                                HeaderStyle-HorizontalAlign="Center">
                                                <ItemStyle Width="30px" VerticalAlign="Top" Font-Bold="false" />
                                                <HeaderStyle Width="30px" VerticalAlign="Top" Font-Bold="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="First Name" UniqueName="firstName" DataField="firstName"
                                                HeaderStyle-HorizontalAlign="Center">
                                                <ItemStyle Width="30px" VerticalAlign="Top" Font-Bold="false" />
                                                <HeaderStyle Width="30px" VerticalAlign="Top" Font-Bold="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Gender" UniqueName="Gender" DataField="Gender"
                                                HeaderStyle-HorizontalAlign="Center">
                                                <ItemStyle Width="20px" VerticalAlign="Top" Font-Bold="false" />
                                                <HeaderStyle Width="20px" VerticalAlign="Top" Font-Bold="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="DOB" UniqueName="dob" DataField="dob" HeaderStyle-HorizontalAlign="Center">
                                                <ItemStyle Width="20px" VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" />
                                                <HeaderStyle Width="20px" VerticalAlign="Top" Font-Bold="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Class" UniqueName="classType" DataField="classType"
                                                HeaderStyle-HorizontalAlign="Center">
                                                <ItemStyle Width="50px" VerticalAlign="Top" Font-Bold="false" />
                                                <HeaderStyle Width="50px" VerticalAlign="Top" Font-Bold="true" />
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
