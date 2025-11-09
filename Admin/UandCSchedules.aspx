<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UandCSchedules.aspx.vb"
    Inherits="Admin_UandCSchedules" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmUandCSchedules" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpUandCSchedules" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmPrelogFormType" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="rampUandCSchedules" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblUandCSchedules">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblUandCSchedules" LoadingPanelID="ralpUandCSchedules" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rbScriptblck" runat="server">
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

                function rgUandCSchedules_OnGridCreated(sender, args) {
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
                    if ($find("<%= rgUandCSchedules.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgUandCSchedules.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rcdSCode_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcdSCode", "lblUSDescription")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblItemDescription").innerHTML;
                    }
                }

                function rgUandCSchedules_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("valUandCSchedules")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }

                function rcdSCode_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcdSCode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_selectedItem() == null) {
                        document.getElementById(sender.get_id().replace("rcdSCode", "lblUSDescription")).innerHTML = "";
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                        args.set_cancel(true);
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblUandCSchedules" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgUandCSchedules" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="false"
                        AllowSorting="True" DataSourceID="edsSchdules" GridLines="None" Width="100%">
                        <ValidationSettings ValidationGroup="valUandCSchedules" />
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="3" SaveScrollPosition="true" />
                            <Selecting AllowRowSelect="True" />
                            <ClientEvents OnGridCreated="rgUandCSchedules_OnGridCreated" OnCommand="rgUandCSchedules_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="SCH_ID" DataSourceID="edsSchdules"
                            EditMode="InPlace" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add U and C Schedule" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add U and C Schedule Code" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddSchedules" runat="server" Text="Add U and C Schedule Code"
                                                CommandName="InitInsert" SkinID="NoBold" ToolTip="Add U and C Schedule Code"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                Visible="true">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="UandCSchedulesEdit">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="SCH_CODE" FilterControlAltText="Filter SCH_CODE column"
                                    HeaderText="Code" SortExpression="SCH_CODE" UniqueName="SCH_CODE" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbSCHCode" runat="server" Text='<%# Bind("SCH_CODE") %>'
                                            TabIndex="1" Style="text-transform: uppercase" MaxLength="10" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvSCHCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvSCHCode" runat="server" ControlToValidate="rtbSCHCode"
                                            Display="Dynamic" ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="valUandCSchedules"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSCHCode" runat="server" Text='<%# Eval("SCH_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PERCENTILE" DataType="System.Decimal" FilterControlAltText="Filter PERCENTILE column"
                                    HeaderText="Percentile" SortExpression="PERCENTILE" UniqueName="PERCENTILE" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbPercentile" runat="server" Text='<%# Bind("PERCENTILE") %>'
                                            TabIndex="2" Type="Number" MaxLength="4" NumberFormat-DecimalDigits="0" Width="80%"
                                            NumberFormat-GroupSeparator="" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvPercentile" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvPercentile" runat="server" ControlToValidate="rntbPercentile"
                                            Display="Dynamic" ErrorMessage="Please enter Percentile" ForeColor="Red" ValidationGroup="valUandCSchedules"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPercentile" runat="server" Text='<%# Eval("PERCENTILE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            TabIndex="3" Style="text-transform: uppercase" MaxLengt="60" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valUandCSchedules"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="U_C_SOURCES.UCS_CODE" FilterControlAltText="Filter U_C_SOURCES.UCS_CODE column"
                                    HeaderText="Source" SortExpression="U_C_SOURCES.UCS_CODE" UniqueName="U_C_SOURCES.UCS_CODE"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblSCode" runat="server" Text='<%# Eval("U_C_SOURCES.UCS_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcdSCode" runat="server" OnClientSelectedIndexChanged="rcdSCode_OnClientSelectedIndexChanged"
                                            OnClientDropDownClosed="rcdSCode_OnClientDropDownClosed" DataSourceID="edsUandCSource"
                                            EnableLoadOnDemand="true" DataTextField="UCS_CODE" DataValueField="UCS_ID" TabIndex="4"
                                            Width="90%" SelectedValue='<%# Bind("UCS_ID") %>' DropDownWidth="500px" MarkFirstMatch="true"
                                            Height="300px" HighlightTemplatedItems="true" EmptyMessage="Select" Filter="StartsWith"
                                            ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcdSCode_OnClientKeyPressing">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" align="left" valign="top">
                                                            <asp:Label ID="lblHdrUCSCode" runat="server" Text="UCS Code"></asp:Label>
                                                        </td>
                                                        <td style="width: 300px;" align="left" valign="top">
                                                            <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" valign="top">
                                                            <asp:Label ID="lblItemUCSCode" runat="server" SkinID="NoBold" Text='<%# Eval("UCS_CODE") %>'></asp:Label>
                                                        </td>
                                                        <td style="width: 300px;" valign="top">
                                                            <asp:Label ID="lblItemDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvSCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvSCode" runat="server" ControlToValidate="rcdSCode"
                                            Display="Dynamic" ErrorMessage="Please select Source" ForeColor="Red" ValidationGroup="valUandCSchedules"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSCode" runat="server" Text='<%# Eval("U_C_SOURCES.UCS_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="U_C_SOURCES.DESCRIPTION" FilterControlAltText="Filter U_C_SOURCES.DESCRIPTION column"
                                    HeaderText="Source Description" SortExpression="U_C_SOURCES.DESCRIPTION" UniqueName="SDESCRIPTION"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblUSDescription" runat="server" Text='<%# Eval("U_C_SOURCES.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblUSDescription" runat="server" Text='<%# Eval("U_C_SOURCES.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblUSDescription" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn UniqueName="UandCSchedulesDelete" ButtonType="ImageButton"
                                    CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the U and C Schedule Code - {0}?"
                                    ConfirmTextFields="SCH_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsUandCSource" runat="server" DefaultContainerName="AdmClaimCodeEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="U_C_SOURCES" OrderBy="it.UCS_CODE">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsSchdules" runat="server" DefaultContainerName="AdmClaimCodeEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="SCHEDULES" OrderBy="it.SCH_CODE" Include="U_C_SOURCES">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
