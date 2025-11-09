<%@ Page Language="VB" AutoEventWireup="false" CodeFile="NetworkFillingAddress.aspx.vb"
    Inherits="Admin_Network_Filling_Address" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmNetworkFillingAddress" runat="server">
    <div>
        <telerik:RadScriptBlock ID="rbScriptblck" runat="server">
            <script language="javascript" type="text/javascript">
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }
                function rgNetworkFillingAddress_OnGridCreated(sender, args) {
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
                        scrollArea.style.height = dataHeight + 5 + "px";
                    }
                    else {
                        scrollArea.style.height = (browserWinHeight - 130) + "px";
                    }
                    if ($find("rgNetworkFillingAddress").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgNetworkFillingAddress").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
                window.onresize = function () {
                    rgNetworkFillingAddress_OnGridCreated($find("<%= rgNetworkFillingAddress.ClientID %>"), '');
                }

                function rgNetworkFillingAddress_OnCommand(sender, args) {

                    if (args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("vgNetworkFillingAddress")) {
                            return false;
                        }
                    }
                }
                function RestrictEnterKey(Sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 46) || (args.get_keyCode() == 8)) {
                        args.set_cancel(true)
                    }
                }

                function rgNetworkFillingAddress_OnKeyDown(e) {
                    if (e.keyCode == 119) {
                        rbNetworkFillingAddress.click();
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadScriptManager ID="rsmNetworkFillingAddress" runat="server">
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpNetworkFillingAddress" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramNetworkFillingAddress" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblNetworks">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblNetworks" LoadingPanelID="ralpNetworkFillingAddress" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblNetworks" runat="server" width="100%">
            <tr>
                <td>
                    <table width="100%">
                        <telerik:RadButton ID="rbNetworkFillingAddress" runat="server" Text="Network Filling Address(F8)">
                        </telerik:RadButton>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgNetworkFillingAddress" runat="server" AllowSorting="True"
                        DataSourceID="sdsNetworkFilingAddress" Width="100%" GroupPanelPosition="Top"
                        AllowAutomaticUpdates="True" OnKeyDown="rgNetworkFillingAddress_OnKeyDown(event);">
                        <ClientSettings>
                            <Selecting AllowRowSelect="True" />
                            <ClientEvents OnGridCreated="rgNetworkFillingAddress_OnGridCreated" OnCommand="rgNetworkFillingAddress_OnCommand" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <GroupingSettings CaseSensitive="false" />
                        <MasterTableView DataSourceID="sdsNetworkFilingAddress" AutoGenerateColumns="False"
                            DataKeyNames="rej_inel_id" CommandItemDisplay="Top" EditMode="InPlace">
                            <CommandItemSettings />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblNetworkFilingAddress" runat="server" Text="Network Filing Address"></asp:Label>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="5%" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PATIENT_NETWORK" FilterControlAltText="Filter PATIENT_NETWORK column"
                                    HeaderText="Network" ReadOnly="True" SortExpression="PATIENT_NETWORK" UniqueName="PATIENT_NETWORK"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" />
                                    <ItemTemplate>
                                        <asp:Label ID="lblNetwork" runat="server" Text='<%# Eval("PATIENT_NETWORK") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="INE_CODE_GROUP" FilterControlAltText="Filter INE_CODE_GROUP column"
                                    HeaderText="Group" SortExpression="INE_CODE_GROUP" UniqueName="INE_CODE_GROUP"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                    ReadOnly="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" />
                                    <ItemTemplate>
                                        <asp:Label ID="lblGroup" runat="server" Text='<%# Eval("INE_CODE_GROUP") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="FUNDING_TYPE" FilterControlAltText="Filter FUNDING_TYPE column"
                                    HeaderText="Funding Type" SortExpression="FUNDING_TYPE" UniqueName="FUNDING_TYPE"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                    ReadOnly="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" />
                                    <ItemTemplate>
                                        <asp:Label ID="lblFundingType" runat="server" Text='<%# Eval("FUNDING_TYPE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="NETWORK_FILING_ADDRESS" FilterControlAltText="Filter NETWORK_FILING_ADDRESS column"
                                    HeaderText="Filing Address" SortExpression="NETWORK_FILING_ADDRESS" UniqueName="NETWORK_FILING_ADDRESS"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbFillingAddress" runat="server" Text='<%# Bind("NETWORK_FILING_ADDRESS") %>'
                                            Width="97%" MaxLength="1024" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvFillingAddress" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvFillingAddress" runat="server" ControlToValidate="rtbFillingAddress"
                                            ErrorMessage="Please enter the Filing Address" ValidationGroup="vgNetworkFillingAddress"
                                            ForeColor="Red" Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblNetworkFillingAddress" runat="server" Text='<%# Eval("NETWORK_FILING_ADDRESS") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50%" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsNetworkFilingAddress" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand=" SELECT 
                                               rej_inel_id
                                             , patient_network
                                             , ine_code_group
                                             , funding_type
                                             , network_filing_address
                                      FROM
                                               vw_edi_auto_ine_codes                                                                                                                                                                                                                        
                                    ORDER BY                        
                                               patient_network
                    "></asp:SqlDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
