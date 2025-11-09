<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AdminNews.aspx.vb" Inherits="Admin_AdminNews" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmAdminNews" runat="server">
    <telerik:RadScriptManager ID="rsmAdminNews" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpAdminNews" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramAdminNews" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAdminNews">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAdminNews" LoadingPanelID="ralpAdminNews" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbAdminNews" runat="server">
            <script type="text/javascript">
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

                function rcbAdminServiceCode_ClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbAdminServiceCode", "lblEditAdminServiceDesc")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblServDescValue").innerHTML;
                    }
                }

                function rcbAdminServiceCode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "Select") {
                        document.getElementById(sender.get_id().replace("rcbAdminServiceCode", "lblEditAdminServiceDesc")).innerHTML = "";
                    }
                }


                function pageLoad() {
                    ResizeWindow();
                }

                var browserWinHeight, browserWinWidth;
                function ResizeWindow() {
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                        browserWinWidth = window.innerWidth;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                        browserWinWidth = document.documentElement.clientWidth;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                        browserWinWidth = document.body.clientWidth;
                    }
                    GridCreated($find("<%= rgAdminNews.ClientID %>"), '');
                }


                function GridCreated(sender, args) {
                    var otherCtrolHt = 170;
                    var NewsGridHt = (browserWinHeight - otherCtrolHt) * 0.45;
                    var tabGridHt = ((browserWinHeight - otherCtrolHt) * 0.45);

                    if ($find("<%= rgAdminNewsServices.ClientID %>") != null) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (scrollArea != null) {
                            if (NewsGridHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = NewsGridHt + "px";
                            }
                        }

                        //Service Grid
                        var scrollAreaServ = $find("<%= rgAdminNewsServices.ClientID %>").GridDataDiv;
                        var dataHeightServ = $find("<%= rgAdminNewsServices.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (scrollAreaServ != null) {
                            if (tabGridHt > dataHeightServ) {
                                scrollAreaServ.style.height = dataHeightServ + 17 + "px";
                            }
                            else {
                                scrollAreaServ.style.height = tabGridHt + "px";
                            }
                        }
                    }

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

                function rgAdminNews_filterMenuShowing(sender, eventArgs) {
                    column = eventArgs.get_column();
                }

                function rgAdminNews_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (($find("<%= rgAdminNewsServices.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgAdminNewsServices.ClientID %>").get_editItems().length > 0)) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("valAdminNews")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }

                }

                function rgAdminNewsServices_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (($find("<%= rgAdminNews.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgAdminNews.ClientID %>").get_editItems().length > 0)) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("valAdminNewsService")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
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

                function rcbAdminServiceCode_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function imgAddAdminRecord_OnClientClick(sender) {
                    if (($find("<%= rgAdminNewsServices.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgAdminNewsServices.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }

                function imgAddServiceRecord_OnClientClick(sender) {
                    if ($find("<%= rgAdminNews.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please add the AdminServices Role before adding the User Role.");
                        return false;
                    }
                    if (($find("<%= rgAdminNews.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgAdminNews.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }
               
            </script>
        </telerik:RadScriptBlock>
        <table id="tblAdminNews" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgAdminNews" runat="server" AllowSorting="True" DataSourceID="edsAdminNews"
                        AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="valAdminNews" />
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <ClientEvents OnCommand="rgAdminNews_OnCommand" OnFilterMenuShowing="rgAdminNews_filterMenuShowing"/>
                            <Selecting AllowRowSelect="true"/>
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="100px" />
                        </ClientSettings>
                        <FilterMenu OnClientShown="MenuShowing" />
                        <MasterTableView CommandItemDisplay="Top" AllowMultiColumnSorting="True" AutoGenerateColumns="False"
                            DataKeyNames="ADM_NEWS_ID" DataSourceID="edsAdminNews" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Admin News" />
                            <CommandItemTemplate>
                                <table id="tblAdminNewaTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Admin News" OnClientClick="return imgAddAdminRecord_OnClientClick(this);"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" OnClientClick="return imgAddAdminRecord_OnClientClick(this);"
                                                CommandName="InitInsert" Text="Add Admin News"></asp:LinkButton>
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter EditAdminNews column"
                                    InsertText="Save" UpdateText="Update" CancelText="Cancel" UniqueName="EditAdminNews">
                                    <HeaderStyle Width="60px" VerticalAlign="Top" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_TIME_FROM" DataType="System.DateTime"
                                    HeaderText="From (in MM-DD-YYYY HH:MM:SS AM format)" SortExpression="DISPLAY_TIME_FROM"
                                    AutoPostBackOnFilter="false" UniqueName="DISPLAY_TIME_FROM" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpFromTime" runat="server" DateInput-Visible="true" DbSelectedDate='<%# Bind("DISPLAY_TIME_FROM","{0:MM-dd-yyyy hh:mm:ss tt}") %>'
                                            DateInput-DateFormat='MM-dd-yyyy hh:mm:ss tt' Width="90%" MaxDate="01-01-3000"
                                            MinDate="01-01-1800">
                                            <DateInput runat="server" TabIndex="1">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblMandFromTime" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvFromTime" runat="server" ControlToValidate="rdpFromTime"
                                            Display="Dynamic" ValidationGroup="valAdminNews" ErrorMessage="Please select From Date"
                                            ForeColor="Red" Style="text-align: left"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFromTime" runat="server" Text='<%# Bind("DISPLAY_TIME_FROM","{0:MM-dd-yyyy hh:mm:ss tt}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_TIME_UPTO" DataType="System.DateTime"
                                    HeaderText="Upto (in MM-DD-YYYY HH:MM:SS AM format)" SortExpression="DISPLAY_TIME_UPTO"
                                    UniqueName="DISPLAY_TIME_UPTO" FilterControlWidth="80%" AutoPostBackOnFilter="false">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpToTime" runat="server" DateInput-Visible="true" DbSelectedDate='<%# Bind("DISPLAY_TIME_UPTO","{0:MM-dd-yyyy hh:mm:ss tt}") %>'
                                            DateInput-DateFormat='MM-dd-yyyy hh:mm:ss tt' Width="90%" MaxDate="01-01-3000"
                                            MinDate="01-01-1800">
                                            <DateInput runat="server" TabIndex="2">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblMandToTime" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvToTime" runat="server" ControlToValidate="rdpToTime"
                                            Display="Dynamic" ValidationGroup="valAdminNews" ErrorMessage="Please select Upto Date"
                                            ForeColor="Red" Style="text-align: left"></asp:RequiredFieldValidator>
                                        <asp:CompareValidator ID="cvNewsDate" runat="server" ControlToValidate="rdpToTime"
                                            ControlToCompare="rdpFromTime" Operator="GreaterThanEqual" ValidationGroup="valAdminNews"
                                            Type="Date" ForeColor="Red" ErrorMessage="Upto Date should be greater than From Date"
                                            Display="Dynamic"></asp:CompareValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblToTime" runat="server" Text='<%# Bind("DISPLAY_TIME_UPTO","{0:MM-dd-yyyy hh:mm:ss tt}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AndCurrentFilterFunction="StartsWith" CurrentFilterFunction="StartsWith"
                                    DataField="DISPLAY_MESSAGE" FilterControlAltText="Filter DISPLAY_MESSAGE column"
                                    HeaderText="Message" SortExpression="DISPLAY_MESSAGE" UniqueName="DISPLAY_MESSAGE"
                                    AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlWidth="90%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbMessage" runat="server" Text='<%# Bind("DISPLAY_MESSAGE") %>'
                                            TextMode="MultiLine" MaxLength="4000" TabIndex="3" Width="90%">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandMessage" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvMessage" runat="server" ControlToValidate="rtbMessage"
                                            Display="Dynamic" ValidationGroup="valAdminNews" ErrorMessage="Please enter Message"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDisplayMessage" runat="server" SkinID="NoBold" Text='<%# Bind("DISPLAY_MESSAGE") %>'></asp:Label>
                                        <asp:LinkButton ID="lnkViewMessage" runat="server" Text="..." CommandArgument='<%# Bind("DISPLAY_MESSAGE") %>'
                                            Visible="false" ForeColor="Blue" OnClientClick="return lnkViewMessage_OnClientClick(this);"
                                            Font-Bold="true"></asp:LinkButton>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmText="Are you sure you want to delete this Admin News?"
                                    UniqueName="DeleteAdminNews">
                                    <HeaderStyle Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblServiceHdr" runat="server" Text="Service types to show the message to"></asp:Label>
                    <telerik:RadGrid ID="rgAdminNewsServices" runat="server" AllowSorting="True" CellSpacing="0"
                        DataSourceID="edsAdminNewsServices" GridLines="None" Width="720px" AllowAutomaticInserts="true"
                        AllowAutomaticUpdates="true" AllowAutomaticDeletes="true">
                        <ValidationSettings ValidationGroup="valAdminNewsService" />
                        <ClientSettings>
                            <ClientEvents OnCommand="rgAdminNewsServices_OnCommand" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="100px" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="ADM_NEWS_SERV_ID" DataSourceID="edsAdminNewsServices"
                            CommandItemDisplay="Top" EditMode="InPlace" ClientDataKeyNames="ADM_NEWS_SERV_ID,ADMIN_SERVICES.ADM_SERV_CODE"
                            AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Service" />
                            <CommandItemTemplate>
                                <table id="tblService" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Service" OnClientClick=" return imgAddServiceRecord_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Service"
                                                OnClientClick=" return imgAddServiceRecord_OnClientClick(this);" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="70px">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="width: 63px;">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter EditAdminNewsService column"
                                    UniqueName="EditAdminNewsService" CancelText="Cancel">
                                    <HeaderStyle Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="StartsWith" DataField="ADMIN_SERVICES.ADM_SERV_CODE" DataType="System.String"
                                    FilterControlAltText="Filter ADMIN_SERVICES.ADM_SERV_CODE column" HeaderText="Service"
                                    SortExpression="ADMIN_SERVICES.ADM_SERV_CODE" UniqueName="ADMIN_SERVICES.ADM_SERV_CODE"
                                    FilterControlWidth="150px">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbAdminServiceCode" runat="server" MarkFirstMatch="true"
                                            Width="150px" AutoPostBack="false" EmptyMessage="Select" HighlightTemplatedItems="true"
                                            NoWrap="true" EnableLoadOnDemand="true" DropDownWidth="480px" AppendDataBoundItems="true"
                                            OnItemsRequested="rcbAdminServiceCode_ItemsRequested" DataTextField="adm_serv_code"
                                            DataValueField="adm_serv_id" Filter="StartsWith" OnClientKeyPressing="rcbAdminServiceCode_OnClientKeyPressing"
                                            OnClientDropDownClosed="rcbAdminServiceCode_OnClientDropDownClosed" OnItemDataBound="rcbAdminServiceCode_OnItemDataBound"
                                            OnClientSelectedIndexChanged="rcbAdminServiceCode_ClientSelectedIndexChanged"
                                            TabIndex="1">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 120px">
                                                            <asp:Label ID="lblServCodeHdr" runat="server" Text="Service Code"></asp:Label>
                                                        </td>
                                                        <td style="width: 300px">
                                                            <asp:Label ID="lblServDescHdr" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 120px; text-align: left">
                                                            <asp:Label ID="lblServCodeValue" runat="server" Text='<%# Eval("ADM_SERV_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </td>
                                                        <td style="width: 300px; text-align: left">
                                                            <asp:Label ID="lblServDescValue" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandServCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvServCode" runat="server" ControlToValidate="rcbAdminServiceCode"
                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Service" ValidationGroup="valAdminNewsService"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAdminServiceCode" runat="server" Text='<%# Eval("ADMIN_SERVICES.ADM_SERV_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="StartsWith" DataField="ADMIN_SERVICES.DESCRIPTION" DataType="System.String"
                                    FilterControlAltText="Filter ADMIN_SERVICES.DESCRIPTION column" HeaderText="Description"
                                    SortExpression="ADMIN_SERVICES.DESCRIPTION" UniqueName="ADMIN_SERVICES.DESCRIPTION"
                                    FilterControlWidth="300px">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditAdminServiceDesc" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAdminServiceDesc" runat="server" Text='<%# Eval("ADMIN_SERVICES.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="380px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="380px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Service - {0}?"
                                    ConfirmTextFields="ADMIN_SERVICES.ADM_SERV_CODE" UniqueName="DeleteService">
                                    <HeaderStyle Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <asp:EntityDataSource ID="edsAdminNews" runat="server" ConnectionString="name=AdminPortalEntities"
                        DefaultContainerName="AdminPortalEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="ADMIN_NEWS" OrderBy="it.DISPLAY_TIME_FROM DESC, it.DISPLAY_TIME_UPTO DESC">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsAdminNewsServices" runat="server" ConnectionString="name=AdminPortalEntities"
                        DefaultContainerName="AdminPortalEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="ADMIN_NEWS_SERVICES" Include="ADMIN_SERVICES"
                        OrderBy="it.ADMIN_SERVICES.ADM_SERV_CODE">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="rgAdminNews" DbType="Int32" Name="ADM_NEWS_ID" PropertyName="SelectedValue" />
                            <asp:Parameter Name="ADM_SERV_ID" DbType="Int32" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="ADM_SERV_ID" DbType="Int32" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:SqlDataSource ID="sdsAdminServices" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT 
	adm_serv_code 
	, description 
	, adm_serv_id 
FROM 
	admin_services 
ORDER BY 
	adm_serv_code"></asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwShowMessage" runat="server" VisibleStatusbar="false" Title="Message"
                        KeepInScreenBounds="true" Behaviors="Close, Move" Modal="true">
                        <ContentTemplate>
                            <table id="tblDisplayMessage" runat="server" width="800px">
                                <tr>
                                    <td runat="server" style="padding-left: 10px">
                                        <asp:Label ID="lblMessage" runat="server" SkinID="NoBold"></asp:Label>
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
