<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GroupCustomerService.aspx.vb"
    Inherits="GroupCustomerService" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucHistory.ascx" TagName="ucHistory" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmGrpCustService" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmGroupCustService" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpGroupCustService" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramGroupCustService" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblGrpCustService">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblGrpCustService" LoadingPanelID="ralpGroupCustService" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnGrpSel">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblGrpCustService" LoadingPanelID="ralpGroupCustService" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbGroupCustService" runat="server">
            <script language="javascript" type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                function imgFind_OnClientClick(sender) {
                    ucSearchGroup("", "N");
                    return false;
                }

                function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                    document.getElementById('<%= hfGroupId.ClientID %>').value = GrpID;
                    $find("<%= ucGroupForGrid.clientID %>" + "_rcbGroup").set_text(GrpNum);
                    $find("<%= rtbGrpName.ClientID %>").set_value(grpname);
                    document.getElementById("<%= btnGrpSel.ClientID%>").click();
                }


                function rgCustService_OnGridCreated(sender, args) {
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
                    var rgCustService = $find("<%= rgCustService.ClientID %>").GridDataDiv;
                    var dhCustService = $find("<%= rgCustService.ClientID %>").get_masterTableView().get_element().clientHeight;
                    var CustServiceDecidedHt = usableHt * 0.7;

                    if (CustServiceDecidedHt > dhCustService) {
                        rgCustService.style.height = dhCustService + 17 + "px";
                    }
                    else {
                        rgCustService.style.height = CustServiceDecidedHt + "px";
                    }
                    if ($find("<%= rgCustService.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        rgCustService.scrollTop = $find("<%= rgCustService.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgCustService_filterMenuShowing(sender, eventArgs) {
                    column = eventArgs.get_column();
                }

                function MenuShowing(sender, args) {
                    if (column == null) return;
                    var menu = sender;
                    var items = menu.get_items();
                    if (column.get_dataType() == "System.String") {
                        var i = 0;
                        while (i < items.get_count()) {
                            if (!(items.getItem(i).get_value() in { 'Custom': '' })) {
                                var item = items.getItem(i);
                                if (item != null)
                                    item.set_visible(true);
                            }
                            else {
                                var item = items.getItem(i);
                                if (item != null)
                                    item.set_visible(false);
                            }
                            i++;
                        }
                    }
                    if (column.get_dataType() == "System.DateTime") {
                        var j = 0;
                        if (column.get_uniqueName() == "CallTime") {
                            if (column.get_uniqueName() == "CallTime") {
                                while (j < items.get_count()) {
                                    if (!(items.getItem(j).get_value() in { 'NoFilter': '', 'GreaterThan': 'GreaterThan', 'LessThan': 'LessThan' })) {
                                        var item = items.getItem(j); if (item != null)
                                            item.set_visible(false);
                                    }
                                    else {
                                        var item = items.getItem(j);
                                        if (item != null)
                                            item.set_visible(true);
                                    }

                                    j++;
                                }
                            }
                        }

                    }
                    column = null;
                    menu.repaint();
                }

                function rcbCallTypeCode_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById('<%= hfResolve.ClientID %>').value = sender.get_selectedItem().get_attributes().getAttribute("Resolve");
                        document.getElementById('<%= hfOutCorres.ClientID %>').value = sender.get_selectedItem().get_attributes().getAttribute("OutCorres");
                        document.getElementById(sender.get_id().replace("rcbCallTypeCode", "lblEditResolver")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("UserName");
                        document.getElementById('<%= hfUserID.ClientID %>').value = sender.get_selectedItem().get_attributes().getAttribute("UserID");
                        var lblResolve = sender.get_selectedItem().get_attributes().getAttribute("Resolve");
                        if (lblResolve == "N") {
                            document.getElementById(sender.get_id().replace("rcbCallTypeCode", "lblStatus")).innerHTML = "RESOLVED";
                            document.getElementById('<%= hfCSTStatus.ClientID %>').value = "RESOLVED";
                        }
                        else if (lblResolve == "Y") {
                            document.getElementById(sender.get_id().replace("rcbCallTypeCode", "lblStatus")).innerHTML = "INITIATED";
                            document.getElementById('<%= hfCSTStatus.ClientID %>').value = "INITIATED";
                        }
                    }
                }

                function rcbCallTypeCode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById('<%= hfResolve.ClientID %>').value = "";
                        document.getElementById('<%= hfOutCorres.ClientID %>').value = "";
                        document.getElementById(sender.get_id().replace("rcbCallTypeCode", "lblEditResolver")).innerHTML = "";
                        document.getElementById('<%= hfUserID.ClientID %>').value = "";
                        document.getElementById(sender.get_id().replace("rcbCallTypeCode", "lblStatus")).innerHTML = "";
                        document.getElementById('<%= hfCSTStatus.ClientID %>').value = "";
                    }
                }

                function Group_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_value();
                        document.getElementById("btnGrpSel").click();
                    }
                }

                function Group_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                        document.getElementById("btnGrpSel").click();
                    }
                }

                function imgHistory_OnClientClick(ItemIndex, cst_call_id, RepComment) {
                    var rgCustService = $find("<%= rgCustService.ClientID %>").get_masterTableView();
                    rgCustService.clearSelectedItems();
                    rgCustService.get_dataItems()[ItemIndex].set_selected(true);
                    $find("<%= rtbRepComment.ClientID %>").set_value(RepComment);
                    ucHistory(cst_call_id);
                    return false;
                }

                function imgAddCustomerService_onClientClick(sender) {
                    if (document.getElementById("<%= hfGroupId.ClientId %>").value == "") {
                        alert("Please select a Group");
                        return false;
                    }
                }

                function rgCustService_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("vgGroupCustService")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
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

                function rcbComboBox_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                            sender.commitChanges();
                        }
                    }
                }

                function rtbRepComment_OnValueChanged(sender, args) {
                    var rtbRepComment = sender.get_value();
                    rtbRepComment = rtbRepComment.replace("<", " ");
                    rtbRepComment = rtbRepComment.replace(">", " ");
                    sender.set_value(rtbRepComment);
                }

                function rcbCallTypeCode_OnClientItemsRequested(sender, args) {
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

            </script>
        </telerik:RadScriptBlock>
        <table id="tblGrpCustService" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <asp:Button ID="btnGrpSel" runat="server" Style="display: none;" />
                    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                    <UC:ucHistory ID="ucHistory" runat="server" />
                    <asp:HiddenField ID="hfGroupId" runat="server" />
                    <asp:HiddenField ID="hfResolve" runat="server" />
                    <asp:HiddenField ID="hfOutCorres" runat="server" />
                    <asp:HiddenField ID="hfUserID" runat="server" />
                    <asp:HiddenField ID="hforgusrid" runat="server" />
                    <asp:HiddenField ID="hfCSTStatus" runat="server" />
                </td>
            </tr>
            <tr style="white-space: nowrap">
                <td>
                    <table width="100%">
                        <tr>
                            <td style="width: 3%;">
                                <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Groups" OnClientClick="return imgFind_OnClientClick(this);" />
                            </td>
                            <td style="width: 3%;">
                                <asp:Label ID="lblGrp" runat="server" Text="Group"></asp:Label>
                            </td>
                            <td style="width: 13%;">
                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td style="padding-left: 0px">
                                <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="50%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event)">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblCust" runat="server" Text="Customer Service Call"></asp:Label>
                    <table id="tblCustServ" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgCustService" runat="server" AllowSorting="True" AutoGenerateColumns="False"
                                    DataSourceID="sdsCustomerService" GroupPanelPosition="Top" AllowFilteringByColumn="false"
                                    Width="100%">
                                    <ValidationSettings ValidationGroup="vgGroupCustService" />
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                        <ClientEvents OnGridCreated="rgCustService_OnGridCreated" OnFilterMenuShowing="rgCustService_filterMenuShowing" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <FilterMenu OnClientShown="MenuShowing" />
                                    <MasterTableView EditMode="InPlace" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                        DataSourceID="sdsCustomerService" DataKeyNames="cst_call_id,OrgUser,CallTime,RepComment">
                                        <CommandItemSettings AddNewRecordText="Add CustomerService" />
                                        <CommandItemTemplate>
                                            <table id="tb1GrpCustomerServiceTmplte" runat="server" width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add Customer Service" OnClientClick="return imgAddCustomerService_onClientClick(this);"
                                                            CommandName="InitInsert" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddCustomerService_onClientClick(this);"
                                                            CommandName="InitInsert" Text="Add Customer Service "></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkCustomerServiceClearFilter" runat="server" Text="Clear Filter"
                                                            CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkCustomerServiceShowFilt" runat="server" Text="Show Filter"
                                                            CommandName="ShowFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="GrpCustServEditColumn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn ItemStyle-VerticalAlign="Top" UniqueName="History" AllowFiltering="false">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgHistory" runat="server" ToolTip="History" Width="18px" Height="18px"
                                                        CommandName="HistoryClick" ImageUrl="~/Picture/History.jpg" />
                                                </ItemTemplate>
                                                <HeaderStyle VerticalAlign="Top" Wrap="false" Width="50px"></HeaderStyle>
                                                <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CallType" DataType="System.String" FilterControlAltText="Filter CallType column"
                                                HeaderText="Call Type" SortExpression="CallType" UniqueName="CallType" AutoPostBackOnFilter="true"
                                                FilterControlWidth="80%">
                                                <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbCallTypeCode" runat="server" EnableLoadOnDemand="true"
                                                        SelectedValue='<%# Bind("CallType") %>' HighlightTemplatedItems="true" Filter="StartsWith"
                                                        TabIndex="1" DropDownWidth="800px" EmptyMessage="Select" ChangeTextOnKeyBoardNavigation="true"
                                                        OnClientItemsRequested="rcbCallTypeCode_OnClientItemsRequested" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                        MarkFirstMatch="true" Width="90%" DataTextField="Type" DataValueField="cst_call_typ_id"
                                                        OnClientSelectedIndexChanged="rcbCallTypeCode_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbCallTypeCode_OnClientDropDownClosed">
                                                        <WebServiceSettings Path="GroupCustomerService.aspx" Method="GetCallType">
                                                        </WebServiceSettings>
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 140px" align="left" valign="top">
                                                                        <asp:Label ID="lblhdrType" runat="server" Text="Type"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 300px;" align="left" valign="top">
                                                                        <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;" align="left" valign="top">
                                                                        <asp:Label ID="lblHdrResolve" runat="server" Text="Resolve?"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px" align="left" valign="top">
                                                                        <asp:Label ID="lblHdrOutCorres" runat="server" Text="Out Corres?"></asp:Label>
                                                                    </td>
                                                                    <td align="left">
                                                                        <asp:Label ID="lblHdrUserName" runat="server" Text="User Name"></asp:Label>
                                                                    </td>                                                                 
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 140px" align="left" valign="top">
                                                                            #= Text #
                                                                    </td>
                                                                    <td style="width: 300px;" align="left" valign="top">
                                                                            #= Attributes.Description #
                                                                    </td>
                                                                    <td style="width: 100px;" align="left" valign="top">
                                                                            #= Attributes.Resolve #
                                                                    </td>
                                                                    <td align="left" style="width: 100px" valign="top">
                                                                            #= Attributes.OutCorres #
                                                                    </td>
                                                                    <td align="left">
                                                                            #= Attributes.UserName #
                                                                    </td>
                                                                 </tr>
                                                              </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblCallTypes" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvCallType" runat="server" ControlToValidate="rcbCallTypeCode"
                                                        ErrorMessage="Please Select CallType" ValidationGroup="vgGroupCustService" Display="Dynamic"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblEditCalltypCode" runat="server" SkinID="NoBold" Text='<%# Eval("CallType") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItmCallTypCode" runat="server" SkinID="NoBold" Text='<%# Eval("CallType") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="160px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CalledBY" FilterControlAltText="Filter CalledBY column"
                                                HeaderText="Called By" SortExpression="CalledBY" UniqueName="CalledBY" DataType="System.String"
                                                AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbCalledBy" TabIndex="2" runat="server" Style="text-transform: uppercase"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="30" Text='<%# Bind("CalledBY") %>'
                                                        Width="100%">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItmCalledBy" runat="server" SkinID="NoBold" Text='<%# Eval("CalledBY") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ContactInfo" FilterControlAltText="Filter ContactInfo column"
                                                HeaderText="Contact Info" SortExpression="ContactInfo" UniqueName="ContactInfo"
                                                DataType="System.String" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbContact" runat="server" LabelWidth="40%" MaxLength="20"
                                                        Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Resize="None" TabIndex="3" Text='<%# Bind("ContactInfo") %>' Width="100%">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItmContact" runat="server" SkinID="NoBold" Text='<%# Eval("ContactInfo") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridDateTimeColumn DataField="CallTime" HeaderText="Call Time" DataFormatString="{0:MM-dd-yyyy hh:mm:ss tt}"
                                                FilterControlWidth="90%" HeaderStyle-Width="170px" DataType="System.DateTime"
                                                ReadOnly="true" PickerType="None" FilterDateFormat="MM-dd-yyyy hh:mm:ss tt" SortExpression="CallTime"
                                                UniqueName="CallTime" AutoPostBackOnFilter="false" FilterControlAltText="Filter CallTime column"
                                                ItemStyle-HorizontalAlign="Center">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="190px"
                                                    Wrap="False" />
                                                <ItemStyle Wrap="False" Width="190px" HorizontalAlign="Center" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridTemplateColumn DataField="Source" FilterControlAltText="Filter Source column"
                                                HeaderText="Source" SortExpression="Source" UniqueName="Source" DataType="System.String"
                                                AutoPostBackOnFilter="true">
                                                <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbSource" TabIndex="4" runat="server" MarkFirstMatch="true"
                                                        HighlightTemplatedItems="true" Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                        SelectedValue='<%# Bind("Source") %>' Width="75%">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="PHONE" Value="PHONE" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="MAIL" Value="MAIL" />
                                                            <telerik:RadComboBoxItem runat="server" Text="FAX" Value="FAX" />
                                                            <telerik:RadComboBoxItem runat="server" Text="EMAIL" Value="EMAIL" />
                                                            <telerik:RadComboBoxItem runat="server" Text="OTHER" Value="OTHER" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblCstSource" runat="server" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvSource" runat="server" ControlToValidate="rcbSource"
                                                        ValidationGroup="vgGroupCustomerService" Display="Dynamic" ErrorMessage="Please select Source"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblEditSource" runat="server" SkinID="NoBold" Text='<%# Eval("Source") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItmSource" runat="server" SkinID="NoBold" Text='<%# Eval("Source") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="Status" FilterControlAltText="Filter Status column"
                                                HeaderText="Status" SortExpression="Status" UniqueName="Status" DataType="System.String"
                                                AutoPostBackOnFilter="true">
                                                <InsertItemTemplate>
                                                    <asp:Label ID="lblStatus" runat="server" SkinID="NoBold"></asp:Label>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblStatus" runat="server" SkinID="NoBold" Text='<%# Eval("Status") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblStatus" runat="server" SkinID="NoBold" Text='<%# Eval("Status") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CsRep" FilterControlAltText="Filter CsRep column"
                                                HeaderText="CS Rep" SortExpression="CsRep" UniqueName="CsRep" DataType="System.String"
                                                AutoPostBackOnFilter="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItmCsRep" runat="server" SkinID="NoBold" Text='<%# Eval("CsRep") %>'></asp:Label>
                                                </ItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:Label ID="lblInsCsRep" runat="server" SkinID="NoBold"></asp:Label>
                                                </InsertItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="Resolver" FilterControlAltText="Filter Resolver column"
                                                HeaderText="Resolver" SortExpression="Resolver" UniqueName="Resolver" DataType="System.String"
                                                AutoPostBackOnFilter="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItmResolver" runat="server" SkinID="NoBold" Text='<%# Eval("Resolver") %>'></asp:Label>
                                                </ItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:Label ID="lblEditResolver" runat="server" SkinID="NoBold"></asp:Label>
                                                </InsertItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ResDate" DataType="System.DateTime" FilterControlAltText="Filter ResDate column"
                                                HeaderText="Res. Date" SortExpression="ResDate" UniqueName="ResDate" FilterControlWidth="80%"
                                                AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblEditResDate" runat="server" Text='<%# Bind("ResDate","{0:MM-dd-yyyy}" ) %>'
                                                        SkinID="NoBold">
                                                    </asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItmResDate" runat="server" SkinID="NoBold" Text='<%# Eval("ResDate", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ResolverComment" FilterControlAltText="Filter ResolverComment column"
                                                HeaderText="Resolver Comment" SortExpression="ResolverComment" UniqueName="ResolverComment"
                                                DataType="System.String" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblEditResCmt" runat="server" SkinID="NoBold" Text='<%# Eval("ResolverComment") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:Label ID="lblInsResCmt" runat="server" SkinID="NoBold"></asp:Label>
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItmResCmt" runat="server" SkinID="NoBold" Text='<%# Eval("ResolverComment") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                UniqueName="DeletCustColumn" Visible="True" ConfirmTextFormatString="Are you sure you want to delete Call Type- {0}?"
                                                ConfirmTextFields="CallType">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="50px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsCustomerService" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT 
                                                    csc.cst_call_id
                                                    , csc.cs_org_usr_id             OrgUser
	                                                , csct.cst_call_typ_code        CallType 		   
	                                                , csc.called_by			        CalledBY
	                                                , csc.contact_info		        ContactInfo
	                                                , csc.call_time			        CallTime	
	                                                , csc.cst_source		        Source
	                                                , csc.cst_status		        Status
	                                                , ou.username   		        CsRep
	                                                , rou.username  		        Resolver
	                                                , TRUNC(csc.resolved_date)		ResDate
	                                                , csc.resolver_comment		    ResolverComment
                                                    , csc.cs_rep_comment		    RepComment
                                                  FROM
	                                                customer_service_calls csc
	                                                JOIN cust_service_call_types csct ON ( csct.cst_call_typ_id = csc.cst_call_typ_id )
	                                                JOIN organization_users ou ON ( ou.org_usr_id = csc.cs_org_usr_id )
	                                                LEFT JOIN organization_users rou ON ( rou.org_usr_id = csc.resolv_org_usr_id ) 		
                                                  WHERE
	                                                csc.grp_id = :P_GRP_ID 
                                                  ORDER BY
	                                                csc.call_time desc">
                                    <SelectParameters>
                                        <asp:ControlParameter ControlID="hfGroupId" Name="P_GRP_ID" PropertyName="Value"
                                            DefaultValue="0" DbType="Int32" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                                <table id="tblRepComment" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblEditRepCmt" runat="server" Text="Comment"></asp:Label>
                                            <br />
                                            <telerik:RadTextBox ID="rtbRepComment" runat="server" MaxLength="4000" Width="100%"
                                                TextMode="MultiLine" TabIndex="10" Height="80px" ClientEvents-OnValueChanged="rtbRepComment_OnValueChanged"
                                                Style="text-transform: uppercase" Enabled="false">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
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
