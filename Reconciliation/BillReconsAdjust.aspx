<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BillReconsAdjust.aspx.vb"
    Inherits="Reconciliation_BillReconsAdjust" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmBillReconsAdjust" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmBillReconsAdjust" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpBillReconsAdjust" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbBillReconAdjust" runat="server">
            <script type="text/javascript" language="javascript">
                var alertFlag = "YES";
                var BillReconAdjustXML = "";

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

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function pageLoad(sender, args) {
                    if (document.getElementById("<%= hfReqFlag.ClientID %>").value == "View") {
                        BindEmptyBillReconAdjust();
                        return false;
                    }
                    if ($telerik.findElement($find("<%= rgReconsAdjust.ClientID%>").get_element(), "lnkRptFilter").innerHTML == "Hide Filter") {
                        $telerik.findElement($find("<%= rgReconsAdjust.ClientID%>").get_element(), "lnkRptFilter").click();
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

                function rgReconsAdjust_OnGridCreated(sender, args) {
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
                    browserWinHeight = (browserWinHeight - 30);

                    var scrollArea = sender.GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.68;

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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rbGetRecord_OnClientClicking(sender, args) {
                    var rgReconsAdjust = $find("<%= rgReconsAdjust.ClientID %>");
                    var filterRow = $telerik.$(rgReconsAdjust.get_element()).find(".rgFilterRow");
                    var grpnum = $telerik.findElement(filterRow[0], "grp_num");
                    var parties = $telerik.findElement(filterRow[0], "pty_num");
                    var received_date = $telerik.findElement(filterRow[0], "received_date");
                    var amount = $telerik.findElement(filterRow[0], "amount");
                    var billdate = $telerik.findElement(filterRow[0], "carrier_bill_date");
                    var ecsbilldate = $telerik.findElement(filterRow[0], "ecs_bill_date");
                    var memo = $telerik.findElement(filterRow[0], "memo");
                    var grpname = $telerik.findElement(filterRow[0], "grpname");
                    var partyname = $telerik.findElement(filterRow[0], "partyname");
                    if (document.getElementById("<%= hfReqFlag.ClientID %>").value != "View") {
                        if ((rgReconsAdjust.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || (rgReconsAdjust.get_batchEditingManager().hasChanges(rgReconsAdjust.get_masterTableView())) == true) {
                            alert("Please save or cancel changes.");
                            args.set_cancel(true);
                        }
                        else {
                            if (grpnum.value == "" && parties.value == "" && received_date.value == "" && amount.value == "" && billdate.value == "" && ecsbilldate.value == "" && memo.value == "" && grpname.value == "" && partyname.value == "") {
                                alert("Please enter any one filter criteria.");
                                args.set_cancel(true);
                            }
                            else {
                                BindBillReconsAdjust();
                                args.set_cancel(true);
                            }
                        }
                    }
                    else {
                        if (grpnum.value == "" && parties.value == "" && received_date.value == "" && amount.value == "" && billdate.value == "" && ecsbilldate.value == "" && memo.value == "" && grpname.value == "" && partyname.value == "") {
                            alert("Please enter any one filter criteria.");
                            args.set_cancel(true);
                        }
                        else {
                            BindBillReconsAdjust();
                            args.set_cancel(true);
                        }
                    }
                }

                function rcbGroupNum_OnClientDropDownOpening(sender, args) {
                    if (sender.get_text() != "") {
                        sender.get_items().clear();
                        sender.requestItems(sender.get_text());
                    }
                }

                function rcbGroupNum_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "" || sender.get_text() == "") {
                        sender.set_text("");
                        $find(sender.get_id().replace("grp_num_rcbGroupNum", "grp_id_rtbGrpId")).set_value("");
                        document.getElementById(sender.get_id().replace("grp_num_rcbGroupNum", "grpname_lblGroupName")).innerHTML = "";
                        $find(sender.get_id().replace("grp_num_rcbGroupNum", "carrier_pty_id_rtbCarPtyId")).set_value("");
                        document.getElementById(sender.get_id().replace("grp_num_rcbGroupNum", "partyname_lblCarrierName")).innerHTML = "";
                        $find(sender.get_id().replace("grp_num_rcbGroupNum", "pty_num_rcbPtyNum")).set_text("");
                        $find(sender.get_id().replace("grp_num_rcbGroupNum", "pty_num_rcbPtyNum")).clearSelection();
                        $find(sender.get_id().replace("grp_num_rcbGroupNum", "pty_num_rcbPtyNum")).get_items().clear();
                    }
                    else {
                        if (sender.get_value() != "") {
                            if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                                if (sender.get_value() != $find(sender.get_id().replace("grp_num_rcbGroupNum", "grp_id_rtbGrpId")).get_value()) {
                                    $find(sender.get_id().replace("grp_num_rcbGroupNum", "grp_id_rtbGrpId")).set_value(sender.get_value());
                                    document.getElementById(sender.get_id().replace("grp_num_rcbGroupNum", "grpname_lblGroupName")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("name");
                                    $find(sender.get_id().replace("grp_num_rcbGroupNum", "carrier_pty_id_rtbCarPtyId")).set_value("");
                                    document.getElementById(sender.get_id().replace("grp_num_rcbGroupNum", "partyname_lblCarrierName")).innerHTML = "";
                                    $find(sender.get_id().replace("grp_num_rcbGroupNum", "pty_num_rcbPtyNum")).set_text("");
                                    $find(sender.get_id().replace("grp_num_rcbGroupNum", "pty_num_rcbPtyNum")).clearSelection();
                                    $find(sender.get_id().replace("grp_num_rcbGroupNum", "pty_num_rcbPtyNum")).get_items().clear();
                                }
                            }
                        }
                    }
                }

                function rcbGroupNum_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function OnClientItemsRequested(sender, args) {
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

                function rcbPtyNum_OnClientDropDownOpening(sender, args) {
                    sender.requestItems(sender.get_text());
                }

                function rcbPtyNum_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "" || sender.get_highlightedItem().get_value() == "") {
                        sender.set_text("");
                        $find(sender.get_id().replace("pty_num_rcbPtyNum", "carrier_pty_id_rtbCarPtyId")).set_value("");
                        document.getElementById(sender.get_id().replace("pty_num_rcbPtyNum", "partyname_lblCarrierName")).innerHTML = "";
                    }
                    else {
                        if (sender.get_value() != null) {
                            if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                                if (sender.get_value() != $find(sender.get_id().replace("pty_num_rcbPtyNum", "carrier_pty_id_rtbCarPtyId")).get_value()) {
                                    $find(sender.get_id().replace("pty_num_rcbPtyNum", "carrier_pty_id_rtbCarPtyId")).set_value(sender.get_value());
                                    document.getElementById(sender.get_id().replace("pty_num_rcbPtyNum", "partyname_lblCarrierName")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("name");
                                }
                            }
                        }
                    }
                }

                function rcbPtyNum_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["grp_id"] = $find(sender.get_id().replace("pty_num_rcbPtyNum", "grp_id_rtbGrpId")).get_value();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rgReconsAdjust_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var rgReconsAdjust = $find("<%= rgReconsAdjust.ClientID %>");
                    var filterRow = $telerik.$(rgReconsAdjust.get_element()).find(".rgFilterRow");
                    var received_date = $telerik.findElement(filterRow[0], "received_date");
                    var billdate = $telerik.findElement(filterRow[0], "carrier_bill_date");
                    var ecsbilldate = $telerik.findElement(filterRow[0], "ecs_bill_date");

                    if ($find("rgReconsAdjust").get_masterTableView().get_dataItems().length == 0) {
                        BindEmptyBillReconAdjust();
                        args.set_cancel(true);
                    }
                    else {
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize" || args.get_commandName() == "Filter") {
                            if (($find("rgReconsAdjust").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgReconsAdjust.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReconsAdjust.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel changes.");
                                args.set_cancel(true);
                            }
                            else {
                                if (received_date.value.indexOf("%") < 0 && received_date.value.indexOf("-") < 0) {
                                    if (received_date.value.length >= 6) {
                                        received_date.value = received_date.value.substring(0, 2) + "-" + received_date.value.substring(2, 4) + "-" + received_date.value.substring(4);
                                    }
                                }
                                if (billdate.value.indexOf("%") < 0 && billdate.value.indexOf("-") < 0) {
                                    if (billdate.value.length >= 6) {
                                        billdate.value = billdate.value.substring(0, 2) + "-" + billdate.value.substring(2, 4) + "-" + billdate.value.substring(4);
                                    }
                                }
                                if (ecsbilldate.value.indexOf("%") < 0 && ecsbilldate.value.indexOf("-") < 0) {
                                    if (ecsbilldate.value.length >= 6) {
                                        ecsbilldate.value = ecsbilldate.value.substring(0, 2) + "-" + ecsbilldate.value.substring(2, 4) + "-" + ecsbilldate.value.substring(4);
                                    }
                                }
                                $find("<%= rgReconsAdjust.ClientID %>").get_masterTableView().clearSelectedItems();
                                BindBillReconsAdjust();
                            }
                        }
                    }

                    if (args.get_commandName() == "Delete") {
                        $find("<%= rgReconsAdjust.ClientID %>").clearSelectedItems();
                        $find("<%= rgReconsAdjust.ClientID %>").get_masterTableView().get_dataItems()[0].set_selected(true);
                    }
                }

                function rgReconsAdjust_OnRowDataBound(sender, args) {
                    var lblRecDate = args.get_item().findElement("lblRecDate");
                    var lblCarBilDate = args.get_item().findElement("lblCarBilDate");
                    var lblEcsBillDate = args.get_item().findElement("lblEcsBillDate");
                    var lnkviewDescription = args.get_item().findElement("lnkviewDescription");
                    var lblGrpId = args.get_item().findElement("lblGrpId");
                    var lblCarPtyId = args.get_item().findElement("lblCarPtyId");

                    lblGrpId.innerHTML = args.get_dataItem()["grp_id"];
                    lblCarPtyId.innerHTML = args.get_dataItem()["carrier_pty_id"];
                    if (args.get_item().get_dataItem().received_date != null)
                        lblRecDate.innerHTML = args.get_dataItem()["received_date"];
                    else
                        lblRecDate.innerHTML = "";

                    if (args.get_item().get_dataItem().carrier_bill_date != null)
                        lblCarBilDate.innerHTML = args.get_dataItem()["carrier_bill_date"];
                    else
                        lblCarBilDate.innerHTML = "";

                    if (args.get_item().get_dataItem().ecs_bill_date != null)
                        lblEcsBillDate.innerHTML = args.get_dataItem()["ecs_bill_date"];
                    else
                        lblEcsBillDate.innerHTML = "";

                    if (args.get_item().get_dataItem().memo != null) {
                        if (args.get_item().get_dataItem().memo.length > 40) {
                            if (lnkviewDescription != null) {
                                args.get_item().findElement("lnkviewDescription").innerHTML = args.get_dataItem()["memo"];
                                args.get_item().findElement("lnkviewDescription").style.cursor = "";
                                args.get_item().findElement("lnkviewDescription").style.textDecoration = "underline"
                                args.get_item().findElement("lnkviewDescription").style.color = "blue"
                            }
                        }
                        else {
                            args.get_item().findElement("lnkviewDescription").innerHTML = args.get_dataItem()["memo"];
                            args.get_item().findElement("lnkviewDescription").style.cursor = "default";
                            args.get_item().findElement("lnkviewDescription").style.textDecoration = "none"
                            args.get_item().findElement("lnkviewDescription").style.color = "black"
                        }
                    }
                    else
                        args.get_item().findElement("lnkviewDescription").innerHTML = "";
                    if (args.get_item().findElement("DeleteCommand") != null) {
                        args.get_item().findElement("DeleteCommand").setAttribute("bil_rec_adj_id", args.get_dataItem()["bil_rec_adj_id"]);
                        args.get_item().findElement("DeleteCommand").setAttribute("grp_num", args.get_dataItem()["grp_num"]);
                        args.get_item().findElement("DeleteCommand").setAttribute("onclick", "javascript:return DeleteBillReconAdjustRecord(this);");
                    }
                }

                function rgReconsAdjust_OnBatchEditOpened(sender, args) {
                    if (args.get_row().id.split("__")[1] < 0) {
                        if (args.get_columnUniqueName() == "grp_num") {
                            var rcbGroupNum = $telerik.findControl(args.get_cell(), "rcbGroupNum");
                            if (rcbGroupNum.get_value() == "")
                                rcbGroupNum.clearItems();
                        }
                        if (args.get_columnUniqueName() == "amount") {
                            var rntbAmount = $telerik.findControl(args.get_cell(), "rntbAmnt");
                            if (rntbAmount.get_value() == "")
                                rntbAmount.set_value("0");
                        }
                        rgReconsAdjust_OnGridCreated($find("<%= rgReconsAdjust.ClientID %>"), '');
                    }
                }

                function rgReconsAdjust_OnBatchEditClosed(sender, args) {
                    rgReconsAdjust_OnGridCreated($find("<%= rgReconsAdjust.ClientID %>"), '');
                }

                function rgReconsAdjust_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "grp_id" || args.get_columnUniqueName() == "carrier_pty_id" || args.get_columnUniqueName() == "received_date" || args.get_columnUniqueName() == "amount" || args.get_columnUniqueName() == "carrier_bill_date" || args.get_columnUniqueName() == "ecs_bill_date" || args.get_columnUniqueName() == "memo") {
                            var dataItem = args.get_row().control;
                            var bil_rec_adj_id = dataItem.getDataKeyValue("bil_rec_adj_id");
                            var OldGrpId = dataItem.getDataKeyValue("grp_id");
                            var OldCarrPtyId = dataItem.getDataKeyValue("carrier_pty_id");
                            var OldAmount = dataItem.getDataKeyValue("amount");
                            var OldMemo = dataItem.getDataKeyValue("memo");
                            var OldRecvDate = "";
                            var OldCarrierBillDate = "";
                            var OldECSBillDate = "";
                            if (dataItem.getDataKeyValue("received_date") != null)
                                OldRecvDate = new Date(dataItem.getDataKeyValue("received_date")).format("MM-dd-yyyy");

                            if (dataItem.getDataKeyValue("carrier_bill_date") != null)
                                OldCarrierBillDate = new Date(dataItem.getDataKeyValue("carrier_bill_date")).format("MM-dd-yyyy");

                            if (dataItem.getDataKeyValue("ecs_bill_date") != null)
                                OldECSBillDate = new Date(dataItem.getDataKeyValue("ecs_bill_date")).format("MM-dd-yyyy");

                            //GrpId
                            if (args.get_columnUniqueName() == "grp_id") {
                                var NewGrpId = args.get_editorValue().toUpperCase();
                                var NewCarrPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_pty_id"));
                                var NewAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amount"));
                                var NewMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "memo"));
                                var NewRecvDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "received_date"));
                                var NewCarrierBillDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_bill_date"));
                                var NewECSBillDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_bill_date"));
                            }

                            //CarrierPtyId
                            if (args.get_columnUniqueName() == "carrier_pty_id") {
                                var NewCarrPtyId = args.get_editorValue().toUpperCase();
                                var NewGrpId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "grp_id"));
                                var NewAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amount"));
                                var NewMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "memo"));
                                var NewRecvDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "received_date"));
                                var NewCarrierBillDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_bill_date"));
                                var NewECSBillDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_bill_date"));
                            }

                            //Amount
                            if (args.get_columnUniqueName() == "amount") {
                                var NewAmount = args.get_editorValue().toUpperCase();
                                var NewGrpId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "grp_id"));
                                var NewCarrPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_pty_id"));
                                var NewMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "memo"));
                                var NewRecvDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "received_date"));
                                var NewCarrierBillDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_bill_date"));
                                var NewECSBillDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_bill_date"));
                            }

                            //Memo
                            if (args.get_columnUniqueName() == "memo") {
                                var NewMemo = args.get_editorValue();
                                var NewGrpId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "grp_id"));
                                var NewCarrPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_pty_id"));
                                var NewAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amount"));
                                var NewRecvDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "received_date"));
                                var NewCarrierBillDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_bill_date"));
                                var NewECSBillDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_bill_date"));
                            }

                            //ReceivedDate
                            if (args.get_columnUniqueName() == "received_date") {
                                var NewRecvDate = args.get_editorValue().toUpperCase();
                                var NewGrpId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "grp_id"));
                                var NewCarrPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_pty_id"));
                                var NewAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amount"));
                                var NewMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "memo"));
                                var NewCarrierBillDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_bill_date"));
                                var NewECSBillDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_bill_date"));
                            }

                            //CarrierBillDate
                            if (args.get_columnUniqueName() == "carrier_bill_date") {
                                var NewCarrierBillDate = args.get_editorValue().toUpperCase();
                                var NewGrpId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "grp_id"));
                                var NewCarrPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_pty_id"));
                                var NewAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amount"));
                                var NewMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "memo"));
                                var NewRecvDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "received_date"));
                                var NewECSBillDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_bill_date"));
                            }

                            //ECSBillDate
                            if (args.get_columnUniqueName() == "ecs_bill_date") {
                                var NewECSBillDate = args.get_editorValue().toUpperCase();
                                var NewGrpId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "grp_id"));
                                var NewCarrPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_pty_id"));
                                var NewAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amount"));
                                var NewMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "memo"));
                                var NewRecvDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "received_date"));
                                var NewCarrierBillDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_bill_date"));
                            }

                            var rlBillRecAdjust = $find("<%= rlBillRecAdjust.ClientID %>");
                            var matchItem = rlBillRecAdjust.findItemByValue(bil_rec_adj_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(NewGrpId + "|" + NewCarrPtyId + "|" + NewRecvDate + "|" + NewAmount + "|" + NewCarrierBillDate + "|" + NewECSBillDate + "|" + NewMemo);
                                item.set_value(bil_rec_adj_id);
                                rlBillRecAdjust.trackChanges();
                                rlBillRecAdjust.get_items().add(item);
                                rlBillRecAdjust.commitChanges();
                            }
                            else {
                                if (NewGrpId != OldGrpId || NewCarrPtyId != OldCarrPtyId || NewRecvDate != OldRecvDate || NewAmount != OldAmount || NewCarrierBillDate != OldCarrierBillDate || NewECSBillDate != OldECSBillDate || NewMemo != OldMemo) {
                                    matchItem.set_text(NewGrpId + "|" + NewCarrPtyId + "|" + NewRecvDate + "|" + NewAmount + "|" + NewCarrierBillDate + "|" + NewECSBillDate + "|" + NewMemo);
                                }
                                else {
                                    rlBillRecAdjust.trackChanges();
                                    rlBillRecAdjust.get_items().remove(matchItem);
                                    rlBillRecAdjust.commitChanges();
                                }
                            }
                        }
                    }
                }

                function BindBillReconsAdjust() {
                    $find("<%= ralpBillReconsAdjust.ClientID %>").show("<%= tblReconAdjust.ClientID %>");
                    var FilterExp = getFilterExpression();
                    var rgReconsAdjust = $find("<%= rgReconsAdjust.ClientID %>").get_masterTableView();
                    DeleteNegativeIndexItem($find("<%= rgReconsAdjust.ClientID %>"));
                    PageMethods.GetBillReconsAdjust(rgReconsAdjust.get_currentPageIndex(), rgReconsAdjust.get_pageSize(), rgReconsAdjust.get_sortExpressions().toString(),
                                                FilterExp, GetBillReconlSuccess, GetBilReconlFailure);
                    return false;
                }


                function GetBillReconlSuccess(result) {
                    var rgReconsAdjust = $find("<%= rgReconsAdjust.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgReconsAdjust.set_virtualItemCount(result[0].RowCount);
                            rgReconsAdjust.set_dataSource(result);
                            rgReconsAdjust.clearSelectedItems();
                            rgReconsAdjust.dataBind();
                            rgReconsAdjust_OnGridCreated($find("<%= rgReconsAdjust.ClientID %>"), '');
                            if (rgReconsAdjust.get_selectedItems().length == 0)
                                rgReconsAdjust.selectItem(rgReconsAdjust.get_dataItems()[0].get_element());
                        }
                        else
                            alert(result[0].ErrMsg);
                    }
                    else {
                        BindEmptyBillReconAdjust();
                        $find("<%= ralpBillReconsAdjust.ClientID %>").hide("<%= tblReconAdjust.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpBillReconsAdjust.ClientID %>").hide("<%= tblReconAdjust.ClientID %>");
                }

                function GetBilReconlFailure(result) {
                    $find("<%= ralpBillReconsAdjust.ClientID %>").hide("<%= tblReconAdjust.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyBillReconAdjust() {
                    var rgReconsAdjust = $find("<%= rgReconsAdjust.ClientID %>").get_masterTableView();
                    rgReconsAdjust.clearSelectedItems();
                    rgReconsAdjust.set_virtualItemCount(0);
                    rgReconsAdjust.set_dataSource(new Array());
                    rgReconsAdjust.dataBind();
                    rgReconsAdjust_OnGridCreated($find("<%= rgReconsAdjust.ClientID %>"), '');
                }

                function getFilterExpression() {
                    var FilterExpressionQuery = "";
                    var l_filterExpression = "";

                    var rgReconsAdjust = $find("<%= rgReconsAdjust.ClientID %>");
                    var filterRow = $telerik.$(rgReconsAdjust.get_element()).find(".rgFilterRow");
                    if (filterRow.length >= 1) {
                        var grpnum = $telerik.findElement(filterRow[0], "grp_num");
                        var parties = $telerik.findElement(filterRow[0], "pty_num");
                        var received_date = $telerik.findElement(filterRow[0], "received_date");
                        var amount = $telerik.findElement(filterRow[0], "amount");
                        var billdate = $telerik.findElement(filterRow[0], "carrier_bill_date");
                        var ecsbilldate = $telerik.findElement(filterRow[0], "ecs_bill_date");
                        var memo = $telerik.findElement(filterRow[0], "memo");
                        var grpname = $telerik.findElement(filterRow[0], "grpname");
                        var partyname = $telerik.findElement(filterRow[0], "partyname");

                        if (grpnum.value != "") {
                            FilterExpressionQuery = getFilterQuery("grp_num", grpnum.value, rgReconsAdjust.get_masterTableView().getColumnByUniqueName("grp_num").get_filterFunction());
                            if (FilterExpressionQuery != "")
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }

                        if (parties.value != "") {
                            FilterExpressionQuery = getFilterQuery("pty_num", parties.value, rgReconsAdjust.get_masterTableView().getColumnByUniqueName("pty_num").get_filterFunction());
                            if (FilterExpressionQuery != "")
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }

                        if (received_date.value != "") {
                            if (received_date.value.indexOf("-") < 0) {
                                if (received_date.value.length >= 6)
                                    received_date.value = received_date.value.substring(0, 2) + "-" + received_date.value.substring(2, 4) + "-" + received_date.value.substring(4);
                            }
                            FilterExpressionQuery = getFilterQuery("received_date", new Date(received_date.value).format("dd-MMM-yy"), rgReconsAdjust.get_masterTableView().getColumnByUniqueName("received_date").get_filterFunction());
                            if (FilterExpressionQuery != "")
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }

                        if (amount.value != "") {
                            FilterExpressionQuery = getFilterQuery("amount", amount.value, rgReconsAdjust.get_masterTableView().getColumnByUniqueName("amount").get_filterFunction());
                            if (FilterExpressionQuery != "")
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }

                        if (billdate.value != "") {
                            if (billdate.value.indexOf("-") < 0) {
                                if (billdate.value.length >= 6)
                                    billdate.value = billdate.value.substring(0, 2) + "-" + billdate.value.substring(2, 4) + "-" + billdate.value.substring(4);
                            }
                            FilterExpressionQuery = getFilterQuery("carrier_bill_date", new Date(billdate.value).format("dd-MMM-yy"), rgReconsAdjust.get_masterTableView().getColumnByUniqueName("carrier_bill_date").get_filterFunction());
                            if (FilterExpressionQuery != "")
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }

                        if (ecsbilldate.value != "") {
                            if (ecsbilldate.value.indexOf("-") < 0) {
                                if (ecsbilldate.value.length >= 6)
                                    ecsbilldate.value = ecsbilldate.value.substring(0, 2) + "-" + ecsbilldate.value.substring(2, 4) + "-" + ecsbilldate.value.substring(4);
                            }
                            FilterExpressionQuery = getFilterQuery("ecs_bill_date", new Date(ecsbilldate.value).format("dd-MMM-yy"), rgReconsAdjust.get_masterTableView().getColumnByUniqueName("ecs_bill_date").get_filterFunction());
                            if (FilterExpressionQuery != "")
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }

                        if (memo.value != "") {
                            FilterExpressionQuery = getFilterQuery("memo", memo.value, rgReconsAdjust.get_masterTableView().getColumnByUniqueName("memo").get_filterFunction());
                            if (FilterExpressionQuery != "")
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }

                        if (grpname.value != "") {
                            FilterExpressionQuery = getFilterQuery("grpname", grpname.value, rgReconsAdjust.get_masterTableView().getColumnByUniqueName("grpname").get_filterFunction());
                            if (FilterExpressionQuery != "")
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }

                        if (partyname.value != "") {
                            FilterExpressionQuery = getFilterQuery("partyname", partyname.value, rgReconsAdjust.get_masterTableView().getColumnByUniqueName("partyname").get_filterFunction());
                            if (FilterExpressionQuery != "")
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }

                        return l_filterExpression;
                    }
                    else
                        return l_filterExpression;
                }

                function getFilterQuery(fieldName, FieldValue, filterFunction) {
                    var FilterExpressionVal = "";
                    var strExpression;
                    switch (filterFunction) {
                        case "NoFilter":
                            FilterExpressionVal = "1 = 1";
                            break;
                        case "Contains":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '%{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "DoesNotContain":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} NOT LIKE '%{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "StartsWith":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "EndsWith":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '%{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "EqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "NotEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "GreaterThan":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} > '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "LessThan":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} < '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "GreaterThanOrEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} >= '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "LessThanOrEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <= '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "Between":
                            if (FieldValue != "") {
                                strExpression = FieldValue.split(" ")
                                FilterExpressionVal = String.format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression[0], strExpression[1]);
                                break;
                            }
                        case "NotBetween":
                            if (FieldValue != "") {
                                strExpression = FieldValue.split(" ")
                                FilterExpressionVal = String.format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression[0], strExpression[1]);
                                break;
                            }
                        case "IsEmpty":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "NotIsEmpty":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "IsNull":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} IS NULL ", fieldName);
                                break;
                            }
                        case "NotIsNull":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" NOT {0} IS NULL ", fieldName);
                                break;
                            }
                    }
                    return FilterExpressionVal;
                }

                function lnkRptFilter_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfReqFlag.ClientID %>").value != "View") {
                        if ($find("<%= rgReconsAdjust.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("rgReconsAdjust").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgReconsAdjust.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReconsAdjust.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgReconsAdjust.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgReconsAdjust.ClientID%>").get_element(), "lnkRptClearFilter").style.display = "";
                        rgReconsAdjust_OnGridCreated($find("<%= rgReconsAdjust.ClientID%>"), '');

                    }
                    else {
                        $find("<%= rgReconsAdjust.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgReconsAdjust.ClientID%>").get_element(), "lnkRptClearFilter").style.display = "none";
                        ClearFilterReconAdjust();
                    }
                    return false;
                }

                function lnkRptClearFilter_OnClientClick(sender) {
                    if ($find("<%= rgReconsAdjust.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgReconsAdjust.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgReconsAdjust.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReconsAdjust.ClientID %>").get_masterTableView())) == true)
                            alert("Please save or cancel changes.");
                        else
                            ClearFilterReconAdjust();
                    }
                    else
                        ClearFilterReconAdjust();
                    return false;
                }

                function ClearFilterReconAdjust() {
                    var rgReconsAdjust = $find("<%= rgReconsAdjust.ClientID%>");
                    var filterRow = $telerik.$(rgReconsAdjust.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "grp_num").value = "";
                    $telerik.findElement(filterRow[0], "pty_num").value = "";
                    $telerik.findElement(filterRow[0], "received_date").value = "";
                    $telerik.findElement(filterRow[0], "amount").value = "";
                    $telerik.findElement(filterRow[0], "carrier_bill_date").value = "";
                    $telerik.findElement(filterRow[0], "ecs_bill_date").value = "";
                    $telerik.findElement(filterRow[0], "memo").value = "";
                    $telerik.findElement(filterRow[0], "grpname").value = "";
                    $telerik.findElement(filterRow[0], "partyname").value = "";
                    if (document.getElementById("<%= hfReqFlag.ClientID %>").value == "View")
                        BindEmptyBillReconAdjust();
                    else
                        BindBillReconsAdjust();
                }

                function imgRefresh_OnClientClick(sender, args) {
                    if ($find("rgReconsAdjust").get_masterTableView().get_dataItems().length == 0)
                        BindEmptyBillReconAdjust();
                    else {
                        if (($find("rgReconsAdjust").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgReconsAdjust.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReconsAdjust.ClientID %>").get_masterTableView())) == true)
                            alert("Please save or cancel changes.");
                        else
                            BindBillReconsAdjust();
                    }
                    return false;
                }

                function lnkviewDescription_OnClientClick(sender) {
                    var rgReconsAdjust = $find("<%= rgReconsAdjust.ClientID %>");
                    if (sender.innerHTML.length > 40) {
                        $find("<%= rwShowDescription.ClientID %>").show();
                        document.getElementById("rwShowDescription_C_lblDescription").innerHTML = sender.innerHTML;
                        $find("<%= rwShowDescription.ClientID %>").set_height(document.getElementById("<%= tblDisplayDescription.ClientID %>").clientHeight + 50);
                        $find("<%= rwShowDescription.ClientID %>").set_width(document.getElementById("<%= tblDisplayDescription.ClientID %>").clientWidth + 20);
                    }
                    return false;
                }

                function gridKeyDown(evt) {
                    if (evt.keyCode == 119) {
                        rbGetRecord.click();
                    }
                }

                function AddNewRecordButton_OnClientClick(sender) {
                    var rgReconsAdjust = $find("<%= rgReconsAdjust.ClientID %>");
                    rgReconsAdjust.get_batchEditingManager().addNewRecord(rgReconsAdjust.get_masterTableView());
                    return false;
                }

                function ibSaveChanges_OnClientClick(sender, args) {
                    var rgReconsAdjust = $find("<%= rgReconsAdjust.ClientID %>");
                    if (!rgReconsAdjust.get_batchEditingManager().hasChanges(rgReconsAdjust.get_masterTableView())) {
                        alert("No changes to save.");
                        return false;
                    }
                    else {
                        var result;
                        if (rgReconsAdjust.get_batchEditingManager().hasChanges(rgReconsAdjust.get_masterTableView()) == true) {
                            result = FormBillReconAdjustXML();
                            PageMethods.InsUpdBillReconAdjust("<BILL_RECON_ADJ>" + BillReconAdjustXML + "</BILL_RECON_ADJ>", BillReconAdjustSuccess, BillReconAdjustFailure);
                            return false;
                        }
                    }
                }

                function BillReconAdjustSuccess(result) {
                    if (result == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgReconsAdjust.ClientID %>"));
                        BindBillReconsAdjust();
                    }
                    else {
                        alert(result);
                    }
                }

                function BillReconAdjustFailure(result) {
                    alert(result.get_message());
                }

                function FormBillReconAdjustXML() {
                    BillReconAdjustXML = "";
                    var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                    // Update Items
                    var rlBillRecAdjust = $find("<%= rlBillRecAdjust.ClientID %>");
                    var listBoxItemCount = rlBillRecAdjust.get_items().get_count();
                    for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlBillRecAdjust.getItem(listItemIndex);
                        AppendReconAdjustXML(item.get_value(), item.get_text().split("|")[3].replace(",", ''), item.get_text().split("|")[5], item.get_text().split("|")[4], item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[6].replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] }), item.get_text().split("|")[2], 'UPDATE');
                    }
                    // Insert Items
                    var masterTableView = $find("<%= rgReconsAdjust.ClientID %>").get_masterTableView();
                    var rgReconsAdjust = $find("<%= rgReconsAdjust.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (var ItemIndex = 0; ItemIndex < dataItemCount; ItemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[ItemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var bil_rec_adj_id, amount, ecs_bill_date, carrier_bill_date, grp_id, carr_pty_id, memo, received_date;
                            var bil_rec_adj_id_cell, amount_cell, ecs_bill_date_cell, carrier_bill_date_cell, grp_id_cell, carr_pty_id_cell, memo_cell, received_date_cell;
                            bil_rec_adj_id_cell = dataItem.get_cell("bil_rec_adj_id");
                            bil_rec_adj_id = rgReconsAdjust.get_batchEditingManager().getCellValue(bil_rec_adj_id_cell);
                            amount_cell = dataItem.get_cell("amount");
                            amount = rgReconsAdjust.get_batchEditingManager().getCellValue(amount_cell).replace(",", '');
                            ecs_bill_date_cell = dataItem.get_cell("ecs_bill_date");
                            ecs_bill_date = rgReconsAdjust.get_batchEditingManager().getCellValue(ecs_bill_date_cell);
                            carrier_bill_date_cell = dataItem.get_cell("carrier_bill_date");
                            carrier_bill_date = rgReconsAdjust.get_batchEditingManager().getCellValue(carrier_bill_date_cell);
                            grp_id_cell = dataItem.get_cell("grp_id");
                            grp_id = rgReconsAdjust.get_batchEditingManager().getCellValue(grp_id_cell);
                            carr_pty_id_cell = dataItem.get_cell("carrier_pty_id");
                            carr_pty_id = rgReconsAdjust.get_batchEditingManager().getCellValue(carr_pty_id_cell);
                            memo_cell = dataItem.get_cell("memo");
                            memo = rgReconsAdjust.get_batchEditingManager().getCellValue(memo_cell).replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                            received_date_cell = dataItem.get_cell("received_date");
                            received_date = rgReconsAdjust.get_batchEditingManager().getCellValue(received_date_cell);

                            AppendReconAdjustXML("", amount, ecs_bill_date, carrier_bill_date, grp_id, carr_pty_id, memo, received_date, 'INSERT');
                        }
                        else
                            break;
                    }
                }


                function AppendReconAdjustXML(bil_rec_adj_id, amount, ecs_bill_date, carrier_bill_date, grp_id, carrier_pty_id, memo, received_date, mode) {
                    if (ecs_bill_date != "")
                        ecs_bill_date = new Date(ecs_bill_date).format("dd-MMM-yy");
                    if (carrier_bill_date != "")
                        carrier_bill_date = new Date(carrier_bill_date).format("dd-MMM-yy");
                    if (received_date != "")
                        received_date = new Date(received_date).format("dd-MMM-yy");
                    BillReconAdjustXML = BillReconAdjustXML + "<BILL_RECON><BIL_REC_ADJ_ID>" + bil_rec_adj_id + "</BIL_REC_ADJ_ID>";
                    BillReconAdjustXML = BillReconAdjustXML + "<AMOUNT>" + amount + "</AMOUNT>";
                    BillReconAdjustXML = BillReconAdjustXML + "<ECS_BILL_DATE>" + ecs_bill_date + "</ECS_BILL_DATE>";
                    BillReconAdjustXML = BillReconAdjustXML + "<CARRIER_BILL_DATE>" + carrier_bill_date + "</CARRIER_BILL_DATE>";
                    BillReconAdjustXML = BillReconAdjustXML + "<GRP_ID>" + grp_id + "</GRP_ID>";
                    BillReconAdjustXML = BillReconAdjustXML + "<CARRIER_PTY_ID>" + carrier_pty_id + "</CARRIER_PTY_ID>";
                    BillReconAdjustXML = BillReconAdjustXML + "<MEMO>" + memo + "</MEMO>";
                    BillReconAdjustXML = BillReconAdjustXML + "<RECEIVED_DATE>" + received_date + "</RECEIVED_DATE>";
                    BillReconAdjustXML = BillReconAdjustXML + "<MODE>" + mode + "</MODE></BILL_RECON>";
                }

                function ClearBatchEditingChanges(sender) {
                    $find("<%= rlBillRecAdjust.ClientId %>").get_items().clear();
                    BillReconAdjustXML = "";
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                    sender.repaint();
                    return false;
                }

                function ibCancelChanges_OnClientClick() {
                    var rgReconsAdjust = $find("<%= rgReconsAdjust.ClientID %>");
                    if (rgReconsAdjust.get_batchEditingManager().hasChanges(rgReconsAdjust.get_masterTableView()) == true) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    ClearBatchEditingChanges(rgReconsAdjust);
                    DeleteNegativeIndexItem(rgReconsAdjust);
                    BindBillReconsAdjust();
                    return false;
                }

                function DeleteNegativeIndexItem(sender) {
                    var masterTableView = sender.get_masterTableView();
                    var itemCount = masterTableView.get_dataItems().length;
                    if (itemCount > 0) {
                        for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                            if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                            }
                        }
                    }
                }

                function DeleteBillReconAdjustRecord(sender) {
                    var bil_rec_adj_id = sender.getAttribute("bil_rec_adj_id");
                    var grp_num = sender.getAttribute("grp_num");
                    var rgReconsAdjust = $find("<%= rgReconsAdjust.ClientID %>");
                    if (confirm("Are you sure you want to delete the Group - " + grp_num + "?")) {
                        if (rgReconsAdjust.get_batchEditingManager().hasChanges(rgReconsAdjust.get_masterTableView()) == false) {
                            BillReconAdjustXML = "";
                            AppendReconAdjustXML(bil_rec_adj_id, '', '', '', '', '', '', '', 'DELETE');
                            PageMethods.InsUpdBillReconAdjust("<BILL_RECON_ADJ>" + BillReconAdjustXML + "</BILL_RECON_ADJ>", BillReconAdjustSuccess, BillReconAdjustFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblReconAdjust" runat="server" cellpadding="0" cellspacing="0" width="100%"
            style="table-layout: fixed">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadButton ID="rbGetRecord" runat="server" Text="Get Record (F8)" OnClientClicking="rbGetRecord_OnClientClicking"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                    <table id="tblReconsAdjust" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgReconsAdjust" runat="server" CellSpacing="-1" AllowPaging="true"
                                    PageSize="100" AutoGenerateColumns="false" PagerStyle-Visible="true" AllowFilteringByColumn="true"
                                    AllowSorting="true" Width="100%" OnkeyDown="gridKeyDown(event);">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgReconsAdjust_OnGridCreated" OnCommand="rgReconsAdjust_OnCommand"
                                            OnRowDataBound="rgReconsAdjust_OnRowDataBound" OnBatchEditCellValueChanged="rgReconsAdjust_OnBatchEditCellValueChanged"
                                            OnBatchEditOpened="rgReconsAdjust_OnBatchEditOpened" OnBatchEditClosed="rgReconsAdjust_OnBatchEditClosed" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="100px" FrozenColumnsCount="4" />
                                    </ClientSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <ValidationSettings ValidationGroup=" ValidateBillReconsAdjust" />
                                    <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="grp_id,carrier_pty_id,bil_rec_adj_id,memo,grp_num,pty_num,received_date,amount,carrier_bill_date,ecs_bill_date,grpname,partyname"
                                        AllowMultiColumnSorting="true" CommandItemDisplay="Top" BatchEditingSettings-EditType="Row"
                                        EditMode="Batch" BatchEditingSettings-OpenEditingEvent="Click">
                                        <CommandItemSettings AddNewRecordText="Add Bill Reconciliation Adjustment" />
                                        <CommandItemTemplate>
                                            <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap; width: 10px;">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add Bill Reconciliation Adjustment" CommandName="InitInsert" OnClientClick="return AddNewRecordButton_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap; width: 50px">
                                                        <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Bill Reconciliation Adjustment"
                                                            SkinID="NoBold" OnClientClick="return AddNewRecordButton_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap; width: 20px;">
                                                        <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                            ToolTip="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                                    </td>
                                                    <td style="white-space: nowrap; width: 10px;">
                                                        <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap; width: 10px;">
                                                        <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                            ToolTip="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkRptClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkRptClearFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkRptFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkRptFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            OnClientClick="return imgRefresh_OnClientClick(this)" Width="18px" Height="18px"
                                                            ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn DataField="grp_num" HeaderText="Group" SortExpression="grp_num"
                                                FilterControlAltText="Filter grp_num column" AutoPostBackOnFilter="false" FilterControlWidth="60%"
                                                CurrentFilterFunction="StartsWith" UniqueName="grp_num">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbGroupNum" runat="server" DropDownWidth="520" EnableLoadOnDemand="true"
                                                        MarkFirstMatch="true" OnClientItemsRequesting="rcbGroupNum_OnClientItemsRequesting"
                                                        AutoPostBack="false" OnClientItemsRequested="OnClientItemsRequested" AppendDataBoundItems="true"
                                                        DataValueField="grp_id" DataTextField="name" ChangeTextOnKeyBoardNavigation="true"
                                                        OnClientKeyPressing="OnClientKeyPressing" OnClientDropDownOpening="rcbGroupNum_OnClientDropDownOpening"
                                                        OnClientDropDownClosed="rcbGroupNum_OnClientDropDownClosed" HighlightTemplatedItems="true"
                                                        Filter="StartsWith" TabIndex="1" Width="110px">
                                                        <HeaderTemplate>
                                                            <table style="width: 505px">
                                                                <tr>
                                                                    <td valign="top" style="width: 150px;" align="left">
                                                                        <asp:Label ID="lblHeaderGroupNum" runat="server" Width="100px" Text="Group Num"></asp:Label>
                                                                    </td>
                                                                    <td valign="top" align="left">
                                                                        <asp:Label ID="lblHeaderName" runat="server" Width="100px" Text="Name"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table style="width: 505px">
                                                                <tr>
                                                                    <td valign="top" align="left" style="width: 150px;">
                                                                        #= Text #
                                                                    </td>
                                                                    <td valign="top" align="left">
                                                                            #= Attributes.name # 
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="BillReconsAdjust.aspx" Method="GetrcbGetGrp">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblGrpNum" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvGrpNum" runat="server" ControlToValidate="rcbGroupNum"
                                                        Display="Dynamic" ValidationGroup="ValidateBillReconsAdjust" ErrorMessage="<br/>Please select a Group"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= grp_num #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top" />
                                                <ItemStyle Width="150px" VerticalAlign="Top" Wrap="false" HorizontalAlign="Left" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="pty_num" HeaderText="Carrier" SortExpression="pty_num"
                                                FilterControlAltText="Filter pty_num column" AutoPostBackOnFilter="false" FilterControlWidth="60%"
                                                CurrentFilterFunction="StartsWith" UniqueName="pty_num">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbPtyNum" runat="server" DropDownWidth="500px" EnableLoadOnDemand="true"
                                                        Width="110px" MarkFirstMatch="true" Filter="StartsWith" OnClientDropDownClosed="rcbPtyNum_OnClientDropDownClosed"
                                                        OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbPtyNum_OnClientItemsRequesting"
                                                        TabIndex="2" AutoPostBack="false" OnClientDropDownOpening="rcbPtyNum_OnClientDropDownOpening"
                                                        DataValueField="pty_id" DataTextField="pty_num" OnClientItemsRequested="OnClientItemsRequested"
                                                        ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true">
                                                        <WebServiceSettings Method="getPtyNum" Path="BillReconsAdjust.aspx">
                                                        </WebServiceSettings>
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" valign="top" style="width: 90px; min-width: 90px; max-width: 90px;">
                                                                        <asp:Label ID="lblPtyNum" runat="server" Text="Party Num"></asp:Label>
                                                                    </td>
                                                                    <td align="left" valign="top" style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                        <asp:Label ID="llblPtyName" runat="server" Text="First Name"></asp:Label>
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        <asp:Label ID="lblname" runat="server" Text="Name"></asp:Label>
                                                                    </td>
                                                                    <td style="visibility: hidden;">
                                                                        <asp:Label ID="lblptyid" runat="server" Text="PtyId"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>        
                                                            <table>
                                                                <tr>
                                                                    <td valign="top" align="left" style="width: 90px; min-width: 90px; max-width: 90px;">
                                                                     #= Text #
                                                                    </td>
                                                                    <td align="left" valign="top" style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                     #= Attributes.first_name #     
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                     #= Attributes.name #     
                                                                    </td>
                                                                    <td style="visibility: hidden;">
                                                                     #= Attributes.PtyId #    
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblPtyNum" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvPtyNum" runat="server" ControlToValidate="rcbPtyNum"
                                                        Display="Dynamic" ValidationGroup="ValidateBillReconsAdjust" ErrorMessage="<br/>Please select a Carrier"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= pty_num #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="160px" VerticalAlign="Top" />
                                                <ItemStyle Width="160px" VerticalAlign="Top" Wrap="false" HorizontalAlign="Left" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="received_date" AutoPostBackOnFilter="false"
                                                DataType="System.DateTime" FilterControlWidth="60%" CurrentFilterFunction="EqualTo"
                                                FilterControlAltText="Filter received_date column" HeaderText="Received Date"
                                                SortExpression="received_date" UniqueName="received_date">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRecDate" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpRecDate" runat="server" Width="100px" MinDate="01-01-1900"
                                                        MaxDate="01-01-3000">
                                                        <DateInput ID="diRecvDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="130px" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="center" Width="130px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="amount" FilterControlAltText="Filter amount column"
                                                AutoPostBackOnFilter="false" FilterControlWidth="60%" CurrentFilterFunction="EqualTo"
                                                HeaderText="Amount" SortExpression="amount" UniqueName="amount">
                                                <ClientItemTemplate>
                                                    #= amount #
                                                </ClientItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbAmnt" runat="server" MaxLength="10" IncrementSettings-InterceptArrowKeys="false"
                                                        IncrementSettings-InterceptMouseWheel="false" Style="text-align: right" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        NumberFormat-DecimalDigits="2" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4"
                                                        Width="85%">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblamnt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvAmnt" runat="server" ControlToValidate="rntbAmnt"
                                                        Display="Dynamic" ErrorMessage="<br>Please enter Amount" ForeColor="Red" ValidationGroup="ValidateBillReconsAdjust"></asp:RequiredFieldValidator>
                                                    <asp:RangeValidator ID="rvAmount" runat="server" MinimumValue="-999999.99" MaximumValue="999999.99"
                                                        ControlToValidate="rntbAmnt" ValidationGroup="ValidateBillReconsAdjust" ForeColor="Red"
                                                        Display="Dynamic" Type="Currency" Text="<br>Field must be of form<br>999999.99"></asp:RangeValidator>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Right" Width="150px" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="carrier_bill_date" FilterControlWidth="60%"
                                                DataType="System.DateTime" AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo"
                                                FilterControlAltText="Filter carrier_bill_date column" HeaderText="Carrier Bill Date"
                                                SortExpression="carrier_bill_date" UniqueName="carrier_bill_date">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCarBilDate" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpCarBilDate" runat="server" Width="100px" MinDate="01-01-1900"
                                                        MaxDate="01-01-3000">
                                                        <DateInput ID="diCarrDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="5">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="130px" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Center" Width="130px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ecs_bill_date" FilterControlAltText="Filter ecs_bill_date column"
                                                DataType="System.DateTime" AutoPostBackOnFilter="false" HeaderText="ECS Bill Date"
                                                FilterControlWidth="60%" CurrentFilterFunction="EqualTo" SortExpression="ecs_bill_date"
                                                UniqueName="ecs_bill_date">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblEcsBillDate" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpEcsBillDate" runat="server" Width="100px" MinDate="01-01-1900"
                                                        MaxDate="01-01-3000">
                                                        <DateInput ID="diEcsBillDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="6">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="130px" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Center" Width="130px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="memo" FilterControlAltText="Filter memo column"
                                                AutoPostBackOnFilter="false" FilterControlWidth="60%" CurrentFilterFunction="StartsWith"
                                                HeaderText="Description" SortExpression="memo" UniqueName="memo">
                                                <ItemTemplate>
                                                    <asp:LinkButton ID="lnkviewDescription" runat="server" ForeColor="Blue" Font-Bold="false"
                                                        OnClientClick="return lnkviewDescription_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbMemo" runat="server" Width="240px" MaxLength="4000" TextMode="MultiLine"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        TabIndex="7">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblmemo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvmemo" runat="server" ControlToValidate="rtbMemo"
                                                        Display="Dynamic" ErrorMessage="<br>Please enter Description" ForeColor="Red"
                                                        ValidationGroup="ValidateBillReconsAdjust"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="300px" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" Width="300px" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="grpname" FilterControlAltText="Filter grpname column"
                                                AutoPostBackOnFilter="false" FilterControlWidth="60%" CurrentFilterFunction="StartsWith"
                                                HeaderText="Group Name" SortExpression="grpname" UniqueName="grpname">
                                                <ClientItemTemplate>
                                                    #= grpname #
                                                </ClientItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblGroupName" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="300px" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" Width="300px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="partyname" FilterControlAltText="Filter partyname column"
                                                AutoPostBackOnFilter="false" FilterControlWidth="60%" CurrentFilterFunction="StartsWith"
                                                HeaderText="Carrier Name" SortExpression="partyname" UniqueName="partyname">
                                                <ClientItemTemplate>
                                                    #= partyname #
                                                </ClientItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblCarrierName" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="300px" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" Width="300px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="grp_id" HeaderText="" SortExpression="grp_id"
                                                UniqueName="grp_id">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbGrpId" runat="server" Width="50px">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblGrpId" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="carrier_pty_id" HeaderText="" SortExpression="carrier_pty_id"
                                                UniqueName="carrier_pty_id">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbCarPtyId" runat="server" Width="50px">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCarPtyId" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommand">
                                                <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="top" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <telerik:RadListBox ID="rlBillRecAdjust" runat="server" Style="display: none;">
                                </telerik:RadListBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwShowDescription" runat="server" VisibleStatusbar="false"
                                    Title="Description" KeepInScreenBounds="true" Behaviors="Close, Move" Modal="true">
                                    <ContentTemplate>
                                        <table id="tblDisplayDescription" runat="server" width="800px">
                                            <tr>
                                                <td runat="server" style="padding-left: 10px">
                                                    <asp:Label ID="lblDescription" runat="server" SkinID="NoBold"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ContentTemplate>
                                </telerik:RadWindow>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfReqFlag" runat="server" />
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
