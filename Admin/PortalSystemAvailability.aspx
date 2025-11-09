<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PortalSystemAvailability.aspx.vb"
    Inherits="Admin_PortalSystemAvailability" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPortalSystemAvailability" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPortalSystemAvailability" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPortalSystemAvailability" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampPortalSystemAvailability" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPortalSystemAvailability">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPortalSystemAvailability" LoadingPanelID="ralpPortalSystemAvailability" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock runat="server" ID="rsbPortalSystemAvailability">
            <script type="text/javascript" language="javascript">

                var displayfrom = "";
                var displayto = "";

                function pageload() {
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

                function rgPortalSysAvailability_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 200;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgPortalSysAvailability").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgPortalSysAvailability").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgPortalSysAvailability_OnGridCreated($find("<%= rgPortalSysAvailability.ClientID %>"), '');
                }

                function validate(sender, args) {
                    var DisplayTimeFrom = new Date(displayfrom.get_selectedDate());
                    var DisplayTimeTo = new Date(displayto.get_selectedDate());
                    args.IsValid = true;
                    if (DisplayTimeTo < DisplayTimeFrom) {
                        alert("Display Time Upto should be greater than Display Time From");
                        args.IsValid = false;
                    }
                }

                function LoadDateTimePicker1(sender, args) {
                    displayfrom = sender;
                }

                function LoadDateTimePicker2(sender, args) {
                    displayto = sender;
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

                function rgPortalSysAvailability_OnFilterMenuShowing(sender, eventArgs) {
                    column = eventArgs.get_column();
                }

                function MenuShowing(sender, args) {
                    if (column == null) return;
                    var menu = sender;
                    var items = menu.get_items();
                    if (column.get_dataType() == "System.String") {
                        var i = 0;
                        while (i < items.get_count()) {
                            if (!(items.getItem(i).get_value() in { 'Custom': '' })) {
                                var item = items.getItem(i);
                                if (item != null)
                                    item.set_visible(true);
                            }
                            else {
                                var item = items.getItem(i);
                                if (item != null)
                                    item.set_visible(false);
                            }
                            i++;
                        }
                    }
                    if (column.get_dataType() == "System.DateTime") {
                        var j = 0;
                        if (column.get_uniqueName() != "resolved_date") {
                            if (column.get_uniqueName() != "resolved_date") {
                                while (j < items.get_count()) {
                                    if (!(items.getItem(j).get_value() in { 'NoFilter': '', 'GreaterThan': 'GreaterThan', 'LessThan': 'LessThan' })) {
                                        var item = items.getItem(j); if (item != null)
                                            item.set_visible(false);
                                    }
                                    else {
                                        var item = items.getItem(j);
                                        if (item != null)
                                            item.set_visible(true);
                                    }

                                    j++;
                                }
                            }
                        }

                    }

                    column = null;
                    menu.repaint();
                }

                function lnkMessage_OnClientClick(sender) {
                    $find("<%= rwShowDispMessage.ClientID %>").show();
                    document.getElementById("rwShowDispMessage_C_rtbDisplayMessage").innerHTML = sender.getAttribute('Message');
                    $find("<%= rwShowDispMessage.ClientID %>").set_height(document.getElementById("<%= tblDisplayMessage.ClientID %>").clientHeight + 50);
                    $find("<%= rwShowDispMessage.ClientID %>").set_width(document.getElementById("<%= tblDisplayMessage.ClientID %>").clientWidth + 20);
                    return false;
                }
                        
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPortalSystemAvailability" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPortalSysAvailability" runat="server" CellSpacing="0" DataSourceID="edsPortalSystemAvailability"
                        AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                        AllowFilteringByColumn="false" AllowSorting="true" Width="100%" GridLines="None">
                        <ValidationSettings ValidationGroup="ValPortalSys" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgPortalSysAvailability_OnGridCreated" OnFilterMenuShowing="rgPortalSysAvailability_OnFilterMenuShowing" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <FilterMenu OnClientShown="MenuShowing" />
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PORT_SYS_AVL_ID" DataSourceID="edsPortalSystemAvailability"
                            EditMode="InPlace" AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                            <CommandItemSettings AddNewRecordText="Add Portal System Availability" />
                            <CommandItemTemplate>
                                <table id="tblAdminPortSysAvaiTmplte" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Portal System Availability" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Portal System Availability"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkPortSysAvailClrFilter" runat="server" Text="Clear Filter"
                                                CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkPortSysAvailShowFilter" runat="server" Text="Show Filter"
                                                CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="95%">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="PortalSysEdit"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_TIME_FROM" DataType="System.DateTime"
                                    AutoPostBackOnFilter="false" FilterControlAltText="Filter DISPLAY_TIME_FROM column"
                                    HeaderText="Display Time From" FilterControlWidth="80%" SortExpression="DISPLAY_TIME_FROM"
                                    UniqueName="DISPLAY_TIME_FROM">
                                    <EditItemTemplate>
                                        <telerik:RadDateTimePicker ID="rdtpDateFrom" runat="server" Culture="en-US" DbSelectedDate='<%# Bind("DISPLAY_TIME_FROM") %>'
                                            MinDate="01-01-1900" Width="90%" MaxDate="01-01-3000">
                                            <TimeView TimeFormat="HH:mm:ss" runat="server">
                                            </TimeView>
                                            <DateInput ID="diDateFrom" DisplayDateFormat="MM-dd-yyyy HH:mm:ss" DateFormat="MM-dd-yyyy HH:mm:ss"
                                                runat="server" TabIndex="1">
                                                <ClientEvents OnLoad="LoadDateTimePicker1" OnKeyPress="RestrictEnterKey" />
                                            </DateInput>
                                        </telerik:RadDateTimePicker>
                                        <asp:Label ID="lblrfvFrom" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvFrom" runat="server" ControlToValidate="rdtpDateFrom"
                                            ErrorMessage="Please select Display Time From" ForeColor="Red" ValidationGroup="ValPortalSys"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDateFrom" runat="server" Text='<%# Eval("DISPLAY_TIME_FROM","{0:MM-dd-yyyy HH:mm:ss}")%>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="150px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_TIME_UPTO" DataType="System.DateTime"
                                    AutoPostBackOnFilter="false" FilterControlWidth="80%" FilterControlAltText="Filter DISPLAY_TIME_UPTO column"
                                    HeaderText="Display Time Upto" SortExpression="DISPLAY_TIME_UPTO" UniqueName="DISPLAY_TIME_UPTO">
                                    <EditItemTemplate>
                                        <telerik:RadDateTimePicker ID="rdtpDateTo" runat="server" Culture="en-US" DbSelectedDate='<%# Bind("DISPLAY_TIME_UPTO") %>'
                                            Width="90%" MinDate="01-01-1900" MaxDate="01-01-3000">
                                            <TimeView TimeFormat="HH:mm:ss" runat="server">
                                            </TimeView>
                                            <DateInput ID="diDateTo" DisplayDateFormat="MM-dd-yyyy HH:mm:ss" DateFormat="MM-dd-yyyy HH:mm:ss"
                                                runat="server" TabIndex="2">
                                                <ClientEvents OnLoad="LoadDateTimePicker2" OnKeyPress="RestrictEnterKey" />
                                            </DateInput>
                                        </telerik:RadDateTimePicker>
                                        <asp:Label ID="lblrfvTo" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvTo" runat="server" ControlToValidate="rdtpDateTo"
                                            ErrorMessage="Please select Display Time Upto" ForeColor="Red" ValidationGroup="ValPortalSys"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                        <asp:CustomValidator ID="cvDate" EnableClientScript="true" runat="server" Display="Dynamic"
                                            ControlToValidate="rdtpDateTo" ClientValidationFunction="validate" ValidationGroup="ValPortalSys">
                                        </asp:CustomValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDateTo" runat="server" Text='<%# Eval("DISPLAY_TIME_UPTO","{0:MM-dd-yyyy HH:mm:ss}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="150px" />
                                    <ItemStyle HorizontalAlign="Center" Width="150px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_MESSAGE" FilterControlAltText="Filter DISPLAY_MESSAGE column"
                                    HeaderText="Display Message" SortExpression="DISPLAY_MESSAGE" UniqueName="DISPLAY_MESSAGE"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbMessage" runat="server" Text='<%# Bind("DISPLAY_MESSAGE") %>'
                                            Width="90%" MaxLength="4000" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDisplay" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDisplay" runat="server" ErrorMessage="Please enter Display Message"
                                            ControlToValidate="rtbMessage" ValidationGroup="ValPortalSys" Display="Dynamic"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMessage" runat="server" Text='<%# Eval("DISPLAY_MESSAGE") %>' SkinID="NoBold"></asp:Label>
                                        <asp:LinkButton ID="lnkMessage" runat="server" Font-Bold="true" ForeColor="Blue"
                                            Text="..." CommandArgument='<%# Bind("DISPLAY_MESSAGE") %>' Visible="false" OnClientClick="return lnkMessage_OnClientClick(this);"></asp:LinkButton>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="500px" />
                                    <ItemStyle VerticalAlign="Top" Width="500px" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="columnDeleteSys">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPortalSystemAvailability" runat="server" DefaultContainerName="AdminPortalEntities"
                        EnableDelete="True" EnableFlattening="False" OrderBy="it.DISPLAY_TIME_FROM DESC"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="PORTAL_SYSTEM_AVAILABILITY">
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwShowDispMessage" runat="server" VisibleStatusbar="false"
                        Title="Display Message" KeepInScreenBounds="true" Behaviors="Close, Move" AutoSize="true"
                        Modal="true">
                        <ContentTemplate>
                            <table id="tblDisplayMessage" runat="server" width="800px">
                                <tr>
                                    <td>
                                        <telerik:RadTextBox ID="rtbDisplayMessage" runat="server" TextMode="MultiLine" ReadOnly="true"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            Width="800px" Height="100px">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
