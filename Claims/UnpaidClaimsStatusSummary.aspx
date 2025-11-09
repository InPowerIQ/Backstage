<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UnpaidClaimsStatusSummary.aspx.vb"
    Inherits="Claims_UnpaidClaimsStatusSummary" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formUnpaidClaims" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmUnpaidClaims" runat="server" EnablePageMethods="true"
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
        <telerik:RadAjaxLoadingPanel ID="ralpUnpaidClaims" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramUnpaidClaims" runat="server">
            <ClientEvents OnRequestStart="onRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblUnpaidClaimsStatus">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblUnpaidClaimsStatus" LoadingPanelID="ralpUnpaidClaims" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbUnpaidClaims" runat="server">
            <script type="text/javascript" language="javascript">

                var claimStatusAjax = "";

                var ClaimType = "";
                var OrgUsrId = "";
                var claimStatusId = "";
                var completeFlag = "";
                var SlotNumber = "";
                var ColumnName = "";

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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function onRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("rbAgingReport") >= 0) || (args.get_eventTarget().indexOf("rbPrintDetails") >= 0)) {
                        args.set_enableAjax(false);
                        IsAjax = true;
                    }
                }

                function rcbUser_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbUser_OnClientItemsRequested(sender, args) {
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

                function rcbUser_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var LastName = args.get_item().get_attributes().getAttribute("last_name");
                        var FirstName = args.get_item().get_attributes().getAttribute("first_name");
                        var userFormattedName = LastName + ", " + FirstName;
                        $find("<%= rtbName.ClientID %>").set_value(userFormattedName);
                    }
                }

                function rcbUser_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbName.ClientID %>").set_value("ALL USERS");
                        sender.clearSelection();
                    }
                }

                function rbGetSummary_OnClientClicking(sender, args) {
                    $find("<%= rtbCurntStatus.ClientID %>").set_value("");
                    $find("<%= rtbComp.ClientID %>").set_value("Yes");
                    $find("<%= rtbAgingSlot.ClientID %>").set_value("");
                    document.getElementById("<%= hfClmStatusId.ClientID %>").value = "";
                    document.getElementById("<%= hfCompleteFlag.ClientID %>").value = "";
                    document.getElementById("<%= hfSlotNumber.ClientID %>").value = "";
                    document.getElementById("<%= hfColumnName.ClientID %>").value = "";
                    document.getElementById("<%= hfClmCount.ClientID %>").value = "";
                }

                function rgClaimStatus_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (110 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (140 * 0.67) + "px";
                    }
                }

                function rtbSlot1_onclick(sender, args) {
                    claimStatusAjax = "<%= tblUnpaidClaimsStatus.ClientID  %>";
                    $find("<%= ralpUnpaidClaims.ClientID %>").show(claimStatusAjax);

                    ClaimType = $find("<%= rcbFor.ClientID %>").get_value();
                    OrgUsrId = $find("<%= rcbUser.ClientID %>").get_value();
                    var rowIndex = sender.parentElement.parentElement.parentElement.rowIndex - 1;
                    document.getElementById("<%= hfClmCount.ClientID %>").value = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("slot1");
                    claimStatusId = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("clm_sta_id");
                    var clmStatusCode = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("clm_sta_code");
                    completeFlag = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("complete_flag");
                    SlotNumber = 1;
                    ColumnName = "Slot";
                    PageMethods.getClaimUser($find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_pageSize(), ClaimType, OrgUsrId, SlotNumber, claimStatusId, completeFlag, ColumnName, function GetClaimUserSuccess(UserList) {
                        var rgClaimUser = $find("<%= rgClaimUser.ClientID %>").get_masterTableView();
                        if (UserList.length > 0) {
                            if (UserList[0].ErrMsg == "SUCCESS") {
                                rgClaimUser.set_virtualItemCount(UserList[0].RowCount);
                                rgClaimUser.set_dataSource(UserList);
                                rgClaimUser.dataBind();
                                rgClaimUser_OnGridCreated($find("<%= rgClaimUser.ClientID %>"), '');
                            }
                            else {
                                alert(UserList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyClaimUserGrid();
                            $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                            claimStatusAjax = "";
                        }
                        $find("<%= rtbCurntStatus.ClientID %>").set_value(clmStatusCode);
                        if (completeFlag == "Y") {
                            $find("<%= rtbComp.ClientID %>").set_value("Yes");
                        }
                        else {
                            $find("<%= rtbComp.ClientID %>").set_value("No");
                        }
                        $find("<%= rtbAgingSlot.ClientID %>").set_value(">45 Days");
                        document.getElementById("<%= hfClmStatusId.ClientID %>").value = claimStatusId;
                        document.getElementById("<%= hfCompleteFlag.ClientID %>").value = completeFlag;
                        document.getElementById("<%= hfSlotNumber.ClientID %>").value = SlotNumber;
                        document.getElementById("<%= hfColumnName.ClientID %>").value = ColumnName;
                        $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                    }, function GetClaimUserFailure(result) {
                        alert(result.get_message());
                    });
                }

                function rtbSlot2_onclick(sender, args) {
                    claimStatusAjax = "<%= tblUnpaidClaimsStatus.ClientID  %>";
                    $find("<%= ralpUnpaidClaims.ClientID %>").show(claimStatusAjax);

                    ClaimType = $find("<%= rcbFor.ClientID %>").get_value();
                    OrgUsrId = $find("<%= rcbUser.ClientID %>").get_value();
                    var rowIndex = sender.parentElement.parentElement.parentElement.rowIndex - 1;
                    document.getElementById("<%= hfClmCount.ClientID %>").value = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("slot2");
                    claimStatusId = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("clm_sta_id");
                    var clmStatusCode = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("clm_sta_code");
                    completeFlag = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("complete_flag");
                    SlotNumber = 2;
                    ColumnName = "Slot";
                    PageMethods.getClaimUser($find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_pageSize(), ClaimType, OrgUsrId, SlotNumber, claimStatusId, completeFlag, ColumnName, function GetClaimUserSuccess(UserList) {
                        var rgClaimUser = $find("<%= rgClaimUser.ClientID %>").get_masterTableView();
                        if (UserList.length > 0) {
                            if (UserList[0].ErrMsg == "SUCCESS") {
                                rgClaimUser.set_virtualItemCount(UserList[0].RowCount);
                                rgClaimUser.set_dataSource(UserList);
                                rgClaimUser.dataBind();
                                rgClaimUser_OnGridCreated($find("<%= rgClaimUser.ClientID %>"), '');
                            }
                            else {
                                alert(UserList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyClaimUserGrid();
                            $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                            claimStatusAjax = "";
                        }
                        $find("<%= rtbCurntStatus.ClientID %>").set_value(clmStatusCode);
                        if (completeFlag == "Y") {
                            $find("<%= rtbComp.ClientID %>").set_value("Yes");
                        }
                        else {
                            $find("<%= rtbComp.ClientID %>").set_value("No");
                        }
                        $find("<%= rtbAgingSlot.ClientID %>").set_value("31-45 Days");
                        document.getElementById("<%= hfClmStatusId.ClientID %>").value = claimStatusId;
                        document.getElementById("<%= hfCompleteFlag.ClientID %>").value = completeFlag;
                        document.getElementById("<%= hfSlotNumber.ClientID %>").value = SlotNumber;
                        document.getElementById("<%= hfColumnName.ClientID %>").value = ColumnName;
                        $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                    }, function GetClaimUserFailure(result) {
                        alert(result.get_message());
                    });
                }

                function rtbSlot3_onclick(sender, args) {
                    claimStatusAjax = "<%= tblUnpaidClaimsStatus.ClientID  %>";
                    $find("<%= ralpUnpaidClaims.ClientID %>").show(claimStatusAjax);

                    ClaimType = $find("<%= rcbFor.ClientID %>").get_value();
                    OrgUsrId = $find("<%= rcbUser.ClientID %>").get_value();
                    var rowIndex = sender.parentElement.parentElement.parentElement.rowIndex - 1;
                    document.getElementById("<%= hfClmCount.ClientID %>").value = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("slot3");
                    claimStatusId = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("clm_sta_id");
                    var clmStatusCode = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("clm_sta_code");
                    completeFlag = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("complete_flag");
                    SlotNumber = 3;
                    ColumnName = "Slot";
                    PageMethods.getClaimUser($find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_pageSize(), ClaimType, OrgUsrId, SlotNumber, claimStatusId, completeFlag, ColumnName, function GetClaimUserSuccess(UserList) {
                        var rgClaimUser = $find("<%= rgClaimUser.ClientID %>").get_masterTableView();
                        if (UserList.length > 0) {
                            if (UserList[0].ErrMsg == "SUCCESS") {
                                rgClaimUser.set_virtualItemCount(UserList[0].RowCount);
                                rgClaimUser.set_dataSource(UserList);
                                rgClaimUser.dataBind();
                                rgClaimUser_OnGridCreated($find("<%= rgClaimUser.ClientID %>"), '');
                            }
                            else {
                                alert(UserList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyClaimUserGrid();
                            $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                            claimStatusAjax = "";
                        }
                        $find("<%= rtbCurntStatus.ClientID %>").set_value(clmStatusCode);
                        if (completeFlag == "Y") {
                            $find("<%= rtbComp.ClientID %>").set_value("Yes");
                        }
                        else {
                            $find("<%= rtbComp.ClientID %>").set_value("No");
                        }
                        $find("<%= rtbAgingSlot.ClientID %>").set_value("21-30 Days");
                        document.getElementById("<%= hfClmStatusId.ClientID %>").value = claimStatusId;
                        document.getElementById("<%= hfCompleteFlag.ClientID %>").value = completeFlag;
                        document.getElementById("<%= hfSlotNumber.ClientID %>").value = SlotNumber;
                        document.getElementById("<%= hfColumnName.ClientID %>").value = ColumnName;
                        $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                    }, function GetClaimUserFailure(result) {
                        alert(result.get_message());
                    });
                }

                function rtbSlot4_onclick(sender, args) {
                    claimStatusAjax = "<%= tblUnpaidClaimsStatus.ClientID  %>";
                    $find("<%= ralpUnpaidClaims.ClientID %>").show(claimStatusAjax);

                    ClaimType = $find("<%= rcbFor.ClientID %>").get_value();
                    OrgUsrId = $find("<%= rcbUser.ClientID %>").get_value();
                    var rowIndex = sender.parentElement.parentElement.parentElement.rowIndex - 1;
                    document.getElementById("<%= hfClmCount.ClientID %>").value = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("slot4");
                    claimStatusId = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("clm_sta_id");
                    var clmStatusCode = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("clm_sta_code");
                    completeFlag = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("complete_flag");
                    SlotNumber = 4;
                    ColumnName = "Slot";
                    PageMethods.getClaimUser($find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_pageSize(), ClaimType, OrgUsrId, SlotNumber, claimStatusId, completeFlag, ColumnName, function GetClaimUserSuccess(UserList) {
                        var rgClaimUser = $find("<%= rgClaimUser.ClientID %>").get_masterTableView();
                        if (UserList.length > 0) {
                            if (UserList[0].ErrMsg == "SUCCESS") {
                                rgClaimUser.set_virtualItemCount(UserList[0].RowCount);
                                rgClaimUser.set_dataSource(UserList);
                                rgClaimUser.dataBind();
                                rgClaimUser_OnGridCreated($find("<%= rgClaimUser.ClientID %>"), '');
                            }
                            else {
                                alert(UserList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyClaimUserGrid();
                            $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                            claimStatusAjax = "";
                        }
                        $find("<%= rtbCurntStatus.ClientID %>").set_value(clmStatusCode);
                        if (completeFlag == "Y") {
                            $find("<%= rtbComp.ClientID %>").set_value("Yes");
                        }
                        else {
                            $find("<%= rtbComp.ClientID %>").set_value("No");
                        }
                        $find("<%= rtbAgingSlot.ClientID %>").set_value("6-20 Days");
                        document.getElementById("<%= hfClmStatusId.ClientID %>").value = claimStatusId;
                        document.getElementById("<%= hfCompleteFlag.ClientID %>").value = completeFlag;
                        document.getElementById("<%= hfSlotNumber.ClientID %>").value = SlotNumber;
                        document.getElementById("<%= hfColumnName.ClientID %>").value = ColumnName;
                        $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                    }, function GetClaimUserFailure(result) {
                        alert(result.get_message());
                    });
                }

                function rtbSlot5_onclick(sender, args) {
                    claimStatusAjax = "<%= tblUnpaidClaimsStatus.ClientID  %>";
                    $find("<%= ralpUnpaidClaims.ClientID %>").show(claimStatusAjax);

                    ClaimType = $find("<%= rcbFor.ClientID %>").get_value();
                    OrgUsrId = $find("<%= rcbUser.ClientID %>").get_value();
                    var rowIndex = sender.parentElement.parentElement.parentElement.rowIndex - 1;
                    document.getElementById("<%= hfClmCount.ClientID %>").value = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("slot5");
                    claimStatusId = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("clm_sta_id");
                    var clmStatusCode = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("clm_sta_code");
                    completeFlag = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("complete_flag");
                    SlotNumber = 5;
                    ColumnName = "Slot";
                    PageMethods.getClaimUser($find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_pageSize(), ClaimType, OrgUsrId, SlotNumber, claimStatusId, completeFlag, ColumnName, function GetClaimUserSuccess(UserList) {
                        var rgClaimUser = $find("<%= rgClaimUser.ClientID %>").get_masterTableView();
                        if (UserList.length > 0) {
                            if (UserList[0].ErrMsg == "SUCCESS") {
                                rgClaimUser.set_virtualItemCount(UserList[0].RowCount);
                                rgClaimUser.set_dataSource(UserList);
                                rgClaimUser.dataBind();
                                rgClaimUser_OnGridCreated($find("<%= rgClaimUser.ClientID %>"), '');
                            }
                            else {
                                alert(UserList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyClaimUserGrid();
                            $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                            claimStatusAjax = "";
                        }
                        $find("<%= rtbCurntStatus.ClientID %>").set_value(clmStatusCode);
                        if (completeFlag == "Y") {
                            $find("<%= rtbComp.ClientID %>").set_value("Yes");
                        }
                        else {
                            $find("<%= rtbComp.ClientID %>").set_value("No");
                        }
                        $find("<%= rtbAgingSlot.ClientID %>").set_value("1-5 Days");
                        document.getElementById("<%= hfClmStatusId.ClientID %>").value = claimStatusId;
                        document.getElementById("<%= hfCompleteFlag.ClientID %>").value = completeFlag;
                        document.getElementById("<%= hfSlotNumber.ClientID %>").value = SlotNumber;
                        document.getElementById("<%= hfColumnName.ClientID %>").value = ColumnName;
                        $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                    }, function GetClaimUserFailure(result) {
                        alert(result.get_message());
                    });
                }

                function rtbTotal_onclick(sender, args) {
                    claimStatusAjax = "<%= tblUnpaidClaimsStatus.ClientID  %>";
                    $find("<%= ralpUnpaidClaims.ClientID %>").show(claimStatusAjax);

                    ClaimType = $find("<%= rcbFor.ClientID %>").get_value();
                    OrgUsrId = $find("<%= rcbUser.ClientID %>").get_value();
                    var rowIndex = sender.parentElement.parentElement.parentElement.rowIndex - 1;
                    document.getElementById("<%= hfClmCount.ClientID %>").value = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("TotalSlot");
                    claimStatusId = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("clm_sta_id");
                    var clmStatusCode = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("clm_sta_code");
                    completeFlag = $find("<%= rgClaimStatus.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("complete_flag");
                    SlotNumber = 6;
                    ColumnName = "Slot";
                    PageMethods.getClaimUser($find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_pageSize(), ClaimType, OrgUsrId, SlotNumber, claimStatusId, completeFlag, ColumnName, function GetClaimUserSuccess(UserList) {
                        var rgClaimUser = $find("<%= rgClaimUser.ClientID %>").get_masterTableView();
                        if (UserList.length > 0) {
                            if (UserList[0].ErrMsg == "SUCCESS") {
                                rgClaimUser.set_virtualItemCount(UserList[0].RowCount);
                                rgClaimUser.set_dataSource(UserList);
                                rgClaimUser.dataBind();
                                rgClaimUser_OnGridCreated($find("<%= rgClaimUser.ClientID %>"), '');
                            }
                            else {
                                alert(UserList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyClaimUserGrid();
                            $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                            claimStatusAjax = "";
                        }
                        $find("<%= rtbCurntStatus.ClientID %>").set_value(clmStatusCode);
                        if (completeFlag == "Y") {
                            $find("<%= rtbComp.ClientID %>").set_value("Yes");
                        }
                        else {
                            $find("<%= rtbComp.ClientID %>").set_value("No");
                        }
                        $find("<%= rtbAgingSlot.ClientID %>").set_value("Total");
                        document.getElementById("<%= hfClmStatusId.ClientID %>").value = claimStatusId;
                        document.getElementById("<%= hfCompleteFlag.ClientID %>").value = completeFlag;
                        document.getElementById("<%= hfSlotNumber.ClientID %>").value = SlotNumber;
                        document.getElementById("<%= hfColumnName.ClientID %>").value = ColumnName;
                        $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                    }, function GetClaimUserFailure(result) {
                        alert(result.get_message());
                    });
                }

                function rtbTotalSlot1_onclick(sender, args) {
                    claimStatusAjax = "<%= tblUnpaidClaimsStatus.ClientID  %>";
                    $find("<%= ralpUnpaidClaims.ClientID %>").show(claimStatusAjax);

                    var rtbTotalSlot1 = $telerik.findControl(document, "rtbTotalSlot1");
                    document.getElementById("<%= hfClmCount.ClientID %>").value = rtbTotalSlot1.get_value();

                    ClaimType = $find("<%= rcbFor.ClientID %>").get_value();
                    OrgUsrId = $find("<%= rcbUser.ClientID %>").get_value();
                    claimStatusId = "";
                    completeFlag = "";
                    SlotNumber = 1;
                    ColumnName = "Total";
                    PageMethods.getClaimUser($find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_pageSize(), ClaimType, OrgUsrId, SlotNumber, claimStatusId, completeFlag, ColumnName, function GetClaimUserSuccess(UserList) {
                        var rgClaimUser = $find("<%= rgClaimUser.ClientID %>").get_masterTableView();
                        if (UserList.length > 0) {
                            if (UserList[0].ErrMsg == "SUCCESS") {
                                rgClaimUser.set_virtualItemCount(UserList[0].RowCount);
                                rgClaimUser.set_dataSource(UserList);
                                rgClaimUser.dataBind();
                                rgClaimUser_OnGridCreated($find("<%= rgClaimUser.ClientID %>"), '');
                            }
                            else {
                                alert(UserList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyClaimUserGrid();
                            $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                            claimStatusAjax = "";
                        }
                        $find("<%= rtbCurntStatus.ClientID %>").set_value("ALL");
                        $find("<%= rtbComp.ClientID %>").set_value("");
                        $find("<%= rtbAgingSlot.ClientID %>").set_value(">45 Days");
                        document.getElementById("<%= hfClmStatusId.ClientID %>").value = claimStatusId;
                        document.getElementById("<%= hfCompleteFlag.ClientID %>").value = completeFlag;
                        document.getElementById("<%= hfSlotNumber.ClientID %>").value = SlotNumber;
                        document.getElementById("<%= hfColumnName.ClientID %>").value = ColumnName;
                        $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                    }, function GetClaimUserFailure(result) {
                        alert(result.get_message());
                    });
                }

                function rtbTotalSlot2_onclick(sender, args) {
                    claimStatusAjax = "<%= tblUnpaidClaimsStatus.ClientID  %>";
                    $find("<%= ralpUnpaidClaims.ClientID %>").show(claimStatusAjax);

                    var rtbTotalSlot2 = $telerik.findControl(document, "rtbTotalSlot2");
                    document.getElementById("<%= hfClmCount.ClientID %>").value = rtbTotalSlot2.get_value();

                    ClaimType = $find("<%= rcbFor.ClientID %>").get_value();
                    OrgUsrId = $find("<%= rcbUser.ClientID %>").get_value();
                    claimStatusId = "";
                    completeFlag = "";
                    SlotNumber = 2;
                    ColumnName = "Total";
                    PageMethods.getClaimUser($find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_pageSize(), ClaimType, OrgUsrId, SlotNumber, claimStatusId, completeFlag, ColumnName, function GetClaimUserSuccess(UserList) {
                        var rgClaimUser = $find("<%= rgClaimUser.ClientID %>").get_masterTableView();
                        if (UserList.length > 0) {
                            if (UserList[0].ErrMsg == "SUCCESS") {
                                rgClaimUser.set_virtualItemCount(UserList[0].RowCount);
                                rgClaimUser.set_dataSource(UserList);
                                rgClaimUser.dataBind();
                                rgClaimUser_OnGridCreated($find("<%= rgClaimUser.ClientID %>"), '');
                            }
                            else {
                                alert(UserList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyClaimUserGrid();
                            $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                            claimStatusAjax = "";
                        }
                        $find("<%= rtbCurntStatus.ClientID %>").set_value("ALL");
                        $find("<%= rtbComp.ClientID %>").set_value("");
                        $find("<%= rtbAgingSlot.ClientID %>").set_value("31-45 Days");
                        document.getElementById("<%= hfClmStatusId.ClientID %>").value = claimStatusId;
                        document.getElementById("<%= hfCompleteFlag.ClientID %>").value = completeFlag;
                        document.getElementById("<%= hfSlotNumber.ClientID %>").value = SlotNumber;
                        document.getElementById("<%= hfColumnName.ClientID %>").value = ColumnName;
                        $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                    }, function GetClaimUserFailure(result) {
                        alert(result.get_message());
                    });
                }

                function rtbTotalSlot3_onclick(sender, args) {
                    claimStatusAjax = "<%= tblUnpaidClaimsStatus.ClientID  %>";
                    $find("<%= ralpUnpaidClaims.ClientID %>").show(claimStatusAjax);

                    var rtbTotalSlot3 = $telerik.findControl(document, "rtbTotalSlot3");
                    document.getElementById("<%= hfClmCount.ClientID %>").value = rtbTotalSlot3.get_value();

                    ClaimType = $find("<%= rcbFor.ClientID %>").get_value();
                    OrgUsrId = $find("<%= rcbUser.ClientID %>").get_value();
                    claimStatusId = "";
                    completeFlag = "";
                    SlotNumber = 3;
                    ColumnName = "Total";
                    PageMethods.getClaimUser($find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_pageSize(), ClaimType, OrgUsrId, SlotNumber, claimStatusId, completeFlag, ColumnName, function GetClaimUserSuccess(UserList) {
                        var rgClaimUser = $find("<%= rgClaimUser.ClientID %>").get_masterTableView();
                        if (UserList.length > 0) {
                            if (UserList[0].ErrMsg == "SUCCESS") {
                                rgClaimUser.set_virtualItemCount(UserList[0].RowCount);
                                rgClaimUser.set_dataSource(UserList);
                                rgClaimUser.dataBind();
                                rgClaimUser_OnGridCreated($find("<%= rgClaimUser.ClientID %>"), '');
                            }
                            else {
                                alert(UserList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyClaimUserGrid();
                            $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                            claimStatusAjax = "";
                        }
                        $find("<%= rtbCurntStatus.ClientID %>").set_value("ALL");
                        $find("<%= rtbComp.ClientID %>").set_value("");
                        $find("<%= rtbAgingSlot.ClientID %>").set_value("21-30 Days");
                        document.getElementById("<%= hfClmStatusId.ClientID %>").value = claimStatusId;
                        document.getElementById("<%= hfCompleteFlag.ClientID %>").value = completeFlag;
                        document.getElementById("<%= hfSlotNumber.ClientID %>").value = SlotNumber;
                        document.getElementById("<%= hfColumnName.ClientID %>").value = ColumnName;
                        $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                    }, function GetClaimUserFailure(result) {
                        alert(result.get_message());
                    });
                }

                function rtbTotalSlot4_onclick(sender, args) {
                    claimStatusAjax = "<%= tblUnpaidClaimsStatus.ClientID  %>";
                    $find("<%= ralpUnpaidClaims.ClientID %>").show(claimStatusAjax);

                    var rtbTotalSlot4 = $telerik.findControl(document, "rtbTotalSlot4");
                    document.getElementById("<%= hfClmCount.ClientID %>").value = rtbTotalSlot4.get_value();

                    ClaimType = $find("<%= rcbFor.ClientID %>").get_value();
                    OrgUsrId = $find("<%= rcbUser.ClientID %>").get_value();
                    claimStatusId = "";
                    completeFlag = "";
                    SlotNumber = 4;
                    ColumnName = "Total";
                    PageMethods.getClaimUser($find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_pageSize(), ClaimType, OrgUsrId, SlotNumber, claimStatusId, completeFlag, ColumnName, function GetClaimUserSuccess(UserList) {
                        var rgClaimUser = $find("<%= rgClaimUser.ClientID %>").get_masterTableView();
                        if (UserList.length > 0) {
                            if (UserList[0].ErrMsg == "SUCCESS") {
                                rgClaimUser.set_virtualItemCount(UserList[0].RowCount);
                                rgClaimUser.set_dataSource(UserList);
                                rgClaimUser.dataBind();
                                rgClaimUser_OnGridCreated($find("<%= rgClaimUser.ClientID %>"), '');
                            }
                            else {
                                alert(UserList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyClaimUserGrid();
                            $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                            claimStatusAjax = "";
                        }
                        $find("<%= rtbCurntStatus.ClientID %>").set_value("ALL");
                        $find("<%= rtbComp.ClientID %>").set_value("");
                        $find("<%= rtbAgingSlot.ClientID %>").set_value("6-20 Days");
                        $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                        document.getElementById("<%= hfClmStatusId.ClientID %>").value = claimStatusId;
                        document.getElementById("<%= hfCompleteFlag.ClientID %>").value = completeFlag;
                        document.getElementById("<%= hfSlotNumber.ClientID %>").value = SlotNumber;
                        document.getElementById("<%= hfColumnName.ClientID %>").value = ColumnName;
                    }, function GetClaimUserFailure(result) {
                        alert(result.get_message());
                    });
                }

                function rtbTotalSlot5_onclick(sender, args) {
                    claimStatusAjax = "<%= tblUnpaidClaimsStatus.ClientID  %>";
                    $find("<%= ralpUnpaidClaims.ClientID %>").show(claimStatusAjax);

                    var rtbTotalSlot5 = $telerik.findControl(document, "rtbTotalSlot5");
                    document.getElementById("<%= hfClmCount.ClientID %>").value = rtbTotalSlot5.get_value();

                    ClaimType = $find("<%= rcbFor.ClientID %>").get_value();
                    OrgUsrId = $find("<%= rcbUser.ClientID %>").get_value();
                    claimStatusId = "";
                    completeFlag = "";
                    SlotNumber = 5;
                    ColumnName = "Total";
                    PageMethods.getClaimUser($find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_pageSize(), ClaimType, OrgUsrId, SlotNumber, claimStatusId, completeFlag, ColumnName, function GetClaimUserSuccess(UserList) {
                        var rgClaimUser = $find("<%= rgClaimUser.ClientID %>").get_masterTableView();
                        if (UserList.length > 0) {
                            if (UserList[0].ErrMsg == "SUCCESS") {
                                rgClaimUser.set_virtualItemCount(UserList[0].RowCount);
                                rgClaimUser.set_dataSource(UserList);
                                rgClaimUser.dataBind();
                                rgClaimUser_OnGridCreated($find("<%= rgClaimUser.ClientID %>"), '');
                            }
                            else {
                                alert(UserList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyClaimUserGrid();
                            $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                            claimStatusAjax = "";
                        }
                        $find("<%= rtbCurntStatus.ClientID %>").set_value("ALL");
                        $find("<%= rtbComp.ClientID %>").set_value("");
                        $find("<%= rtbAgingSlot.ClientID %>").set_value("1-5 Days");
                        document.getElementById("<%= hfClmStatusId.ClientID %>").value = claimStatusId;
                        document.getElementById("<%= hfCompleteFlag.ClientID %>").value = completeFlag;
                        document.getElementById("<%= hfSlotNumber.ClientID %>").value = SlotNumber;
                        document.getElementById("<%= hfColumnName.ClientID %>").value = ColumnName;
                        $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                    }, function GetClaimUserFailure(result) {
                        alert(result.get_message());
                    });
                }

                function rtbFtrTotal_onclick(sender, args) {
                    claimStatusAjax = "<%= tblUnpaidClaimsStatus.ClientID  %>";
                    $find("<%= ralpUnpaidClaims.ClientID %>").show(claimStatusAjax);

                    var rtbFtrTotal = $telerik.findControl(document, "rtbFtrTotal");
                    document.getElementById("<%= hfClmCount.ClientID %>").value = rtbFtrTotal.get_value();

                    ClaimType = $find("<%= rcbFor.ClientID %>").get_value();
                    OrgUsrId = $find("<%= rcbUser.ClientID %>").get_value();
                    claimStatusId = "";
                    completeFlag = "";
                    SlotNumber = 6;
                    ColumnName = "Total";
                    PageMethods.getClaimUser($find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_pageSize(), ClaimType, OrgUsrId, SlotNumber, claimStatusId, completeFlag, ColumnName, function GetClaimUserSuccess(UserList) {
                        var rgClaimUser = $find("<%= rgClaimUser.ClientID %>").get_masterTableView();
                        if (UserList.length > 0) {
                            if (UserList[0].ErrMsg == "SUCCESS") {
                                rgClaimUser.set_virtualItemCount(UserList[0].RowCount);
                                rgClaimUser.set_dataSource(UserList);
                                rgClaimUser.dataBind();
                                rgClaimUser_OnGridCreated($find("<%= rgClaimUser.ClientID %>"), '');
                            }
                            else {
                                alert(UserList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyClaimUserGrid();
                            $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                            claimStatusAjax = "";
                        }
                        $find("<%= rtbCurntStatus.ClientID %>").set_value("ALL");
                        $find("<%= rtbComp.ClientID %>").set_value("");
                        $find("<%= rtbAgingSlot.ClientID %>").set_value("Total");
                        document.getElementById("<%= hfClmStatusId.ClientID %>").value = claimStatusId;
                        document.getElementById("<%= hfCompleteFlag.ClientID %>").value = completeFlag;
                        document.getElementById("<%= hfSlotNumber.ClientID %>").value = SlotNumber;
                        document.getElementById("<%= hfColumnName.ClientID %>").value = ColumnName;
                        $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                    }, function GetClaimUserFailure(result) {
                        alert(result.get_message());
                    });
                }

                function BindEmptyClaimUserGrid() {
                    var rgClaimUser = $find("<%= rgClaimUser.ClientID %>").get_masterTableView();
                    rgClaimUser.set_virtualItemCount(0);
                    rgClaimUser.set_dataSource(new Array());
                    rgClaimUser.dataBind();
                    rgClaimUser_OnGridCreated($find("<%= rgClaimUser.ClientID %>"), '');
                }

                function BindClaimUserGrid() {
                    claimStatusAjax = "<%= tblUnpaidClaimsStatus.ClientID  %>";
                    $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                    $find("<%= ralpUnpaidClaims.ClientID %>").show(claimStatusAjax);
                    PageMethods.getClaimUser($find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_pageSize(), ClaimType, OrgUsrId, SlotNumber, claimStatusId, completeFlag, ColumnName, function GetClaimUserSuccess(UserList) {
                        var rgClaimUser = $find("<%= rgClaimUser.ClientID %>").get_masterTableView();
                        if (UserList.length > 0) {
                            if (UserList[0].ErrMsg == "SUCCESS") {
                                rgClaimUser.set_virtualItemCount(UserList[0].RowCount);
                                rgClaimUser.set_dataSource(UserList);
                                rgClaimUser.dataBind();
                                rgClaimUser_OnGridCreated($find("<%= rgClaimUser.ClientID %>"), '');
                                $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                            }
                            else {
                                alert(UserList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyClaimUserGrid();
                            $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                            claimStatusAjax = "";
                        }
                        document.getElementById("<%= hfClmStatusId.ClientID %>").value = claimStatusId;
                        document.getElementById("<%= hfCompleteFlag.ClientID %>").value = completeFlag;
                        document.getElementById("<%= hfSlotNumber.ClientID %>").value = SlotNumber;
                        document.getElementById("<%= hfColumnName.ClientID %>").value = ColumnName;
                        $find("<%= ralpUnpaidClaims.ClientID %>").hide(claimStatusAjax);
                    }, function GetClaimUserFailure(result) {
                        alert(result.get_message());
                    });
                }

                function rgClaimUser_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if ($find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            BindEmptyClaimUserGrid();
                        }
                        else {
                            BindClaimUserGrid();
                        }
                    }
                }

                function imgAgingExcel_OnClientClick(sender) {     
                    var rtbFtrTotal = $telerik.findControl(document, "rtbFtrTotal");
                    if (rtbFtrTotal.get_value() == "") {
                        return false;
                    }
                    else {
                        $find('<%= ralpUnpaidClaims.ClientID %>').show('<%= tblUnpaidClaimsStatus.ClientID %>');
                        var claimStatusDate = new Date;
                        var ExcelDate = claimStatusDate.format("MMddHmmss");
                        var Param = "+P_ORG_USR_ID=" + $find("<%= rcbUser.ClientID %>").get_value() + "+P_CLAIM_TYPE=" + $find("<%= rcbFor.ClientID %>").get_value();
                        PageMethods.RunUnpaidClaimsStatusSummaryReport(Param, RunReportSuccess, RunReportFailure);
                        return false;
                    }
                }

                function imgDetailsExcel_OnClientClick(sender) {
                    var ColumnName = document.getElementById("<%= hfColumnName.ClientId%>").value;
                    if (ColumnName == "") {
                        return false;
                    }
                    else {
                        if ($find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            $find('<%= ralpUnpaidClaims.ClientID %>').show('<%= tblUnpaidClaimsStatus.ClientID %>');
                            var ClmCount = document.getElementById("<%= hfClmCount.ClientID %>").value;
                            var SlotNumber = document.getElementById("<%= hfSlotNumber.ClientID %>").value;
                            var ClmStatusId = document.getElementById("<%= hfClmStatusId.ClientID %>").value;
                            var CompleteFlag = document.getElementById("<%= hfCompleteFlag.ClientID %>").value;
                            var ClaimType = $find("<%= rcbFor.ClientID %>").get_value();
                            var OrgUsrId = $find("<%= rcbUser.ClientID %>").get_value();

                            PageMethods.GetUnpaidReportFileName(ClaimType, OrgUsrId, ColumnName, ClmStatusId, SlotNumber, CompleteFlag, GetUnpaidSuccess, GetUnpaidFailure);
                        }
                        else {
                            alert("There are no claim user summary details for print");
                        }
                        return false;
                    }
                }

                function GetUnpaidSuccess(result) {                    
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = result.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find('<%= ralpUnpaidClaims.ClientID %>').hide('<%= tblUnpaidClaimsStatus.CLientID%>');
                }

                function GetUnpaidFailure(result) {
                    $find('<%= ralpUnpaidClaims.ClientID %>').hide('<%= tblUnpaidClaimsStatus.CLientID%>');
                    alert(result.get_message());
                }

                function RunReportSuccess(returnMsg) {
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.CLientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[0]);
                    }
                    $find('<%= ralpUnpaidClaims.ClientID %>').hide('<%= tblUnpaidClaimsStatus.CLientID%>');
                }

                function RunReportFailure(returnMsg) {
                    $find('<%= ralpUnpaidClaims.ClientID %>').hide('<%= tblUnpaidClaimsStatus.CLientID%>');
                    alert(returnMsg.get_message());
                }

                function rgClaimUser_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (110 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgClaimUser.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgClaimUser.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = (200 * 0.67) + "px";
                        $find("<%= rgClaimUser.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgClaimUser.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }

                function rgClaimUser_OnRowDataBound(sender, args) {
                    args.get_item().get_cell("pendFlag").style.textAlign = "center";
                    args.get_item().get_cell("pendFlag").style.verticalAlign = "Top";
                    args.get_item().get_cell("userName").style.textAlign = "left";
                    args.get_item().get_cell("userName").style.verticalAlign = "Top";
                    args.get_item().get_cell("claimRef").style.textAlign = "right";
                    args.get_item().get_cell("claimRef").style.verticalAlign = "Top";
                    args.get_item().get_cell("receivedDate").style.textAlign = "center";
                    args.get_item().get_cell("receivedDate").style.verticalAlign = "Top";
                    args.get_item().get_cell("repricedDate").style.textAlign = "center";
                    args.get_item().get_cell("repricedDate").style.verticalAlign = "Top";
                    args.get_item().get_cell("days").style.textAlign = "right";
                    args.get_item().get_cell("days").style.verticalAlign = "Top";
                    args.get_item().get_cell("PrevStatus").style.textAlign = "left";
                    args.get_item().get_cell("PrevStatus").style.verticalAlign = "Top";
                }

                function rgClaimUser_OnRowDblClick(sender, args) {
                    document.getElementById("<%= hfClmHdrId.ClientID %>").value = $find("<%= rgClaimUser.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("clmHdrID");
                    OpenWindow();
                }

                function GetRadWindow() {
                    var oWindow = null;
                    if (window.radWindow) oWindow = window.radWindow;
                    else if (window.frameElement.radWindow) oWindow = window.frameElement.radWindow;
                    return oWindow;
                }

                function OpenWindow() {
                    GetRadWindow().BrowserWindow.pageLoad();
                    var page = GetRadWindow().BrowserWindow.CheckWindowOpen("CLAIMS/CLAIMSQUERY.ASPX?FormValue=" + document.getElementById("<%= hfClmHdrId.ClientID %>").value, "PWHERE|ch.clm_hdr_id= " + document.getElementById("<%= hfClmHdrId.ClientID %>").value);
                    if (page != "already_exist") {
                        GetRadWindow().BrowserWindow.openNewWindow("CLAIMS/CLAIMSQUERY.ASPX?Context=Normal&FormValue=" + "PWHERE|ch.clm_hdr_id= " + document.getElementById("<%= hfClmHdrId.ClientID %>").value, "Claims Query", null, "Y");
                    }
                }
                      

            </script>
        </telerik:RadScriptBlock>
        <table id="tblUnpaidClaimsStatus" runat="server" style="table-layout: fixed">
            <tr>
                <td>
                    <table id="tblUser" runat="server">
                        <tr>
                            <td valign="top" style="width: 30px">
                                <asp:Label ID="lblUser" runat="server" Text="User"></asp:Label>
                            </td>
                            <td valign="top" style="width: 180px">
                                <telerik:RadComboBox ID="rcbUser" runat="server" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                    EmptyMessage="" Filter="StartsWith" AppendDataBoundItems="true" Width="160px"
                                    EnableLoadOnDemand="true" AutoPostBack="false" DropDownWidth="450px" MarkFirstMatch="true"
                                    OnClientKeyPressing="OnClientKeyPressing" OnClientSelectedIndexChanged="rcbUser_OnClientSelectedIndexChanged"
                                    OnClientDropDownClosed="rcbUser_OnClientDropDownClosed" OnClientItemsRequesting="rcbUser_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbUser_OnClientItemsRequested">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 150px;">
                                                    <asp:Label ID="lblHdrUserName" runat="server" Text="Username">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" valign="top" style="width: 150px;">
                                                    <asp:Label ID="lblHdrLastName" runat="server" Text="Last Name">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblHdrFirstName" runat="server" Text="First Name">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                    <table>
                                        <tr>
                                            <td align="left" valign="top" style="width: 150px;">
                                                #= Text #
                                            </td>
                                            <td align="left" valign="top" style="width: 150px;">
                                                #= Attributes.first_name #
                                            </td>
                                            <td align="left" valign="top">
                                                #= Attributes.last_name #
                                            </td>
                                        </tr>
                                    </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="../wsClaims.asmx" Method="GetOrganizationUser">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top" style="width: 40px">
                                <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td valign="top" style="width: 270px">
                                <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="250px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="width: 40px">
                                <asp:Label ID="lblAsOf" runat="server" Text="As Of"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbAsOf" runat="server" ReadOnly="true" Width="150px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" style="width: 30px">
                                <asp:Label ID="lblFor" runat="server" Text="For"></asp:Label>
                            </td>
                            <td valign="top" style="width: 180px">
                                <telerik:RadComboBox ID="rcbFor" runat="server" Width="130px" Filter="StartsWith"
                                    MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All Claims" Value="A" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Pending Only" Value="P" />
                                        <telerik:RadComboBoxItem runat="server" Text="Exclude Pendings" Value="E" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top" colspan="4">
                                <telerik:RadButton ID="rbGetSummary" runat="server" Text="Get Summary" OnClientClicking="rbGetSummary_OnClientClicking"
                                    ToolTip="Enter value for Get Summary" Width="120px">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgClaimStatus" runat="server" Width="950px" AllowFilteringByColumn="false"
                                    GridLines="None" ShowFooter="true">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="rgClaimStatus_OnGridCreated" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="false" DataKeyNames="clm_sta_code,clm_sta_id,complete_flag,slot1,slot2,slot3,slot4,slot5,TotalSlot"
                                        ClientDataKeyNames="clm_sta_code,clm_sta_id,complete_flag,slot1,slot2,slot3,slot4,slot5,TotalSlot" CommandItemDisplay="Top">
                                        <CommandItemSettings AddNewRecordText="" RefreshText="" />
                                        <CommandItemTemplate>
                                            <table id="tblCmdClmStatus" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 95%;">
                                                        <asp:Label ID="lblAgingSlotDetails" runat="server" Text="UnPaid Claim Status Summary in Days[ Click on Aging Slot for Details ]"></asp:Label>
                                                    </td>
                                                    <td style="white-space: nowrap;" align="right" width="80%">
                                                        <asp:ImageButton ID="imgAgingExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                            Width="18px" Height="18px" ToolTip="ExportToExcel" OnClientClick="return imgAgingExcel_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <NoRecordsTemplate>
                                            <center>
                                                No records to display.
                                            </center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn HeaderText="Current Status">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCurrentStatus" runat="server" SkinID="NoBold" Text='<%# Eval("clm_sta_code") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Completed?">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCompleted" runat="server" SkinID="NoBold" Text='<%# IIf(Eval("complete_flag")="Y","Yes","No") %>'></asp:Label>
                                                </ItemTemplate>
                                                <FooterTemplate>
                                                    <asp:Label ID="lblFtrTotal" runat="server" SkinID="NoBold" Text="Total"></asp:Label>
                                                </FooterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                <FooterStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText=">45">
                                                <ItemTemplate>
                                                    <telerik:RadTextBox ID="rtbSlot1" runat="server" Width="100px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" onclick="rtbSlot1_onclick(this, event);"
                                                        Text='<%# Eval("slot1") %>' Style="text-align: right">
                                                    </telerik:RadTextBox>
                                                </ItemTemplate>
                                                <FooterTemplate>
                                                    <telerik:RadTextBox ID="rtbTotalSlot1" runat="server" Width="100px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        onclick="rtbTotalSlot1_onclick(this, event);" Style="text-align: right; font-weight: bold">
                                                    </telerik:RadTextBox>
                                                </FooterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                                <FooterStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="31-45">
                                                <ItemTemplate>
                                                    <telerik:RadTextBox ID="rtbSlot2" runat="server" Width="100px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" onclick="rtbSlot2_onclick(this, event);"
                                                        Text='<%# Eval("slot2") %>' Style="text-align: right">
                                                    </telerik:RadTextBox>
                                                </ItemTemplate>
                                                <FooterTemplate>
                                                    <telerik:RadTextBox ID="rtbTotalSlot2" runat="server" Width="100px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        onclick="rtbTotalSlot2_onclick(this, event);" Style="text-align: right; font-weight: bold">
                                                    </telerik:RadTextBox>
                                                </FooterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                                <FooterStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="21-30">
                                                <ItemTemplate>
                                                    <telerik:RadTextBox ID="rtbSlot3" runat="server" Width="100px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" onclick="rtbSlot3_onclick(this, event);"
                                                        Text='<%# Eval("slot3") %>' Style="text-align: right">
                                                    </telerik:RadTextBox>
                                                </ItemTemplate>
                                                <FooterTemplate>
                                                    <telerik:RadTextBox ID="rtbTotalSlot3" runat="server" Width="100px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        onclick="rtbTotalSlot3_onclick(this, event);" Style="text-align: right; font-weight: bold">
                                                    </telerik:RadTextBox>
                                                </FooterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                                <FooterStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="6-20">
                                                <ItemTemplate>
                                                    <telerik:RadTextBox ID="rtbSlot4" runat="server" Width="100px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" onclick="rtbSlot4_onclick(this, event);"
                                                        Text='<%# Eval("slot4") %>' Style="text-align: right">
                                                    </telerik:RadTextBox>
                                                </ItemTemplate>
                                                <FooterTemplate>
                                                    <telerik:RadTextBox ID="rtbTotalSlot4" runat="server" Width="100px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        onclick="rtbTotalSlot4_onclick(this, event);" Style="text-align: right; font-weight: bold">
                                                    </telerik:RadTextBox>
                                                </FooterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                                <FooterStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="1-5">
                                                <ItemTemplate>
                                                    <telerik:RadTextBox ID="rtbSlot5" runat="server" Width="100px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" onclick="rtbSlot5_onclick(this, event);"
                                                        Text='<%# Eval("slot5") %>' Style="text-align: right">
                                                    </telerik:RadTextBox>
                                                </ItemTemplate>
                                                <FooterTemplate>
                                                    <telerik:RadTextBox ID="rtbTotalSlot5" runat="server" Width="100px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        onclick="rtbTotalSlot5_onclick(this, event);" Style="text-align: right; font-weight: bold">
                                                    </telerik:RadTextBox>
                                                </FooterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                                <FooterStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Total">
                                                <ItemTemplate>
                                                    <telerik:RadTextBox ID="rtbTotal" runat="server" Width="100px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" onclick="rtbTotal_onclick(this, event);"
                                                        Text='<%# Eval("TotalSlot") %>' Style="text-align: right">
                                                    </telerik:RadTextBox>
                                                </ItemTemplate>
                                                <FooterTemplate>
                                                    <telerik:RadTextBox ID="rtbFtrTotal" runat="server" Width="100px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        onclick="rtbFtrTotal_onclick(this, event);" Style="text-align: right; background-color: Yellow;
                                                        font-weight: bold">
                                                    </telerik:RadTextBox>
                                                </FooterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                                <FooterStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" style="width: 90px">
                                <asp:Label ID="lblCurntStatus" runat="server" Text="Current Status"></asp:Label>
                            </td>
                            <td valign="top" style="width: 130px">
                                <telerik:RadTextBox ID="rtbCurntStatus" runat="server" Width="110px" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="width: 80px">
                                <asp:Label ID="lblComp" runat="server" Text="Completed?"></asp:Label>
                            </td>
                            <td valign="top" style="width: 110px">
                                <telerik:RadTextBox ID="rtbComp" runat="server" Width="90px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="width: 70px">
                                <asp:Label ID="lblAgingSlot" runat="server" Text="Aging Slot"></asp:Label>
                            </td>
                            <td valign="top" style="width: 120px">
                                <telerik:RadTextBox ID="rtbAgingSlot" runat="server" Width="100px" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>                            
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table style="table-layout: fixed">
                        <tr>
                            <td>
                                
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgClaimUser" runat="server" Width="950px" AllowFilteringByColumn="false"
                                    AllowPaging="true" PageSize="10" GridLines="None" AutoGenerateColumns="false"
                                    PagerStyle-AlwaysVisible="true">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="rgClaimUser_OnGridCreated" OnRowDataBound="rgClaimUser_OnRowDataBound"
                                            OnRowDblClick="rgClaimUser_OnRowDblClick" OnCommand="rgClaimUser_OnCommand" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="false" DataKeyNames="clmHdrID,userName,claimRef,receivedDate,repricedDate,days,PrevStatus,pendFlag"
                                        ClientDataKeyNames="clmHdrID" PageSize="10" CommandItemDisplay="Top">
                                        <CommandItemSettings AddNewRecordText="" RefreshText="" />
                                        <CommandItemTemplate>
                                            <table id="tblCmdClmStatus" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 95%;">
                                                        <asp:Label ID="lblClaimUser" runat="server" Text="Claim User Summary Details [ Double Click for Claim Details ]"></asp:Label>
                                                    </td>
                                                    <td style="white-space: nowrap;" align="right" width="80%">
                                                        <asp:ImageButton ID="imgDetailsExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                            Width="18px" Height="18px" ToolTip="ExportToExcel" OnClientClick="return imgDetailsExcel_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <NoRecordsTemplate>
                                            <center>
                                                No records to display.
                                            </center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridCheckBoxColumn HeaderText="Pend?" DataField="pendFlag">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridCheckBoxColumn>
                                            <telerik:GridBoundColumn HeaderText="Current Owner" DataField="userName">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Claim Number" DataField="claimRef">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Received" DataField="receivedDate" DataType="System.DateTime">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Repriced" DataField="repricedDate">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Days" DataField="days">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Previous Status & Owner" DataField="PrevStatus">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfClmStatusId" runat="server" />
        <asp:HiddenField ID="hfCompleteFlag" runat="server" />
        <asp:HiddenField ID="hfSlotNumber" runat="server" />
        <asp:HiddenField ID="hfColumnName" runat="server" />
        <asp:HiddenField ID="hfClmHdrId" runat="server" />
        <asp:HiddenField ID="hfClmCount" runat="server" />
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
