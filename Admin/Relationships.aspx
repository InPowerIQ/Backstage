<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Relationships.aspx.vb" Inherits="Admin_Relationships" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmRelationship" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmRelationships" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbRelationships" runat="server">
            <script language="javascript" type="text/javascript">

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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }


                function rgRelationships_OnGridCreated(sender, args) {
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
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (DecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = DecidedHt + "px";
                    }
                    if ($find("<%= rgRelationships.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgRelationships.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rcbEDI_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function rgRelationships_OnKeyDown(e) {
                    if (e.keyCode == 119) {
                        rbRelationships.click();
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpRelationships" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramRelationships" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblRelationships">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblRelationships" LoadingPanelID="ralpRelationships" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblRelationships" runat="server" width="900px">
            <tr>
                <td>
                    <table width="100%">
                        <telerik:RadButton ID="rbRelationships" runat="server" Text="Relationship(F8)">
                        </telerik:RadButton>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgRelationships" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" CellSpacing="0" DataSourceID="edsRelationships"
                        GridLines="None" AllowSorting="True" AllowFilteringByColumn="false" Width="100%" OnKeyDown="rgRelationships_OnKeyDown(event);">
                        <ValidationSettings ValidationGroup="vgRelationships" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgRelationships_OnGridCreated" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="REL_TYP_ID"
                            DataSourceID="edsRelationships" EditMode="InPlace" AllowMultiColumnSorting="True">
                            <CommandItemSettings AddNewRecordText="Add Relationship" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Relationship"
                                                SkinID="NoBold"></asp:LinkButton>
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
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid"/>
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter RelationshipsEditColumn column"
                                    InsertText="Save" UpdateText="Update" UniqueName="RelationshipsEditColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="REL_CODE" FilterControlAltText="Filter REL_CODE column"
                                    HeaderText="Code" SortExpression="REL_CODE" UniqueName="REL_CODE" FilterControlWidth="80%"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCode" runat="server" Style="text-transform: uppercase"
                                            Text='<%# Bind("REL_CODE") %>' MaxLength="10" Width="80%" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode"
                                            ErrorMessage="Please enter Code" Display="Dynamic" ValidationGroup="vgRelationships"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Text='<%# Eval("REL_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="90%" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Style="text-transform: uppercase"
                                            Text='<%# Bind("DESCRIPTION") %>' MaxLength="60" Width="90%" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" Display="Dynamic" ValidationGroup="vgRelationships"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EDI_RELATIONSHIP_CODE" FilterControlAltText="Filter EDI_RELATIONSHIP_CODE column"
                                    HeaderText="EDI Relationship" SortExpression="EDI_RELATIONSHIP_CODE" UniqueName="EDI_RELATIONSHIP_CODE"
                                    AllowFiltering="true" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith"
                                    FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbEDI" runat="server" DataSourceID="edsRelationships" DataTextField="EDI_RELATIONSHIP_CODE"
                                            DataValueField="REL_TYP_ID" DropDownWidth="400px" Width="80%" HighlightTemplatedItems="true"
                                            EmptyMessage="Select" Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="rcbEDI_OnClientKeyPressing"
                                            ChangeTextOnKeyBoardNavigation="true" Text='<%# Bind("EDI_RELATIONSHIP_CODE") %>'
                                            AllowCustomText="True" TabIndex="3">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" align="left">
                                                            <asp:Label ID="lblHdrValue" runat="server" Text="Value"></asp:Label>
                                                        </td>
                                                        <td style="width: 120px;" align="left">
                                                            <asp:Label ID="lblHdrMeaning" runat="server" Text="Meaning"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;">
                                                            <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Width="100px" Text='<%# Eval("EDI_RELATIONSHIP_CODE") %>'></asp:Label>
                                                        </td>
                                                        <td style="width: 120px;">
                                                            <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Width="260px" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvEDI" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvEDI" runat="server" ControlToValidate="rcbEDI"
                                            ForeColor="Red" ErrorMessage="Please select EDI Relationship" Display="Dynamic"
                                            ValidationGroup="vgRelationships"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEDI" runat="server" SkinID="NoBold" Text='<%# Eval("EDI_RELATIONSHIP_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="23%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="23%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="REL_CODE"
                                    ConfirmTextFormatString="Are you sure you want to delete this Code - {0}?" FilterControlAltText="Filter RelationshipDeletecolumn column"
                                    UniqueName="RelationshipDeletecolumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <asp:EntityDataSource ID="edsRelationships" runat="server" DefaultContainerName="AdmPartiesEntities"
            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
            EntitySetName="RELATIONSHIP_TYPES" OrderBy="it.REL_CODE">
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
