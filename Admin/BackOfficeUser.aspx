<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BackOfficeUser.aspx.vb" Inherits="Admin_BackOfficeUser" EnableEventValidation="false" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
    </style>
</head>
<body>
    <form id="frmBackOfficeUser" runat="server">
        <div>
            <telerik:RadAjaxLoadingPanel ID="ralpBackOfficeUsr" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramBackOfficeUsr" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblBackOfficeUsr">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblBackOfficeUsr" LoadingPanelID="ralpBackOfficeUsr" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptManager ID="rsmBackOfficeUsr" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadScriptBlock ID="rbScriptblck" runat="server">
                <script type="text/javascript">

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        BindrgUsersObjLst();
                        if ($find("<%= rgBackOfficeUsr.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgBackOfficeUsr.ClientID %>").get_element(), "lnkShowHideFilter").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgBackOfficeUsr.ClientID %>").get_element(), "lnkShowHideFilter").click();
                            }
                        }
                    }

                    function rgBackOfficeUsr_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort" || (args.get_commandName() == "Filter" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page")) {
                            BindrgUsersObjLst();
                            args.set_cancel(true);
                        }
                    }

                    function rgBackOfficeUsr_GridCreated(sender, args) {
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
                        var otherCtrlHt = 50;
                        var usableHt = browserWinHeight - otherCtrlHt;
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (scrollArea != null) {
                            var ImagesDecidedHt = usableHt * 0.75;
                            if (ImagesDecidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";

                            }
                            else {
                                scrollArea.style.height = ImagesDecidedHt + "px";
                                sender.GridHeaderDiv.style.marginRight = "17px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";

                            }
                        }
                    }

                    function lnkShowHideFilter_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgBackOfficeUsr.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgBackOfficeUsr.ClientID%>").get_element(), "lbImgClearFilter").style.display = "";
                        }
                        else {
                            $find("<%=rgBackOfficeUsr.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%=rgBackOfficeUsr.ClientID%>").get_element(), "lbImgClearFilter").style.display = "none";
                            clearFilter();
                        }
                        return false;
                    }
                    function lbImgClearFilter_OnClientClick(Sender) {
                        clearFilter();
                        return false;
                    }
                    function clearFilter() {
                        var rgBackOfficeUsr = $find("<%= rgBackOfficeUsr.ClientID %>");
                        var filterRow = $telerik.$(rgBackOfficeUsr.get_element()).find(".rgFilterRow");
                        var username = $telerik.findElement(filterRow[0], "username").value = "";
                        var effective_date = $telerik.findElement(filterRow[0], "effective_date").value = "";
                        var termination_date = $telerik.findElement(filterRow[0], "termination_date").value = "";
                        var comments = $telerik.findElement(filterRow[0], "comments").value = "";
                        rgBackOfficeUsr.get_masterTableView().get_filterExpressions().clear();
                        if (username.value != "" || effective_date.value != "" || effective_date.value != "" || termination_date.value != "" || comments.value != "") {
                            BindrgUsersObjLst()
                        }
                        username.value = "";
                        effective_date.value = "";
                        termination_date.value = "";
                        comments.value = "";
                        return false;
                    }

                    function BindrgUsersObjLst() {
                        $find("<%=ralpBackOfficeUsr.ClientID %>").show("<%=tblBackOfficeUsr.ClientID %>");
                        var rgBackOfficeUsr = $find("<%=rgBackOfficeUsr.ClientID %>").get_masterTableView();
                        PageMethods.GetBackOfficeUsr(rgBackOfficeUsr.get_currentPageIndex(), rgBackOfficeUsr.get_pageSize(), rgBackOfficeUsr.get_sortExpressions().toString(), rgBackOfficeUsr.get_filterExpressions().toList(), GetBackOfficeUsrSuccess, GetBackOfficeUsrFailure);
                        return false;
                    }
                    function GetBackOfficeUsrSuccess(result) {
                        var rgBackOfficeUsr = $find("<%=rgBackOfficeUsr.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgBackOfficeUsr.set_virtualItemCount(result[0].RowCount);
                                rgBackOfficeUsr.set_dataSource(result);
                                rgBackOfficeUsr.clearSelectedItems();
                                rgBackOfficeUsr.dataBind();
                                rgBackOfficeUsr_GridCreated($find("<%= rgBackOfficeUsr.ClientID%>"), '');
                                $find("<%=ralpBackOfficeUsr.ClientID %>").hide("<%=tblBackOfficeUsr.ClientID %>");
                                if (rgBackOfficeUsr.get_selectedItems().length == 0) {
                                    rgBackOfficeUsr.selectItem(rgBackOfficeUsr.get_dataItems()[0].get_element());
                                }
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            EmptyrgBackOfficeUsrUpdate();

                        }
                        $find("<%=ralpBackOfficeUsr.ClientID %>").hide("<%=tblBackOfficeUsr.ClientID %>");
                        return false;
                    }
                    function GetBackOfficeUsrFailure() {

                        $find('<%= ralpBackOfficeUsr.ClientID %>').hide('<%= tblBackOfficeUsr.ClientID %>');
                        alert(result.get_message());
                    }


                    function EmptyrgBackOfficeUsrUpdate() {
                        var rgUsersObjList = $find("<%= rgBackOfficeUsr.ClientID %>").get_masterTableView();
                        rgUsersObjList.clearSelectedItems();
                        rgUsersObjList.set_virtualItemCount(0);
                        rgUsersObjList.set_dataSource(new Array());
                        rgUsersObjList.dataBind();
                        rgBackOfficeUsr_GridCreated($find("<%= rgBackOfficeUsr.ClientID %>"), '');
                        return false;
                    }

                    function imgRefresh_OnClientClick() {
                        BindrgUsersObjLst();
                        return false;
                    }

                </script>
            </telerik:RadScriptBlock>
            <telerik:RadAjaxManager ID="rampBackOfficeUsr" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblBackOfficeUsr">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblBackOfficeUsr" LoadingPanelID="ralpBackOfficeUsr" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <table id="tblBackOfficeUsr" runat="server" width="100%">
                <tr>
                    <td>

                        <telerik:RadGrid ID="rgBackOfficeUsr" runat="server" AllowPaging="true" Width="99%" AllowFilteringByColumn="True" GroupingSettings-CaseSensitive="false"
                            HeaderStyle-Font-Bold="true" ShowStatusBar="false" AllowSorting="true" ResolvedRenderMode="Classic" AllowAutomaticInserts="true"
                            AllowMultiRowSelection="false" PageSize="10">
                            <ClientSettings>

                                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" FrozenColumnsCount="10" />
                                <ClientEvents OnGridCreated="rgBackOfficeUsr_GridCreated" OnCommand="rgBackOfficeUsr_OnCommand" />
                            </ClientSettings>
                            <MasterTableView ClientDataKeyNames="username, effective_date, termination_date,comments" DataKeyNames="username" AutoGenerateColumns="false" AllowSorting="true" CommandItemDisplay="Top"
                                AllowMultiColumnSorting="true">
                                <CommandItemSettings AddNewRecordText="" />
                                <CommandItemTemplate>
                                    <table width="100%">
                                        <tr>
                                            <td align="left">
                                                <asp:Label ID="lblUsers" runat="server" Text="Users"></asp:Label>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lbImgClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lbImgClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Hide Filter"
                                                    OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="imgRefresh_OnClientClick" />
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

                                    <telerik:GridBoundColumn DataField="username" FilterControlAltText="Filter username column"
                                        AutoPostBackOnFilter="true" FilterControlWidth="65%" HeaderText="User Name"
                                        ReadOnly="true" SortExpression="username" UniqueName="username">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="80px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>

                                    <telerik:GridBoundColumn DataField="effective_date" FilterControlAltText="Filter effective_date column"
                                        AutoPostBackOnFilter="true" FilterControlWidth="65%" HeaderText="EFF Date" DataFormatString="{0:MM-dd-yyyy}"
                                        ReadOnly="true" SortExpression="effective_date" UniqueName="effective_date" AndCurrentFilterFunction="EqualTo" CurrentFilterFunction="EqualTo">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="40px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>

                                    <telerik:GridBoundColumn DataField="termination_date" FilterControlAltText="Filter termination_date column"
                                        AutoPostBackOnFilter="true" FilterControlWidth="65%" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                        ReadOnly="true" SortExpression="termination_date" UniqueName="termination_date" AndCurrentFilterFunction="EqualTo" CurrentFilterFunction="EqualTo">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="40px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="comments" FilterControlAltText="Filter comments column"
                                        AutoPostBackOnFilter="true" FilterControlWidth="60%" HeaderText="Comments"
                                        ReadOnly="true" SortExpression="comments" UniqueName="comments">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="200px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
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
