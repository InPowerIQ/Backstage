<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AdhocInvoiceDetailTypes.aspx.vb" Inherits="Account_AdhocTypes" %>

<!DOCTYPE html PUBLIC "//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmAdhocTypes" runat="server">
        <telerik:RadScriptManager ID="rsmAdhocTypes" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAdhocTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>

        <telerik:RadScriptBlock ID="rsbAdhocTypes" runat="server">
            <script type="text/javascript">
                var browserWinHeight;
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                    if ($find("<%=rgAdhocTypes.ClientID%>") != null) {
                        if ($telerik.findElement($find("<%=rgAdhocTypes.ClientID%>").get_element(), "lnkShowHideFilter").innerHTML == "Hide Filter") {
                            $telerik.findElement($find("<%=rgAdhocTypes.ClientID%>").get_element(), "lnkShowHideFilter").click();
                        }
                    }
                    BindRecordAdhocTypes();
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

                function rgAdhocTypes_OnGridCreated(sender, args) {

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
                    var scrollArea = $find("<%=rgAdhocTypes.ClientID %>").GridDataDiv;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%=rgAdhocTypes.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (200 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgAdhocTypes.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgAdhocTypes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = "200px";
                            $find("<%= rgAdhocTypes.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgAdhocTypes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }

                }

                function rgAdhocTypes_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        BindRecordAdhocTypes();
                    }
                    if (args.get_commandName() == "Edit") {

                        var rgAdhocTypes = $find("<%= rgAdhocTypes.ClientID %>").get_masterTableView();
                        var editedIndex = args.get_commandArgument();
                        document.getElementById("<%= hfAdhocTypesId.ClientID %>").value = rgAdhocTypes.get_dataItems()[editedIndex].get_dataItem()["adh_inv_det_typ_id"];
                        rgAdhocTypes.clearSelectedItems();
                        rgAdhocTypes.get_dataItems()[editedIndex].set_selected(true);
                        $find("<%= rtbAdhocTypeCode.ClientID %>").set_value(rgAdhocTypes.get_dataItems()[editedIndex].get_dataItem()["adh_inv_det_typ_code"]);
                        $find("<%= rtbDescription.ClientID %>").set_value(rgAdhocTypes.get_dataItems()[editedIndex].get_dataItem()["description"]);
                        $find("<%= rtbDisplaySeq.ClientID %>").set_value(rgAdhocTypes.get_dataItems()[editedIndex].get_dataItem()["disp_seq"]);
                        var display_flag = rgAdhocTypes.get_dataItems()[editedIndex].get_dataItem()["display_flag"];
                        if (display_flag == "Y") {
                            document.getElementById("<%= cbDisplay.ClientID %>").checked = true;
                        }
                        else {
                            document.getElementById("<%= cbDisplay.ClientID %>").checked = false;
                        }
                        $find("<%= rwAdhocTypes.ClientID %>").set_title("Edit - " + rgAdhocTypes.get_selectedItems()[0].getDataKeyValue("description"));
                        $find("<%= rwAdhocTypes.ClientID %>").show();

                        $telerik.findControl(document, "rtbAdhocTypeCode").focus();
                    }
                    if (args.get_commandName() == "Delete") {

                        var adh_inv_det_typ_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("adh_inv_det_typ_id");
                        var adh_inv_det_typ_code = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("adh_inv_det_typ_code");
                        if (confirm(" Are you sure you want to delete this Adhoc Invoice Detail Type - " + adh_inv_det_typ_code + "?")) {
                            PageMethods.ManageAdhocTypesDetails("DELETE", "", "", "", "", adh_inv_det_typ_id, GetAddRecordAdhocTypesSuccess, GetAddRecordAdhocTypesFailure);
                        }
                    }
                }

                function rgAdhocTypes_OnRowDataBound(sender, args) {

                    if (document.getElementById("<%= hfAdhocTypesId.ClientID%>").value == args.get_dataItem()["adh_inv_det_typ_id"]) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }

                    var cbDisplayFlag = args.get_item().findElement("cbDisplayFlag");
                    if (args.get_item().get_dataItem().display_flag == "Y") {
                        cbDisplayFlag.checked = true;
                    }
                    else {
                        cbDisplayFlag.checked = false;
                    }
                }

                function BindEmptyAdhocTypesRecords() {
                    var masterTableView = $find("<%= rgAdhocTypes.ClientID%>").get_masterTableView();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgAdhocTypes_OnGridCreated($find("<%=rgAdhocTypes.ClientID %>"), '');
                    return false;
                }

                function lnkClearFilter_OnClientClick(sender) {
                    clearFilterAdhocTypes();
                    return false;
                }

                function lnkShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%=rgAdhocTypes.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%=rgAdhocTypes.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                    }
                    else {
                        $find("<%=rgAdhocTypes.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%=rgAdhocTypes.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                        clearFilterAdhocTypes();
                    }
                    return false;
                }

                function clearFilterAdhocTypes() {
                    var rgAdhocTypes = $find("<%=rgAdhocTypes.ClientID%>");
                    var filterRow = $telerik.$(rgAdhocTypes.get_element()).find(".rgFilterRow");
                    rgAdhocTypes.get_masterTableView().get_filterExpressions().clear();
                    var adh_inv_det_typ_code = $telerik.findElement(filterRow[0], "adh_inv_det_typ_code");
                    var description = $telerik.findElement(filterRow[0], "description");
                    var disp_seq = $telerik.findElement(filterRow[0], "disp_seq");
                    var rcbdisplayflag = $telerik.findControl(filterRow[0], "rcbdisplayflag");
                    if (adh_inv_det_typ_code.value != "" || description.value != "" || rcbdisplayflag.get_value() != "" || disp_seq.value != "") {

                        BindRecordAdhocTypes();
                    }
                    adh_inv_det_typ_code.value = "";
                    description.value = "";
                    rcbdisplayflag.set_text("All");
                    disp_seq.value = "";
                    return false;
                }

                function imgRefresh_OnClientClick(sender) {
                    BindRecordAdhocTypes();
                    return false;
                }

                function BindRecordAdhocTypes() {
                    $find("<%=ralpAdhocTypes.ClientID %>").show("<%=tblAdhocTypes.ClientID %>");
                    var masterTableView = $find("<%=rgAdhocTypes.ClientID%>").get_masterTableView();
                    PageMethods.GetRecordAdhocTypes(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetRecordAdhocTypesSuccess, GetRecordAdhocTypesFailure);
                    return false;
                }

                function GetRecordAdhocTypesSuccess(result) {
                    var rgAdhocTypes = $find("<%= rgAdhocTypes.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgAdhocTypes.set_virtualItemCount(result[0].RowCount);
                            rgAdhocTypes.set_dataSource(result);
                            rgAdhocTypes.clearSelectedItems();
                            rgAdhocTypes.dataBind();
                            if (document.getElementById("<%= hfAdhocTypesId.ClientID%>").value == "")
                                rgAdhocTypes.selectItem(rgAdhocTypes.get_dataItems()[0].get_element());
                            else if (rgAdhocTypes.get_selectedItems().length == 0)
                                rgAdhocTypes.selectItem(rgAdhocTypes.get_dataItems()[0].get_element());
                            else
                                document.getElementById("<%= hfAdhocTypesId.ClientID%>").value = "";
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyAdhocTypesRecords();
                    }
                    rgAdhocTypes_OnGridCreated($find("<%= rgAdhocTypes.ClientID%>"), '');
                    $find("<%=ralpAdhocTypes.ClientID %>").hide("<%=tblAdhocTypes.ClientID %>");
                    return false;
                }

                function GetRecordAdhocTypesFailure(result) {
                    $find("<%=ralpAdhocTypes.ClientID %>").hide("<%=tblAdhocTypes.ClientID %>");
                    alert(result[0].ErrMsg);
                    return false;
                }

                function AddAdhocTypesRecord_OnClientClick(sender, args) {
                    document.getElementById("<%=hfAdhocTypesId.ClientID%>").value = "";
                    $find("<%=rtbAdhocTypeCode.ClientID%>").set_value("");
                    $find("<%=rtbDescription.ClientID%>").set_value("");
                    document.getElementById("<%=cbDisplay.ClientID %>").checked = true;
                    $find("<%=rtbDisplaySeq.ClientID%>").set_value("");
                    var masterTableView = $find("<%=rgAdhocTypes.ClientID%>").get_masterTableView();
                    $find("<%=rwAdhocTypes.ClientID%>").set_title("Add Adhoc Invoice Detail Types");
                    $find("<%=rwAdhocTypes.ClientID%>").show();
                    $telerik.findControl(document, "rtbAdhocTypeCode").focus();
                    return false;
                }

                function rbSave_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgAdhocTypes")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%=ralpAdhocTypes.ClientID %>").show("<%=rwAdhocTypes.ClientID %>");
                        var adh_inv_det_typ_code = $telerik.findControl(document, "rtbAdhocTypeCode").get_value();
                        var description = $telerik.findControl(document, "rtbDescription").get_value();
                        var disp_seq = $telerik.findControl(document, "rtbDisplaySeq").get_value();
                        var display_flag = document.getElementById("<%=cbDisplay.ClientID%>").checked == true ? "Y" : "N";
                        if (document.getElementById("<%=hfAdhocTypesId.ClientID%>").value == "") {
                            PageMethods.ManageAdhocTypesDetails("INSERT", adh_inv_det_typ_code, description, display_flag, disp_seq, ""
                                , GetAddRecordAdhocTypesSuccess, GetAddRecordAdhocTypesFailure);
                        }
                        else {
                            PageMethods.ManageAdhocTypesDetails("UPDATE", adh_inv_det_typ_code, description, display_flag, disp_seq,
                                document.getElementById("<%=hfAdhocTypesId.ClientID%>").value, GetAddRecordAdhocTypesSuccess, GetAddRecordAdhocTypesFailure);
                        }
                    }
                    return false;
                }

                function GetAddRecordAdhocTypesSuccess(result) {
                    $find("<%=ralpAdhocTypes.ClientID %>").hide("<%=rwAdhocTypes.ClientID %>");
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%=hfAdhocTypesId.ClientID%>").value = result.split("|")[1];
                        $find("<%=rwAdhocTypes.ClientID%>").close();
                        BindRecordAdhocTypes();
                        return false;
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                }

                function GetAddRecordAdhocTypesFailure(result) {
                    $find("<%=ralpAdhocTypes.ClientID %>").hide("<%=tblAdhocTypes.ClientID %>");
                    alert(result.get_message());
                }

                function rbCancel_OnClientClicked(sender, args) {
                    $find("<%=rwAdhocTypes.ClientID %>").close();
                    return false;
                }

                function rwAdhocTypes_OnClientClose(sender, args) {
                    document.getElementById("<%=cbDisplay.ClientID%>").checked = false;
                }
            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblAdhocTypes" runat="server" style="table-layout: fixed" width="100%">
                <tr>
                    <td style="width: 50px; vertical-align: top;">
                        <telerik:RadGrid ID="rgAdhocTypes" runat="server" AllowMultiColumnSorting="true" GridLines="None"
                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                            Width="80%" AllowSorting="true" PageSize="50" AllowPaging="true">
                            <PagerStyle AlwaysVisible="true" />
                            <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <ClientEvents OnGridCreated="rgAdhocTypes_OnGridCreated" OnCommand="rgAdhocTypes_OnCommand" OnRowDataBound="rgAdhocTypes_OnRowDataBound" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                ClientDataKeyNames="adh_inv_det_typ_id, adh_inv_det_typ_code, description, display_flag, disp_seq"
                                TableLayout="Fixed">
                                <NoRecordsTemplate>
                                    <center>
                                    No Records to Display
                                    </center>
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table width="100%" runat="server">
                                        <tr>
                                            <td style="width: 1px">
                                                <asp:ImageButton ID="ibAddNewRecordsAdhocTypes" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    OnClientClick="return AddAdhocTypesRecord_OnClientClick(this);" ToolTip="Add Adhoc Invoice Detail Types" />
                                            </td>
                                            <td style="white-space: nowrap">
                                                <asp:LinkButton ID="lbaddNewRecordAdhocTypes" runat="server" OnClientClick="return AddAdhocTypesRecord_OnClientClick(this);"
                                                    Text="Add Adhoc Invoice Detail Types" ToolTip="Add Adhoc Invoice Detail Types" SkinID="NoBold"></asp:LinkButton>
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton"
                                        UniqueName="EditCommandColumn">
                                        <HeaderStyle HorizontalAlign="center" VerticalAlign="Top" Width="15px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridBoundColumn AllowSorting="true" HeaderText="Adhoc Type Code" FilterControlWidth="90%"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="adh_inv_det_typ_code">
                                        <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn AllowSorting="true" HeaderText="Description" FilterControlWidth="93%" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" DataField="description">
                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="display_flag" FilterControlAltText="Filter display_flag column"
                                        SortExpression="display_flag" HeaderText="Display?" UniqueName="display_flag"
                                        FilterControlWidth="55%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbDisplayFlag" runat="server" Text='<%#Eval("display_flag")%>' Enabled="false" />
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="cbDisplayFlag" runat="server" Text='<%#Bind("display_flag")%>' Enabled="false" />
                                        </EditItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbdisplayflag" runat="server" OnClientSelectedIndexChanged="rcbdisplay_flag_OnClientSelectedIndexChanged"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("display_flag").CurrentFilterValue %>'
                                                Width="50%">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbdisplayflag" runat="server">
                                                <script type="text/javascript">
                                                    function rcbdisplay_flag_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("display_flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("display_flag", args.get_item().get_value(), "EqualTo");
                                                        return false;
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <HeaderStyle Width="30px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle Width="30px" HorizontalAlign="Center" VerticalAlign="top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn AllowSorting="true" HeaderText="Display Seq" FilterControlWidth="55%"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataField="disp_seq">
                                        <HeaderStyle Width="20px" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="20px" HorizontalAlign="right" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                        ConfirmTextFormatString="Are you sure you want to delete this Adhoc Invoice Detail Types - {0}?">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwAdhocTypes" runat="server" Modal="true" VisibleStatusbar="false" Behaviors="Move,Close"
                            AutoSize="true" KeepInScreenBounds="true" OnClientClose="rwAdhocTypes_OnClientClose">
                            <ContentTemplate>
                                <table style="width: 515px; height: 175px;">
                                    <tr>
                                        <td style="width: 104px" align="left" valign="top">
                                            <asp:Label ID="lblAdhocTypeCode" runat="server" Text="Adhoc Type Code"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" colspan="3">
                                            <telerik:RadTextBox ID="rtbAdhocTypeCode" runat="server" TabIndex="1" Width="360px" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                MaxLength="10" Style="text-transform: uppercase;">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblCodeVal" runat="server" ForeColor="Red" Text="*">
                                            </asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvAdhocTypeCode" runat="server" Display="Dynamic"
                                                ErrorMessage="Please enter Adhoc Type Code" ForeColor="Red" ValidationGroup="vgAdhocTypes"
                                                ControlToValidate="rtbAdhocTypeCode">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" valign="top">
                                            <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" colspan="3">
                                            <telerik:RadTextBox ID="rtbDescription" runat="server" TabIndex="2" Width="360px" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                MaxLength="60" Style="text-transform: uppercase;">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblDescVal" runat="server" ForeColor="Red" Text="*">
                                            </asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvDescription" runat="server" Display="Dynamic"
                                                ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgAdhocTypes"
                                                ControlToValidate="rtbDescription">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" valign="top">
                                            <asp:Label ID="lblDispSeq" runat="server" Text="Display Seq"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="width: 90px;white-space:nowrap;">
                                            <telerik:RadNumericTextBox ID="rtbDisplaySeq" runat="server" TabIndex="3" Width="50px" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                MaxLength="3" NumberFormat-DecimalDigits="0">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblDispSeqVal" runat="server" ForeColor="Red" Text="*">
                                            </asp:Label>
                                            <asp:RequiredFieldValidator ID="RequiredFieldValidator1" runat="server" Display="Dynamic"
                                                ErrorMessage="</br>Please enter Display Seq" ForeColor="Red" ValidationGroup="vgAdhocTypes"
                                                ControlToValidate="rtbDisplaySeq">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" align="left" style="width: 45px;">
                                            <asp:Label ID="lblDisplay" runat="server" Text="Display?"></asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <asp:CheckBox ID="cbDisplay" runat="server" TabIndex="4" onkeydown="PreventBackSpaceTemp(this, event);" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="4" align="center">
                                            <telerik:RadButton ID="rbAdhocTypeSave" runat="server" Text="Save" AutoPostBack="false" ToolTip=" Save " Width="80px" TabIndex="5"
                                                OnClientClicking="rbSave_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbAdhocTypeCancel" runat="server" Text="Cancel" AutoPostBack="false" ToolTip="Cancel" Width="80px" TabIndex="6"
                                                OnClientClicked="rbCancel_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfAdhocTypesId" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
