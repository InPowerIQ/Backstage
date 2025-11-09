<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ICD10EnocunterStatus.aspx.vb"
    Inherits="ADS_ICD10EnocunterStatus" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="FmEncounterStatus" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmEncounterStatus" runat="server" EnablePageMethods="true"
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
        <telerik:RadAjaxLoadingPanel ID="ralpEncounterStatus" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbEncounterStatus" runat="server">
            <script type="text/javascript" language="javascript">
                var mode = "";

                function pageLoad() {
                    var rgEncounterStatus = $find("<%= rgEncounterStatus.ClientID %>");
                    BindrgEncounterStatus();
                    rgEncounterStatus.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgEncounterStatus.get_element(), "lnkClearFilter").style.display = "none";
                }

                // Redirect to WelcomeScreen.aspx //
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                // Grid Creation //
                function rgEncounterStatus_OnGridCreated(sender, args) {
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
                    browserWinHeight = (browserWinHeight - 50);

                    var scrollArea = sender.GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.75;

                    if (provdecidedHt < 50)
                        provdecidedHt = 50;

                    if (scrollArea != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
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

                //To Assign Empty Grid //
                function BindrgEncounterStatusEmptyGrid() {
                    var rgEncounterStatus = $find("<%= rgEncounterStatus.ClientID%>").get_masterTableView();
                    rgEncounterStatus.set_virtualItemCount(0);
                    rgEncounterStatus.set_dataSource(new Array());
                    rgEncounterStatus.dataBind();
                    rgEncounterStatus_OnGridCreated($find("<%= rgEncounterStatus.ClientID %>"), "");
                }

                //   To Filter and Sort //
                function rgEncounterStatus_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindrgEncounterStatus();
                    }

                    if (args.get_commandName() == "Delete") {
                        mode = "DELETE";
                        var StatusCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("StatusCode");
                        var AddEncStaId = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("AddEncStaId");
                        if (confirm("Are you sure you want to delete the Encounter Status Code - " + StatusCode + "?")) {
                            PageMethods.GetEncounterInsStatus(mode, AddEncStaId, "", "", "", GetEncounterInsStatusSuccess, GetEncounterInsStatusFailure);
                        }
                    }
                }

                function rbSave_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgEncounterStatus")) {
                        args.set_cancel(true);
                        return false;
                    }
                    $find("<%= ralpEncounterStatus.ClientID %>").show("<%= rwEditEncounterStatus.ClientID %>");
                    if (mode == "INSERT") {
                        document.getElementById("<%= hfAddEncStaId.ClientID %>").value = "";
                    }
                    var StatusCode = $find("<%= rtbStatusCode.ClientID %>").get_value();
                    var StatusDescription = $find("<%= rtbStatusDescription.ClientID %>").get_value();
                    var StatusType = $find("<%= rcbStatusType.ClientID %>").get_value("");
                    PageMethods.GetEncounterInsStatus(mode, document.getElementById("<%= hfAddEncStaId.ClientID %>").value, StatusCode, StatusDescription, StatusType, GetEncounterInsStatusSuccess, GetEncounterInsStatusFailure);
                    args.set_cancel(true);
                }

                function GetEncounterInsStatusSuccess(retval) {
                    $find("<%= ralpEncounterStatus.ClientID %>").hide("<%= rwEditEncounterStatus.ClientID %>");
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfAddEncStaId.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rwEditEncounterStatus.ClientID %>").close();
                        BindrgEncounterStatus();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    return false;
                }

                function GetEncounterInsStatusFailure(result) {
                    $find("<%= ralpEncounterStatus.ClientID %>").hide("<%= rwEditEncounterStatus.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                // Grid Binding //
                function BindrgEncounterStatus() {
                    var masterTableView = $find("<%= rgEncounterStatus.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        $find("<%= ralpEncounterStatus.ClientID%>").show("<%=tblEncounterStatus.ClientID %>");
                        PageMethods.GetEncounterStatus(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(),
                                                  masterTableView.get_sortExpressions().toString(),
                                                  masterTableView.get_filterExpressions().toList(),
                                                 GetEncounterStatusSuccess, GetEncounterStatusFailure);
                        return false;
                    }
                }

                // Success Event
                function GetEncounterStatusSuccess(GetEncounterStatus) {
                    var rgEncounterStatus = $find("<%= rgEncounterStatus.ClientID%>").get_masterTableView();
                    if (GetEncounterStatus.length > 0) {
                        if (GetEncounterStatus[0].ErrMsg == "SUCCESS") {
                            rgEncounterStatus.set_virtualItemCount(GetEncounterStatus[0].EncounterStatusRowCount);
                            rgEncounterStatus.set_dataSource(GetEncounterStatus);
                            rgEncounterStatus.clearSelectedItems();
                            rgEncounterStatus.dataBind();

                            if (document.getElementById("<%= hfAddEncStaId.ClientID %>").value != "")
                                document.getElementById("<%= hfAddEncStaId.ClientID %>").value = ""

                            rgEncounterStatus_OnGridCreated($find("<%= rgEncounterStatus.ClientID%>"), '');
                            if (rgEncounterStatus.get_selectedItems().length == 0)
                                rgEncounterStatus.selectItem(rgEncounterStatus.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(GetEncounterStatus[0].ErrMsg);
                        }
                    }
                    else {
                        BindrgEncounterStatusEmptyGrid();
                    }
                    $find("<%= ralpEncounterStatus.ClientID%>").hide("<%= tblEncounterStatus.ClientID%>");
                }

                // Failure Event
                function GetEncounterStatusFailure(result) {
                    $find("<%= ralpEncounterStatus.ClientID%>").hide("<%= tblEncounterStatus.ClientID%>");
                    alert(result.get_message());
                }

                // OnClientClick - Clear Filter
                function clearFilter() {
                    var rgEncounterStatus = $find("<%= rgEncounterStatus.ClientID%>");
                    var filterRow = $telerik.$(rgEncounterStatus.get_element()).find(".rgFilterRow");
                    rgEncounterStatus.get_masterTableView().get_filterExpressions().clear();

                    $telerik.findElement(filterRow[0], "StatusCode").value = "";
                    $telerik.findElement(filterRow[0], "StatusDescription").value = "";
                    $telerik.findElement(filterRow[0], "StatusType").value = "";
                    BindrgEncounterStatus();
                    return false;
                }

                // OnClientClick - Show Filter
                function lnkShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgEncounterStatus.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgEncounterStatus.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                        rgEncounterStatus_OnGridCreated($find("<%= rgEncounterStatus.ClientID%>"), '');
                    }
                    else {
                        $find("<%= rgEncounterStatus.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgEncounterStatus.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                        clearFilter();
                    }
                    return false;
                }

                function lnkClearFilter_OnClientClick(Sender) {
                    clearFilter();
                    return false;
                }

                // OnclientClick - Refresh
                function imgRefresh_OnClientClick(sender, args) {
                    BindrgEncounterStatus();
                    return false;
                }

                function AddNewRecordButton_OnClientClick(sender) {
                    mode = "INSERT";
                    $find("<%= rwEditEncounterStatus.ClientID %>").set_title("Add ICD10 - Encounter Status");
                    $find("<%= rwEditEncounterStatus.ClientID %>").show();
                    return false;
                }

                // RadWindow Events
                function rwEditEncounterStatus_OnClientClose(sender, args) {
                    mode = "";
                    $find("<%= rtbStatusCode.ClientID %>").set_value("");
                    $find("<%= rtbStatusDescription.ClientID %>").set_value("");
                    $find("<%= rcbStatusType.ClientID %>").set_value("");
                    $find("<%= rcbStatusType.ClientID %>").set_text("");
                    $find("<%= rwEditEncounterStatus.ClientID %>").close();
                }

                function rcbStatusType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbStatusType_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rcbStatusType.ClientID %>").set_value("");
                        $find("<%= rcbStatusType.ClientID %>").set_text("");
                    }
                }
                                  
            </script>
        </telerik:RadScriptBlock>
        <table id="tblEncounterStatus" runat="server" cellpadding="0" cellspacing="0" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgEncounterStatus" runat="server" AutoGenerateColumns="false"
                        AllowSorting="true" Width="100%" GridLines="None" AllowFilteringByColumn="true"
                        PagerStyle-AlwaysVisible="true" AllowPaging="true" PageSize="50">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgEncounterStatus_OnGridCreated" OnCommand="rgEncounterStatus_OnCommand" />
                            <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="StatusCode,StatusDescription,StatusType,AddEncStaId"
                            AllowMultiColumnSorting="true" EditMode="InPlace" CommandItemDisplay="Top">
                            <CommandItemSettings AddNewRecordText="Add ICD10 - Encounter Status" />
                            <NoRecordsTemplate>
                                <center style="text-align: center">
                                    No Records to Display
                                </center>
                            </NoRecordsTemplate>
                            <CommandItemTemplate>
                                <table id="tblEncounterStatus" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="ibAddNewRecordButton" runat="server" ToolTip="Add ICD10 - Encounter Status"
                                                ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddNewRecordButton_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkAddEncounterStatus" runat="server" Text="Add ICD10 - Encounter Status"
                                                CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddNewRecordButton_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lnkClearFilter_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="Show Filter"
                                                OnClientClick="return lnkShowHideFilter_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="StatusCode" DataType="System.String" FilterControlAltText="Filter StatusCode column"
                                    HeaderText="Status Code" SortExpression="StatusCode" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" UniqueName="StatusCode" CurrentFilterFunction="StartsWith">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="10px"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="10px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="StatusDescription" DataType="System.String" FilterControlAltText="Filter StatusDescription column"
                                    HeaderText="Status Description" SortExpression="StatusDescription" FilterControlWidth="70%"
                                    UniqueName="StatusDescription" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Font-Bold="true"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50px" Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="StatusType" DataType="System.String" FilterControlAltText="Filter StatusType column"
                                    HeaderText="Status Type" AutoPostBackOnFilter="true" SortExpression="StatusType"
                                    FilterControlWidth="70%" UniqueName="StatusType" CurrentFilterFunction="StartsWith">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Font-Bold="true"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="10px" Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                    UniqueName="EncounterStatusDeleteColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5px" Wrap="false" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfAddEncStaId" runat="server" />
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwEditEncounterStatus" runat="server" Modal="true" VisibleStatusbar="false"
                        Behaviors="Move, Close" Width="730px" Height="210px" OnClientClose="rwEditEncounterStatus_OnClientClose">
                        <ContentTemplate>
                            <validationsummary id="vgEncounterStatus" showsummary="true" runat="server" />
                            <table>
                                <tr>
                                    <td align="left" valign="top" style="width: 80px">
                                        <asp:Label ID="lblStatusCode" runat="server" Text="Status Code: "> </asp:Label>
                                    </td>
                                    <td align="left" valign="top" id="tdStatusCodeTextBox" style="width: 160px">
                                        <telerik:RadTextBox ID="rtbStatusCode" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this,event);" Width="150px" MaxLength="2" />
                                        <asp:Label ID="lblErrStatusCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvStatusCode" runat="server" ControlToValidate="rtbStatusCode"
                                            ValidationGroup="vgEncounterStatus" Display="Dynamic" ErrorMessage="Please enter Status Code"
                                            ForeColor="Red" />
                                    </td>
                                    <td align="right" valign="top" style="width: 160px">
                                        <asp:Label ID="lblStatusDescription" runat="server" Text="Status Description: "> </asp:Label>
                                    </td>
                                    <td align="left" valign="top" id="tdStatusDescriptionTextBox">
                                        <telerik:RadTextBox ID="rtbStatusDescription" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this,event);" Width="240px" Height="70px" MaxLength="120"
                                            TextMode="MultiLine" />
                                        <asp:Label ID="lblErrStatusDescription" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvStatusDescription" runat="server" ControlToValidate="rtbStatusDescription"
                                            ValidationGroup="vgEncounterStatus" Display="Dynamic" ErrorMessage="</br>Please enter Status Description"
                                            ForeColor="Red" />
                                    </td>
                                    <tr>
                                        <td align="left" valign="top" style="width: 80px;">
                                            <asp:Label ID="lblStatusType" runat="server" Text="Status Type: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top" id="tdStatusTypeComboBox" style="width: 160px">
                                            <telerik:RadComboBox ID="rcbStatusType" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                TabIndex="3" Width="150px" EmptyMessage="Select" OnClientKeyPressing="rcbStatusType_OnClientKeyPressing"
                                                OnClientDropDownClosed="rcbStatusType_OnClientDropDownClosed" HighlightTemplatedItems="true"
                                                ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true" AppendDataBoundItems="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="INITIAL" Value="INITIAL" />
                                                    <telerik:RadComboBoxItem Text="SUBSEQUENT" Value="SUBSEQUENT" />
                                                    <telerik:RadComboBoxItem Text="OTHER" Value="OTHER" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblErrStatusType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvStatusType" runat="server" ControlToValidate="rcbStatusType"
                                                ValidationGroup="vgEncounterStatus" Display="Dynamic" ErrorMessage="Please select Status Type"
                                                ForeColor="Red" />
                                        </td>
                                        <tr>
                                            <td colspan="5" align="center">
                                                <telerik:RadButton ID="rbSave" runat="server" Text="Save" TabIndex="4" Width="80px"
                                                    ToolTip="Save" AutoPostBack="false" OnClientClicking="rbSave_OnClientClicking">
                                                </telerik:RadButton>
                                                <telerik:RadButton ID="rbCancel" runat="server" OnClientClicked="rwEditEncounterStatus_OnClientClose"
                                                    Text="Cancel" TabIndex="5" Width="80px" ToolTip="Cancel" AutoPostBack="false">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </tr>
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
