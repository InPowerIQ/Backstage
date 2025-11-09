<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Modifiers.aspx.vb" Inherits="Admin_Modifiers" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmModifiers" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmModifiers" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpModifiers" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampModifiers" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgModifiers">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgModifiers" LoadingPanelID="ralpModifiers" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbModifiers" runat="server">
            <script language="javascript" type="text/javascript">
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

                function pageLoad(sender, args) {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgModifiers_OnGridCreated(sender, args) {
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
                    if ($find("rgModifiers").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgModifiers").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
                window.onresize = function () {
                    rgModifiers_OnGridCreated($find("<%= rgModifiers.ClientID%>"), ' ');
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }
                     
            </script>
        </telerik:RadScriptBlock>
        <table id="tblModifiers" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgModifiers" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="True"
                        CellSpacing="0" DataSourceID="edsModifiers" GridLines="None" Width="90%">
                        <ValidationSettings ValidationGroup="valModifiers" />
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgModifiers_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" CommandItemDisplay="Top"
                            DataKeyNames="MOD_ID" DataSourceID="edsModifiers" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add  Modifiers" RefreshText="" />
                            <CommandItemTemplate>
                                <table width="100%" runat="server" id="tblCmdItemTemplate">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Modifier" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkAddButton" runat="server" Text="Add Modifier" CommandName="InitInsert"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ModifiersEdit"
                                    InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="MOD_CODE" FilterControlAltText="Filter MOD_CODE column"
                                    FilterControlWidth="70%" HeaderText="Code" SortExpression="MOD_CODE" UniqueName="MOD_CODE"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCode" runat="server" MaxLength="10" ValidationGroup="valModifiers"
                                            Width="75%" Style="text-transform: uppercase" Text='<%#Bind("MOD_CODE") %>' TabIndex="1"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblCodeErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode"
                                            ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="valModifiers"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCode" runat="server" Text='<%# Eval("MOD_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20%" />
                                    <ItemStyle Width="20%" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    FilterControlWidth="90%" HeaderText="Description" SortExpression="DESCRIPTION"
                                    UniqueName="DESCRIPTION" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="255" ValidationGroup="valModifiers"
                                            Width="96%" Style="text-transform: uppercase" Text='<%#Bind("DESCRIPTION") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TextMode="MultiLine" TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDescErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valModifiers"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70%" />
                                    <ItemStyle HorizontalAlign="Left" Width="70%" VerticalAlign="Top" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="ModifiersDeletecolumn" ConfirmTextFields="MOD_CODE" ConfirmTextFormatString="Are you sure you want to delete this Modifier - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsModifiers" runat="server" DefaultContainerName="AdmClaimCodeEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="MODIFIERS" OrderBy="it.MOD_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
