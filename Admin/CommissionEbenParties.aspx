<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CommissionEbenParties.aspx.vb" Inherits="Admin_CommissionEbenParties" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formCommissionEbenParties" runat="server">
     <telerik:RadScriptManager ID="rsmCommissionEbenParties" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCommissionEbenParties" runat="server"></telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbCommissionEbenParties" runat="server">
            <script type="text/javascript">
                var browserWinHeight, browserWinWidth;
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    if ($find("<%=rgCommissionEbenParties.ClientID%>") != null) {
                        if ($telerik.findElement($find("<%=rgCommissionEbenParties.ClientID%>").get_element(), "lnkShowHideFilter").innerHTML == "Hide Filter") {
                            $telerik.findElement($find("<%=rgCommissionEbenParties.ClientID%>").get_element(), "lnkShowHideFilter").click();
                        }
                    }
                    BindRecordCommissionEbenParties();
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

                function rgCommissionEbenParties_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        BindRecordCommissionEbenParties();
                    }
                    return false;
                }

                function rgCommissionEbenParties_OnGridCreated(sender, args) {

                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                        browserWinWidth = window.innerWidth;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                        browserWinWidth = document.documentElement.clientWidth;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                        browserWinWidth = document.body.clientWidth;
                    }
                    var scrollArea = $find("<%=rgCommissionEbenParties.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight - 148;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgCommissionEbenParties.ClientID%>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgCommissionEbenParties.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgCommissionEbenParties.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgCommissionEbenParties.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgCommissionEbenParties.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }
                function BindEmptyCommEbenParties() {
                    var masterTableView = $find("<%= rgCommissionEbenParties.ClientID%>").get_masterTableView();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgCommissionEbenParties_OnGridCreated($find("<%=rgCommissionEbenParties.ClientID %>"), '');
                    return false;
                }

                function lnkClearFilter_OnClientClick(sender) {
                    clearFilterCommEbenParties();
                    return false;
                }

                function lnkShowHideFilter_OnClientClick(sender) {

                    if (sender.innerHTML == "Show Filter") {
                        $find("<%=rgCommissionEbenParties.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%=rgCommissionEbenParties.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                    }
                    else {
                        $find("<%=rgCommissionEbenParties.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%=rgCommissionEbenParties.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                        clearFilterCommEbenParties();
                    }
                    return false;
                }

                function clearFilterCommEbenParties() {

                    var rgCommEbenParties = $find("<%= rgCommissionEbenParties.ClientID%>");
                    var filterRow = $telerik.$(rgCommEbenParties.get_element()).find(".rgFilterRow");
                    var pty_num = $telerik.findElement(filterRow[0], "pty_num");
                    var name = $telerik.findElement(filterRow[0], "name");
                    rgCommEbenParties.get_masterTableView().get_filterExpressions().clear();
                    if (pty_num.value != "" || name.value != "") {
                        BindRecordCommissionEbenParties();
                    }
                    pty_num.value = "";
                    name.value = "";
                    return false;
                }

                function imgRefresh_OnClientClick(sender) {
                    BindRecordCommissionEbenParties();
                    return false;
                }

                function BindRecordCommissionEbenParties() {
                    $find("<%= ralpCommissionEbenParties.ClientID%>").show("<%= tblCommEbenParties.ClientID%>");
                    var masterTableView = $find("<%=rgCommissionEbenParties.ClientID%>").get_masterTableView();
                    PageMethods.GetCommEbenPartiesRecord(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetCommEbenPartiesRecordSuccess, GetCommEbenPartiesRecordFailure);
                    return false;
                }

                function GetCommEbenPartiesRecordSuccess(result) {
                    var rgCommEbenParties = $find("<%= rgCommissionEbenParties.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgCommEbenParties.set_virtualItemCount(result[0].RowCount);
                            rgCommEbenParties.set_dataSource(result);
                            rgCommEbenParties.clearSelectedItems();
                            rgCommEbenParties.dataBind();
                            if (rgCommEbenParties.get_selectedItems().length == 0)
                                rgCommEbenParties.selectItem(rgCommEbenParties.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }

                    }
                    else {
                        BindEmptyCommEbenParties();
                    }
                    rgCommissionEbenParties_OnGridCreated($find("<%= rgCommissionEbenParties.ClientID%>"), '');
                    $find("<%=ralpCommissionEbenParties.ClientID %>").hide("<%=tblCommEbenParties.ClientID %>");
                    return false;
                }

                function GetCommEbenPartiesRecordFailure() {
                    $find("<%=ralpCommissionEbenParties.ClientID %>").hide("<%=tblCommEbenParties.ClientID %>");
                    alert(result.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblCommEbenParties" runat="server" style="table-layout: fixed">
                <tr>
                    <td style="width: 50px; vertical-align: top;">
                        <telerik:RadGrid ID="rgCommissionEbenParties" runat="server" AllowMultiColumnSorting="true" GridLines="None"
                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                            Width="590px" AllowSorting="true" PageSize="50" AllowPaging="true">
                            <PagerStyle AlwaysVisible="true" />
                            <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <ClientEvents OnGridCreated="rgCommissionEbenParties_OnGridCreated" OnCommand="rgCommissionEbenParties_OnCommand"/>
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true" TableLayout="Fixed">
                                <NoRecordsTemplate>
                                    <center>
                                        No Records to Display
                                    </center>
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table style="width: 100%">
                                        <tr>
                                            <td style="white-space: nowrap">
                                               <asp:Label ID="lblHdrCommEbenParties" runat="server" Text="Commission Eben Parties"></asp:Label>
                                            </td>
                                            <td align="right" style="white-space: nowrap">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 10px;">
                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                    OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 10px">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);"></asp:ImageButton>
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridBoundColumn AllowSorting="true" HeaderText="Party Num" FilterControlWidth="150px"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="pty_num">
                                        <HeaderStyle Width="50px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="50px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn AllowSorting="true" HeaderText="Name" FilterControlWidth="280px" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" DataField="name">
                                        <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="80px" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
