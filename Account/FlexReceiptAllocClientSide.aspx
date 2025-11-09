<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FlexReceiptAllocClientSide.aspx.vb"
    Inherits="Account_FlexReceiptAllocClientSide" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmFlexRecAllocClient" runat="server">
    <telerik:RadScriptManager ID="rsmFlexReceiptsClient" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxManager ID="ramFlexReceiptsClient" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting>
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblFlexReceiptClient" LoadingPanelID="ralpFlexReceiptsClient" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadAjaxLoadingPanel ID="ralpFlexReceiptsClient" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbFlexCoding" runat="server">
        <script type="text/javascript">
            var alertFlag = "YES";
            var FlexAllocationXML = "";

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



            function pageLoad() {
                var rgFlexReceiptsClient = $find("<%=rgFlexReceiptsClient.ClientID %>");
                $telerik.findElement(rgFlexReceiptsClient.get_element(), "lnkQueClearFilter").style.display = "";
                BindEmptyFlexReceipts();
                BindEmptyFlexAllocation();
                BindEmptyChkBatchSplit();
            }


            // rgFlexReceiptsClient OnGridCreated

            function rgFlexReceiptsClient_OnGridCreated(sender, args) {
                var BrowserWinHeight;
                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                  
                    BrowserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    BrowserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    BrowserWinHeight = document.body.clientHeight;
                }

                var provdecidedHt = BrowserWinHeight - 160;
                provdecidedHt = provdecidedHt * 0.40;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (provdecidedHt < 50)
                    provdecidedHt = 50;

                if (scrollArea != null) {

                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        sender.GridHeaderDiv.style.marginRight = "17px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            // For rcbGroup Cmbobox


            function rcbGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["grpUniversity"] = "N";
                args.get_context()["Corporate"] = "N";
            }


            function rcbGroup_OnClientDropDownOpening(sender, args) {
                if ($find("<%= rgFlexReceiptsClient.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if (($find("<%= rgAllocations.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAllocations.ClientID %>").get_masterTableView())) == true || $find("<%= rgAllocations.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                        alert("There are unsaved changes. Please save or cancel changes");
                        args.set_cancel(true);
                    }
                }

            }

            function rcbGroup_OnClientItemsRequested(sender, args) {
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
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }



            // rgAllocations On_GridCreated

            function rgAllocations_OnGridCreated(sender, args) {
                var BrowserWinHeight;
                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                  
                    BrowserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    BrowserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    BrowserWinHeight = document.body.clientHeight;
                }

                var provdecidedHt = BrowserWinHeight - 200;
                provdecidedHt = provdecidedHt * 0.30;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (provdecidedHt < 50)
                    provdecidedHt = 50;

                if (scrollArea != null) {

                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        sender.GridHeaderDiv.style.marginRight = "17px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }


            //calling GetRecordFlexReceipt grid Page methods

            function BindRecordFlexReceipt() {
                var masterTableView = $find("<%=rgFlexReceiptsClient.ClientID %>").get_masterTableView();
                if (masterTableView != null) {
                    $find("<%=ralpFlexReceiptsClient.ClientID%>").show("<%= tblFlexReceiptClient.ClientID %>");
                    PageMethods.GetRecordFlexReceipt(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetRecordflexEditsSuccess, GetRecordFlexEditsFailure);
                }
                return false;
            }

            function GetRecordflexEditsSuccess(Result) {

                var rgFlexReceiptsClient = $find("<%= rgFlexReceiptsClient.ClientID%>").get_masterTableView();
                if (Result.length > 0) {
                    if (Result[0].ErrMsg == "SUCCESS") {
                        rgFlexReceiptsClient.set_virtualItemCount(Result[0].RowCount);
                        rgFlexReceiptsClient.set_dataSource(Result);
                        rgFlexReceiptsClient.dataBind();
                        rgFlexReceiptsClient.clearSelectedItems();
                        rgFlexReceiptsClient_OnGridCreated($find("<%= rgFlexReceiptsClient.ClientID%>"), '');
                        if (rgFlexReceiptsClient.get_selectedItems().length == 0)
                            rgFlexReceiptsClient.selectItem(rgFlexReceiptsClient.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(Result[0].ErrMsg);

                    }
                }
                else {
                    BindEmptyFlexReceipts();
                    BindEmptyFlexAllocation();
                    BindEmptyChkBatchSplit();
                    $find("<%= rcbChkBat.ClientID %>").clearSelection();
                    $find("<%= rcbChkBat.ClientID %>").get_items().clear();
                    document.getElementById("<%=hfChkBatID.ClientID %>").value = "";
                    $find("<%=rntbTotal.ClientID  %>").set_value("");
                }
                $find('<%= ralpFlexReceiptsClient.ClientID %>').hide('<%= tblFlexReceiptClient.ClientID %>');
                return false;
            }

            // To assign empty Grid

            function BindEmptyFlexReceipts() {
                var rgFlexReceiptsClient = $find("<%= rgFlexReceiptsClient.ClientID%>").get_masterTableView();
                rgFlexReceiptsClient.clearSelectedItems();
                rgFlexReceiptsClient.set_virtualItemCount(0);
                rgFlexReceiptsClient.set_dataSource(new Array());
                rgFlexReceiptsClient.dataBind();
                rgFlexReceiptsClient_OnGridCreated($find("<%= rgFlexReceiptsClient.ClientID %>"), '');
            }

            function GetRecordFlexEditsFailure(result) {
                $find("<%=ralpFlexReceiptsClient.ClientID%>").hide("<%= tblFlexReceiptClient.ClientID%>");
                alert(result.get_message());
                return false;
            }

            function rgFlexReceiptsClient_OnCommand(sender, args) {

                args.set_cancel(true);
                if (($find("<%= rgAllocations.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAllocations.ClientID %>").get_masterTableView())) == true || $find("<%= rgAllocations.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                    alert("There are unsaved changes.Please save or cancel changes");
                    return false;
                }
                else if (args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                    FilterCond();
                }
                return false;
            }

            function lnkQueShowFilter_OnClientClick(sender) {
                if (($find("<%= rgAllocations.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAllocations.ClientID %>").get_masterTableView())) == true || $find("<%= rgAllocations.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                    alert("There are unsaved changes. Please save or cancel changes");
                    return false;
                }
                else {
                    if (sender.innerHTML == "Hide Filter") {
                        $find("<%= rgFlexReceiptsClient.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgFlexReceiptsClient.ClientID %>").get_element(), "lnkQueClearFilter").style.display = "none";
                        ClearFlexReceiptsFilter();
                    }
                    else {
                        $find("<%= rgFlexReceiptsClient.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgFlexReceiptsClient.ClientID %>").get_element(), "lnkQueClearFilter").style.display = "";
                    }
                    return false;
                }
            }

            function lnkQueClearFilter_OnClientClick(sender) {
                if (($find("<%= rgAllocations.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAllocations.ClientID %>").get_masterTableView())) == true || $find("<%= rgAllocations.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                    alert("There are unsaved changes. Please save or cancel changes");
                    return false;
                }
                else {
                    ClearFlexReceiptsFilter();
                }
                return false;
            }

            function ClearFlexReceiptsFilter() {
                var rgFlexReceiptsClient = $find("<%= rgFlexReceiptsClient.ClientID %>");
                var filterRow = $telerik.$(rgFlexReceiptsClient.get_element()).find(".rgFilterRow");
                $telerik.findControl(filterRow[0], "rdpRecBchDate").clear();
                $telerik.findElement(filterRow[0], "rdpRecBchDate").value = "";
                $telerik.findElement(filterRow[0], "RecBchDate").value = "";
                $telerik.findElement(filterRow[0], "Amount").value = "";
                $telerik.findElement(filterRow[0], "DocNum").value = "";
                $telerik.findElement(filterRow[0], "Memo").value = "";
                $telerik.findElement(filterRow[0], "Description").value = "";
                $telerik.findElement(filterRow[0], "RepLocCode").value = "";
                $telerik.findElement(filterRow[0], "Location").value = "";

                var rcbGroup = $telerik.findControl(filterRow[0], "rcbGroup");
                var rcbReceiptType = $telerik.findControl(filterRow[0], "rcbFilReceiptType");


                $telerik.findControl(filterRow[0], "rcbGroup").clearSelection();
                $telerik.findControl(filterRow[0], "rcbGroup").clearItems();


                if (rcbReceiptType.get_value() != "All") {
                    rcbReceiptType.findItemByText("All").select();
                }

                rgFlexReceiptsClient.get_masterTableView().get_filterExpressions().clear();
                BindEmptyFlexReceipts();
                BindEmptyFlexAllocation();
                BindEmptyChkBatchSplit();
                $find("<%= rcbChkBat.ClientID %>").clearSelection();
                $find("<%= rcbChkBat.ClientID %>").clearItems();
                document.getElementById("<%=hfChkBatID.ClientID %>").value = "";
                $find("<%=rntbTotal.ClientID  %>").set_value("");
                return false;
            }

            function imgQueRefresh_OnClientClick(sender) {
                if (($find("<%= rgAllocations.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAllocations.ClientID %>").get_masterTableView())) == true || $find("<%= rgAllocations.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                    alert("There are unsaved changes. Please save or cancel changes");
                    return false;
                }
                else {
                    FilterCond();

                }
                return false;
            }

            function rcb_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }


            function rbGetReceipts_OnClientClicking(sender, args) {
                if (($find("<%= rgAllocations.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAllocations.ClientID %>").get_masterTableView())) == true || $find("<%= rgAllocations.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                    alert("There are unsaved changes.Please save or cancel changes");
                    return false;
                }
                else {
                    FilterCond();
                }
                return false;
            }


            function FilterCond() {
                var rgFlexReceiptsClient = $find("<%= rgFlexReceiptsClient.ClientID %>");
                var filterRow = $telerik.$(rgFlexReceiptsClient.get_element()).find(".rgFilterRow");
                var GrpNum = $telerik.findControl(filterRow[0], "rcbGroup");
                var ReceiptType = $telerik.findControl(filterRow[0], "rcbFilReceiptType");
                var RecBchDate = $telerik.findControl(filterRow[0], "rdpRecBchDate");
                var Amount = $telerik.findElement(filterRow[0], "Amount");
                var DocNum = $telerik.findElement(filterRow[0], "DocNum");
                var Memo = $telerik.findElement(filterRow[0], "Memo");
                var Description = $telerik.findElement(filterRow[0], "Description");
                var RepLocCode = $telerik.findElement(filterRow[0], "RepLocCode");
                var Location = $telerik.findElement(filterRow[0], "Location");

                if (GrpNum.get_value() == "") {
                    $telerik.findControl(filterRow[0], "rcbGroup").clearSelection();
                    $telerik.findControl(filterRow[0], "rcbGroup").clearItems();
                }

                if (GrpNum.get_value() == "" && ReceiptType.get_value() == "All" && RecBchDate.get_selectedDate() == null && Amount.value == "" && DocNum.value == "" && Memo.value == ""
                        && Description.value == "" && RepLocCode.value == "" && Location.value == "") {
                    BindEmptyFlexReceipts();
                    BindEmptyFlexAllocation();
                    BindEmptyChkBatchSplit();
                    $find("<%= rcbChkBat.ClientID %>").clearSelection();
                    $find("<%= rcbChkBat.ClientID %>").clearItems();
                    document.getElementById("<%=hfChkBatID.ClientID %>").value = "";
                    $find("<%=rntbTotal.ClientID  %>").set_value("");
                    alert("Please enter Grp Num or Rec Bch Date or Amount or Document Num filter criteria");

                }
                else {
                    if (GrpNum.get_value() != "" || RecBchDate.get_selectedDate() != null || Amount.value != "" || DocNum.value != "") {
                        BindRecordFlexReceipt();
                    }
                    else {
                        alert("Please enter Grp Num or Rec Bch Date or Amount or Document Num filter criteria");
                    }
                }
            }


            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                    args.set_cancel(true);
                }
            }


            function rgFlexReceiptsClient_gridKeyDown(evt) {
                if (evt.keyCode == 119) {
                    document.activeElement.blur();
                    setTimeout(function () { $telerik.findElement($find("<%= rgFlexReceiptsClient.ClientID %>").get_element(), "lnkGetRecord").click(); }, 50);
                }
            }

            // For Date Filter Restrict enter key //

            function FilterRestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    if (document.activeElement.className == "riTextBox riFocused riHover")
                        document.activeElement.blur();
                    if (document.activeElement.className == "riTextBox riFocused")
                        document.activeElement.blur();
                    if (document.activeElement.className == "rgFilterBox")
                        document.activeElement.control.get_element().blur();
                    args.set_cancel(true);
                }
            }


            // ---------------------------- rgAllocations Starts  ----------------------------- // 


            function rgFlexReceiptsClient_OnRowSelecting(sender, args) {
                var rcbChkBat = $find("<%= rcbChkBat.ClientID %>");
                rcbChkBat.clearSelection();
                rcbChkBat.clearItems();
                rcbChkBat.set_value("");
                document.getElementById("<%=hfChkBatID.ClientID %>").value = "";
                BindEmptyChkBatchSplit();
                document.getElementById("<%= hfFlxRecID.ClientID %>").value = args.getDataKeyValue("FlxRecID");
                if (args.getDataKeyValue("Amount").search(",") >= 0) {
                    document.getElementById("<%= hfAmt.ClientID %>").value = args.getDataKeyValue("Amount").replace(',', '');
                }
                else {
                    document.getElementById("<%= hfAmt.ClientID %>").value = args.getDataKeyValue("Amount")
                }
                document.getElementById("<%= hfGrpID.ClientID %>").value = args.getDataKeyValue("GrpID");
                BindRecordFlexReceiptAllocation();
                return false;
            }

            function rgFlexReceiptsClient_OnRowDeselecting(sender, args) {
                if (($find("<%= rgAllocations.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAllocations.ClientID %>").get_masterTableView())) == true || $find("<%= rgAllocations.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                    alert("There are unsaved changes.Please save or cancel changes");
                    args.set_cancel(true);
                }
            }


            function BindRecordFlexReceiptAllocation() {
                $find("<%=ralpFlexReceiptsClient.ClientID%>").show("<%= tblFlexReceiptClient.ClientID%>");
                var rgAllocations = $find("<%=rgAllocations.ClientID %>");
                if (rgAllocations.get_batchEditingManager().hasChanges(rgAllocations.get_masterTableView()) == true) {
                    ClearBatchEditingChangesSch(rgAllocations);
                    DeleteNegativeIndex(rgAllocations);
                }
                PageMethods.GetRecordFlexAllocation(document.getElementById("<%= hfFlxRecID.ClientID %>").value, GetRecordFlexAllocationEditsSuccess, GetRecordFlexAllocationEditsFailure);
                return false;
            }


            function GetRecordFlexAllocationEditsSuccess(Result) {
                var rgAllocations = $find("<%= rgAllocations.ClientID%>").get_masterTableView();
                if (Result.length > 0) {
                    if (Result[0].ErrMsg == "SUCCESS") {
                        $find("<%=rntbTotal.ClientID %>").set_value(document.getElementById("<%= hfAmt.ClientID %>").value);
                        rgAllocations.set_virtualItemCount(Result[0].RowCount);
                        rgAllocations.set_dataSource(Result);
                        rgAllocations.dataBind();
                        rgAllocations.clearSelectedItems();
                        rgAllocations_OnGridCreated($find("<%= rgAllocations.ClientID%>"), '');
                        if (rgAllocations.get_selectedItems().length == 0)
                            rgAllocations.selectItem(rgAllocations.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(Result[0].ErrMsg);

                    }
                }
                else {
                    BindEmptyFlexAllocation();
                }
                $find("<%=ralpFlexReceiptsClient.ClientID%>").hide("<%= tblFlexReceiptClient.ClientID%>");
                return false;
            }

            function GetRecordFlexAllocationEditsFailure(result) {
                alert(result.get_message());
                $find("<%=ralpFlexReceiptsClient.ClientID%>").hide("<%= tblFlexReceiptClient.ClientID%>");
            }

            function BindEmptyFlexAllocation() {
                var rgAllocations = $find("<%= rgAllocations.ClientID%>").get_masterTableView();
                rgAllocations.set_virtualItemCount(0);
                rgAllocations.set_dataSource(new Array());
                rgAllocations.dataBind();
                rgAllocations_OnGridCreated($find("<%= rgAllocations.ClientID%>"), '');
            }


            function rgAllocations_OnRowDataBound(sender, args) {
                // Delete
                if (args.get_item().findElement("DeleteAlloc") != null) {
                    args.get_item().findElement("DeleteAlloc").setAttribute("FlxRecAllID", args.get_dataItem()["FlxRecAllID"]);
                    args.get_item().findElement("DeleteAlloc").setAttribute("Amount", args.get_dataItem()["Amount"]);
                    args.get_item().findElement("DeleteAlloc").setAttribute("onclick", "javascript:return DeleteAllocation(this);");
                }

                return false;
            }


            // ------------------ On row Deleted for Total text box --------------------------------//

            function rgAllocations_OnRowDeleted(sender, args) {
                var AllocAmt = 0;
                var rgAllocations = $find("<%=rgAllocations.ClientID %>");
                if (rgAllocations != null) {
                    if (rgAllocations.get_masterTableView().get_dataItems().length != 0) {
                        for (var i = 0; i < rgAllocations.get_masterTableView().get_dataItems().length; i++) {
                            var row = rgAllocations.get_masterTableView().get_dataItems()[i];
                            var amount_Cell = row.get_cell("Amount");
                            var amount_CellValue = rgAllocations.get_batchEditingManager().getCellValue(amount_Cell);
                            if (amount_CellValue == "")
                                AllocAmt = parseFloat(AllocAmt) + 0;
                            else
                                AllocAmt = parseFloat(AllocAmt) + parseFloat(numberFormat(amount_CellValue));
                        }
                        $find("<%=rntbTotal.ClientID %>").set_value(AllocAmt);
                    }
                }
            }


            function rcbPlans_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["GrpID"] = $find("<%= rgFlexReceiptsClient.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpID");
            }

            function rcbPlans_OnClientDropDownClosed(sender, args) {
                var lblEffDate = document.getElementById(sender.get_id().replace("PlnNum_rcbPlans", "EffDate_lblEffectiveDate"));
                var lblTermDate = document.getElementById(sender.get_id().replace("PlnNum_rcbPlans", "TermDate_lblTerminationDate"));
                var rntbPlnID = $find(sender.get_id().replace("PlnNum_rcbPlans", "PlnID_rtbPlnID"));
                if (sender.get_value() != "") {
                    if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                        if (sender.get_value() != rntbPlnID.get_value()) {
                            lblEffDate.innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("effective_date");
                            lblTermDate.innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("termination_date");
                            rntbPlnID.set_value(sender.get_value());
                        }
                    }
                }
                else {
                    sender.set_text("");
                    sender.get_items().clear();
                    lblEffDate.innerHTML = "";
                    lblTermDate.innerHTML = "";
                    rntbPlnID.set_value("");
                }
            }


            //////////////////---------------- Batch Edit for rgAllocation ---------------------------/////////

            function rgAllocations_OnBatchEditOpening(sender, args) {
                if (args.get_columnUniqueName() == "Amount") {
                    rgAllocations_OnGridCreated($find("<%= rgAllocations.ClientID%>"), '');
                }
            }

            function rgAllocations_OnBatchEditOpened(sender, args) {

                if (args.get_columnUniqueName() == "Amount") {
                    var rntbAmount = $telerik.findElement(args.get_cell(), "rntbAmount");
                    if ($find(rntbAmount.id).get_value() == "") {
                        $find(rntbAmount.id).set_value("0");
                    }
                }

                if (args.get_columnUniqueName() == "PlnNum") {
                    if ($telerik.findControl(args.get_cell(), "rcbPlans").get_text() == "") {
                        $telerik.findControl(args.get_cell(), "rcbPlans").get_items().clear();
                        $telerik.findControl(args.get_cell(), "rcbPlans").clearSelection();
                    }

                }
            }

            function rgAllocation_OnBatchEditClosed(sender, args) {

                if (args.get_columnUniqueName() == "Amount") {
                    var AllocaAmt = 0;
                    var rgAllocation = $find("<%= rgAllocations.ClientID%>");
                    if (rgAllocation != null) {
                        if (rgAllocation.get_masterTableView().get_dataItems().length != 0) {
                            for (var i = 0; i < rgAllocation.get_masterTableView().get_dataItems().length; i++) {
                                var row = rgAllocation.get_masterTableView().get_dataItems()[i];
                                var AmountCell = row.get_cell("Amount");
                                var AmountCellValue = rgAllocation.get_batchEditingManager().getCellValue(AmountCell);
                                if (AmountCellValue == "") {
                                    AllocaAmt = parseFloat(AllocaAmt) + 0;
                                }
                                else {
                                    AllocaAmt = parseFloat(AllocaAmt) + parseFloat(numberFormat(AmountCellValue));
                                }
                            }
                            $find("<%=rntbTotal.ClientID %>").set_value(AllocaAmt);
                        }
                    }
                    rgAllocations_OnGridCreated($find("<%= rgAllocations.ClientID%>"), '')
                }
            }


            function lbAddNewRecord_OnClientClick(sender) {
                var rgAllocations = $find("<%= rgAllocations.ClientID %>")
                if ($find("<%= rgFlexReceiptsClient.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                    alert("Please select or enter filter value");
                }
                else {
                    rgAllocations.get_batchEditingManager().addNewRecord(rgAllocations.get_masterTableView());
                }
                return false;
            }



            // ------------------------------ For rgAllocation Amount Column On Blur ---------------------- //

            function rntbAmount_OnBlur(sender, args) {
                if (sender.get_value() == "") {
                    sender.set_value(0);
                }
            }

            function lbSaveChanges_OnClientClick(sender) {
                if ($find("<%= rgAllocations.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() == null) {
                    FlexAllocationXML = "";
                    var rgAllocations = $find("<%= rgAllocations.ClientID %>");
                    if (rgAllocations.get_batchEditingManager().hasChanges(rgAllocations.get_masterTableView()) == true) {
                        if (document.getElementById("<%= hfAmt.ClientID %>").value != $find("<%= rntbTotal.ClientID %>").get_value()) {
                            alert("Total must match");
                            return false;
                        }
                        else {
                            $find("<%=ralpFlexReceiptsClient.ClientID%>").show("<%= tblFlexReceiptClient.ClientID%>");
                            FormFlexAllocationXML();
                            PageMethods.ManageFlexAllocationXML("<flex_receipt_alloc>" + FlexAllocationXML + "</flex_receipt_alloc>", ManageFlexAllocationXMLSuccess, ManageFlexAllocationXMLFailure);
                        }
                    }
                    else {
                        alert("No Changes to save");
                    }
                    return false;
                }
                else {
                    return false;
                }
            }

            function ManageFlexAllocationXMLSuccess(result) {
                if (result.split("|")[0] == "ERROR") {
                    alert(result.split("|")[1]);
                }
                else {
                    BindRecordFlexReceiptAllocation();
                }
                $find("<%=ralpFlexReceiptsClient.ClientID%>").hide("<%= tblFlexReceiptClient.ClientID%>");
            }

            function ManageFlexAllocationXMLFailure(result) {
                $find("<%=ralpFlexReceiptsClient.ClientID%>").hide("<%= tblFlexReceiptClient.ClientID%>");
                alert(result.get_message());
            }


            function FormFlexAllocationXML() {
                FlexAllocationXML = "";
                // Updating 
                var rlbFlexAllocations = $find("<%= rlbFlexAllocations.ClientID %>")
                var listBoxItemCount = rlbFlexAllocations.get_items().get_count();
                for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                    var item = rlbFlexAllocations.getItem(listItemIndex)
                    FlexAllocationsXMLForm(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2].replace(',', ""), item.get_text().split("|")[3], "UPDATE");
                }
                // Inserting
                var masterTableview = $find("<%= rgAllocations.ClientID %>").get_masterTableView();
                var rgAllocations = $find("<%= rgAllocations.ClientID %>");

                var dataItemCount = masterTableview.get_dataItems().length;
                for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                    dataItem = masterTableview.get_dataItems()[itemIndex];
                    if (dataItem.get_itemIndexHierarchical() < 0) {
                        var DOS, Amount, pln_id;
                        var DOSValue, AmountValue, pln_idValue;
                        DOS = dataItem.get_cell("DOS");
                        DOSValue = new Date(rgAllocations.get_batchEditingManager().getCellValue(DOS)).format("dd-MMM-yyyy");
                        Amount = dataItem.get_cell("Amount");
                        AmountValue = rgAllocations.get_batchEditingManager().getCellValue(Amount).replace(',', "");
                        pln_id = dataItem.get_cell("PlnID");
                        pln_idValue = rgAllocations.get_batchEditingManager().getCellValue(pln_id);

                        FlexAllocationsXMLForm("", document.getElementById("<%=hfFlxRecID.ClientID %>").value, DOSValue, AmountValue, pln_idValue, "INSERT");
                    }
                    else
                        break;
                }
            }


            function FlexAllocationsXMLForm(flx_rec_alloc_id, flx_rec_id, DOS, Amount, pln_id, Mode) {
                FlexAllocationXML = FlexAllocationXML + "<flex_rece_alloc><flx_rec_all_id>" + flx_rec_alloc_id + "</flx_rec_all_id>"
                FlexAllocationXML = FlexAllocationXML + "<flx_rec_id>" + flx_rec_id + "</flx_rec_id>"
                FlexAllocationXML = FlexAllocationXML + "<date_of_service>" + DOS + "</date_of_service>"
                FlexAllocationXML = FlexAllocationXML + "<amount>" + Amount + "</amount>"
                FlexAllocationXML = FlexAllocationXML + "<pln_id>" + pln_id + "</pln_id>"
                FlexAllocationXML = FlexAllocationXML + "<flx_mode>" + Mode + "</flx_mode></flex_rece_alloc>"

            }

            function rgAllocations_OnBatchEditCellValueChanged(sender, args) {
                if (args.get_row().id.toString().indexOf("-") == -1) {
                    if (args.get_columnUniqueName() == "DOS" || args.get_columnUniqueName() == "Amount" || args.get_columnUniqueName() == "PlnID") {
                        var dataItem = args.get_row().control;
                        var FlxRecAllID = dataItem.getDataKeyValue("FlxRecAllID");
                        var FlxRecID = document.getElementById("<%= hfFlxRecID.ClientID %>").value;
                        var old_DOS = dataItem.getDataKeyValue("DOS");
                        var old_Amount = dataItem.getDataKeyValue("Amount");
                        if (dataItem.getDataKeyValue("PlnID") != null) {
                            var old_PlnID = dataItem.getDataKeyValue("PlnID");
                        }
                        if (args.get_columnUniqueName() == "DOS") {
                            var new_DOS = new Date(args.get_editorValue()).format("dd-MMM-yyyy");
                            var new_Amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Amount"));
                            if (old_PlnID != null) {
                                var new_PlnID = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "PlnID"));
                            }
                            else {
                                new_PlnID = "";
                            }

                        }
                        else if (args.get_columnUniqueName() == "Amount") {
                            var new_DOS = new Date(sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "DOS"))).format("dd-MMM-yyyy");
                            var new_Amount = args.get_editorValue();
                            if (old_PlnID != null) {
                                var new_PlnID = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "PlnID"));
                            }
                            else {
                                new_PlnID = "";
                            }
                        }

                        else if (args.get_columnUniqueName() == "PlnID") {
                            var new_DOS = new Date(sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "DOS"))).format("dd-MMM-yyyy");
                            var new_Amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Amount"));
                            var new_PlnID = args.get_editorValue();
                        }


                        var rlbFlexAllocations = $find("<%=rlbFlexAllocations.ClientID %>");
                        var matchItem = rlbFlexAllocations.findItemByValue(FlxRecAllID);

                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(FlxRecID + "|" + new_DOS + "|" + new_Amount + "|" + new_PlnID);
                            item.set_value(FlxRecAllID);
                            rlbFlexAllocations.trackChanges();
                            rlbFlexAllocations.get_items().add(item);
                            rlbFlexAllocations.commitChanges();
                        }
                        else {
                            if (new_DOS != old_DOS || new_Amount != old_Amount || new_PlnID != old_PlnID) {
                                matchItem.set_text(FlxRecID + "|" + new_DOS + "|" + new_Amount + "|" + new_PlnID);
                            }
                            else {
                                rlbFlexAllocations.trackChanges();
                                rlbFlexAllocations.get_items().remove(matchItem);
                                rlbFlexAllocations.commitChanges();
                            }
                        }
                    }
                }
            }
            // ------------------------------ Delete Column on rgAllocations ------------------------//


            function DeleteAllocation(sender) {
                var flx_rec_id = sender.getAttribute("FlxRecAllID");
                var AllocAmt = sender.getAttribute("Amount");
                var RcptAmt = document.getElementById("<%= hfAmt.ClientID %>").value
                var rgAllocations = $find("<%=rgAllocations.ClientID%>");
                if (rgAllocations.get_batchEditingManager().hasChanges(rgAllocations.get_masterTableView())) {
                    alert("There are unsaved changes.Please save or Cancel the changes");
                    return false;
                }
                else if (RcptAmt != ($find("<%= rntbTotal.ClientID %>").get_value() - AllocAmt)) {
                    alert("Total Must Match");
                    $find("<%= rntbTotal.ClientID %>").set_value(RcptAmt);
                    return false;
                }
                else {
                    if (confirm("Are you sure you want to delete? ") == true) {
                        $find("<%=ralpFlexReceiptsClient.ClientID%>").show("<%= tblFlexReceiptClient.ClientID%>");
                        FlexAllocationXML = "";
                        FlexAllocationsXMLForm(flx_rec_id, "", "", "", "", "DELETE");
                        PageMethods.ManageFlexAllocationXML("<flex_receipt_alloc>" + FlexAllocationXML + "</flex_receipt_alloc>", ManageFlexAllocationXMLSuccess, ManageFlexAllocationXMLFailure);
                    }
                    else {
                        return false;
                    }
                }
                $find("<%= rntbTotal.ClientID %>").set_value(RcptAmt);
                return false;
            }

            // -----------------------------Delete Column on rgAllocations End -------------------------------//

            // ------------------------------- Cancel Changes ------------------------------------//

            function lbCancelChanges_OnClientClick(sender) {
                var rgAllocations = $find("<%=rgAllocations.ClientID%>");
                if ($find("<%= rgFlexReceiptsClient.ClientID%>").get_masterTableView().get_dataItems().length == "0") {
                    alert("Please select/enter Filter value");
                    $find("<%=rntbTotal.ClientID %>").set_value("");
                    return false;
                }
                if (rgAllocations.get_batchEditingManager().hasChanges(rgAllocations.get_masterTableView()) == true) {
                    $find("<%= rntbTotal.ClientID %>").set_value(document.getElementById("<%= hfAmt.ClientID %>").value);
                    if (confirm("There are unsaved changes.Are you sure want to continue?") == false) {
                        return false;
                    }
                    else {
                        $find("<%= rntbTotal.ClientID %>").set_value(document.getElementById("<%= hfAmt.ClientID %>").value);
                        BindRecordFlexReceiptAllocation();
                        return false;
                    }

                }
                else {
                    ClearBatchEditingChangesSch(rgAllocations);
                    DeleteNegativeIndex(rgAllocations);
                    FilterCond();
                    $find("<%= rntbTotal.ClientID %>").set_value(document.getElementById("<%= hfAmt.ClientID %>").value);
                }
                return false;
            }

            function ClearBatchEditingChangesSch(sender) {
                $find("<%= rlbFlexAllocations.ClientID %>").get_items().clear();
                FlexAllocationXML = "";
                sender.get_batchEditingManager()._changes = {};
                $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                sender.repaint();
                return false;
            }

            // ----------------- Delete Negative Index --------------------//
            function DeleteNegativeIndex(sender) {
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


            // --------------------------Amount Column On blur -------------------------------//
            function numberFormat(currency) {
                var curr = currency.toString().split(".");
                var number = curr[0].replace(/[^0-9]/g, '');
                if (curr[0].indexOf("-") != -1)
                    number = "-" + number;
                if (curr[1] != undefined)
                    return number + "." + curr[1];
                else
                    return number
            }




            // ---------------------------- rgAllocations Ends  ----------------------------- // 

            /// --------------------------- rgChkBatSplitClient Starts ---------------------------------///

            function rcbChkBat_OnClientItemsRequesting(sender, args) {
                if ($find("<%= rgFlexReceiptsClient.ClientID%>").get_masterTableView().get_dataItems().length == "0") {
                    alert("Please select/enter Filter value");
                    args.set_cancel(true);
                }
                else {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["GrpID"] = $find("<%= rgFlexReceiptsClient.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpID");
                }
            }



            function rcbChkBat_SelectedIndexChanged(sender, args) {
                if (sender.get_value() != null) {
                    document.getElementById("<%=hfChkBatID.ClientID %>").value = sender.get_value();
                }
            }


            function rcbChkBat_OnClientBlur(sender, args) {
                if (sender.get_value() == "") {
                    sender.set_text("");
                    sender.get_items().clear();
                    document.getElementById("<%=hfChkBatID.ClientID %>").value = "";
                    BindEmptyChkBatchSplit();
                }
            }

            function rcbChkBat_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.set_text("");
                    document.getElementById("<%=hfChkBatID.ClientID %>").value = "";
                    BindEmptyChkBatchSplit();
                    sender.get_items().clear();
                }
            }

            function rbGetSplit_OnClientClicking(sender, args) {
                if (($find("<%= rgAllocations.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAllocations.ClientID %>").get_masterTableView())) == true) {
                    alert("There are unsaved changes.Please save or cancel changes");
                    $find("<%= rcbChkBat.ClientID %>").clearSelection();
                    $find("<%= rcbChkBat.ClientID %>").clearItems();
                    document.getElementById("<%=hfChkBatID.ClientID %>").value = "";
                    return false;
                }
                else {
                    if (document.getElementById("<%=hfChkBatID.ClientID %>").value == "") {
                        alert("Please select CheckBatch");
                        return false;
                    }
                    else {
                        $find("<%=ralpFlexReceiptsClient.ClientID%>").show("<%= tblFlexReceiptClient.ClientID%>");
                        PageMethods.GetCheckBatchSplit(document.getElementById("<%=hfChkBatID.ClientID %>").value, document.getElementById("<%= hfGrpID.ClientID %>").value, $find("<%=rgChkBatSplitClient.ClientID %>").get_masterTableView().get_sortExpressions().toString(), GetCheckBatchSplitSuccess, GetCheckBatchSplitFailure);
                    }
                }
                return false;
            }


            function GetCheckBatchSplitSuccess(Result) {
                var rgChkBatSplitClient = $find("<%=rgChkBatSplitClient.ClientID %>").get_masterTableView();
                if (Result.length > 0) {
                    if (Result[0].ErrMsg == "SUCCESS") {
                        rgChkBatSplitClient.set_dataSource(Result);
                        rgChkBatSplitClient.dataBind();
                        rgAllocations_OnGridCreated($find("<%=rgChkBatSplitClient.ClientID %>"), '');
                    }
                    else {
                        alert(Result[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyChkBatchSplit();
                }
                $find('<%= ralpFlexReceiptsClient.ClientID %>').hide('<%= tblFlexReceiptClient.ClientID %>');
                return false;
            }

            function GetCheckBatchSplitFailure(Result) {
                $find("<%=ralpFlexReceiptsClient.ClientID%>").hide("<%= tblFlexReceiptClient.ClientID%>");
                alert(Result.get_message());
                return false;

            }

            function BindEmptyChkBatchSplit() {
                var rgChkBatSplitClient = $find("<%= rgChkBatSplitClient.ClientID%>").get_masterTableView();
                rgChkBatSplitClient.clearSelectedItems();
                rgChkBatSplitClient.set_virtualItemCount(0);
                rgChkBatSplitClient.set_dataSource(new Array());
                rgChkBatSplitClient.dataBind();
                rgAllocations_OnGridCreated($find("<%= rgChkBatSplitClient.ClientID %>"), '');

                return false;
            }

            function rgChkBatSplitClient_Oncommand(sender, args) {
                args.set_cancel(true);

                if (args.get_commandName() == "Sort") {
                    if ($find("<%= rgFlexReceiptsClient.ClientID%>").get_masterTableView().get_dataItems().length == "0" || document.getElementById("<%=hfChkBatID.ClientID %>").value == "") {
                        alert("Please select CheckBatch");
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%=ralpFlexReceiptsClient.ClientID%>").show("<%= tblFlexReceiptClient.ClientID%>");
                        PageMethods.GetCheckBatchSplit(document.getElementById("<%=hfChkBatID.ClientID %>").value, document.getElementById("<%= hfGrpID.ClientID %>").value, $find("<%=rgChkBatSplitClient.ClientID %>").get_masterTableView().get_sortExpressions().toString(), GetCheckBatchSplitSuccess, GetCheckBatchSplitFailure);
                    }
                }
            }

            /// --------------------------- rgChkBatSplitClient Ends ---------------------------------///


        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblFlexReceiptClient" runat="server" style="table-layout: fixed" width="100%">
            <tr>
                <td>
                    <table runat="server" style="table-layout: fixed" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgFlexReceiptsClient" runat="server" HeaderStyle-Font-Bold="true"
                                    AllowSorting="True" AllowFilteringByColumn="true" GroupingSettings-CaseSensitive="false"
                                    PageSize="10" Width="100%" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                    PagerStyle-Mode="NextPrevAndNumeric" PagerStyle-PageButtonCount="15" onkeydown="rgFlexReceiptsClient_gridKeyDown(event);">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" SaveScrollPosition="true" />
                                        <ClientEvents OnCommand="rgFlexReceiptsClient_OnCommand" OnGridCreated="rgFlexReceiptsClient_OnGridCreated"
                                            OnRowSelecting="rgFlexReceiptsClient_OnRowSelecting" OnRowDeselecting="rgFlexReceiptsClient_OnRowDeselecting" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="FlxRecID" ClientDataKeyNames="FlxRecID,GrpID,GrpNum,GrpName,RecBchDate,Amount,DocNum,ReceiptType,Memo,Description,RepLocCode,Location"
                                        CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                        <CommandItemTemplate>
                                            <table id="tblQueCmdItmTmplate" runat="server" width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblQueryFlxReceipts" runat="server" Text="Flex Receipts"></asp:Label>
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkGetRecord" runat="server" Text="Get Receipts(F8)" CommandName="Rebind"
                                                            OnClientClick="return rbGetReceipts_OnClientClicking(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkQueClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkQueClearFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkQueShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkQueShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgQueRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgQueRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <NoRecordsTemplate>
                                            No Flex Receipts Records to Display
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn DataField="FlxRecID" FilterControlAltText="Filter FlxRecID column"
                                                AutoPostBackOnFilter="true" HeaderText="" SortExpression="FlxRecID" UniqueName="FlxRecID"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="0%" Visible="false">
                                                <HeaderStyle Width="0px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="GrpID" FilterControlAltText="Filter GrpID column"
                                                AutoPostBackOnFilter="true" HeaderText="Grp ID" SortExpression="Grp ID" UniqueName="GrpID"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="0%">
                                                <HeaderStyle Width="0px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="GrpNum" DataType="System.String" FilterControlAltText="Filter GrpNum column"
                                                AutoPostBackOnFilter="false" HeaderText="Grp Num" SortExpression="GrpNum" UniqueName="GrpNum"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="90%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbGroup" runat="server" HighlightTemplatedItems="true"
                                                        AppendDataBoundItems="true" EmptyMessage="" Width="150px" DropDownWidth="400px"
                                                        EnableLoadOnDemand="true" MarkFirstMatch="true" AutoPostBack="false" DataTextField="grp_num"
                                                        OnClientDropDownOpening="rcbGroup_OnClientDropDownOpening" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                        OnClientKeyPressing="rcb_OnClientKeyPressing" Filter="StartsWith" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                                                        OnClientDropDownClosed="Grp_OnClientDropDownClosed" ChangeTextOnKeyBoardNavigation="true">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left">
                                                                        <asp:Label ID="lblName" runat="server" Text="Name">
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
                                              <td align="left" >
                                                    #= Attributes.name #     
                                               </td>
                                               
                                       </tr>
                                 </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbFiltrcbGroup" runat="server">
                                                        <script type="text/javascript">
                                                            function Grp_OnClientDropDownClosed(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (sender.get_value() != "") {
                                                                    tableView.filter("GrpID", sender.get_value(), "EqualTo");
                                                                }
                                                                else {
                                                                    tableView.filter("GrpID", sender.get_value(), "NoFilter");
                                                                }

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="GrpName" FilterControlAltText="Filter GrpName column"
                                                AutoPostBackOnFilter="true" HeaderText="Grp Name" SortExpression="GrpName" UniqueName="GrpName"
                                                AllowFiltering="false" FilterControlWidth="70%">
                                                <HeaderStyle Width="300px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridDateTimeColumn DataField="RecBchDate" HeaderText="Rec Bch Date" FilterControlWidth="70%"
                                                FilterControlAltText="Filter RecBchDate column" HeaderStyle-Width="120px" DataType="System.DateTime"
                                                PickerType="None" SortExpression="RecBchDate" AllowFiltering="true" FilterDateFormat="MM-dd-yyyy"
                                                UniqueName="RecBchDate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                HeaderStyle-Font-Bold="true" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true">
                                                <FilterTemplate>
                                                    <telerik:RadDatePicker ID="rdpRecBchDate" runat="server" Width="100px" DatePopupButton-Visible="false"
                                                        MinDate="01-01-1990" MaxDate="01-01-3000">
                                                        <DateInput ID="dirdpRecBchDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                            ClientEvents-OnBlur="rdpRecBchDate_OnBlur" DateFormat="MM-dd-yyyy" DateInput-DateFormat="MM-dd-yyyy">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <telerik:RadScriptBlock ID="rsbRecBchDate" runat="server">
                                                        <script type="text/javascript">
                                                            function rdpRecBchDate_OnBlur(sender, args) {
                                                                if (sender.get_value() != "") {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                    tableView.filter("RecBchDate", date, "EqualTo");
                                                                }
                                                                else {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate();
                                                                    tableView.filter("RecBchDate", date, "NoFilter");
                                                                }
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter Amount column"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Amount"
                                                FilterControlWidth="70%" SortExpression="Amount" UniqueName="Amount" DataFormatString="{0:n}">
                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="150px" HorizontalAlign="right" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="DocNum" FilterControlAltText="Filter DocNum column"
                                                AutoPostBackOnFilter="true" HeaderText="Document Num" SortExpression="DocNum"
                                                UniqueName="DocNum" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ReceiptType" FilterControlAltText="Filter ReceiptType Column"
                                                AutoPostBackOnFilter="true" HeaderText="Receipt Type" SortExpression="ReceiptType"
                                                UniqueName="ReceiptType" FilterControlWidth="70%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbFilReceiptType" runat="server" Width="100px" MarkFirstMatch="true"
                                                        OnClientKeyPressing="rcb_OnClientKeyPressing" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                        SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ReceiptType").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbFilReceiptType_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                            <telerik:RadComboBoxItem runat="server" Text="TRANSFER" Value="TRANSFER" />
                                                            <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                            <telerik:RadComboBoxItem runat="server" Text="CASH" Value="CASH" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbReceType" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbFilReceiptType_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (sender.get_value() != "All") {
                                                                    tableView.filter("ReceiptType", args.get_item().get_value(), "EqualTo");
                                                                }
                                                                else {
                                                                    tableView.filter("ReceiptType", args.get_item().get_value(), "NoFilter");
                                                                }

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Memo" FilterControlAltText="Filter Memo column"
                                                AutoPostBackOnFilter="true" HeaderText="Memo" SortExpression="Memo" UniqueName="Memo"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter Description column"
                                                CurrentFilterFunction="StartsWith" HeaderText="Batch Description" SortExpression="Description"
                                                UniqueName="Description" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="RepLocCode" FilterControlAltText="Filter RepLocCode column"
                                                CurrentFilterFunction="StartsWith" HeaderText="Rep Loc Code" SortExpression="RepLocCode"
                                                UniqueName="RepLocCode" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Location" FilterControlAltText="Filter Location column"
                                                CurrentFilterFunction="StartsWith" HeaderText="Location" SortExpression="Location"
                                                UniqueName="Location" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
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
                <td style="width: 100%">
                    <table runat="server" width="95%" style="white-space: nowrap;">
                        <tr>
                            <td valign="top" style="width: 50%">
                                <table runat="server" width="95%" style="white-space: nowrap;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgAllocations" runat="server" HeaderStyle-Font-Bold="true" AllowSorting="false"
                                                AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                                AllowFilteringByColumn="false" Width="100%" GridLines="None" CellSpacing="0">
                                                <ValidationSettings ValidationGroup="vgAllocations" />
                                                <ClientSettings Selecting-AllowRowSelect="true">
                                                    <ClientEvents OnGridCreated="rgAllocations_OnGridCreated" OnBatchEditOpening="rgAllocations_OnBatchEditOpening"
                                                        OnBatchEditOpened="rgAllocations_OnBatchEditOpened" OnBatchEditClosed="rgAllocation_OnBatchEditClosed"
                                                        OnCommand="function(){}" OnRowDeleted="rgAllocations_OnRowDeleted" OnBatchEditCellValueChanged="rgAllocations_OnBatchEditCellValueChanged"
                                                        OnRowDataBound="rgAllocations_OnRowDataBound" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                    <ClientEvents />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="FlxRecAllID,DOS,Amount,EffDate,TermDate, PlnNum, PlnID,FlxRecID,PlnID"
                                                    ClientDataKeyNames="FlxRecAllID,Amount,DOS,EffDate,TermDate, PlnNum, PlnID,FlxRecID"
                                                    EditMode="Batch">
                                                    <BatchEditingSettings EditType="Row" />
                                                    <CommandItemSettings ShowRefreshButton="true" />
                                                    <CommandItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td>
                                                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                                        OnClientClick="return lbAddNewRecord_OnClientClick(this);" />
                                                                </td>
                                                                <td>
                                                                    <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Allocation" OnClientClick="return lbAddNewRecord_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td style="padding-left: 10px;">
                                                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                                        OnClientClick="return lbSaveChanges_OnClientClick(this);" />
                                                                </td>
                                                                <td>
                                                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return lbSaveChanges_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="padding-left: 10px;">
                                                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                        OnClientClick="return lbCancelChanges_OnClientClick(this);" />
                                                                </td>
                                                                <td>
                                                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return lbCancelChanges_OnClientClick(this);"></asp:LinkButton>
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
                                                        <telerik:GridTemplateColumn DataField="FlxRecAllID" HeaderText="" SortExpression="FlxRecAllID"
                                                            UniqueName="FlxRecAllID" Visible="false">
                                                            <HeaderStyle Width="0px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                            <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            <ClientItemTemplate>
                                                                        #= FlxRecAllID #
                                                            </ClientItemTemplate>
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DOS" DataType="System.DateTime" HeaderText="DOS"
                                                            SortExpression="DOS" UniqueName="DOS">
                                                            <EditItemTemplate>
                                                                <telerik:RadDatePicker ID="rdpDOS" runat="server" Width="100px" AutoPostBack="false"
                                                                    MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                                                    <DateInput ID="diDOS" runat="server" TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblErrDOS" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvDOS" runat="server" ControlToValidate="rdpDOS"
                                                                    Display="Dynamic" ForeColor="Red" ValidationGroup="vgAllocations">Please select<br />Date of Service</asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                                        #= DOS #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20%" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="20%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="Amount" DataType="System.Decimal" HeaderText="Amount"
                                                            SortExpression="Amount" UniqueName="Amount">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbAmount" Width="80px" runat="server" MaxLength="12"
                                                                    Style="text-align: right" TabIndex="12" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    <ClientEvents OnBlur="rntbAmount_OnBlur" />
                                                                    <EnabledStyle CssClass="RightAlign" />
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblErrAmt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvAmt" runat="server" ControlToValidate="rntbAmount"
                                                                    Display="Dynamic" ForeColor="Red" ValidationGroup="vgAllocations">Please Enter<br />Amount</asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                                        #= Amount #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20%" />
                                                            <ItemStyle HorizontalAlign="Right" Width="20%" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PlnNum" HeaderText="Plans" SortExpression="PlnNum"
                                                            UniqueName="PlnNum">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbPlans" runat="server" AppendDataBoundItems="true" Width="90%"
                                                                    DropDownWidth="600px" EnableLoadOnDemand="true" DataValueField="pln_id" Filter="StartsWith"
                                                                    AllowCustomText="true" TabIndex="13" MarkFirstMatch="true" DataTextField="pln_num"
                                                                    ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" HighlightTemplatedItems="true"
                                                                    OnClientDropDownClosed="rcbPlans_OnClientDropDownClosed" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                                    OnClientItemsRequesting="rcbPlans_OnClientItemsRequesting" OnClientItemsRequested="rcbGroup_OnClientItemsRequested">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblPlanNum" runat="server" Text="Plan Num"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblTermDate" runat="server" Text="Term Date">
                                                                                    </asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 300px;">
                                                                                    <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ClientItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 100px;">
                                                                         #= Attributes.pln_num #
                                                                 </td>
                                                                 <td align="left" style="width: 100px;">
                                                                       #= Attributes.effective_date #
                                                                 </td>
                                                                 <td align="left" style="width: 100px;">
                                                                        #= Attributes.termination_date #
                                                                 </td>
                                                                  <td align="left" style="width: 300px;">
                                                                       #= Attributes.description #
                                                                  </td>
                                                            </tr>
                                                        </table>
                                                                    </ClientItemTemplate>
                                                                    <WebServiceSettings Path="../wsAccount.asmx" Method="GetPlans">
                                                                    </WebServiceSettings>
                                                                </telerik:RadComboBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= PlnNum #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="20%" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle Width="20%" HorizontalAlign="Left" VerticalAlign="top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PlnID" FilterControlAltText="Filter TemplateColumn5 column"
                                                            HeaderText="" UniqueName="PlnID" Visible="true">
                                                            <ClientItemTemplate>
                                                            #= PlnID  #
                                                            </ClientItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbPlnID" runat="server">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="EffDate" DataType="System.DateTime" HeaderText="Eff Date"
                                                            SortExpression="EffDate" UniqueName="EffDate">
                                                            <ClientItemTemplate>
                                                                #= EffDate #
                                                            </ClientItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblEffectiveDate" runat="server" SkinID="NoBold"></asp:Label>
                                                            </EditItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="15%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="TermDate" DataType="System.DateTime" HeaderText="Term Date"
                                                            SortExpression="TermDate" UniqueName="TermDate">
                                                            <ClientItemTemplate>
                                                            #= TermDate #
                                                            </ClientItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblTerminationDate" runat="server" SkinID="NoBold"></asp:Label>
                                                            </EditItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="15%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteAlloc"
                                                            ConfirmText="Are you sure you want to delete ?">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="True" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <telerik:RadListBox ID="rlbFlexAllocations" runat="server" Style="display: none;">
                                            </telerik:RadListBox>
                                        </td>
                                    </tr>
                                </table>
                                <table width="35%">
                                    <tr align="right">
                                        <td>
                                            <telerik:RadNumericTextBox ID="rntbTotal" runat="server" Width="43%" Style="text-align: right;"
                                                MaxLength="12" Enabled="false" DataFormatString="{0:n2}">
                                            </telerik:RadNumericTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td valign="top" style="width: 40%">
                                <table>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblCheckBatch" runat="server" Text="Check Batch"></asp:Label>
                                            <telerik:RadComboBox ID="rcbChkBat" runat="server" AppendDataBoundItems="true" EmptyMessage="Select"
                                                Width="150px" DropDownWidth="600px" EnableLoadOnDemand="true" DataValueField="chk_bat_id"
                                                MarkFirstMatch="true" DataTextField="chk_bat_id" Text='<%#Bind("CHK_BAT_ID") %>'
                                                Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false"
                                                HighlightTemplatedItems="true" OnClientItemsRequesting="rcbChkBat_OnClientItemsRequesting"
                                                OnClientSelectedIndexChanged="rcbChkBat_SelectedIndexChanged" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                                                OnClientKeyPressing="rcb_OnClientKeyPressing" OnClientBlur="rcbChkBat_OnClientBlur"
                                                OnClientDropDownClosed="rcbChkBat_OnClientDropDownClosed">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblBatch" runat="server" Text="Batch"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 300px;">
                                                                <asp:Label ID="lblBatName" runat="server" Text="Batch Name"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblDate" runat="server" Text="Date">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 100px;">
                                                                         #= Text #
                                                                 </td>
                                                                 <td align="left" style="width: 300px;">
                                                                       #= Attributes.batch_name #
                                                                 </td>
                                                                 <td align="left" style="width: 100px;">
                                                                        #= Attributes.batch_date #
                                                                 </td>                                                                 
                                                            </tr>
                                                        </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsAccount.asmx" Method="GetCheckBatches">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <telerik:RadButton ID="rbGetSplit" runat="server" Text="Get Split" ToolTip="Enter value for Get Split"
                                                OnClientClicked="rbGetSplit_OnClientClicking" AutoPostBack="false">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                                <table id="tblCheckBatch" runat="server" width="100%" style="white-space: nowrap;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgChkBatSplitClient" runat="server" HeaderStyle-Font-Bold="true"
                                                AllowSorting="True" GroupingSettings-CaseSensitive="false" Width="100%" GridLines="None"
                                                CellSpacing="0" AllowFilteringByColumn="false">
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings Selecting-AllowRowSelect="true">
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgAllocations_OnGridCreated" OnCommand="rgChkBatSplitClient_Oncommand" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top">
                                                    <CommandItemSettings ShowAddNewRecordButton="false" ShowRefreshButton="false" />
                                                    <CommandItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td>
                                                                    <asp:Label ID="lblTitle" runat="server" Text="Check Batch Split"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="EffDate" FilterControlAltText="Filter EffDate column"
                                                            HeaderText="Eff Date" SortExpression="EffDate" UniqueName="EffDate" DataFormatString="{0:MM-dd-yyyy}">
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="TermDate" FilterControlAltText="Filter TermDate column"
                                                            HeaderText="Term Date" SortExpression="TermDate" UniqueName="TermDate" DataFormatString="{0:MM-dd-yyyy}">
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter Amount column"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Amount"
                                                            SortExpression="Amount" UniqueName="Amount" DataFormatString="{0:n2}">
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle Width="100px" HorizontalAlign="right" VerticalAlign="top" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfFlxRecID" runat="server" />
                    <asp:HiddenField ID="hfGrpID" runat="server" />
                    <asp:HiddenField ID="hfChkBatID" runat="server" />
                    <asp:HiddenField ID="hfAmt" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
