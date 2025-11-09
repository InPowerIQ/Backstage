<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PaymentStatusSetup.aspx.vb"
    Inherits="Tools_PaymentStatusSetup" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmPaymentstatus" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPaymentstatus" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramPaymentstatus" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblPaymentstatus">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblPaymentstatus" LoadingPanelID="ralpPaymentstatus" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbPaymentstatus" runat="server">
        <script type="text/javascript">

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

            function rgPaymentstatus_OnGridCreated(sender, args) {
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

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (browserWinHeight > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = (browserWinHeight - 190) + "px";
                }
            }

            // Resize the grid while resizing the window.
            window.onresize = function () {
                rgPaymentstatus_OnGridCreated($find("<%= rgPaymentstatus.ClientID %>"), '');
            }

            function PreventBackSpaceTemp(sender, e) {
                if (sender.readOnly) {
                    var evt = e || window.event;
                    if (evt) {
                        var keyCode = evt.charCode || evt.keyCode;
                        if (keyCode === 8) {
                            if (evt.preventDefault) {
                                evt.preventDefault();
                            } else {
                                evt.returnValue = false;
                            }
                        }
                    }
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <table id="tblPaymentstatus" runat="server" width="100%" style="table-layout: fixed">
        <tr>
            <td colspan="6">
                <telerik:RadGrid ID="rgPaymentstatus" runat="server" DataSourceID="edsPaymentstatus"
                    AllowAutomaticDeletes="True" Width="830px" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                    AllowFilteringByColumn="False" AllowSorting="True" GroupPanelPosition="Top">
                    <ValidationSettings ValidationGroup="vgPaymentstatus" />
                    <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="false">
                        <ClientEvents OnGridCreated="rgPaymentstatus_OnGridCreated" />
                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                    </ClientSettings>
                    <MasterTableView DataSourceID="edsPaymentstatus" AutoGenerateColumns="False" EditMode="InPlace"
                        DataKeyNames="NET_STA_ID" CommandItemDisplay="Top" Width="100%" AllowMultiColumnSorting="True">
                        <CommandItemSettings AddNewRecordText="Add Payment Status Setup" />
                        <CommandItemTemplate>
                            <table id="tblCmItmTmplte" runat="server" width="100%">
                                <tr>
                                    <td style="width: 20px">
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            ToolTip="Add Payment Status Setup" CommandName="InitInsert" />
                                    </td>
                                    <td style="white-space: nowrap;">
                                        <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Payment Status Setup"
                                            SkinID="NoBold"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap;" width="70px">
                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="width: 63px; white-space: nowrap">
                                        <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                UniqueName="EditCommandColumn">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="NET_STA_CODE" FilterControlAltText="Filter NET_STA_CODE column"
                                AutoPostBackOnFilter="true" HeaderText="Code" FilterControlWidth="130px" SortExpression="NET_STA_CODE"
                                UniqueName="NET_STA_CODE">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbNetstaCode" MaxLength="10" runat="server" Width="90%"
                                        TabIndex="1" Style="text-transform: uppercase" Text='<%# Bind("NET_STA_CODE") %>'
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblNetstaCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                    <asp:RequiredFieldValidator ID="rfvNetstaCode" runat="server" ControlToValidate="rtbNetstaCode"
                                        ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="vgPaymentstatus"
                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblNetstaCode" SkinID="NoBold" runat="server" Text='<%# Eval("NET_STA_CODE") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Width="200px" HorizontalAlign="Center" />
                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                AutoPostBackOnFilter="true" HeaderText="Description" FilterControlWidth="450px"
                                SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" Width="90%"
                                        TabIndex="2" Style="text-transform: uppercase" Text='<%# Bind("DESCRIPTION") %>'
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblNetstaDesc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                    <asp:RequiredFieldValidator ID="rfvAccDesc" runat="server" ControlToValidate="rtbDescription"
                                        ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgPaymentstatus"
                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblDescription" SkinID="NoBold" runat="server" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Width="540px" HorizontalAlign="Center" />
                                <ItemStyle Width="540px" HorizontalAlign="Left" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                UniqueName="DeleteCommandColumn" ConfirmTextFields="NET_STA_CODE" ConfirmTextFormatString="Are you sure you want to delete this Code - {0} ?">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="False" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="False" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                    <HeaderStyle Font-Bold="True"></HeaderStyle>
                    <ItemStyle VerticalAlign="Top"></ItemStyle>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsPaymentstatus" runat="server" ConnectionString="name=ClaimNetworkEntities"
                    DefaultContainerName="ClaimNetworkEntities" EnableDelete="True" EnableInsert="True"
                    OrderBy="it.NET_STA_CODE" EnableUpdate="True" EntitySetName="NETWORK_PAYMENT_STATUS"
                    EnableFlattening="False">
                </asp:EntityDataSource>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
