<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CustomerServiceCallTypes.aspx.vb"
    Inherits="Admin_CustomerServiceCallTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCustServCallType" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCustServCallType" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCustServCallType" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCustServCallTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCustServCalltypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCustServCalltypes" LoadingPanelID="ralpCustServCallType" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbAddressTypes" runat="server">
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

                function rgCustServCallTypes_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 165;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgCustServCallTypes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgCustServCallTypes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
                window.onresize = function () {
                    rgCustServCallTypes_OnGridCreated($find("<%= rgCustServCallTypes.ClientID%>"), ' ');
                }

                function rcbSupervisor_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCustServCalltypes" runat="server">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCustServCallTypes" runat="server" CellSpacing="0" DataSourceID="edsCustServiceCallTypes"
                        GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        Width="950px" AllowSorting="True" AllowFilteringByColumn="false">
                        <ValidationSettings ValidationGroup="vgCallTypes" />
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgCustServCallTypes_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="CST_CALL_TYP_ID" DataSourceID="edsCustServiceCallTypes"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Customer Service Call Type" RefreshText="" />
                            <CommandItemTemplate>
                                <table width="100%" runat="server">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Customer Service Call Type" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkCustomerServiceCall" runat="server" Text="Add Customer Service Call Type"
                                                CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="95%">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60Px" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60Px" Wrap="False" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="CST_CALL_TYP_CODE" FilterControlAltText="Filter CST_CALL_TYP_CODE column"
                                    HeaderText="Type Code" SortExpression="CST_CALL_TYP_CODE" UniqueName="CST_CALL_TYP_CODE"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbTypeCode" runat="server" Text='<%# Bind("CST_CALL_TYP_CODE") %>'
                                            TabIndex="1" Width="90%" MaxLength="10" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblCodeimportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbTypeCode"
                                            ErrorMessage="Please enter Type Code" ForeColor="Red" ValidationGroup="vgCallTypes"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTypeCode" runat="server" Text='<%# Eval("CST_CALL_TYP_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="92%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            TabIndex="2" Width="95%" MaxLength="60" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDescImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgCallTypes"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px"  Wrap="true" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="NEEDS_RESOLUTION_FLAG" FilterControlAltText="Filter NEEDS_RESOLUTION_FLAG column"
                                    HeaderText="Needs Resolution?" SortExpression="NEEDS_RESOLUTION_FLAG" UniqueName="NEEDS_RESOLUTION_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbNeedResFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("NEEDS_RESOLUTION_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbNeedResFlag_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                            Width="80px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbNeedResFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbNeedResFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("NEEDS_RESOLUTION_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("NEEDS_RESOLUTION_FLAG", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbNeedResolution" runat="server" Checked='<%# IIF(Eval("NEEDS_RESOLUTION_FLAG")="Y","True","False") %>'
                                            TabIndex="3" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbNeedResolution" runat="server" TabIndex="3" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbNeedResolution" runat="server" Checked='<%# IIF(Eval("NEEDS_RESOLUTION_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ORGANIZATION_USERS.USERNAME" DataType="System.string"
                                    FilterControlAltText="Filter ORGANIZATION_USERS.USERNAME column" HeaderText="Supervisor"
                                    SortExpression="ORGANIZATION_USERS.USERNAME" UniqueName="ORGANIZATION_USERS.USERNAME"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbSupervisor" runat="server" DataSourceID="sdsSupervisor"
                                            DataTextField="USERNAME" DataValueField="ORG_USR_ID" EmptyMessage="select" SelectedValue='<%# Bind("DEF_SUPR_USR_ID") %>'
                                            Filter="Contains" AppendDataBoundItems="true" Width="95%" DropDownWidth="480px"
                                            Height="350px" TabIndex="4" MarkFirstMatch="true" AllowCustomText="true" HighlightTemplatedItems="true"
                                            OnClientKeyPressing="rcbSupervisor_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true">
                                            <HeaderTemplate>
                                                <table width="450px">
                                                    <tr>
                                                        <td align="left" width="150px">
                                                            <asp:Label ID="lblUserHdr" runat="server" Text="UserName"></asp:Label>
                                                        </td>
                                                        <td align="left" width="150px">
                                                            <asp:Label ID="lblfirstHdr" runat="server" Text="First Name"></asp:Label>
                                                        </td>
                                                        <td align="left" width="150px">
                                                            <asp:Label ID="lblLastHdr" runat="server" Text="Last Name"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table width="450px">
                                                    <tr>
                                                        <td align="left" width="150px">
                                                            <asp:Label ID="lblUserName" runat="server" Text='<%# Eval("username") %>' SkinID="NoBold"></asp:Label>
                                                        </td>
                                                        <td align="left" width="150px">
                                                            <asp:Label ID="lblfirstName" runat="server" Text='<%# Eval("first_name") %>' SkinID="NoBold"></asp:Label>
                                                        </td>
                                                        <td align="left" width="150px">
                                                            <asp:Label ID="lblLastName" runat="server" Text='<%# Eval("last_name") %>' SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSupervisor" runat="server" Text='<%# Eval("ORGANIZATION_USERS.USERNAME") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="130px" />
                                    <ItemStyle Font-Bold="True" HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandcolumn column"
                                    UniqueName="DeleteCommandcolumn" ConfirmTextFields="CST_CALL_TYP_CODE" ConfirmTextFormatString="Are you sure you want do delete the Customer Service Call Type - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsCustServiceCallTypes" runat="server" DefaultContainerName="AdmClaimsEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="CUST_SERVICE_CALL_TYPES" Include="organization_users" OrderBy="it.CST_CALL_TYP_CODE">
                        <InsertParameters>
                            <asp:Parameter DbType="String" Name="NEEDS_RESOLUTION_FLAG" />
                            <asp:Parameter DbType="String" Name="NEEDS_OUT_CORR_FLAG" DefaultValue="N" />
                            <asp:Parameter DbType="String" Name="CS_TYPE" DefaultValue="MEMBER" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter DbType="String" Name="NEEDS_RESOLUTION_FLAG" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
                <td>
                    <asp:SqlDataSource ID="sdsSupervisor" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
                            org_usr_id
                            , username
                            , first_name
                            , last_name
                        FROM 
                            organization_users
                        WHERE 
                            NVL(termination_date, TRUNC(SYSDATE)) &gt;= TRUNC(SYSDATE)
                        ORDER BY
                            username"></asp:SqlDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
