<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EeocEthnicities.aspx.vb"
    Inherits="Admin_EeocEthnicities" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmEeocEthnicities" runat="server">
    <telerik:RadScriptManager ID="rsmEeocEthnicities" runat="server">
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
        <telerik:RadAjaxLoadingPanel ID="ralpEeocEthnicities" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramEeocEthnicities" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgEeocEthnicities">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgEeocEthnicities" LoadingPanelID="ralpEeocEthnicities" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbEeocEthnicities" runat="server">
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rgEeocEthnicities_OnGridCreated(sender, args) {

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
                    if ($find("rgEeocEthnicities").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgEeocEthnicities").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgEeocEthnicities_OnGridCreated($find("<%= rgEeocEthnicities.ClientID%>"), ' ');
                }
              
            </script>
        </telerik:RadScriptBlock>
        <table id="tblEeocEthnicities" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgEeocEthnicities" runat="server" DataSourceID="edsEeocEthnicities"
                        AllowFilteringByColumn="False" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowSorting="true" Width="70%" AutoGenerateColumns="False"
                        GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="ValEeocEthnicities" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgEeocEthnicities_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="EEOC_ETH_ID" Width="100%"
                            DataSourceID="edsEeocEthnicities" EditMode="InPlace" AllowMultiColumnSorting="true"
                            CommandItemDisplay="Top">
                            <CommandItemSettings AddNewRecordText="Add EEOC Ethnicities" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Ethnic Code" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkEeocEthid" runat="server" Text="Add Ethnic Code" CommandName="InitInsert"
                                                ToolTip="Add Ethnic Code" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="90%" style="white-space: nowrap">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditEeocEthnicities">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="ETHNIC_CODE" FilterControlAltText="Filter ETHNIC_CODE column"
                                    HeaderText="Ethnic Code" SortExpression="ETHNIC_CODE" UniqueName="ETHNIC_CODE"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEthnicCode" runat="server" Text='<%# Bind("ETHNIC_CODE") %>'
                                            TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" MaxLength="10"
                                            Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandEthnicCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvEthnicCode" runat="server" ControlToValidate="rtbEthnicCode"
                                            Display="Dynamic" ErrorMessage="Please enter Ethnic Code" ForeColor="Red" ValidationGroup="ValEeocEthnicities"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblETHNIC_CODE" runat="server" Text='<%# Eval("ETHNIC_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="40%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    FilterControlWidth="90%" HeaderText="Description" SortExpression="DESCRIPTION"
                                    UniqueName="DESCRIPTION" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDESCRIPTION" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Text='<%# Bind("DESCRIPTION") %>' Width="90%" TabIndex="2" MaxLength="60" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="ValEeocEthnicities"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDESCRIPTION" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="70%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the EEOC Ethnicities - {0}?"
                                    ConfirmTextFields="ETHNIC_CODE" FilterControlAltText="Filter delete Eeoc Ethnicities"
                                    UniqueName="DeleteEeocEthnicities">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsEeocEthnicities" runat="server" EnableInsert="true"
                        OrderBy="it.ETHNIC_CODE" DefaultContainerName="AdminPayrollHREntities" EnableFlattening="False"
                        EnableUpdate="true" EnableDelete="true" EntitySetName="EEOC_ETHNICITIES">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
