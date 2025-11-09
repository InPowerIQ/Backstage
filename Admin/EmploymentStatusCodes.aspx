<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EmploymentStatusCodes.aspx.vb"
    Inherits="Admin_EmploymentStatusCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmEmploymentStatusCodes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmEmploymentStatusCodes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpEmploymentStatusCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramEmploymentStatusCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgEmploymentStatusCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgEmploymentStatusCodes" LoadingPanelID="ralpEmploymentStatusCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbEmploymentStatusCodes" runat="server">
            <script type="text/javascript">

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

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }
                function rgEmploymentStatusCodes_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 135;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgEmploymentStatusCodes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgEmploymentStatusCodes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
                window.onresize = function () {
                    rgEmploymentStatusCodes_OnGridCreated($find("<%= rgEmploymentStatusCodes.ClientID%>"), ' ');
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }                            
            </script>
        </telerik:RadScriptBlock>
        <table id="tblEmploymentStatusCodes" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgEmploymentStatusCodes" runat="server" DataSourceID="edsEmploymentStatusCodes"
                        AllowAutomaticDeletes="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                        AllowFilteringByColumn="false" AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                        Width="70%">
                        <ValidationSettings ValidationGroup="ValEmploymentStatusCodes" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgEmploymentStatusCodes_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="EMP_STA_ID" CommandItemDisplay="Top"
                            EditMode="InPlace" Width="100%" DataKeyNames="EMP_STA_ID" NoDetailRecordsText="Add EmploymentStatusCodes"
                            DataSourceID="edsEmploymentStatusCodes" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Employment Status Codes" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Employment Status Codes" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkEmpStatusCodes" runat="server" Text="Add Employment Status Codes"
                                                CommandName="InitInsert" ToolTip="Add Employment Status Codes" SkinID="NoBold"></asp:LinkButton>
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditEmploymentStatusCodes">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="EMP_STATUS_CODE" FilterControlAltText="Filter EMP_STATUS_CODE column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Emp Status Code"
                                    SortExpression="EMP_STATUS_CODE" UniqueName="EMP_STATUS_CODE" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEmploymetStatusCodes" runat="server" MaxLength="10" Style="text-transform: uppercase"
                                            Text='<%# Bind ("EMP_STATUS_CODE") %>' Width="80%" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManEmpStatusCode" runat="server" ForeColor="Red" Text="*">
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvEmploymetStatusCodes" runat="server" ControlToValidate="rtbEmploymetStatusCodes"
                                                Display="Dynamic" ErrorMessage="Please enter Emp Status Code" ForeColor="Red"
                                                ValidationGroup="ValEmploymentStatusCodes"> </asp:RequiredFieldValidator>
                                        </asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEMP_STATUS_CODE" runat="server" Text='<%# Eval("EMP_STATUS_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    AutoPostBackOnFilter="true" FilterControlWidth="90%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Style="text-transform: uppercase"
                                            MaxLength="60" Text='<%# Bind("DESCRIPTION") %>' Width="82%" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManDescription" runat="server" ForeColor="Red" Text="*">
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                Display="Dynamic" ErrorMessage="Please enter Description" ValidationGroup="ValEmploymentStatusCodes"> </asp:RequiredFieldValidator>
                                        </asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDESCRIPTION" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="70%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="INCLUDED_EEOC_FLAG" FilterControlAltText="Filter INCLUDED_EEOC_FLAG column"
                                    HeaderText="Include In EEOC?" SortExpression="INCLUDED_EEOC_FLAG" UniqueName="INCLUDED_EEOC_FLAG"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbWorkedFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("INCLUDED_EEOC_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbEEOCFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbAvg" runat="server">
                                            <script type="text/javascript">

                                                function rcbEEOCFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("INCLUDED_EEOC_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("INCLUDED_EEOC_FLAG", args.get_item().get_value(), "StartsWith");

                                                }
                                                function OnClientKeyPressing(sender, args) {
                                                    if (sender.get_highlightedItem() != null) {
                                                        if (args.get_domEvent().keyCode == "9") {
                                                            sender.set_value(sender.get_highlightedItem().get_value());
                                                        }
                                                    }
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbIncludeInEEOC" runat="server" TabIndex="3" Checked='<%# IF(Eval("INCLUDED_EEOC_FLAG") Is DBNull.Value, "False",IF(Eval("INCLUDED_EEOC_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbIncludeInEEOC" runat="server" Checked='<%# IF(Eval("INCLUDED_EEOC_FLAG") Is DBNull.Value, "False",IF(Eval("INCLUDED_EEOC_FLAG")="Y","True","False")) %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbIncludeInEEOC" runat="server" Checked="true" TabIndex="3" />
                                    </InsertItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Employment Status Code - {0}?"
                                    ConfirmTextFields="EMP_STATUS_CODE" FilterControlAltText="Filter delete EmploymetStatusCodes"
                                    UniqueName="DeleteEmploymetStatusCodes">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsEmploymentStatusCodes" runat="server" EnableInsert="true"
                        EnableUpdate="true" EntityTypeFilter="EMPLOYMENT_STATUS_CODES" EnableDelete="true"
                        OrderBy="it.EMP_STATUS_CODE" DefaultContainerName="AdminPayrollCycleEntities"
                        EnableFlattening="False" EntitySetName="EMPLOYMENT_STATUS_CODES">
                        <InsertParameters>
                            <asp:Parameter Name="INCLUDED_EEOC_FLAG" DbType="String" DefaultValue="Y" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="INCLUDED_EEOC_FLAG" DbType="String" DefaultValue="Y" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
