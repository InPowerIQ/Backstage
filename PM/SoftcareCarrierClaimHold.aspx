<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SoftcareCarrierClaimHold.aspx.vb"
    Inherits="PM_SoftcareCarrierClaimHold" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />   
</head>
<body>
    <form id="form1" runat="server">
        <telerik:RadScriptManager ID="rsmClaimHold" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <div>
            <telerik:RadAjaxLoadingPanel ID="ralpClaimHold" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramClaimHold" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblClaimHold">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblClaimHold" LoadingPanelID="ralpClaimHold" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblMultiHold">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblMultiHold" LoadingPanelID="ralpClaimHold" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbClaimHold" runat="server">
                <script type="text/javascript" language="javascript">
                    var alertFlag = "YES";
                    var browserWinHeight = "400";
                    var oldGrpSelected = "";
                    function setBackgroundColor(sender) {
                       
                        if ($find("rgClaimHold").get_masterTableView().get_selectedItems().length > 0) {
                            if ($find("rgClaimHold").get_masterTableView().get_selectedItems()[0]._element.getAttribute('isYellow') == "True") {
                                $find("rgClaimHold").get_masterTableView().get_selectedItems()[0]._element.style.cssText = "background: LightYellow !important;";
                            }
                            else {
                                $find("rgClaimHold").get_masterTableView().get_selectedItems()[0]._element.style.cssText = "background: white !important;";
                            }
                            if ($find("rgClaimHold")._editIndexes[0] == undefined) {
                                sender.style.cssText = "background: rgb(204, 229, 255) !important;";
                            }
                            else {
                                $find("rgClaimHold").get_masterTableView().get_dataItems()[$find("rgClaimHold")._editIndexes[0]]._element.style.cssText = "background: rgb(204, 229, 255) !important;";
                            }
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

                    function rgClaimHold_OnGridCreated(sender, args) {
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

                        var otherCtrlHt = 170;
                        var usableHt = browserWinHeight - otherCtrlHt;
                        var decideHt = usableHt * 0.9;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                            $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                            $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                            $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                    // Resize the grid while resizing the window.
                    window.onresize = function () {
                        rgClaimHold_OnGridCreated($find("<%= rgClaimHold.ClientID %>"), '');
                    }


                    function rgMultiHold_OnGridCreated(sender, args) {

                        var scrollArea = $find("<%= rgMultiHold.ClientID %>").GridDataDiv;
                        var provdecidedHt = 300;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgMultiHold.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (provdecidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = provdecidedHt + "px";
                            }
                        }

                    }

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    }

                    function lnkRelease_OnClientClick(sender, SelIndex) {
                        if (document.getElementById("<%= hfViewContext.ClientID %>").value == "View") {
                            $find("<%= rgClaimHold.ClientID %>").clearSelectedItems();
                            $find("<%= rgClaimHold.ClientID %>").get_masterTableView().get_dataItems()[SelIndex].set_selected(true);
                            return false;
                        }

                        $find("<%= rgClaimHold.ClientID %>").clearSelectedItems();
                        $find("<%= rgClaimHold.ClientID %>").get_masterTableView().get_dataItems()[SelIndex].set_selected(true);

                        if (confirm("This operation can not be reversed.  Are you sure you want to Release?") == true) {
                        }
                        else {
                            $find("<%= rgClaimHold.ClientID %>").clearSelectedItems();
                            $find("<%= rgClaimHold.ClientID %>").get_masterTableView().get_dataItems()[SelIndex].set_selected(true);
                            return false;
                        }

                    }


                    function rcbMultiGroup_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            document.getElementById("<%= hfMultiGroupID.ClientID %>").value = "";
                            $find("<%= rtbCarrierName.ClientID%>").set_value("");
                            $find("<%= rtbMemo.ClientID%>").set_value("");
                            $find("<%= rcbApplicationName.clientID %>").clearSelection();
                            $find("<%= rgMultiHold.ClientID %>").get_masterTableView().clearSelectedItems();
                            EmptyCarrierList();
                            return false;
                        }
                    }

                    function rcbApplicationName_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbCarrierName.ClientID%>").set_value("");
                            $find("<%= rtbMemo.ClientID%>").set_value("");
                            $find("<%= rgMultiHold.ClientID %>").get_masterTableView().clearSelectedItems();
                            EmptyCarrierList();
                            return false;
                        }
                    }

                    function rcbApplicationName_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            $find("<%= rtbCarrierName.ClientID%>").set_value("");
                            $find("<%= rtbMemo.ClientID%>").set_value("");
                            $find("<%= rgMultiHold.ClientID %>").get_masterTableView().clearSelectedItems();
                            EmptyCarrierList();
                            return false;
                        }
                    }

                    function rcbMultiGroup_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            document.getElementById("<%= hfMultiGroupID.ClientID %>").value = sender.get_selectedItem().get_value();
                            if (oldGrpSelected != sender.get_selectedItem().get_value()) {
                                $find("<%= rtbCarrierName.ClientID%>").set_value("");
                                $find("<%= rtbMemo.ClientID%>").set_value("");
                                EmptyCarrierList();
                            }
                            oldGrpSelected = sender.get_selectedItem().get_value();
                            sender.get_inputDomElement().focus();
                        }
                    }

                    function rcbMultiGroup_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbMultiGroup_OnClientItemsRequested(sender, args) {

                        if (sender.get_items().get_count() != 0) {
                            if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                                sender.commitChanges();
                            }
                            else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                    sender.get_items().clear();
                                    sender.hideDropDown();
                                    if (alertFlag == "YES") {
                                        alertFlag = "NO";
                                        alert("Problem in getting Groups. Please contact administrator");
                                        return false;
                                    }
                                }
                            }
                        }
                    }

                    function rbMultiHold_OnClientClicking(sender) {
                        document.getElementById("<%= hfMultiGroupID.ClientID %>").value = "";
                        $find("<%= rcbMultiGroup.ClientID %>").clearSelection();
                        $find("<%= rcbMultiGroup.ClientID %>").clearItems();
                        $find("<%= rcbApplicationName.clientID %>").clearSelection();
                        $find("<%= rtbCarrierName.ClientID%>").set_value("");
                        $find("<%= rtbMemo.ClientID%>").set_value("");
                        document.getElementById("<%= hfSelectedCarrierId.ClientID %>").value = "";
                        document.getElementById("<%= hfMultiGroupID.ClientID %>").value = "";
                        $find("<%= rgMultiHold.ClientID %>").get_masterTableView().clearSelectedItems();
                        $find("<%= rwMultiHold.ClientID %>").show();
                        $find("<%= rtbCarrierName.ClientID%>")._textBoxElement.readOnly = false;
                        $find("<%= rbFind.ClientID%>").set_enabled(true);
                        document.getElementById("<%= cbHoldAllCarriers.ClientID %>").checked = false;
                        document.getElementById("<%= lblrfmemo.ClientID %>").style.display = "None";
                        EmptyCarrierList();
                        return false;
                    }

                    function rbMultiInsert_OnClientClicking(sender, args) {
                        var SelectedCarrierID = "";
                        var selectedItemLength = $find("<%= rgMultiHold.ClientID %>").get_masterTableView().get_selectedItems().length;
                        if (selectedItemLength > 0) {
                            SelectedCarrierID = "'" + $find("<%= rgMultiHold.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PM_INS_CAR_ID") + "'";
                            for (var item = 1; item < selectedItemLength; item++) {
                                SelectedCarrierID = SelectedCarrierID + ", '" + $find("<%= rgMultiHold.ClientID %>").get_masterTableView().get_selectedItems()[item].getDataKeyValue("PM_INS_CAR_ID") + "'";
                            }
                        }
                        document.getElementById("<%= hfSelectedCarrierId.ClientID %>").value = SelectedCarrierID;


                        if (document.getElementById("<%= hfMultiGroupID.ClientID %>").value == "") {
                            alert("Please select a Group");
                            args.set_cancel(true);
                            return false;
                        }

                        if ($find("<%= rcbApplicationName.clientID %>").get_value() == "") {
                            alert("Please select Application Name");
                            args.set_cancel(true);
                            return false;
                        }

                        if (document.getElementById("<%= cbHoldAllCarriers.ClientID%>").checked) {
                            if ($find("<%= rtbMemo.ClientID%>").get_value() == "") {
                                alert("Please enter Memo");
                                args.set_cancel(true);
                                return false;
                            }
                        } else {
                            if (document.getElementById("<%= hfSelectedCarrierId.ClientID %>").value == "") {
                                alert("Please select Carrier(s)");
                                args.set_cancel(true);
                                return false;
                            }
                        }
                    }


                    function rbFind_OnClientClicking(sender, args) {
                        if (document.getElementById("<%= hfMultiGroupID.ClientID %>").value == "") {
                            alert("Please select a Group");
                            args.set_cancel(true);
                            return false;
                        }

                        if ($find("<%= rcbApplicationName.ClientID %>").get_value() == "") {
                            alert("Please select Application Name");
                            args.set_cancel(true);
                            return false;
                        }
                        if ($find("<%= rtbCarrierName.ClientID%>").get_value() == "") {
                            alert("Please enter Carrier");
                            args.set_cancel(true);
                            return false;
                        }
                    }

                    function rbFind_OnClientClicked(sender, args) {
                        var carriername = $find("<%= rtbCarrierName.ClientID%>").get_value();
                        BindCarrier(carriername);
                    }

                    function TextBoxKeyPress(sender, event) {
                        if (event.keyCode == 13 || event.keyCode == 10) {
                            if (sender.value != "") {
                                BindCarrier(sender.value);
                                sender.focus();
                                return false;
                            }
                            else {
                                EmptyCarrierList();
                                sender.focus();
                            }
                        }
                    }

                    function BindCarrier(CarrierName) {
                        if (document.getElementById("<%= hfMultiGroupID.ClientID %>").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                        if ($find("<%= rcbApplicationName.clientID %>").get_value() == "") {
                            alert("Please select Application Name");
                            return false;
                        }

                        if (CarrierName == "") {
                            alert("Please enter Carrier");
                            return false;
                        }
                        $find("<%= ralpClaimHold.ClientID %>").show("<%= rgMultiHold.ClientID %>");
                        var filterCond = "";
                        var masterTableView = $find("<%= rgMultiHold.ClientID %>").get_masterTableView();

                        if (CarrierName != "") {
                            filterCond = CarrierName;

                        }
                        masterTableView.clearSelectedItems();
                        if (filterCond != "") {
                            PageMethods.GetCarrierAddress(masterTableView.get_sortExpressions().toString(), filterCond, document.getElementById("<%= hfMultiGroupID.ClientID %>").value, $find("<%= rcbApplicationName.clientID %>").get_value(), GetCarrierNameListSuccess);
                        }

                        else {
                            EmptyCarrierList();
                            $find("<%= ralpClaimHold.ClientID %>").hide("<%= rgMultiHold.ClientID %>");
                        }
                        return false;
                    }

                    function GetCarrierNameListSuccess(CarrierList) {
                        var rgMultiHold = $find("<%= rgMultiHold.ClientID %>").get_masterTableView();
                        if (CarrierList.length > 0) {
                            if (CarrierList[0].ErrMsg == "SUCCESS") {
                                rgMultiHold.set_dataSource(CarrierList)
                                rgMultiHold.dataBind();
                            }
                            else {
                                alert(CarrierList[0].ErrMsg);
                            }
                        }
                        else {
                            EmptyCarrierList();
                        }
                        rgMultiHold_OnGridCreated($find("<%= rgMultiHold.ClientID %>"), '');
                        $find("<%=rwMultiHold.ClientID %>").show();
                        $find("<%= rwMultiHold.ClientID %>").set_height(document.getElementById("<%= tblMultiHold.ClientID %>").clientHeight + 50);
                        $find("<%= ralpClaimHold.ClientID %>").hide("<%= rgMultiHold.ClientID %>")
                    }

                    function EmptyCarrierList() {
                        $find("<%= rgMultiHold.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                        $find("<%= rgMultiHold.ClientID %>").get_masterTableView().set_dataSource(new Array());
                        $find("<%= rgMultiHold.ClientID %>").get_masterTableView().dataBind();
                        $find("<%= rwMultiHold.ClientID %>").set_height(275);
                        $find("<%= rgMultiHold.ClientID %>").GridDataDiv.style.height = "50px"
                    }

                    function rgMultiHold_OnCommand(sender, args) {
                        var carriername = $find("<%= rtbCarrierName.ClientID%>").get_value();
                        BindCarrier(carriername);
                        args.set_cancel(true);
                    }

                    function rwMultiHold_OnClientShow(sender, args) {
                        rgMultiHold_OnGridCreated($find("<%= rgMultiHold.ClientID %>"), '');
                    }

                    function rbMultiCancel_OnClientClicking(sender, args) {
                        var selectedItemLength = $find("<%= rgMultiHold.ClientID %>").get_masterTableView().get_selectedItems().length;
                        if ((selectedItemLength > 0) || (document.getElementById("<%= hfMultiGroupID.ClientID %>").value != "")) {
                            if (confirm("Are you sure you want to cancel this Changes?") == true) {
                                $find("<%= rcbMultiGroup.ClientID %>").clearSelection();
                                $find("<%= rcbApplicationName.ClientID %>").clearSelection();
                                $find("<%= rtbCarrierName.ClientID%>").set_value("");
                                $find("<%= rtbMemo.ClientID%>").set_value("");
                                document.getElementById("<%= hfMultiGroupID.ClientID %>").value = "";
                                document.getElementById("<%= hfSelectedCarrierId.ClientID %>").value = "";
                                $find("<%= rgMultiHold.ClientID %>").get_masterTableView().clearSelectedItems();
                                EmptyCarrierList();
                            }
                            else {
                                args.set_cancel(true);
                                return false;
                            }
                        }
                    }

                    function rwMultiHold_OnClientBeforeClose(sender, args) {
                        var selectedItemLength = $find("<%= rgMultiHold.ClientID %>").get_masterTableView().get_selectedItems().length;
                        if ((selectedItemLength > 0) || (document.getElementById("<%= hfMultiGroupID.ClientID %>").value != "")) {
                            if (confirm("Are you sure you want to Close?") == true) {
                                $find("<%= rcbMultiGroup.ClientID %>").clearSelection();
                                $find("<%= rcbApplicationName.ClientID %>").clearSelection();
                                $find("<%= rtbCarrierName.ClientID%>").set_value("");
                                $find("<%= rtbMemo.ClientID%>").set_value("");
                                document.getElementById("<%= hfMultiGroupID.ClientID %>").value = "";
                                document.getElementById("<%= hfSelectedCarrierId.ClientID %>").value = "";
                                $find("<%= rgMultiHold.ClientID %>").get_masterTableView().clearSelectedItems();
                                EmptyCarrierList();
                            }
                            else {
                                args.set_cancel(true);
                                return false;
                            }
                        }
                    }

                    function rcbMultiGroup_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_text(sender.get_highlightedItem().get_text());
                            }
                        }
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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

                    function rgClaimHold_OnKeyDown(e) {
                        if (e.keyCode == 119) {
                            rbGetClaimHold.click();
                        }
                    }
                    function cbHoldAllCarriers_onclick() {
                        var rfvMemo = document.getElementById($find("<%= rtbMemo.ClientID%>").get_id().replace("rtbMemo", "rfvMemo"));
                        if (document.getElementById("<%= cbHoldAllCarriers.ClientID %>").checked) {
                            $find("<%= rtbCarrierName.ClientID%>")._textBoxElement.readOnly = true;
                            $find("<%= rbFind.ClientID%>").set_enabled(false);
                            $find("<%= rtbCarrierName.ClientID%>").set_value("");
                            document.getElementById("<%= lblrfmemo.ClientID %>").style.display = "";
                            EmptyCarrierList();

                        }
                        else {
                            $find("<%= rtbCarrierName.ClientID%>")._textBoxElement.readOnly = false;
                            $find("<%= rbFind.ClientID%>").set_enabled(true);
                            document.getElementById("<%= lblrfmemo.ClientID %>").style.display = "None";
                            $find("<%= rtbCarrierName.ClientID%>").get_value();
                            var masterTable = $find("<%= rgMultiHold.ClientID %>").get_masterTableView();
                            masterTable.rebind();
                        }
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblClaimHold" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td>
                        <table width="100%">
                            <tr>
                                <td width="100%">
                                    <telerik:RadButton ID="rbGetClaimHold" runat="server" Text="Get Claim Holds (F8)">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                        <table id="tblHold" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgClaimHold" runat="server" DataSourceID="edsSoftcareClaimHold"
                                        PagerStyle-AlwaysVisible="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                        AllowAutomaticDeletes="True" AllowPaging="True" AllowMultiColumnSorting="true"
                                        AllowAutomaticInserts="True" AllowAutomaticUpdates="false" AllowFilteringByColumn="false"
                                        AllowSorting="True" OnKeyDown="rgClaimHold_OnKeyDown(event);" GroupingSettings-CaseSensitive ="false">
                                        <ValidationSettings ValidationGroup="vgClaimHold" />
                                        <ClientSettings>
                                            <ClientEvents OnGridCreated="rgClaimHold_OnGridCreated" />
                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="4" />
                                            <Selecting AllowRowSelect="true" />                                            
                                        </ClientSettings>
                                        <MasterTableView DataSourceID="edsSoftcareClaimHold" AutoGenerateColumns="False"
                                            PageSize="50" ClientDataKeyNames="PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC,GROUPS.NAME,GRP_ID"
                                            DataKeyNames="EDI_CAR_CLM_HOLD_ID,GRP_ID,PM_INS_CAR_ID, PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC" EditMode="InPlace" AllowMultiColumnSorting="true"
                                            InsertItemPageIndexAction="ShowItemOnCurrentPage" CommandItemDisplay="Top" AllowSorting="true">
                                            <CommandItemSettings AddNewRecordText="Add Hold " RefreshText="" />
                                            <CommandItemTemplate>
                                                <table width="100%">
                                                    <tr>
                                                        <td style="width: 20px;">
                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                OnClientClick="return rbMultiHold_OnClientClicking(this);" ToolTip="Add Hold" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lnkMultiHold" runat="server" Text="Add Hold" OnClientClick="return rbMultiHold_OnClientClicking(this);"
                                                                SkinID="NoBold"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="10px" valign="top" style="white-space: nowrap; height: 12px">
                                                            <asp:CheckBox ID="cbShowAll" runat="server" AutoPostBack="true" OnCheckedChanged="cbShowAll_CheckedChanged" />
                                                        </td>
                                                        <td align="left" width="40px" style="white-space: nowrap;">
                                                            <asp:Label ID="lblShowAll" runat="server" Text="Show All?" SkinID="NoBold"></asp:Label>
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
                                                <telerik:GridTemplateColumn DataField="GROUPS.NAME" FilterControlAltText="Filter GROUPS.NAME column"
                                                    DataType="System.String" HeaderText="Group Name" SortExpression="GROUPS.NAME"
                                                    UniqueName="GROUPS.NAME" AllowFiltering="true" FilterControlWidth="85%" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="false">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblGroupName" runat="server" SkinID="NoBold" Text='<%# Eval("GROUPS.NAME") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                        Width="210px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="210px" Wrap="true" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC"
                                                    FilterControlAltText="Filter PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC column"
                                                    DataType="System.String" HeaderText="Carrier Name (If BCBS, select Local)" SortExpression="PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC"
                                                    UniqueName="PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC" AllowFiltering="true"
                                                    FilterControlWidth="85%" AutoPostBackOnFilter="false">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblCarrierName" runat="server" SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="280px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="280px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PM_INSURANCE_CARRIERS.EMCID" FilterControlAltText="Filter PM_INSURANCE_CARRIERS.EMCID column"
                                                    HeaderText="Payer ID" SortExpression="PM_INSURANCE_CARRIERS.EMCID" UniqueName="PM_INSURANCE_CARRIERS.EMCID"
                                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPayerIDIT" runat="server" SkinID="NoBold" Text='<%# Eval("PM_INSURANCE_CARRIERS.EMCID") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="100px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PM_INSURANCE_CARRIERS.ID_PAYER" FilterControlAltText="Filter PM_INSURANCE_CARRIERS.ID_PAYER column"
                                                    HeaderText="ID Payer" SortExpression="PM_INSURANCE_CARRIERS.ID_PAYER" UniqueName="PM_INSURANCE_CARRIERS.ID_PAYER"
                                                    FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false" DataType="System.Int64">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblIDPayer" runat="server" SkinID="NoBold" Text='<%# Eval("PM_INSURANCE_CARRIERS.ID_PAYER") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="90px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ClaimHoldEditCmdClmn">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO Column"
                                                    HeaderText="Memo" SortExpression="MEMO" AllowFiltering="true" AutoPostBackOnFilter="false"
                                                    FilterControlWidth="80%" AllowSorting="true" CurrentFilterFunction="StartsWith"
                                                    UniqueName="MEMO">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbMemoE" runat="server" Width="90%" MaxLength="4000" Text='<%# Bind("MEMO") %>'
                                                            TabIndex="1" TextMode="MultiLine" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("MEMO") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="350px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="APPLICATION_NAME" FilterControlAltText="Filter APPLICATION_NAME column"
                                                    HeaderText="Application Name" SortExpression="APPLICATION_NAME" UniqueName="APPLICATION_NAME"
                                                    AllowFiltering="True" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="false" AllowSorting="true">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbFApplicationName" runat="server" Width="97%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("APPLICATION_NAME").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbFApplicationName_OnClientSelectedIndexChanged"
                                                            OnClientKeyPressing="rcbMultiGroup_OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                            ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="No Filter" Value="NoFilter" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="ALL" Value="ALL" />
                                                                <telerik:RadComboBoxItem runat="server" Text="ATHLETIC" Value="ATHLETIC" />
                                                                <telerik:RadComboBoxItem runat="server" Text="HEALTH" Value="HEALTH" />
                                                                <telerik:RadComboBoxItem runat="server" Text="COUNSEL" Value="COUNSEL" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbApplicationNameF" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbFApplicationName_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "NoFilter")
                                                                        tableView.filter("APPLICATION_NAME", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("APPLICATION_NAME", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblApplicationName" runat="server" SkinID="NoBold" Text='<%# Eval("APPLICATION_NAME") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="CREATION_DATE" FilterControlAltText="Filter CREATION_DATE column"
                                                    HeaderText="Creation Date" SortExpression="CREATION_DATE" UniqueName="CREATION_DATE"
                                                    AllowFiltering="True" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                                    AutoPostBackOnFilter="false" AllowSorting="true">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblCreationDate" runat="server" SkinID="NoBold" Text='<%# Bind("CREATION_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="100px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="CREATED_BY" FilterControlAltText="Filter CREATED_BY column"
                                                    HeaderText="Created By" SortExpression="CREATED_BY" UniqueName="CREATED_BY" AllowFiltering="True"
                                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false"
                                                    AllowSorting="true">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblCreatedBy" runat="server" SkinID="NoBold" Text='<%# Eval("CREATED_BY") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="110px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="HOLD_FLAG" HeaderText="" UniqueName="HOLD_FLAG"
                                                    FilterControlAltText="Filter HOLD_FLAG column" AllowFiltering="True" FilterControlWidth="70%"
                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbHoldFlag" runat="server" Width="90%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("HOLD_FLAG").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbHoldFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="rcbMultiGroup_OnClientKeyPressing"
                                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text='<%# IIF(Request("Context") = "View", "On Hold", "Release") %>'
                                                                    Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Released" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbHoldFlag" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbHoldFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("HOLD_FLAG", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("HOLD_FLAG", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblRealseEdit" runat="server" SkinID="NoBold" Text="Release" Visible='<%# If(Eval("HOLD_FLAG") Is DBNull.Value, "True",IIF(Eval("HOLD_FLAG")="Y","True","False")) %>'></asp:Label>
                                                        <asp:Label ID="lblReleasedEdit" ib="lblRelease" Text="Released" SkinID="NoBold" runat="server"
                                                            Visible='<%# If(Eval("HOLD_FLAG") Is DBNull.Value, "False",IIF(Eval("HOLD_FLAG")="Y","False","True")) %>'>
                                                        </asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:LinkButton ID="lnkRelease" CommandName="Release" runat="server" ForeColor="#0000ff"
                                                            Text="Release" Visible='<%# If(Eval("HOLD_FLAG") Is DBNull.Value, "True",IIF(Eval("HOLD_FLAG")="Y","True","False")) %>'>
                                                        </asp:LinkButton>
                                                        <asp:Label ID="lblReleased" ib="lblRelease" Text="Released" SkinID="NoBold" runat="server"
                                                            Visible='<%# If(Eval("HOLD_FLAG") Is DBNull.Value, "False",IIF(Eval("HOLD_FLAG")="Y","False","True")) %>'>
                                                        </asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="100px"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="True" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="LAST_UPDATE_DATE" FilterControlAltText="Filter LAST_UPDATE_DATE column"
                                                    HeaderText="Released Date" SortExpression="HOLD_FLAG,LAST_UPDATE_DATE" UniqueName="LAST_UPDATE_DATE"
                                                    AllowFiltering="True" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                                    DataType="System.DateTime" AutoPostBackOnFilter="false" AllowSorting="true">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblLastUpdatedATE" runat="server" SkinID="NoBold" Text='<%# If(Eval("HOLD_FLAG") Is DBNull.Value, "",IIF(Eval("HOLD_FLAG")="N",Eval("LAST_UPDATE_DATE","{0:MM-dd-yyyy}"),"")) %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="130px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="LAST_UPDATED_BY" FilterControlAltText="Filter LAST_UPDATED_BY column"
                                                    HeaderText="Released By" SortExpression="HOLD_FLAG,LAST_UPDATED_BY" UniqueName="LAST_UPDATED_BY"
                                                    AllowFiltering="True" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="false" AllowSorting="true">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblLastUpdatedBy" runat="server" SkinID="NoBold" Text='<%# If(Eval("HOLD_FLAG") Is DBNull.Value, "",IIF(Eval("HOLD_FLAG")="N",Eval("LAST_UPDATED_BY"),"")) %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="130px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PM_INSURANCE_CARRIERS.ADDRESS_1" FilterControlAltText="Filter PM_INSURANCE_CARRIERS.ADDRESS_1 column"
                                                    HeaderText="Address 1" SortExpression="PM_INSURANCE_CARRIERS.ADDRESS_1" UniqueName="PM_INSURANCE_CARRIERS.ADDRESS_1"
                                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblHAddress1IT" runat="server" SkinID="NoBold" Text='<%# Eval("PM_INSURANCE_CARRIERS.ADDRESS_1") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="300px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                </telerik:GridTemplateColumn>
                                                 <telerik:GridTemplateColumn DataField="PM_INSURANCE_CARRIERS.ADDRESS_2" FilterControlAltText="Filter PM_INSURANCE_CARRIERS.ADDRESS_2 column"
                                                    HeaderText="Address 2" SortExpression="PM_INSURANCE_CARRIERS.ADDRESS_2" UniqueName="PM_INSURANCE_CARRIERS.ADDRESS_2"
                                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblAddress2IT" runat="server" SkinID="NoBold" Text='<%# Eval("PM_INSURANCE_CARRIERS.ADDRESS_2") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="300px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PM_INSURANCE_CARRIERS.CITY" FilterControlAltText="Filter PM_INSURANCE_CARRIERS.CITY column"
                                                    HeaderText="City" SortExpression="PM_INSURANCE_CARRIERS.CITY" UniqueName="PM_INSURANCE_CARRIERS.CITY"
                                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblCityIT" runat="server" SkinID="NoBold" Text='<%# Eval("PM_INSURANCE_CARRIERS.CITY") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="150px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PM_INSURANCE_CARRIERS.ADDR_STATE" FilterControlAltText="Filter PM_INSURANCE_CARRIERS.ADDR_STATE column"
                                                    HeaderText="State" SortExpression="PM_INSURANCE_CARRIERS.ADDR_STATE" UniqueName="PM_INSURANCE_CARRIERS.ADDR_STATE"
                                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblStateIT" runat="server" SkinID="NoBold" Text='<%# Eval("PM_INSURANCE_CARRIERS.ADDR_STATE") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="80px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PM_INSURANCE_CARRIERS.ZIP" FilterControlAltText="Filter PM_INSURANCE_CARRIERS.ZIP column"
                                                    HeaderText="Zip" SortExpression="PM_INSURANCE_CARRIERS.ZIP" UniqueName="PM_INSURANCE_CARRIERS.ZIP"
                                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblZIPIT" runat="server" SkinID="NoBold" Text='<%# Eval("PM_INSURANCE_CARRIERS.ZIP") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="100px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Visible="false"
                                                    UniqueName="ClaimHoldDelCmdClmn">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:EntityDataSource ID="edsSoftcareClaimHold" runat="server" ConnectionString="name=PMSoftcareClaimHoldsEntities"
                                        DefaultContainerName="PMSoftcareClaimHoldsEntities" EnableDelete="True" EnableFlattening="False"
                                        OrderBy="CASE WHEN it.pm_ins_car_id IS NULL THEN 0 ELSE 1 END, it.HOLD_FLAG desc,it.GROUPS.NAME,it.PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC"
                                        Include="PM_INSURANCE_CARRIERS,GROUPS" EnableInsert="True" EnableUpdate="false"
                                        EntitySetName="EDI_CAR_CLM_HOLDS" EntityTypeFilter="EDI_CAR_CLM_HOLDS">
                                        <InsertParameters>
                                            <asp:Parameter Name="HOLD_FLAG" DbType="String" DefaultValue="Y" />
                                        </InsertParameters>
                                        <UpdateParameters>
                                            <asp:Parameter Name="HOLD_FLAG" DbType="String" />
                                        </UpdateParameters>
                                    </asp:EntityDataSource>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:HiddenField ID="hfSelectedCarrierId" runat="server" />
                                    <asp:HiddenField ID="hfMultiGroupID" runat="server" />
                                    <asp:HiddenField ID="hfViewContext" runat="server" />
                                </td>
                            </tr>
                        </table>
                        <table id="tblMultiClaimHold" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadWindow ID="rwMultiHold" runat="server" Title="Add Hold" VisibleOnPageLoad="false"
                                        OnClientBeforeShow="rwMultiHold_OnClientShow" Height="800px" AutoSize="true"
                                        OnClientBeforeClose="rwMultiHold_OnClientBeforeClose" Behaviors="Close, Move"
                                        Modal="true" VisibleStatusbar="false" Width="1900px" DestroyOnClose="true"
                                        KeepInScreenBounds="true">
                                        <ContentTemplate>
                                            <table id="tblMultiHold" runat="server" width="100%" style="table-layout: fixed;">
                                                <tr>
                                                    <td style="white-space: nowrap;" width="75px" valign="top">
                                                        <asp:Label ID="lblGroupName" runat="server" Text="Group Name"> </asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 350px">
                                                        <telerik:RadComboBox ID="rcbMultiGroup" runat="server" AppendDataBoundItems="true"
                                                            TabIndex="29" EmptyMessage="Select" Filter="StartsWith" OnClientKeyPressing="rcbMultiGroup_OnClientKeyPressing"
                                                            OnClientDropDownClosed="rcbMultiGroup_OnClientDropDownClosed" Width="320px" DropDownWidth="450px"
                                                            EnableLoadOnDemand="true" OnClientItemsRequesting="rcbMultiGroup_OnClientItemsRequesting"
                                                            MarkFirstMatch="true" DataTextField="name" OnClientItemsRequested="rcbMultiGroup_OnClientItemsRequested"
                                                            OnClientSelectedIndexChanged="rcbMultiGroup_SelectedIndexChanged" ChangeTextOnKeyBoardNavigation="true"
                                                            HighlightTemplatedItems="true">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 250px;">
                                                                            <asp:Label ID="lblGroupName" runat="server" Text="Group Name"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 100px;">
                                                                            <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate> 
                                                                                        <table>
                                                                                           <tr>
                                                                                                                                                                                      
                                                                                             
                                                                                                <td align="left" style="width: 250px;" >
                                                                                              #= Text #   
                                                                                             </td>
                                                                                              <td valign="top" align="left" style="width: 100px;" >
                                                                                                  #= Attributes.grp_num #  
                                                                                               </td>
                                                                                            </tr>
                                                                                        </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="SoftcareCarrierClaimHold.aspx" Method="GetClaimHoldGroups">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblGrp" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 250px">
                                                        <asp:Label ID="lblApplication" runat="server" Text="Application Name" wrap="true"></asp:Label>
                                                        &nbsp; &nbsp;
                                                    <telerik:RadComboBox ID="rcbApplicationName" MaxLength="10" TabIndex="30" EmptyMessage="Select"
                                                        EnableLoadOnDemand="true" OnClientKeyPressing="rcbMultiGroup_OnClientKeyPressing"
                                                        OnClientSelectedIndexChanged="rcbApplicationName_OnClientSelectedIndexChanged"
                                                        OnClientDropDownClosed="rcbApplicationName_OnClientDropDownClosed" Filter="StartsWith"
                                                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" runat="server" Width="100px">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="ALL" Value="ALL" />
                                                            <telerik:RadComboBoxItem runat="server" Text="ATHLETIC" Value="ATHLETIC" />
                                                            <telerik:RadComboBoxItem runat="server" Text="HEALTH" Value="HEALTH" />
                                                            <telerik:RadComboBoxItem runat="server" Text="COUNSEL" Value="COUNSEL" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                        <asp:Label ID="lblrfApplicationName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:CheckBox ID="cbHoldAllCarriers" runat="server" Style="vertical-align: top" Checked="false" onclick="return cbHoldAllCarriers_onclick(this)" TabIndex="31" />
                                                        <asp:Label ID="lblHoldAllCarriers" runat="server" Text="Hold ALL Carriers?" wrap="true" Style="vertical-align: middle" ></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblCarrierName" runat="server" Text="Carrier Name (If BCBS, select Local)"> </asp:Label>
                                                        &nbsp; &nbsp;
                                                    <telerik:RadTextBox ID="rtbCarrierName" runat="server" Width="400px" Wrap="false"
                                                        TabIndex="32" onkeydown="return TextBoxKeyPress(this, event);">
                                                    </telerik:RadTextBox>
                                                        <asp:Label ID="lblcarrier" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        &nbsp; &nbsp;
                                                    <telerik:RadButton ID="rbFind" runat="server" OnClientClicking="rbFind_OnClientClicking" OnClientClicked="rbFind_OnClientClicked"
                                                        TabIndex="32" AutoPostBack="false" Text="Find"
                                                        Wrap="false">
                                                    </telerik:RadButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td colspan="2">
                                                        <telerik:RadGrid ID="rgMultiHold" runat="server" AllowSorting="false" AllowPaging="false"
                                                            ResolvedRenderMode="Classic" Width="850px" Font-Size="8pt" PageSize="100" GroupPanelPosition="Top"
                                                            AllowMultiRowSelection="true">
                                                            <ClientSettings Scrolling-AllowScroll="true" ClientEvents-OnGridCreated="rgMultiHold_OnGridCreated"
                                                                ClientEvents-OnCommand="rgMultiHold_OnCommand" Selecting-AllowRowSelect="true"
                                                                Scrolling-UseStaticHeaders="true">
                                                            </ClientSettings>
                                                            <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                                ClientDataKeyNames="PM_INS_CAR_ID" AllowMultiColumnSorting="true" CommandItemDisplay="None">
                                                                <NoRecordsTemplate>
                                                                    <center>
                                                                        No selected Carrier list to display.</center>
                                                                </NoRecordsTemplate>
                                                                <Columns>
                                                                    <telerik:GridClientSelectColumn>
                                                                        <HeaderStyle HorizontalAlign="center" Width="25px" />
                                                                        <ItemStyle HorizontalAlign="Center" Width="25px" />
                                                                    </telerik:GridClientSelectColumn>
                                                                    <telerik:GridBoundColumn HeaderText="" DataField="PM_INS_CAR_ID" Display="false"
                                                                        SortExpression="PM_INS_CAR_ID" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                        ItemStyle-Wrap="false">
                                                                        <HeaderStyle Width="0px" Font-Bold="true" Wrap="false" />
                                                                        <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Carrier Name (If BCBS, select Local)" DataField="VIVATURE_PAYER_DESC"
                                                                        SortExpression="VIVATURE_PAYER_DESC" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                        ItemStyle-Wrap="false">
                                                                        <HeaderStyle Width="200px" Font-Bold="true" Wrap="false" />
                                                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Payer ID" DataField="EMCID" SortExpression="EMCID"
                                                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                                                        <HeaderStyle Width="50px" Font-Bold="true" Wrap="false" />
                                                                        <ItemStyle Width="50px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                    </telerik:GridBoundColumn>
                                                                     <telerik:GridBoundColumn HeaderText="ID Payer" DataField="ID_PAYER" SortExpression="ID_PAYER"
                                                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                                                        <HeaderStyle Width="80px" Font-Bold="true" Wrap="false" />
                                                                        <ItemStyle Width="80px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Address 1" DataField="ADDRESS_1" SortExpression="ADDRESS_1"
                                                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                                                        <HeaderStyle Width="80px" Font-Bold="true" Wrap="false" />
                                                                        <ItemStyle Width="80px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Address 2" DataField="ADDRESS_2" SortExpression="ADDRESS_2"
                                                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                                                        <HeaderStyle Width="80px" Font-Bold="true" Wrap="false" />
                                                                        <ItemStyle Width="80px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="City" DataField="CITY" SortExpression="CITY"
                                                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                                                        <HeaderStyle Width="50px" Font-Bold="true" Wrap="false" />
                                                                        <ItemStyle Width="50px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="State" DataField="ADDR_STATE" SortExpression="ADDR_STATE"
                                                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                                                        <HeaderStyle Width="30px" Font-Bold="true" Wrap="false" />
                                                                        <ItemStyle Width="30px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Zip" DataField="ZIP" SortExpression="ZIP" HeaderStyle-Font-Bold="true"
                                                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                                                        <HeaderStyle Width="50px" Font-Bold="true" Wrap="false" />
                                                                        <ItemStyle Width="50px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="white-space: nowrap;" width="75px" valign="top">
                                                        <asp:Label ID="lblmemo" runat="server" Text="Memo"> </asp:Label>
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <telerik:RadTextBox ID="rtbMemo" runat="server" Width="700px" TextMode="MultiLine"
                                                            TabIndex="33" MaxLength="4000">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfmemo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td colspan="3" align="center">
                                                        <telerik:RadButton ID="rbMultiInsert" runat="server" Text="Save" AutoPostBack="true" Width="100px"
                                                            ValidationGroup="vgMultiClaimHold" TabIndex="34" ToolTip=" Save " OnClientClicking="rbMultiInsert_OnClientClicking"
                                                            BorderColor="Black">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbMultiCancel" runat="server" Text="Cancel" AutoPostBack="True" Width="100px"
                                                            TabIndex="35" ToolTip="Cancel" OnClientClicking="rbMultiCancel_OnClientClicking"
                                                            BorderColor="Black">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ContentTemplate>
                                    </telerik:RadWindow>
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
