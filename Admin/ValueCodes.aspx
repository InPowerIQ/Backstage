<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ValueCodes.aspx.vb" Inherits="Admin_ValueCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmValueCodes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmValueCodes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpValueCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramValueCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblValueCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblValueCodes" LoadingPanelID="ralpValueCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbValueCodes" runat="server">
            <script language="javascript" type="text/javascript">

                function pageLoad() {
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

                function rgValueCodes_OnGridCreated(sender, args) {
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

                    var otherCtrlHt = 155;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgValueCodes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgValueCodes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblValueCodes" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgValueCodes" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="True"
                        Width="65%" DataSourceID="edsValueCodes" GridLines="None">
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgValueCodes_OnGridCreated" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="vgValueCodes" />
                        <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" CommandItemDisplay="Top"
                            DataKeyNames="VAL_ID" DataSourceID="edsValueCodes" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Value Code" />
                            <CommandItemTemplate>
                                <table id="tblCmdValuCodes" width="100%" runat="server">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Value Code" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Value Code" CommandName="InitInsert"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="ValueEditColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="VAL_CODE" FilterControlAltText="Filter VAL_CODE column"
                                    HeaderText="Code" SortExpression="VAL_CODE" UniqueName="VAL_CODE" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCode" runat="server" Style="text-transform: uppercase"
                                            MaxLength="10" Text='<%# Bind("VAL_CODE") %>' Width="80%" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode"
                                            ErrorMessage="Please enter Code" ForeColor="Red" Display="Dynamic" ValidationGroup="vgValueCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Text='<%# Eval("VAL_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="90%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" Style="text-transform: uppercase" runat="server"
                                            MaxLength="60" Text='<%# Bind("DESCRIPTION") %>' Width="90%" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" Display="Dynamic" ValidationGroup="vgValueCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDecsription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="260px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="260px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Value Code - {0}?"
                                    ConfirmTextFields="VAL_CODE" UniqueName="ValueDeletecolumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <asp:EntityDataSource ID="edsValueCodes" runat="server" DefaultContainerName="AdmClaimCodeEntities"
            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
            EntitySetName="VALUE_CODES" OrderBy="it.VAL_CODE">
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
