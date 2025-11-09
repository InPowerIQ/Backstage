<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CCIEdits.aspx.vb" Inherits="PM_CCIEdits" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCCIEdits" runat="server">
    <telerik:RadScriptManager ID="rsmCCIEdits" runat="server" EnablePageMethods="true"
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
    <telerik:RadAjaxManager ID="ramCCIEdits" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rbImportTextFiles">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblCCIEdits" LoadingPanelID="ralpCCIEdits" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCCIEdits" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbPTPCoding" runat="server">
        <script type="text/javascript">
            var browserWinHeight, modePTPPairs, modeMod59Excp, alertFlag = "YES", restrictPTPEditOnCommand = "Y", selFirstPTPPairs = "Y", selFirstMod59Exp = "Y";

            function pageLoad() {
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
                var tabStrip = $find("<%= rtsCCIEdits.ClientID %>");
                if (tabStrip != null) {
                    if (tabStrip.get_selectedTab().get_value() == "ViewPTPPairs") {
                        BindEmptyPTPRecords();
                        BindRecordPTPEdits();
                        var rgPTPEdits = $find("<%= rgPTPEdits.ClientID %>");
                        rgPTPEdits.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgPTPEdits.get_element(), "lbClearFilter").style.display = "none";
                    }
                }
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

            function rtsCCIEdits_OnClientTabSelected(sender, args) {
                var SelTab = sender.get_selectedTab().get_value();
                if (SelTab == "ViewCCIMod") {
                    var rgMod59Exceptions = $find("<%= rgMod59Exceptions.ClientID%>");
                    ClearMod59ExceptionFilter();
                    rgMod59Exceptions.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgMod59Exceptions.get_element(), "lbModExpClearFilter").style.display = "none";
                    $telerik.findElement(rgMod59Exceptions.get_element(), "lbModExpShowHideFilter").innerHTML = "Show Filter";
                }
                else if (SelTab == "ViewPTPPairs") {
                    BindEmptyPTPRecords();
                    clearFilterPTPEdits();
                    BindRecordPTPEdits();
                    var rgPTPEdits = $find("<%= rgPTPEdits.ClientID %>");
                    rgPTPEdits.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgPTPEdits.get_element(), "lbClearFilter").style.display = "none";
                    $telerik.findElement(rgPTPEdits.get_element(), "lbShowHideFilter").innerHTML = "Show Filter";
                }
            }


            // To assign Grid height for PTPEdits Grid
            function rgPTPEdits_OnGridCreated(sender, args) {
                if (sender != null) {
                    var scrollArea = sender.GridDataDiv;
                    var providecideHt = browserWinHeight - 230;
                    if (scrollArea != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (providecideHt > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else
                            scrollArea.style.height = providecideHt + "px";
                    }
                }
            }

            // Calling GetRecordPTPEdits grid Page methods
            function BindRecordPTPEdits() {
                var masterTableView = $find("<%= rgPTPEdits.ClientID %>").get_masterTableView();
                if (masterTableView != null) {
                    $find("<%= ralpCCIEdits.ClientID %>").show("<%= tblCCIEdits.ClientID %>");
                    PageMethods.GetRecordPTPEdits(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetRecordPTPEditsSuccess, GetRecordPTPEditsFailure);
                }
                return false;
            }

            function GetRecordPTPEditsSuccess(retList) {
                var masterTableView = $find("<%= rgPTPEdits.ClientID %>").get_masterTableView();

                if (retList.length > 0) {
                    if (retList[0].ErrMsg == "SUCCESS") {

                        masterTableView.set_virtualItemCount(retList[0].ptpEditsRowCount);
                        masterTableView.set_dataSource(retList);
                        masterTableView.dataBind();

                        if (document.getElementById("<%= hfSelInsertPTPPairsID.ClientID %>").value != "")
                            document.getElementById("<%= hfSelInsertPTPPairsID.ClientID %>").value = ""

                        if (selFirstPTPPairs == "Y") {
                            masterTableView.clearSelectedItems();
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                    }
                    else {
                        $find("<%= ralpCCIEdits.ClientID %>").hide("<%= tblCCIEdits.ClientID %>");
                        alert(retList[0].ErrMsg);
                        return false;
                    }
                }
                else {
                    BindEmptyPTPRecords();
                }
                selFirstPTPPairs = "Y";
                rgPTPEdits_OnGridCreated($find("<%= rgPTPEdits.ClientID %>"), "");
                $find("<%= ralpCCIEdits.ClientID %>").hide("<%= tblCCIEdits.ClientID %>");
                return false;
            }

            function GetRecordPTPEditsFailure(result) {
                $find("<%= ralpCCIEdits.ClientID %>").hide("<%= tblCCIEdits.ClientID %>");
                alert(result.get_message());
                return false;
            }

            // To assign empty Grid
            function BindEmptyPTPRecords() {
                var masterTableView = $find("<%= rgPTPEdits.ClientID %>").get_masterTableView();
                masterTableView.set_virtualItemCount(0);
                masterTableView.set_dataSource(new Array());
                masterTableView.dataBind();
                rgPTPEdits_OnGridCreated($find("<%= rgPTPEdits.ClientID %>"), "");
                return false;
            }

            function rgPTPEdits_OnRowDataBound(sender, args) {
                if (args.get_dataItem()["codePairID"] == document.getElementById("<%= hfSelInsertPTPPairsID.ClientID %>").value && selFirstPTPPairs == "Y") {
                    selFirstPTPPairs = "N";
                    var masterTableView = sender.get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.selectItem(args.get_item().get_element());
                }
            }

            function rgPTPEdits_OnCommand(sender, args) {
                args.set_cancel(true);
                var editedIndex = args.get_commandArgument();
                var selectedItemIndex = "";
                if ((args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") && restrictPTPEditOnCommand == "Y") {
                    BindRecordPTPEdits();
                }
                if (args.get_commandName() == "Edit") {
                    var masterTableView = $find("<%= rgPTPEdits.ClientId %>").get_masterTableView();
                    var delDate = masterTableView.get_dataItems()[editedIndex].get_dataItem()["delDate"];

                    if (masterTableView.get_selectedItems().length > 0) {
                        selectedItemIndex = masterTableView.get_selectedItems()[0].get_itemIndex();
                    }

                    if (selectedItemIndex != editedIndex) {
                        masterTableView.clearSelectedItems();
                        masterTableView.get_dataItems()[editedIndex].set_selected(true);
                    }


                    $find("<%= rtbPrimaryCPT.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["code1"]);
                    $find("<%= rtbSecondaryCPT.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["code2"]);
                    $find("<%= rtbEffDate.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["effDate"]);
                    $find("<%= rtbDelDate.ClientID %>").set_value(delDate);
                    $find("<%= rtbMod.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["modifier"]);
                    $find("<%= rtbRationale.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["ptpEditRationale"]);
                    document.getElementById("<%= cbActiveFlag.ClientID %>").checked = masterTableView.get_dataItems()[editedIndex].get_dataItem()["userActiveFlag"];
                    document.getElementById("<%= cbUserAdded.ClientID %>").checked = masterTableView.get_dataItems()[editedIndex].get_dataItem()["userAddedFlag"];

                    $find("<%= rtbLastImpDate.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["lastImportDate"]);

                    $find("<%= rcbPrimaryCPT.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["code1"]);
                    $find("<%= rcbSecondaryCPT.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["code2"]);
                    $find("<%= rdpEffDate.ClientID %>").set_selectedDate(new Date(masterTableView.get_dataItems()[editedIndex].get_dataItem()["effDate"]));
                    $find("<%= rdpLastImpDate.ClientID %>").set_selectedDate(new Date(masterTableView.get_dataItems()[editedIndex].get_dataItem()["lastImportDate"]));

                    document.getElementById("tdPrimaryCPTComboBox").style.display = "none";
                    document.getElementById("tdPrimaryCPTTextBox").style.display = "";
                    document.getElementById("tdSecondaryCPTComboBox").style.display = "none";
                    document.getElementById("tdSecondaryCPTTextBox").style.display = "";
                    document.getElementById("tdEffDatePicker").style.display = "none";
                    document.getElementById("tdEffDateTextBox").style.display = "";
                    document.getElementById("tdDelDatePicker").style.display = "none";
                    document.getElementById("tdDelDateTextBox").style.display = "";
                    document.getElementById("<%= rtbMod.ClientID %>").readOnly = true;
                    document.getElementById("<%= rtbRationale.ClientID %>").readOnly = true;
                    document.getElementById("<%= lblrfRationale.ClientID %>").style.display = "none";
                    document.getElementById("<%= cbUserAdded.ClientID %>").disabled = true;
                    document.getElementById("tdLastImpDatePicker").style.display = "none";
                    document.getElementById("tdLastImpDateTextBox").style.display = "";



                    modePTPPairs = "CPTEdit";
                    $find("<%= rwPTPEdits.ClientID %>").set_title("Edit PTP Pairs")
                    $find("<%= rwPTPEdits.ClientID %>").show();
                }
                return false;
            }

            function lbClearFilter_OnClientClick(sender) {
                clearFilterPTPEdits();
                BindRecordPTPEdits();
                return false;
            }

            function clearFilterPTPEdits() {
                var rgPTPEdits = $find("<%= rgPTPEdits.ClientID %>");
                var filterRow = $telerik.$(rgPTPEdits.get_element()).find(".rgFilterRow");
                rgPTPEdits.get_masterTableView().get_filterExpressions().clear();
                $telerik.findElement(filterRow[0], "code1").value = "";
                $telerik.findElement(filterRow[0], "code2").value = "";
                $telerik.findElement(filterRow[0], "effDate").value = "";
                $telerik.findElement(filterRow[0], "delDate").value = "";
                $telerik.findElement(filterRow[0], "modifier").value = "";
                $telerik.findElement(filterRow[0], "ptpEditRationale").value = "";
                var rcbUserActiveFlag = $telerik.findControl(filterRow[0], "rcbUserActiveFlag");
                if (rcbUserActiveFlag.get_value() != "All") {
                    restrictPTPEditOnCommand = "N";
                    rcbUserActiveFlag.findItemByText("All").select();
                }
                var rcbUserAddedFlag = $telerik.findControl(filterRow[0], "rcbUserAddedFlag");
                if (rcbUserAddedFlag.get_value() != "All") {
                    restrictPTPEditOnCommand = "N";
                    rcbUserAddedFlag.findItemByText("All").select();
                }
                $telerik.findElement(filterRow[0], "lastImportDate").value = "";
                filterFuncPTPEdits();
                restrictPTPEditOnCommand = "Y";
                return false;
            }

            function filterFuncPTPEdits() {
                var rgPTPEdits = $find("<%= rgPTPEdits.ClientID %>");
                rgPTPEdits.get_masterTableView().getColumnByUniqueName("code1").set_filterFunction("StartsWith");
                rgPTPEdits.get_masterTableView().getColumnByUniqueName("code2").set_filterFunction("StartsWith");
                rgPTPEdits.get_masterTableView().getColumnByUniqueName("effDate").set_filterFunction("EqualTo");
                rgPTPEdits.get_masterTableView().getColumnByUniqueName("delDate").set_filterFunction("EqualTo");
                rgPTPEdits.get_masterTableView().getColumnByUniqueName("modifier").set_filterFunction("StartsWith");
                rgPTPEdits.get_masterTableView().getColumnByUniqueName("ptpEditRationale").set_filterFunction("StartsWith");
                rgPTPEdits.get_masterTableView().getColumnByUniqueName("lastImportDate").set_filterFunction("EqualTo");
                return false;
            }

            function lbShowHideFilter_OnClientClick(sender) {
                var rgPTPEdits = $find("<%= rgPTPEdits.ClientID %>");
                if (sender.innerHTML == "Show Filter") {
                    sender.innerHTML = "Hide Filter";
                    rgPTPEdits.get_masterTableView().showFilterItem();
                    $telerik.findElement(rgPTPEdits.get_element(), "lbClearFilter").style.display = "";
                }
                else {
                    sender.innerHTML = "Show Filter";
                    rgPTPEdits.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgPTPEdits.get_element(), "lbClearFilter").style.display = "none";
                    clearFilterPTPEdits();
                    BindRecordPTPEdits();
                }
                return false;
            }

            function imgRefresh_OnClientClick(sender) {
                BindRecordPTPEdits();
                return false;
            }

            function rcb_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13") || (args.get_domEvent().keyCode == "10")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }



            function rbCancelPTPEdit_OnClientClicked(sender, args) {
                modePTPPairs = "";
                var rcbPrimaryCPT = $find("<%= rcbPrimaryCPT.ClientID %>");
                var rcbSecondaryCPT = $find("<%= rcbSecondaryCPT.ClientID %>");
                rcbPrimaryCPT.clearSelection();
                rcbPrimaryCPT.clearItems();
                rcbSecondaryCPT.clearSelection();
                rcbSecondaryCPT.clearItems();
                $find("<%= rwPTPEdits.ClientID %>").close();
            }

            function rbSavePTPEdit_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgPTPEditsWindow")) {
                    args.set_cancel(true);
                    return false;
                }
                $find("<%= ralpCCIEdits.ClientID %>").show("<%= rwPTPEdits.ClientID %>_C");
                if (modePTPPairs == "CPTEdit") {
                    selFirstPTPPairs = "Y";
                    document.getElementById("<%= hfSelInsertPTPPairsID.ClientID %>").value = $find("<%= rgPTPEdits.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("codePairID");
                    PageMethods.ManageRecordPTPEdits("UPDATE", $find("<%= rgPTPEdits.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("codePairID"), "", "", "", "", "", "", (document.getElementById("<%= cbActiveFlag.ClientID %>").checked == true ? "Y" : "N"), (document.getElementById("<%= cbUserAdded.ClientID %>").checked == true ? "Y" : "N"), "", ManageRecordPTPEditsSuccess, ManageRecordPTPEditsFailure);
                }
                else if (modePTPPairs = "CPTInsert") {
                    selFirstPTPPairs = "Y";
                    var primaryCPT = $find("<%= rcbPrimaryCPT.ClientID %>").get_text();
                    var secondaryCPT = $find("<%= rcbSecondaryCPT.ClientID %>").get_text();
                    var effDate = $find("<%= rdpEffDate.ClientID %>").get_selectedDate().format("yyyyMMdd");
                    var delDate = $find("<%= rdpDelDate.ClientID %>").get_selectedDate();
                    if (delDate != null)
                        delDate = delDate.format("yyyyMMdd");
                    else
                        delDate = "";
                    var modifier = $find("<%= rtbMod.ClientID %>").get_value();
                    var rationale = $find("<%= rtbRationale.ClientID %>").get_value();
                    var activeFlag = document.getElementById("<%= cbActiveFlag.ClientID %>").checked == true ? "Y" : "N";
                    var userAddedFlag = document.getElementById("<%= cbUserAdded.ClientID %>").checked == true ? "Y" : "N";
                    var lastImpDate = $find("<%= rdpLastImpDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                    PageMethods.ManageRecordPTPEdits("INSERT", "", primaryCPT, secondaryCPT, effDate, delDate, modifier, rationale, activeFlag, userAddedFlag, lastImpDate, ManageRecordPTPEditsSuccess, ManageRecordPTPEditsFailure);
                }
                return false;
            }

            function ManageRecordPTPEditsSuccess(retVal) {
                $find("<%= ralpCCIEdits.ClientID %>").hide("<%= rwPTPEdits.ClientID %>_C");
                if (retVal.split("|")[0] == "SUCCESS") {
                    $find("<%= rwPTPEdits.ClientID %>").close();
                    document.getElementById("<%= hfSelInsertPTPPairsID.ClientID %>").value = retVal.split("|")[1];
                    BindRecordPTPEdits();
                }
                else {
                    alert(retVal.split("|")[1]);
                }
                return false;
            }

            function ManageRecordPTPEditsFailure(result) {
                $find("<%= ralpCCIEdits.ClientID %>").hide("<%= rwPTPEdits.ClientID %>_C");
                alert(result.get_message());
                return false;
            }

            function addNewRecordPTPEdits_OnClientClick(sener) {
                modePTPPairs = "CPTInsert";
                var masterTableView = $find("<%= rgPTPEdits.ClientId %>").get_masterTableView();

                document.getElementById("tdPrimaryCPTComboBox").style.display = "";
                document.getElementById("tdPrimaryCPTTextBox").style.display = "none";

                document.getElementById("tdSecondaryCPTComboBox").style.display = "";
                document.getElementById("tdSecondaryCPTTextBox").style.display = "none";

                document.getElementById("tdEffDatePicker").style.display = "";
                document.getElementById("tdEffDateTextBox").style.display = "none";

                document.getElementById("tdDelDatePicker").style.display = "";
                document.getElementById("tdDelDateTextBox").style.display = "none";

                document.getElementById("<%= rtbMod.ClientID %>").readOnly = false;
                document.getElementById("<%= rtbRationale.ClientID %>").readOnly = false;
                document.getElementById("<%= lblrfRationale.ClientID %>").style.display = "";
                document.getElementById("<%= cbUserAdded.ClientID %>").disabled = false;
                document.getElementById("tdLastImpDatePicker").style.display = "";
                document.getElementById("tdLastImpDateTextBox").style.display = "none";

                $find("<%= rcbPrimaryCPT.ClientID %>").set_text("");
                $find("<%= rcbPrimaryCPT.ClientID %>").set_value("");
                $find("<%= rcbSecondaryCPT.ClientID %>").set_text("");
                $find("<%= rcbSecondaryCPT.ClientID %>").set_value("");
                $find("<%= rdpEffDate.ClientID %>").set_selectedDate(null);
                $find("<%= rdpDelDate.ClientID %>").set_selectedDate(null);
                $find("<%= rtbMod.ClientID %>").set_value("");
                $find("<%= rtbRationale.ClientID %>").set_value("");
                document.getElementById("<%= cbActiveFlag.ClientID %>").checked = false;
                document.getElementById("<%= cbUserAdded.ClientID %>").checked = true;
                $find("<%= rdpLastImpDate.ClientID %>").set_selectedDate(null);
                $find("<%= rwPTPEdits.ClientID %>").set_title("Add PTP Pairs");
                $find("<%= rwPTPEdits.ClientID %>").show();
                return false;
            }

            function rcb_OnClientItemsRequested(sender, args) {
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

            function rcbCPT_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbCPT_OnClientDropDownOpened(sender, args) {
                sender.requestItems();
            }

            function rwPTPEdits_OnClientClose(sender, args) {
                modePTPPairs = "";
                var rcbPrimaryCPT = $find("<%= rcbPrimaryCPT.ClientID %>");
                var rcbSecondaryCPT = $find("<%= rcbSecondaryCPT.ClientID %>");
                rcbPrimaryCPT.clearSelection();
                rcbPrimaryCPT.clearItems();
                rcbSecondaryCPT.clearSelection();
                rcbSecondaryCPT.clearItems();
                $find("<%= rwPTPEdits.ClientID %>").close();
            }

            function rcbCPT_OnClientDropDownClosed(sender, args) {
                Page_ClientValidate("vgPTPEditsWindow");
            }

            function rcbCPT_OnclientSelectedIndexChanged(sender, args) {
                Page_ClientValidate("vgPTPEditsWindow");
            }

            function cvPrimaryCPT_ClientValidationFunction(sender, args) {
                var rcbPrimaryCPT = $find(sender.id.replace("cvPrimaryCPT", "rcbPrimaryCPT"));
                if (rcbPrimaryCPT.get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

            function cvSecondaryCPT_ClientValidationFunction(sender, args) {
                var rcbSecondaryCPT = $find(sender.id.replace("cvSecondaryCPT", "rcbSecondaryCPT"));
                if (rcbSecondaryCPT.get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }


        </script>
    </telerik:RadScriptBlock>
    <telerik:RadScriptBlock ID="rsbMod59Excep" runat="server">
        <script type="text/javascript">

            function rgMod59Exceptions_OnGridCreated(sender, args) {
                var browserWinHeight;
                browserWinHeight = window.innerHeight;
                var providecideHt = browserWinHeight - 230;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (providecideHt > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = providecideHt + "px";
                }
            }

            function rcbPrimaryCode_OnclientSelectedIndexChanged(sender, args) {
                Page_ClientValidate("vgMod59ExpWindow");
            }

            function rcbSecondaryCode_OnclientSelectedIndexChanged(sender, args) {
                Page_ClientValidate("vgMod59ExpWindow");
            }

            function rcbCode_OnClientDropDownClosed(sender, args) {
                Page_ClientValidate("vgMod59ExpWindow");
            }


            function cvPrimaryCode_ClientValidationFunction(sender, args) {
                var rcbPrimaryCode = $find(sender.id.replace("cvPrimaryCode", "rcbPrimaryCode"));
                if (rcbPrimaryCode.get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

            function cvSecondaryCode_ClientValidationFunction(sender, args) {
                var rcbSecondaryCode = $find(sender.id.replace("cvSecondaryCode", "rcbSecondaryCode"));
                if (rcbSecondaryCode.get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

            function rgMod59Exceptions_OnRowDataBound(sender, args) {
                if (args.get_dataItem()["edi_cci_mod_59_exc_id"] == document.getElementById("<%= hfSelInsrtMod59Exp.ClientID %>").value && selFirstMod59Exp == "Y") {
                    selFirstMod59Exp = "N";
                    var masterTableView = sender.get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.selectItem(args.get_item().get_element());
                }
            }

            function BindMod59Exception() {

                $find("<%= ralpCCIEdits.ClientID %>").show("<%= tblCCIEdits.ClientID %>");
                var rgMod59Exceptions = $find("<%= rgMod59Exceptions.ClientID%>").get_masterTableView();
                PageMethods.GetRecordMod59Exceptions(rgMod59Exceptions.get_currentPageIndex(), rgMod59Exceptions.get_pageSize(), rgMod59Exceptions.get_sortExpressions().toString(), rgMod59Exceptions.get_filterExpressions().toList(), GetRecordMod59ExceptionsSuccess, GetRecordMod59ExceptionsFailure);
                return false;
            }

            function GetRecordMod59ExceptionsSuccess(Result) {
                var rgMod59Exceptions = $find("<%= rgMod59Exceptions.ClientID%>").get_masterTableView();
                if (Result.length > 0) {
                    if (Result[0].ErrMsg == "SUCCESS") {
                        rgMod59Exceptions.set_virtualItemCount(Result[0].RowCount);
                        rgMod59Exceptions.set_dataSource(Result);
                        rgMod59Exceptions.dataBind();
                        rgMod59Exceptions_OnGridCreated($find("<%= rgMod59Exceptions.ClientID%>"), '');

                        if (document.getElementById("<%= hfSelInsrtMod59Exp.ClientID %>").value != "")
                            document.getElementById("<%= hfSelInsrtMod59Exp.ClientID %>").value = ""

                        if (selFirstMod59Exp == "Y") {
                            rgMod59Exceptions.clearSelectedItems();
                            rgMod59Exceptions.selectItem(rgMod59Exceptions.get_dataItems()[0].get_element());
                        }
                    }
                    else {
                        $find('<%= ralpCCIEdits.ClientID %>').hide('<%= tblCCIEdits.ClientID %>');
                        alert(Result[0].ErrMsg);
                        return false;
                    }
                }
                else {
                    BindEmptyMod59Exception();
                }
                selFirstMod59Exp = "Y";
                $find('<%= ralpCCIEdits.ClientID %>').hide('<%= tblCCIEdits.ClientID %>');
            }

            function GetRecordMod59ExceptionsFailure(result) {
                $find('<%= ralpCCIEdits.ClientID %>').hide('<%= tblCCIEdits.ClientID %>');
                alert(Result.get_message());
            }

            function BindEmptyMod59Exception(Result) {
                var rgMod59Exceptions = $find("<%= rgMod59Exceptions.ClientID%>").get_masterTableView();
                rgMod59Exceptions.clearSelectedItems();
                rgMod59Exceptions.set_virtualItemCount(0);
                rgMod59Exceptions.set_dataSource(new Array());
                rgMod59Exceptions.dataBind();
                rgMod59Exceptions_OnGridCreated($find("<%= rgMod59Exceptions.ClientID %>"), '');
            }

            function rgMod59Exceptions_OnCommand(sender, args) {
                args.set_cancel(true);

                var editedIndex = args.get_commandArgument();
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    $find("<%= rgMod59Exceptions.ClientID%>").get_masterTableView().clearSelectedItems();
                    BindMod59Exception();
                }

                if (args.get_commandName() == "Edit") {
                    var rgMod59Exceptions = $find("<%= rgMod59Exceptions.ClientId %>").get_masterTableView();
                    var editedIndex = args.get_commandArgument();
                    document.getElementById("<%= hfSelect.ClientID %>").value = rgMod59Exceptions.get_dataItems()[editedIndex].get_dataItem()["edi_cci_mod_59_exc_id"];
                    modeMod59Excp = "Mod59ExpEdit";


                    rgMod59Exceptions.clearSelectedItems();
                    rgMod59Exceptions.get_dataItems()[editedIndex].set_selected(true);
                    $find("<%= rtbModifier.ClientID %>").set_value(rgMod59Exceptions.get_dataItems()[editedIndex].get_dataItem()["modifier"]);
                    $find("<%= rwMod59Exp.ClientID %>").set_title("Edit Mod 59 Exceptions");

                    $find("<%= rcbPrimaryCode.ClientID %>").set_text(rgMod59Exceptions.get_dataItems()[editedIndex].get_dataItem()["primary_code"]);
                    $find("<%= rcbSecondaryCode.ClientID %>").set_text(rgMod59Exceptions.get_dataItems()[editedIndex].get_dataItem()["secondary_code"]);
                    $find("<%= rcbPrimaryCode.ClientID %>").set_value(rgMod59Exceptions.get_dataItems()[editedIndex].get_dataItem()["primary_code"]);
                    $find("<%= rcbSecondaryCode.ClientID %>").set_value(rgMod59Exceptions.get_dataItems()[editedIndex].get_dataItem()["secondary_code"]);

                    Page_ClientValidate("vgMod59ExpWindow");
                    $find("<%= rwMod59Exp.ClientID%>").show();
                }

                if (args.get_commandName() == "Delete") {
                    modeMod59Excp = "DELETE";
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    if (confirm("Are you sure you want to delete the Mod 59 Exception - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("primary_code") + "?")) {
                        PageMethods.ManageRecordMod59Exceptions(modeMod59Excp, sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("edi_cci_mod_59_exc_id"), "", "", "", ManageRecordMod59ExceptionsSuccess, ManageRecordMod59ExceptionsFailure);
                    }
                }
                return false;
            }

            function lbModExpClearFilter_OnClientClick(sender, args) {
                ClearMod59ExceptionFilter();
                return false;
            }

            function ClearMod59ExceptionFilter() {
                var rgMod59Exceptions = $find("<%= rgMod59Exceptions.ClientID %>");
                var filterRow = $telerik.$(rgMod59Exceptions.get_element()).find(".rgFilterRow");

                $telerik.findElement(filterRow[0], "primary_code").value = "";
                $telerik.findElement(filterRow[0], "secondary_code").value = "";
                $telerik.findElement(filterRow[0], "modifier").value = "";

                rgMod59Exceptions.get_masterTableView().get_filterExpressions().clear();
                BindMod59Exception();
                return false;
            }

            function lbModExpShowHideFilter_OnClientClick(sender, args) {
                var rgMod59Exceptions = $find("<%= rgMod59Exceptions.ClientID %>");
                if (sender.innerHTML === "Show Filter") {
                    sender.innerHTML = "Hide Filter";
                    rgMod59Exceptions.get_masterTableView().showFilterItem();
                    $telerik.findElement(rgMod59Exceptions.get_element(), "lbModExpClearFilter").style.display = "";
                }
                else {
                    sender.innerHTML = "Show Filter";
                    rgMod59Exceptions.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgMod59Exceptions.get_element(), "lbModExpClearFilter").style.display = "none";
                    ClearMod59ExceptionFilter();
                }
                return false;
            }

            function imgRefreshModExp_OnClientClick(sender) {
                BindMod59Exception();
                return false;
            }

            function rbCancelMod59Exp_OnClientClicked(sender, args) {
                modeMod59Excp = "";
                var rcbPrimaryCode = $find("<%= rcbPrimaryCode.ClientID %>");
                var rcbSecondaryCode = $find("<%= rcbSecondaryCode.ClientID %>");
                rcbPrimaryCode.clearSelection();
                rcbPrimaryCode.clearItems();
                rcbSecondaryCode.clearSelection();
                rcbSecondaryCode.clearItems();
                $find("<%= rwMod59Exp.ClientID %>").close();
            }

            function rwMod59Exp_OnClientClose(sender, args) {
                modeMod59Excp = "";
                var rcbPrimaryCode = $find("<%= rcbPrimaryCode.ClientID %>");
                var rcbSecondaryCode = $find("<%= rcbSecondaryCode.ClientID %>");
                rcbPrimaryCode.clearSelection();
                rcbPrimaryCode.clearItems();
                rcbSecondaryCode.clearSelection();
                rcbSecondaryCode.clearItems();
                $find("<%= rwMod59Exp.ClientID %>").close();
            }

            function rbSaveMod59Exp_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgMod59ExpWindow")) {
                    args.set_cancel(true);                    
                }
                else {
                    $find("<%= ralpCCIEdits.ClientID %>").show("<%= rwMod59Exp.ClientID %>_C");
                    if (modeMod59Excp == "Mod59ExpEdit") {
                        selFirstMod59Exp = "Y";
                        var rtbModifier = $find("<%= rtbModifier.ClientID %>").get_value();
                        PageMethods.ManageRecordMod59Exceptions("UPDATE", document.getElementById("<%= hfSelect.ClientID%>").value,
                                                             $find("<%= rcbPrimaryCode.ClientID %>").get_text(), $find("<%= rcbSecondaryCode.ClientID %>").get_text(),
                                                             rtbModifier, ManageRecordMod59ExceptionsSuccess, ManageRecordMod59ExceptionsFailure);
                    }
                    else if (modeMod59Excp == "Mod59ExpInsert") {
                        selFirstMod59Exp = "Y";
                        var rtbModifier = $find("<%= rtbModifier.ClientID %>").get_value();
                        PageMethods.ManageRecordMod59Exceptions("INSERT", document.getElementById("<%= hfSelect.ClientID%>").value,
                                                             $find("<%= rcbPrimaryCode.ClientID %>").get_text(), $find("<%= rcbSecondaryCode.ClientID %>").get_text(),
                                                             rtbModifier, ManageRecordMod59ExceptionsSuccess, ManageRecordMod59ExceptionsFailure);

                    }
                    return false;
                }
            }

            function ManageRecordMod59ExceptionsSuccess(retVal) {                
                $find("<%= ralpCCIEdits.ClientID %>").hide("<%= rwMod59Exp.ClientID %>_C");
                if (retVal.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfSelect.ClientID%>").value = retVal.split("|")[1];
                    document.getElementById("<%= hfSelInsrtMod59Exp.ClientID %>").value = retVal.split("|")[1];                   
                    $find("<%= rwMod59Exp.ClientID %>").close();
                    BindMod59Exception();
                }
                else {
                    alert(retVal.split("|")[1]);
                }
                return false;
            }

            function ManageRecordMod59ExceptionsFailure(result) {
                $find("<%= ralpCCIEdits.ClientID %>").hide("<%= rwMod59Exp.ClientID %>_C");
                alert(result.get_message());
                return false;
            }

            function addNewRecordMod59Exp_OnClientClick(sender) {                
                modeMod59Excp = "Mod59ExpInsert";
                var masterTableView = $find("<%= rgMod59Exceptions.ClientId %>").get_masterTableView();
                $find("<%= rcbPrimaryCode.ClientID %>").clearSelection();
                $find("<%= rcbSecondaryCode.ClientID %>").clearSelection();
                $find("<%= rtbModifier.ClientID %>").set_value("");
                $find("<%= rwMod59Exp.ClientID %>").set_title("Add Mod 59 Exceptions");
                document.getElementById("<%= hfSelect.ClientID%>").value = "";
                $find("<%= rwMod59Exp.ClientID %>").show();
                return false;
            }

        </script>
    </telerik:RadScriptBlock>
    <telerik:RadScriptBlock ID="rsbImportPTPPairs" runat="server">
        <script type="text/javascript">

            // To reload and pop up an alert of rad upload
            function ruAttachFile_OnClientValidationFailed(sender, args) {
                var fileExtention = args.get_fileName().substring(args.get_fileName().lastIndexOf('.') + 1, args.get_fileName().length);
                if (args.get_fileName().lastIndexOf('.') != -1) {
                    if (sender.get_allowedFileExtensions().indexOf(fileExtention) == -1) {
                        sender._updateCancelButton(args.get_row());
                        $telerik.$(".ruRemove", args.get_row()).click();
                        alert("Please select file format txt");
                    }
                }
                else {
                    sender._updateCancelButton(args.get_row());
                    $telerik.$(".ruRemove", args.get_row()).click();
                    alert("Please select file format txt");
                }
            }

            // To enable import button while uploading a file
            function ruAttachFile_OnClientFileUploaded(sender, args) {
                $find("<%= rbImportTextFiles.ClientID %>").set_enabled(true);
            }

            // To set visibility of import button based on file uploaded count
            function ruAttachFile_OnClientFileUploadRemoved(sender, args) {
                var currId = sender.get_element().id;
                var fileExist = "No";
                for (i = 0; i < 4; i++) {
                    var AttachSelId = $('div[id*="ruAttachFile"]')[i].id;
                    if (currId != AttachSelId) {
                        if ($find(AttachSelId)._uploadedFiles.length > 0) {
                            fileExist = "Yes";
                            break;
                        }
                    }
                }
                if (fileExist == "No") {
                    $find("<%= rbImportTextFiles.ClientID %>").set_enabled(false);
                }
                else {
                    $find("<%= rbImportTextFiles.ClientID %>").set_enabled(true);
                }
            }                  

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblCCIEdits" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsCCIEdits" runat="server" MultiPageID="rmpCCIEdits" Width="100%"
                        ResolvedRenderMode="Classic" SelectedIndex="0" OnClientTabSelected="rtsCCIEdits_OnClientTabSelected">
                        <Tabs>
                            <telerik:RadTab Text="View PTP Pairs" PageViewID="rpvViewPTPPairs" Value="ViewPTPPairs"
                                Selected="true" ToolTip="View PTP Pairs">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Mod 59 Exceptions" PageViewID="rpvCCIMod" Value="ViewCCIMod"
                                ToolTip="Mod 59 Exception">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Import PTP Pairs" PageViewID="rpvImpPTPPairs" Value="ImportPTPPairs"
                                ToolTip="Import PTP Pairs">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadMultiPage ID="rmpCCIEdits" runat="server" SelectedIndex="0">
                        <telerik:RadPageView ID="rpvViewPTPPairs" runat="server">
                            <table id="tblPTPCoding" runat="server" style="table-layout: fixed" width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgPTPEdits" runat="server" AllowMultiColumnSorting="true" GridLines="None"
                                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                                            Width="100%" AllowSorting="true" PageSize="10" AllowPaging="true">
                                            <PagerStyle AlwaysVisible="true" />
                                            <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnGridCreated="rgPTPEdits_OnGridCreated" OnCommand="rgPTPEdits_OnCommand"
                                                    OnRowDataBound="rgPTPEdits_OnRowDataBound" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                TableLayout="Fixed" ClientDataKeyNames="codePairID,code1,code2,effDate,delDate,modifier,ptpEditRationale,userActiveFlag,userAddedFlag,lastImportDate">
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No Records to display.
                                                    </center>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px">
                                                                <asp:ImageButton ID="ibaddNewRecordPTPEdits" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    OnClientClick="return addNewRecordPTPEdits_OnClientClick(this);" ToolTip="Add PTP Pairs" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lbaddNewRecordPTPEdits" runat="server" OnClientClick="return addNewRecordPTPEdits_OnClientClick(this);"
                                                                    Text="Add PTP Pairs" SkinID="NoBold" ToolTip="Add PTP Pairs"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lbClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lbClearFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lbShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                    OnClientClick="return lbShowHideFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                        CancelText="Cancel" UniqueName="EditCommandColumn">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridBoundColumn DataField="code1" FilterControlAltText="Filter code1 column"
                                                        AllowSorting="true" HeaderText="Primary CPT" SortExpression="code1" UniqueName="code1"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="code2" FilterControlAltText="Filter code2 column"
                                                        AllowSorting="true" HeaderText="Secondary CPT" SortExpression="code2" UniqueName="code2"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridDateTimeColumn DataField="effDate" FilterControlAltText="Filter effDate column"
                                                        DataFormatString="{0:MM-dd-yyyy}" AllowSorting="true" HeaderText="Effective Date"
                                                        SortExpression="effDate" UniqueName="effDate" PickerType="none" FilterDateFormat="MM-dd-yyyy"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                        <HeaderStyle Width="125px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="top" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridDateTimeColumn DataField="delDate" HeaderText="Deletion Date" DataFormatString="{0:MM-dd-yyyy}"
                                                        FilterControlWidth="70%" DataType="System.DateTime" SortExpression="delDate"
                                                        CurrentFilterFunction="EqualTo" PickerType="None" FilterDateFormat="MM-dd-yyyy"
                                                        UniqueName="delDate" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="125px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="top" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridBoundColumn DataField="modifier" FilterControlAltText="Filter modifier column"
                                                        AllowSorting="true" HeaderText="Modifier" SortExpression="Modifier" UniqueName="modifier"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ptpEditRationale" FilterControlAltText="Filter ptpEditRationale column"
                                                        AllowSorting="true" HeaderText="PTP Edit Rationale" SortExpression="ptpEditRationale"
                                                        UniqueName="ptpEditRationale" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                        CurrentFilterFunction="StartsWith">
                                                        <HeaderStyle Width="280px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridCheckBoxColumn DataField="userActiveFlag" FilterControlAltText="Filter userActiveFlag column"
                                                        AllowSorting="true" HeaderText="Active?" SortExpression="userActiveFlag" UniqueName="userActiveFlag"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbUserActiveFlag" runat="server" OnClientSelectedIndexChanged="userActiveFlag_OnClientSelectedIndexChanged"
                                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                                Width="100%">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbUserActiveFlag" runat="server">
                                                                <script type="text/javascript">
                                                                    function userActiveFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("userActiveFlag", args.get_item().get_value(), "NoFilter");
                                                                        else
                                                                            tableView.filter("userActiveFlag", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <HeaderStyle Width="70px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="top" />
                                                    </telerik:GridCheckBoxColumn>
                                                    <telerik:GridCheckBoxColumn DataField="userAddedFlag" FilterControlAltText="Filter userAddedFlag column"
                                                        AllowSorting="true" HeaderText="User Added" SortExpression="userAddedFlag" UniqueName="userAddedFlag"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbUserAddedFlag" runat="server" OnClientSelectedIndexChanged="userAddedFlag_OnClientSelectedIndexChanged"
                                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                                Width="100%">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbUserAddedFlag" runat="server">
                                                                <script type="text/javascript">
                                                                    function userAddedFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("userAddedFlag", args.get_item().get_value(), "NoFilter");
                                                                        else
                                                                            tableView.filter("userAddedFlag", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="top" />
                                                    </telerik:GridCheckBoxColumn>
                                                    <telerik:GridDateTimeColumn DataField="lastImportDate" HeaderText="Last Import Date"
                                                        DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="70%" DataType="System.DateTime"
                                                        SortExpression="lastImportDate" PickerType="None" FilterDateFormat="MM-dd-yyyy"
                                                        CurrentFilterFunction="EqualTo" UniqueName="lastImportDate" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="125px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="top" />
                                                    </telerik:GridDateTimeColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvCCIMod" runat="server">
                            <telerik:RadGrid ID="rgMod59Exceptions" runat="server" AllowMultiColumnSorting="true"
                                GridLines="None" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                                AllowSorting="true" PageSize="10" AllowPaging="true">
                                <PagerStyle AlwaysVisible="true" />
                                <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    <ClientEvents OnGridCreated="rgMod59Exceptions_OnGridCreated" OnCommand="rgMod59Exceptions_OnCommand"
                                        OnRowDataBound="rgMod59Exceptions_OnRowDataBound" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                    TableLayout="Fixed" ClientDataKeyNames="edi_cci_mod_59_exc_id, primary_code, secondary_code, modifier">
                                    <NoRecordsTemplate>
                                        <center>
                                            No Records to display.
                                        </center>
                                    </NoRecordsTemplate>
                                    <CommandItemTemplate>
                                        <table width="100%">
                                            <tr>
                                                <td style="width: 20px">
                                                    <asp:ImageButton ID="ibaddNewRecordMod59Exp" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        OnClientClick="return addNewRecordMod59Exp_OnClientClick(this);" ToolTip="Add Mod 59 Exceptions" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lbaddNewRecordMod59Exp" runat="server" OnClientClick="return addNewRecordMod59Exp_OnClientClick(this);"
                                                        Text="Add Mod 59 Exceptions" SkinID="NoBold" ToolTip="Add Mod 59 Exceptions"></asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lbModExpClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                        OnClientClick="return lbModExpClearFilter_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                    <asp:LinkButton ID="lbModExpShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                        OnClientClick="return lbModExpShowHideFilter_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshModExp_OnClientClick(this)" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" Wrap="false" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" Wrap="false" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridBoundColumn DataField="primary_code" FilterControlAltText="Filter primary_code column"
                                            AllowSorting="true" HeaderText="Primary Code" SortExpression="primary_code" UniqueName="primary_code"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                            <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="secondary_code" FilterControlAltText="Filter secondary_code column"
                                            AllowSorting="true" HeaderText="Secondary Code" SortExpression="secondary_code"
                                            UniqueName="secondary_code" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                            CurrentFilterFunction="EqualTo">
                                            <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="modifier" FilterControlAltText="Filter modifier column"
                                            AllowSorting="true" HeaderText="Modifier" SortExpression="modifier" UniqueName="modifier"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                            <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DelMod59Exp"
                                            FilterControlAltText="Filter DelMod59Exp column">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="True" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvImpPTPPairs" runat="server">
                            <table id="tblImpPTPPairs" runat="server" style="table-layout: fixed;">
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td width="300px">
                                                    <telerik:RadAsyncUpload ID="ruAttachFile1" runat="server" Width="260px" MaxFileInputsCount="1"
                                                        RenderMode="Lightweight" AllowedFileExtensions=".txt" OnClientValidationFailed="ruAttachFile_OnClientValidationFailed"
                                                        OnClientFileUploaded="ruAttachFile_OnClientFileUploaded" OnClientFileUploadRemoved="ruAttachFile_OnClientFileUploadRemoved">
                                                        <Localization Select="Upload-1" />
                                                    </telerik:RadAsyncUpload>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td width="300px">
                                                    <telerik:RadAsyncUpload ID="ruAttachFile2" runat="server" Width="260px" MaxFileInputsCount="1"
                                                        AllowedFileExtensions=".txt" OnClientValidationFailed="ruAttachFile_OnClientValidationFailed"
                                                        OnClientFileUploaded="ruAttachFile_OnClientFileUploaded" OnClientFileUploadRemoved="ruAttachFile_OnClientFileUploadRemoved">
                                                        <Localization Select="Upload-2" />
                                                    </telerik:RadAsyncUpload>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td width="300px">
                                                    <telerik:RadAsyncUpload ID="ruAttachFile3" runat="server" Width="260px" MaxFileInputsCount="1"
                                                        AllowedFileExtensions=".txt" OnClientValidationFailed="ruAttachFile_OnClientValidationFailed"
                                                        OnClientFileUploaded="ruAttachFile_OnClientFileUploaded" OnClientFileUploadRemoved="ruAttachFile_OnClientFileUploadRemoved">
                                                        <Localization Select="Upload-3" />
                                                    </telerik:RadAsyncUpload>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td width="300px">
                                                    <telerik:RadAsyncUpload ID="ruAttachFile4" runat="server" Width="260px" MaxFileInputsCount="1"
                                                        AllowedFileExtensions=".txt" OnClientValidationFailed="ruAttachFile_OnClientValidationFailed"
                                                        OnClientFileUploaded="ruAttachFile_OnClientFileUploaded" OnClientFileUploadRemoved="ruAttachFile_OnClientFileUploadRemoved">
                                                        <Localization Select="Upload-4" />
                                                    </telerik:RadAsyncUpload>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td width="300px" align="center">
                                                    <telerik:RadButton ID="rbImportTextFiles" runat="server" AutoPostBack="true" Text="Import"
                                                        ToolTip="Import" Width="100px" Enabled="false" >
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                    <table id="tblPTPEditWind" runat="server" width="100%" style="display: none;">
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwPTPEdits" runat="server" Modal="true" VisibleStatusbar="false"
                                    Behaviors="Move, Close" Width="650px" Height="300px" OnClientClose="rwPTPEdits_OnClientClose">
                                    <ContentTemplate>
                                        <validationsummary id="vgMod59ExpWindow" runat="server" showsummary="true" />
                                        <validationsummary id="vgPTPEditsWindow" showsummary="true" runat="server" />
                                        <table width="100%" id="tblPTPEditsWindow">
                                            <tr>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblPrimaryCPT" runat="server" Text="Primary CPT: "></asp:Label>
                                                </td>
                                                <td align="left" valign="top" id="tdPrimaryCPTTextBox">
                                                    <telerik:RadTextBox ID="rtbPrimaryCPT" runat="server" ReadOnly="true" TabIndex="1"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" />
                                                </td>
                                                <td align="left" valign="top" id="tdPrimaryCPTComboBox">
                                                    <telerik:RadComboBox ID="rcbPrimaryCPT" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                        OnClientSelectedIndexChanged="rcbCPT_OnclientSelectedIndexChanged" TabIndex="1"
                                                        Width="80%" EmptyMessage="Select" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                        OnClientDropDownClosed="rcbCPT_OnClientDropDownClosed" HighlightTemplatedItems="true"
                                                        ChangeTextOnKeyBoardNavigation="true" DataValueField="prc_id" DataTextField="prc_code"
                                                        OnClientItemsRequested="rcb_OnClientItemsRequested" AutoPostBack="false" OnClientItemsRequesting="rcbCPT_OnClientItemsRequesting"
                                                        DropDownWidth="150px" EnableLoadOnDemand="true" AppendDataBoundItems="true">
                                                        <WebServiceSettings Path="CCIEdits.aspx" Method="GetCPT">
                                                        </WebServiceSettings>
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                        <asp:Label ID="lblPrimaryCPTCombo" runat="server" Text="Primary CPT">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                       #= Text #
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblrfPrimaryCPT" runat="server" Text="*" ForeColor="Red" />
                                                    </br>
                                                    <asp:CustomValidator ID="cvPrimaryCPT" runat="server" ControlToValidate="rcbPrimaryCPT"
                                                        ClientValidationFunction="cvPrimaryCPT_ClientValidationFunction" ValidateEmptyText="true"
                                                        ValidationGroup="vgPTPEditsWindow" Display="Dynamic" ErrorMessage="Please select Primary CPT"
                                                        ForeColor="Red" />
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblSecondaryCPT" runat="server" Text="Secondary CPT: "></asp:Label>
                                                </td>
                                                <td align="left" valign="top" id="tdSecondaryCPTTextBox">
                                                    <telerik:RadTextBox ID="rtbSecondaryCPT" runat="server" ReadOnly="true" TabIndex="2"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" />
                                                </td>
                                                <td align="left" valign="top" id="tdSecondaryCPTComboBox">
                                                    <telerik:RadComboBox ID="rcbSecondaryCPT" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                        OnClientSelectedIndexChanged="rcbCPT_OnclientSelectedIndexChanged" TabIndex="2"
                                                        Width="80%" EmptyMessage="Select" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                        OnClientDropDownClosed="rcbCPT_OnClientDropDownClosed" HighlightTemplatedItems="true"
                                                        ChangeTextOnKeyBoardNavigation="true" DataValueField="prc_id" AutoPostBack="false"
                                                        DataTextField="prc_code" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                        AppendDataBoundItems="true" OnClientItemsRequesting="rcbCPT_OnClientItemsRequesting"
                                                        DropDownWidth="150px" EnableLoadOnDemand="true">
                                                        <WebServiceSettings Path="CCIEdits.aspx" Method="GetCPT">
                                                        </WebServiceSettings>
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left">
                                                                        <asp:Label ID="lblSecondaryCPTCombo" runat="server" Text="Secondary CPT">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                       #= Text #
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblrfSecondaryCPT" runat="server" Text="*" ForeColor="Red" />
                                                    </br>
                                                    <asp:CustomValidator ID="cvSecondaryCPT" runat="server" ControlToValidate="rcbSecondaryCPT"
                                                        ClientValidationFunction="cvSecondaryCPT_ClientValidationFunction" ValidateEmptyText="true"
                                                        ValidationGroup="vgPTPEditsWindow" Display="Dynamic" ErrorMessage="Please select Secondary CPT"
                                                        ForeColor="Red" />
                                                </td>
                                            </tr>
                                            <tr>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblEffDate" runat="server" Text="Effective Date: "></asp:Label>
                                                </td>
                                                <td align="left" valign="top" id="tdEffDateTextBox">
                                                    <telerik:RadTextBox ID="rtbEffDate" runat="server" ReadOnly="true" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" />
                                                </td>
                                                <td align="left" valign="top" id="tdEffDatePicker">
                                                    <telerik:RadDatePicker ID="rdpEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                        Width="100px">
                                                        <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblrfEffDate" runat="server" Text="*" ForeColor="Red" />
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                                        ValidationGroup="vgPTPEditsWindow" Display="Dynamic" ErrorMessage="Please select Effective Date"
                                                        ForeColor="Red" />
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblDelDate" runat="server" Text="Deletion Date: "></asp:Label>
                                                </td>
                                                <td align="left" valign="top" id="tdDelDateTextBox">
                                                    <telerik:RadTextBox ID="rtbDelDate" runat="server" ReadOnly="true" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" />
                                                </td>
                                                <td align="left" valign="top" id="tdDelDatePicker">
                                                    <telerik:RadDatePicker ID="rdpDelDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                        Width="100px">
                                                        <DateInput ID="diDelDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblMod" runat="server" Text="Modifier: "></asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <telerik:RadTextBox ID="rtbMod" runat="server" TabIndex="5" MaxLength="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblRationale" runat="server" Text="PTP Edit Rationale: "></asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <telerik:RadTextBox ID="rtbRationale" runat="server" TabIndex="6" MaxLength="80"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblrfRationale" runat="server" Text="*" ForeColor="Red" />
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvRationale" runat="server" ControlToValidate="rtbRationale"
                                                        ValidationGroup="vgPTPEditsWindow" Display="Dynamic" ErrorMessage="Please enter PTP Edit Rationale"
                                                        ForeColor="Red" />
                                                </td>
                                            </tr>
                                            <tr>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblActiveflag" runat="server" Text="Active?: "></asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:CheckBox ID="cbActiveFlag" runat="server" TabIndex="7" />
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblUserAdded" runat="server" Text="User Added: "></asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:CheckBox ID="cbUserAdded" runat="server" TabIndex="8" />
                                                </td>
                                            </tr>
                                            <tr>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblLastImpDate" runat="server" Text="Last Import Date: "></asp:Label>
                                                </td>
                                                <td align="left" valign="top" id="tdLastImpDateTextBox">
                                                    <telerik:RadTextBox ID="rtbLastImpDate" runat="server" ReadOnly="true" TabIndex="9"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" />
                                                </td>
                                                <td align="left" valign="top" id="tdLastImpDatePicker">
                                                    <telerik:RadDatePicker ID="rdpLastImpDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                        Width="100px">
                                                        <DateInput ID="diLastImpDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="9"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblrflastImpDate" runat="server" Text="*" ForeColor="Red" />
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvLastImpDate" runat="server" ControlToValidate="rdpLastImpDate"
                                                        ValidationGroup="vgPTPEditsWindow" Display="Dynamic" ErrorMessage="Please select Last Import Date"
                                                        ForeColor="Red" />
                                                </td>
                                            </tr>
                                            <tr align="center">
                                                <td colspan="4" align="center" valign="top">
                                                    <telerik:RadButton ID="rbSavePTPEdit" runat="server" Text="Save" TabIndex="10" Width="100px"
                                                        ToolTip="Save" AutoPostBack="false" OnClientClicking="rbSavePTPEdit_OnClientClicking">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbCancelPTPEdit" runat="server" TabIndex="11" Text="Cancel"
                                                        ToolTip="Cancel" Width="100px" AutoPostBack="false" OnClientClicked="rbCancelPTPEdit_OnClientClicked">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </ContentTemplate>
                                </telerik:RadWindow>
                            </td>
                        </tr>
                    </table>
                    <table id="tblMod59ExpWind" runat="server" width="100%" style="display: none;">
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwMod59Exp" runat="server" Modal="true" VisibleStatusbar="false"
                                    Behaviors="Move, Close" Width="650px" Height="200px" OnClientClose="rwMod59Exp_OnClientClose">
                                    <ContentTemplate>
                                        <table width="100%">
                                            <tr>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblPrimaryCode" runat="server" Text="Primary Code: "></asp:Label>
                                                </td>
                                                <td align="left" valign="top" id="tbPrimaryCodeComboBox">
                                                    <telerik:RadComboBox ID="rcbPrimaryCode" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                        TabIndex="1" Width="80%" EmptyMessage="Select" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                        HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" DataValueField="prc_id"
                                                        AllowCustomText="true" DataTextField="prc_code" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                        OnClientSelectedIndexChanged="rcbPrimaryCode_OnclientSelectedIndexChanged" AutoPostBack="false"
                                                        OnClientItemsRequesting="rcbCPT_OnClientItemsRequesting" OnClientDropDownClosed="rcbCode_OnClientDropDownClosed"
                                                        DropDownWidth="150px" EnableLoadOnDemand="true" AppendDataBoundItems="true">
                                                        <WebServiceSettings Path="CCIEdits.aspx" Method="GetCPT">
                                                        </WebServiceSettings>
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                        <asp:Label ID="lblPrimaryCode" runat="server" Text="Primary Code">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                       #= Text #
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblRfPrimaryCode" runat="server" Text="*" ForeColor="Red" />
                                                    </br>
                                                    <asp:CustomValidator ID="cvPrimaryCode" runat="server" ControlToValidate="rcbPrimaryCode"
                                                        ClientValidationFunction="cvPrimaryCode_ClientValidationFunction" ValidateEmptyText="true"
                                                        ValidationGroup="vgMod59ExpWindow" Display="Dynamic" ErrorMessage="Please select Primary Code"
                                                        ForeColor="Red" />
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblSecondaryCode" runat="server" Text="Secondary Code: "></asp:Label>
                                                </td>
                                                <td align="left" valign="top" id="tbSecondaryCodeComboBox">
                                                    <telerik:RadComboBox ID="rcbSecondaryCode" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                        TabIndex="1" Width="80%" EmptyMessage="Select" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                        HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" DataValueField="prc_id"
                                                        DataTextField="prc_code" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                        OnClientDropDownClosed="rcbCode_OnClientDropDownClosed" OnClientSelectedIndexChanged="rcbSecondaryCode_OnclientSelectedIndexChanged"
                                                        AutoPostBack="false" OnClientItemsRequesting="rcbCPT_OnClientItemsRequesting"
                                                        DropDownWidth="150px" EnableLoadOnDemand="true" AppendDataBoundItems="true">
                                                        <WebServiceSettings Path="CCIEdits.aspx" Method="GetCPT">
                                                        </WebServiceSettings>
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left">
                                                                        <asp:Label ID="lblSecondaryCode" runat="server" Text="Secondary Code">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                       #= Text #
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblRfSecondaryCode" runat="server" Text="*" ForeColor="Red" />
                                                    </br>
                                                    <asp:CustomValidator ID="cvSecondaryCode" runat="server" ControlToValidate="rcbSecondaryCode"
                                                        ClientValidationFunction="cvSecondaryCode_ClientValidationFunction" ValidateEmptyText="true"
                                                        ValidationGroup="vgMod59ExpWindow" Display="Dynamic" ErrorMessage="Please select Secondary Code"
                                                        ForeColor="Red" />
                                                </td>
                                            </tr>
                                            <tr>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblModifier" runat="server" Text="Modifier:"></asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <telerik:RadTextBox ID="rtbModifier" runat="server" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="2" />
                                                    <asp:Label ID="lblRfModifier" runat="server" Text="*" ForeColor="Red" />
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvModifier" runat="server" ControlToValidate="rtbModifier"
                                                        ValidationGroup="vgMod59ExpWindow" Display="Dynamic" ErrorMessage="Please enter Modifier"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                            <tr align="center">
                                                <td colspan="4" align="center" valign="top">
                                                    <telerik:RadButton ID="rbSaveMod59Exp" runat="server" Text="Save" TabIndex="10" Width="100px"
                                                        CausesValidation="true" ValidationGroup="vgMod59ExpWindow" ToolTip="Save" AutoPostBack="false"
                                                        OnClientClicking="rbSaveMod59Exp_OnClientClicking">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbCancelMod59Exp" runat="server" TabIndex="11" Text="Cancel"
                                                        ToolTip="Cancel" Width="100px" AutoPostBack="false" OnClientClicked="rbCancelMod59Exp_OnClientClicked">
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
            <tr>
                <td>
                    <asp:HiddenField ID="hfSelInsertPTPPairsID" runat="server" />
                    <asp:HiddenField ID="hfSelect" runat="server" />
                     <asp:HiddenField ID="hfSelInsrtMod59Exp" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
