<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ACHSetup.aspx.vb" Inherits="Admin_ACHSetup" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmAchSetup" runat="server">      
        <telerik:RadScriptManager ID="rsmACHSetup" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <div>
            <telerik:RadAjaxLoadingPanel ID="ralpACHSetup" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramACHSetup" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblACHSetup">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblACHSetup" LoadingPanelID="ralpACHSetup" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbSites" runat="server">
                <script language="javascript" type="text/javascript">
                    var AllowRowSelect = "Y";
                    var SelectedIndex;
                    var browserWinHeight;


                    function pageLoad() {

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

                        rgAchEntities_OnGridCreated();
                        rgOriginInfo_OnGridCreated();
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

                    function radgrid_OnRowClick(sender, args) {
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                        }
                    }

                    function radgrid_OnRowSelecting(sender, args) {
                        if (AllowRowSelect == "Y") {
                            if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                                alert("Please save or cancel the Changes");
                                sender.ClientSettings.EnablePostBackOnRowClick = false;
                                args.set_cancel(true);
                                AllowRowSelect = "N";
                                sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                                AllowRowSelect = "Y"
                            }
                        }
                    }

                    function AddNewButton_OnClientClick(sender, args) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please Save or Cancel the changes");
                            return false;
                        }
                    }

                    function rgOriginInfo_AddNewButton_OnClientClick(sender, args) {

                        if ($find("rgAchEntities").get_selectedItems().length == 0) {
                            alert("Please select ACH Entity");
                            return false;
                        }

                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please Save or Cancel the changes");
                            return false;
                        }
                    }

                    function radgrid_OnCommand(sender, args) {
                        if (args.get_commandName() == "Edit") {
                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                                alert("Please Save or Cancel the changes");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function rgAchEntities_OnCommand(sender, args) {
                        if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                            if (!Page_ClientValidate("ACHEntities")) {
                                return false;
                            }
                        }
                        if ((args.get_commandName() == "Edit") || (args.get_commandName() == "Filter") || (args.get_commandName() == "Sort")) {
                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                                alert("Please Save or Cancel the changes");
                                args.set_cancel(true);
                            }
                        }
                    }


                    function rgOriginInfo_OnCommand(sender, args) {
                        if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                            if (!Page_ClientValidate("ACHOriginInfo")) {
                                return false;
                            }
                        }
                        if ((args.get_commandName() == "Edit") || (args.get_commandName() == "Filter") || (args.get_commandName() == "Sort")) {
                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                                alert("Please Save or Cancel the changes");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function rgAchEntities_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgAchEntities.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.2;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgAchEntities.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgAchEntities.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgAchEntities.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgAchEntities.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgAchEntities.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }

                        }
                    }



                    function rgOriginInfo_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgOriginInfo.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.2;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgOriginInfo.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgOriginInfo.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgOriginInfo.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgOriginInfo.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgOriginInfo.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }


                    function rgAchBanks_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgAchBanks.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.5;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgAchBanks.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgAchBanks.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgAchBanks.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgAchBanks.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgAchBanks.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }
                    window.onresize = function () {
                        rgAchBanks_OnGridCreated($find("<%= rgAchBanks.ClientID%>"), ' ');
                    }
                    function rgAchBanks_OnCommand(sender, args) {                    
                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("ACHBanks")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                    }

                    function rcbAccCode_OnClientSelectedIndexChanged(sender, eventArgs) {
                        if (sender.get_value() != "") {
                            document.getElementById("<%= hfBankId.ClientID %>").value = $telerik.findElement(eventArgs.get_item().get_element(), "lblAccCdeBankAccID").innerHTML;
                            $find(sender.get_id().replace("rcbAccCode", "rtbAccNum")).set_value($telerik.findElement(eventArgs.get_item().get_element(), "lbAccCdelAccountNum").innerHTML);
                            $find(sender.get_id().replace("rcbAccCode", "rtbAccDesc")).set_value($telerik.findElement(eventArgs.get_item().get_element(), "lblAccCdeDescription").innerHTML);
                        }
                    }

                    function rcbAccCode_OnClientDropDownClosed(sender, eventArgs) {
                        if (sender.get_value() == "") {
                            document.getElementById("<%= hfBankId.ClientID %>").value = "";
                            $find(sender.get_id().replace("rcbAccCode", "rtbAccNum")).set_value("");
                            $find(sender.get_id().replace("rcbAccCode", "rtbAccDesc")).set_value("");
                        }
                    }

                    //    =====================================================    ACH Banks  ==============================================================
                    //    =====================================================    Invoice  ==============================================================
                      function rcbInsEntityCodeInvoice_OnClientDropDownClosed(sender, eventArgs) {
                    if (sender.get_value() == "") {                       
                        $find(sender.get_id().replace("rcbEntityCodeInvoice", "rcbInvBnk")).clearSelection();
                    }
                }                 

                  

                    //    =====================================================    EEDD  ==============================================================                 

                    

                    function rcbEntityCodeEEDD_OnClientDropDownClosed(sender, eventArgs) {
                        if (sender.get_value() == "") {
                            $find(sender.get_id().replace("rcbEntityCodeEEDD", "rcbEEDDBnk")).clearSelection();

                        }
                    }

                    //    =====================================================    Other  ==============================================================

                    function rcbEntityCodeOther_OnClientDropDownClosed(sender, eventArgs) {
                        if (sender.get_value() == "") {
                            $find(sender.get_id().replace("rcbEntityCodeOther", "rcbOtherBnk")).clearSelection();
                        }
                    }


                    //    ===================================================== Invol     ==============================================================


                    function rcbEntityCodeInvoluntary_OnClientDropDownClosed(sender, eventArgs) {
                        if (sender.get_value() == "") {
                            $find(sender.get_id().replace("rcbEntityCodeInvoluntary", "rcbInvolBnk")).clearSelection();
                        }
                    }

                    //    ===================================================== Vendor     ==============================================================
                                                       

                    function rcbEntityCodeVendor_OnClientDropDownClosed(sender, eventArgs) {
                        if (sender.get_value() == "") {
                            $find(sender.get_id().replace("rcbEntityCodeVendor", "rcbVendorBnk")).clearSelection();
                        }
                    }

                    //===================================================== Tax     ==============================================================
                  
                    function rcbEntityCodeTax_OnClientDropDownClosed(sender, eventArgs) {
                        if (sender.get_value() == "") {
                            $find(sender.get_id().replace("rcbEntityCodeTax", "rcbTaxBnk")).clearSelection();
                        }
                    }
                    //===================================================== Flex     ==============================================================
                          function rcbEntityCodeFlex_OnClientDropDownClosed(sender, eventArgs) {
                        if (sender.get_value() == "") {
                           
                            $find(sender.get_id().replace("rcbEntityCodeFlex", "rcbFlexBnk")).clearSelection();
                        }
                    }
                    //===================================================== Premium    ==============================================================
                    
                    function rcbEntityCodePremium_OnClientDropDownClosed(sender, eventArgs) {
                        if (sender.get_value() == "") {                           
                            $find(sender.get_id().replace("rcbEntityCodePremium", "rcbPremiumBnk")).clearSelection();
                        }
                    }
                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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
                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_text(sender.get_highlightedItem().get_text());
                            }
                        }
                    }

                    function rtsACHSetup_OnClientTabSelecting(sender, args) {

                        var tabStrip = $find("<%= rtsACHSetup.ClientID %>");
                    if (tabStrip.get_selectedTab().get_text() == "ACH Entities") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please Save or Cancel the changes");
                            args.set_cancel(true);
                            return false;
                        }
                    }

                    if (tabStrip.get_selectedTab().get_text() == "ACH Banks") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                                alert("Please Save or Cancel the changes");
                                args.set_cancel(true);
                                return false;
                            }
                        }
                    }


                    function imgRefresh_OnClientClick(sender) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please Save or Cancel the changes");
                            return false;
                        }
                    }


                </script>
            </telerik:RadScriptBlock>
            <table id="tblACHSetup" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadTabStrip ID="rtsACHSetup" runat="server" ResolvedRenderMode="Classic"
                            OnClientTabSelecting="rtsACHSetup_OnClientTabSelecting" OnTabClick="rtsACHSetup_TabClick"
                            SelectedIndex="0" Width="100%" MultiPageID="rmpACHSetup">
                            <Tabs>
                                <telerik:RadTab runat="server" Text="ACH Entities" PageViewID="rpvACHEntities" PostBack="true"
                                    Selected="True">
                                </telerik:RadTab>
                                <telerik:RadTab runat="server" Text="ACH Banks" PageViewID="rpvACHBanks" PostBack="true">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                        <telerik:RadMultiPage ID="rmpACHSetup" runat="server" ResolvedRenderMode="Classic"
                            SelectedIndex="0">
                            <telerik:RadPageView ID="rpvACHEntities" runat="server">
                                <table width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <br />
                                            <telerik:RadGrid ID="rgAchEntities" runat="server" DataSourceID="edsACHEntities"
                                                Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowSorting="true"
                                                AllowAutomaticDeletes="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true">
                                                <ClientSettings EnablePostBackOnRowClick="true">
                                                    <Selecting AllowRowSelect="True" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="100px" FrozenColumnsCount="2" />
                                                    <ClientEvents OnGridCreated="rgAchEntities_OnGridCreated" OnCommand="rgAchEntities_OnCommand"
                                                        OnRowSelecting="radgrid_OnRowSelecting" OnRowClick="radgrid_OnRowClick" />
                                                </ClientSettings>
                                                <ValidationSettings ValidationGroup="ACHEntities" />
                                                <MasterTableView AutoGenerateColumns="False" DataSourceID="edsACHEntities" EditMode="InPlace"
                                                    CommandItemDisplay="Top" DataKeyNames="ACH_ENTITY_ID">
                                                    <CommandItemSettings AddNewRecordText="Add ACH Entities" RefreshText="" />
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td>
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add ACH Entities" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add ACH Entities" CommandName="InitInsert"
                                                                        ToolTip="Add ACH Entities" OnClientClick="return AddNewButton_OnClientClick(this);"
                                                                        SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="95%" style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                        OnClientClick="return imgRefresh_OnClientClick(this);" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td width="10px"></td>
                                                                <td align="right" width="95%" style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                        OnClientClick="return imgRefresh_OnClientClick(this);" CommandName="ShowFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td width="10px"></td>
                                                                <td align="right" width="95%" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        OnClientClick="return imgRefresh_OnClientClick(this);" Width="18px" Height="18px"
                                                                        ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditACHEntities">
                                                            <HeaderStyle Width="60px" VerticalAlign="Top" />
                                                            <ItemStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="ACH_ENTITY_CODE" FilterControlAltText="Filter ACH_ENTITY_CODE column"
                                                            HeaderText="Code" SortExpression="ACH_ENTITY_CODE" UniqueName="ACH_ENTITY_CODE"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbACHEntCode" runat="server" Text='<%# Bind("ACH_ENTITY_CODE") %>'
                                                                    Style="text-transform: uppercase;" Width="80%" TabIndex="1" MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfvACHEntCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvACHEntCode" runat="server" ErrorMessage="Please enter Code"
                                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rtbACHEntCode" ValidationGroup="ACHEntities"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblACHEntCode" runat="server" Text='<%# Eval("ACH_ENTITY_CODE") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DESTINATION_NAME" FilterControlAltText="Filter DESTINATION_NAME column"
                                                            HeaderText="Destination Name" SortExpression="DESTINATION_NAME" UniqueName="DESTINATION_NAME"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDestName" runat="server" Text='<%# Bind("DESTINATION_NAME") %>'
                                                                    Style="text-transform: uppercase;" Width="80%" TabIndex="2" MaxLength="23" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfvDestName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvDestName" runat="server" ErrorMessage="Please enter Destination Name"
                                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rtbDestName" ValidationGroup="ACHEntities"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDestName" runat="server" Text='<%# Eval("DESTINATION_NAME") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DESTINATION_ROUTING_NUM" FilterControlAltText="Filter DESTINATION_ROUTING_NUM column"
                                                            HeaderText="Destination Routing Num" SortExpression="DESTINATION_ROUTING_NUM"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="DESTINATION_ROUTING_NUM">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbRoutNum" runat="server" Text='<%# Bind("DESTINATION_ROUTING_NUM") %>'
                                                                    NumberFormat-GroupSeparator="" TabIndex="3" Width="80%" MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    <NumberFormat DecimalDigits="0" />
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblrfvDestRoutNum" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvDestRoutNum" runat="server" ErrorMessage="Please enter Destination Routing Num"
                                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rntbRoutNum" ValidationGroup="ACHEntities"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDestRoutNum" runat="server" Text='<%# Eval("DESTINATION_ROUTING_NUM") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="OFFSET_REQUIRED_FLAG" FilterControlAltText="Filter OFFSET_REQUIRED_FLAG column"
                                                            HeaderText="Offset Required?" AllowFiltering="True" SortExpression="OFFSET_REQUIRED_FLAG"
                                                            UniqueName="OFFSET_REQUIRED_FLAG">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbAOffsetRequired" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("OFFSET_REQUIRED_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbAOffsetRequired_OnClientSelectedIndexChanged"
                                                                    EnableLoadOnDemand="true" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbOffsetRequired" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbAOffsetRequired_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("OFFSET_REQUIRED_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("OFFSET_REQUIRED_FLAG", args.get_item().get_value(), "EqualTo");

                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="chkOffsetReqFlag" runat="server" Checked='<%# IIF(Eval("OFFSET_REQUIRED_FLAG")="Y","True","False") %>'
                                                                    TabIndex="4" />
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="chkOffsetReqFlag" runat="server" TabIndex="4" Checked="true" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="chkOffsetReqFlag" runat="server" Checked='<%# IIF(Eval("OFFSET_REQUIRED_FLAG")="Y","True","False") %>'
                                                                    Enabled="false" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="true" Width="150px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="STRIP_CRLF_FLAG" FilterControlAltText="Filter STRIP_CRLF_FLAG column"
                                                            HeaderText="Strip CRLF?" SortExpression="STRIP_CRLF_FLAG" AllowFiltering="True"
                                                            UniqueName="STRIP_CRLF_FLAG">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbStripCRLF" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("STRIP_CRLF_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbStripCRLF_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                    EnableLoadOnDemand="true" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbStripCRLF" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbStripCRLF_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("STRIP_CRLF_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("STRIP_CRLF_FLAG", args.get_item().get_value(), "EqualTo");

                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="chkStrpCrlfFlag" runat="server" Checked='<%# IIF(Eval("STRIP_CRLF_FLAG")="Y","True","False") %>'
                                                                    TabIndex="5" />
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="chkStrpCrlfFlag" runat="server" TabIndex="5" Checked="true" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="chkStrpCrlfFlag" runat="server" Checked='<%# IIF(Eval("STRIP_CRLF_FLAG")="Y","True","False") %>'
                                                                    Enabled="false" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="true" Width="150px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="ACH_ORIGIN_NAME" FilterControlAltText="Filter ACH_ORIGIN_NAME column"
                                                            AutoPostBackOnFilter="true" HeaderText="Default Origin Name" SortExpression="ACH_ORIGIN_NAME"
                                                            UniqueName="ACH_ORIGIN_NAME" FilterControlWidth="70%">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbAchOrgName" runat="server" Text='<%# Bind("ACH_ORIGIN_NAME") %>'
                                                                    Width="80%" TabIndex="6" MaxLength="23" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfvAchOrgName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvAchOrgName" runat="server" ErrorMessage="Please enter Default Origin Name"
                                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rtbAchOrgName" ValidationGroup="ACHEntities"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAchOrgName" runat="server" Text='<%# Eval("ACH_ORIGIN_NAME") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="ACH_ORIGIN_ID" FilterControlAltText="Filter ACH_ORIGIN_ID column"
                                                            AutoPostBackOnFilter="true" HeaderText="Default Origin ID" SortExpression="ACH_ORIGIN_ID"
                                                            UniqueName="ACH_ORIGIN_ID" FilterControlWidth="70%">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbOriginId" runat="server" Text='<%# Bind("ACH_ORIGIN_ID") %>'
                                                                    NumberFormat-GroupSeparator="" TabIndex="7" Width="80%" MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    <NumberFormat DecimalDigits="0" />
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblrfvAchOrgnId" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvAchOrgnId" runat="server" ErrorMessage="Please enter Default Origin ID"
                                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rntbOriginId" ValidationGroup="ACHEntities"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAchOrgnId" runat="server" Text='<%# Eval("ACH_ORIGIN_ID") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteACHEntities" ConfirmTextFormatString="Are you sure you want to delete the ACH Entity : {0} ?"
                                                            ConfirmTextFields="ACH_ENTITY_CODE">
                                                            <HeaderStyle Width="60px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="60px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsACHEntities" runat="server" ConnectionString="name=AdminPayrollEntities"
                                                DefaultContainerName="AdminPayrollEntities" EnableFlattening="False" EntitySetName="ACH_ENTITIES"
                                                OrderBy="it.ACH_ENTITY_CODE" EnableInsert="true" EnableDelete="true" EnableUpdate="true">
                                                <InsertParameters>
                                                    <asp:Parameter Name="STRIP_CRLF_FLAG" DbType="String" />
                                                    <asp:Parameter Name="OFFSET_REQUIRED_FLAG" DbType="String" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:Parameter Name="OFFSET_REQUIRED_FLAG" DbType="String" />
                                                    <asp:Parameter Name="STRIP_CRLF_FLAG" DbType="String" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <br />
                                            <asp:Label ID="lblOriginInfo" runat="server" Text="Origin Info"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgOriginInfo" runat="server" DataSourceID="edsOriginInfo" GroupPanelPosition="Top"
                                                ResolvedRenderMode="Classic" AllowSorting="true" AllowAutomaticDeletes="true"
                                                AllowAutomaticInserts="true" AllowAutomaticUpdates="true">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="True" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="100px" />
                                                    <ClientEvents OnGridCreated="rgOriginInfo_OnGridCreated" OnCommand="rgOriginInfo_OnCommand"
                                                        OnRowSelecting="radgrid_OnRowSelecting" OnRowClick="radgrid_OnRowClick" />
                                                </ClientSettings>
                                                <ValidationSettings ValidationGroup="ACHOriginInfo" />
                                                <MasterTableView AutoGenerateColumns="False" DataSourceID="edsOriginInfo" EditMode="InPlace"
                                                    CommandItemDisplay="Top" DataKeyNames="ACH_ORIG_INFO_ID">
                                                    <CommandItemSettings AddNewRecordText="Add Origin Info" RefreshText="" />
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td>
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add Origin Info" CommandName="InitInsert" OnClientClick="return rgOriginInfo_AddNewButton_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Origin Info" CommandName="InitInsert"
                                                                        ToolTip="Add Origin Info" SkinID="NoBold" OnClientClick="return rgOriginInfo_AddNewButton_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="95%" style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                        OnClientClick="return imgRefresh_OnClientClick(this);" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td width="10px"></td>
                                                                <td align="right" width="95%" style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                        OnClientClick="return imgRefresh_OnClientClick(this);" CommandName="ShowFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td width="10px"></td>
                                                                <td align="right" width="95%" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        OnClientClick="return imgRefresh_OnClientClick(this);" Width="18px" Height="18px"
                                                                        ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditOriginInfo">
                                                            <HeaderStyle Width="60px" VerticalAlign="Top" />
                                                            <ItemStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="ACH_ORIGIN_NAME" FilterControlAltText="Filter ACH_ORIGIN_NAME column"
                                                            AutoPostBackOnFilter="true" HeaderText="Origin Name" SortExpression="ACH_ORIGIN_NAME"
                                                            UniqueName="ACH_ORIGIN_NAME" FilterControlWidth="70%">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbAchOriginName" runat="server" Text='<%# Bind("ACH_ORIGIN_NAME") %>'
                                                                    Style="text-transform: uppercase;" Width="80%" TabIndex="1" MaxLength="23" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfvAchOriginName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvAchOriginName" runat="server" ErrorMessage="Please enter Origin Name"
                                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rtbAchOriginName" ValidationGroup="ACHOriginInfo"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblOriginName" runat="server" Text='<%# Eval("ACH_ORIGIN_NAME") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="ACH_ORIGIN_ID" FilterControlAltText="Filter ACH_ORIGIN_ID column"
                                                            HeaderText="Origin ID" SortExpression="ACH_ORIGIN_ID" UniqueName="ACH_ORIGIN_ID"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbOriginId" runat="server" Text='<%# Bind("ACH_ORIGIN_ID") %>'
                                                                    NumberFormat-GroupSeparator="" TabIndex="2" Width="80%" MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    <NumberFormat DecimalDigits="0" />
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblrfvAchOriginId" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvAchOriginId" runat="server" ErrorMessage="Please enter Origin ID"
                                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rntbOriginId" ValidationGroup="ACHOriginInfo"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAchOriginId" runat="server" Text='<%# Eval("ACH_ORIGIN_ID") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                                            <ItemStyle Font-Bold="False" HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS.BNK_ACC_CODE" FilterControlAltText="Filter BANK_ACCOUNTS.BNK_ACC_CODE column"
                                                            HeaderText="Bank Account" FilterControlWidth="70%" SortExpression="BANK_ACCOUNTS.BNK_ACC_CODE"
                                                            AutoPostBackOnFilter="true" UniqueName="BANK_ACCOUNTS.BNK_ACC_CODE">
                                                            <InsertItemTemplate>
                                                                <telerik:RadComboBox ID="rcbAccCode" runat="server" DataTextField="BNK_ACC_CODE"
                                                                    EnableLoadOnDemand="True" OnClientSelectedIndexChanged="rcbAccCode_OnClientSelectedIndexChanged"
                                                                    MarkFirstMatch="true" SelectedValue='<%# Bind("BNK_ACC_ID") %>' DataValueField="BNK_ACC_ID"
                                                                    DataSourceID="edsBankAccounts" TabIndex="3" DropDownWidth="590px" EmptyMessage="Select"
                                                                    OnClientDropDownClosed="rcbAccCode_OnClientDropDownClosed" Width="80%" Height="150px"
                                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" HighlightTemplatedItems="true"
                                                                    ChangeTextOnKeyBoardNavigation="true">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 170px;" align="left">
                                                                                    <asp:Label ID="lblHdrBankAccount" runat="server" Text="Bank Account"></asp:Label>
                                                                                </td>
                                                                                <td style="width: 170px;" align="left">
                                                                                    <asp:Label ID="lblHdrAccountNum" runat="server" Text="Account Num"></asp:Label>
                                                                                </td>
                                                                                <td style="width: 250px;" align="left">
                                                                                    <asp:Label ID="lblHdrAccDescription" runat="server" Text="Description"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 170px;">
                                                                                    <asp:Label ID="lblBankAccount" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_CODE") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="width: 170px;">
                                                                                    <asp:Label ID="lbAccCdelAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_NUM") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="width: 250px;">
                                                                                    <asp:Label ID="lblAccCdeDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="display: none;">
                                                                                    <asp:Label ID="lblAccCdeBankAccID" runat="server" Text='<%# Eval("BNK_ACC_ID") %>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblrfvAccCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvAccCode" runat="server" ErrorMessage="Please select Bank Account"
                                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rcbAccCode" ValidationGroup="ACHOriginInfo"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblOtherDed" runat="server" Text='<%# Eval("BANK_ACCOUNTS.BNK_ACC_CODE") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblOtherDed" runat="server" Text='<%# Eval("BANK_ACCOUNTS.BNK_ACC_CODE") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" VerticalAlign="Top"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS.BNK_ACC_NUM" FilterControlAltText="Filter BANK_ACCOUNTS.BNK_ACC_NUM column"
                                                            HeaderText="Account Num" SortExpression="BANK_ACCOUNTS.BNK_ACC_NUM" UniqueName="BANK_ACCOUNTS.BNK_ACC_NUM"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbAccNum" ReadOnly="true" Text='<%# Eval("BANK_ACCOUNTS.BNK_ACC_NUM") %>'
                                                                    runat="server" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <telerik:RadTextBox ID="rtbAccNum" ReadOnly="true" runat="server" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAccNum" runat="server" Text='<%# Eval("BANK_ACCOUNTS.BNK_ACC_NUM") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                                            <ItemStyle Font-Bold="False" HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS.DESCRIPTION" FilterControlAltText="Filter BANK_ACCOUNTS.DESCRIPTION column"
                                                            HeaderText="Description" SortExpression="BANK_ACCOUNTS.DESCRIPTION" UniqueName="BANK_ACCOUNTS.DESCRIPTION"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbAccDesc" ReadOnly="true" Text='<%# Eval("BANK_ACCOUNTS.DESCRIPTION") %>'
                                                                    runat="server" Width="95%" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <telerik:RadTextBox ID="rtbAccDesc" ReadOnly="true" runat="server" Width="95%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("BANK_ACCOUNTS.DESCRIPTION") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="30%" />
                                                            <ItemStyle Font-Bold="False" HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteOriginInfo" ConfirmTextFormatString="Are you sure you want to delete the Origin Info : {0} ?"
                                                            ConfirmTextFields="ACH_ORIGIN_NAME">
                                                            <HeaderStyle Width="60px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="60px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsOriginInfo" runat="server" ConnectionString="name=AdminPayrollEntities"
                                                DefaultContainerName="AdminPayrollEntities" EnableFlattening="False" EntitySetName="ACH_ORIGIN_INFO"
                                                OrderBy="it.ACH_ORIGIN_NAME" EnableInsert="true" EnableDelete="true" EnableUpdate="true"
                                                Include="BANK_ACCOUNTS">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="rgAchEntities" Name="ACH_ENTITY_ID" DbType="Int32"
                                                        PropertyName="SelectedValue" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:ControlParameter ControlID="rgAchEntities" Name="ACH_ENTITY_ID" DbType="Int32"
                                                        PropertyName="SelectedValue" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                            <asp:EntityDataSource ID="edsBankAccounts" runat="server" ConnectionString="name=AdminPayrollEntities"
                                                DefaultContainerName="AdminPayrollEntities" EnableFlattening="False" EntitySetName="BANK_ACCOUNTS"
                                                OrderBy="it.BNK_ACC_CODE">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:HiddenField ID="hfBankId" runat="server" />
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvACHBanks" runat="server">
                                <table>
                                    <tr>
                                        <td>
                                            <br />
                                            <asp:Label ID="lblAchbanks" runat="server" Text="ACH Banks"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                                <table id="tblACHBank" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgAchBanks" runat="server" DataSourceID="sdsAchBanks" GroupPanelPosition="Top"
                                                AllowSorting="true" AllowFilteringByColumn="false" AllowAutomaticDeletes="true" 
                                                AllowPaging="True" Width="100%" >
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgAchBanks_OnGridCreated" OnCommand ="rgAchBanks_OnCommand"/>
                                                    <Selecting AllowRowSelect="True" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                                                </ClientSettings>
                                                <ValidationSettings ValidationGroup="ACHBanks" />
                                                <MasterTableView AutoGenerateColumns="False" DataSourceID="sdsAchBanks" EditMode="InPlace"
                                                    AllowPaging="false" Width="100%" DataKeyNames="ach_method_id,invoice_ach_entity_id,ee_dd_ach_entity_id,invol_ach_entity_id,other_ach_entity_id,vendor_ach_entity_id,tax_ach_entity_id,flex_ach_entity_id,premium_ach_entity_id,invoice_bnk_acc_id,ee_dd_bnk_acc_id,invol_bnk_acc_id,other_bnk_acc_id,vendor_bnk_acc_id,tax_bnk_acc_id,flex_bnk_acc_id,premium_bnk_acc_id" CommandItemDisplay="Top">
                                                    <CommandItemSettings AddNewRecordText="Add ACH Banks" RefreshText="" />
                                                    <CommandItemTemplate>
                                                        <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add ACH Banks"
                                                                        SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkRptClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkRptFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditACHBanks">
                                                            <HeaderStyle Width="60px" VerticalAlign="Top" />
                                                            <ItemStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="description" FilterControlAltText="Filter description column"
                                                            HeaderText="Description" SortExpression="description" UniqueName="description"
                                                            FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDesc" runat="server" Text='<%# Eval("description") %>'
                                                                    Width="95%" Style="text-transform: uppercase;" TextMode="MultiLine" TabIndex="1"
                                                                    MaxLength="255">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfvDesc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ErrorMessage="Please enter Description"
                                                                    ValidationGroup="ACHBanks" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbDesc"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                         <ItemTemplate>
                                                                <asp:Label ID="lblDesc" runat="server" Text='<%# Bind("description") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="400px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="400px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="active_flag" FilterControlAltText="Filter active_flag column"
                                                            AllowFiltering="True" HeaderText="Active?" SortExpression="active_flag" UniqueName="active_flag">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbActive" runat="server" Width="80%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("active_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbActive_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                    Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbActive" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbActive_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "EqualTo");

                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="chkActiveFlag" runat="server" Checked='<%# IIf(Eval("active_flag") = "Y", "True", "False") %>'
                                                                    TabIndex="2" />
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="chkActiveFlag" runat="server" Checked='<%# IIf(Eval("active_flag") = "Y", "True", "False") %>'
                                                                    Enabled="false" />
                                                            </ItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="chkActiveFlag" runat="server" TabIndex="2" Checked="true" />
                                                            </InsertItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridTemplateColumn>
                                                      <telerik:GridTemplateColumn DataField="invoice_ach_entity_code" FilterControlAltText="Filter invoice_ach_entity_code column"
                                                            HeaderText="Fees" SortExpression="invoice_ach_entity_code" FilterControlWidth="70%"
                                                            AutoPostBackOnFilter="true" UniqueName="invoice_ach_entity_code">                                                        
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbInsEntityCodeInvoice" runat="server" DataValueField="ach_entity_id"   
                                                                    AutoPostBack="true"  DataTextField="ach_entity_code" OnClientDropDownClosed="rcbInsEntityCodeInvoice_OnClientDropDownClosed"
                                                                    MarkFirstMatch="true" DataSourceID="sdsFeesAchEntitiesMethods" DropDownWidth="320px"  
                                                                    TabIndex="2" EnableLoadOnDemand="true" OnSelectedIndexChanged="rcbInsEntityCodeInvoice_OnSelectedIndexChanged"
                                                                    Width="80%" Height="250px" OnClientKeyPressing="OnClientKeyPressing" EmptyMessage="Select"
                                                                    Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 100px;" align="left">
                                                                                    <asp:Label ID="lblHdrAccountbnNum" runat="server" Text=" Code "></asp:Label>
                                                                                </td>
                                                                                <td width="10px"></td>
                                                                                <td style="width: 200px;" align="left">
                                                                                    <asp:Label ID="lblHdrAccDescription" runat="server" Text=" Name "></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 100px;">
                                                                                    <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("ach_entity_code") %>'></asp:Label>
                                                                                </td>
                                                                                <td width="10px"></td>
                                                                                <td style="width: 200px;">
                                                                                    <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("destination_name") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="display: none;">
                                                                                    <asp:Label ID="lblAchEntInvoice" runat="server" Text='<%# Eval("ach_entity_id") %>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblrfvEntityCodeInvoice" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvEntityCodeInvoice" runat="server" ErrorMessage="Please select Fees"
                                                                    ValidationGroup="ACHBanks" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbInsEntityCodeInvoice"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAcHInvoice" runat="server" Text='<%# Bind("invoice_ach_entity_code") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                        </telerik:GridTemplateColumn>                                                     

                                                        <telerik:GridTemplateColumn DataField="invoice_bnk_acc_code" FilterControlAltText="Filter invoice_bnk_acc_code column"
                                                        HeaderText="Fees Bank (CR)" SortExpression="invoice_bnk_acc_code" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" UniqueName="invoice_bnk_acc_code">                                                    
                                                        <EditItemTemplate>
                                                           <telerik:RadComboBox ID="rcbInsInvBnk" runat="server" DataTextField="bnk_acc_code" MarkFirstMatch="true"
                                                                DataValueField="invoice_bnk_acc_id"  EmptyMessage="Select"                                                           
                                                                EnableLoadOnDemand="true" DataSourceID="sdsFeesbankAccntsInvoice" DropDownWidth="480px" 
                                                              TabIndex="3"  
                                                                Width="80%" Height="250px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                                HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrBankAccount" runat="server" Text="Bank Account">
                                                                                </asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrAccountNum" runat="server" Text="Account Num"></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 250px;" align="left">
                                                                                <asp:Label ID="lblHdrAccDescription" runat="server" Text="Description"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblBankAccount" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_code") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_num") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 250px;">
                                                                                <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                                            </td>
                                                                            <td style="display: none;">
                                                                                <asp:Label ID="lblInvBankAccId" runat="server" Text='<%# Eval("invoice_bnk_acc_id") %>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblrfvInvBnk" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                            <asp:RequiredFieldValidator ID="rfvInvBnk" runat="server" ErrorMessage="Please select Fees Bank (CR)"
                                                                ValidationGroup="ACHBanks" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbInsInvBnk"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInvBnk" runat="server" Text='<%# Bind("invoice_bnk_acc_code") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                          <telerik:GridTemplateColumn DataField="ee_dd_ach_entity_code" FilterControlAltText="Filter ee_dd_ach_entity_code column"
                                                        HeaderText="EE DD" SortExpression="ee_dd_ach_entity_code" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" UniqueName="ee_dd_ach_entity_code">                                                     
                                                        <EditItemTemplate>
                                                              <telerik:RadComboBox ID="rcbEntityCodeEEDD" runat="server" DataTextField="ach_entity_code" EmptyMessage="Select"
                                                                AutoPostBack="true" 
                                                                MarkFirstMatch="true" DataValueField="ach_entity_id" DataSourceID="sdsFeesAchEntitiesMethods"
                                                                OnClientDropDownClosed="rcbEntityCodeEEDD_OnClientDropDownClosed" DropDownWidth="320px"
                                                                Height="250px" OnSelectedIndexChanged="rcbEntityCodeEEDD_OnSelectedIndexChanged"
                                                                 TabIndex="4" EnableLoadOnDemand="true"
                                                                 Width="80%" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                                HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrAccountNum" runat="server" Text=" Code "></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 200px;" align="left">
                                                                                <asp:Label ID="lblHdrAccDescription" runat="server" Text=" Name "></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("ach_entity_code") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 200px;">
                                                                                <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("destination_name") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="display: none;">
                                                                                <asp:Label ID="lblAchEntEEDD" runat="server" Text='<%# Eval("ach_entity_id") %>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblrfvEntityCodeEEDD" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                            <asp:RequiredFieldValidator ID="rfvEntityCodeEEDD" runat="server" ErrorMessage="Please select EE DD"
                                                                ValidationGroup="ACHBanks" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbEntityCodeEEDD"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblVendor" runat="server" Text='<%# Bind("ee_dd_ach_entity_code") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ee_dd_bnk_acc_code" FilterControlAltText="Filter ee_dd_bnk_acc_code column"
                                                        HeaderText="EE DD Bank (DB)" SortExpression="ee_dd_bnk_acc_code" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" UniqueName="ee_dd_bnk_acc_code">                                                    
                                                        <EditItemTemplate>
                                                               <telerik:RadComboBox ID="rcbEEDDBnk" runat="server" DataTextField="bnk_acc_code"
                                                                DataSourceID="sdsEEDDbankAccnts" MarkFirstMatch="true" DataValueField="ee_dd_bnk_acc_id"                                                               
                                                                DropDownWidth="480px" EnableLoadOnDemand="true" TabIndex="7" EmptyMessage="Select"
                                                                Width="80%" Height="250px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                                HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrBankAccount" runat="server" Text="Bank Account">
                                                                                </asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrAccountNum" runat="server" Text="Account Num"></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 250px;" align="left">
                                                                                <asp:Label ID="lblHdrAccDescription" runat="server" Text="Description"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblBankAccount" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_code") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_num") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 250px;">
                                                                                <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                                            </td>
                                                                            <td style="display: none;">
                                                                                <asp:Label ID="lblBankIdEEDD" runat="server" Text='<%# Eval("ee_dd_bnk_acc_id") %>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblEEDDBnk" runat="server" Text='<%# Bind("ee_dd_bnk_acc_code") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridTemplateColumn>
                                                  <telerik:GridTemplateColumn DataField="invol_ach_entity_code" FilterControlAltText="Filter invol_ach_entity_code column"
                                                        HeaderText="Involuntary" SortExpression="invol_ach_entity_code" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" UniqueName="invol_ach_entity_code">                                                    
                                                        <EditItemTemplate>
                                                             <telerik:RadComboBox ID="rcbEntityCodeInvoluntary" runat="server" DataTextField="ach_entity_code"
                                                                AutoPostBack="true" 
                                                                MarkFirstMatch="true" DataValueField="ach_entity_id" DataSourceID="sdsFeesAchEntitiesMethods" 
                                                                OnSelectedIndexChanged="rcbEntityCodeInvoluntary_OnSelectedIndexChanged" OnClientDropDownClosed="rcbEntityCodeInvoluntary_OnClientDropDownClosed"
                                                                DropDownWidth="320px" TabIndex="8" EmptyMessage="Select"
                                                                Height="250px" EnableLoadOnDemand="true"  Width="80%" OnClientKeyPressing="OnClientKeyPressing"
                                                                Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrAccountNum" runat="server" Text=" Code "></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 200px;" align="left">
                                                                                <asp:Label ID="lblHdrAccDescription" runat="server" Text=" Name "></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("ach_entity_code") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 200px;">
                                                                                <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("destination_name") %>'></asp:Label>
                                                                            </td>
                                                                            <td style="display: none;">
                                                                                <asp:Label ID="lblAchEntInvol" runat="server" Text='<%# Eval("ach_entity_id") %>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblrfvEntityCodeInvoluntary" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                            <asp:RequiredFieldValidator ID="rfvEntityCodeInvoluntary" runat="server" ErrorMessage="Please select Involuntary"
                                                                ValidationGroup="ACHBanks" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbEntityCodeInvoluntary"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAcHInvol" runat="server" Text='<%# Bind("invol_ach_entity_code") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                  <telerik:GridTemplateColumn DataField="invol_bnk_acc_code" FilterControlAltText="Filter invol_bnk_acc_code column"
                                                        HeaderText="Involuntary Bank (DB)" SortExpression="invol_bnk_acc_code" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" UniqueName="invol_bnk_acc_code">                                                      
                                                        <EditItemTemplate>
                                                              <telerik:RadComboBox ID="rcbInvolBnk" runat="server" DataTextField="bnk_acc_code"
                                                                MarkFirstMatch="true"
                                                                DataValueField="invol_bnk_acc_id" 
                                                                DataSourceID="sdsInvolunatryBank" DropDownWidth="480px" TabIndex="9" EmptyMessage="Select"
                                                                EnableLoadOnDemand="true" Width="80%" Height="250px" OnClientKeyPressing="OnClientKeyPressing"
                                                                Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrBankAccount" runat="server" Text="Bank Account">
                                                                                </asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrAccountNum" runat="server" Text="Account Num"></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 250px;" align="left">
                                                                                <asp:Label ID="lblHdrAccDescription" runat="server" Text="Description"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblBankAccount" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_code") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_num") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 250px;">
                                                                                <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                                            </td>
                                                                            <td style="display: none;">
                                                                                <asp:Label ID="lblInvolBankAccId" runat="server" Text='<%# Eval("invol_bnk_acc_id") %>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInvolBnk" runat="server" Text='<%# Bind("invol_bnk_acc_code") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                 <telerik:GridTemplateColumn DataField="other_ach_entity_code" FilterControlAltText="Filter other_ach_entity_code column"
                                                        HeaderText="Other" SortExpression="other_ach_entity_code" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" UniqueName="other_ach_entity_code">                                                     
                                                        <EditItemTemplate>
                                                               <telerik:RadComboBox ID="rcbEntityCodeOther" runat="server" DataTextField="ach_entity_code"
                                                                OnClientDropDownClosed="rcbEntityCodeOther_OnClientDropDownClosed" AutoPostBack="true"
                                                                OnSelectedIndexChanged="rcbEntityCodeOther_OnSelectedIndexChanged" 
                                                                MarkFirstMatch="true" DataValueField="ach_entity_id" DataSourceID="sdsFeesAchEntitiesMethods"
                                                                DropDownWidth="320px" TabIndex="10" EmptyMessage="Select"
                                                                EnableLoadOnDemand="true"  Width="80%" Height="250px" OnClientKeyPressing="OnClientKeyPressing"
                                                                Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrAccountNum" runat="server" Text=" Code "></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 200px;" align="left">
                                                                                <asp:Label ID="lblHdrAccDescription" runat="server" Text=" Name "></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("ach_entity_code") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 200px;">
                                                                                <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("destination_name") %>'></asp:Label>
                                                                            </td>
                                                                            <td style="display: none;">
                                                                                <asp:Label ID="lblAchEntOther" runat="server" Text='<%# Eval("ach_entity_id") %>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblrfvEntityCodeOther" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                            <asp:RequiredFieldValidator ID="rfvEntityCodeOther" runat="server" ErrorMessage="Please select Other"
                                                                ValidationGroup="ACHBanks" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbEntityCodeOther"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAcHOther" runat="server" Text='<%# Bind("other_ach_entity_code") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="other_bnk_acc_code" FilterControlAltText="Filter other_bnk_acc_code column"
                                                        HeaderText="Other Bank (DB)" SortExpression="other_bnk_acc_code" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" UniqueName="other_bnk_acc_code">                                                    
                                                        <EditItemTemplate>
                                                               <telerik:RadComboBox ID="rcbOtherBnk" runat="server" DataTextField="bnk_acc_code"
                                                                EnableLoadOnDemand="true" MarkFirstMatch="true" DataValueField="other_bnk_acc_id" 
                                                                DataSourceID="sdsOtherbankAccnts" DropDownWidth="480px" TabIndex="11"  EmptyMessage="Select"
                                                                 Width="80%" Height="250px"
                                                                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" HighlightTemplatedItems="true"
                                                                ChangeTextOnKeyBoardNavigation="true">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrBankAccount" runat="server" Text="Bank Account">
                                                                                </asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrAccountNum" runat="server" Text="Account Num"></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 250px;" align="left">
                                                                                <asp:Label ID="lblHdrAccDescription" runat="server" Text="Description"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblBankAccount" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_code") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_num") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 250px;">
                                                                                <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                                            </td>
                                                                            <td style="display: none;">
                                                                                <asp:Label ID="lblOtherAccId" runat="server" Text='<%# Eval("other_bnk_acc_id") %>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblOtherBnk" runat="server" Text='<%# Bind("other_bnk_acc_code") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                 <telerik:GridTemplateColumn DataField="vendor_ach_entity_code" FilterControlAltText="Filter vendor_ach_entity_code column"
                                                        HeaderText="Vendor" SortExpression="vendor_ach_entity_code" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" UniqueName="vendor_ach_entity_code">
                                                        <EditItemTemplate>
                                                              <telerik:RadComboBox ID="rcbEntityCodeVendor" runat="server" DataTextField="ach_entity_code"
                                                                OnClientDropDownClosed="rcbEntityCodeVendor_OnClientDropDownClosed" AutoPostBack="true"                                                               
                                                                Height="250px" OnSelectedIndexChanged="rcbEntityCodeVendor_OnSelectedIndexChanged"
                                                                MarkFirstMatch="true" DataValueField="ach_entity_id" DataSourceID="sdsFeesAchEntitiesMethods"
                                                                DropDownWidth="320px"  TabIndex="12" EmptyMessage="Select"
                                                                EnableLoadOnDemand="true" Width="80%" OnClientKeyPressing="OnClientKeyPressing"
                                                                Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrAccountNum" runat="server" Text=" Code "></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 200px;" align="left">
                                                                                <asp:Label ID="lblHdrAccDescription" runat="server" Text=" Name "></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("ach_entity_code") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 200px;">
                                                                                <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("destination_name") %>'></asp:Label>
                                                                            </td>
                                                                            <td style="display: none;">
                                                                                <asp:Label ID="lblAchEntvendor" runat="server" Text='<%# Eval("ach_entity_id") %>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblrfvEntityCodeVendor" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                            <asp:RequiredFieldValidator ID="rfvEntityCodeVendor" runat="server" ErrorMessage="Please select Vendor"
                                                                ValidationGroup="ACHBanks" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbEntityCodeVendor"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAcHVendor" runat="server" Text='<%# Bind("vendor_ach_entity_code") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="vendor_bnk_acc_code" FilterControlAltText="Filter vendor_bnk_acc_code column"
                                                        HeaderText="Vendor Bank (DB)" SortExpression="vendor_bnk_acc_code" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" UniqueName="vendor_bnk_acc_code">                                                    
                                                        <EditItemTemplate>
                                                             <telerik:RadComboBox ID="rcbVendorBnk" runat="server" DataTextField="bnk_acc_code"
                                                                EnableLoadOnDemand="true"  MarkFirstMatch="true" DataValueField="vendor_bnk_acc_id"
                                                                DataSourceID="sdsVendorBank" DropDownWidth="480px" TabIndex="13" EmptyMessage="Select"
                                                                Width="80%" Height="250px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                                HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrBankAccount" runat="server" Text="Bank Account">
                                                                                </asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrAccountNum" runat="server" Text="Account Num"></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 250px;" align="left">
                                                                                <asp:Label ID="lblHdrAccDescription" runat="server" Text="Description"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblBankAccount" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_code") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_num") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 250px;">
                                                                                <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                                            </td>
                                                                            <td style="display: none;">
                                                                                <asp:Label ID="lblVendorAccId" runat="server" Text='<%# Eval("vendor_bnk_acc_id") %>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblVendorBnk" runat="server" Text='<%# Bind("vendor_bnk_acc_code") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="tax_ach_entity_code" FilterControlAltText="Filter tax_ach_entity_code column"
                                                        HeaderText="Tax" SortExpression="tax_ach_entity_code" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" UniqueName="tax_ach_entity_code">                                                    
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbEntityCodeTax" runat="server" DataTextField="ach_entity_code"
                                                                OnClientDropDownClosed="rcbEntityCodeTax_OnClientDropDownClosed" AutoPostBack="true"                                                                
                                                                Height="250px" OnSelectedIndexChanged="rcbEntityCodeTax_OnSelectedIndexChanged"
                                                                MarkFirstMatch="true" DataValueField="ach_entity_id" DataSourceID="sdsFeesAchEntitiesMethods"
                                                                DropDownWidth="320px"  TabIndex="14" EmptyMessage="Select"
                                                                EnableLoadOnDemand="true" Width="80%" OnClientKeyPressing="OnClientKeyPressing"
                                                                Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrAccountNum" runat="server" Text=" Code "></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 200px;" align="left">
                                                                                <asp:Label ID="lblHdrAccDescription" runat="server" Text=" Name "></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("ach_entity_code") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 200px;">
                                                                                <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("destination_name") %>'></asp:Label>
                                                                            </td>
                                                                            <td style="display: none;">
                                                                                <asp:Label ID="lblAchEntTax" runat="server" Text='<%# Eval("ach_entity_id") %>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblrfvEntityCodeTax" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                            <asp:RequiredFieldValidator ID="rfvEntityCodeTax" runat="server" ErrorMessage="Please select Tax"
                                                                ValidationGroup="ACHBanks" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbEntityCodeTax"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAcHTax" runat="server" Text='<%# Bind("tax_ach_entity_code") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="tax_bnk_acc_code" FilterControlAltText="Filter tax_bnk_acc_code column"
                                                        HeaderText="Tax Bank (CR)" SortExpression="tax_bnk_acc_code" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" UniqueName="tax_bnk_acc_code">                                                   
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbTaxBnk" runat="server" DataTextField="bnk_acc_code"
                                                                EnableLoadOnDemand="true"
                                                                MarkFirstMatch="true" DataValueField="tax_bnk_acc_id" 
                                                                DataSourceID="sdsTaxBank" DropDownWidth="480px" TabIndex="15" EmptyMessage="Select"
                                                                Width="80%" Height="250px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                                HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrBankAccount" runat="server" Text="Bank Account">
                                                                                </asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrAccountNum" runat="server" Text="Account Num"></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 250px;" align="left">
                                                                                <asp:Label ID="lblHdrAccDescription" runat="server" Text="Description"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblBankAccount" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_code") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_num") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 250px;">
                                                                                <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                                            </td>
                                                                            <td style="display: none;">
                                                                                <asp:Label ID="lblTaxAccId" runat="server" Text='<%# Eval("tax_bnk_acc_id") %>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblTaxBnk" runat="server" Text='<%# Bind("tax_bnk_acc_code") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                  <telerik:GridTemplateColumn DataField="flex_ach_entity_code" FilterControlAltText="Filter flex_ach_entity_code column"
                                                        HeaderText="Flex" SortExpression="flex_ach_entity_code" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" UniqueName="flex_ach_entity_code">                                                      
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbEntityCodeFlex" runat="server" DataTextField="ach_entity_code"
                                                                OnClientDropDownClosed="rcbEntityCodeFlex_OnClientDropDownClosed" AutoPostBack="true"                                                                
                                                                Height="250px" OnSelectedIndexChanged="rcbEntityCodeFlex_OnSelectedIndexChanged"
                                                                MarkFirstMatch="true" DataValueField="ach_entity_id" DataSourceID="sdsFeesAchEntitiesMethods"
                                                                DropDownWidth="320px" TabIndex="16" EmptyMessage="Select"
                                                                EnableLoadOnDemand="true"  Width="80%" OnClientKeyPressing="OnClientKeyPressing"
                                                                Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrAccountNum" runat="server" Text=" Code "></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 200px;" align="left">
                                                                                <asp:Label ID="lblHdrAccDescription" runat="server" Text=" Name "></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("ach_entity_code") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 200px;">
                                                                                <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("destination_name") %>'></asp:Label>
                                                                            </td>
                                                                            <td style="display: none;">
                                                                                <asp:Label ID="lblAchEntFlex" runat="server" Text='<%# Eval("ach_entity_id") %>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblrfvEntityCodeFlex" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                            <asp:RequiredFieldValidator ID="rfvEntityCodeFlex" runat="server" ErrorMessage="Please select Flex"
                                                                ValidationGroup="ACHBanks" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbEntityCodeFlex"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAcHFlex" runat="server" Text='<%# Bind("flex_ach_entity_code") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="flex_bnk_acc_code" FilterControlAltText="Filter flex_bnk_acc_code column"
                                                        HeaderText="Flex Bank (CR)" SortExpression="flex_bnk_acc_code" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" UniqueName="flex_bnk_acc_code">
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbFlexBnk" runat="server" DataTextField="bnk_acc_code"
                                                                EnableLoadOnDemand="true"
                                                                MarkFirstMatch="true" DataValueField="flex_bnk_acc_id" 
                                                                DataSourceID="sdsFlexBank" DropDownWidth="480px" TabIndex="17"  EmptyMessage="Select"
                                                                Width="80%" Height="250px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                                HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrBankAccount" runat="server" Text="Bank Account">
                                                                                </asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrAccountNum" runat="server" Text="Account Num"></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 250px;" align="left">
                                                                                <asp:Label ID="lblHdrAccDescription" runat="server" Text="Description"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblBankAccount" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_code") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_num") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 250px;">
                                                                                <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                                            </td>
                                                                            <td style="display: none;">
                                                                                <asp:Label ID="lblFlexAccId" runat="server" Text='<%# Eval("flex_bnk_acc_id") %>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblFlexBnk" runat="server" Text='<%# Bind("flex_bnk_acc_code") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>

                                                    <telerik:GridTemplateColumn DataField="premium_ach_entity_code" FilterControlAltText="Filter premium_ach_entity_code column"
                                                        HeaderText="Premium" SortExpression="premium_ach_entity_code" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" UniqueName="premium_ach_entity_code">                                                  
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbEntityCodePremium" runat="server" DataTextField="ach_entity_code"
                                                                OnClientDropDownClosed="rcbEntityCodePremium_OnClientDropDownClosed" AutoPostBack="true"                                                                
                                                                Height="250px" OnSelectedIndexChanged="rcbEntityCodePremium_OnSelectedIndexChanged"
                                                                MarkFirstMatch="true" DataValueField="ach_entity_id" DataSourceID="sdsFeesAchEntitiesMethods"
                                                                DropDownWidth="320px"  TabIndex="18" EmptyMessage="Select"
                                                                EnableLoadOnDemand="true"  Width="80%" OnClientKeyPressing="OnClientKeyPressing"
                                                                Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrAccountNum" runat="server" Text=" Code "></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 200px;" align="left">
                                                                                <asp:Label ID="lblHdrAccDescription" runat="server" Text=" Name "></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("ach_entity_code") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 200px;">
                                                                                <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("destination_name") %>'></asp:Label>
                                                                            </td>
                                                                            <td style="display: none;">
                                                                                <asp:Label ID="lblAchEntPremium" runat="server" Text='<%# Eval("ach_entity_id") %>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblrfvEntityCodePremium" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                            <asp:RequiredFieldValidator ID="rfvEntityCodePremium" runat="server" ErrorMessage="Please select Premium"
                                                                ValidationGroup="ACHBanks" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbEntityCodePremium"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAcHPremium" runat="server" Text='<%# Bind("premium_ach_entity_code") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>

                                                    <telerik:GridTemplateColumn DataField="premium_bnk_acc_code" FilterControlAltText="Filter premium_bnk_acc_code column"
                                                        HeaderText="Premium Bank (CR)" SortExpression="premium_bnk_acc_code" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" UniqueName="premium_bnk_acc_code">                                                    
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbPremiumBnk" runat="server" DataTextField="bnk_acc_code"
                                                                EnableLoadOnDemand="true" MarkFirstMatch="true" DataValueField="premium_bnk_acc_id" 
                                                                DataSourceID="sdsPremiumBank" DropDownWidth="480px" TabIndex="19" EmptyMessage="Select"
                                                                Width="80%" Height="250px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                                HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrBankAccount" runat="server" Text="Bank Account">
                                                                                </asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrAccountNum" runat="server" Text="Account Num"></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 250px;" align="left">
                                                                                <asp:Label ID="lblHdrAccDescription" runat="server" Text="Description"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblBankAccount" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_code") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_num") %>'></asp:Label>
                                                                            </td>
                                                                            <td width="10px">
                                                                            </td>
                                                                            <td style="width: 250px;">
                                                                                <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                                            </td>
                                                                            <td style="display: none;">
                                                                                <asp:Label ID="lblPremiumAccId" runat="server" Text='<%# Eval("premium_bnk_acc_id") %>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPremiumBnk" runat="server" Text='<%#Bind("premium_bnk_acc_code") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>

                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteACHBanks" ConfirmTextFormatString="Are you sure you want to delete the ACH Bank : {0} ?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <HeaderStyle Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="50px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsAchBanks" runat="server" ProviderName="System.Data.OracleClient"></asp:SqlDataSource>
                                            <asp:SqlDataSource ID="sdsFeesAchEntitiesMethods" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT
                                                            ae.ach_entity_code
	                                                        ,ae.ach_entity_id 
                                                            ,ae.destination_name 
                                                            FROM 
	                                                        ach_entities ae ">
                                            </asp:SqlDataSource>
                                            <asp:SqlDataSource ID="sdsFeesbankAccntsInvoice" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT 
	                                                        ba.bnk_acc_code
	                                                        ,ba.bnk_acc_num
	                                                        ,ba.description
                                                            ,ba.bnk_acc_id invoice_bnk_acc_id
                                                            FROM
	                                                        bank_accounts	ba
                                                            WHERE
	                                                        EXISTS (SELECT 1 FROM ach_origin_info	aoi WHERE aoi.bnk_acc_id = ba.bnk_acc_id AND  aoi.ach_entity_id = :P_ACH_ENTITY_ID)">                                                  
                                            </asp:SqlDataSource>                                           
                                            <asp:SqlDataSource ID="sdsEEDDbankAccnts" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT 
                                                             ba.bnk_acc_id   ee_dd_bnk_acc_id
	                                                        , ba.bnk_acc_code
	                                                        , ba.bnk_acc_num
	                                                        , ba.description                                                           
                                                            FROM
	                                                        bank_accounts	ba
                                                            WHERE
	                                                        EXISTS (SELECT 1 FROM ach_origin_info	aoi WHERE aoi.bnk_acc_id = ba.bnk_acc_id AND  aoi.ach_entity_id = :P_EE_DD_ACH_ID)">                                                
                                            </asp:SqlDataSource>                                        
                                            <asp:SqlDataSource ID="sdsInvolunatryBank" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT 
	                                                        ba.bnk_acc_code   
	                                                        ,ba.bnk_acc_num
	                                                        ,ba.description
                                                            , ba.bnk_acc_id invol_bnk_acc_id
                                                            FROM
	                                                        bank_accounts	ba
                                                            WHERE
	                                                        EXISTS (SELECT 1 FROM ach_origin_info	aoi WHERE aoi.bnk_acc_id = ba.bnk_acc_id AND  aoi.ach_entity_id = :P_EE_INVOL_ID)">                                               
                                            </asp:SqlDataSource>                                           
                                            <asp:SqlDataSource ID="sdsOtherbankAccnts" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT 
	                                                        ba.bnk_acc_code
	                                                        ,ba.bnk_acc_num
	                                                        ,ba.description
                                                            ,ba.bnk_acc_id  other_bnk_acc_id
                                                             FROM
	                                                        bank_accounts	ba
                                                            WHERE
	                                                        EXISTS (SELECT 1 FROM ach_origin_info	aoi WHERE aoi.bnk_acc_id = ba.bnk_acc_id AND  aoi.ach_entity_id = :P_EE_OTHER_ID)">                                                
                                            </asp:SqlDataSource>                                          
                                            <asp:SqlDataSource ID="sdsVendorbank" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT 
	                                                        ba.bnk_acc_code
	                                                        ,ba.bnk_acc_num
	                                                        ,ba.description
                                                            ,ba.bnk_acc_id   vendor_bnk_acc_id
                                                            FROM
	                                                        bank_accounts	ba
                                                            WHERE
	                                                        EXISTS (SELECT 1 FROM ach_origin_info	aoi WHERE aoi.bnk_acc_id = ba.bnk_acc_id AND  aoi.ach_entity_id = :P_EE_VENDOR_ID)">                                               
                                            </asp:SqlDataSource>                                         
                                            <asp:SqlDataSource ID="sdsTaxBank" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT 
	                                                        ba.bnk_acc_code
	                                                        ,ba.bnk_acc_num
	                                                        ,ba.description
                                                            ,ba.bnk_acc_id  tax_bnk_acc_id
                                                            FROM
	                                                        bank_accounts	ba
                                                            WHERE
	                                                        EXISTS (SELECT 1 FROM ach_origin_info	aoi WHERE aoi.bnk_acc_id = ba.bnk_acc_id AND  aoi.ach_entity_id = :P_EE_TAX_ID)">                                               
                                            </asp:SqlDataSource>                                          
                                            <asp:SqlDataSource ID="sdsFlexBank" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT 
	                                                        ba.bnk_acc_code
	                                                        ,ba.bnk_acc_num
	                                                        ,ba.description
                                                            ,ba.bnk_acc_id  flex_bnk_acc_id
                                                            FROM
	                                                        bank_accounts	ba
                                                            WHERE
	                                                        EXISTS (SELECT 1 FROM ach_origin_info	aoi WHERE aoi.bnk_acc_id = ba.bnk_acc_id AND  aoi.ach_entity_id = :P_EE_FLEX_ID)">                                              
                                            </asp:SqlDataSource>                                          
                                            <asp:SqlDataSource ID="sdsPremiumBank" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT 
	                                                        ba.bnk_acc_code
	                                                        ,ba.bnk_acc_num
	                                                        ,ba.description
                                                            ,ba.bnk_acc_id   premium_bnk_acc_id
                                                            FROM
	                                                        bank_accounts	ba
                                                            WHERE
	                                                        EXISTS (SELECT 1 FROM ach_origin_info	aoi WHERE aoi.bnk_acc_id = ba.bnk_acc_id AND  aoi.ach_entity_id = :P_EE_PREMIUM_ID)">                                              
                                            </asp:SqlDataSource>                                           
                                        </td>
                                    </tr>                                  
                                </table>
                            </telerik:RadPageView>
                        </telerik:RadMultiPage>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfSaveChanges" runat="server" />

                    </td>                    
                </tr>

            </table>

        </div>
    </form>
</body>
</html>
