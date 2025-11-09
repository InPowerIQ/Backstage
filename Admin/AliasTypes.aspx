<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AliasTypes.aspx.vb" Inherits="Admin_AliasTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmAliasTypes" runat="server">
    <telerik:RadScriptManager ID="rsmAliasTypes" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpAliasTypes" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampAliasTypes" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAliasTypes">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAliasTypes" LoadingPanelID="ralpAliasTypes" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbAliasTypes" runat="server">
        <script language="javascript" type="text/javascript">
            function pageLoad(sender, args) {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function rgAliasTypes_OnGridCreated(sender, args) {
                var browserWinHeight = document.body.clientHeight;
                if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }

                var otherCtrlHt = 155;
                var DecidedHt = browserWinHeight - otherCtrlHt;
                var ScrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (DecidedHt > dataHeight) {
                    ScrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    ScrollArea.style.height = DecidedHt + "px";
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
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

            function rgAliasTypes_OnKeyDown(e) {
                if (e.keyCode == 119) {
                    rbAliasTypes.click();
                }
            }

        </script>
    </telerik:RadScriptBlock>
    <table id="tblAliasTypes" runat="server" width="850px">
        <tr>
            <td>
                <table width="100%">
                    <telerik:RadButton ID="rbAliasTypes" runat="server" Text="Alias Types(F8)">
                    </telerik:RadButton>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadGrid ID="rgAliasTypes" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                    AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="True"
                    CellSpacing="0" DataSourceID="edsAliasTypes" GridLines="None" Width="100%" OnKeyDown="rgAliasTypes_OnKeyDown(event);">
                    <ValidationSettings ValidationGroup="valAliasType" />
                    <ClientSettings>
                        <Selecting AllowRowSelect="true" />
                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        <ClientEvents OnGridCreated="rgAliasTypes_OnGridCreated" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="PTY_ALS_TYP_ID"
                        DataSourceID="edsAliasTypes" EditMode="InPlace" AllowMultiColumnSorting="True">
                        <CommandItemSettings AddNewRecordText="Add Alias Type" />
                        <CommandItemSettings RefreshText="" />
                        <CommandItemTemplate>
                            <table width="100%" runat="server" id="tblCmdItemTemplate">
                                <tr>
                                    <td style="width: 20px;">
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            CommandName="InitInsert" />
                                    </td>
                                    <td style="white-space: nowrap">
                                        <asp:LinkButton ID="lnkAliasType" runat="server" Text="Add Alias Type" CommandName="InitInsert"
                                            SkinID="NoBold"></asp:LinkButton>
                                    </td>
                                    <td align="right" width="70px" style="white-space: nowrap">
                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" width="63px" style="white-space: nowrap">
                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap;" width="20px">
                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="AliasTypeEdit"
                                InsertText="Save" UpdateText="Update">
                                <HeaderStyle Width="50px" />
                                <ItemStyle HorizontalAlign="Center" Width="50px" VerticalAlign="Top" Wrap="false" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="PTY_ALS_TYP_CODE" FilterControlAltText="Filter PTY_ALS_TYP_CODE column"
                                FilterControlWidth="70%" HeaderText="Code" SortExpression="PTY_ALS_TYP_CODE"
                                UniqueName="PTY_ALS_TYP_CODE" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbCode" runat="server" Width="75%" MaxLength="10" TabIndex="1"
                                        Style="text-transform: uppercase" Text='<%#Bind("PTY_ALS_TYP_CODE") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode"
                                        Display="Dynamic" ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="valAliasType"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblCode" runat="server" Text='<%# Eval("PTY_ALS_TYP_CODE") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20%" />
                                <ItemStyle VerticalAlign="Top" Width="20%" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                FilterControlWidth="90%" HeaderText="Description" SortExpression="DESCRIPTION"
                                UniqueName="DESCRIPTION" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" TabIndex="2"
                                        Width="90%" Style="text-transform: uppercase" Text='<%#Bind("DESCRIPTION") %>'
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblErrDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                        Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valAliasType"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                <ItemStyle VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                UniqueName="AliasDeletecolumn" ConfirmTextFields="PTY_ALS_TYP_CODE" ConfirmTextFormatString="Are you sure you want to delete this Code -{0}?">
                                <HeaderStyle Width="40px" />
                                <ItemStyle HorizontalAlign="Center" Width="40px" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsAliasTypes" runat="server" DefaultContainerName="AdmPartiesEntities"
                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                    EntitySetName="PARTY_ALIAS_TYPES" OrderBy="it.PTY_ALS_TYP_CODE">
                </asp:EntityDataSource>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
