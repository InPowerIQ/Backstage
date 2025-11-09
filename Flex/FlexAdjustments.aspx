<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FlexAdjustments.aspx.vb"
    Inherits="Flex_FlexAdjustment" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmFlexAdjustments" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmFlexAdjustment" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpFlexAdjustment" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramFlexAdjustment" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblFlexAdjustment">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblFlexAdjustment" LoadingPanelID="ralpFlexAdjustment" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbFlexAdjustment" runat="server">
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

                function rgFlexAdjustment_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;
                    if (300 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (300 * 0.67) + "px";
                    }
                    //while scrolling row click
                    if ($find("<%= rgFlexAdjustment.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgFlexAdjustment.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }


                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {

                    if (sender.get_selectedItem() != null) {
                        var grp_id = sender.get_value();
                        if (sender.get_text() != "") {
                            document.getElementById("<%= hfGroupId.ClientID %>").value = grp_id;
                            var grpname = args.get_item().get_attributes().getAttribute("name");
                            document.getElementById(sender.get_id().replace("ucGroupForGrid_rcbGroup", "lblGrpName")).innerHTML = grpname;

                        }
                    }
                }

                function rcbGroup_OnClientTextChange(sender, args) {

                    if (sender.get_text() == "") {
                        document.getElementById(sender.get_id().replace("ucGroupForGrid_rcbGroup", "lblGrpName")).innerHTML = "";
                    }
                }

                function cvGroupForGrid_ClientValidationFunction(sender, args) {
                    var rcbGroups = $find(sender.id.replace("cvGroupForGrid", "ucGroupForGrid_rcbGroup"));
                    if (rcbGroups.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rgFlexAdjustment_OnCommand(sender, args) {

                    if (args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("vgFlexAdjustment")) {
                            args.set_cancel(true);
                        }
                    }

                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }

                    else if (args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("vgFlexAdjustment")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }
                                                           
            </script>
        </telerik:RadScriptBlock>
        <table id="tblFlexAdjustment" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td valign="top">
                    <telerik:RadGrid ID="rgFlexAdjustment" runat="server" AllowSorting="true" AllowAutomaticDeletes="true"
                        AllowAutomaticInserts="true" AllowAutomaticUpdates="true" DataSourceID="edsFlexAdjustment"
                        AllowFilteringByColumn="false" Width="100%">
                        <ValidationSettings ValidationGroup="vgFlexAdjustment" />
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                            <ClientEvents OnGridCreated="rgFlexAdjustment_OnGridCreated" OnCommand="rgFlexAdjustment_OnCommand" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="FLX_REC_ADJ_ID" DataSourceID="edsFlexAdjustment"
                            AllowMultiColumnSorting="true" CommandItemDisplay="Top" EditMode="InPlace">
                            <RowIndicatorColumn FilterControlAltText="Filter RowIndicator coloum" Visible="true">
                            </RowIndicatorColumn>
                            <CommandItemSettings AddNewRecordText="Add Flex Adjustment" ShowAddNewRecordButton="true"
                                RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblFlxAdjustment" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Flex Adjustment" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Flex Adjustment "></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkFlxAdjustmntClrFilter" runat="server" Text="Clear Filter"
                                                CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkFlxAdjustmntShwFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter FlexAdjustment column"
                                    InsertText="Save" UpdateText="Update" CancelText="Cancel" UniqueName="FlexAdjustmentEdit">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="GROUPS.GRP_NUM" FilterControlAltText="Filter GROUPS.GRP_NUM column"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true" DataType="System.String"
                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" HeaderText="Group" SortExpression="GROUPS.GRP_NUM"
                                    UniqueName="GROUPS.GRP_NUM">
                                    <EditItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="border: 0px; padding-top: 0px">
                                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server"></UC:ucGroupForGrid>
                                                </td>
                                                <td style="border: 0px; padding-top: 0px">
                                                    <asp:Label ID="lblcvGroup" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="border: 0px; padding-top: 0px">
                                                    <asp:CustomValidator ID="cvGroupForGrid" runat="server" ErrorMessage="Please select Group"
                                                        type="Decimal" ControlToValidate="" ValidateEmptyText="true" ForeColor="Red"
                                                        ClientValidationFunction="cvGroupForGrid_ClientValidationFunction" Display="Dynamic"
                                                        ValidationGroup="vgFlexAdjustment"></asp:CustomValidator>
                                                </td>
                                            </tr>
                                        </table>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGrpNum" runat="server" Text='<%# Eval("GROUPS.GRP_NUM") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ADJ_PERIOD" DataType="System.DateTime" FilterControlAltText="Filter ADJ_PERIOD column"
                                    HeaderText="Period" SortExpression="ADJ_PERIOD" UniqueName="ADJ_PERIOD" AllowFiltering="true"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpPeriod" runat="server" DbSelectedDate='<%# Bind("ADJ_PERIOD") %>'
                                            AutoPostBack="false" MinDate="01-01-1900" MaxDate="01-01-3000" DateInput-DateFormat="MM-dd-yyyy"
                                            Width="100px">
                                            <DateInput ID="diPeriod" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblrfvPeriod" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvPeriod" runat="server" ControlToValidate="rdpPeriod"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgFlexAdjustment" ErrorMessage="</br>Please enter Period"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPeriod" runat="server" SkinID="NoBold" Text='<%# Eval("ADJ_PERIOD", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BILLED_AMOUNT" FilterControlAltText="Filter BILLED_AMOUNT column"
                                    HeaderText="Billed" SortExpression="BILLED_AMOUNT" UniqueName="BILLED_AMOUNT"
                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="65%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntBilled" TabIndex="3" MaxLength="9" NumberFormat-DecimalDigits="2"
                                            Width="90%" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("BILLED_AMOUNT") %>'>
                                        </telerik:RadNumericTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblBilledAmt" runat="server" SkinID="NoBold" Text='<%# Eval("BILLED_AMOUNT","{0:n2}") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="RECEIVED_AMOUNT" FilterControlAltText="Filter RECEIVED_AMOUNT column"
                                    HeaderText="Received" SortExpression="RECEIVED_AMOUNT" UniqueName="RECEIVED_AMOUNT"
                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    FilterControlWidth="65%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntReceivedAmt" Width="90%" TabIndex="4" MaxLength="9"
                                            NumberFormat-DecimalDigits="2" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Height="70%" Text='<%# Bind("RECEIVED_AMOUNT") %>'>
                                        </telerik:RadNumericTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblReceiveAmt" runat="server" SkinID="NoBold" Text='<%# Eval("RECEIVED_AMOUNT", "{0:n2}") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                    HeaderText="Reason" SortExpression="MEMO" UniqueName="MEMO" AllowFiltering="true"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbReason" MaxLength="4000" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TextMode="MultiLine" TabIndex="5" onkeydown="PreventBackSpaceTemp(this, event);"
                                            runat="server" Width="225px" Text='<%# Bind("MEMO") %>'>
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvReason" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvReason" runat="server" ControlToValidate="rtbReason"
                                            ErrorMessage="Please enter Reason" ForeColor="Red" ValidationGroup="vgFlexAdjustment"
                                            Display="Dynamic"> </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblReason" runat="server" SkinID="NoBold" Text='<%# Eval("MEMO") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="GROUPS.NAME" FilterControlAltText="Filter GROUPS.NAME column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Group Name"
                                    AllowFiltering="true" DataType="System.String" FilterControlWidth="90%" SortExpression="GROUPS.NAME"
                                    UniqueName="NAME">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblGrpName" SkinID="NoBold" Width="90%" runat="server" Text='<%# Eval("GROUPS.NAME") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblGrpName" SkinID="NoBold" runat="server"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGrpName" SkinID="NoBold" runat="server" Text='<%# Eval("GROUPS.NAME") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="220px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                    UniqueName="FlexAdjustmentDelete" ConfirmTextFormatString="Are you sure you want to delete this Flex Adjustment - {0}?"
                                    ConfirmTextFields="GROUPS.GRP_NUM">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsFlexAdjustment" runat="server" ConnectionString="name=FlexCodeEntities"
                        DefaultContainerName="FlexCodeEntities" EnableDelete="True" EnableInsert="True"
                        EnableUpdate="True" EntitySetName="FLEX_RECON_ADJUSTMENTS" Include="GROUPS" OrderBy="it.GROUPS.GRP_NUM">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="hfGroupId" Name="GRP_ID" PropertyName="Value" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:ControlParameter ControlID="hfGroupId" Name="GRP_ID" PropertyName="Value" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfGroupId" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
