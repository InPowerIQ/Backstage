<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetUpCarriers.aspx.vb" Inherits="Admin_SetUpCarriers" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmCarriers" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCarriers" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampCarriers" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblCarriers">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblCarriers" LoadingPanelID="ralpCarriers" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbPlanTypes" runat="server">
        <script language="javascript" type="text/javascript">
            function pageLoad(sender, args) {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function rgCarriers_OnGridCreated(sender, args) {
                var broseWinHeight = document.body.clientHeight;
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

                var otherCtrlHt = 50;
                var DecidedHt = browserWinHeight - otherCtrlHt;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (DecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = DecidedHt + "px";
                }
                if ($find("<%= rgCarriers.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgCarriers.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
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
            }

            function rgCarriers_OnKeyDown(e) {
                if (e.keyCode == 119) {
                    rbSetUpCarriers.click();
                }
            }

        </script>
    </telerik:RadScriptBlock>
    <br />
    <table id="tblCarriers" runat="server" width="100%">
        <tr>
            <td>
                <table width="100%">
                    <telerik:RadButton ID="rbSetUpCarriers" runat="server" Text="Setup Carriers(F8)">
                    </telerik:RadButton>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadGrid ID="rgCarriers" runat="server" DataSourceID="edsCarriers" AllowAutomaticDeletes="True"
                    AllowAutomaticInserts="True" AllowAutomaticUpdates="True" CellSpacing="0" AllowFilteringByColumn="false"
                    GridLines="None" AllowSorting="True" Width="100%" AutoGenerateColumns="False"
                    PageSize="15" PagerStyle-AlwaysVisible="true" AllowPaging="true" OnKeyDown="rgCarriers_OnKeyDown(event);">
                    <ValidationSettings ValidationGroup="valCarrier" />
                    <ClientSettings>
                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        <ClientEvents OnGridCreated="rgCarriers_OnGridCreated" />
                        <Selecting AllowRowSelect="true" />
                    </ClientSettings>
                    <MasterTableView DataSourceID="edsCarriers" AutoGenerateColumns="False" DataKeyNames="PTY_ID"
                        CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="True" InsertItemPageIndexAction="ShowItemOnCurrentPage">
                        <CommandItemSettings AddNewRecordText="Add Carrier" RefreshText="" />
                        <CommandItemTemplate>
                            <table width="100%" runat="server" id="tblCmdItemTemplate">
                                <tr>
                                    <td style="width: 20px;">
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            CommandName="InitInsert" />
                                    </td>
                                    <td style="white-space: nowrap">
                                        <asp:LinkButton ID="lnkCarrier" runat="server" Text="Add Carrier" CommandName="InitInsert"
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
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="CarrierEdit"
                                InsertText="Save" UpdateText="Update">
                                <HeaderStyle Width="60px" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="PTY_NUM" FilterControlAltText="Filter PTY_NUM column"
                                AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="60%"
                                HeaderText="Party Num" SortExpression="PTY_NUM" UniqueName="PTY_NUM">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbPtyNum" runat="server" MaxLength="12" ValidationGroup=" valCarrier"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1" Style="text-transform: uppercase"
                                        Text='<%#Bind("PTY_NUM") %>'>
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblErrPtyNum" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvPtyNum" runat="server" ControlToValidate="rtbPtyNum"
                                        Display="Dynamic" ErrorMessage="Please enter Party Num" ForeColor="Red" ValidationGroup="valCarrier"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblPtynum" runat="server" Text='<%# Eval("PTY_NUM") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="true" Width="28%" />
                                <ItemStyle Wrap="true" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="FID_SSN" FilterControlAltText="Filter FID_SSN column"
                                AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="60%"
                                HeaderText="SSN" SortExpression="FID_SSN" UniqueName="FID_SSN">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbSSN" runat="server" MaxLength="12" ValidationGroup="valCarrier"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2" Style="text-transform: uppercase"
                                        Text='<%#Bind("FID_SSN") %>'>
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblErrSSN" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvSSN" runat="server" ControlToValidate="rtbSSN"
                                        Display="Dynamic" ErrorMessage="Please enter SSN" ForeColor="Red" ValidationGroup="valCarrier"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblFidssn" runat="server" Text='<%# Eval("FID_SSN") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="true" Width="28%" />
                                <ItemStyle Wrap="true" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="80%"
                                HeaderText="Name" SortExpression="NAME" UniqueName="NAME">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbName" runat="server" MaxLength="40" ValidationGroup="valCarrier"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3" Style="text-transform: uppercase"
                                        Text='<%#Bind("NAME") %>' Width="243px">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblErrName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="rtbName"
                                        Display="Dynamic" ErrorMessage="Please enter Name" ForeColor="Red" ValidationGroup="valCarrier"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblName" runat="server" Text='<%# Eval("NAME") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="true" Width="40%" />
                                <ItemStyle Wrap="true" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="INTERFACE_PTY_NUM" FilterControlAltText="Filter INTERFACE_PTY_NUM column"
                                HeaderText="Interface Pty Num" SortExpression="INTERFACE_PTY_NUM" UniqueName="INTERFACE_PTY_NUM"
                                AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbInterfacePtyNum" runat="server" MaxLength="40" Style="text-transform: uppercase"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4" Text='<%#Bind("INTERFACE_PTY_NUM") %>'
                                        Width="150px">
                                    </telerik:RadTextBox>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblInterfaceptynum" runat="server" Text='<%# Eval("INTERFACE_PTY_NUM") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" Width="25%" />
                                <ItemStyle Wrap="false" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                UniqueName="CarrierDeletecolumn" ConfirmTextFields="PTY_NUM" ConfirmTextFormatString="Are you sure you want to delete this Party Num - {0}?">
                                <HeaderStyle Width="50px" />
                                <ItemStyle HorizontalAlign="Center" Width="50px" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsCarriers" runat="server" DefaultContainerName="Entities"
                    ConnectionString="name=PtyEntities" EnableDelete="True" EnableFlattening="False"
                    OrderBy="it.PTY_NUM" EnableInsert="True" EnableUpdate="True" EntitySetName="PARTIES"
                    Include="party_usages,party_usages.party_types">
                    <InsertParameters>
                        <asp:Parameter Name="PTY_TYPE" DbType="String" DefaultValue="PTY" />
                    </InsertParameters>
                    <UpdateParameters>
                        <asp:Parameter Name="PTY_TYPE" DbType="String" DefaultValue="PTY" />
                    </UpdateParameters>
                </asp:EntityDataSource>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
