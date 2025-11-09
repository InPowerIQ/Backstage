<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupOnboardCarriers.aspx.vb"
    Inherits="PM_SetupOnboardCarriers" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCarriers" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmCarriers" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpCarriers" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbCarriers" runat="server">
                <script type="text/javascript" language="javascript">
                    var mode;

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
                        $find("<%= rgCarriers.ClientID %>").get_masterTableView().hideFilterItem();
                        $telerik.findElement($find("<%= rgCarriers.ClientID %>").get_element(), "lnkCarriersClearFilter").style.display = "none";
                        BindCarriers();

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
                    function BindCarriers() {
                        $find("<%= ralpCarriers.ClientID  %>").show("<%= tbCarriers.ClientID %>");
                        var rgCarriers = $find("<%= rgCarriers.ClientID %>").get_masterTableView();
                        PageMethods.GetCarriers(rgCarriers.get_currentPageIndex().toString(), rgCarriers.get_pageSize().toString(), rgCarriers.get_sortExpressions().toString(), rgCarriers.get_filterExpressions().toList(), GetCarriersSuccess, GetCarriersFailure);
                        return false;
                    }

                    function GetCarriersSuccess(result) {
                        var rgCarriers = $find("<%= rgCarriers.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgCarriers.set_virtualItemCount(result[0].RowCount);
                                rgCarriers.set_dataSource(result);
                                rgCarriers.clearSelectedItems();
                                rgCarriers.dataBind();
                                rgCarriers_OnGridCreated($find("<%= rgCarriers.ClientID %>"), '');
                                if (rgCarriers.get_selectedItems().length == 0)
                                    rgCarriers.selectItem(rgCarriers.get_dataItems()[0].get_element());
                                document.getElementById("<%= hfCarrierId.ClientID %>").value = "";
                            }

                            else {
                                $find("<%= ralpCarriers.ClientID %>").hide("<%= tbCarriers.ClientID %>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyCarriers();
                            $find("<%= ralpCarriers.ClientID %>").hide("<%= tbCarriers.ClientID %>");
                            return false;
                        }
                        $find("<%= ralpCarriers.ClientID %>").hide("<%= tbCarriers.ClientID %>");
                    }

                    function GetCarriersFailure(result) {
                        $find("<%= ralpCarriers.ClientID %>").hide("<%= tbCarriers.ClientID %>");
                        alert(result.get_message());

                    }

                    function BindEmptyCarriers() {
                        var rgCarriers = $find("<%= rgCarriers.ClientID %>").get_masterTableView();
                        rgCarriers.set_virtualItemCount(0);
                        rgCarriers.set_dataSource(new Array());
                        rgCarriers.dataBind();
                        rgCarriers_OnGridCreated($find("<%= rgCarriers.ClientID%>"), '');
                        $find("<%= ralpCarriers.ClientID%>").hide("<%= tbCarriers.ClientID%>");
                    }
                    function rgCarriers_OnGridCreated(sender, args) {
                        var browserWinHeight = document.body.clientHeight;
                        var decidedHt;
                        if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                            browserWinHeight = window.innerHeight;
                        }
                        else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;
                        }
                        else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;
                        }

                        if ($telerik.findElement($find("<%= rgCarriers.ClientID%>").get_element(), "lnkCarriersShowFilter").innerHTML == "Show Filter") {
                            decidedHt = browserWinHeight * 0.75;
                        }
                        else {
                            decidedHt = browserWinHeight - 36;
                            decidedHt = decidedHt * 0.69;
                        }
                        if (decidedHt < 50)
                            decidedHt = 50;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (scrollArea != null) {
                            if (decidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 20 + "px";
                                $find("<%= rgCarriers.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgCarriers.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = decidedHt + "px";
                                $find("<%= rgCarriers.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                $find("<%= rgCarriers.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }
                    function rgCarriers_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            BindCarriers();
                        }

                        if (args.get_commandName() == "Edit") {
                            mode = "UPDATE";
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                            document.getElementById("<%= hfCarrierId.ClientID %>").value = $find("<%= rgCarriers.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["wf_carr_id"];
                            $find("<%= rtbCarrierCode.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_code"));
                            $find("<%= rtbCarrierName.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_name"));
                            $find("<%= rwCarriers.ClientID %>").set_title("Edit Carrier: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_code"));
                            $find("<%= rtbCarrierCode.ClientID %>").disable();
                            $find("<%= rwCarriers.ClientID %>").show();
                            $find("<%= rwCarriers.ClientID %>").set_height(document.getElementById("<%= tblCarriersGrid.ClientID %>").clientHeight + 60);
                            $find("<%= rtbCarrierName.ClientID %>").focus();
                        }

                        if (args.get_commandName() == "Delete") {
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                            var rtbCarrierCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_code");
                            var CarrierID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_id");
                            mode = "DELETE";
                            if (confirm("Are you sure you want to delete the Carrier - " + rtbCarrierCode + "?")) {
                                $find("<%= ralpCarriers.ClientID%>").show("<%= tblCarriersGrid.ClientID%>");
                                PageMethods.CarriersSave(mode, "", "", CarrierID, CarriersSaveSuccess, CarriersSaveFailure);
                            }
                        }
                    }

                    function rgCarriers_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfCarrierId.ClientID %>").value == args.get_item().get_dataItem().wf_Carr_id)
                            sender.get_masterTableView().selectItem(args.get_item().get_element());

                    }
                    function imgAddCarrier_OnClientClick(sender, args) {
                        var rfvCarrierCode = document.getElementById($find("<%= rtbCarrierCode.ClientID%>").get_id().replace("rtbCarrierCode", "rfvCarrierCode"));
                        var rfvCarrierName = document.getElementById($find("<%= rtbCarrierName.ClientID%>").get_id().replace("rtbCarrierName", "rfvCarrierName"));
                        $find("<%= rtbCarrierCode.ClientID %>").enable();
                        ValidatorEnable(rfvCarrierCode, false);
                        ValidatorEnable(rfvCarrierName, false);
                        $find("<%= rwCarriers.ClientID %>").show();
                        $find("<%= rwCarriers.ClientID %>").set_title("Add Carrier");
                        $find("<%= rwCarriers.ClientID %>").set_height(document.getElementById("<%= tblCarriersGrid.ClientID %>").clientHeight + 60);
                        $find("<%= rtbCarrierCode.ClientID %>").focus();
                        mode = "INSERT";
                        return false;
                    }
                    function lnkCarriersShowFilter_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgCarriers.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgCarriers.ClientID%>").get_element(), "lnkCarriersClearFilter").style.display = "";
                        }
                        else {
                            $find("<%= rgCarriers.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgCarriers.ClientID%>").get_element(), "lnkCarriersClearFilter").style.display = "none";
                            ClearCarriers();
                        }
                        return false;
                    }
                    function lnkCarriersClearFilter_OnClientClick(sender, args) {
                        ClearCarriers();
                        return false;

                    }
                    function ClearCarriers() {
                        var rgCarriers = $find("<%= rgCarriers.ClientID%>");
                        var filterRow = $telerik.$(rgCarriers.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "wf_carr_code").value = "";
                        $telerik.findElement(filterRow[0], "wf_carr_name").value = "";
                        rgCarriers.get_masterTableView().get_filterExpressions().clear();
                        BindCarriers();

                    }
                    function imgCarriersRefresh_OnClientClick(sender, args) {
                        BindCarriers();
                        return false;
                    }

                    function rwCarriers_OnClientClose(sender, args) {
                        mode = "";
                        $find("<%= rtbCarrierCode.ClientID %>").set_value("");
                        $find("<%= rtbCarrierName.ClientID %>").set_value("");
                        return false;
                    }
                    function rbCarriersSave_OnClientClicked(sender, args) {
                        var Wf_carr_id = "";
                        var rfvCarrierCode = document.getElementById($find("<%= rtbCarrierCode.ClientID%>").get_id().replace("rtbCarrierCode", "rfvCarrierCode"));
                        var rfvCarrierName = document.getElementById($find("<%= rtbCarrierName.ClientID%>").get_id().replace("rtbCarrierName", "rfvCarrierName"));
                        if ($find("<%= rtbCarrierCode.ClientID %>").get_value() == "" || $find("<%= rtbCarrierName.ClientID %>").get_value() == "") {
                            ValidatorEnable(rfvCarrierCode, true);
                            ValidatorEnable(rfvCarrierName, true);
                            return false;
                        }

                        else {
                            ValidatorEnable(rfvCarrierCode, false);
                            ValidatorEnable(rfvCarrierName, false);
                            $find("<%= ralpCarriers.ClientID %>").show("<%= tblCarriersGrid.ClientID %>");
                            if (mode != "INSERT") {
                                Wf_carr_id = $find("<%=rgCarriers.ClientID %>").get_masterTableView().get_selectedItems(0)[0].get_dataItem().wf_carr_id;
                            }
                            PageMethods.CarriersSave(mode, $find("<%= rtbCarrierCode.ClientID %>").get_value().trim(), $find("<%= rtbCarrierName.ClientID %>").get_value().trim(), Wf_carr_id, CarriersSaveSuccess, CarriersSaveFailure);
                        }
                    }
                    function rbCarriersCancel_OnClientClicked(sender, args) {
                        document.getElementById("<%= hfCarrierId.ClientID %>").value = "";
                        $find("<%= rwCarriers.ClientID %>").close();

                    }
                    function CarriersSaveSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            $find("<%= ralpCarriers.ClientID%>").hide("<%= tblCarriersGrid.ClientID%>");
                            if (mode != "DELETE")
                                document.getElementById("<%= hfCarrierId.ClientID %>").value = result.split("|")[1];
                            else
                                document.getElementById("<%= hfCarrierId.ClientID %>").value = "";

                            $find("<%= rwCarriers.ClientID %>").close();
                            BindCarriers();
                        }
                        else {
                            if (result.split("|")[1] == "CARRIER_EXISTS") {
                                alert(" Carrier already exists. ");
                            }
                            else if (result.split("|")[1] == "CANNOT_DELETE_CARRIER") {
                                alert(" Carrier cannot be deleted since it is assigned.");
                            }
                            else {
                                alert(result.split("|")[1]);
                            }

                            $find("<%= rtbCarrierCode.ClientID %>").focus();
                            $find("<%= ralpCarriers.ClientID%>").hide("<%= tblCarriersGrid.ClientID%>");
                            return false;
                        }
                    }

                    function CarriersSaveFailure(result) {
                        $find("<%= ralpCarriers.ClientID%>").hide("<%= tblCarriersGrid.ClientID%>");
                        $find("<%= rwCarriers.ClientID %>").close();
                        alert(result.get_message());
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tbCarriers" runat="server">
                <tr>
                    <td valign="top">
                        <telerik:RadGrid ID="rgCarriers" runat="server" AutoGenerateColumns="false" AllowSorting="true"
                            AllowFilteringByColumn="true" PageSize="50" AllowPaging="true" GridLines="None" Width="500px" PagerStyle-AlwaysVisible="true">
                            <ClientSettings>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgCarriers_OnGridCreated" OnCommand="rgCarriers_OnCommand"
                                    OnRowDataBound="rgCarriers_OnRowDataBound" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                ClientDataKeyNames="wf_carr_code,wf_carr_name,wf_carr_id">
                                <NoRecordsTemplate>
                                    No records to display
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table id="tblCmdItmCarriers" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px" valign="top">
                                                <asp:ImageButton ID="imgAddCarrier" runat="server" ToolTip="Add Carrier" ImageUrl="~/Picture/AddRecord.gif"
                                                    OnClientClick="return imgAddCarrier_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap" valign="top">
                                                <asp:LinkButton ID="lnkAddCarrier" runat="server" Text="Add Carrier" OnClientClick="return imgAddCarrier_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                <asp:LinkButton ID="lnkCarriersClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkCarriersClearFilter_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                <asp:LinkButton ID="lnkCarriersShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                    OnClientClick="return lnkCarriersShowFilter_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                <asp:ImageButton ID="imgCarriersRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                    OnClientClick="return imgCarriersRefresh_OnClientClick(this);" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="AddEditCmdClmn">
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridBoundColumn DataField="wf_carr_code" FilterControlAltText="Filter wf_carr_code column"
                                        FilterControlWidth="75%" CurrentFilterFunction="StartsWith" HeaderText=" Code"
                                        SortExpression="wf_carr_code" UniqueName="wf_carr_code" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            Wrap="False" />
                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="wf_carr_name" FilterControlAltText="Filter wf_carr_name column"
                                        FilterControlWidth="75%" CurrentFilterFunction="StartsWith" HeaderText="Name"
                                        SortExpression="wf_carr_name" UniqueName="wf_carr_name" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            Wrap="False" />
                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="True" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                        UniqueName="Delete">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <asp:HiddenField ID="hfCarrierId" runat="server" />
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwCarriers" runat="server" Modal="true" VisibleStatusbar="false"
                Behaviors="move,close" Width="640px" KeepInScreenBounds="true" OnClientClose="rwCarriers_OnClientClose">
                <ContentTemplate>
                    <table id="tblCarriersGrid" runat="server">
                        <tr>
                            <td valign="top" style="width: 80px">
                                <asp:Label ID="lblCarrCode" runat="server" Text="Code: ">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 160px">
                                <telerik:RadTextBox ID="rtbCarrierCode" runat="server" Width="150px" Style="text-transform: uppercase"
                                    TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                    MaxLength="10">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblMandCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                            <asp:RequiredFieldValidator ID="rfvCarrierCode" runat="server" Display="Dynamic"
                                ControlToValidate="rtbCarrierCode" ErrorMessage="Please enter Carrier Code" ForeColor="Red"
                                ValidationGroup="vgCarrier"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" style="width: 70px">
                                <asp:Label ID="lblCarrName" runat="server" Text=" Name: " Width="100px">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 260px">
                                <telerik:RadTextBox ID="rtbCarrierName" runat="server" Width="250px" Style="text-transform: uppercase"
                                    TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="40">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblMandName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                            <asp:RequiredFieldValidator ID="rfvCarrierName" runat="server" Display="Dynamic"
                                ControlToValidate="rtbCarrierName" ErrorMessage="Please enter Carrier Name" ForeColor="Red"
                                ValidationGroup="vgCarrier"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4" align="center" valign="top">
                                <telerik:RadButton ID="rbCarriersSave" runat="server" Text="Save" ValidationGroup="vgCarrier"
                                    text-align="center" AutoPostBack="false" TabIndex="3" ToolTip="Save" Width="70px"
                                    OnClientClicked="rbCarriersSave_OnClientClicked">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbCarriersCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                    Width="70px" text-align="center" ToolTip="Cancel" TabIndex="4" OnClientClicked="rbCarriersCancel_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </div>
    </form>
</body>
</html>
