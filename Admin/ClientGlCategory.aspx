<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClientGlCategory.aspx.vb"
    Inherits="Admin_ClientGlCategory" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmClientGlCategory" runat="server">
    <telerik:RadScriptManager ID="rsmClientGlCategory" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpClientGlCategory" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramClientGlCategory" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgClientGlCategory">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgClientGlCategory" LoadingPanelID="ralpClientGlCategory" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbClientGlCategory" runat="server">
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
            function rgClientGlCategory_OnGridCreated(sender, args) {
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
                if ($find("rgClientGlCategory").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("rgClientGlCategory").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
            window.onresize = function () {
                rgClientGlCategory_OnGridCreated($find("<%= rgClientGlCategory.ClientID%>"), ' ');
            }

        </script>
    </telerik:RadScriptBlock>
    <table id="tblClientGlCategory" runat="server" width="100%">
        <tr>
            <td>
                <telerik:RadGrid ID="rgClientGlCategory" runat="server" DataSourceID="edsClientGlCategory"
                    AllowAutomaticInserts="True" AllowAutomaticUpdates="True" Width="70%" AutoGenerateColumns="False"
                    GroupPanelPosition="Top" AllowAutomaticDeletes="true" AllowFilteringByColumn="False"
                    AllowSorting="true">
                    <ValidationSettings ValidationGroup="ValGLCategory" />
                    <ClientSettings>
                        <ClientEvents OnGridCreated="rgClientGlCategory_OnGridCreated" />
                        <Selecting AllowRowSelect="true" />
                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="GL_CATEGORY_ID" CommandItemDisplay="Top"
                        EditMode="InPlace" AllowMultiColumnSorting="true" DataSourceID="edsClientGlCategory">
                        <CommandItemSettings AddNewRecordText="Add GL Category" />
                        <CommandItemTemplate>
                            <table width="100%">
                                <tr>
                                    <td>
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            ToolTip="Add Category Code" CommandName="InitInsert" />
                                    </td>
                                    <td style="white-space: nowrap">
                                        <asp:LinkButton ID="lnkclientglCategoryCode" runat="server" Text="Add Category Code"
                                            ToolTip="Add Category Code" CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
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
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditClientGlCategory">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="CATEGORY_CODE" FilterControlAltText="Filter CATEGORY_CODE column"
                                AutoPostBackOnFilter="true" HeaderText="Category" SortExpression="CATEGORY_CODE"
                                UniqueName="CATEGORY_CODE" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbCategoryCode" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        Style="text-transform: uppercase" Text='<%# Bind("CATEGORY_CODE") %>' Width="70%"
                                        TabIndex="1" MaxLength="15">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblManCategoryCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvCategoryCode" runat="server" ControlToValidate="rtbCategoryCode"
                                        Display="Dynamic" ErrorMessage="Please enter Category Code" ForeColor="Red" ValidationGroup="ValGLCategory">
                                    </asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblCATEGORY_CODE" runat="server" Text='<%# Eval("CATEGORY_CODE") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="40%" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40%" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Description"
                                SortExpression="DESCRIPTION" UniqueName="DESCRIPTION" FilterControlWidth="90%">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbDescription" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        Text='<%# Bind("DESCRIPTION") %>' MaxLength="60" Width="90%" TabIndex="2" Style="text-transform: uppercase">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblManDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                        Display="Dynamic" ErrorMessage="Please enter Description " ForeColor="Red" ValidationGroup="ValGLCategory">
                                    </asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblDESCRIPTION" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="70%" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70%" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the GL Category - {0}?"
                                ConfirmTextFields="CATEGORY_CODE" FilterControlAltText="Filter delete GL Categorycolumn"
                                UniqueName="DeleteClientGlCategory">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsClientGlCategory" runat="server" EnableInsert="true"
                    OrderBy="it.CATEGORY_CODE" EnableUpdate="true" EnableDelete="true" DefaultContainerName="AdminPayrollCycleEntities"
                    EnableFlattening="False" EntitySetName="CLIENT_GL_CATEGORY">
                </asp:EntityDataSource>
            </td>
        </tr>
    </table>
    <div>
    </div>
    </form>
</body>
</html>
