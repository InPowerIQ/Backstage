<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RMICode.aspx.vb" Inherits="Admin_RMICode" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmRMICode" runat="server">
    <telerik:RadScriptManager ID="rsmrmicode" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpRMICode" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramRMICode" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblrmicode">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblRMICode" LoadingPanelID="ralpRMICode" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="btnAddon">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblRMICode" LoadingPanelID="ralpRMICode" />
                    <telerik:AjaxUpdatedControl ControlID="tblAddonWindow" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblPageAddon">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblPageAddon" LoadingPanelID="ralpRMICode" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbScriptblck" runat="server">
        <script type="text/javascript">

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
            }

            function rgRMICode_OnGridCreated(sender, args) {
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
                var otherCtrlHt = 100;
                var usableHt = browserWinHeight - otherCtrlHt;
                var rgRMICode = $find("<%= rgRMICode.ClientID %>").GridDataDiv;
                var dhRMICode = $find("<%= rgRMICode.ClientID %>").get_masterTableView().get_element().clientHeight;
                var RMICodeDecidedHt = usableHt * 0.82;

                if (RMICodeDecidedHt > dhRMICode) {
                    rgRMICode.style.height = dhRMICode + "px";
                }
                else {
                    rgRMICode.style.height = RMICodeDecidedHt + "px";
                }
            }

            function rgRMICode_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                    if (!Page_ClientValidate("vgRMICode")) {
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

            function rbnAddonPages_OnClientClicked(sender, args) {
                document.getElementById("<%= btnAddon.ClientID %>").click();
            }

            function RMICode_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function PageInsert_Click() {
                if ($find('<%= rgRMICode.ClientID %>').get_masterTableView().get_selectedItems().length == 0) {
                    alert("Please select RMI Code");
                    return false;
                }
                else {
                    $find('<%= rgAddonPage.ClientID%>').get_batchEditingManager().addNewRecord($find('<%= rgAddonPage.ClientID%>').get_masterTableView());
                }
                return false;
            }

            function AddonPageSaveChanges_OnClientClick() {
                var grid = $find("<%= rgAddonPage.ClientID %>");
                if (!grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    return false;
                }
                grid.get_batchEditingManager().saveChanges(grid.get_masterTableView());
                return false;
            }

            function AddonPageCancelChanges_OnClientClick() {
                var grid = $find("<%= rgAddonPage.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                    if (res == false)
                        return false;
                }
                grid.get_batchEditingManager().cancelChanges(grid.get_masterTableView());
                return false;
            }

            function lnkdescriptioncomm_OnClientClick(sender, itemIndex) {
                var rgRMICode = $find("<%= rgRMICode.ClientID%>");
                if (rgRMICode.get_masterTableView().get_insertItem() == null && rgRMICode.get_masterTableView().get_editItems().length == 0) {
                    rgRMICode.get_masterTableView().clearSelectedItems();
                    rgRMICode.get_masterTableView().get_dataItems()[itemIndex].set_selected(true);
                }
                $find("<%= rtbdesccomm.ClientID%>").set_value(rgRMICode.get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("DESCRIPTION"));
                $find("<%= rwdescriptioncomm.ClientID%>").show();
                return false;
            }

            function lnkdescriptionEdit_OnClientClick(sender, itemIndex) {
                var rgRMICode = $find("<%= rgRMICode.ClientID%>");
                if (rgRMICode.get_masterTableView().get_insertItem() == null && rgRMICode.get_masterTableView().get_editItems().length == 0) {
                    rgRMICode.get_masterTableView().clearSelectedItems();
                    rgRMICode.get_masterTableView().get_dataItems()[itemIndex].set_selected(true);
                }

                if (rgRMICode.get_masterTableView().get_editItems().length != 0) {
                    if (document.getElementById(sender.id).innerHTML == "Add Description")
                        $find("<%= rtbdescriptionEdit.ClientID%>").set_value("");
                    else
                        $find("<%= rtbdescriptionEdit.ClientID%>").set_value(document.getElementById(sender.id).innerHTML);
                }
                else if (rgRMICode.get_masterTableView().get_insertItem() != null) {
                    if (document.getElementById(sender.id).innerHTML == "Add Description")
                        $find("<%= rtbdescriptionEdit.ClientID%>").set_value("");
                    else
                        $find("<%= rtbdescriptionEdit.ClientID%>").set_value(document.getElementById(sender.id).innerHTML);
                }
                $find("<%= rwdescriptionEdit.ClientID%>").show();
                return false;
            }

            function rwdescriptionEdit_OnClientClose(sender, args) {
                var rgRMICode = $find("<%= rgRMICode.ClientID%>").get_masterTableView();
                var desc = $find("<%= rtbdescriptionEdit.ClientID %>").get_textBoxValue().trim();

                if (rgRMICode.get_insertItem() != null) {
                    if (desc == "")
                        $telerik.findElement(rgRMICode.get_insertItem(), "lnkdescriptionEdit").innerHTML = "Add Description";
                    else
                        $telerik.findElement(rgRMICode.get_insertItem(), "lnkdescriptionEdit").innerHTML = desc;
                    $telerik.findControl(rgRMICode.get_insertItem(), "rtbhiddenDescription").set_value(desc);
                }
                if (rgRMICode.get_editItems().length != 0) {
                    if (desc == "")
                        rgRMICode.get_editItems()[0].findElement("lnkdescriptionEdit").innerHTML = "Add Description";
                    else
                        rgRMICode.get_editItems()[0].findElement("lnkdescriptionEdit").innerHTML = desc;
                    rgRMICode.get_editItems()[0].findControl("rtbhiddenDescription").set_value(desc);
                }
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblRMICode" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgRMICode" runat="server" AllowAutomaticDeletes="true" AllowAutomaticInserts="true"
                        AllowAutomaticUpdates="true" AllowSorting="true" AllowFilteringByColumn="false"
                        Width="100%" DataSourceID="edsRMICode">
                        <ValidationSettings ValidationGroup="vgRMICode" />
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <ClientEvents OnCommand="rgRMICode_OnCommand" OnGridCreated="rgRMICode_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="RMI_ID, DESCRIPTION" DataSourceID="edsRMICode"
                            ClientDataKeyNames="DESCRIPTION" CommandItemDisplay="Top" EditMode="InPlace"
                            AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add RMI Code" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add RMI Code" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkRMICode" runat="server" Text="Add RMI Code" CommandName="InitInsert"
                                                ToolTip="Add RMI Code" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="RMICodeEdit">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="30px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" HeaderText="Active?" SortExpression="ACTIVE_FLAG"
                                    UniqueName="ACTIVE_FLAG" FilterControlWidth="27%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbActiveFlag" runat="server" TabIndex="1" Checked='<%# If(Eval("ACTIVE_FLAG") Is DBNull.Value, "True" ,IIF(Eval("ACTIVE_FLAG")="Y","True","False"))%>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbActiveFlag" runat="server" Width="30px" Enabled="false" Checked='<%# If(Eval("ACTIVE_FLAG") Is DBNull.Value, "True" ,IIF(Eval("ACTIVE_FLAG")="Y","True","False"))%>' />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbActiveFlag" runat="server" Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbActiveFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="RMICode_OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbActiveFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbActiveFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="30px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="RMI_CODE" FilterControlAltText="Filter RMI_CODE column"
                                    HeaderText="RMI Code" SortExpression="RMI_CODE" UniqueName="RMI_CODE" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbRMICode" runat="server" Text='<%# Bind("RMI_CODE") %>'
                                            MaxLength="10" TabIndex="2" Width="85%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvRMICode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvRMICode" runat="server" ControlToValidate="rtbRMICode"
                                            ErrorMessage="Please select RMI Code" ForeColor="Red" ValidationGroup="vgRMICode"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblRMICode" SkinID="NoBold" runat="server" Text='<%# Eval("RMI_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="false" Width="55px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="55px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="INELIGIBLE_CODES.INE_CODE" FilterControlAltText="Filter INELIGIBLE_CODES.INE_CODE column"
                                    HeaderText="Inel Code" SortExpression="INELIGIBLE_CODES.INE_CODE" UniqueName="INELIGIBLE_CODES.INE_CODE"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbINECode" runat="server" AppendDataBoundItems="true" Width="85%"
                                            TabIndex="3" DropDownWidth="410px" EnableLoadOnDemand="true" DataTextField="INE_CODE"
                                            DataValueField="INE_ID" SelectedValue='<%# Bind("INE_ID") %>' MarkFirstMatch="true"
                                            DataSourceID="edsRMIIneCodes" HighlightTemplatedItems="true" AutoPostBack="false"
                                            EmptyMessage="Select" Filter="StartsWith" OnClientKeyPressing="RMICode_OnClientKeyPressing"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <HeaderTemplate>
                                                <table style="width: 335px">
                                                    <tr>
                                                        <td align="left" style="width: 80px;" valign="top">
                                                            <asp:Label ID="lblIneCodeHdr" runat="server" Text="Code"></asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 250px;" valign="top">
                                                            <asp:Label ID="lblIneCmtHdr" runat="server" Text="Comment"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table style="width: 335px">
                                                    <tr>
                                                        <td align="left" style="width: 80px;" valign="top">
                                                            <asp:Label ID="lblInelcodeItm" runat="server" SkinID="NoBold" Text='<%# Eval("INE_CODE") %>'></asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 250px;" valign="top">
                                                            <asp:Label ID="lblInelCmtItm" runat="server" SkinID="NoBold" Text='<%# Eval("INE_COMMENT") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvInelcode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvInelcode" runat="server" ControlToValidate="rcbINECode"
                                            ErrorMessage="Please select Inel Code" ForeColor="Red" ValidationGroup="vgRMICode"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblInelcode" runat="server" SkinID="NoBold" Text='<%# Eval("INELIGIBLE_CODES.INE_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="55px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                    <ItemStyle Width="55px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BENEFIT_CODES.BEN_CODE" FilterControlAltText="Filter BENEFIT_CODES.BEN_CODE column"
                                    HeaderText="Benefit Code" SortExpression="BENEFIT_CODES.BEN_CODE" UniqueName="BENEFIT_CODES.BEN_CODE"
                                    AllowFiltering="true" AutoPostBackOnFilter="true" FilterControlWidth="50%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbBenifitCode" runat="server" AppendDataBoundItems="true"
                                            TabIndex="4" Width="85%" DropDownWidth="410px" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                            DataSourceID="edsBenCodes" SelectedValue='<%# Bind("BEN_ID") %>' DataTextField="BEN_CODE"
                                            EmptyMessage="Select" Filter="StartsWith" OnClientKeyPressing="RMICode_OnClientKeyPressing"
                                            ChangeTextOnKeyBoardNavigation="true" DataValueField="BEN_ID" AutoPostBack="false"
                                            HighlightTemplatedItems="true">
                                            <HeaderTemplate>
                                                <table style="width: 335px">
                                                    <tr>
                                                        <td align="left" style="width: 80px;" valign="top">
                                                            <asp:Label ID="lblBenCodeHdr" runat="server" Text="BenefitCode"></asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 250px;" valign="top">
                                                            <asp:Label ID="lblDescriptionHdr" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table style="width: 335px">
                                                    <tr>
                                                        <td align="left" style="width: 80px;" valign="top">
                                                            <asp:Label ID="lblBenCodeItm" runat="server" SkinID="NoBold" Text='<%# Eval("BEN_CODE") %>'></asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 250px;" valign="top">
                                                            <asp:Label ID="lblDescriptionItm" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvBenefitCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvBenefitCode" runat="server" ControlToValidate="rcbBenifitCode"
                                            ErrorMessage="Please select Benefit <br>Code" ForeColor="Red" ValidationGroup="vgRMICode"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblBenefitcode" SkinID="NoBold" runat="server" Text='<%# Eval("BENEFIT_CODES.BEN_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="55px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                    <ItemStyle Width="55px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EDITABLE_FLAG" HeaderText="Editable?" SortExpression="EDITABLE_FLAG"
                                    UniqueName="EDITABLE_FLAG" FilterControlWidth="27%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbEditableFlag" runat="server" TabIndex="5" Checked='<%# If(Eval("EDITABLE_FLAG") Is DBNull.Value, "False" ,IIF(Eval("EDITABLE_FLAG")="Y","True","False"))%>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbEditableFlag" runat="server" Width="30px" Enabled="false" Checked='<%# If(Eval("EDITABLE_FLAG") Is DBNull.Value, "False" ,IIF(Eval("EDITABLE_FLAG")="Y","True","False"))%>' />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbEditableFlag" runat="server" Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EDITABLE_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbEditableFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="RMICode_OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbEditableFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbEditableFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("EDITABLE_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("EDITABLE_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="30px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    FilterControlWidth="80%" HeaderText="Description" SortExpression="DESCRIPTION"
                                    UniqueName="DESCRIPTION" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <InsertItemTemplate>
                                        <asp:LinkButton ID="lnkdescriptionEdit" runat="server" ForeColor="Blue" Text="Add Description">
                                        </asp:LinkButton>
                                        <asp:Label ID="lblrfvDesccomm" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <telerik:RadTextBox ID="rtbhiddenDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                            TextMode="MultiLine" MaxLength="4000" Style="display: none;" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvRMIDescommtest" runat="server" ControlToValidate="rtbhiddenDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgRMICode"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:LinkButton ID="lnkdescriptionEdit" runat="server" ForeColor="Blue" Text='<%#Eval("DESCRIPTION") %>'>
                                        </asp:LinkButton>
                                        <asp:Label ID="lblrfvDesccomm" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <telerik:RadTextBox ID="rtbhiddenDescription" runat="server" TextMode="MultiLine"
                                            MaxLength="4000" Text='<%# Eval("DESCRIPTION") %>' Style="display: none;">
                                        </telerik:RadTextBox>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvRMIDescommtest" runat="server" ControlToValidate="rtbhiddenDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgRMICode"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkdescriptioncomm" runat="server" Width="20px" ForeColor="Blue"
                                            Text='<%#Eval("DESCRIPTION") %>'>
                                        </asp:LinkButton>
                                        <asp:Label ID="lbldescriptioncomm" runat="server" SkinID="NoBold" Style="display: none;"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="250px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the RMI Code - {0}?"
                                    UniqueName="RMICodeDeleteColumn" ConfirmTextFields="RMI_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="20px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <table style="display: none;">
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwdescriptioncomm" runat="server" Title="Description" Width="800px"
                                    Modal="true" Height="400px" VisibleStatusbar="false" Behaviors="close,Resize,Move">
                                    <ContentTemplate>
                                        <telerik:RadTextBox ID="rtbdesccomm" ReadOnly="true" runat="server" TextMode="MultiLine"
                                            Width="775px" Height="350px" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </ContentTemplate>
                                </telerik:RadWindow>
                            </td>
                        </tr>
                    </table>
                    <table style="display: none;">
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwdescriptionEdit" runat="server" Title="Description" Width="800px"
                                    Modal="true" Height="420px" VisibleStatusbar="false" Behaviors="close,Resize,Move"
                                    OnClientClose="rwdescriptionEdit_OnClientClose">
                                    <ContentTemplate>
                                        <telerik:RadTextBox ID="rtbdescriptionEdit" runat="server" TextMode="MultiLine" Width="770px"
                                            MaxLength="4000" Height="350px" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        </br>
                                    </ContentTemplate>
                                </telerik:RadWindow>
                            </td>
                        </tr>
                    </table>
                    <br />
                    <table id="tblAddonbtn" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadButton ID="rbnAddonPages" runat="server" Width="150px" AutoPostBack="false"
                                    OnClientClicked="rbnAddonPages_OnClientClicked" Text="Addon Pages">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                    <asp:EntityDataSource ID="edsRMICode" runat="server" DefaultContainerName="ClaimCodesEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="REQUEST_MORE_INFO_CODES" Include="INELIGIBLE_CODES,BENEFIT_CODES,REQUEST_MORE_INFO_ADDONS"
                        OrderBy="it.ACTIVE_FLAG DESC,it.RMI_CODE">
                        <InsertParameters>
                            <asp:Parameter DbType="String" Name="DESCRIPTION" />
                            <asp:Parameter Name="EDITABLE_FLAG" DbType="String" />
                            <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter DbType="String" Name="DESCRIPTION" />
                            <asp:Parameter Name="EDITABLE_FLAG" DbType="String" />
                            <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsRMIIneCodes" runat="server" DefaultContainerName="ClaimCodesEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        OrderBy="it.INE_CODE" EntitySetName="INELIGIBLE_CODES">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsBenCodes" runat="server" DefaultContainerName="ClaimCodesEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        OrderBy="it.BEN_CODE" EntitySetName="BENEFIT_CODES">
                    </asp:EntityDataSource>
                    <br />
                </td>
            </tr>
        </table>
        <table id="tblAddonWindow" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwAddonPages" runat="server" EnableShadow="true" Behaviors="Move,Close,Resize"
                        Width="850px" Height="450px" Top="20" Title="Add On Pages" Modal="true" Opacity="100"
                        VisibleStatusbar="false" KeepInScreenBounds="true">
                        <ContentTemplate>
                            <table id="tblPageAddon" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgAddonPage" runat="server" GridLines="None" AllowFilteringByColumn="false"
                                            Height="385px" DataSourceID="edsPageAddons" AllowSorting="true" Width="100%"
                                            AllowAutomaticInserts="true" AllowAutomaticDeletes="true" AllowAutomaticUpdates="true">
                                            <ValidationSettings ValidationGroup="valsPageAddons" />
                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="RMI_ADD_ID" EditMode="Batch"
                                                CommandItemDisplay="top" AllowMultiColumnSorting="true">
                                                <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                                <CommandItemSettings AddNewRecordText="Add Page" />
                                                <CommandItemTemplate>
                                                    <table id="tblAddonPage" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 20px">
                                                                <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                                    OnClientClick="return PageInsert_Click(this);" ToolTip="Add Page" />
                                                            </td>
                                                            <td style="width: 70px">
                                                                <asp:LinkButton ID="lbAddNewRecordLink" runat="server" Text="Add Page" OnClientClick="return PageInsert_Click(this);"
                                                                    ToolTip="Add Page"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px">
                                                                <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                                    OnClientClick="return AddonPageSaveChanges_OnClientClick(this)" />
                                                            </td>
                                                            <td style="width: 75px">
                                                                <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return AddonPageSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px">
                                                                <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                    OnClientClick="return AddonPageCancelChanges_OnClientClick(this)" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return AddonPageCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px" align="right">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridTemplateColumn DataField="RMI_ADD_SEQ" FilterControlAltText="Filter RMI_ADD_SEQ column"
                                                        HeaderText="Seq" SortExpression="RMI_ADD_SEQ" UniqueName="RMI_ADD_SEQ">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbSeq" runat="server" Text='<%# Bind("RMI_ADD_SEQ") %>'
                                                                EnabledStyle-HorizontalAlign="Right" Type="Number" MaxLength="3" NumberFormat-DecimalDigits="0"
                                                                Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblRfSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <br>
                                                            <asp:RequiredFieldValidator ID="rfvSeq" runat="server" ControlToValidate="rntbSeq"
                                                                ValidationGroup="valsPageAddons" Font-Size="Smaller" Display="Dynamic" ErrorMessage="Enter Seq"
                                                                ForeColor="Red"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSeq" runat="server" SkinID="NoBold" Text='<%# Eval("RMI_ADD_SEQ") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="10%" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="10%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="RMI_ADD_DESCRIPTION" FilterControlAltText="Filter RMI_ADD_DESCRIPTION column"
                                                        HeaderText="Description" SortExpression="RMI_ADD_DESCRIPTION" UniqueName="RMI_ADD_DESCRIPTION">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="4000" Width="580px"
                                                                TextMode="MultiLine" Text='<%# Bind("RMI_ADD_DESCRIPTION") %>' BorderColor="Black"
                                                                Height="320px">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblrfvPage" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvPageAddon" runat="server" ControlToValidate="rtbDescription"
                                                                Font-Size="Smaller" ErrorMessage="Enter Description" ForeColor="Red" ValidationGroup="valsPageAddons"
                                                                Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="4000" Width="580px"
                                                                BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                ReadOnly="true" TextMode="MultiLine" Text='<%# Eval("RMI_ADD_DESCRIPTION") %>'
                                                                Height="320px">
                                                            </telerik:RadTextBox>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="85%" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="85%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DelCmdClmn">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <asp:EntityDataSource ID="edsPageAddons" runat="server" DefaultContainerName="ClaimCodesEntities"
            EnableDelete="true" EnableInsert="true" EnableUpdate="true" EnableFlattening="false"
            EntitySetName="REQUEST_MORE_INFO_ADDONS" OrderBy="it.RMI_ADD_SEQ">
            <InsertParameters>
                <asp:Parameter Name="RMI_ID" DbType="Int32" DefaultValue="0" />
            </InsertParameters>
        </asp:EntityDataSource>
        <asp:Button ID="btnAddon" runat="server" Style="display: none;" />
    </div>
    </form>
</body>
</html>
