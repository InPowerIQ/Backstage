<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupStateAddress.aspx.vb"
    Inherits="PM_SetupStateAddress" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmSetupStateAddress" runat="server" autocomplete="false">
    <telerik:RadScriptManager ID="rsmSetupStateAddress" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpSetupStateAddress" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampSetupStateAddress" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgSetUpStateAddress">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgSetUpStateAddress" LoadingPanelID="ralpSetupStateAddress" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div id="divSetupARStateAddress" runat="server">
        <telerik:RadScriptBlock ID="rsbSetupStateAddress" runat="server">
            <script type="text/javascript" language="javascript">

                function pageLoad() {
                    var totalWidth = 0;
                    var grid = $find("<%= rgSetUpStateAddress.ClientID %>");
                    var columns = grid.get_masterTableView().get_columns();
                    for (var i = 0; i < columns.length; i++) {
                        columns[i].resizeToFit(false, true);
                        totalWidth = totalWidth + columns[i]._element.offsetWidth;
                    }
                    grid._element.style.width = totalWidth + "px";
                    grid.repaint();
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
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

                function rgSetUpStateAddress_OnGridCreated(sender, args) {
                    var browseWinHeight = document.body.clientHeight;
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

                    var otherCtrlHt = 189;
                    var DecidedHt = browserWinHeight - otherCtrlHt;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (DecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = DecidedHt + "px";
                    }
                    if ($find("<%= rgSetUpStateAddress.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgSetUpStateAddress.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rcbStateCode_OnClientKeyPressing(sender, args) {
                    var inputElement = sender.get_inputDomElement();
                    inputElement.style.textTransform = "uppercase";
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }

                    }
                }

                function rcbStateCode_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbStateCode", "hfStateCode")).value = sender.get_value();
                        $find(sender.get_id().replace("rcbStateCode", "rtbState")).set_value(sender.get_text());
                    }
                }

                function rgSetUpStateAddress_OnCommand(sender, args) {

                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {

                        if (!Page_ClientValidate("vgSetUpStateAddress")) {
                            args.set_cancel(true);
                        }
                        else if (args.get_commandName() == "PerformInsert") {
                            var rcbStateCode = $find($find("rgSetUpStateAddress").get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rcbStateCode")).get_text();
                            if (rcbStateCode != "") {
                                PageMethods.GetrcbStateCodeAlert(rcbStateCode, GetrcbStateCodeAlertSuccess, GetrcbStateCodeAlertFailure);
                            }
                        }
                        if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                            Page_BlockSubmit = false;
                        }
                    }

                }

                function rcbStateCode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById(sender.get_id().replace("rcbStateCode", "hfStateCode")).value = sender.get_value();
                        $find(sender.get_id().replace("rcbStateCode", "rtbState")).set_value(sender.get_text());
                    }
                    else {
                        document.getElementById(sender.get_id().replace("rcbStateCode", "hfStateCode")).value = "";
                        $find(sender.get_id().replace("rcbStateCode", "rtbState")).set_value("");
                    }
                }

                function rcbStateCode_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbStateCode_OnClientItemsRequested(sender, args) {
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

                function rcbStateCode_OnClientBlur(sender, args) {
                    if (sender.get_text() != "") {
                        PageMethods.GetrcbStateCodeAlert(sender.get_text(), GetrcbStateCodeAlertSuccess, GetrcbStateCodeAlertFailure);
                    }
                }

                function GetrcbStateCodeAlertSuccess(result) {
                    var combo = $telerik.findControl(document, "rcbStateCode");
                    if (result[0] != "SUCCESS") {
                        if (result[0] == 'NE_PAY_STATES') {
                            alert("Please enter valid State Code");
                            combo.set_text("");
                        }
                        else if (result[0] == 'EXISTS_AR') {
                            alert("State Address for " + result[1] + " already exists");
                            combo.set_text("");
                        }
                        else {
                            alert(result[0]);
                        }
                        setTimeout(function () {
                            combo.get_inputDomElement().focus();
                        }, 50);

                    }
                }

                function GetrcbStateCodeAlertFailure(result) {
                    alert(result.get_message());
                }
               
            </script>
        </telerik:RadScriptBlock>
    </div>
    <table id="tblSetupStateAddress" runat="server" width="100%">
        <tr>
            <td>
                <telerik:RadGrid ID="rgSetUpStateAddress" runat="server" DataSourceID="edsSetupStateAddress"
                    AllowPaging="true" PageSize="15" AllowSorting="true" GridLines="None" GroupPanelPosition="Top"
                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" AllowFilteringByColumn="false"
                    AllowAutomaticDeletes="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true">
                    <ValidationSettings ValidationGroup="vgSetUpStateAddress" />
                    <ClientSettings EnablePostBackOnRowClick="false">
                        <Resizing AllowColumnResize="true" AllowResizeToFit="true" ResizeGridOnColumnResize="true" />
                        <Selecting AllowRowSelect="true" />
                        <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="25px" />
                        <ClientEvents OnGridCreated="rgSetUpStateAddress_OnGridCreated" OnCommand="rgSetUpStateAddress_OnCommand" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" EditMode="InPlace"
                        DataSourceID="edsSetupStateAddress" DataKeyNames="AR_COMP_ADD_ID" ClientDataKeyNames="AR_COMP_ADD_ID"
                        AllowMultiColumnSorting="True">
                        <CommandItemTemplate>
                            <table id="tblSetUpStateAddress" runat="server" width="100%">
                                <tr>
                                    <td style="width: 20px;">
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            CommandName="InitInsert" ToolTip="Add State Address" />
                                    </td>
                                    <td style="white-space: nowrap;">
                                        <asp:LinkButton ID="lnkSetupStateAddress" runat="server" Text="Add State Address"
                                            CommandName="InitInsert" SkinID="NoBold" ToolTip="Add State Address"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 70px">
                                        <asp:LinkButton ID="lnkSetupStateAddressClearFilter" runat="server" Text="Clear Filter"
                                            CommandName="ClearFilter"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 63px">
                                        <asp:LinkButton ID="lnkSetupStateAddressShowFilter" runat="server" Text="Show Filter"
                                            CommandName="ShowFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" width="20px" style="white-space: nowrap;">
                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClick="imgRefresh_OnClick" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" UniqueName="SetupStateAddressEditCmdClmn"
                                InsertText="Save">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn HeaderText="Code" CurrentFilterFunction="StartsWith"
                                AutoPostBackOnFilter="false" FilterControlWidth="60%" DataField="STATE_CODE"
                                FilterControlAltText="Filter STATE_CODE column" SortExpression="STATE_CODE" UniqueName="STATE_CODE">
                                <InsertItemTemplate>
                                    <telerik:RadComboBox ID="rcbStateCode" runat="server" DropDownWidth="300px" EmptyMessage="SELECT"
                                        AppendDataBoundItems="true" EnableLoadOnDemand="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                        DataTextField="state_code" DataValueField="state_code" OnClientKeyPressing="rcbStateCode_OnClientKeyPressing"
                                        OnClientDropDownClosed="rcbStateCode_OnClientDropDownClosed" HighlightTemplatedItems="true"
                                        OnClientItemsRequested="rcbStateCode_OnClientItemsRequested" OnClientItemsRequesting="rcbStateCode_OnClientItemsRequesting"
                                        OnClientSelectedIndexChanged="rcbStateCode_OnClientSelectedIndexChanged" TabIndex="1"
                                        OnClientBlur="rcbStateCode_OnClientBlur" Filter="StartsWith" Height="230px">
                                        <HeaderTemplate>
                                            <table width="250px">
                                                <tr>
                                                    <td align="left" style="width: 100px;">
                                                        <asp:Label ID="lblhrdStateCode" runat="server" Text="Code"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 150px;">
                                                        <asp:Label ID="lblhrdStateName" runat="server" Text="State Name"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                                    <table width="250px">
                                                          <tr>
                                                             <td align="left" style="width: 100px;">
                                                                     #= Text #
                                                             </td>
                                                             <td align="left" style="width: 150px;">
                                                                     #= Attributes.state_name #
                                                             </td>
                                                           </tr>
                                                    </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="SetupStateAddress.aspx" Method="GetrcbStateCode">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblStateCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <asp:RequiredFieldValidator ID="rfvStateCode" runat="server" ControlToValidate="rcbStateCode"
                                        Display="Dynamic" ErrorMessage="<br/> Please enter Code" ForeColor="Red" ValidationGroup="vgSetUpStateAddress">
                                    </asp:RequiredFieldValidator>
                                    <asp:HiddenField ID="hfStateCode" runat="server" Value='<%# Eval("STATE_CODE") %>' />
                                </InsertItemTemplate>
                                <EditItemTemplate>
                                    <asp:Label ID="lblStateCode" runat="server" Text='<%# Eval("STATE_CODE") %>' SkinID="NoBold"></asp:Label>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblStateCode" runat="server" Text='<%# Eval("STATE_CODE") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn HeaderText="Recipient Name" CurrentFilterFunction="StartsWith"
                                AutoPostBackOnFilter="false" FilterControlWidth="62%" DataField="RECIPIENT_NAME"
                                FilterControlAltText="Filter RECIPIENT_NAME column" SortExpression="RECIPIENT_NAME"
                                UniqueName="RECIPIENT_NAME">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbRecipientName" TabIndex="1" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        Style="text-transform: uppercase;" runat="server" Text='<%# Bind("RECIPIENT_NAME") %>'>
                                    </telerik:RadTextBox>
                                    <asp:Label ID="Label1" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <asp:RequiredFieldValidator ID="rfvRecipientName" runat="server" ControlToValidate="rtbRecipientName"
                                        Display="Dynamic" ErrorMessage="<br/> Please enter Recipient Name" ForeColor="Red"
                                        ValidationGroup="vgSetUpStateAddress">
                                    </asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblRecipientName" runat="server" Text='<%# Eval("RECIPIENT_NAME") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn HeaderText="Address1" CurrentFilterFunction="StartsWith"
                                AutoPostBackOnFilter="false" FilterControlWidth="62%" DataField="ADDRESS1" FilterControlAltText="Filter ADDRESS1 column"
                                SortExpression="ADDRESS1" UniqueName="ADDRESS1">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbAddress1" TabIndex="2" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        runat="server" Text='<%# Bind("ADDRESS1") %>' Style="text-transform: uppercase;">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblAddress1" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <asp:RequiredFieldValidator ID="rfvAddress1" runat="server" ControlToValidate="rtbAddress1"
                                        Display="Dynamic" ErrorMessage="<br/>Please enter Address1" ForeColor="Red" ValidationGroup="vgSetUpStateAddress">
                                    </asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAddress1" runat="server" Text='<%# Eval("ADDRESS1") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn HeaderText="Address2" CurrentFilterFunction="StartsWith"
                                AutoPostBackOnFilter="false" FilterControlWidth="62%" DataField="ADDRESS2" FilterControlAltText="Filter ADDRESS2 column"
                                SortExpression="ADDRESS2" UniqueName="ADDRESS2">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbAddress2" TabIndex="3" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        runat="server" Text='<%# Bind("ADDRESS2") %>' Style="text-transform: uppercase;">
                                    </telerik:RadTextBox>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAddress2" runat="server" Text='<%# Eval("ADDRESS2") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn HeaderText="City" CurrentFilterFunction="StartsWith"
                                AutoPostBackOnFilter="false" FilterControlWidth="60%" DataField="CITY" FilterControlAltText="Filter CITY column"
                                SortExpression="CITY" UniqueName="CITY">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbCity" TabIndex="4" MaxLength="30" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        runat="server" Text='<%# Bind("CITY") %>' Style="text-transform: uppercase;">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblCity" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <asp:RequiredFieldValidator ID="rfvCity" runat="server" ControlToValidate="rtbCity"
                                        Display="Dynamic" ErrorMessage="<br/>Please enter City" ForeColor="Red" ValidationGroup="vgSetUpStateAddress">
                                    </asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblCity" runat="server" Text='<%# Eval("CITY") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn HeaderText="State" CurrentFilterFunction="StartsWith"
                                AutoPostBackOnFilter="false" FilterControlWidth="30%" DataField="STATE" FilterControlAltText="Filter STATE column"
                                SortExpression="STATE" UniqueName="STATE">
                                <InsertItemTemplate>
                                    <telerik:RadTextBox ID="rtbState" MaxLength="2" runat="server" Text='<%# Bind("STATE") %>'
                                        Enabled="false" Width="50px" Style="text-transform: uppercase;">
                                    </telerik:RadTextBox>
                                </InsertItemTemplate>
                                <EditItemTemplate>
                                    <asp:Label ID="lblState" runat="server" Text='<%# Bind("STATE") %>' SkinID="NoBold"></asp:Label>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblState" runat="server" Text='<%# Eval("STATE") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn HeaderText="Zip" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false"
                                FilterControlWidth="62%" DataField="ZIP" SortExpression="ZIP" FilterControlAltText="Filter ZIP column"
                                UniqueName="ZIP">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbZip" TabIndex="5" MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        runat="server" Text='<%# Bind("ZIP") %>' Style="text-transform: uppercase;">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblZip" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <asp:RequiredFieldValidator ID="rfvZip" runat="server" ControlToValidate="rtbZip"
                                        Display="Dynamic" ErrorMessage="<br/>Please enter Zip" ForeColor="Red" ValidationGroup="vgSetUpStateAddress">
                                    </asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblZip" runat="server" Text='<%# Eval("ZIP") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column"
                                UniqueName="SetupStateAddressDeletecolumn" ConfirmTextFields="STATE_CODE" ConfirmTextFormatString="Are you sure you want to delete this State Code - {0}?">
                                <HeaderStyle Width="30px" />
                                <ItemStyle HorizontalAlign="Center" Width="30px" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsSetupStateAddress" runat="server" DefaultContainerName="ARQueueEntities"
                    EnableDelete="true" EnableFlattening="false" EnableInsert="true" EnableUpdate="true"
                    OrderBy="it.STATE_CODE" EntitySetName="AR_COMPLAINT_ADDRESSES">
                    <InsertParameters>
                        <asp:Parameter Name="STATE_CODE" Type="String" />
                    </InsertParameters>
                </asp:EntityDataSource>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
