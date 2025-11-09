<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BenefitCodes.aspx.vb" Inherits="Admin_BenefitCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmBenefitCodes" runat="server">
    <telerik:RadScriptManager ID="rsmBenefitCodes" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpBenefitCodes" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampBenefitCodes" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblBenefitCodes">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblBenefitCodes" LoadingPanelID="ralpBenefitCodes" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbBenefitCodes" runat="server">
        <script language="javascript" type="text/javascript">
            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            //  Redirect To WelcomeScreen
            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }

            function rgBenefitCodes_OnGridCreated(sender, args) {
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
                var otherCtrlHt = 160;
                var decideHt = browserWinHeight - otherCtrlHt;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = decideHt + "px";
                }
                if ($find("rgBenefitCodes").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("rgBenefitCodes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            window.onresize = function () {
                rgBenefitCodes_OnGridCreated($find("<%= rgBenefitCodes.ClientID%>"), ' ');
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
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

            function rcbIneligibleCode_OnClientSelectedIndexChanged(sender, eventArgs) {
                if (sender.get_selectedItem() != "") {
                    $find(sender.get_id().replace("rcbIneligibleCode", "rtbComments")).set_value($telerik.findElement(eventArgs.get_item().get_element(), "lblItComment").innerHTML);
                }
            }

            function rcbIneligibleCode_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function lnkViewMessage_OnClientClick(sender) {
                var Message = sender.getAttribute('Message');
                $find("<%= rwShowMessage.ClientID %>").show();
                document.getElementById("rwShowMessage_C_lblMessage").innerHTML = sender.getAttribute('Message');
                $find("<%= rwShowMessage.ClientID %>").set_height(document.getElementById("<%= tblDisplayMessage.ClientID %>").clientHeight + 50);
                $find("<%= rwShowMessage.ClientID %>").set_width(document.getElementById("<%= tblDisplayMessage.ClientID %>").clientWidth + 20);
                return false;
            }
        </script>
    </telerik:RadScriptBlock>
    <table id="tblBenefitCodes" runat="server" width="100%" style="table-layout: fixed">
        <tr>
            <td>
                <telerik:RadGrid ID="rgBenefitCodes" runat="server" AllowAutomaticDeletes="True"
                    AllowSorting="true" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                    CellSpacing="0" DataSourceID="edsBenefitCodes" GridLines="None">
                    <ValidationSettings ValidationGroup="valBenCode" />
                    <ClientSettings>
                        <Scrolling AllowScroll="True" FrozenColumnsCount="2" UseStaticHeaders="True" />
                        <ClientEvents OnGridCreated="rgBenefitCodes_OnGridCreated" />
                        <Selecting AllowRowSelect="true" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" DataKeyNames="BEN_ID"
                        DataSourceID="edsBenefitCodes" EditMode="InPlace" AllowMultiColumnSorting="true">
                        <CommandItemSettings AddNewRecordText="Add Benefit Codes" />
                        <CommandItemTemplate>
                            <table id="tblCommandtemplate" runat="server" width="100%">
                                <tr>
                                    <td style="width: 20px;">
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            ToolTip="Add Benefit Code" CommandName="InitInsert" />
                                    </td>
                                    <td style="white-space: nowrap;">
                                        <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Benefit Code" ForeColor="White"
                                            CommandName="InitInsert"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="BenefitCodeEdit"
                                InsertText="Save">
                                <HeaderStyle HorizontalAlign="Center" Width="60px" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="BEN_CODE" FilterControlAltText="Filter BEN_CODE column"
                                HeaderText="Benefit Code" SortExpression="BEN_CODE" UniqueName="BEN_CODE" FilterControlWidth="70%"
                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbBenCode" runat="server" MaxLength="10" TabIndex="1" Width="90%"
                                        ValidationGroup="valBenCode" Style="text-transform: uppercase" Text='<%#Bind("BEN_CODE") %>'>
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblErrCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvBenCode" runat="server" ControlToValidate="rtbBenCode"
                                        Display="Dynamic" ErrorMessage="Please enter Benefit Code" ForeColor="Red" ValidationGroup="valBenCode"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblBenCode" runat="server" Text='<%# Eval("BEN_CODE") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                <ItemStyle VerticalAlign="Top" Width="120px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" ValidationGroup="valBenCode"
                                        Width="90%" TabIndex="2" Style="text-transform: uppercase" Text='<%#Bind("DESCRIPTION") %>'>
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblDescErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                        Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valBenCode"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="450px" />
                                <ItemStyle VerticalAlign="Top" Width="450px" Wrap="true" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="INELIGIBLE_CODES.INE_CODE" FilterControlAltText="Filter INELIGIBLE_CODES.INE_CODE column"
                                HeaderText="Code" SortExpression="INELIGIBLE_CODES.INE_CODE" UniqueName="INELIGIBLE_CODES.INE_CODE"
                                FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadComboBox ID="rcbIneligibleCode" runat="server" HighlightTemplatedItems="true"
                                        TabIndex="3" DataSourceID="edsIneligibleCodes" DataTextField="INE_CODE" DropDownWidth="550px"
                                        Width="90%" MarkFirstMatch="true" DataValueField="INE_ID" SelectedValue='<%#Bind("INE_ID") %>'
                                        EmptyMessage="Select" OnClientSelectedIndexChanged="rcbIneligibleCode_OnClientSelectedIndexChanged"
                                        Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbIneligibleCode_OnClientKeyPressing">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 100px;">
                                                        <asp:Label ID="lblHdCode" runat="server" Text="Code"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 400px;">
                                                        <asp:Label ID="lblHdComment" runat="server" Text="Comment"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table>
                                                <tr>
                                                    <td style="width: 100px;">
                                                        <asp:Label ID="lblItCode" runat="server" SkinID="NoBold" Text='<%#Eval("INE_CODE") %>'></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 400px;">
                                                        <asp:Label ID="lblItComment" runat="server" SkinID="NoBold" Text='<%#Eval("INE_COMMENT") %>'></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblIneCode" runat="server" Text='<%# Eval("INELIGIBLE_CODES.INE_CODE") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                <ItemStyle VerticalAlign="Top" Width="100px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="INELIGIBLE_CODES.INE_COMMENT" FilterControlAltText="Filter INELIGIBLE_CODES.INE_COMMENT column"
                                HeaderText="Comment" SortExpression="INELIGIBLE_CODES.INE_COMMENT" UniqueName="INELIGIBLE_CODES.INE_COMMENT"
                                FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbComments" runat="server" Text='<%# Eval("INELIGIBLE_CODES.INE_COMMENT") %>'
                                        TextMode="MultiLine" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        onkeydown="PreventBackSpaceTemp(this, event);" Width="95%">
                                    </telerik:RadTextBox>
                                </EditItemTemplate>
                                <InsertItemTemplate>
                                    <telerik:RadTextBox ID="rtbComments" runat="server" TextMode="MultiLine" ReadOnly="true"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        Width="95%">
                                    </telerik:RadTextBox>
                                </InsertItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblComments" runat="server" SkinID="NoBold" Text='<%# Eval("INELIGIBLE_CODES.INE_COMMENT") %>'></asp:Label>
                                    <asp:LinkButton ID="lnkViewComments" runat="server" Text="..." ForeColor="Blue" CommandArgument='<%# Eval("INELIGIBLE_CODES.INE_COMMENT") %>'
                                        Visible="false" OnClientClick="return lnkViewMessage_OnClientClick(this);" Font-Bold="true"></asp:LinkButton>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="400px" />
                                <ItemStyle VerticalAlign="Top" Width="400px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                UniqueName="BenefitDeletecolumn" ConfirmTextFields="BEN_CODE" ConfirmTextFormatString="Are you sure you want to delete this Benefit Code - {0}?">
                                <HeaderStyle HorizontalAlign="Center" Width="60px" />
                                <ItemStyle HorizontalAlign="Center" Width="60px" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsIneligibleCodes" runat="server" DefaultContainerName="ClaimCodesEntities"
                    EnableFlattening="False" EntitySetName="INELIGIBLE_CODES" OrderBy="it.INE_CODE">
                </asp:EntityDataSource>
                <asp:EntityDataSource ID="edsBenefitCodes" runat="server" DefaultContainerName="ClaimCodesEntities"
                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                    EntitySetName="BENEFIT_CODES" Include="INELIGIBLE_CODES" OrderBy="it.BEN_CODE">
                </asp:EntityDataSource>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadWindow ID="rwShowMessage" runat="server" VisibleStatusbar="false" Title="Message"
                    KeepInScreenBounds="true" Behaviors="Close, Move" Modal="true">
                    <ContentTemplate>
                        <table id="tblDisplayMessage" runat="server" width="800px">
                            <tr>
                                <td id="Td1" runat="server" style="padding-left: 10px">
                                    <asp:Label ID="lblMessage" runat="server" SkinID="NoBold"></asp:Label>
                                </td>
                            </tr>
                        </table>
                    </ContentTemplate>
                </telerik:RadWindow>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
