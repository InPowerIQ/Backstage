<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimRoutingRules.aspx.vb"
    Inherits="PM_ClaimRoutingRules" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmClaimRouting" runat="server">
    <telerik:RadScriptManager ID="rsmClaimRouting" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpClaimRouting" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramClaimRouting" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="divClaimRouting">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divClaimRouting" LoadingPanelID="ralpClaimRouting" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbRoutingRules" runat="server">
        <script type="text/javascript" language="javascript">
            var SelectedIndex;
            var AllowRowSelect = "Y";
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

                rgOrganizationUsers_OnGridCreated();
                rgRoutingRules_OnGridCreated();
                rgCategory_OnGridCreated();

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

            function rgOrganizationUsers_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgOrganizationUsers.ClientID %>").GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.23;

                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgOrganizationUsers.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + "px";
                        $find("<%= rgOrganizationUsers.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgOrganizationUsers.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }

                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        $find("<%= rgOrganizationUsers.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgOrganizationUsers.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find("<%= rgOrganizationUsers.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgOrganizationUsers.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }


            function rgRoutingRules_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgRoutingRules.ClientID %>").GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.3;

                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgRoutingRules.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + "px";
                        $find("<%= rgRoutingRules.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgRoutingRules.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }

                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        $find("<%= rgRoutingRules.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgRoutingRules.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find("<%= rgRoutingRules.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgRoutingRules.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }
            // Resize the grid while resizing the window.
            window.onresize = function () {
                rgOrganizationUsers_OnGridCreated($find("<%= rgOrganizationUsers.ClientID %>"), '');
                rgRoutingRules_OnGridCreated($find("<%= rgRoutingRules.ClientID %>"), '');
                rgCategory_OnGridCreated($find("<%= rgCategory.ClientID %>"), '');

            }
            function rcbGroup_SelectedIndexChanged(sender, args) {

                var lbLGrpName = document.getElementById(sender.get_id().replace("ucGroupForGrid_rcbGroup", "lblInsertName"))
                var lblOfficeKey = document.getElementById(sender.get_id().replace("ucGroupForGrid_rcbGroup", "lblInsertOffKey"))
                lbLGrpName.innerHTML = sender.get_selectedItem().get_attributes().getAttribute("name")
                var grpid = sender.get_selectedItem().get_value()
                PageMethods.GetOfficeKey(grpid,
               function GetOfficeKeySuccess(GrpID) {
                   lblOfficeKey.innerHTML = GrpID
               });

            }

            function rgRoutingRules_OnCommand(sender, args) {

                if (args.get_commandName() == "Edit") {
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                        alert("Please Save or Cancel the changes");
                        args.set_cancel(true);
                    }
                }
                if (args.get_commandName() == "PerformInsert") {
                    var rcbgroup = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "ucGroupForGrid_rcbGroup");
                    if (rcbgroup.get_value() == "") {
                        alert("Plesae Select Group Num");
                        args.set_cancel(true);
                        return false;
                    }
                    var chkARUser = $telerik.findElement(sender.get_masterTableView().get_insertItem(), "chkEditARUserFlag");
                    var chkClaimUser = $telerik.findElement(sender.get_masterTableView().get_insertItem(), "chkEditClaimUserFlag");
                    if (chkARUser.checked == false && chkClaimUser.checked == false) {

                        alert("Please Select Claims user or AR user");
                        args.set_cancel(true);
                        return false;
                    }
                }
                if (args.get_commandName() == "Update") {
                    var chkARUser = sender.get_masterTableView().get_editItems()[0].findElement("chkEditARUserFlag");
                    var chkClaimUser = sender.get_masterTableView().get_editItems()[0].findElement("chkEditClaimUserFlag");


                    if (chkARUser.checked == false && chkClaimUser.checked == false) {

                        alert("Please Select Claims user or AR user");
                        args.set_cancel(true);
                        return false;
                    }
                }

            }


            function lnkAddRoutingRule_OnClientClick(sender, args) {
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                    alert("Please Save or Cancel the changes");
                    return false;
                }
                if ($find("rgOrganizationUsers").get_selectedItems().length == 0) {
                    alert("Please select Organization User");
                    return false;

                }
            }
            function lnkAddRoutingCategory_OnClientClick(sender, args) {
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                    alert("Please Save or Cancel the changes");
                    return false;
                }
                if ($find("rgOrganizationUsers").get_selectedItems().length == 0) {
                    alert("Please select Organization User");
                    return false;

                }
                if ($find("rgRoutingRules").get_selectedItems().length == 0) {
                    alert("Please select Routing Rule");
                    return false;

                }
            }
            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());


                    }
                }
            }
            function ibGetClaims_OnClientClick(sender) {

                var RowIndex = sender.parentElement.parentElement.rowIndex - 1;
                var OrgID = $find("<%= rgOrganizationUsers.ClientID %>").get_masterTableView().get_dataItems()[RowIndex].getDataKeyValue("org_usr_id");
                $find("<%= rgOrganizationUsers.ClientID %>").get_masterTableView().clearSelectedItems();
                $find("<%= rgOrganizationUsers.ClientID %>").get_masterTableView().get_dataItems()[RowIndex].set_selected(true);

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
            function rgCategory_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("vgCategory")) {
                        return false;
                    }
                }

                if (args.get_commandName() == "CancelInsert") {
                    args.set_cancel(false);
                }
                if (args.get_commandName() == "Edit") {
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                        alert("Please Save or Cancel the changes");
                        args.set_cancel(true);
                    }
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


            function rgCategory_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgCategory.ClientID %>").GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.12;

                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgCategory.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + "px";
                        $find("<%= rgCategory.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgCategory.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }

                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        $find("<%= rgCategory.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgCategory.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find("<%= rgCategory.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgCategory.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }
            function rcbRoutingCategory_OnClientKeyPressing(sender, args) {

                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());


                    }
                }
            }

            function rcbCategory_OnClientSelectedIndexChanged(sender, args) {
                if (sender._selectedItem != null) {
                    var Description = args.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                    document.getElementById(sender.get_id().replace("rcbRoutingCategory", "lblDescription")).innerHTML = Description;
                }
            }

            function rcbRoutingCategory_OnClientDropDownClosed(sender, args) {
                if (sender._selectedItem == null) {
                    document.getElementById(sender.get_id().replace("rcbRoutingCategory", "lblDescription")).innerHTML = "";
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <div id="divClaimRouting" runat="server">
        <table id="tblClaimRouting" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table id="tblOrganizationUser" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgOrganizationUsers" runat="server" DataSourceID="sdsOrganizationUsers"
                                    AllowFilteringByColumn="false" AllowSorting="true" Width="100%" GroupPanelPosition="Top"
                                    resolvedrendermode="Classic">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <ClientEvents OnCommand="radgrid_OnCommand" OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting"
                                            OnGridCreated="rgOrganizationUsers_OnGridCreated" />
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="ORG_USR_ID" EditMode="InPlace"
                                        CommandItemDisplay="Top" AllowMultiColumnSorting="true" Width="100%" ClientDataKeyNames="org_usr_id">
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkClaimroutingrules" runat="server" Text="" CommandName="InitInsert"
                                                            SkinID="NoBold"></asp:LinkButton>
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
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="ClaimRoutingRulesEditCmdClmn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="USERNAME" FilterControlAltText="Filter USERNAME column"
                                                AllowSorting="true" HeaderText="User Name" SortExpression="USERNAME" UniqueName="USERNAME"
                                                AllowFiltering="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblUserName" runat="server" SkinID="NoBold" Text='<%# Eval("USERNAME") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItUserName" runat="server" SkinID="NoBold" Text='<%# Eval("USERNAME") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="110px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="FIRST_NAME" FilterControlAltText="Filter FIRST_NAME column"
                                                AllowSorting="true" HeaderText="First Name" SortExpression="FIRST_NAME" UniqueName="FIRST_NAME"
                                                AllowFiltering="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblFirstName" runat="server" SkinID="NoBold" Text='<%# Eval("FIRST_NAME") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItFirstName" runat="server" SkinID="NoBold" Text='<%# Eval("FIRST_NAME") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="110px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="LAST_NAME" FilterControlAltText="Filter LAST_NAME column"
                                                AllowSorting="true" HeaderText="Last Name" SortExpression="LAST_NAME" UniqueName="LAST_NAME"
                                                AllowFiltering="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblLastName" runat="server" SkinID="NoBold" Text='<%# Eval("LAST_NAME") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItLastName" runat="server" SkinID="NoBold" Text='<%# Eval("LAST_NAME") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="110px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                                                AllowFiltering="true" HeaderText="Active ?" SortExpression="ACTIVE_FLAG" AllowSorting="true"
                                                UniqueName="ACTIVE_FLAG" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                                CurrentFilterFunction="StartsWith">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbACTIVE_FLAG" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbACTIVE_FLAG_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                        Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbACTIVE_FLAG" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbACTIVE_FLAG_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbACTIVE_FLAG" runat="server" TabIndex="1" Checked='<%# If(Eval("ACTIVE_FLAG") Is DBNull.Value, "True", IIF(Eval("ACTIVE_FLAG")="Y","True","False")) %>' />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbItACTIVE_FLAG" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>'
                                                        Enabled="false" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="70px"
                                                    Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Wrap="True" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CLAIMS_INBOX_CNT" FilterControlAltText="Filter CLAIMS_INBOX_CNT column"
                                                HeaderText="Claims Inbox Count" SortExpression="CLAIMS_INBOX_CNT" UniqueName="CLAIMS_INBOX_CNT"
                                                AllowSorting="true" AllowFiltering="true" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblCount" runat="server" SkinID="NoBold" Text='<%# Eval("CLAIMS_INBOX_CNT") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItCount" runat="server" SkinID="NoBold" Text='<%# Eval("CLAIMS_INBOX_CNT") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                    Width="70px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PRE_AUTH_COUNT" FilterControlAltText="Filter PRE_AUTH_COUNT column"
                                                HeaderText="Pre Auth Count" SortExpression="PRE_AUTH_COUNT" UniqueName="PRE_AUTH_COUNT"
                                                AllowSorting="true" AllowFiltering="true" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblPreAuthCount" runat="server" SkinID="NoBold" Text='<%# Eval("PRE_AUTH_COUNT") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItPreAuthCount" runat="server" SkinID="NoBold" Text='<%# Eval("PRE_AUTH_COUNT") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                    Width="70px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="AR_COUNT" FilterControlAltText="Filter AR_COUNT column"
                                                HeaderText="AR Count" SortExpression="AR_COUNT" UniqueName="AR_COUNT" AllowSorting="true"
                                                AllowFiltering="true" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblARCount" runat="server" SkinID="NoBold" Text='<%# Eval("AR_COUNT") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItARCount" runat="server" SkinID="NoBold" Text='<%# Eval("AR_COUNT") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                    Width="70px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                AllowFiltering="false" AllowSorting="false">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="ibGetClaims" runat="server" ToolTip="Get Transactions" ImageUrl="~/Picture/Get_Claims.jpg"
                                                        Width="20px" Height="20px" CommandName="GetClaims" OnClientClick="return ibGetClaims_OnClientClick(this)" />
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                </EditItemTemplate>
                                                <HeaderStyle Width="30px"></HeaderStyle>
                                                <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td align="center" style="padding-left: 80%">
                                <table>
                                    <tr>
                                        <td>
                                            <telerik:RadButton ID="rbDistribute" runat="server" Text="Distribute" Width="120px"
                                                Style="text-align: center;">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table id="tblRouting" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgRoutingRules" runat="server" DataSourceID="EDSClaimRoutingRules"
                                    GridLines="None" AllowSorting="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                    AllowAutomaticDeletes="true" Width="100%" GroupPanelPosition="Top" resolvedrendermode="Classic">
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <ClientEvents OnCommand="rgRoutingRules_OnCommand" OnRowClick="radgrid_OnRowClick"
                                            OnGridCreated="rgRoutingRules_OnGridCreated" OnRowSelecting="radgrid_OnRowSelecting" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="AMD_ROU_RUL_ID" DataSourceID="EDSClaimRoutingRules"
                                        Width="100%" AllowMultiColumnSorting="true" EditMode="InPlace" CommandItemDisplay="Top">
                                        <CommandItemSettings AddNewRecordText="Add Routing Rule" RefreshText="" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add Routing Rules" CommandName="InitInsert" OnClientClick="return lnkAddRoutingRule_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkClaimRouting" runat="server" Text="Add Routing Rule" CommandName="InitInsert"
                                                            OnClientClick="return lnkAddRoutingRule_OnClientClick(this);" SkinID="NoBold"></asp:LinkButton>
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
                                        <NoRecordsTemplate>
                                            <div align="center">
                                                No records to display.
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="GROUPS.GRP_NUM" FilterControlAltText="Filter AMD_ROU_RUL_ID column"
                                                HeaderText="Group Num" SortExpression="GROUPS.GRP_NUM" UniqueName="GRP_NUM" AutoPostBackOnFilter="true"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="65%" HeaderStyle-Width="140px"
                                                ItemStyle-Width="140px">
                                                <InsertItemTemplate>
                                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblErrorCode" runat="server" SkinID="NoBold" Text='<%# Eval("GROUPS.GRP_NUM") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblGroupNum" runat="server" SkinID="NoBold" Text='<%# Eval("GROUPS.GRP_NUM") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="GROUPS.AMD_OFFICE_KEY" FilterControlAltText="Filter AMD_ROU_RUL_ID column"
                                                HeaderText="Office Key" SortExpression="GROUPS.AMD_OFFICE_KEY" UniqueName="AMD_OFFICE_KEY"
                                                HeaderStyle-VerticalAlign="Top" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                FilterControlWidth="65%" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                                <InsertItemTemplate>
                                                    <asp:Label ID="lblInsertOffKey" runat="server" SkinID="NoBold"></asp:Label>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblOffKey" runat="server" SkinID="NoBold" Text='<%# Eval("GROUPS.AMD_OFFICE_KEY") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblAMDOffKey" runat="server" SkinID="NoBold" Text='<%# Eval("GROUPS.AMD_OFFICE_KEY") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CLAIMS_ENTRY_USER_FLAG" FilterControlAltText="Filter CLAIMS_ENTRY_USER_FLAG column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Claims User?"
                                                HeaderStyle-Width="65px" ItemStyle-Width="65px" SortExpression="CLAIMS_ENTRY_USER_FLAG"
                                                UniqueName="CLAIMS_ENTRY_USER_FLAG" FilterControlWidth="58%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbClaimsEntry" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CLAIMS_ENTRY_USER_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbClaimsEntry_OnClientSelectedIndexChanged" Width="50px"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                        ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbClaimsEntry" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbClaimsEntry_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("CLAIMS_ENTRY_USER_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("CLAIMS_ENTRY_USER_FLAG", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="chkEditClaimUserFlag" TabIndex="2" runat="server" Checked='<%# IF(Eval("CLAIMS_ENTRY_USER_FLAG") Is DBNull.Value, "False", IIF(Eval("CLAIMS_ENTRY_USER_FLAG") = "Y", "True", "False")) %>' /></EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="chkItemClaimUserFlag" runat="server" Checked='<%# IF(Eval("CLAIMS_ENTRY_USER_FLAG") Is DBNull.Value, "False", IIF(Eval("CLAIMS_ENTRY_USER_FLAG") = "Y", "True", "False")) %>'
                                                        Enabled="false" /></ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ADS_PRE_AUTH_FLAG" FilterControlAltText="Filter ADS_PRE_AUTH_FLAG column"
                                                HeaderText="Injury PreAuth?" SortExpression="ADS_PRE_AUTH_FLAG" UniqueName="ADS_PRE_AUTH_FLAG"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="50%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbAdsPreAuthFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ADS_PRE_AUTH_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="FilterPreAuthIndexChanged" Width="80%" MarkFirstMatch="true"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbAdsPreAuth" runat="server">
                                                        <script type="text/javascript">
                                                            function FilterPreAuthIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("ADS_PRE_AUTH_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("ADS_PRE_AUTH_FLAG", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbADSPreAuthFlag" runat="server" TabIndex="3" Checked='<%# IF(Eval("ADS_PRE_AUTH_FLAG") Is DBNull.Value,"False",IIF(Eval("ADS_PRE_AUTH_FLAG")="Y","True","False")) %>' />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbITAdsPreAuthFlag" runat="server" Checked='<%# IIF(Eval("ADS_PRE_AUTH_FLAG")="Y","True","False") %>'
                                                        Enabled="false" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="80px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="AR_USER_FLAG" FilterControlAltText="Filter AR_USER_FLAG column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="AR User?"
                                                HeaderStyle-Width="70px" ItemStyle-Width="70px" FilterControlWidth="60%" SortExpression="AR_USER_FLAG"
                                                UniqueName="AR_USER_FLAG">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbARUser" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("AR_USER_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbARUser_OnClientSelectedIndexChanged" Width="50px"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                        ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbARUser" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbARUser_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("AR_USER_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("AR_USER_FLAG", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="chkEditARUserFlag" runat="server" TabIndex="4" Checked='<%# IF(Eval("AR_USER_FLAG") Is DBNull.Value, "False", IIF(Eval("AR_USER_FLAG") = "Y", "True", "False")) %>' /></EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="chkItemARUserFlag" runat="server" Checked='<%# IF(Eval("AR_USER_FLAG") Is DBNull.Value, "False", IIF(Eval("AR_USER_FLAG") = "Y", "True", "False")) %>'
                                                        Enabled="false" /></ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PM_CLAIMS_FLAG" FilterControlAltText="Filter PM_CLAIMS_FLAG column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Health?"
                                                HeaderStyle-Width="70px" ItemStyle-Width="70px" FilterControlWidth="60%" SortExpression="PM_CLAIMS_FLAG"
                                                UniqueName="PM_CLAIMS_FLAG">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbPmClaim" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PM_CLAIMS_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbPmClaim_OnClientSelectedIndexChanged" Width="50px"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                        ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbPmClaim" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbPmClaim_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("PM_CLAIMS_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("PM_CLAIMS_FLAG", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="chkEditClaimFlag" runat="server" TabIndex="5" Checked='<%# IF(Eval("PM_CLAIMS_FLAG") Is DBNull.Value, "False", IIF(Eval("PM_CLAIMS_FLAG") = "Y", "True", "False")) %>' /></EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="chkItemClaimFlag" runat="server" Checked='<%# IF(Eval("PM_CLAIMS_FLAG") Is DBNull.Value, "False", IIF(Eval("PM_CLAIMS_FLAG") = "Y", "True", "False")) %>'
                                                        Enabled="false" /></ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="EXTERNAL_CLAIMS_FLAG" FilterControlAltText="Filter EXTERNAL_CLAIMS_FLAG column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="External?"
                                                HeaderStyle-Width="70px" ItemStyle-Width="70px" FilterControlWidth="60%" SortExpression="EXTERNAL_CLAIMS_FLAG"
                                                UniqueName="EXTERNAL_CLAIMS_FLAG">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbExternal" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EXTERNAL_CLAIMS_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbExternal_OnClientSelectedIndexChanged" Width="50px"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                        ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbExternal" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbExternal_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("EXTERNAL_CLAIMS_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("EXTERNAL_CLAIMS_FLAG", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="chkEditExternalFlag" runat="server" TabIndex="6" Checked='<%# IF(Eval("EXTERNAL_CLAIMS_FLAG") Is DBNull.Value, "False", IIF(Eval("EXTERNAL_CLAIMS_FLAG") = "Y", "True", "False")) %>' />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="chkItemExternalFlag" runat="server" Checked='<%# IF(Eval("EXTERNAL_CLAIMS_FLAG") Is DBNull.Value, "False", IIF(Eval("EXTERNAL_CLAIMS_FLAG") = "Y", "True", "False")) %>'
                                                        Enabled="false" /></ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="COUNSEL_CLAIMS_FLAG" FilterControlAltText="Filter COUNSEL_CLAIMS_FLAG column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Counseling?"
                                                HeaderStyle-Width="78px" ItemStyle-Width="78px" FilterControlWidth="65%" SortExpression="COUNSEL_CLAIMS_FLAG"
                                                UniqueName="COUNSEL_CLAIMS_FLAG">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbCounselClaim" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("COUNSEL_CLAIMS_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbCounselClaim_OnClientSelectedIndexChanged" Width="50px"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                        ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbCounselClaim" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbCounselClaim_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("COUNSEL_CLAIMS_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("COUNSEL_CLAIMS_FLAG", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="chkCounselFlag" runat="server" TabIndex="7" Checked='<%# IF(Eval("COUNSEL_CLAIMS_FLAG") Is DBNull.Value, "False", IIF(Eval("COUNSEL_CLAIMS_FLAG") = "Y", "True", "False")) %>' /></EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="chkItemCounselFlag" runat="server" Checked='<%# IF(Eval("COUNSEL_CLAIMS_FLAG") Is DBNull.Value, "False", IIF(Eval("COUNSEL_CLAIMS_FLAG") = "Y", "True", "False")) %>'
                                                        Enabled="false" /></ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ADS_CLAIMS_FLAG" FilterControlAltText="Filter ADS_CLAIMS_FLAG column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="ADS?"
                                                HeaderStyle-Width="60px" ItemStyle-Width="60px" FilterControlWidth="50%" SortExpression="ADS_CLAIMS_FLAG"
                                                UniqueName="ADS_CLAIMS_FLAG">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbADSClaimFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ADS_CLAIMS_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbADSClaimFlag_OnClientSelectedIndexChanged" Width="50px"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                        ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbADSClaimFlag" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbADSClaimFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("ADS_CLAIMS_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("ADS_CLAIMS_FLAG", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="chkADSFlag" runat="server" TabIndex="8" Checked='<%# IF(Eval("ADS_CLAIMS_FLAG") Is DBNull.Value, "False", IIF(Eval("ADS_CLAIMS_FLAG") = "Y", "True", "False")) %>' /></EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="chkItemADSFlag" runat="server" Checked='<%# IF(Eval("ADS_CLAIMS_FLAG") Is DBNull.Value, "False", IIF(Eval("ADS_CLAIMS_FLAG") = "Y", "True", "False")) %>'
                                                        Enabled="false" /></ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="VOI_USER_FLAG" FilterControlAltText="Filter VOI_USER_FLAG column"
                                                HeaderText="VOI User?" SortExpression="VOI_USER_FLAG" UniqueName="VOI_USER_FLAG"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="50%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbVoiUser" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("VOI_USER_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="FilterVoiUserIndexChanged" Width="50px" MarkFirstMatch="true"
                                                        Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbVoiUser" runat="server">
                                                        <script type="text/javascript">
                                                            function FilterVoiUserIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("VOI_USER_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("VOI_USER_FLAG", args.get_item().get_value(), "EqualTo");


                                                            }

                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbVoiUserFlag" runat="server" TabIndex="9" Checked='<%# IF(Eval("VOI_USER_FLAG") Is DBNull.Value,"False",IIF(Eval("VOI_USER_FLAG")="Y","True","False")) %>' />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbITVoiUserFlag" runat="server" Checked='<%# IIF(Eval("VOI_USER_FLAG")="Y","True","False") %>'
                                                        Enabled="false" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top"  Width="50px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="GROUPS.NAME" HeaderText="Name" SortExpression="GROUPS.NAME"
                                                FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                HeaderStyle-Width="180px" ItemStyle-Width="180px" UniqueName="NAME">
                                                <InsertItemTemplate>
                                                    <asp:Label ID="lblInsertName" runat="server" SkinID="NoBold"></asp:Label>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lbLGrpName" SkinID="NoBold" runat="server" Text='<%# Eval("GROUPS.NAME") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblName" SkinID="NoBold" runat="server" Text='<%# Eval("GROUPS.NAME") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                ConfirmTextFields="GROUPS.GRP_NUM" ConfirmTextFormatString="Are you sure you want to delete this Routing Rule  - {0}? "
                                                UniqueName="DeleteColumn">
                                                <ItemStyle Width="50px" HorizontalAlign="Center" CssClass="MyImageButton" VerticalAlign="Top"
                                                    Wrap="false" />
                                                <HeaderStyle Width="50px" Wrap="false" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                    <table id="tblCategory" runat="server" width="70%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgCategory" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                    AllowAutomaticDeletes="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                    DataSourceID="edsRoutingCategories" HeaderStyle-Font-Bold="true" AllowFilteringByColumn="false"
                                    AllowSorting="true" Width="100%">
                                    <ValidationSettings ValidationGroup="vgCategory" />
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgCategory_OnGridCreated" OnCommand="rgCategory_OnCommand"
                                            OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                        DataKeyNames="PM_AR_CAT_ROU_USR_ID" DataSourceID="edsRoutingCategories" EditMode="InPlace">
                                        <CommandItemSettings AddNewRecordText="Add AR Category" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td>
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add AR Category" OnClientClick="return lnkAddRoutingCategory_OnClientClick(this);"
                                                            CommandName="InitInsert" />
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkRoutingCategory" runat="server" Text="Add AR Category" CommandName="InitInsert"
                                                            OnClientClick="return lnkAddRoutingCategory_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="95%" style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            Visible="False">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="95%" style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            Visible="False">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="95%" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="CategoryEditCmdClmn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="PM_AR_CATEGORIES.CATEGORY_CODE" FilterControlAltText="Filter PM_AR_CATEGORIES.CATEGORY_CODE column"
                                                HeaderText="AR Category" SortExpression="PM_AR_CATEGORIES.CATEGORY_CODE" UniqueName="PM_AR_CATEGORIES.CATEGORY_CODE"
                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AllowFiltering="True">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbRoutingCategory" runat="server" Width="80%" DataSourceID="sdsRoutingCategory"
                                                        ChangeTextOnKeyBoardNavigation="true" SelectedValue='<%# Bind("PM_AR_CAT_ID") %>'
                                                        OnClientKeyPressing="rcbRoutingCategory_OnClientKeyPressing" EnableLoadOnDemand="true"
                                                        MarkFirstMatch="true" Filter="StartsWith" DataTextField="CATEGORY_CODE" OnClientDropDownClosed="rcbRoutingCategory_OnClientDropDownClosed"
                                                        DataValueField="PM_AR_CAT_ID" EmptyMessage="Select" DropDownWidth="350px" HighlightTemplatedItems="true"
                                                        OnClientSelectedIndexChanged="rcbCategory_OnClientSelectedIndexChanged" Style="text-transform: uppercase"
                                                        TabIndex="1">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 160px">
                                                                        <asp:Label ID="lblCatHdr" runat="server" Text="AR Category"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 180px">
                                                                        <asp:Label ID="lblCatDescHdr" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td valign="top" style="width: 160px">
                                                                        <asp:Label ID="lblGlAcc" runat="server" SkinID="NoBold" Text='<%# Eval("CATEGORY_CODE") %>'></asp:Label>
                                                                    </td>
                                                                    <td valign="top" style="width: 180px">
                                                                        <asp:Label ID="lblGLDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblGLStar" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvGLAccount" runat="server" ControlToValidate="rcbRoutingCategory"
                                                        ValidationGroup="vgCategory" Display="Dynamic" InitialValue="" ErrorMessage="Please select AR Category"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblGlAccount" runat="server" SkinID="NoBold" Text='<%# Eval("PM_AR_CATEGORIES.CATEGORY_CODE") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="35%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="35%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PM_AR_CATEGORIES.DESCRIPTION" FilterControlAltText="Filter PM_AR_CATEGORIES.DESCRIPTION column"
                                                HeaderText="Description" SortExpression="PM_AR_CATEGORIES.DESCRIPTION" UniqueName="PM_AR_CATEGORIES.DESCRIPTION"
                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblDescription" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDescriptionIT" runat="server" SkinID="NoBold" Text='<%# Eval("PM_AR_CATEGORIES.DESCRIPTION") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="200px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200PX" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="CategoryDelCmdClmn"
                                                ConfirmTextFormatString="Are you sure you want to delete this AR Category - {0}?"
                                                ConfirmTextFields="PM_AR_CATEGORIES.CATEGORY_CODE" FilterControlAltText="Filter DelCmdClmn column">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="True" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsRoutingCategories" runat="server" ConnectionString="name=PMBillingSetupExtEntities"
                                    DefaultContainerName="PMAdminEntities" EnableDelete="True" EnableFlattening="False"
                                    Include="PM_AR_CATEGORIES" EnableInsert="True" EnableUpdate="True" EntitySetName="PM_AR_CAT_ROUTE_USERS">
                                    <WhereParameters>
                                        <asp:ControlParameter ControlID="rgRoutingRules" PropertyName="SelectedValue" DbType="Int32" />
                                    </WhereParameters>
                                    <InsertParameters>
                                        <asp:ControlParameter ControlID="rgRoutingRules" PropertyName="SelectedValue" DefaultValue="0"
                                            Name="AMD_ROU_RUL_ID" DbType="Int32" />
                                    </InsertParameters>
                                </asp:EntityDataSource>
                                <asp:SqlDataSource ID="sdsRoutingCategory" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
                                             pac.pm_ar_cat_id
                                            ,pac.category_code
                                            ,pac.description
                                      FROM
                                           pm_ar_categories pac
                                      WHERE 
                                            NOT EXISTS
                                            (SELECT 1 FROM pm_ar_cat_route_users pacru WHERE pacru.pm_ar_cat_id = pac.pm_ar_cat_id AND pacru.amd_rou_rul_id = :P_AMD_ROU_RUL_ID) 
                                            AND pac.sys_defined_flag = 'N'">
                                    <SelectParameters>
                                        <asp:ControlParameter Name="P_AMD_ROU_RUL_ID" ControlID="rgRoutingRules" PropertyName="SelectedValue" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                        <tr align="center">
                            <td>
                                <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red"></asp:Label>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfSaveChanges" runat="server" />
                </td>
            </tr>
        </table>
        <asp:SqlDataSource ID="sdsOrganizationUsers" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="WITH injury AS (
                            SELECT
                                    apaqt.pre_auth_org_usr_id
                            FROM
 		                            ads_pre_auth_queue_txns 		    apaqt
                                    JOIN injury_incidents      		ii      ON (ii.inj_inc_id = apaqt.inj_inc_id)
                                    JOIN students         		    s       ON ( ii.stu_id = s.stu_id )
                                    JOIN parties                    pty     ON ( s.pty_id = pty.pty_id )
                                    JOIN groups           		    g       ON ( s.grp_id = g.grp_id )
                                    JOIN group_amd_billing_info     gabi    ON ( g.grp_id = gabi.grp_id AND gabi.ads_billing_method IN ( 'CLIENT', 'INTERNAL') )
                                    JOIN student_insurance_info     sii       ON ( ii.stu_id = sii.stu_id AND sii.counseling_carrier_flag = 'N' 
                                                                                                                    AND sii.insurance_category = 'PRIMARY' 
                                                                                                                    AND ii.injury_date BETWEEN NVL(sii.effective_date, ii.injury_date) 
                                                                                                                    AND NVL(sii.expiration_date, ii.injury_date)AND sii.delete_flag = 'N')
                                    LEFT JOIN insurance_carriers             ic         ON ( ic.ins_car_id = sii.ins_car_id  )
                                    LEFT JOIN pm_insurance_carriers          pic        ON ( pic.pm_ins_car_id = sii.pm_ins_car_id AND gabi.bill_through_amd_flag = 'N' )
                        WHERE           
                                    NVL(apaqt.pre_auth_followup_date, TRUNC(SYSDATE)) &lt;= TRUNC(SYSDATE)
                                    AND apaqt.ads_pre_auth_id IS NULL
                                    AND apaqt.pre_auth_req_flag = 'Y'
                                   AND (  
                                                     apaqt.curr_res_typ_id IS NULL  
                                                     OR  
                                                     apaqt.curr_res_typ_id IS NOT NULL  AND apaqt.curr_res_typ_id = ( SELECT res_typ_id FROM response_types WHERE res_typ_code = 'FOLLOWUP' )  
                                                  )  
                                    AND NVL(sii.pre_auth_req_flag, 'Y') = 'Y'
                        )
                        SELECT
                        ou.org_usr_id
                                        , ou.username
                                        , ou.first_name
                                        , ou.last_name
                                        , ou.active_flag                
	                                    , (SELECT COUNT(*) FROM amd_claim_hdrs ach WHERE ach.org_usr_id = ou.org_usr_id AND ach.status = 'ERROR' AND NVL(ach.amd_error_type,'~') NOT IN ('EXCLUSION','UNBILLED') )     claims_inbox_cnt
                                        , (SELECT count(*) FROM injury ii WHERE ii.pre_auth_org_usr_id = ou.org_usr_id ) pre_auth_count
                                        , (SELECT COUNT(*) FROM pm_ar_queue_txns pa WHERE pa.org_usr_id = ou.org_usr_id AND pa.ar_resp_id IS NULL AND pa.system_closed_flag = 'N' AND NVL(pa.followup_date, TRUNC(SYSDATE)) &lt;= TRUNC(SYSDATE)) ar_count
                        FROM
                                        organization_users ou
                        WHERE
                                        EXISTS
                                        (
                                                        SELECT
                                                              1
                                                        FROM
                                                              dba_role_privs
                                                        WHERE
                                                              grantee = ou.username
                                                             AND 
                                                            (
                                                                granted_role LIKE 'ECS_PM_%'
                                                            OR
                                                                granted_role LIKE 'ECS_AR_%'
                                                            )
                                        )
                        ORDER BY
                                        ou.termination_date NULLS FIRST
                                        , ou.active_flag    DESC 
                                        , ou.username ASC

"></asp:SqlDataSource>
        <asp:EntityDataSource ID="EDSClaimRoutingRules" runat="server" Include="Groups" DefaultContainerName="PMAdminEntities"
            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
            OrderBy="it.GROUPS.GRP_NUM" EntitySetName="AMD_ROUTING_RULES">
            <InsertParameters>
                <asp:Parameter Name="GRP_ID" DbType="Int32" />
                <asp:Parameter Name="PM_CLAIMS_FLAG" DbType="String" />
                <asp:Parameter Name="EXTERNAL_CLAIMS_FLAG" DbType="String" />
                <asp:Parameter Name="COUNSEL_CLAIMS_FLAG" DbType="String" />
                <asp:Parameter Name="ADS_CLAIMS_FLAG" DbType="String" />
                <asp:Parameter Name="CLAIMS_ENTRY_USER_FLAG" DbType="String" />
                <asp:Parameter Name="AR_USER_FLAG" DbType="String" />
                <asp:Parameter Name="ADS_PRE_AUTH_FLAG" DbType="String" />
                 <asp:Parameter Name="VOI_USER_FLAG" DbType="String" />
                <asp:ControlParameter ControlID="rgOrganizationUsers" Name="ORG_USR_ID" DbType="Int32"
                    PropertyName="SelectedValue" />
            </InsertParameters>
            <UpdateParameters>
                <asp:Parameter Name="PM_CLAIMS_FLAG" DbType="String" />
                <asp:Parameter Name="EXTERNAL_CLAIMS_FLAG" DbType="String" />
                <asp:Parameter Name="COUNSEL_CLAIMS_FLAG" DbType="String" />
                <asp:Parameter Name="ADS_CLAIMS_FLAG" DbType="String" />
                <asp:Parameter Name="CLAIMS_ENTRY_USER_FLAG" DbType="String" />
                <asp:Parameter Name="AR_USER_FLAG" DbType="String" />
                <asp:Parameter Name="ADS_PRE_AUTH_FLAG" DbType="String" />
                 <asp:Parameter Name="VOI_USER_FLAG" DbType="String" />
                <asp:ControlParameter ControlID="rgOrganizationUsers" Name="ORG_USR_ID" DbType="Int32"
                    PropertyName="SelectedValue" />
            </UpdateParameters>
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
