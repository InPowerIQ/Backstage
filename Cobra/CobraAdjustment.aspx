<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CobraAdjustment.aspx.vb"
    Inherits="Cobra_CobraAdjustment" %>

<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCobraAdjustmentsClient" runat="server">
    <telerik:RadScriptManager ID="rsmCobraAdjustmentsClient" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxManager ID="ramCobraAdjustmentsClient" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rbImportTextFiles">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblCobraAdjustmentsClient" LoadingPanelID="ralpCobraAdjustmentsClient" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCobraAdjustmentsClient" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbCobraAdjustmentsClient" runat="server">
        <script type="text/javascript">
            var populateAllRec = "N";

            function pageLoad() {
                $find("<%= ralpCobraAdjustmentsClient.ClientID %>").show("<%= tblCobraAdjustmentsClient.ClientID %>");
                PageMethods.DisableButton(DisableButtonSuccess, DisableButtonFailure);
                return false;
            }

            function DisableButtonSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfAllowEdit.ClientID %>").value = result.split("|")[1];
                } else {
                    alert(result.split("|")[1]);
                }

                $find("<%= ralpCobraAdjustmentsClient.ClientID %>").hide("<%= tblCobraAdjustmentsClient.ClientID %>");
                if ($telerik.findElement($find("<%= rgCobraAdjustmentsClient.ClientID %>").get_element(), "lbShowHideFilter").innerHTML == "Hide Filter") {
                    $telerik.findElement($find("<%= rgCobraAdjustmentsClient.ClientID %>").get_element(), "lbShowHideFilter").click();
                }
            }

            function DisableButtonFailure(result) {
                alert(result.get_message());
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

            $(document).ready(function () { $("input").attr("autocomplete", "off"); });


            function rcbSSN_OnClientDropDownClosed(sender, args) {
                var lblEdFirstName = document.getElementById(sender.get_id().replace("fid_ssn_rcbSSN", "first_name_lblEdfirstname"));
                var lblEdLastname = document.getElementById(sender.get_id().replace("fid_ssn_rcbSSN", "LastName_lblEdlastname"));
                var lblEdtMemberID = document.getElementById(sender.get_id().replace("fid_ssn_rcbSSN", "member_id_lblEdtMemberID"));
                var rtbPtyId = $find(sender.get_id().replace("fid_ssn_rcbSSN", "pty_id_rtbPtyId"));
                if (sender.get_highlightedItem() != null) {
                    var first_name = sender.get_highlightedItem().get_attributes().getAttribute("first_name");
                    lblEdFirstName.innerHTML = first_name;
                    var name = sender.get_highlightedItem().get_attributes().getAttribute("name");
                    lblEdLastname.innerHTML = name;
                    var member_id = sender.get_highlightedItem().get_attributes().getAttribute("member_id");
                    lblEdtMemberID.innerHTML = member_id;
                    rtbPtyId.set_value(sender.get_highlightedItem().get_value());
                }
                else {
                    document.getElementById(sender.get_id().replace("fid_ssn_rcbSSN", "first_name_lblEdfirstname")).innerHTML = "";
                    document.getElementById(sender.get_id().replace("fid_ssn_rcbSSN", "LastName_lblEdlastname")).innerHTML = "";
                    document.getElementById(sender.get_id().replace("fid_ssn_rcbSSN", "member_id_lblEdtMemberID")).innerHTML = "";
                    rtbPtyId.set_value("");
                }
                if (rtbPtyId.get_value() == "") {
                    var masterTableView = $find("<%= rgCobraadjustmentsClient.ClientID %>").get_masterTableView();
                    if (GetSelectedItem() == false)
                        return false;
                    if (sender.get_text() != "") {
                        pty_id = masterTableView.getCellByColumnUniqueName(selectedItem, "pty_id").children[0].innerHTML;
                        rtbPtyId.set_value(pty_id.trim());
                        lblEdFirstName.innerHTML = masterTableView.getCellByColumnUniqueName(selectedItem, "first_name").children[0].innerHTML;
                        lblEdLastname.innerHTML = masterTableView.getCellByColumnUniqueName(selectedItem, "LastName").children[0].innerHTML;
                        lblEdtMemberID.innerHTML = masterTableView.getCellByColumnUniqueName(selectedItem, "member_id").children[0].innerHTML;
                    }
                }
            }

            function rcbSSN_OnClientItemsRequesting(sender, args) {
                args.get_context()["match"] = sender.get_text();
            }

            var alertFlag = "YES";
            function rcbSSN_OnClientItemsRequested(sender, args) {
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
                                alert(sender.get_items().getItems(0).get_attributes().getAttribute("ErrMsg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }

            function rcbSSN_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || (args.get_domEvent().keycode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function GetAddedRecordCount() {
                var count = 0;
                var totItemCount = $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView().get_dataItems().length;
                for (itemIndex = 0; itemIndex < totItemCount; itemIndex++) {
                    if ($find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0)
                        count++;
                    else
                        break;
                }
                return count;
            }

            function GetSelectedItem() {
                var masterTableView = $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView();
                var currentRecIndex = $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];

                if (currentRecIndex < 0) {
                    if (masterTableView.get_selectedItems().length == 0) {
                        alert("Please select a record");
                        return false;
                    }
                    selectedItem = masterTableView.get_selectedItems()[0];
                    if (currentRecIndex == selectedItem.get_itemIndexHierarchical())
                        return false;
                }
                else if (currentRecIndex == 0) {
                    alert("No record to copy.");
                    return false;
                }
                else {
                    selectedItem = masterTableView.get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                }
            }

            function rcbSSN_OnKeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var masterTableView = $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView();
                    var lblEdfirstname = "";
                    var lblEdlastname = "";
                    var lblEdtMemberID = "";
                    var rtbPtyId = "";
                    if (GetSelectedItem() == false)
                        return false;

                    lblEdfirstname = masterTableView.getCellByColumnUniqueName(selectedItem, "first_name").children[0].innerText.trim();
                    lblEdlastname = masterTableView.getCellByColumnUniqueName(selectedItem, "LastName").children[0].innerText.trim();
                    lblEdtMemberID = masterTableView.getCellByColumnUniqueName(selectedItem, "member_id").children[0].innerText.trim();
                    rtbPtyId = masterTableView.getCellByColumnUniqueName(selectedItem, "pty_id").children[0].innerText.trim();
                    sender.control.get_items().clear();
                    sender.control.clearSelection();
                    sender.control.set_text(masterTableView.getCellByColumnUniqueName(selectedItem, "fid_ssn").children[0].innerHTML.trim());
                    sender.control.set_value(rtbPtyId.trim());
                    document.getElementById(sender.control.get_id().replace("fid_ssn_rcbSSN", "first_name_lblEdfirstname")).innerHTML = lblEdfirstname.trim();
                    document.getElementById(sender.control.get_id().replace("fid_ssn_rcbSSN", "LastName_lblEdlastname")).innerHTML = lblEdlastname.trim();
                    document.getElementById(sender.control.get_id().replace("fid_ssn_rcbSSN", "member_id_lblEdtMemberID")).innerHTML = lblEdtMemberID.trim();
                    $find(sender.control.get_id().replace("fid_ssn_rcbSSN", "pty_id_rtbPtyId")).set_value(rtbPtyId.trim());
                }
            }

            function rdpbiper_OnKeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var masterTableView = $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView();
                    var bill_period = "";

                    if (GetSelectedItem() == false)
                        return false;
                    bill_period = masterTableView.getCellByColumnUniqueName(selectedItem, "bill_period").children[0].innerText.trim();
                    sender.control.set_selectedDate(new Date(bill_period));
                }
            }

            function rtbBilledamount_OnKeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var masterTableView = $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView();
                    var billed_amount = "";

                    if (GetSelectedItem() == false)
                        return false;

                    billed_amount = masterTableView.getCellByColumnUniqueName(selectedItem, "billed_amount").children[0].innerText.trim();
                    sender.control.set_value(billed_amount.trim());
                }
            }

            function rtbReceivedamount_OnKeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var masterTableView = $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView();
                    var received_amount = "";

                    if (GetSelectedItem() == false)
                        return false;
                    received_amount = masterTableView.getCellByColumnUniqueName(selectedItem, "received_amount").children[0].innerText.trim();
                    sender.control.set_value(received_amount.trim());
                }
            }

            function rtbMemo_OnKeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var masterTableView = $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView();
                    var memo = "";

                    if (GetSelectedItem() == false)
                        return false;
                    memo = masterTableView.getCellByColumnUniqueName(selectedItem, "memo").children[0].innerHTML;
                    sender.control.set_value(memo.trim());
                }
            }

            // Calling GetCobraAdjustments grid Page methods

            function BindCobraAdjustments() {
                $find("<%= ralpCobraAdjustmentsClient.ClientID %>").show("<%= tblCobraAdjustmentsClient.ClientID %>");
                var masterTableView = $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView();
                var PlanAdjust_HasChanges = $find("<%= rgCobraAdjustmentsClient.ClientID%>").get_batchEditingManager().hasChanges(masterTableView);
                if (PlanAdjust_HasChanges == true) {
                    ClearBatchEditingChanges($find("<%= rgCobraAdjustmentsClient.ClientID%>"));
                    DeleteNegativeIndexItem($find("<%= rgCobraAdjustmentsClient.ClientID%>"));
                }
                PageMethods.GetCobraAdjustments(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetCobraAdjustmentsSuccess, GetCobraAdjustmentsFailure);
                return false;
            }

            function GetCobraAdjustmentsSuccess(Result) {
                var masterTableView = $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView();
                if (Result.length > 0) {
                    if (Result[0].ErrMsg == "SUCCESS") {
                        masterTableView.set_virtualItemCount(Result[0].CobraAdjustmentsClientRowCount);
                        masterTableView.set_dataSource(Result);
                        masterTableView.dataBind();
                        rgCobraAdjustmentsClient_OnGridCreated($find("<%= rgCobraAdjustmentsClient.ClientID %>"), '');
                        if (masterTableView.get_selectedItems().length == 0)
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(Result[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyCobraAdjustments();
                }
                ClearBatchEditingChanges($find("<%= rgCobraAdjustmentsClient.ClientID %>"));
                rgCobraAdjustmentsClient_OnGridCreated($find("<%= rgCobraAdjustmentsclient.ClientID %>"), '');
                $find("<%= ralpCobraAdjustmentsClient.ClientID %>").hide("<%= tblCobraAdjustmentsClient.ClientID %>");
                return false;
            }

            function GetCobraAdjustmentsFailure(result) {
                $find("<%= ralpCobraAdjustmentsClient.ClientID %>").hide("<%= tblCobraAdjustmentsClient.ClientID %>");
                alert(result.get_message());
                return false;
            }

            function BindEmptyCobraAdjustments() {
                var masterTableView = $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView();
                masterTableView.clearSelectedItems();
                masterTableView.set_virtualItemCount(0);
                masterTableView.set_dataSource(new Array());
                masterTableView.dataBind();
                rgCobraAdjustmentsClient_OnGridCreated($find("<%= rgCobraAdjustmentsClient.ClientID %>"), "");
                return false;
            }

            function imgRefresh_OnClientClick(sender) {
                var rgCobraAdjustmentsClient = $find("<%=rgCobraAdjustmentsClient.ClientID %>");
                var masterTableView = $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView();
                var GridHasChanges = rgCobraAdjustmentsClient.get_batchEditingManager().hasChanges(masterTableView);
                if (GridHasChanges == false) {
                    BindCobraAdjustments();
                }
                else {
                    alert("Please Save or Cancel changes");
                }
                return false;
            }

            function lbShowHideFilter_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgCobraAdjustmentsClient.ClientID %>").get_element(), "lbClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgCobraAdjustmentsClient.ClientID %>").get_element(), "lbClearFilter").style.display = "none";
                    clearFilterCobraAdjustments();

                }
                rgCobraAdjustmentsClient_OnGridCreated($find("<%= rgCobraAdjustmentsClient.ClientID %>"), "");
                return false;
            }

            function lbClearFilter_OnClientClick(sender) {
                clearFilterCobraAdjustments();
                return false;
            }

            function clearFilterCobraAdjustments() {
                var rgCobraAdjustmentsClient = $find("<%= rgCobraAdjustmentsClient.ClientID %>");
                var filterRow = $telerik.$(rgCobraAdjustmentsClient.get_element()).find(".rgFilterRow");

                rgCobraAdjustmentsClient.get_masterTableView().get_filterExpressions().clear();
                $telerik.findElement(filterRow[0], "fid_ssn").value = "";
                $telerik.findElement(filterRow[0], "member_id").value = "";
                $telerik.findControl(filterRow[0], "rdpbillperiod").clear();
                $telerik.findElement(filterRow[0], "billed_amount").value = "";
                $telerik.findElement(filterRow[0], "received_amount").value = "";
                $telerik.findElement(filterRow[0], "first_name").value = "";
                $telerik.findElement(filterRow[0], "LastName").value = "";
                $telerik.findElement(filterRow[0], "memo").value = "";
                filterFuncCobraAdjustments();
                BindCobraAdjustments();
                return false;
            }

            function filterFuncCobraAdjustments() {
                var rgCobraAdjustmentsClient = $find("<%= rgCobraAdjustmentsClient.ClientID %>");
                rgCobraAdjustmentsClient.get_masterTableView().getColumnByUniqueName("fid_ssn").set_filterFunction("StartsWith");
                rgCobraAdjustmentsClient.get_masterTableView().getColumnByUniqueName("member_id").set_filterFunction("StartsWith");
                rgCobraAdjustmentsClient.get_masterTableView().getColumnByUniqueName("bill_period").set_filterFunction("EqualTo");
                rgCobraAdjustmentsClient.get_masterTableView().getColumnByUniqueName("billed_amount").set_filterFunction("EqualTo");
                rgCobraAdjustmentsClient.get_masterTableView().getColumnByUniqueName("received_amount").set_filterFunction("EqualTo");
                rgCobraAdjustmentsClient.get_masterTableView().getColumnByUniqueName("first_name").set_filterFunction("StartsWith");
                rgCobraAdjustmentsClient.get_masterTableView().getColumnByUniqueName("LastName").set_filterFunction("StartsWith");
                rgCobraAdjustmentsClient.get_masterTableView().getColumnByUniqueName("memo").set_filterFunction("StartsWith");
                return false;
            }

            function rgCobraAdjustmentsClient_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                    BindCobraAdjustments();
                }
            }

            function rgCobraAdjustmentsClient_OnGridCreated(sender, args) {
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

                var scrollArea = sender.GridDataDiv;
                if ($telerik.findElement($find("<%= rgCobraAdjustmentsClient.ClientID %>").get_element(), "lbShowHideFilter").innerHTML == "Hide Filter") {
                    var provdecidedHt = browserWinHeight * 0.75;
                }
                else {
                    var provdecidedHt = browserWinHeight * 0.80;
                }

                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (scrollArea != null) {
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgCobraAdjustmentsClient.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgCobraAdjustmentsClient.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        $find("<%= rgCobraAdjustmentsClient.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgCobraAdjustmentsClient.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rgCobraAdjustmentsClient_OnRowDataBound(sender, args) {
                var lblbilledamount = args.get_item().findElement("lblbilledamount");
                if (lblbilledamount != null) {
                    if (args.get_dataItem()["billed_amount"] != null)
                        lblbilledamount.innerHTML = args.get_dataItem()["billed_amount"];
                    else
                        lblbilledamount.innerHTML = "";
                }
                var lblreceivedamount = args.get_item().findElement("lblreceivedamount");
                if (lblreceivedamount != null) {
                    if (args.get_dataItem()["received_amount"] != null)
                        lblreceivedamount.innerHTML = args.get_dataItem()["received_amount"];
                    else
                        lblreceivedamount.innerHTML = "";
                }

                if (args.get_item().findElement("CobraAdjustClientDelCmdClmn") != null) {
                    document.getElementById(args.get_item().findElement("CobraAdjustClientDelCmdClmn").id).setAttribute("cbr_rec_adj_id", args.get_dataItem()["cbr_rec_adj_id"]);
                    document.getElementById(args.get_item().findElement("CobraAdjustClientDelCmdClmn").id).setAttribute("fid_ssn", args.get_dataItem()["fid_ssn"]);
                    document.getElementById(args.get_item().findElement("CobraAdjustClientDelCmdClmn").id).setAttribute("INDEX", args.get_item().get_itemIndexHierarchical());
                    document.getElementById(args.get_item().findElement("CobraAdjustClientDelCmdClmn").id).setAttribute("onclick", "javascript:return Deletefid_ssn(this);");
                }
            }

            function Deletefid_ssn(sender) {
                var masterTableView = $find("<%=rgCobraAdjustmentsClient.ClientID %>").get_masterTableView();
                var cbr_rec_adj_id = sender.getAttribute("cbr_rec_adj_id");
                var fid_ssn = sender.getAttribute("fid_ssn");
                var rgCobraAdjustmentsClient = $find("<%= rgCobraAdjustmentsClient.ClientID%>");
                masterTableView.selectItem(masterTableView.get_dataItems()[sender.getAttribute("INDEX")].get_element());
                if (confirm("Are you sure you want to delete the SSN - " + fid_ssn + "?")) {
                    if (rgCobraAdjustmentsClient.get_batchEditingManager().hasChanges(rgCobraAdjustmentsClient.get_masterTableView()) == false) {
                        CobraAdjustmentsXML = "";
                        CobraAdjustments_XMLForm(cbr_rec_adj_id, '', '', '', '', '', 'DELETE');
                        PageMethods.ManageCobraAdjustmentsXML("<COBRA_ADJUSTMENTS>" + CobraAdjustmentsXML + "</COBRA_ADJUSTMENTS>", ManageCobraAdjustmentsXMLSuccess, ManageCobraAdjustmentsXMLFailure);
                    }
                    else {
                        alert("Please save or cancel the changes");
                    }
                }
                return false;
            }

            function rgCobraAdjustmentsClient_OnBatchEditOpened(sender, args) {
                if (populateAllRec == "N") {
                    if (args.get_columnUniqueName() == "fid_ssn") {
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                            var masterTableView = sender.get_masterTableView();
                            var fid_ssn = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fid_ssn").children[0].innerHTML;
                            $telerik.findControl(args.get_cell(), "rcbSSN").get_items().clear();
                            $telerik.findControl(args.get_cell(), "rcbSSN").clearSelection();
                            $telerik.findControl(args.get_cell(), "rcbSSN").set_text(fid_ssn.trim());
                        }
                        else {
                            $telerik.findControl(args.get_cell(), "rcbSSN").get_items().clear();
                            $telerik.findControl(args.get_cell(), "rcbSSN").clearSelection();
                        }
                    }
                }

                if (populateAllRec == "Y") {
                    var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                    var masterTableView = sender.get_masterTableView();

                    if (args.get_columnUniqueName() == "cbr_rec_adj_id") {
                        var cbr_rec_adj_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "cbr_rec_adj_id").children[0].innerHTML;
                        $telerik.findControl(args.get_cell(), "rtbcbrrecadjid").set_value(cbr_rec_adj_id.trim());
                    }

                    if (args.get_columnUniqueName() == "pty_id") {
                        var pty_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "pty_id").children[0].innerHTML;
                        $telerik.findControl(args.get_cell(), "rtbPtyId").set_value(pty_id.trim());
                    }

                    if (args.get_columnUniqueName() == "fid_ssn") {
                        var fid_ssn = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fid_ssn").children[0].innerHTML;
                        $telerik.findControl(args.get_cell(), "rcbSSN").get_items().clear();
                        $telerik.findControl(args.get_cell(), "rcbSSN").clearSelection();
                        $telerik.findControl(args.get_cell(), "rcbSSN").set_text(fid_ssn.trim());
                        $telerik.findControl(args.get_cell(), "rcbSSN").set_value(masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "pty_id").children[0].innerHTML.trim());
                    }

                    if (args.get_columnUniqueName() == "member_id") {
                        var member_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "member_id").children[0].innerHTML;
                        $telerik.findElement(args.get_cell(), "lblEdtMemberID").innerHTML = member_id;
                    }

                    if (args.get_columnUniqueName() == "bill_period") {
                        var bill_period = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "bill_period").children[0].innerText.trim();
                        $telerik.findControl(args.get_cell(), "rdpbiper").set_selectedDate(new Date(bill_period));
                    }

                    if (args.get_columnUniqueName() == "billed_amount") {
                        var billed_amount = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "billed_amount").children[0].innerText.trim();
                        $telerik.findControl(args.get_cell(), "rtbBilledamount").set_value(billed_amount.trim());
                    }

                    if (args.get_columnUniqueName() == "received_amount") {
                        var received_amount = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "received_amount").children[0].innerText.trim();
                        $telerik.findControl(args.get_cell(), "rtbReceivedamount").set_value(received_amount.trim());
                    }

                    if (args.get_columnUniqueName() == "first_name") {
                        var first_name = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "first_name").children[0].innerHTML;
                        $telerik.findElement(args.get_cell(), "lblEdfirstname").innerHTML = first_name;
                    }

                    if (args.get_columnUniqueName() == "LastName") {
                        var LastName = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "LastName").children[0].innerHTML;
                        $telerik.findElement(args.get_cell(), "lblEdlastname").innerHTML = LastName;
                    }

                    if (args.get_columnUniqueName() == "memo") {
                        var memo = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "memo").children[0].innerHTML;
                        $telerik.findControl(args.get_cell(), "rtbMemo").set_value(memo.trim());
                    }
                }
            }

            function rgCobraAdjustmentsClient_OnBatchEditCellValueChanged(sender, args) {
                if (args.get_row().id.toString().indexOf("-") == -1) {
                    if (args.get_columnUniqueName() == "pty_id" || args.get_columnUniqueName() == "fid_ssn" || args.get_columnUniqueName() == "bill_period" || args.get_columnUniqueName() == "billed_amount" || args.get_columnUniqueName() == "received_amount" || args.get_columnUniqueName() == "memo") {
                        var dataItem = args.get_row().control;
                        var cbr_rec_adj_id = dataItem.getDataKeyValue("cbr_rec_adj_id");
                        var old_fid_ssn = dataItem.getDataKeyValue("fid_ssn");
                        var old_bill_period = "";
                        var old_billed_amount = dataItem.getDataKeyValue("billed_amount");
                        var old_received_amount = dataItem.getDataKeyValue("received_amount");
                        var old_memo = dataItem.getDataKeyValue("memo");
                        var old_pty_id = dataItem.getDataKeyValue("pty_id");
                        if (dataItem.getDataKeyValue("bill_period") != null)
                            old_bill_period = new Date(dataItem.getDataKeyValue("bill_period")).format("MM-dd-yyyy");

                        if (args.get_columnUniqueName() == "pty_id") {
                            var pty_id = args.get_editorValue();
                            var bill_period = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_period"));
                            var billed_amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "billed_amount"));
                            var received_amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "received_amount"));
                            var memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                            var pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pty_id"));
                        }

                        if (args.get_columnUniqueName() == "fid_ssn") {
                            var fid_ssn = args.get_editorValue();
                            var bill_period = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_period"));
                            var billed_amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "billed_amount"));
                            var received_amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "received_amount"));
                            var memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                            var pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pty_id"));
                        }
                        if (args.get_columnUniqueName() == "bill_period") {
                            var bill_period = args.get_editorValue();
                            var fid_ssn = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fid_ssn"));
                            var billed_amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "billed_amount"));
                            var received_amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "received_amount"));
                            var memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                            var pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pty_id"));
                        }
                        if (args.get_columnUniqueName() == "billed_amount") {
                            var billed_amount = args.get_editorValue();
                            var fid_ssn = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fid_ssn"));
                            var bill_period = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_period"));
                            var received_amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "received_amount"));
                            var memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                            var pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pty_id"));
                        }
                        if (args.get_columnUniqueName() == "received_amount") {
                            var received_amount = args.get_editorValue();
                            var fid_ssn = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fid_ssn"));
                            var bill_period = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_period"));
                            var billed_amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "billed_amount"));
                            var memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                            var pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pty_id"));
                        }
                        if (args.get_columnUniqueName() == "memo") {
                            var memo = args.get_editorValue();
                            var fid_ssn = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fid_ssn"));
                            var bill_period = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_period"));
                            var billed_amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "billed_amount"));
                            var received_amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "received_amount"));
                            var pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pty_id"));
                        }
                        var rlbCobraAdjustments = $find("<%= rlbCobraAdjustments.ClientID %>");
                        var matchItem = rlbCobraAdjustments.findItemByValue(cbr_rec_adj_id);
                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(fid_ssn + "|" + bill_period + "|" + billed_amount + "|" + received_amount + "|" + memo + "|" + pty_id);
                            item.set_value(cbr_rec_adj_id);
                            rlbCobraAdjustments.trackChanges();
                            rlbCobraAdjustments.get_items().add(item);
                            rlbCobraAdjustments.commitChanges();
                        }
                        else {
                            if (fid_ssn != old_fid_ssn || bill_period != old_bill_period || billed_amount != old_billed_amount || received_amount != old_received_amount || memo != old_memo || pty_id != old_pty_id) {
                                matchItem.set_text(fid_ssn + "|" + bill_period + "|" + billed_amount + "|" + received_amount + "|" + memo + "|" + pty_id);
                            }
                            else {
                                rlbCobraAdjustments.trackChanges();
                                rlbCobraAdjustments.get_items().remove(matchItem);
                                rlbCobraAdjustments.commitChanges();
                            }
                        }
                    }
                }
            }

            function rgCobraAdjustmentsClient_OnBatchEditOpening(sender, args) {
                if (document.getElementById("<%= hfAllowEdit.ClientID %>").value == "DONTALLOWEDIT")
                    args.set_cancel(true);
            }

            function rgCobraAdjustmentsClient_OnBatchEditClosed(sender, args) {
                if (args.get_columnUniqueName() == "cbr_rec_adj_id") {
                    rgCobraAdjustmentsClient_OnGridCreated($find("<%= rgCobraAdjustmentsClient.ClientID %>"), '');
                }
            }

            function DeleteNegativeIndexItem(sender) {
                var masterTableView = sender.get_masterTableView();
                var itemCount = masterTableView.get_dataItems().length;
                if (itemCount > 0) {
                    for (var itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                        }
                        else
                            break;
                    }
                }
            }

            function ClearBatchEditingChanges(sender) {
                $find("<%= rlbCobraAdjustments.ClientID %>").get_items().clear();
                sender.get_batchEditingManager()._changes = {};
                $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                sender.repaint();
                return false;
            }

            function FormCobraAdjustmentsXML() {
                var result;
                CobraAdjustmentsXML = "";

                //Inserting
                var masterTableView = $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView();
                var rgCobraAdjustmentsClient = $find("<%= rgCobraAdjustmentsClient.ClientID %>");
                var dataItemCount = masterTableView.get_dataItems().length;
                for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                    var dataItem = masterTableView.get_dataItems()[itemIndex];
                    if (dataItem.get_itemIndexHierarchical() < 0) {
                        var pty_id, bill_period, billed_amount, received_amount, memo;
                        pty_id = rgCobraAdjustmentsClient.get_batchEditingManager().getCellValue(dataItem.get_cell("pty_id"));
                        bill_period = rgCobraAdjustmentsClient.get_batchEditingManager().getCellValue(dataItem.get_cell("bill_period"));
                        billed_amount = rgCobraAdjustmentsClient.get_batchEditingManager().getCellValue(dataItem.get_cell("billed_amount"));
                        received_amount = rgCobraAdjustmentsClient.get_batchEditingManager().getCellValue(dataItem.get_cell("received_amount"));
                        memo = rgCobraAdjustmentsClient.get_batchEditingManager().getCellValue(dataItem.get_cell("memo"));
                        CobraAdjustments_XMLForm("", pty_id, bill_period, billed_amount, received_amount, memo, "INSERT");
                    }
                    else
                        break;
                }

                //Updating
                var rlbCobraAdjustments = $find("<%= rlbCobraAdjustments.ClientID %>");
                var listBoxItemCount = rlbCobraAdjustments.get_items().get_count();
                for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                    var item = rlbCobraAdjustments.getItem(listItemIndex);
                    CobraAdjustments_XMLForm(item.get_value(), item.get_text().split("|")[5], item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[3], item.get_text().split("|")[4], "UPDATE");
                }
            }

            function CobraAdjustments_XMLForm(cbr_rec_adj_id, pty_id, bill_period, billed_amount, received_amount, memo, Mode) {
                CobraAdjustmentsXML = CobraAdjustmentsXML + "<COBRA_ADJUST><CBR_REC_ADJ_ID>" + cbr_rec_adj_id + "</CBR_REC_ADJ_ID>";
                CobraAdjustmentsXML = CobraAdjustmentsXML + "<PTY_ID>" + pty_id + "</PTY_ID>";
                if (bill_period == "")
                    CobraAdjustmentsXML = CobraAdjustmentsXML + "<BILL_PERIOD>" + "" + "</BILL_PERIOD>";
                else
                    CobraAdjustmentsXML = CobraAdjustmentsXML + "<BILL_PERIOD>" + new Date(bill_period).format("dd-MMM-yyyy") + "</BILL_PERIOD>";
                if (billed_amount == "")
                    CobraAdjustmentsXML = CobraAdjustmentsXML + "<BILLED_AMOUNT>" + "" + "</BILLED_AMOUNT>";
                else
                    CobraAdjustmentsXML = CobraAdjustmentsXML + "<BILLED_AMOUNT>" + billed_amount + "</BILLED_AMOUNT>";
                if (received_amount == "")
                    CobraAdjustmentsXML = CobraAdjustmentsXML + "<RECEIVED_AMOUNT>" + "" + "</RECEIVED_AMOUNT>";
                else
                    CobraAdjustmentsXML = CobraAdjustmentsXML + "<RECEIVED_AMOUNT>" + received_amount + "</RECEIVED_AMOUNT>";
                CobraAdjustmentsXML = CobraAdjustmentsXML + "<MEMO>" + memo + "</MEMO>";
                CobraAdjustmentsXML = CobraAdjustmentsXML + "<OP_MODE>" + Mode + "</OP_MODE></COBRA_ADJUST>"

            }

            function addNewRecordCobraAdjust_OnClientClick(sender) {
                var rgCobraAdjustmentsClient = $find("<%= rgCobraAdjustmentsClient.ClientID %>");
                var lbShowHideFilter = $telerik.findElement($find("<%= rgCobraAdjustmentsClient.ClientID %>").get_element(), "lbShowHideFilter");
                if (lbShowHideFilter.innerHTML == "Hide Filter") {
                    alert("Please Hide Filter");
                    return false;
                }
                else {
                    IsInsert = true;
                    rgCobraAdjustmentsClient.clearSelectedItems();
                    rgCobraAdjustmentsClient.get_batchEditingManager().addNewRecord(rgCobraAdjustmentsClient.get_masterTableView());
                    return false;
                }

                if ($find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                    rgCobraAdjustmentsClient.clearSelectedItems();
                    rgCobraAdjustmentsClient.ClientSettings.AllowRowSelect = false;
                    rgCobraAdjustmentsClient.get_batchEditingManager().addNewRecord(rgCobraAdjustmentsClient.get_masterTableView());
                }
                else {
                    alert("Please select SSN");
                }
                rgCobraAdjustmentsClient_OnGridCreated($find("<%= rgCobraAdjustmentsClient.ClientID%>"), '');
                return false;
            }

            function ibDescSaveChanges_OnClientClick(sender) {
                var currEditRow;
                currEditRow = $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_batchEditingManager().get_currentlyEditedRow();
                if (currEditRow == null) {
                    var rgCobraAdjustmentsClient = $find("<%= rgCobraAdjustmentsClient.ClientID %>");
                    var masterTableView = $find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView();
                    var result;
                    var GridHasChanges = rgCobraAdjustmentsClient.get_batchEditingManager().hasChanges(masterTableView);
                    if (GridHasChanges == true) {
                        result = FormCobraAdjustmentsXML();
                        if (result == false) {
                            return false;
                        }
                        PageMethods.ManageCobraAdjustmentsXML("<COBRA_ADJUSTMENTS>" + CobraAdjustmentsXML + "</COBRA_ADJUSTMENTS>", ManageCobraAdjustmentsXMLSuccess, ManageCobraAdjustmentsXMLFailure);
                    }
                    else {
                        alert("No Changes to Save");
                    }
                    return false;
                }
                else {
                    return false;
                }
            }

            function ibDescCancelChanges_OnClientClick(sender) {
                var rgCobraAdjustmentsClient = $find("<%= rgCobraAdjustmentsClient.ClientID %>");
                var GridHasChanges = rgCobraAdjustmentsClient.get_batchEditingManager().hasChanges(rgCobraAdjustmentsClient.get_masterTableView());
                if (GridHasChanges == true) {
                    if (confirm("There are unsaved changes.Are you sure you want to continue?") == false) {
                        return false;
                    }
                    else {
                        BindCobraAdjustments();
                        return false;
                    }
                }
                else {
                    DeleteNegativeIndexItem(rgCobraAdjustmentsClient);
                    BindCobraAdjustments();
                    return false;
                }
            }

            function ManageCobraAdjustmentsXMLSuccess(result) {
                if (result.split("|")[0] == "ERROR") {
                    alert(result.split("|")[1]);
                }
                else {
                    BindCobraAdjustments();
                }
            }

            function ManageCobraAdjustmentsXMLFailure(result) {
                alert(result.get_message());
            }

            function rbGetAdjustments_OnClientClicking(sender, args) {
                var rgCobraAdjustmentsClient = $find("<%= rgCobraAdjustmentsClient.ClientID %>");
                var filterRow = $telerik.$(rgCobraAdjustmentsClient.get_element()).find(".rgFilterRow");
                var fid_ssn = $telerik.findElement(filterRow[0], "fid_ssn");
                var member_id = $telerik.findElement(filterRow[0], "member_id");
                var bill_period = $telerik.findControl(filterRow[0], "rdpbillperiod");
                var billed_amount = $telerik.findElement(filterRow[0], "billed_amount");
                var received_amount = $telerik.findElement(filterRow[0], "received_amount");
                var first_name = $telerik.findElement(filterRow[0], "first_name");
                var LastName = $telerik.findElement(filterRow[0], "LastName");
                var memo = $telerik.findElement(filterRow[0], "memo");
                if (fid_ssn.value == "" && member_id.value == "" && bill_period.value == "" && billed_amount.value == "" && received_amount.value == "" && first_name.value == "" && LastName.value == "" && memo.value == "") {
                    alert("Please enter any one filter criteria.");
                    args.set_cancel(true);
                }
                else {
                    BindCobraAdjustments();
                }
                return false;
            }

            function rgCobraAdjustmentsClient_OnKeyDown(sender, evt) {
                // F8 Shortcut
                if (evt.keyCode == 119) {
                    document.activeElement.blur();
                    setTimeout(function () { $telerik.findElement($find("<%= rgCobraAdjustmentsClient.ClientID %>").get_element(), "rbGetAdjustments").click(); }, 50);
                }
                // F4 Shortcut
                else if (evt.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        evt.preventDefault();
                        var rgCobraAdjustmentsClient = $find("<%= rgCobraAdjustmentsClient.ClientID %>");
                        rgCobraAdjustmentsClient.get_batchEditingManager()._tryClosedEdits;
                        if (rgCobraAdjustmentsClient.get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                            return false;
                        }
                        populateAllRec = "Y";
                        rgCobraAdjustmentsClient.get_masterTableView().fireCommand("InitInsert", "");
                        populateAllRec = "N";
                    }
                }
                // F6 Shortcut
                else if (evt.keyCode == '<%= Resources.ShortCutKeys.AddNewRecord %>') {
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        evt.preventDefault();
                        if ($find("<%= rgCobraAdjustmentsClient.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            var rgCobraAdjustmentsClient = $find("<%= rgCobraAdjustmentsClient.ClientID %>");
                            rgCobraAdjustmentsClient.clearSelectedItems();
                            rgCobraAdjustmentsClient.ClientSettings.AllowRowSelect = false;
                            rgCobraAdjustmentsClient.get_batchEditingManager().addNewRecord(rgCobraAdjustmentsClient.get_masterTableView());
                        }
                        else {
                            alert("Please slect SSN");
                        }
                    }
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function imgHotKeys_OnMouseOver(sender, args) {
                var grid = sender.id.split("_")[0];
                var radToolTip = $find("<%= ucHotKeys.ClientID %>" + "_rtHotKey");
                radToolTip.show();
                $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                if (grid == "rgCobraAdjustmentsClient") {
                    ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N');
                }
            }

        </script>
    </telerik:RadScriptBlock>
    <uc:ucHotKeys ID="ucHotKeys" runat="server" />
    <div>
        <table id="tblCobraAdjustmentsClient" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCobraAdjustmentsClient" runat="server" Width="100%" AllowSorting="true"
                        AutoGenerateColumns="false" AllowFilteringByColumn="true" AllowPaging="true"
                        PageSize="100" PagerStyle-AlwaysVisible="true" GroupPanelPosition="Top" GridLines="None"
                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" AllowMultiColumnSorting="true"
                        OnkeyDown="return rgCobraAdjustmentsClient_OnKeyDown(this,event);">
                        <ClientSettings>
                            <ClientEvents OnCommand="rgCobraAdjustmentsClient_OnCommand" OnGridCreated="rgCobraAdjustmentsClient_OnGridCreated"
                                OnRowDataBound="rgCobraAdjustmentsClient_OnRowDataBound" OnBatchEditOpened="rgCobraAdjustmentsClient_OnBatchEditOpened"
                                OnBatchEditOpening="rgCobraAdjustmentsClient_OnBatchEditOpening" OnBatchEditClosed="rgCobraAdjustmentsClient_OnBatchEditClosed"
                                OnBatchEditCellValueChanged="rgCobraAdjustmentsClient_OnBatchEditCellValueChanged" />
                            <Scrolling UseStaticHeaders="true" AllowScroll="true" ScrollHeight="120px" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                            InsertItemPageIndexAction="ShowItemOnCurrentPage" Width="100%" EditMode="Batch"
                            ClientDataKeyNames="cbr_rec_adj_id, fid_ssn, bill_period, billed_amount, received_amount, first_name, LastName, memo,pty_id, member_id">
                            <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                            <CommandItemSettings AddNewRecordText="Add Cobra Adjustments" RefreshText="" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="ibaddNewRecordCobraAdjust" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                OnClientClick="return addNewRecordCobraAdjust_OnClientClick(this);" ToolTip="Add Cobra Adjustment" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lbaddNewRecordCobraAdjust" runat="server" Text="Add Cobra Adjustment"
                                                CommandName="InitInsert" SkinID="NoBold" OnClientClick="return addNewRecordCobraAdjust_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td style="width: 40px; white-space: nowrap" align="left">
                                            <asp:ImageButton ID="DescSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                ToolTip="Save Changes" OnClientClick="return ibDescSaveChanges_OnClientClick(this)" />
                                        </td>
                                        <td style="width: 10px; white-space: nowrap;" align="left">
                                            <asp:LinkButton ID="lnkDescSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibDescSaveChanges_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </td>
                                        <td style="width: 20px" align="left">
                                            <asp:ImageButton ID="DescCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                ToolTip="Cancel Changes" OnClientClick="return ibDescCancelChanges_OnClientClick(this)" />
                                        </td>
                                        <td align="left" style="width: 23000px; white-space: nowrap;">
                                            <asp:LinkButton ID="lnkDescCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibDescCancelChanges_OnClientClick(this)">
                                            </asp:LinkButton>
                                            &nbsp;
                                            <telerik:RadButton ID="rbGetAdjustments" runat="server" Text="Get Adjustments(F8)"
                                                OnClientClicking="rbGetAdjustments_OnClientClicking" AutoPostBack="false">
                                            </telerik:RadButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lbClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                Visible="true" OnClientClick="return lbClearFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lbShowHideFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                Visible="true" OnClientClick="return lbShowHideFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 25px">
                                            <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" OnClientClick="return imgRefresh_OnClientClick(this)" ToolTip="Refresh"
                                                CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn DataField="cbr_rec_adj_id" FilterControlAltText="Filter cbr_rec_adj_id column"
                                    HeaderText="" UniqueName="cbr_rec_adj_id" Display="false">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbcbrrecadjid" runat="server" Width="0px">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #= cbr_rec_adj_id #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="pty_id" UniqueName="pty_id" Display="true"
                                    HeaderText="Ptyid">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPtyId" runat="server" Width="60px" Enabled="false">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                               #= pty_id#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="0px" Wrap="false" />
                                    <ItemStyle VerticalAlign="Top" Width="0px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="fid_ssn" HeaderText="SSN" UniqueName="fid_ssn"
                                    SortExpression="fid_ssn" FilterControlAltText="Filter fid_ssn column" FilterControlWidth="75%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbSSN" EnableLoadOnDemand="true" AppendDataBoundItems="true"
                                            Height="200px" EnableVirtualScrolling="true" EmptyMessage="" runat="server"
                                            OnKeyDown="return rcbSSN_OnKeyDown(this,event);" DataValueField="pty_id" TabIndex="1"
                                            Width="90%" AutoPostBack="false" DropDownWidth="500px"
                                            OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting" OnClientItemsRequested="rcbSSN_OnClientItemsRequested"
                                            OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed" EnableTextSelection="true"
                                            ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbSSN_OnClientKeyPressing">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 120px;">
                                                            <asp:Label ID="lblHdrSSN" runat="server" Text="SSN"></asp:Label>
                                                        </td>
                                                        <td style="width: 120px">
                                                            <asp:Label ID="lblHdrMemberID" runat="server" Text="Member ID"></asp:Label>
                                                        </td>
                                                        <td style="width: 130px;">
                                                            <asp:Label ID="lblHdrFirstName" runat="server" Text="First Name"></asp:Label>
                                                        </td>
                                                        <td>
                                                            <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 120px; ">
                                                                 #= Text #
                                                            </td> 
                                                            <td align="left" style="width: 120px; ">
                                                                #= Attributes.member_id #
                                                            </td>
                                                             <td align="left" style="width: 130px; " >
                                                                 #= Attributes.first_name #     
                                                            </td>
                                                             <td align="left">
                                                                 #= Attributes.name #     
                                                            </td>
                                                        </tr>
                                                     </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="../wsCobra.asmx" Method="GetCobraSSN">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblSSNadjust" runat="server" Text="*" ForeColor="Red" />
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvssn" runat="server" ControlToValidate="rcbSSN"
                                            ValidateEmptyText="true" ValidationGroup="vgCobraAdjustmentsClientWindow" Display="Dynamic"
                                            ErrorMessage="Please Enter SSN" ForeColor="Red" />
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #= fid_ssn #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="15%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="member_id" HeaderText="Member ID" UniqueName="member_id"
                                    SortExpression="member_id" FilterControlAltText="Filter member_id column" FilterControlWidth="75%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEdtMemberID" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #= member_id #                                        
                                    </ClientItemTemplate>                                    
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="10%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="bill_period" HeaderText="Bill Period" FilterControlAltText="Filter bill_period column"
                                    AllowSorting="true" SortExpression="bill_period" UniqueName="bill_period" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataType="System.DateTime">
                                    <ClientItemTemplate>
                                        #= bill_period #
                                    </ClientItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadDatePicker ID="rdpbillperiod" runat="server" Width="90%" MinDate="01-01-1990"
                                            MaxDate="01-01-3000" DatePopupButton-Visible="false">
                                            <DateInput ID="dibillperiod" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey" ClientEvents-OnBlur="rdpbillperiod_OnBlur">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <script type="text/javascript">
                                            function rdpbillperiod_OnBlur(sender, args) {
                                                if (sender.get_value() != "") {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                    tableView.filter("bill_period", date, "EqualTo");
                                                }
                                                else {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    var date = sender.get_selectedDate();
                                                    tableView.filter("bill_period", date, "NoFilter");
                                                }
                                            }
                                        </script>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpbiper" runat="server" Width="90%" MinDate="01-01-1990"
                                            MaxDate="01-01-3000">
                                            <DateInput ID="dibiper" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"  OnKeyDown="return rdpbiper_OnKeyDown(this,event);">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblbillperiodadjust" runat="server" Text="*" ForeColor="Red" />
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvbillperiod" runat="server" ControlToValidate="rdpbiper"
                                            ValidationGroup="vgCobraAdjustmentsClientWindow" ValidateEmptyText="true" Display="Dynamic"
                                            ErrorMessage="Please Enter billperiod" ForeColor="Red" />
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="13%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="13%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="billed_amount" HeaderText="Billed" UniqueName="billed_amount"
                                    SortExpression="billed_amount" FilterControlAltText="Filter billed_amount column"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblbilledamount" runat="server" SkinID="NoBold">
                                        </asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbBilledamount" runat="server" TabIndex="3" Width="95%"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" EnabledStyle-HorizontalAlign="Right"
                                            OnKeyDown="return rtbBilledamount_OnKeyDown(this,event);" />
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="8%" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="8%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="received_amount" HeaderText="Received" UniqueName="received_amount"
                                    SortExpression="received_amount" FilterControlAltText="Filter received_amount column"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbReceivedamount" runat="server" TabIndex="4" Width="95%"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" align="right" EnabledStyle-HorizontalAlign="Right"
                                            OnKeyDown="return rtbReceivedamount_OnKeyDown(this,event);" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblreceivedamount" runat="server" SkinID="NoBold">
                                        </asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="8%" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="8%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="first_name" HeaderText="First Name" UniqueName="first_name"
                                    SortExpression="first_name" FilterControlAltText="Filter first_name column" FilterControlWidth="75%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEdfirstname" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                          #= first_name #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="15%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="LastName" HeaderText="Last Name" UniqueName="LastName"
                                    SortExpression="LastName" FilterControlAltText="Filter LastName column" FilterControlWidth="75%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEdlastname" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                          #= LastName #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="15%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="memo" HeaderText="Memo" UniqueName="memo"
                                    SortExpression="memo" FilterControlAltText="Filter memo column" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbMemo" runat="server" TabIndex="7" TextMode="MultiLine"
                                            Style="white-space: nowrap;" Width="227px" Height="50px" MaxLength="4000" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            OnKeyDown="return rtbMemo_OnKeyDown(this,event);" />
                                        <asp:Label ID="lblmemoadjust" runat="server" Text="*" ForeColor="Red" />
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvmemo" runat="server" ControlToValidate="rtbmemo"
                                            ValidationGroup="vgCobraAdjustmentsClientWindow" ValidateEmptyText="true" Display="Dynamic"
                                            ErrorMessage="Please Enter Memo" ForeColor="Red" />
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                          #= memo #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="23%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="23%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="CobraAdjustClientDelCmdClmn"
                                    FilterControlAltText="Filter DelCobraAdjust column">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <telerik:RadListBox ID="rlbCobraAdjustments" runat="server" Style="display: none;">
                    </telerik:RadListBox>
                    <asp:HiddenField ID="hfAllowEdit" runat="server" />
                    <asp:HiddenField ID="hfReqContext" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
