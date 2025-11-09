<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ModalityCodes.aspx.vb" Inherits="PM_ModalityCodes" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmModalityCodes" runat="server">
    <telerik:RadScriptManager ID="rsmModalityCodes" runat="server" EnablePageMethods="true"
        AsyncPostBackTimeout="9000">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpModaliyCodes" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramModalityCodes" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgModalityCode">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgModalityCode" LoadingPanelID="ralpModaliyCodes" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbModaliyCode" runat="server">
        <script type="text/javascript">

            var alertFlag = "YES";
            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

            function rgModalityCode_OnGridCreated(sender, args) {
                var BrowserWinHeight;
                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                  
                    BrowserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    BrowserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    BrowserWinHeight = document.body.clientHeight;
                }

                var provdecidedHt = BrowserWinHeight - 220;
                var scrollArea = $find("<%= rgModalityCode.ClientID %>").GridDataDiv;
                var dataHeight = $find("<%= rgModalityCode.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt < 50)
                    provdecidedHt = 50;

                if (scrollArea != null) {

                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 0 + "px";
                        $find("<%= rgModalityCode.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgModalityCode.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        $find("<%= rgModalityCode.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgModalityCode.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rgModalityCode_OnCommand(sender, args) {
                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("vgModalityCodes")) {
                        args.set_cancel(true);
                    }
                }
            }

            function rcb_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13") || (args.get_domEvent().keyCode == "10")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }


            function rcbModalityCodes_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbModalityCodes_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Session Expired");
                            return false;
                        }
                    }
                    else {
                        if (sender.get_items().getItem(0).get_text() == "Error") {
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }          

            function cvModalityCodes_ClientValidationFunction(sender, args) {
                var rcbModalityCodes = $find(sender.id.replace("cvModalityCodes", "rcbModalityCodes"));
                if (rcbModalityCodes.get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

            function rcbModalityCodes_OnClientSelectedIndexChanged(sender, args) {
                Page_ClientValidate('vgModalityCodes');
            }         

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblModalityCodes" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgModalityCode" runat="server" AllowMultiColumnSorting="True"
                        AutoGenerateColumns="false" GroupPanelPosition="Top" AllowFilteringByColumn="false"
                        PageSize="50" Width="50%" AllowSorting="true" DataSourceID="sdsModalityCodes"
                        AllowPaging="true" PagerStyle-AlwaysVisible="true">
                        <ValidationSettings ValidationGroup="vgModalityCodes" />
                        <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgModalityCode_OnGridCreated" OnCommand="rgModalityCode_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" HierarchyLoadMode="ServerBind"
                            EditMode="InPlace" TableLayout="Fixed" DataKeyNames="edi_mod_code_id" AllowPaging="true">
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="ibModalityCodes" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Modality Codes" OnClientClick="" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lbModalityCodes" runat="server" Text="Add Modality Codes" SkinID="NoBold"
                                                ToolTip="Add Modality Codes" OnClientClick="" CommandName="InitInsert"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkModalityClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkModalityShowHideFilter" runat="server" Text="Show Filter"
                                                CommandName="ShowFilter" Visible="true">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                    Visible="false">
                                    <ItemStyle Width="20px" HorizontalAlign="Center" />
                                    <HeaderStyle Width="20px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="edi_mod_code" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%" HeaderText="Modality Codes" CurrentFilterFunction="StartsWith"
                                    SortExpression="edi_mod_code">
                                    <ItemTemplate>
                                        <asp:Label ID="lblModCodes" SkinID="NoBold" runat="server" Text='<%# Eval("edi_mod_code") %>'
                                            Font-Bold="false"></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbModalityCodes" runat="server" EmptyMessage="Select" ChangeTextOnKeyBoardNavigation="true"
                                            Height="300px" Width="200px" MarkFirstMatch="true" OnClientItemsRequested="rcbModalityCodes_OnClientItemsRequested"
                                            AppendDataBoundItems="true" OnClientItemsRequesting="rcbModalityCodes_OnClientItemsRequesting"
                                            OnClientKeyPressing="rcb_OnClientKeyPressing" EnableLoadOnDemand="true" DropDownWidth="380px"
                                            TabIndex="1" DataValueField="prc_id" DataTextField="prc_code" OnClientSelectedIndexChanged="rcbModalityCodes_OnClientSelectedIndexChanged"
                                            Filter="StartsWith" HighlightTemplatedItems="true" AutoPostBack="false">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 190px">
                                                            <asp:Label ID="lblModDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                                                       <table>
                                                                                           <tr>
                                                                                             <td align="left" style="width: 180px; vertical-align:top">
                                                                                               #= Text #
                                                                                               </td>                                                                                              
                                                                                            </tr>
                                                                                        </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="ModalityCodes.aspx" Method="GetCPT">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfModCode" runat="server" Text="*" ForeColor="Red" />
                                        </br>
                                        <asp:CustomValidator ID="cvModalityCodes" runat="server" ControlToValidate="rcbModalityCodes"
                                            ClientValidationFunction="cvModalityCodes_ClientValidationFunction" ValidateEmptyText="true"
                                            ValidationGroup="vgModalityCodes" Display="Dynamic" ErrorMessage="Please select modality code"
                                            ForeColor="Red" />
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete"
                                    ConfirmTextFormatString="Are you sure you want to delete - {0}?" ConfirmTextFields="edi_mod_code">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Wrap="True" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsModalityCodes"
                        ProviderName="System.Data.OracleClient"  runat="server"
                        SelectCommand=" SELECT
                                                edi_mod_code_id
                                                , edi_mod_code
                                        FROM
                                                edi_modality_codes
                                        ORDER BY
                                                edi_mod_code "></asp:SqlDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
