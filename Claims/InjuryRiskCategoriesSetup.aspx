<%@ Page Language="VB" AutoEventWireup="false" CodeFile="InjuryRiskCategoriesSetup.aspx.vb"
    Inherits="Claims_InjuryRiskCategoriesSetup" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmRiskCategories" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpRiskCategories" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampRiskCategories" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgRiskCategories">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgRiskCategories" LoadingPanelID="ralpRiskCategories" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbRiskCategories" runat="server">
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

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }
                function rgRiskCategories_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 200;
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 0.90;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 0 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }


                function rgRiskCategories_OnCommand(sender, args) {
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgRiskCategories")) {
                            args.set_cancel(true);
                        }
                    }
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

            </script>
        </telerik:RadScriptBlock>
        <table width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table id="tblRiskCategories" runat="server" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgRiskCategories" DataSourceID="sdsRiskCategories" runat="server"
                                    CellSpacing="0" Width="70%" AllowAutomaticInserts="false" AllowAutomaticUpdates="false"
                                    AllowFilteringByColumn="false" AllowSorting="True">
                                    <ValidationSettings ValidationGroup="vgRiskCategories" EnableValidation="true" />
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgRiskCategories_OnGridCreated" OnCommand="rgRiskCategories_OnCommand" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="25px" />
                                        <Selecting AllowRowSelect="True" />
                                    </ClientSettings>
                                    <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                        DataKeyNames="inj_ris_cat_id" AllowMultiColumnSorting="true">
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                No records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <CommandItemSettings AddNewRecordText="Add Risk Categories" />
                                        <CommandItemTemplate>
                                            <table id="tblRiskCategorycmd" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="AddNewRecordButton" Text="Add RiskCategories" runat="server"
                                                            ImageUrl="~/Picture/AddRecord.gif" ToolTip="Add RiskCategories" CommandName="InitInsert" />
                                                    </td>
                                                    <td>
                                                        <asp:LinkButton ID="lnkRiskCategories" runat="server" Text="Add Injury Risk Category"
                                                            ToolTip="Add Injury Risk Category" CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkRiskFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkRiskShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                CancelText="Cancel" UniqueName="EditCommandColumn">
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                                <HeaderStyle Width="5%" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="risk_code" HeaderText="Risk Code" UniqueName="RISK_CODE"
                                                SortExpression="RISK_CODE" FilterControlWidth="7%" CurrentFilterFunction="EqualTo"
                                                FilterControlAltText="Filter RISK_CODE column" AutoPostBackOnFilter="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRiskCode" Text='<%# Bind("risk_code") %>' SkinID="NoBold" runat="server"
                                                        Width="30%">
                                                    </asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbRiskCode" Text='<%# Bind("risk_code") %>' runat="server"
                                                        Width="60%" AutoPostBack="false" Style="text-transform: uppercase" MaxLength="20"
                                                        TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblRiskCode" runat="server" Text=" *" ForeColor="Red"></asp:Label>
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvRiskCode" runat="server" ControlToValidate="rtbRiskCode"
                                                        Display="Dynamic" ForeColor="Red" ValidationGroup="vgRiskCategories" ErrorMessage="Please enter Risk Code">
                                                    </asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" Wrap="false" />
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="center" VerticalAlign="Top" Width="20%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="description" HeaderText="Description" UniqueName="DESCRIPTION"
                                                SortExpression="DESCRIPTION" FilterControlWidth="90%" CurrentFilterFunction="EqualTo"
                                                FilterControlAltText="Filter DESCRIPTION column" AutoPostBackOnFilter="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDescription" Text='<%# Bind("description") %>' SkinID="NoBold"
                                                        runat="server" Width="90px">
                                                    </asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbDescription" Text='<%# Bind("description") %>' runat="server"
                                                        Width="90%" AutoPostBack="false" MaxLength="60" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblDescription" runat="server" Text=" *" ForeColor="Red"></asp:Label>
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                        ForeColor="Red" Display="Dynamic" ErrorMessage=" Please enter Description" ValidationGroup="vgRiskCategories"> 
                                                    </asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50%" Wrap="false" />
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="center" VerticalAlign="Top" Width="40%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="display_flag" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                FilterControlWidth="50%" HeaderText="Display?" SortExpression="DISPLAY_FLAG"
                                                CurrentFilterFunction="StartsWith" UniqueName="DISPLAY_FLAG" AutoPostBackOnFilter="true">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbRiskDisplay" Width="100%" MarkFirstMatch="true" runat="server"
                                                        Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("display_flag").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbRiskDisplay_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbRiskDisplayFlag" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbRiskDisplay_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbRiskDispFlag" runat="server" TabIndex="3" Checked='<%# IIF(Eval("display_flag")="Y","True","False") %>' />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbRiskDispFlag" runat="server" TabIndex="3" Checked="true" />
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbRiskDispFlag" runat="server" Enabled="False" Checked='<%# IIF(Eval("display_flag")="Y","True","False") %>' />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Font-Bold="True" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" FilterControlAltText="Filter DISPLAY_SEQ column"
                                                HeaderText="Display Sequence" SortExpression="DISPLAY_SEQ" UniqueName="DISPLAY_SEQ"
                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbdisplayseq" runat="server" Text='<%# Bind("display_seq") %>'
                                                        Style="text-align: right" MaxLength="5" Width="50%" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-DecimalDigits="0"
                                                        NumberFormat-GroupSeparator="">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lbldisplayseq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvdispseq" runat="server" ControlToValidate="rntbdisplayseq"
                                                        Display="Dynamic" ErrorMessage="Please enter DisplaySeq" ForeColor="Red" ValidationGroup="vgRiskCategories"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lbldisplayseq" runat="server" Text='<%# Eval("display_seq") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="30%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                ConfirmTextFormatString="Are you sure you want to delete this Risk_CODE - {0}?">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="5%" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsRiskCategories" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
                                              inj_ris_cat_id
                                              ,risk_code
                                              ,description
                                              ,display_flag
                                              ,display_seq 
                                            FROM
                                              INJURY_RISK_CATEGORIES   
                                            ORDER BY
                                                DESCRIPTION"></asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
