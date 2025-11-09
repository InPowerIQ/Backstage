<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UnitofMeasurements.aspx.vb" Inherits="ADS_UnitofMeasurements" %>

<!DOCTYPE html PUBLIC "//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmUnitOfMeasurement" runat="server">
        <telerik:RadScriptManager ID="rsmUnitOfMeasurement" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpUnitOfMeasurement" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbUnitOfMeasurement" runat="server">
            <script type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                    if ($find("<%=rgUnitOfMeasurement.ClientID%>") != null) {
                        if ($telerik.findElement($find("<%= rgUnitOfMeasurement.ClientID%>").get_element(), "lnkShowHideFilter").innerHTML == "Hide Filter") {
                            $telerik.findElement($find("<%= rgUnitOfMeasurement.ClientID%>").get_element(), "lnkShowHideFilter").click();
                        }
                    }
                    BindUnitOfMeasurement();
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

                function rgUnitOfMeasurement_OnGridCreated(sender, args) {
                    var browserWinHeight, browserWinWidth;
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                        browserWinWidth = window.innerWidth;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                        browserWinWidth = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                        browserWinWidth = document.body.clientHeight;
                    }
                    if ($find("<%= rgUnitOfMeasurement.ClientID %>") != null) {
                        var rgUnitOfMeasurement = $find("<%= rgUnitOfMeasurement.ClientID %>");
                        var scrollArea = rgUnitOfMeasurement.GridDataDiv;
                        var provdecidedHt = browserWinHeight - 148;
                        if (scrollArea != null) {
                            var dataHeight = rgUnitOfMeasurement.get_masterTableView().get_element().clientHeight;
                            if (provdecidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                rgUnitOfMeasurement.GridHeaderDiv.style.marginRight = "0px";
                                rgUnitOfMeasurement.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = provdecidedHt + "px";
                                rgUnitOfMeasurement.GridHeaderDiv.style.marginRight = "17px";
                                rgUnitOfMeasurement.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }
                }

                function BindEmptyUnitOfMeasurement() {
                    var masterTableView = $find("<%= rgUnitOfMeasurement.ClientID%>").get_masterTableView();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgUnitOfMeasurement_OnGridCreated($find("<%=rgUnitOfMeasurement.ClientID %>"), '');
                    return false;
                }

                function BindUnitOfMeasurement() {
                    $find("<%=ralpUnitOfMeasurement.ClientID %>").show("<%=tblUnitOfMeasurement.ClientID %>");
                    var masterTableView = $find("<%=rgUnitOfMeasurement.ClientID%>").get_masterTableView();
                    PageMethods.GetUnitOfMeasurementRecords(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetUnitOfMeasurementRecordsSuccess, GetUnitOfMeasurementRecordsFailure);
                    return false;
                }

                function GetUnitOfMeasurementRecordsSuccess(result) {
                    var rgUnitOfMeasurement = $find("<%= rgUnitOfMeasurement.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgUnitOfMeasurement.set_virtualItemCount(result[0].RowCount);
                            rgUnitOfMeasurement.set_dataSource(result);
                            rgUnitOfMeasurement.clearSelectedItems();
                            rgUnitOfMeasurement.dataBind();
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyUnitOfMeasurement();
                    }
                    rgUnitOfMeasurement_OnGridCreated($find("<%= rgUnitOfMeasurement.ClientID%>"), '');
                    $find("<%=ralpUnitOfMeasurement.ClientID %>").hide("<%=tblUnitOfMeasurement.ClientID %>");
                    return false;
                }

                function GetUnitOfMeasurementRecordsFailure(result) {
                    $find("<%=ralpUnitOfMeasurement.ClientID %>").hide("<%=tblUnitOfMeasurement.ClientID %>");
                    alert(result[0].ErrMsg);
                    return false;
                }

                function imgRefresh_OnClientClick(sender) {
                    BindUnitOfMeasurement();
                    return false;
                }

                function rgUnitOfMeasurement_OnRowDataBound(sender, args) {
                    var lblUomType = args.get_item().findElement("lblUomType");
                    if (args.get_item().get_dataItem().uom_type != null) {
                        lblUomType.innerHTML = args.get_item().get_dataItem().uom_type;
                    }
                    else {
                        lblUomType.innerHTML = "";
                    }
                }

                function rgUnitOfMeasurement_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        BindUnitOfMeasurement();
                    }
                }

                function lnkClearFilter_OnClientClick(sender) {
                    clearFilterUnitOfMeasurements();
                    return false;
                }

                function clearFilterUnitOfMeasurements() {
                    var rgUnitOfMeasurement = $find("<%= rgUnitOfMeasurement.ClientID%>");
                    rgUnitOfMeasurement.get_masterTableView().get_filterExpressions().clear();
                    var filterRow = $telerik.$(rgUnitOfMeasurement.get_element()).find(".rgFilterRow");
                    var rcbUomtype = $telerik.findControl(filterRow[0], "rcbUomType");
                    var uom_code = $telerik.findElement(filterRow[0], "uom_code");
                    var uom_description = $telerik.findElement(filterRow[0], "uom_description");
                    var result_uom_code = $telerik.findElement(filterRow[0], "result_uom_code");
                    var result_uom_desc = $telerik.findElement(filterRow[0], "result_uom_desc");
                    if (rcbUomtype.get_value() != "" || uom_code.value != "" || uom_description.value != "" || result_uom_code.value!="" || result_uom_desc.value!="") {
                        BindUnitOfMeasurement();
                    }
                    rcbUomtype.set_text("All");
                    uom_code.value = "";
                    uom_description.value = "";
                    result_uom_code.value = "";
                    result_uom_desc.value = "";
                    return false;
                }

                function lnkShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%=rgUnitOfMeasurement.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgUnitOfMeasurement.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                    }
                    else {
                        $find("<%=rgUnitOfMeasurement.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgUnitOfMeasurement.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                        clearFilterUnitOfMeasurements();
                    }
                    return false;
                }

                function AddUnitOfMeasurement_OnClientClick(sender) {
                    ValidatorEnable(document.getElementById("<%= rfvUomCode.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvUomType.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvUomDesc.ClientID %>"), false);
                    var masterTableView = $find("<%= rgUnitOfMeasurement.ClientID %>").get_masterTableView();
                    $find("<%=rtbUomCode.ClientID%>").set_value("");
                    $find("<%=rtbUomDesc.ClientID%>").set_value("");
                    $find("<%=rcbRwUomType.ClientID%>").set_text("");
                    $find("<%=rcbRwUomType.ClientID%>").clearItems();
                    $find("<%=rcbResultUom.ClientID%>").set_text("");
                    $find("<%=rcbResultUom.ClientID%>").clearItems();
                    $find("<%=rwUnitOfMeasurements.ClientID%>").set_title("Add Unit of Measurement");
                    $find("<%=rwUnitOfMeasurements.ClientID%>").show();
                    $find("<%=rwUnitOfMeasurements.ClientID%>").center();
                    $telerik.findControl(document, "rcbRwUomType").get_inputDomElement().focus();
                    return false;
                }

                function OnClientKeyPressing(sender, args) {
                    if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                        sender.showDropDown();
                    }
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbResultUom_OnClientItemsRequesting(sender, args) {
                    args.get_context()["uom_type"] = $find("<%=rcbRwUomType.ClientID%>").get_text();
                }

                function rcbRwUOMType_OnClientSelectedIndexChanged(sender, args) {
                    $find("<%= rcbResultUom.ClientID%>").requestItems();
                }

                function rcbResultUom_OnClientSelectedIndexChanging(sender, args) {
                    args.get_item().set_text(args.get_item().get_attributes().getAttribute("uom_description"));
                }

                function rbSave_OnClientClicking(sender, args) {
                    ValidatorEnable(document.getElementById("<%= rfvUomCode.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvUomType.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvUomDesc.ClientID %>"), true);
                    if (!Page_ClientValidate("vgUnitofMeasurements")) {
                        args.set_cancel(true);
                        return false
                    }
                    else {
                        var uom_type = $find("<%= rcbRwUomType.ClientID%>").get_value();
                        var uom_code = $find("<%= rtbUomCode.ClientID%>").get_value();
                        var uom_description = $find("<%= rtbUomDesc.ClientID%>").get_value();
                        var result_uom_id = $find("<%= rcbResultUom.ClientID%>").get_value();
                        PageMethods.ManageUnitOfMeasurements("INSERT", uom_type, uom_code, uom_description, result_uom_id, "", ManageUnitOfMeasurementsSuccess, ManageUnitOfMeasurementsFailure);
                    }
                    $find("<%=ralpUnitOfMeasurement.ClientID %>").show("<%=tblUnitOfMeasurement.ClientID %>");
                }

                function ManageUnitOfMeasurementsSuccess(result) {
                    $find("<%=ralpUnitOfMeasurement.ClientID %>").hide("<%=tblUnitOfMeasurement.ClientID %>");
                    if (result == "SUCCESS") {
                        $find("<%=rwUnitOfMeasurements.ClientID%>").close();
                        BindUnitOfMeasurement();
                        return false;
                    }
                    else {
                        alert(result);
                    }
                }

                function ManageUnitOfMeasurementsFailure(result) {
                    $find("<%=ralpUnitOfMeasurement.ClientID %>").hide("<%=tblUnitOfMeasurement.ClientID %>");
                    alert(result.get_message());
                }

                function rbCancel_OnClientClicked(sender, args) {
                    $find("<%=rwUnitOfMeasurements.ClientID %>").close();
                    return false;
                }

                function rcbResultUom_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblUnitOfMeasurement" runat="server" style="table-layout: fixed; width: 100%">
                <tr>
                    <td style="width: 50px">
                        <telerik:RadGrid ID="rgUnitOfMeasurement" runat="server"
                            AllowMultiColumnSorting="true" GridLines="None"
                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                            Width="100%" AllowSorting="true" PageSize="50" AllowPaging="true">
                            <PagerStyle AlwaysVisible="true" />
                            <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <ClientEvents OnGridCreated="rgUnitOfMeasurement_OnGridCreated" OnRowDataBound="rgUnitOfMeasurement_OnRowDataBound" OnCommand="rgUnitOfMeasurement_OnCommand" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                ClientDataKeyNames="uom_id,uom_type,uom_code,uom_description,result_uom_code,result_uom_desc" TableLayout="Fixed">
                                <NoRecordsTemplate>
                                    <center>
                                    No Records to Display
                                    </center>
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table width="100%" runat="server">
                                        <tr>
                                            <td style="width: 1px">
                                                <asp:ImageButton ID="ibAddNewRecordsUnitOfMeasurement" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    OnClientClick="return AddUnitOfMeasurement_OnClientClick(this);" ToolTip="Add Unit of Measurement" />
                                            </td>
                                            <td style="white-space: nowrap">
                                                <asp:LinkButton ID="lbAddNewRecordsUnitOfMeasurement" runat="server" OnClientClick="return AddUnitOfMeasurement_OnClientClick(this);"
                                                    Text="Add Unit of Measurement" ToolTip="Add Unit of Measurement" SkinID="NoBold"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 10px;">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Hide Filter" CommandName="HideFilter"
                                                    OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 20px;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridTemplateColumn HeaderText="UOM Type" AllowSorting="true" FilterControlWidth="90%" SortExpression="uom_type" UniqueName="uom_type"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="uom_type">
                                        <ItemTemplate>
                                            <asp:Label ID="lblUomType" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbUomType" runat="server" OnClientSelectedIndexChanged="rcbUomType_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("uom_type").CurrentFilterValue %>'
                                                Width="100%">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="ALL" Value="ALL" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="IMPERIAL" Value="IMPERIAL" />
                                                    <telerik:RadComboBoxItem runat="server" Text="METRIC" Value="METRIC" />
                                                    <telerik:RadComboBoxItem runat="server" Text="BOTH" Value="BOTH" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbUomType" runat="server">
                                                <script type="text/javascript">
                                                    function rcbUomType_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "ALL")
                                                            tableView.filter("uom_type", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("uom_type", args.get_item().get_value(), "EqualTo");
                                                        return false;
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn HeaderText="UOM Code" AllowSorting="true" FilterControlWidth="90%"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="uom_code">
                                        <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="UOM Description" AllowSorting="true" FilterControlWidth="90%"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="uom_description">
                                        <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Result UOM Code" AllowSorting="true" FilterControlWidth="90%"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="result_uom_code">
                                        <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Result UOM Description" AllowSorting="true" FilterControlWidth="90%"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="result_uom_desc">
                                        <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwUnitOfMeasurements" runat="server" Modal="true" VisibleStatusbar="false" Behaviors="Move,Close"
                            AutoSize="true" KeepInScreenBounds="true">
                            <ContentTemplate>
                                <table style="width: 820px; height: 140px">
                                    <tr>
                                        <td align="left" valign="top" style="height:10px;padding-top:5px;">
                                            <asp:Label ID="lblUomType" runat="server" Text="UOM Type"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="width: 280px;padding-top:5px;">
                                            <telerik:RadComboBox ID="rcbRwUomType" runat="server" SkinID="NoBold" AppendDataBoundItems="true" AutoPostBack="false" onkeydown="PreventBackSpaceTemp(this, event);" 
                                                EnableLoadOnDemand="true" MarkFirstMatch="true" EmptyMessage="Select" HighlightTemplatedItems="true" TabIndex="1" 
                                                Width="260px" DropDownWidth="260px" OnClientSelectedIndexChanged="rcbRwUOMType_OnClientSelectedIndexChanged"
                                                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="IMPERIAL" Value="IMPERIAL" />
                                                    <telerik:RadComboBoxItem Text="METRIC" Value="METRIC" />
                                                    <telerik:RadComboBoxItem Text="BOTH" Value="BOTH" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblRcbRwUomType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="padding-top:5px;">
                                            <asp:Label ID="lblUomCode" Text="UOM Code" runat="server"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="padding-top:5px;">
                                            <telerik:RadTextBox ID="rtbUomCode" runat="server" MaxLength="30" Width="320px" TabIndex="2" Style="text-transform: uppercase"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"></telerik:RadTextBox>
                                            <asp:Label ID="lblRtbUomCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                       <td valign="top" colspan="1"></td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvUomType" runat="server" Display="Dynamic" ControlToValidate="rcbRwUomType"
                                                ErrorMessage="Please select UOM Type" ForeColor="Red" ValidationGroup="vgUnitofMeasurements"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" colspan="1"></td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvUomCode" runat="server" Display="Dynamic" ControlToValidate="rtbUomCode"
                                                ErrorMessage="Please enter UOM Code" ForeColor="Red" ValidationGroup="vgUnitofMeasurements"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" valign="top" style="height: 10px; width: 106px">
                                            <asp:Label ID="lblUomDesc" runat="server" Text="UOM Description"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbUomDesc" runat="server" MaxLength="60" Width="260px" TabIndex="3" 
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"></telerik:RadTextBox>
                                            <asp:Label ID="lblRtbUomDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="width: 76px">
                                            <asp:Label ID="lblResultUom" Text="Result UOM" runat="server"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadComboBox ID="rcbResultUom" runat="server" Width="320px" AutoPostBack="false" EmptyMessage="Select" OnClientSelectedIndexChanging="rcbResultUom_OnClientSelectedIndexChanging" onkeydown="PreventBackSpaceTemp(this, event);" 
                                               Height="200px" TabIndex="4" DataTextField="uom_description" DataValueField="uom_id" DropDownWidth="320px" OnClientItemsRequesting="rcbResultUom_OnClientItemsRequesting" OnClientKeyPressing="rcbResultUom_OnClientKeyPressing">
                                                <WebServiceSettings Path="UnitofMeasurements.aspx" Method="GetResultUOM"></WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 140px; min-width: 140px; max-width: 140px;">
                                                                <asp:Label ID="lblCode" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                            <td style="width: 140px; min-width: 140px; max-width: 140px;">
                                                                <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td valign="top" align="left" style="width: 140px; min-width: 140px; max-width: 140px;">
                                                                                 #= Text #   
                                                                            </td>
                                                                            <td valign="top" align="left" style="width: 140px; min-width: 140px; max-width: 140px;">
                                                                                #=  Attributes.uom_description #
                                                                           </td>
                                                                        </tr>
                                                                    </table>                                                                                              
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" colspan="1"></td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvUomDesc" runat="server" Display="Dynamic" ControlToValidate="rtbUomDesc"
                                                ErrorMessage="Please enter UOM Description" ForeColor="Red" ValidationGroup="vgUnitofMeasurements"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="4" align="center">
                                            <telerik:RadButton ID="rbSave" runat="server" Text="Save" AutoPostBack="false" ToolTip="Save" Width="80px" TabIndex="5"
                                                OnClientClicking="rbSave_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" AutoPostBack="false" ToolTip="Cancel" Width="80px" TabIndex="6"
                                                OnClientClicked="rbCancel_OnClientClicked">
                                            </telerik:RadButton>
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
