<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollBillingInfo.aspx.vb"
    Inherits="Payroll_PayrollBillingInfo" %>

<%@ Register Src="~/Tools/Payroll/ucPayrollGroups.ascx" TagName="ucPayrollGroups"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPayrollBillingInfo" runat="server">
    <telerik:RadScriptManager ID="rsmPayrollBillingInfo" runat="server">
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
        <telerik:RadAjaxLoadingPanel ID="lpPayrollBillingInfo" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPayrollBillingInfo" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPayrollBillingInfo">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPayrollBillingInfo" LoadingPanelID="lpPayrollBillingInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPayBillInfo" runat="server">
            <script language="javascript" type="text/javascript">
                var AllowRowSelect = "Y";
                var SelectedIndex;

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

                function imgbtnFind_OnClientClick(sender) {
                    ucPaySearchGroup("N");
                    return false;
                }

                function ucPayGroupResult(GrpID, GrpNum) {
                    document.getElementById("<%= hfGroupid.ClientID %>").value = GrpID
                    document.getElementById("<%= hfGrpNum.ClientID %>").value = GrpNum
                    document.getElementById("<%= btnRebindData.ClientID %>").click();
                }


                function rgFeeSch_OnGridCreated(sender, args) {

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (300 * 0.67) + "px";
                    }

                    if ($find("<%= rgFeeSch.ClientID %>") != null) {
                        if ($find("<%= rgFeeSch.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgFeeSch.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                    sender.repaint();
                }
                //                window.onresize = function () {
                //                    rgFeeSch_OnGridCreated($find("<%= rgFeeSch.ClientID%>"), ' ');
                //                }

                function rgPayrollServices_OnGridCreated(sender, args) {

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (100 > dataHeight) {
                        scrollArea.style.height = dataHeight + 5 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = "100px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find("rgPayrollServices").get_masterTableView().get_selectedItems().length > 0) {

                        scrollArea.scrollTop = $find("rgPayrollServices").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }

                }

                function rgPayrollServices_OnRowClick(sender, args) {
                    SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                }


                function rgPayrollServices_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if (document.getElementById("<%= hfRowSel.ClientID%>").value == "Yes") {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowRowSelect = "Y"
                        }
                    }
                }

                window.onresize = function () {
                    rgPayrollServices_OnGridCreated($find("<%= rgPayrollServices.ClientID%>"), ' ');
                }

                function OnClientKeyPressing(sender, args) {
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

                // Validate NO records selected in rgPayrollServices Grid
                function AddNewRecordButton_OnClientClick() {
                    if (document.getElementById("<%= hfGroupid.ClientID %>").value == "") {
                        alert("Please select Group.");
                        return false;
                    }

                    if ($find("<%= rgPayrollServices.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Insert of Pay Srv Fee Schedules must be in context of Client Payroll Services");
                        return false;
                    }
                }

                function rgPayrollBillingInfo_OnRowClick(sender, args) {
                    SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                }

                function rgPayrollBillingInfo_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if (document.getElementById("<%= hfRowSel.ClientID%>").value == "Yes") {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowRowSelect = "Y"
                        }
                    }
                }

                function rgFeeSch_OnCommand(sender, args) {
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgPayBillFeeSch")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function rcbPayrollName_OnClientSelectedIndexChanged(sender, eventArgs) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbPayrollName", "lblpayrollnames")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblPayroll").innerHTML;
                    }
                }

                function rcbPayrollName_OnClientDropDownClosed(sender, eventArgs) {
                    if (sender.get_text == "Select") {
                        document.getElementById(sender.get_id().replace("rcbPayrollName", "lblpayrollnames")).innerHTML = "";
                    }
                }
                                                 
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPayrollBillingInfo" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <uc:ucPayrollGroups ID="ucPayrollGroups" runat="server" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="70%">
                        <tr>
                            <td width="5%" valign="middle" align="center">
                                <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    Width="22px" Height="22px" ToolTip="Find" OnClientClick="return imgbtnFind_OnClientClick(this)" />
                            </td>
                            <td>
                                <telerik:RadGrid ID="rgPayrollBillingInfo" runat="server" DataSourceID="edsPayrollBillingInfo"
                                    GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="100%">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="True" />
                                        <ClientEvents OnRowSelecting="rgPayrollBillingInfo_OnRowSelecting" OnRowClick="rgPayrollBillingInfo_OnRowClick" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataSourceID="edsPayrollBillingInfo"
                                        DataKeyNames="CLIENT_PAY_INFO_ID">
                                        <Columns>
                                            <telerik:GridTemplateColumn DataField="LEGAL_NAME" FilterControlAltText="Filter LEGAL_NAME column"
                                                HeaderText="Legal Name" SortExpression="LEGAL_NAME" UniqueName="LEGAL_NAME">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblLegalName" runat="server" Text='<%# Eval("LEGAL_NAME") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                                <ItemStyle Font-Bold="True" HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="GROUPS.GRP_NUM" FilterControlAltText="Filter GROUPS.GRP_NUM column"
                                                HeaderText="Group Num" SortExpression="GROUPS.GRP_NUM" UniqueName="GROUPS.GRP_NUM">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblGroupNum" runat="server" Text='<%# Eval("GROUPS.GRP_NUM") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="10%" />
                                                <ItemStyle Font-Bold="True" HorizontalAlign="Left" VerticalAlign="Top" Width="10%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="GROUPS.NAME" FilterControlAltText="Filter GROUPS.NAME column"
                                                HeaderText="Group Name" SortExpression="GROUPS.NAME" UniqueName="GROUPS.NAME">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblName" runat="server" Text='<%# Eval("GROUPS.NAME") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                                <ItemStyle Font-Bold="True" HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsPayrollBillingInfo" runat="server" DefaultContainerName="PayBillingInfoEntities"
                                    EnableFlattening="False" EntitySetName="CLIENT_PAYROLL_INFO" Include="GROUPS"
                                    Where="it.GRP_ID=@GRP_ID">
                                    <WhereParameters>
                                        <asp:ControlParameter ControlID="hfGroupid" Name="GRP_ID" DbType="Int32" PropertyName="Value" />
                                    </WhereParameters>
                                </asp:EntityDataSource>
                                <asp:EntityDataSource ID="edsGroups" runat="server" DefaultContainerName="PayBillingInfoEntities"
                                    EnableFlattening="False" EntitySetName="GROUPS">
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Button ID="btnRebindData" runat="server" Style="display: none;" />
                                <asp:HiddenField ID="hfGroupid" runat="server" />
                                <asp:HiddenField ID="hfGrpNum" runat="server" />
                                <asp:HiddenField ID="hfRowSel" runat="server" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="70%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgPayrollServices" runat="server" DataSourceID="edsClientPayrollServices"
                                    GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="100%" AllowSorting="true">
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <Selecting AllowRowSelect="True" />
                                        <ClientEvents OnGridCreated="rgPayrollServices_OnGridCreated" OnRowSelecting="rgPayrollServices_OnRowSelecting"
                                            OnRowClick="rgPayrollServices_OnRowClick" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataSourceID="edsClientPayrollServices"
                                        DataKeyNames="CLI_PAY_SRV_ID" EditMode="InPlace" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                        <CommandItemSettings AddNewRecordText="" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblServices" runat="server" Text="Services"></asp:Label>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                            CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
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
                                            <telerik:GridTemplateColumn DataField="PAYROLL_SERVICES.PAY_SRV_CODE" FilterControlWidth="80%"
                                                FilterControlAltText="Filter PAYROLL_SERVICES.PAY_SRV_CODE column" HeaderText="Service"
                                                SortExpression="PAYROLL_SERVICES.PAY_SRV_CODE" UniqueName="PAYROLL_SERVICES.PAY_SRV_CODE"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblPaySrvCode" runat="server" Text='<%# Eval("PAYROLL_SERVICES.PAY_SRV_CODE") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20%" />
                                                <ItemStyle HorizontalAlign="Left" Width="20%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PAYROLL_SERVICES.DESCRIPTION" FilterControlWidth="80%"
                                                FilterControlAltText="Filter PAYROLL_SERVICES.DESCRIPTION column" HeaderText="Description"
                                                SortExpression="PAYROLL_SERVICES.DESCRIPTION" UniqueName="PAYROLL_SERVICES.DESCRIPTION"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("PAYROLL_SERVICES.DESCRIPTION") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="50%" />
                                                <ItemStyle HorizontalAlign="Left" Width="50%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PAYROLL_SERVICES.FEE_SCHEDULE_TYPE" FilterControlWidth="80%"
                                                FilterControlAltText="Filter PAYROLL_SERVICES.FEE_SCHEDULE_TYPE column" HeaderText="Fee Type"
                                                SortExpression="PAYROLL_SERVICES.FEE_SCHEDULE_TYPE" UniqueName="PAYROLL_SERVICES.FEE_SCHEDULE_TYPE"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblFeeSchedType" runat="server" Text='<%# Eval("PAYROLL_SERVICES.FEE_SCHEDULE_TYPE") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20%" />
                                                <ItemStyle HorizontalAlign="Left" Width="20%" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsClientPayrollServices" runat="server" DefaultContainerName="PayBillingInfoEntities"
                                    EnableFlattening="False" EntitySetName="CLIENT_PAYROLL_SERVICES" Include="PAYROLL_SERVICES"
                                    OrderBy="it.DISPLAY_ORDER">
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgFeeSch" runat="server" GroupPanelPosition="Top" GridLines="None"
                                    ResolvedRenderMode="Classic" AllowSorting="true" DataSourceID="edsPaySrvFeeSch"
                                    AllowAutomaticInserts="true" AllowAutomaticDeletes="True" AllowAutomaticUpdates="True">
                                    <ValidationSettings ValidationGroup="vgPayBillFeeSch" />
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <Selecting AllowRowSelect="True" />
                                        <ClientEvents OnGridCreated="rgFeeSch_OnGridCreated" OnCommand="rgFeeSch_OnCommand" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="True" FrozenColumnsCount="2" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" AllowPaging="False" DataSourceID="edsPaySrvFeeSch"
                                        DataKeyNames="PAY_SRV_FEE_SCH_ID" CommandItemDisplay="Top" EditMode="InPlace"
                                        TableLayout="Fixed" AllowMultiColumnSorting="true">
                                        <CommandItemSettings AddNewRecordText="Add Fee Schedule" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add Fee Schedule" OnClientClick="return AddNewRecordButton_OnClientClick(this);"
                                                            CommandName="InitInsert" />
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkAddFeeSchedule" runat="server" Text="Add Fee Schedule" CommandName="InitInsert"
                                                            OnClientClick="return AddNewRecordButton_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                            CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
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
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditFeeSch" InsertText="Save">
                                                <HeaderStyle Width="60px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_CYCLES.PAYROLL_CYCLES.PRC_CODE"
                                                FilterControlAltText="Filter CLIENT_PAYROLL_CYCLES.PAYROLL_CYCLES.PRC_CODE column"
                                                HeaderText="Cycle" SortExpression="CLIENT_PAYROLL_CYCLES.PAYROLL_CYCLES.PRC_CODE"
                                                UniqueName="CLIENT_PAYROLL_CYCLES.PAYROLL_CYCLES.PRC_CODE" FilterControlWidth="70%"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbPayrollName" runat="server" DataTextField="PRC_CODE"
                                                        OnClientKeyPressing="OnClientKeyPressing" TabIndex="1" SelectedValue='<%# Bind("CLIENT_PRC_ID") %>'
                                                        DataValueField="CLIENT_PRC_ID" Filter="StartsWith" DataSourceID="sdsPaySrvFeeSchedule"
                                                        DropDownWidth="550px" Width="90%" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                        HighlightTemplatedItems="true" EmptyMessage="Select" Height="200px" 
                                                        OnClientSelectedIndexChanged="rcbPayrollName_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbPayrollName_OnClientDropDownClosed">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 180px;" align="left">
                                                                        <asp:Label ID="lblhdrPayroll" runat="server" Text="Payroll"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 150px;" align="left">
                                                                        <asp:Label ID="lblHdrCycle" runat="server" Text="Cycle"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 200px;" align="left">
                                                                        <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 180px;">
                                                                        <asp:Label ID="lblPayroll" runat="server" SkinID="NoBold" Text='<%# Eval("PAYROLL_NAME") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="width: 150px;">
                                                                        <asp:Label ID="lblPrcCode" runat="server" SkinID="NoBold" Text='<%# Eval("PRC_CODE") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="width: 200px;">
                                                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblrfvPayrollName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvPayrollName" runat="server" ErrorMessage="Please select Cycle"
                                                        ValidationGroup="vgPayBillFeeSch" ControlToValidate="rcbPayrollName" Display="Dynamic"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblPayRollName" runat="server" Text='<%# Eval("CLIENT_PAYROLL_CYCLES.PAYROLL_CYCLES.PRC_CODE") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_CYCLES.PAYROLL_NAME" HeaderText="Payroll">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblpayrollnames" runat="server" Text='<%# Eval("CLIENT_PAYROLL_CYCLES.PAYROLL_NAME") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:Label ID="lblpayrollnames" runat="server" SkinID="NoBold"></asp:Label>
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblpayrollnames" runat="server" Text='<%# Eval("CLIENT_PAYROLL_CYCLES.PAYROLL_NAME") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="130px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="RATE_TYPE" FilterControlAltText="Filter RATE_TYPE column"
                                                FilterControlWidth="70%" HeaderText="Rate Type" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" SortExpression="RATE_TYPE" UniqueName="RATE_TYPE">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbRateType" runat="server" CurrentFilterFunction="StartsWith"
                                                        Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("RATE_TYPE").CurrentFilterValue %>'
                                                        MarkFirstMatch="true" AutoPostBackOnFilter="true" OnClientSelectedIndexChanged="TitleIndexChanged"
                                                        ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                        Width="90%">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="FLAT" Value="FLAT" />
                                                            <telerik:RadComboBoxItem runat="server" Text="PER_HEAD" Value="PER_HEAD" />
                                                            <telerik:RadComboBoxItem runat="server" Text="PER_PAYCHK" Value="PER_PAYCHK" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbRateType" runat="server">
                                                        <script type="text/javascript">
                                                            function TitleIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() != "All")
                                                                    tableView.filter("RATE_TYPE", args.get_item().get_value(), "EqualTo");
                                                                else
                                                                    tableView.filter("RATE_TYPE", args.get_item().get_value(), "NoFilter");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbRateType" runat="server" SelectedValue='<%# Bind("RATE_TYPE") %>'
                                                        Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                        OnClientKeyPressing="OnClientKeyPressing" TabIndex="2" Width="90%">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="FLAT" Value="FLAT" />
                                                            <telerik:RadComboBoxItem runat="server" Text="PER_HEAD" Value="PER_HEAD" />
                                                            <telerik:RadComboBoxItem runat="server" Text="PER_PAYCHK" Value="PER_PAYCHK" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblrfvRateType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvRateType" runat="server" ErrorMessage="Please select Rate Type"
                                                        ValidationGroup="vgPayBillFeeSch" ControlToValidate="rcbRateType" Display="Dynamic"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRateType" runat="server" Text='<%# Eval("RATE_TYPE") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="FROM_RANGE" DataType="System.Int16" FilterControlAltText="Filter FROM_RANGE column"
                                                FilterControlWidth="70%" HeaderText="Range" SortExpression="FROM_RANGE" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true" UniqueName="FROM_RANGE">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbFromRange" runat="server" Text='<%# Bind("FROM_RANGE") %>'
                                                        TabIndex="3" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0" Width="80%"
                                                        Style="text-align: right;" MaxLength="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfvFromRange" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvFromRange" runat="server" ErrorMessage="Please enter From Range"
                                                        ValidationGroup="vgPayBillFeeSch" ControlToValidate="rntbFromRange" Display="Dynamic"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblFromRange" runat="server" Text='<%# Eval("FROM_RANGE") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="UPTO_RANGE" DataType="System.Int16" FilterControlAltText="Filter UPTO_RANGE column"
                                                FilterControlWidth="70%" HeaderText="Upto" SortExpression="UPTO_RANGE" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true" UniqueName="UPTO_RANGE">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbUptoRange" runat="server" Text='<%# Bind("UPTO_RANGE") %>'
                                                        TabIndex="4" MaxLength="4" NumberFormat-GroupSeparator="" Width="80%" NumberFormat-DecimalDigits="0"
                                                        Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfvUptoRange" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvUptoRange" runat="server" ErrorMessage="Please enter Upto Range"
                                                        ValidationGroup="vgPayBillFeeSch" ControlToValidate="rntbUptoRange" Display="Dynamic"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblUptoRange" runat="server" Text='<%# Eval("UPTO_RANGE") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="FEE_AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter FEE_AMOUNT column"
                                                DefaultInsertValue="0" FilterControlWidth="70%" HeaderText="Fee" SortExpression="FEE_AMOUNT"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" UniqueName="FEE_AMOUNT">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbFeeAmount" runat="server" Text='<%# Bind("FEE_AMOUNT") %>'
                                                        TabIndex="5" Type="Number" MaxLength="9" NumberFormat-DecimalDigits="2" Width="90%"
                                                        Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfvFeeAmount" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvFeeAmount" runat="server" ErrorMessage="Please enter Fee Amount"
                                                        ValidationGroup="vgPayBillFeeSch" ControlToValidate="rntbFeeAmount" Display="Dynamic"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblFeeAmount" runat="server" Text='<%#string.Format("{0:n2}", Eval("FEE_AMOUNT")) %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" AutoPostBackOnFilter="true"
                                                FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="70%" UniqueName="EFFECTIVE_DATE">
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpEffecDate" runat="server" Width="100px" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'
                                                        Style="text-align: right;">
                                                        <DateInput ID="diEffecDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="6" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblrfvEffecDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvEffecDate" runat="server" ErrorMessage="Please enter Eff Date"
                                                        ValidationGroup="vgPayBillFeeSch" ControlToValidate="rdpEffecDate" Display="Dynamic"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblEffecDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                                HeaderText="Term Date" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                FilterControlWidth="70%" SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE">
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="100px" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'
                                                        Style="text-align: right;">
                                                        <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="7" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:CompareValidator ID="cvTermDate" runat="server" ControlToCompare="rdpEffecDate"
                                                        ForeColor="Red" ControlToValidate="rdpTermDate" Display="Dynamic" ErrorMessage="<br>Please enter the Term Date greater than Eff Date"
                                                        Operator="GreaterThanEqual" Type="Date" ValidationGroup="vgPayBillFeeSch">
                                                    </asp:CompareValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="170px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ADDITIONAL_AMOUNT" DataType="System.Decimal"
                                                FilterControlAltText="Filter ADDITIONAL_AMOUNT column" HeaderText="Addl Amt"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DefaultInsertValue="0"
                                                FilterControlWidth="70%" SortExpression="ADDITIONAL_AMOUNT" UniqueName="ADDITIONAL_AMOUNT">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbAddtnlAmount" runat="server" Text='<%# Bind("ADDITIONAL_AMOUNT") %>'
                                                        TabIndex="8" MaxLength="9" NumberFormat-DecimalDigits="2" Width="90%" Style="text-align: right;"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfvAddtnlAmount" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvAddtnlAmount" runat="server" ErrorMessage="Please enter Addl Amount"
                                                        ValidationGroup="vgPayBillFeeSch" ControlToValidate="rntbAddtnlAmount" Display="Dynamic"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblAddtnlAmount" runat="server" Text='<%#string.Format("{0:n2}", Eval("ADDITIONAL_AMOUNT")) %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="REDUCE_HEADCOUNT" DataType="System.Int16"
                                                FilterControlAltText="Filter REDUCE_HEADCOUNT column" HeaderText="Reduce HC"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DefaultInsertValue="0"
                                                FilterControlWidth="70%" SortExpression="REDUCE_HEADCOUNT" UniqueName="REDUCE_HEADCOUNT">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbReduceHeadCnt" runat="server" Text='<%# Bind("REDUCE_HEADCOUNT") %>'
                                                        TabIndex="9" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0" Width="80%"
                                                        Style="text-align: right;" MaxLength="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfvReduceHeadCnt" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvReduceHeadCnt" runat="server" ErrorMessage="Please enter Reduce HC"
                                                        ValidationGroup="vgPayBillFeeSch" ControlToValidate="rntbReduceHeadCnt" Display="Dynamic"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblReducHdCnt" runat="server" Text='<%# Eval("REDUCE_HEADCOUNT") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                UniqueName="DeleteFeeSch" ConfirmTextFormatString="Are you sure you want to delete the Fee Schedule : {0} ?"
                                                ConfirmTextFields="CLIENT_PAYROLL_CYCLES.PAYROLL_CYCLES.PRC_CODE">
                                                <HeaderStyle Width="50px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="50px" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsPaySrvFeeSch" runat="server" DefaultContainerName="PayBillingInfoEntities"
                                    EnableFlattening="False" EntitySetName="PAY_SRV_FEE_SCHEDULES" Include="CLIENT_PAYROLL_CYCLES,CLIENT_PAYROLL_CYCLES.PAYROLL_CYCLES"
                                    EnableInsert="true" EnableDelete="true" EnableUpdate="true" OrderBy="it.EFFECTIVE_DATE">
                                    <InsertParameters>
                                        <asp:ControlParameter ControlID="rgPayrollServices" Name="CLI_PAY_SRV_ID" DbType="Int32"
                                            PropertyName="SelectedValue" />
                                        <asp:Parameter Name="PAY_SRV_FEE_SCH_ID" DbType="Int32" />
                                        <asp:Parameter Name="CLIENT_PRC_ID" DbType="Int32" />
                                    </InsertParameters>
                                </asp:EntityDataSource>
                                <asp:SqlDataSource ID="sdsPaySrvFeeSchedule" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT client_prc_id
                                        , payroll_name
                                        , prc_code
                                        , description
                                    FROM 
                                        client_payroll_cycles_view 
                                    WHERE 
                                        client_pay_info_id = :P_CLIENT_PAY_INFO_ID ">
                                    <SelectParameters>
                                        <asp:ControlParameter Name="P_CLIENT_PAY_INFO_ID" ControlID="rgPayrollBillingInfo"
                                            PropertyName="SelectedValue" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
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
