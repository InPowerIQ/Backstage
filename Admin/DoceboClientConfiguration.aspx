<%@ Page Language="VB" AutoEventWireup="false" CodeFile="DoceboClientConfiguration.aspx.vb" Inherits="DoceboClientConfiguration" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmDoceboClientConfig" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpDoceboClientConfig" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbDoceboClientConfig" runat="server">
                <script language="javascript" type="text/javascript">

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
                        var pwd = document.getElementById("<%= hfAdminPassword.ClientID %>").value;
                        if (pwd != "")
                            $find("<%= rtbPassword.ClientID%>").set_value(pwd);
                        $telerik.findElement($find("<%= rgDoceboAPIUrl.ClientID %>").get_element(), "lnkDoceboFilter").click();
                    }

                    function rgDoceboAPIUrl_OnGridCreated(sender, args) {
                        var browserWinHeight = document.body.clientHeight;
                        var decidedHt;
                        if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                            browserWinHeight = window.innerHeight;
                        }
                        else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;
                        }
                        else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;
                        }
                        var otherCtrlHt = 270;
                        var decideHeight = (browserWinHeight - otherCtrlHt) * 1.1;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 0 + "px";
                        else
                            scrollArea.style.height = decideHeight + "px";
                    }

                    function rgDoceboAPIUrl_OnCommand(sender, args) {
                        var rgDoceboAPIUrl = $find("<%= rgDoceboAPIUrl.ClientID %>").get_masterTableView();
                        args.set_cancel(true);

                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindDoceboAPIUrlGrid();
                        }

                        if (args.get_commandName() == "Delete") {

                            var editedIndex = args.get_commandArgument();
                            rgDoceboAPIUrl.clearSelectedItems();
                            rgDoceboAPIUrl.get_dataItems()[editedIndex].set_selected(true);
                            var doceboAPIUrlType = rgDoceboAPIUrl.get_dataItems()[editedIndex].getDataKeyValue("api_url_type");
                            var docAPIUrlId = rgDoceboAPIUrl.get_dataItems()[editedIndex].getDataKeyValue("doc_api_url_id");
                            if (confirm(" Are you sure you want to delete the Docebo API Url Type - " + doceboAPIUrlType + "?")) {
                                $find("<%= ralpDoceboClientConfig.ClientID %>").show("<%= tblDoceboClientConfig.ClientID %>");
                                PageMethods.ManageDoceboAPIUrl("DELETE", "", "", "", "", docAPIUrlId, ManageDoceboAPISuccess, GetDoceboAPIUrlFailure);
                                return false;
                            }
                        }
                    }

                    function ManageDoceboAPISuccess(result) {
                        $find("<%= ralpDoceboClientConfig.ClientID %>").hide("<%= tblDoceboClientConfig.ClientID %>");
                        if (result.split("|")[0] == "SUCCESS") {
                            BindDoceboAPIUrlGrid();
                        }
                        else {
                            alert(result.split("|")[1]);
                        }
                        return false;
                    }

                    function rgDoceboAPIUrl_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfApiUrlID.ClientID%>").value == args.get_item().get_dataItem().doc_api_url_id) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                        }
                    }

                    function BindEmptyDoceboAPIUrlGrid() {
                        var rgDoceboAPIUrl = $find("<%= rgDoceboAPIUrl.ClientID %>").get_masterTableView();
                        rgDoceboAPIUrl.set_virtualItemCount(0);
                        rgDoceboAPIUrl.set_dataSource(new Array());
                        rgDoceboAPIUrl.dataBind();
                        rgDoceboAPIUrl_OnGridCreated($find("<%= rgDoceboAPIUrl.ClientID%>"), '');
                        $find("<%=ralpDoceboClientConfig.ClientID %>").hide("<%= tblDoceboClientConfig.ClientID %>");
                        return false;
                    }

                    function BindDoceboAPIUrlGrid() {
                        if (document.getElementById("<%= hfClientID.ClientID %>").value != "") {
                            var masterTableView = $find("<%= rgDoceboAPIUrl.ClientID%>").get_masterTableView();
                            $find("<%=ralpDoceboClientConfig.ClientID %>").show("<%= tblDoceboClientConfig.ClientID %>");
                            PageMethods.GetAPIUrl(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetDoceboAPIUrlSuccess, GetDoceboAPIUrlFailure);
                            return false;
                        }
                        else {
                            BindEmptyDoceboAPIUrlGrid();
                        }
                    }

                    function GetDoceboAPIUrlSuccess(result) {
                        var rgDoceboAPIUrl = $find("<%= rgDoceboAPIUrl.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgDoceboAPIUrl.set_dataSource(result);
                                rgDoceboAPIUrl.set_virtualItemCount(result[0].RowCount);
                                rgDoceboAPIUrl.clearSelectedItems();
                                rgDoceboAPIUrl.dataBind();
                                rgDoceboAPIUrl_OnGridCreated($find("<%= rgDoceboAPIUrl.ClientID%>"), '');
                                rgDoceboAPIUrl.get_dataItems()[0].set_selected(true);
                            }
                            else {
                                $find("<%=ralpDoceboClientConfig.ClientID %>").hide("<%= tblDoceboClientConfig.ClientID %>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyDoceboAPIUrlGrid();
                            $find("<%=ralpDoceboClientConfig.ClientID %>").hide("<%= tblDoceboClientConfig.ClientID %>");
                            return false;
                        }

                        $find("<%=ralpDoceboClientConfig.ClientID %>").hide("<%= tblDoceboClientConfig.ClientID %>");

                    }

                    function GetDoceboAPIUrlFailure(result) {
                        $find("<%=ralpDoceboClientConfig.ClientID %>").hide("<%= tblDoceboClientConfig.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function lnkDoceboFilter_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgDoceboAPIUrl.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgDoceboAPIUrl.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                        }
                        else {
                            $find("<%= rgDoceboAPIUrl.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgDoceboAPIUrl.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                            clearFilterDoceboAPIUrls();
                        }
                        return false;
                    }

                    function lnkClearFilter_OnClientClick(sender) {
                        clearFilterDoceboAPIUrls();
                        return false;
                    }

                    function clearFilterDoceboAPIUrls() {
                        var rgDoceboAPIUrl = $find("<%= rgDoceboAPIUrl.ClientID %>");
                        var filterRow = $telerik.$(rgDoceboAPIUrl.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "api_url_type").value = "";
                        $telerik.findElement(filterRow[0], "api_url").value = "";
                        $telerik.findElement(filterRow[0], "api_url_req_method").value = "";
                        var hasparamsflag = $telerik.findControl(filterRow[0], "rcbHasParamsFlg");
                        if (hasparamsflag.get_value() != "All")
                            hasparamsflag.findItemByText("All").select();

                        rgDoceboAPIUrl.get_masterTableView().get_filterExpressions().clear();
                        BindDoceboAPIUrlGrid();
                    }

                    function imgRefresh_OnClientClick(sender) {
                        BindDoceboAPIUrlGrid();
                        return false;
                    }

                    function rbSave_OnClientClicked(sender, args) {
                        var mode = "";
                        var docClientConID;
                        ValidatorEnable(document.getElementById("<%= rfvClientID.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvUserName.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvPassword.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvDomainName.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvPowUserProfileCode.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= revPassword.ClientID %>"), true);                        
                        if (!Page_ClientValidate("vgClientConfig")) {
                            Page_BlockSubmit = false;
                        }
                        else {
                            if (document.getElementById("<%= hfClientID.ClientID %>").value == "") {
                                mode = "INSERT";
                                docClientConID = "";
                            }
                            else {
                                mode = "UPDATE";
                                docClientConID = document.getElementById("<%= hfClientID.ClientID %>").value;
                            }
                            $find("<%= ralpDoceboClientConfig.ClientID%>").show("<%=tblDoceboClientConfig.ClientID%>");
                            var rtbEmpUserProfileCode = "";
                            var rtbClientId = $find("<%=rtbClientId.ClientID%>").get_value();
                            var rtbUserName = $find("<%=rtbUserName.ClientID%>").get_value();
                            var rtbPassword = $find("<%=rtbPassword.ClientID%>").get_value();
                            var rtbAPIDomainName = $find("<%=rtbDomainName.ClientID%>").get_value();
                            var rtbPowUserProfileCode = $find("<%=rtbPowUserProfileCode.ClientID%>").get_value();
                            PageMethods.ManageClientConfig(rtbClientId, rtbUserName, rtbPassword, rtbAPIDomainName, rtbPowUserProfileCode, rtbEmpUserProfileCode, mode, docClientConID, ClientConfigSuccess, GetDoceboAPIUrlFailure)
                        }
                    }

                    function ClientConfigSuccess(result) {
                        $find("<%= ralpDoceboClientConfig.ClientID%>").hide("<%=tblDoceboClientConfig.ClientID%>");
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfClientID.ClientID%>").value = result.split("|")[1];
                            BindDoceboAPIUrlGrid();
                        }
                        else {
                            alert(result.split("|")[1]);
                        }
                        return false;
                    }

                    function rbCancel_OnClientClicked() {
                        $find("<%=rtbClientId.ClientID%>").set_value("");
                        $find("<%=rtbUserName.ClientID%>").set_value("");
                        $find("<%=rtbPassword.ClientID%>").set_value("");
                        $find("<%=rtbDomainName.ClientID%>").set_value("");
                        $find("<%=rtbPowUserProfileCode.ClientID%>").set_value("");
                        ValidatorEnable(document.getElementById("<%= rfvClientID.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvUserName.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvPassword.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvDomainName.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvPowUserProfileCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= revPassword.ClientID %>"), false);  
                    }

                    function ibAddNewRecordsAPIUrl(sender) {
                        if (document.getElementById("<%= hfClientID.ClientId %>").value == "") {
                            alert("Please enter Docebo Client ID");
                            return false;
                        }
                        $find("<%= rwDoceboAPIUrl.ClientID %>").set_title("Add Docebo API Url");
                        $find("<%= rwDoceboAPIUrl.ClientID%>").show();
                        return false;
                    }

                    function rbRWDoceboURLSave_OnClientClicking(sender, args) {
                        ValidatorEnable(document.getElementById("<%= rfvAPIType.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvDoceboAPIUrl.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvAPIReqMethod.ClientID %>"), true);
                        if (!Page_ClientValidate("vgDoceboAPIUrl")) {
                            args.set_cancel(true);
                            return false;
                        }
                        $find("<%= ralpDoceboClientConfig.ClientID %>").show("<%= tblDoceboClientConfig.ClientID %>");
                        var doceboAPIUrl = $find("<%= rtbURL.ClientID%>").get_value();
                        var doceboAPIType = $find("<%= rtbAPIType.ClientID %>").get_value();
                        var doceboAPIURLReqMethod = $find("<%= rcbAPIReqMethod.ClientID %>").get_value();
                        var hasParamsFlg = (document.getElementById("<%=cbHasParams.ClientID %>").checked == true) ? "Y" : "N";
                        PageMethods.ManageDoceboAPIUrl("INSERT", doceboAPIUrl, doceboAPIType, doceboAPIURLReqMethod, hasParamsFlg, "", ManageDoceboAPIUrlSuccess, GetDoceboAPIUrlFailure);
                    }

                    function ManageDoceboAPIUrlSuccess(result) {
                        $find("<%= ralpDoceboClientConfig.ClientID %>").hide("<%= tblDoceboClientConfig.ClientID %>");
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfApiUrlID.ClientID%>").value = result.split("|")[1];
                            $find("<%= rwDoceboAPIUrl.ClientID%>").close();
                            BindDoceboAPIUrlGrid();
                        }
                        else {
                            alert(result.split("|")[1]);
                        }
                        return false;
                    }

                    function rbRWDoceboURLCancel_OnClientClicked() {
                        $find("<%= rwDoceboAPIUrl.ClientID %>").close();
                    }

                    function rwDoceboAPIUrl_OnClientClose() {
                        $find("<%= rtbAPIType.ClientID%>").set_value("");
                        $find("<%= rtbURL.ClientID%>").set_value("");
                        $find("<%= rcbAPIReqMethod.ClientID %>").set_value("Select");
                        $find("<%= rcbAPIReqMethod.ClientID %>").set_text("Select");
                        document.getElementById("<%=cbHasParams.ClientID %>").checked = false;
                        ValidatorEnable(document.getElementById("<%= rfvAPIType.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvDoceboAPIUrl.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvAPIReqMethod.ClientID %>"), false);
                        $find("<%= rwDoceboAPIUrl.ClientID %>").close();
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

                </script>
            </telerik:RadScriptBlock>
            <table id="tblDoceboClientConfig" runat="server" style="width: 75%">
                <tr valign="top">
                    <td style="width: 220px">
                        <asp:Label ID="lblClientId" runat="server" Text="Docebo Client ID :"></asp:Label>
                    </td>
                    <td id="tdRtbClientId" runat="server" style="width: 140px">
                        <telerik:RadTextBox ID="rtbClientId" TabIndex="1" MaxLength="255" runat="server"></telerik:RadTextBox>
                        <asp:Label ID="lblManClientId" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvClientID" runat="server" ControlToValidate="rtbClientID"
                            ValidationGroup="vgClientConfig" ErrorMessage="</br>Please enter Docebo Client ID"
                            ForeColor="Red" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td style="width: 220px">
                        <asp:Label ID="lblDomainName" runat="server" Text="Domain Name: "></asp:Label>
                    </td>
                    <td id="tdRtbDomainName" runat="server" style="width: 380px">
                        <telerik:RadTextBox ID="rtbDomainName" runat="server" MaxLength="60" Width="370px" TabIndex="2" Style="text-align: left;">
                        </telerik:RadTextBox>
                        <asp:Label ID="lblManDomainName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvDomainName" runat="server" ControlToValidate="rtbDomainName"
                            ValidationGroup="vgClientConfig" ErrorMessage="</br>Please enter Domain Name"
                            ForeColor="Red" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                    </td>
                </tr>
                <tr valign="top">
                    <td style="width: 220px">
                        <asp:Label ID="lblUserName" runat="server" Text="Docebo Admin Username :"></asp:Label>
                    </td>
                    <td id="tdRtbUserName" runat="server" style="width: 210px">
                        <telerik:RadTextBox ID="rtbUserName" TabIndex="3" MaxLength="40" runat="server"></telerik:RadTextBox>
                        <asp:Label ID="lblManUserName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvUserName" runat="server" ControlToValidate="rtbUserName"
                            ValidationGroup="vgClientConfig" ErrorMessage="</br>Please enter Docebo Username"
                            ForeColor="Red" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td style="width: 220px">
                        <asp:Label ID="lblPassword" runat="server" Text="Docebo Admin Password :"></asp:Label>
                    </td>
                    <td id="tdRtbPassword" runat="server" style="width: 380px">
                        <telerik:RadTextBox ID="rtbPassword" TabIndex="4" MaxLength="16" TextMode="Password" runat="server" Width="160px" oncopy="return false" onpaste="return false" oncut="return false"
                            autocomplete="off">
                        </telerik:RadTextBox>
                        <asp:Label ID="lblManPassword" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvPassword" runat="server" ControlToValidate="rtbPassword"
                            ValidationGroup="vgClientConfig" ErrorMessage="</br>Please enter Docebo Password"
                            ForeColor="Red" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                        <asp:RegularExpressionValidator Display = "Dynamic" ControlToValidate = "rtbPassword" 
                            ID="revPassword" Font-Names="Verdana" Font-Size="8pt" ValidationGroup="vgClientConfig" ValidationExpression = "^[\s\S]{6,16}$" runat="server" ForeColor="Red" ErrorMessage="</br>Password length should be between 6 and 16."></asp:RegularExpressionValidator>
                    </td>
                </tr>

                <tr>
                    <td style="width: 220px">
                        <asp:Label ID="lblPowUserProfileCode" runat="server" Text="Power User Profile Code: "></asp:Label>
                    </td>
                    <td id="tdRtbPowUserProfileCode" runat="server" style="width: 140px">
                        <telerik:RadTextBox ID="rtbPowUserProfileCode" runat="server" MaxLength="20" TabIndex="5" Style="text-align: left">
                        </telerik:RadTextBox>
                        <asp:Label ID="lblManPowUserProfileCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvPowUserProfileCode" runat="server" ControlToValidate="rtbPowUserProfileCode"
                            ValidationGroup="vgClientConfig" ErrorMessage="</br>Please enter Power User Profile Code"
                            ForeColor="Red" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td style="width: 220px">
                        <asp:Label ID="lblEmpUserProfileCode" Visible="false" runat="server" Text="Employee User Profile Code: "></asp:Label>
                    </td>
                    <td id="tdRtbEmpUserProfileCode" runat="server" style="width: 380px">
                        <telerik:RadTextBox ID="rtbEmpUserProfileCode" runat="server" MaxLength="20" Visible="false"
                            TabIndex="6" Style="text-align: left;" Width="130px">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td colspan="4" align="center">
                        <telerik:RadButton ID="rbSave" runat="server" TabIndex="7" Text="Save" ValidationGroup="vgClientConfig"
                            OnClientClicked="rbSave_OnClientClicked" AutoPostBack="false" ToolTip="Save">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbCancel" runat="server" TabIndex="8" Text="Cancel" ToolTip="Cancel" AutoPostBack="false" OnClientClicked="rbCancel_OnClientClicked"></telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td colspan="4">
                        <telerik:RadGrid ID="rgDoceboAPIUrl" runat="server" AllowMultiColumnSorting="true" GridLines="None" AutoGenerateColumns="false"
                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true" Width="100%" AllowSorting="true" PageSize="50" AllowPaging="true">
                            <PagerStyle AlwaysVisible="true" />
                            <ClientSettings Selecting-AllowRowSelect="true">
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <ClientEvents OnGridCreated="rgDoceboAPIUrl_OnGridCreated" OnCommand="rgDoceboAPIUrl_OnCommand" OnRowDataBound="rgDoceboAPIUrl_OnRowDataBound" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                ClientDataKeyNames="api_url,api_url_type,doc_api_url_id,api_url_req_method"
                                TableLayout="Fixed">
                                <NoRecordsTemplate>
                                    <center>
                                        No Records to Display
                                    </center>
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table width="100%" runat="server">
                                        <tr>
                                            <td style="width: 1px">
                                                <asp:ImageButton ID="ibAddNewRecordsAPIUrl" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Docebo API Url" OnClientClick="return ibAddNewRecordsAPIUrl(this)" />
                                            </td>
                                            <td style="white-space: nowrap">
                                                <asp:LinkButton ID="lbAddNewRecordsAPIUrl" runat="server"
                                                    Text="Add Docebo API Url" ToolTip="Add Docebo API Url" SkinID="NoBold" OnClientClick="return ibAddNewRecordsAPIUrl(this)"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 10px;">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 58px;">
                                                <asp:LinkButton ID="lnkDoceboFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkDoceboFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 20px;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    OnClientClick="return imgRefresh_OnClientClick(this);" Width="18px" Height="18px" ToolTip="Refresh" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridBoundColumn HeaderText="URL Type" DataField="api_url_type" UniqueName="api_url_type"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="10%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="10%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="URL" DataField="api_url" UniqueName="api_url"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="15%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="15%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="API URL Request Method" DataField="api_url_req_method" UniqueName="api_url_req_method"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="8%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="8%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridCheckBoxColumn DataField="api_url_has_params"
                                        CurrentFilterFunction="StartsWith" HeaderText="API URL Has Params?" SortExpression="api_url_has_params"
                                        AutoPostBackOnFilter="true" UniqueName="api_url_has_params">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="8%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbHasParamsFlg" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("api_url_has_params").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbHasParamsFlg_OnClientSelectedIndexChanged" Width="100%"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbHasParamsFlg" runat="server">
                                                <script type="text/javascript">
                                                    function rcbHasParamsFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("api_url_has_params", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("api_url_has_params", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                    </telerik:GridCheckBoxColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfClientID" runat="server" Value="" />
            <asp:HiddenField ID="hfApiUrlID" runat="server" Value="" />
            <asp:HiddenField ID="hfAdminPassword" runat="server" Value="" />
            <telerik:RadWindow ID="rwDoceboAPIUrl" runat="server" Modal="true" VisibleStatusbar="false" Behaviors="Move,Close"
                KeepInScreenBounds="true" Width="500px" Height="260px" OnClientClose="rwDoceboAPIUrl_OnClientClose">
                <ContentTemplate>
                    <table>
                        <tr>
                            <td style="padding-top: 10px; width: 200px">
                                <asp:Label ID="lblAPIType" Text="URL Type: " Font-Bold="true" runat="server"></asp:Label>
                            </td>
                            <td style="padding-top: 10px; padding-left: 2px;">
                                <telerik:RadTextBox ID="rtbAPIType" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="40"
                                    TabIndex="1" Width="180px" Style="text-align: left;" LabelWidth="60%" Resize="None">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfAPIType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvAPIType" runat="server" ControlToValidate="rtbAPIType"
                                    Display="Dynamic" ValidationGroup="vgDoceboAPIUrl" ForeColor="Red" ErrorMessage="Please enter API URL Type"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td style="padding-top: 10px; width: 200px">
                                <asp:Label ID="lblURL" runat="server" Text="URL: "></asp:Label>
                            </td>
                            <td style="padding-top: 10px; padding-left: 2px;">
                                <telerik:RadTextBox ID="rtbURL" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="4000"
                                    TabIndex="2" Width="180px" Style="text-align: left" LabelWidth="60%" Resize="None">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfURL" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvDoceboAPIUrl" runat="server" ControlToValidate="rtbURL"
                                    Display="Dynamic" ValidationGroup="vgDoceboAPIUrl" ForeColor="Red" ErrorMessage="Please enter Docebo API Url"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td style="padding-top: 10px; width: 200px">
                                <asp:Label ID="lblAPIReqMethod" runat="server" Text="API URL Request Method: "></asp:Label>
                            </td>
                            <td style="padding-top: 10px; padding-left: 2px;">
                                <telerik:RadComboBox ID="rcbAPIReqMethod" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                    ChangeTextOnKeyBoardNavigation="true" TabIndex="3" OnClientKeyPressing="OnClientKeyPressing" Width="180px">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="Select" Value="Select" Selected="true" />
                                        <telerik:RadComboBoxItem Text="GET" Value="GET" />
                                        <telerik:RadComboBoxItem Text="POST" Value="POST" />
                                        <telerik:RadComboBoxItem Text="PUT" Value="PUT" />
                                        <telerik:RadComboBoxItem Text="DELETE" Value="DELETE" />
                                    </Items>
                                </telerik:RadComboBox>

                                <asp:Label ID="lblrfAPIReqMethod" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvAPIReqMethod" runat="server" ControlToValidate="rcbAPIReqMethod"
                                    Display="Dynamic" InitialValue="Select" ValidationGroup="vgDoceboAPIUrl" ForeColor="Red" ErrorMessage="Please select API URL Request Method"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td style="padding-top: 10px; width: 200px">
                                <asp:Label ID="lblHasParams" runat="server" Text="API URL Has Params: "></asp:Label>
                            </td>
                            <td style="padding-top: 10px;">
                                <asp:CheckBox ID="cbHasParams" runat="server" TabIndex="5" Style="margin-left: -2px" />
                            </td>
                        </tr>
                        <tr>
                            <td colspan="3" align="center" style="width: 500px; padding-top: 10px; padding-left: 25px;">
                                <telerik:RadButton ID="rbRWDoceboURLSave" runat="server" Text="Save" AutoPostBack="false" TabIndex="6" ToolTip="Save" Width="80px" OnClientClicking="rbRWDoceboURLSave_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbRWDoceboURLCancel" runat="server" Text="Cancel" TabIndex="7" AutoPostBack="false" ToolTip="Cancel" Width="80px" OnClientClicked="rbRWDoceboURLCancel_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </div>
    </form>
</body>
</html>
