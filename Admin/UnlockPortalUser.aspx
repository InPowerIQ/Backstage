<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UnlockPortalUser.aspx.vb"
    Inherits="Admin_UnlockPortalUser" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmUnlockPortalUser" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPortalUser" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPortalUser" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPortalUser" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblUnlockPortalUser">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblUnlockPortalUser" LoadingPanelID="ralpPortalUser" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPortalUser" runat="server">
            <script type="text/javascript">

                function pageload() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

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

                function rgUnlockPortalUser_OnGridCreated(sender, args) {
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
                    if ($find("rgUnlockPortalUser").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgUnlockPortalUser").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
                window.onresize = function () {
                    rgUnlockPortalUser_OnGridCreated($find("<%= rgUnlockPortalUser.ClientID%>"), ' ');
                }

                function lnkReset_OnClientClick(sender, Index) {
                    $find("<%= rgUnlockPortalUser.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgUnlockPortalUser.ClientID %>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                }

                function lnkActiv_OnClientClick(sender, Index) {
                    $find("<%= rgUnlockPortalUser.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgUnlockPortalUser.ClientID %>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblUnlockPortalUser" runat="server" width="100%" style="table-layout:fixed">
            <tr>
                <td >
                    <telerik:RadGrid ID="rgUnlockPortalUser" runat="server" AllowFilteringByColumn="True"
                        HeaderStyle-Font-Bold="true" Width="100%" DataSourceID="edsUnLockPortalUser"
                        AllowPaging="True" PageSize="10" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                        AllowSorting="True" PagerStyle-AlwaysVisible="true">
                        <PagerStyle Mode="NextPrevAndNumeric" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgUnlockPortalUser_OnGridCreated" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="VgPortalUser" />
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PORT_USER_ID,PTY_ID" CommandItemDisplay="Top"
                            DataSourceID="edsUnLockPortalUser" NoMasterRecordsText="No records to be displayed"
                            AllowNaturalSort="False" AllowMultiColumnSorting="true">
                            <CommandItemSettings ShowAddNewRecordButton="False" RefreshText="" />
                            <Columns>
                                <telerik:GridBoundColumn UniqueName="USERNAME" runat="server" DataField="USERNAME"
                                    HeaderText="Username" FilterControlWidth="250px" AndCurrentFilterFunction="StartsWith" ItemStyle-Width="250px" 
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn UniqueName="ACTIVE_FLAG" DataField="ACTIVE_FLAG" HeaderText="Active?"
                                    ItemStyle-Width="10px" ItemStyle-HorizontalAlign="Center" AllowSorting="False">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbActive" runat="server" Enabled="false" TabIndex="2" Checked='<%# IF(Eval("ACTIVE_FLAG") Is DBNull.Value,"True",IIF(Eval("ACTIVE_FLAG")="Y","True","False")) %>' />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbActiveFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbActiveFlag_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                            Width="80px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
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
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn UniqueName="NO_OF_ATTEMPTS" runat="server" DataField="NO_OF_ATTEMPTS"
                                    HeaderText="PW Attempts" ItemStyle-Width="110px" ItemStyle-HorizontalAlign="Right"
                                    AllowSorting="False" AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                                  <telerik:GridBoundColumn UniqueName="NO_OF_TFA_ATTEMPTS" runat="server" DataField="TFA_GRID_NO_OF_ATTEMPTS"
                                    HeaderText="TFA Attempts" ItemStyle-Width="110px" ItemStyle-HorizontalAlign="Right"
                                    AllowSorting="False" AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="PARTIES.NAME" runat="server" DataField="PARTIES.NAME"
                                    HeaderText="Last Name" FilterControlWidth="260px" AndCurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="PARTIES.FIRST_NAME" runat="server" DataField="PARTIES.FIRST_NAME"
                                    HeaderText="First Name" FilterControlWidth="260px" AndCurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn UniqueName="BtnActivateUser" HeaderText="User" AllowFiltering="false"
                                    ItemStyle-Width="90px" ItemStyle-HorizontalAlign="Center" AllowSorting="False">
                                    <ItemTemplate>
                                        <asp:LinkButton runat="server" ID="lnkActivate" Text='<%# IF(Eval("ACTIVE_FLAG") Is DBNull.Value,"True",IIF(Eval("ACTIVE_FLAG")="Y","Inactivate","Activate")) %>'
                                            CommandName="ACTIVATE_USER" CommandArgument="ACTIVATE_USER">
                                        </asp:LinkButton>
                                    </ItemTemplate>
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn UniqueName="NoOfAttempts" HeaderText="Login Status" AllowFiltering="false"   
                                    ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Center" AllowSorting="False">
                                    <ItemTemplate>
                                        <asp:LinkButton runat="server" ID="lnkReset" Text="Unlock" CommandName="RESET_USER" Visible='<%# IIF(Eval("no_of_attempts") > 2 , "True" , IIF(Eval("tfa_grid_no_of_attempts") > 2 , "True" , "False" )) %>'
                                            CommandArgument="RESET_USER">
                                        </asp:LinkButton>
                                        <asp:Imagebutton runat="server" ID="imgResetUser" ImageUrl="~/picture/OnboardInfo.png" Visible='<%# IF(Eval("no_of_attempts") > 2 , "True" , IIF(Eval("tfa_grid_no_of_attempts") > 2 , "True" , "False" )) %>' EntitySetName="PORTAL_USERS" Height="14px" Width="14px"
                                        ToolTip='<%# IIF(Eval("tfa_grid_no_of_attempts") > 2 , "Maximum number of attempts exceeded while entering Access Code" , "Maximum number of attempts exceeded while entering incorrect Password") %>' OnClientClick="return false" Style="vertical-align:middle" />
                                    </ItemTemplate>
                                </telerik:GridTemplateColumn>                            
                            </Columns>
                        </MasterTableView>
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center"></HeaderStyle>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsUnLockPortalUser" runat="server" DefaultContainerName="AdminPortalEntities"
                        EnableUpdate="True" EnableFlattening="False" EntitySetName="PORTAL_USERS" Include="PARTIES"
                        OrderBy="it.USERNAME">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
