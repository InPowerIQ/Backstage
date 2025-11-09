<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ADSTreatmentList.aspx.vb"
    Inherits="ADS_ADSTreatmentList" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .lblUpperCase
        {
            text-transform: uppercase !important;
        }
    </style>
</head>
<body>
    <form id="fmADSTreatList" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmADSTreatList" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpADSTreatList" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramADSTreatList" runat="server" ClientEvents-OnRequestStart="OnRequestStart">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblTreatmentList">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblTreatmentList" LoadingPanelID="ralpADSTreatList" />
                        <telerik:AjaxUpdatedControl ControlID="hfCopyInsert" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblrgTrmt">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblrgTrmt" LoadingPanelID="ralpADSTreatList" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsADSTreatList" runat="server">
            <script type="text/javascript" language="javascript">
                var mode = "";
                var empCmdName = "";
                var trmtDetFlag = ""; // Flag for treatment details. "Y" if details available and vice versa.
                var openingItemIndex = ""; // variable for batch edit opening item index - used to get the index after validation success
                var rowClickedFlag = "Y";

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function rpbGroups_OnClientItemCollapse(sender, args) {
                    args.get_item().set_text("Group - " + $find("<%= ucGroupForGridgrp.ClientID %>" + "_rcbGroup")._originalText + " - " + $find("<%= rtbSourceName.ClientID %>").get_value());
                }

                function rbFind_OnClientClicked(sender, args) {
                    ucSearchGroup(" g.school_flag='Y' ", "N");
                    return false;
                }

                function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                    document.getElementById("<%= hfGroupId.ClientID %>").value = GrpID;
                    document.getElementById("<%= btnGrpSelect.ClientID %>").click();
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function OnRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("rbPrint") >= 0) {
                        args.set_enableAjax(false);
                    }
                }


                function rgTreatmentList_OnGridCreated(sender, args) {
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
                    var provdecidedHt = browserWinHeight * 0.40;

                    if (scrollArea != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {

                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }
                window.onresize = function () {
                    rgTreatmentList_OnGridCreated($find("<%= rgTreatmentList.ClientID %>"), '');
                }

                function rgTreatmentList_OnCommand(sender, args) {              
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select a Group");
                        args.set_cancel(true);
                    }

                    if (args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("VgTreatmentList")) {
                            args.set_cancel(true);
                        }
                    }

                    var PlanNetworkChanges = sender.get_batchEditingManager().hasChanges(sender.get_masterTableView());
                    if (args.get_commandName() == "Filter") {
                        if (PlanNetworkChanges == true) {
                            alert("Please Save or Cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                }

                // Added by Karthik on 11-17-2016
                function rgTreatmentList_OnRowSelected(sender, args) {
                    if (rowClickedFlag == "N") {
                        sender.get_batchEditingManager()._tryCloseEdits(sender.get_masterTableView());
                    }
                    rowClickedFlag = "N";
                }

                function rgTreatmentList_OnRowClick(sender, args) {
                    rowClickedFlag = "Y";
                }

                function rbCopy_OnClientClicking(sender, args) {
                    var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup");
                    if (rcbGroup.get_value() == "") {
                        alert("Please select a group to copy the treatments to");
                        args.set_cancel(true);
                    }

                    else if (rcbGroup.get_value() == document.getElementById("<%= hfGroupId.ClientID %>").value) {
                        alert("Please select a different group to copy");
                        args.set_cancel(true);
                    }


                }

                function rbPrint_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select a group.");
                        args.set_cancel(true);
                    }
                }

                function rbPrint_OnClientClicked(sender, args) {
                    var ShowAll;
                    $find('<%= ralpADSTreatList.ClientID %>').show('<%= tblTreatmentList.ClientID%>');
                    var GroupId = document.getElementById("<%= hfGroupId.ClientID %>").value;
                    if ($telerik.findElement($find("<%= rgTreatmentList.ClientID %>").get_element(), "cbShowall").checked) {
                        ShowAll = "Y";
                    }
                    else {
                        ShowAll = "N";
                    }
                    paramlist = "+P_GRP_ID=" + GroupId + "+P_FOR_EXCEL=Y" + "+P_SHOW_ALL=" + ShowAll;
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.CallTRDXStoredProcedure(GroupId, ShowAll, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("ads_group_treatments", "EXCEL", paramlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("ads_group_treatments", "EXCEL", paramlist, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.CallTRDXStoredProcedure(GroupId, ShowAll, RunReportSuccess, RunReportFailure);
                        }
                    }
                }

                function RunReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retVal.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                   
                    }
                    else {
                        alert(retVal);
                    }
                 $find('<%= ralpADSTreatList.ClientID %>').hide('<%= tblTreatmentList.ClientID %>');
                }

                function RunReportFailure(result) {
                    $find('<%= ralpADSTreatList.ClientID %>').hide('<%= tblTreatmentList.ClientID %>');
                    alert(result.get_message());
                }
          

                 function getRadWindow() {
                        var oWindow = null;
                        if (window.radWindow)
                            oWindow = window.radWindow;
                        else if (window.frameElement.radWindow)
                            oWindow = window.frameElement.radWindow;
                            return oWindow;
                 }

         function rcbSourceGrp_OnClientKeyPressing(sender, args) {
                    if (event.keyCode == 13 || event.keyCode == 10){
                        if (document.activeElement.className == "rcbInput radPreventDecorate") {
                            document.activeElement.blur();
                            return false;
                        }
                    }
                  }
                
                function rcbSourceGrp_SelectedIndexChange(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_highlightedItem().get_value();
                        var rtbSourceName = $find("<%= rtbSourceName.ClientID %>");
                        var grpname = sender.get_highlightedItem().get_attributes().getAttribute("name");
                        rtbSourceName.set_value(grpname);

                    }
                }

                function rcbSourceGrp_OnClientTextChange(sender, args) {                  
                    if (sender.get_text() == "") {
                        $find("<%= rtbSourceName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                        var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup");
                        rcbGroup.clearSelection();
                        $find("<%= rtbTrmtCpyGrpName.ClientID %>").set_value("");
                        $telerik.findElement($find("<%= rgTreatmentList.ClientID %>").get_element(), "cbShowall").checked = false;
                    }
                }

                function rcbDestinationGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        var rtbTrmtCpyGrpName = $find("<%= rtbTrmtCpyGrpName.ClientID %>");
                        var grpname = sender.get_highlightedItem().get_attributes().getAttribute("name");
                        rtbTrmtCpyGrpName.set_value(grpname);
                    }
                }

                function rcbDestinationGroup_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {                         
                        $find("<%= rtbTrmtCpyGrpName.ClientID %>").set_value("");
                    }
                }

                function rcbDestinationGroup_TextChange(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbTrmtCpyGrpName.ClientID %>").set_value("");
                    }
                }

                function InitInsert_Click(sender) {
                    var grid = $find('<%= rgTreatmentList.ClientID%>');
                    grid.clearSelectedItems();
                    empCmdName = "Insert";
                    grid.get_masterTableView().fireCommand("InitInsert", "")
                    return false;
                }

                // Added by Karthik on 11-16-2016
                function rgTreatmentList_OnBatchEditOpening(sender, args) {                   
                    var itemIndexHier = args.get_row().id.split("__")[1];
                    var itemIndex = parseInt(itemIndexHier) + parseInt(sender.get_masterTableView().get_dataItems().length) - parseInt(document.getElementById("<%= hfItemsCount.ClientID %>").value);
                    if (itemIndexHier >= 0) {
                        if (args.get_columnUniqueName() == "UNIT_BASED_BILLING" && trmtDetFlag == "") {
                            var TrmtModId = sender.get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("TRMT_MOD_ID");
                            openingItemIndex = itemIndex;
                            $find("<%= ralpADSTreatList.ClientID %>").show("<%= tblrgTrmt.ClientID %>");
                            PageMethods.GetTreatmentList(TrmtModId, GetTreatmentListSuccess, GetTreatmentListFailure);
                        }
                        if (trmtDetFlag == "Y") {
                            if (document.getElementById("<%=hfTrmtCanEdit.ClientID %>").value == 0) {
                                if (args.get_columnUniqueName() == "ListTreatment" || args.get_columnUniqueName() == "TypeTrmtList" || args.get_columnUniqueName() == "CPT_CODE") {
                                    args.set_cancel(true);
                                }
                            }
                            else {
                                if (args.get_columnUniqueName() == "TypeTrmtList") {
                                    args.set_cancel(true);
                                }
                            }

                        }


                        else if (trmtDetFlag == "") {
                            args.set_cancel(true);
                        }

                        if (args.get_columnUniqueName() == "UNIT_BASED_BILLING") {
                            if (trmtDetFlag != "") {
                                $find("<%= ralpADSTreatList.ClientID %>").hide("<%= tblrgTrmt.ClientID %>");
                            }
                            trmtDetFlag = "";
                        }
                    }
                }

                function GetTreatmentListSuccess(result) {
                    if (result.toString().indexOf("ERROR") != -1) {
                        alert(result.split("|")[1]);
                        $find("<%= ralpADSTreatList.ClientID %>").hide("<%= tblrgTrmt.ClientID %>");
                        return false;
                    }
                    var grid = $find("<%= rgTreatmentList.ClientID%>");
                    if (result == 0 || result == "") {
                        trmtDetFlag = "N";
                    }
                    else {
                        trmtDetFlag = "Y";
                    }
                    grid.get_batchEditingManager().openRowForEdit(grid.get_masterTableView().get_dataItems()[openingItemIndex].get_element());
                }

                function GetTreatmentListFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpADSTreatList.ClientID %>").hide("<%= tblrgTrmt.ClientID %>");
                }

                function rgReceipts_OnBatchEditOpened(sender, args) {

                    if (args.get_columnUniqueName() == "DISPLAY_FLAG") {
                        if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                            var element = document.createElement("input");
                            element.setAttribute("type", "checkbox");
                            element.setAttribute("disabled", "true");
                            element.style.textAlign = "center";
                            args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                            args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                        }
                    }

                    else if ((empCmdName == "Insert")) {

                        var AnciCell = args.get_row();
                        document.getElementById($telerik.findControl(args.get_row(), "rtbTreatment").get_id().replace("ListTreatment_rtbTreatment", "DISPLAY_FLAG_cbEDisp")).checked = true;
                        var rntbBilledUnit = $telerik.findElement(args.get_row(), "rntbBilledUnit_wrapper");
                        var rntbUnitCost = $telerik.findElement(args.get_row(), "rntbUnitCost_wrapper");
                        var rntbUnitMinutes = $telerik.findElement(args.get_row(), "rntbUnitMinutes_wrapper");

                        if (rntbBilledUnit != null) {
                            $telerik.findControl(args.get_row(), "rntbBilledUnit").set_value("0");
                        }
                        if (rntbUnitCost != null) {
                            $telerik.findControl(args.get_row(), "rntbUnitCost").set_value("0");
                        }
                        if (rntbUnitMinutes != null) {
                            $telerik.findControl(args.get_row(), "rntbUnitMinutes").set_value("0");
                        }
                    }

                    else if ((empCmdName == "CopyInsert")) {

                        if ($telerik.findControl(sender.get_masterTableView().get_dataItems()[0].get_cell("ListTreatment"), "rtbTreatment") != null) {
                            $find($telerik.findControl(sender.get_masterTableView().get_dataItems()[0].get_cell("ListTreatment"), "rtbTreatment").get_id()).set_value(batcheditcopyvalues.split('|')[0]);
                        }

                        if ($telerik.findControl(sender.get_masterTableView().get_dataItems()[0].get_cell("CPT_CODE"), "rtbCptCode") != null) {
                            $find($telerik.findControl(sender.get_masterTableView().get_dataItems()[0].get_cell("CPT_CODE"), "rtbCptCode").get_id()).set_value(batcheditcopyvalues.split('|')[2]);
                        }

                        if ($telerik.findControl(sender.get_masterTableView().get_dataItems()[0].get_cell("UNIT_COST"), "rntbUnitCost") != null) {
                            $find($telerik.findControl(sender.get_masterTableView().get_dataItems()[0].get_cell("UNIT_COST"), "rntbUnitCost").get_id()).set_value(batcheditcopyvalues.split('|')[3]);
                        }

                        if ($telerik.findControl(sender.get_masterTableView().get_dataItems()[0].get_cell("TypeTrmtList"), "rcbTrmtType") != null) {
                            $find($telerik.findControl(sender.get_masterTableView().get_dataItems()[0].get_cell("TypeTrmtList"), "rcbTrmtType").get_id()).set_text(batcheditcopyvalues.split('|')[1]);
                        }

                        if ($telerik.findControl(sender.get_masterTableView().get_dataItems()[0].get_cell("BILLED_UNITS"), "rntbBilledUnit") != null) {
                            $find($telerik.findControl(sender.get_masterTableView().get_dataItems()[0].get_cell("BILLED_UNITS"), "rntbBilledUnit").get_id()).set_value(batcheditcopyvalues.split('|')[4]);
                        }

                        if ($telerik.findElement(sender.get_masterTableView().get_dataItems()[0].get_cell("DISPLAY_FLAG"), "cbEDisp") != null) {
                            if (batcheditcopyvalues.split('|')[5] == "True")
                                document.getElementById($telerik.findElement(sender.get_masterTableView().get_dataItems()[0].get_cell("DISPLAY_FLAG"), "cbEDisp").id).checked = true;
                            else
                                document.getElementById($telerik.findElement(sender.get_masterTableView().get_dataItems()[0].get_cell("DISPLAY_FLAG"), "cbEDisp").id).checked = false;
                        }

                        if ($telerik.findElement(sender.get_masterTableView().get_dataItems()[0].get_cell("BILLABLE_FLAG"), "cbEBillFlag") != null) {
                            if (batcheditcopyvalues.split('|')[6] == "True")
                                document.getElementById($telerik.findElement(sender.get_masterTableView().get_dataItems()[0].get_cell("BILLABLE_FLAG"), "cbEBillFlag").id).checked = true;
                            else
                                document.getElementById($telerik.findElement(sender.get_masterTableView().get_dataItems()[0].get_cell("BILLABLE_FLAG"), "cbEBillFlag").id).checked = false;
                        }

                        if ($telerik.findElement(sender.get_masterTableView().get_dataItems()[0].get_cell("ALLOW_FOR_PREVENTATIVE_FLAG"), "cbEAllowPreven") != null) {
                            if (batcheditcopyvalues.split('|')[7] == "True")
                                document.getElementById($telerik.findElement(sender.get_masterTableView().get_dataItems()[0].get_cell("ALLOW_FOR_PREVENTATIVE_FLAG"), "cbEAllowPreven").id).checked = true;
                            else
                                document.getElementById($telerik.findElement(sender.get_masterTableView().get_dataItems()[0].get_cell("ALLOW_FOR_PREVENTATIVE_FLAG"), "cbEAllowPreven").id).checked = false;
                        }

                        if ($telerik.findElement(sender.get_masterTableView().get_dataItems()[0].get_cell("UNIT_BASED_BILLING"), "cbEUnitBase") != null) {
                            if (batcheditcopyvalues.split('|')[8] == "True")
                                document.getElementById($telerik.findElement(sender.get_masterTableView().get_dataItems()[0].get_cell("UNIT_BASED_BILLING"), "cbEUnitBase").id).checked = true;
                            else
                                document.getElementById($telerik.findElement(sender.get_masterTableView().get_dataItems()[0].get_cell("UNIT_BASED_BILLING"), "cbEUnitBase").id).checked = false;
                        }
                    }

                    if (args.get_columnUniqueName() == "BILLABLE_FLAG") {
                        if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                            var element = document.createElement("input");
                            element.setAttribute("type", "checkbox");
                            element.setAttribute("disabled", "true");
                            element.style.textAlign = "center";
                            args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                            args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";

                        }
                    }
                    if (args.get_columnUniqueName() == "ALLOW_FOR_PREVENTATIVE_FLAG") {
                        if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                            var element = document.createElement("input");
                            element.setAttribute("type", "checkbox");
                            element.setAttribute("disabled", "true");
                            element.style.textAlign = "center";
                            args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                            args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";

                        }
                    }
                    if (args.get_columnUniqueName() == "UNIT_BASED_BILLING") {
                        if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                            var element = document.createElement("input");
                            element.setAttribute("type", "checkbox");
                            element.setAttribute("disabled", "true");
                            element.style.textAlign = "center";
                            args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                            args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                        }
                        empCmdName = "";
                        batcheditcopyvalues = "";
                    }

                    if (args.get_columnUniqueName() == "ListTreatment") {
                        if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                            for (var i = 0; i < $find("rgTreatmentList").get_masterTableView().get_dataItems().length; i++) {
                                var row = $find("rgTreatmentList").get_masterTableView().get_dataItems()[i];
                                if (row.get_itemIndexHierarchical().indexOf("-") != -1) {
                                    $find("rgTreatmentList").get_masterTableView().getCellByColumnUniqueName(row, "SelectCmdColumn").style.visibility = "hidden";
                                }
                                else
                                    break;
                            }
                        }
                    }
                }

                function RecInsert_Click() {
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select a Group.");
                    }

                    else {
                        var grid = $find("<%= rgTreatmentList.ClientID %>");
                        mode = "Insert";
                        grid.get_masterTableView().fireCommand("InitInsert", "");
                    }
                    return false;
                }

                var batcheditcopyvalues = "";

                function imgCopy_OnClientClick(treatment, trmtType, CPTCode, UnitCost, BilledUnit, cbEDisp, cbEBillFlag, cbEAllowPreven, cbEUnitBase) {

                    if (document.getElementById("<%= hfCopyInsert.ClientID %>").value == "N") {
                        document.getElementById("<%= hfCopyInsert.ClientID %>").value = "Y";
                        var grid = $find('<%= rgTreatmentList.ClientID%>');
                        grid.clearSelectedItems();

                        batcheditcopyvalues = "";
                        batcheditcopyvalues = treatment + '|' + trmtType + '|' + CPTCode + '|' + UnitCost + '|' + BilledUnit + '|' + cbEDisp + '|' + cbEBillFlag + '|' + cbEAllowPreven + '|' + cbEUnitBase;
                        empCmdName = "CopyInsert";

                        grid.get_masterTableView().fireCommand("InitInsert", "");
                        return false;
                    }
                    else {
                        alert("Only one treatment can be copied at a time. Save or Cancel changes to copy other treatment.");
                        return false;
                    }
                }

                function ibSaveChanges_OnClientClick(sender) {
                    var grid = $find("<%= rgTreatmentList.ClientID %>");
                    if (!grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        alert("No Changes to save.");
                        return false;
                    }
                    grid.get_batchEditingManager().saveChanges(grid.get_masterTableView());
                    return false;
                }

                function ibCancelChanges_OnClientClick(sender) {
                    var grid = $find("<%= rgTreatmentList.ClientID %>");
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                        if (res == false) {
                            return false;
                        }
                    }
                    grid.get_batchEditingManager().cancelChanges(grid.get_masterTableView());
                    return false;
                }

                function showHideClearFilter_OnClientClick(sender) {
                    var PlanNetworkgrid = $find("<%= rgTreatmentList.ClientID %>");
                    var PlanNetworkChanges = PlanNetworkgrid.get_batchEditingManager().hasChanges(PlanNetworkgrid.get_masterTableView());
                    if (PlanNetworkChanges == true) {
                        alert("Please Save or Cancel the Changes");
                        return false;
                    }

                }

                function RebindGridButton_onClientClick(sender) {
                    var TreatmentList = $find("<%= rgTreatmentList.ClientID %>");
                    var TreatmentListChanges = TreatmentList.get_batchEditingManager().hasChanges(TreatmentList.get_masterTableView());
                    if (TreatmentListChanges == true) {
                        alert("Please Save or Cancel the Changes");
                        return false;
                    }

                }

                function rgTreatmentList_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "ListTreatment") {
                        if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                            for (var i = 0; i < $find("rgTreatmentList").get_masterTableView().get_dataItems().length; i++) {
                                var row = $find("rgTreatmentList").get_masterTableView().get_dataItems()[i];
                                if (row.get_itemIndexHierarchical().indexOf("-") != -1) {
                                    $find("rgTreatmentList").get_masterTableView().getCellByColumnUniqueName(row, "SelectCmdColumn").style.visibility = "hidden";
                                }
                                else
                                    break;
                            }
                        }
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

                function deleteButton_OnClientClick(sender, trmt, itemIndex) {
                    $find("<%= rgTreatmentList.ClientID %>").clearSelectedItems();
                    $find("<%= rgTreatmentList.ClientID %>").get_masterTableView().selectItem(itemIndex);
                    if (confirm("Are you sure you want to delete the Treatment - '" + trmt + "'?") == false)
                        return false;
                }

                function rcbModifier_OnClientDropDownOpened(sender, args) {
                    sender.requestItems();
                }

                function rcbModifier_OnClientItemsRequested(sender, args) {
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
                // ----- Validate ------------//

                function rbValidate_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select group");
                        args.set_cancel(true);
                        return false;
                    }                   
                }

                function rbValidate_OnClientClicked(sender, args) {
                    var rgValidate = $find("<%= rgValidate.ClientID %>").get_masterTableView();
                    rgValidate.clearSelectedItems();
                    rgValidate.set_virtualItemCount(0);
                    rgValidate.set_dataSource(new Array());
                    rgValidate.dataBind();
                    rgValidate_OnGridCreated($find("<%= rgValidate.ClientID %>"), '');  
                    $find("<%= ralpADSTreatList.ClientID %>").show("<%= tblTreatmentList.ClientID%>");
                    PageMethods.GetErrorCount(document.getElementById("<%= hfGroupId.ClientID %>").value, function GetErrorCountSuccess(CPTCodeList) {
                        $find("<%= ralpADSTreatList.ClientID %>").hide("<%= tblTreatmentList.ClientID%>");                        
                        if (CPTCodeList.length > 0) {
                            if (CPTCodeList[0].ErrMsg == "SUCCESS") {
                                rgValidate.set_virtualItemCount(CPTCodeList[0].RowCount);
                                rgValidate.set_dataSource(CPTCodeList);
                                rgValidate.dataBind();
                                rgValidate_OnGridCreated($find("<%= rgValidate.ClientID %>"), '');
                                $find("<%=rwValidate.ClientID %>").show();
                            }
                            else {
                                alert(CPTCodeList[0].ErrMsg);
                                return false;
                            }
                        }
                        else if (CPTCodeList.length == 0) {
                            alert("No errors");
                            return false;
                        }                        
                    }, GetErrorCountFailure);
                    return false;
                }

                function GetErrorCountFailure(result) {
                    $find("<%= ralpADSTreatList.ClientID %>").hide("<%= tblTreatmentList.ClientID%>");
                    alert(result.get_message());
                    return false;
                }

                function rgValidate_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHeight = 150;
                    if (decideHeight < dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

                function rgValidate_OnCommand(sender, args) {
                args.set_cancel(true);
                }
                

           
            </script>
        </telerik:RadScriptBlock>
        <table id="tblTreatmentList" runat="server" width="100%">
            <tr>
                <td>
                    <asp:HiddenField ID="hfItemsCount" runat="server" />
                    <asp:HiddenField ID="hfTrmtCanEdit" runat="server" />
                    <telerik:RadPanelBar ID="rpbGroups" runat="server" Width="100%" OnClientItemCollapse="rpbGroups_OnClientItemCollapse">
                        <Items>
                            <telerik:RadPanelItem runat="server" Text="Group" Font-Bold="true" ChildGroupCssClass="splitterItem"
                                PostBack="false" Expanded="true" Value="rpiGroups">
                                <ContentTemplate>
                                    <table>
                                        <tr>    
                                            <td style="padding-left: 12px">
                                                <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                                    ToolTip="Search Groups" OnClientClick="return rbFind_OnClientClicked(this);" />
                                            </td>
                                            <td style="padding-left: 60px">
                                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                                            </td>
                                            <td style="padding: 5px">
                                                <UC:ucGroupForGrid ID="ucGroupForGridgrp" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" />
                                            </td>
                                            <td style="padding-left: 80px">
                                                <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                            </td>
                                            <td style="padding: 5px">
                                                <telerik:RadTextBox ID="rtbSourceName" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="320PX">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="padding: 5px;">
                                                <telerik:RadButton ID="rbPrint" Text="Print" runat="server" OnClientClicking="rbPrint_OnClientClicking" OnClientClicked="rbPrint_OnClientClicked">
                                                </telerik:RadButton>
                                            </td>
                                            <td style="padding: 5px;">
                                                <telerik:RadButton ID="rbValidate" Text="Validate CPT Code" runat="server" OnClientClicking ="rbValidate_OnClientClicking" OnClientClicked ="rbValidate_OnClientClicked" AutoPostBack="false" >
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                                <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                                            </td>
                                        </tr>
                                    </table>
                                </ContentTemplate>
                            </telerik:RadPanelItem>
                        </Items>
                    </telerik:RadPanelBar>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblrgTrmt" runat="server" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgTreatmentList" runat="server" AutoGenerateColumns="False"
                                    AllowMultiRowSelection="true" AllowSorting="true" AllowAutomaticInserts="True"
                                    AllowAutomaticUpdates="True" Width="100%" AllowAutomaticDeletes="True" DataSourceID="edsTreatmentList"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" AllowFilteringByColumn="false"
                                    GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                    <ValidationSettings ValidationGroup="VgTreatmentList" />
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgTreatmentList_OnGridCreated" OnCommand="rgTreatmentList_OnCommand"
                                            OnBatchEditOpened="rgReceipts_OnBatchEditOpened" OnBatchEditClosed="rgTreatmentList_OnBatchEditClosed"
                                            OnBatchEditOpening="rgTreatmentList_OnBatchEditOpening" OnRowSelected="rgTreatmentList_OnRowSelected"
                                            OnRowClick="rgTreatmentList_OnRowClick" />
                                        <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="TRMT_MOD_ID, MODIFIER"
                                        AllowMultiColumnSorting="true" ClientDataKeyNames="TRMT_MOD_ID, MODIFIER" DataSourceID="edsTreatmentList"
                                        EditMode="Batch" CommandItemDisplay="Top">
                                        <BatchEditingSettings EditType="Row" />
                                        <CommandItemSettings ShowSaveChangesButton="true" ShowCancelChangesButton="true" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap;">
                                                        <asp:ImageButton ID="ibAddNewRecord" runat="server" ToolTip="Add Treatment" ImageUrl="~\Picture\AddRecord.gif"
                                                            OnClientClick="return RecInsert_Click(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Treatment" ToolTip="Add Treatment"
                                                            OnClientClick="return RecInsert_Click(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                            OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                    </td>                                                   
                                                    <td style="white-space: nowrap;">
                                                        <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                            OnClientClick="return ibCancelChanges_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                     <td align="right" width="110%" style="white-space: nowrap;">
                                                        <asp:CheckBox ID="cbShowall" runat="server" AutoPostBack="true" OnCheckedChanged="cbShowall_CheckedChanged" />
                                                    </td>
                                                    <td align="right" style="white-space: nowrap;">
                                                        <asp:Label ID="lblShowAll" runat="server" Text="Show All?" SkinID="NoBold"></asp:Label>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 94%;">
                                                        <asp:LinkButton ID="lnkTrmtClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkTrmtShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return RebindGridButton_onClientClick(this)" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn Text="Sel?" UniqueName="SelectCmdColumn">
                                                <ItemStyle Width="4%" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <HeaderStyle Width="4%" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" AllowFiltering="false"
                                                AllowSorting="false" UniqueName="Copy">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgCopy" runat="server" Height="20px" CommandName="Duplicate"
                                                        Width="20px" ImageUrl="~/Picture/copy.png" ToolTip="Duplicate" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="3%" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="3%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="TREATMENT" FilterControlAltText="Filter ListTreatment column"
                                                HeaderText="Treatment" SortExpression="TREATMENT" FilterControlWidth="90%" UniqueName="ListTreatment"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbTreatment" runat="server" MaxLength="60" Text='<%# Bind("TREATMENT") %>'
                                                        TabIndex="1" Width="98%" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblTreatment" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvTreatment" runat="server" ControlToValidate="rtbTreatment"
                                                        Display="Dynamic" ErrorMessage="<br/>Please enter Treatment" ForeColor="Red"
                                                        ValidationGroup="VgTreatmentList"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblITreatment" runat="server" CssClass="lblUpperCase" SkinID="NoBold"
                                                        Text='<%# Eval("TREATMENT") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="29%" Font-Bold="true"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="29%" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="TREATMENT_TYPE" DataType="System.String" FilterControlAltText="Filter TypeTrmtList column"
                                                HeaderText="Treatment Type" SortExpression="TREATMENT_TYPE" FilterControlWidth="67%"
                                                UniqueName="TypeTrmtList" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbTrmtType" runat="server" Width="100px" DropDownWidth="100px"
                                                        MarkFirstMatch="true" EmptyMessage="select" TabIndex="2" SelectedValue='<%# Bind("TREATMENT_TYPE") %>'>
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="TREATMENT" Value="TREATMENT" />
                                                            <telerik:RadComboBoxItem Text="REHAB" Value="REHAB" />
                                                            <telerik:RadComboBoxItem Text="MEDICATION" Value="MEDICATION" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblrfTrmtType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvTrmtType" runat="server" ControlToValidate="rcbTrmtType"
                                                        Display="Dynamic" ErrorMessage="<br/>Please select <br/> Treatment Type" ForeColor="Red"
                                                        ValidationGroup="VgTreatmentList"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblTrmtType" runat="server" SkinID="NoBold" Text='<%# Eval("TREATMENT_TYPE") %>'></asp:Label>
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbTrmtTypefilter" runat="server" MarkFirstMatch="true"
                                                        Width="100px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("TypeTrmtList").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbTrmtTypefilter_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="TREATMENT" Value="TREATMENT" />
                                                            <telerik:RadComboBoxItem Text="REHAB" Value="REHAB" />
                                                            <telerik:RadComboBoxItem Text="MEDICATION" Value="MEDICATION" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbPlanTypes" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbTrmtTypefilter_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("TypeTrmtList", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("TypeTrmtList", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Font-Bold="true"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CPT_CODE" DataType="System.String" FilterControlAltText="Filter CPT_CODE column"
                                                HeaderText="CPT Code" SortExpression="CPT_CODE" FilterControlWidth="60%" UniqueName="CPT_CODE"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbCptCode" runat="server" MaxLength="20" Text='<%# Bind("CPT_CODE") %>'
                                                        TabIndex="3" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblICptCode" runat="server" SkinID="NoBold" Text='<%# Eval("CPT_CODE") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Font-Bold="true"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="8%" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="MODIFIER" FilterControlAltText="Filter MODIFIER column"
                                                HeaderText="Modifier" SortExpression="MODIFIER" FilterControlWidth="60%" UniqueName="MODIFIER"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbModifier" runat="server" DataTextField="mod_code" DataValueField="mod_code"
                                                        SelectedValue='<%# Bind("MODIFIER") %>' AppendDataBoundItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                        HighlightTemplatedItems="true" MarkFirstMatch="true" EmptyMessage="Select" TabIndex="4"
                                                        OnClientItemsRequested="rcbModifier_OnClientItemsRequested" OnClientDropDownOpened="rcbModifier_OnClientDropDownOpened"
                                                        DropDownWidth="60px" Width="80%">
                                                        <WebServiceSettings Path="ADSTreatmentList.aspx" Method="GetModifier">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblmodifier" runat="server" SkinID="NoBold" Text='<%# Eval("MODIFIER") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Font-Bold="true"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="5%" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="UNIT_COST" FilterControlAltText="Filter UNIT_COST column"
                                                HeaderText="Unit Cost" SortExpression="UNIT_COST" FilterControlWidth="55%" UniqueName="UNIT_COST"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbUnitCost" runat="server" MinValue="0.00" MaxLength="5"
                                                        DisplayText="0" MaxValue="9999999999.99" Style="text-align: right" NumberFormat-DecimalDigits="2"
                                                        Text='<%# Bind("UNIT_COST") %>' TabIndex="5" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblUnitCost" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvUnitCost" runat="server" ControlToValidate="rntbUnitCost"
                                                        Display="Dynamic" ErrorMessage="<br/>Please enter <br/> Unit Cost" ForeColor="Red"
                                                        ValidationGroup="VgTreatmentList"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblUnitCost" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("UNIT_COST")) %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Font-Bold="true"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="8%" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="BILLED_UNITS" FilterControlAltText="Filter BILLED_UNITS column"
                                                HeaderText="Unit Multiplier" SortExpression="BILLED_UNITS" FilterControlWidth="48%"
                                                UniqueName="BILLED_UNITS" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbBilledUnit" runat="server" MinValue="0" MaxLength="3"
                                                        DisplayText="0" MaxValue="9999" NumberFormat-DecimalDigits="0" Text='<%# Bind("BILLED_UNITS") %>'
                                                        TabIndex="6" Style="text-align: right" Width="85%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblErrBillUnit" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvBilledUnit" runat="server" ControlToValidate="rntbBilledUnit"
                                                        Display="Dynamic" ErrorMessage="<br/>Please enter <br/>Billed Units" ForeColor="Red"
                                                        ValidationGroup="VgTreatmentList"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblBilledUnit" runat="server" SkinID="NoBold" Text='<%# Eval("BILLED_UNITS") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Font-Bold="true"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="6%" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                HeaderText="Display?" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG"
                                                AutoPostBackOnFilter="true" FilterControlWidth="56%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbDispFilter" runat="server" MarkFirstMatch="true" Width="48px"
                                                        SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbDispFilter_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbDisplay" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbDispFilter_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbEDisp" runat="server" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>'
                                                        TabIndex="7" />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbIDisp" runat="server" Enabled="false" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Width="4%" VerticalAlign="Top" Font-Bold="true"
                                                    Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" Width="4%" VerticalAlign="Top" Wrap="True" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="BILLABLE_FLAG" FilterControlAltText="Filter BILLABLE_FLAG column"
                                                HeaderText="Billable?" SortExpression="BILLABLE_FLAG" UniqueName="BILLABLE_FLAG"
                                                AutoPostBackOnFilter="true" FilterControlWidth="56%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbBillableFilter" runat="server" MarkFirstMatch="true"
                                                        Width="45px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("BILLABLE_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbBillableFilter_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbBillable" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbBillableFilter_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("BILLABLE_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("BILLABLE_FLAG", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbEBillFlag" runat="server" Checked='<%# IIF(Eval("BILLABLE_FLAG")="Y","True","False") %>'
                                                        TabIndex="7" />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbIBillFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("BILLABLE_FLAG")="Y","True","False") %>' />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Width="4%" VerticalAlign="Top" Font-Bold="true"
                                                    Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" Width="4%" VerticalAlign="Top" Wrap="True" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ALLOW_FOR_UNBILLABLE_INJ_FLAG" FilterControlAltText="Filter ALLOW_FOR_UNBILLABLE_INJ_FLAG column"
                                                HeaderText="Allow For Unbillable Injuries?" SortExpression="ALLOW_FOR_UNBILLABLE_INJ_FLAG"
                                                UniqueName="ALLOW_FOR_UNBILLABLE_INJ_FLAG" AutoPostBackOnFilter="true" FilterControlWidth="56%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbUnbillableFilter" runat="server" MarkFirstMatch="true"
                                                        Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ALLOW_FOR_UNBILLABLE_INJ_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbUnbillableFilter_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbUnbillable" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbUnbillableFilter_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("ALLOW_FOR_UNBILLABLE_INJ_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("ALLOW_FOR_UNBILLABLE_INJ_FLAG", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbEUnbillFlag" runat="server" Checked='<%# IIF(Eval("ALLOW_FOR_UNBILLABLE_INJ_FLAG")="Y","True","False") %>'
                                                        TabIndex="8" />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbIUnbillFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("ALLOW_FOR_UNBILLABLE_INJ_FLAG")="Y","True","False") %>' />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Width="5%" VerticalAlign="Top" Font-Bold="true"
                                                    Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" Width="5%" VerticalAlign="Top" Wrap="True" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ALLOW_FOR_PREVENTATIVE_FLAG" FilterControlAltText="Filter ALLOW_FOR_PREVENTATIVE_FLAG column"
                                                HeaderText="Allow For Preventative?" SortExpression="ALLOW_FOR_PREVENTATIVE_FLAG"
                                                UniqueName="ALLOW_FOR_PREVENTATIVE_FLAG" AutoPostBackOnFilter="true" FilterControlWidth="56%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbPreventativeFilter" runat="server" MarkFirstMatch="true"
                                                        Width="65px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ALLOW_FOR_PREVENTATIVE_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbPreventativeFilter_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbPreventative" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbPreventativeFilter_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("ALLOW_FOR_PREVENTATIVE_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("ALLOW_FOR_PREVENTATIVE_FLAG", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbEAllowPreven" runat="server" Checked='<%# IIF(Eval("ALLOW_FOR_PREVENTATIVE_FLAG")="Y","True","False") %>'
                                                        TabIndex="9" />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbIAllowPreven" runat="server" Enabled="false" Checked='<%# IIF(Eval("ALLOW_FOR_PREVENTATIVE_FLAG")="Y","True","False") %>' />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Width="5%" VerticalAlign="Top" Font-Bold="true"
                                                    Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" Width="5%" VerticalAlign="Top" Wrap="True" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="UNIT_BASED_BILLING" FilterControlAltText="Filter UNIT_BASED_BILLING column"
                                                HeaderText="Unit Based?" SortExpression="UNIT_BASED_BILLING" UniqueName="UNIT_BASED_BILLING"
                                                AutoPostBackOnFilter="true" FilterControlWidth="56%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbUnitFilter" runat="server" MarkFirstMatch="true" Width="45px"
                                                        SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("UNIT_BASED_BILLING").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbUnitFilter_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbUnit" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbUnitFilter_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("UNIT_BASED_BILLING", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("UNIT_BASED_BILLING", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbEUnitBase" runat="server" Checked='<%# IIF(Eval("UNIT_BASED_BILLING")="Y","True","False") %>'
                                                        TabIndex="10" />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbIUnitBase" runat="server" Enabled="false" Checked='<%# IIF(Eval("UNIT_BASED_BILLING")="Y","True","False") %>' />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Width="4%" VerticalAlign="Top" Font-Bold="true"
                                                    Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" Width="4%" VerticalAlign="Top" Wrap="True" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="UNIT_TIME_MINUTES" FilterControlAltText="Filter UNIT_TIME_MINUTES column"
                                                HeaderText="Unit Minutes" SortExpression="UNIT_TIME_MINUTES" FilterControlWidth="50%"
                                                UniqueName="UNIT_TIME_MINUTES" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                Visible="false">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbUnitMinutes" runat="server" MinValue="0" MaxLength="4"
                                                        DisplayText="0" MaxValue="9999" NumberFormat-DecimalDigits="0" Text='<%# Bind("UNIT_TIME_MINUTES") %>'
                                                        TabIndex="10" Style="text-align: right" Width="85%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblUnitMinutes" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvUnitMinutes" runat="server" ControlToValidate="rntbUnitMinutes"
                                                        Display="Dynamic" ErrorMessage="<br/>Please enter <br/> Unit Minutes" ForeColor="Red"
                                                        ValidationGroup="VgTreatmentList"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblUnitMinute" runat="server" SkinID="NoBold" Text='<%# Eval("UNIT_TIME_MINUTES") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0%" Font-Bold="true"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0%" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="TrmtListDelcmdClmn">
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="4%" Wrap="True" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="4%" Wrap="True" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsTreatmentList" runat="server" DefaultContainerName="ADSMenuEntities"
                                    EnableFlattening="False" EntitySetName="TREATMENTS" EnableInsert="true" EnableUpdate="true"
                                    EnableDelete="true" OrderBy="it.DISPLAY_FLAG desc,it.TREATMENT Asc">
                                    <InsertParameters>
                                        <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                    </InsertParameters>
                                    <UpdateParameters>
                                        <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                    </UpdateParameters>
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Button ID="btnGrpSelect" runat="server" Text="Hidden" Style="display: none;" />
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblcopytrmt" runat="server" Text="Copy Treatments to another Group">
                    </asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Panel ID="pnlCpyTrmtList" runat="server" Width="65%">
                        <table id="tblCopyGrp" runat="server" cellpadding="0" width="65%" style="table-layout: fixed;">
                            <tr>
                                <td style="padding-left: 0px; width: 60px">
                                    <asp:Label ID="lblGrpNo" runat="server" Text="Group"></asp:Label>
                                </td>
                                <td style="padding: 5px; padding-left: 2px">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" />
                                </td>
                                <td style="padding: 5px; padding-left: 60px">
                                    <telerik:RadTextBox ID="rtbTrmtCpyGrpName" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="280px">
                                    </telerik:RadTextBox>
                                </td>
                                <td style="padding: 5px; padding-left: 290px">
                                    <telerik:RadButton ID="rbCopy" Text="Copy" runat="server" OnClientClicking="rbCopy_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                            <tr>
                                <td align="left">
                                    <asp:Label ID="lblCopyErrMge" runat="server" ForeColor="Red"></asp:Label>
                                </td>
                            </tr>
                        </table>
                    </asp:Panel>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                            <tr>
                                <td>
                                <telerik:RadWindow ID="rwValidate" runat="server" Width="520px" EnableShadow="true" Height="280px"
                                    Title="Validate CPT Code"  Modal="true" Behaviors="Move,Close" VisibleStatusbar="false"
                                   KeepInScreenBounds="true">
                                    <ContentTemplate>
                                        <table id="tblValidate" width="480px" runat="server" style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgValidate" runat="server" Width="480px" AutoGenerateColumns="false"
                                                        Font-Bold="true" GridLines="None">
                                                        <ClientSettings>
                                                            <ClientEvents OnGridCreated="rgValidate_OnGridCreated" OnCommand="rgValidate_OnCommand"  />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <MasterTableView CommandItemDisplay="None">
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No records to display .
                                                                </center>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridBoundColumn HeaderText="CPT Code" UniqueName="CPTCode" DataField="CPTCode"
                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Wrap="false" ItemStyle-Width="80px" HeaderStyle-Width="80px" ItemStyle-Font-Bold="false">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Billable Yes Count" UniqueName="BillableYesCount" DataField="BillableYesCount"
                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-Font-Bold="false"
                                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" ItemStyle-Width="80px" ItemStyle-HorizontalAlign ="Right"
                                                                     HeaderStyle-Width="80px">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Billable No Count" UniqueName="BillableNoCount" DataField="BillableNoCount"
                                                                     HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-Font-Bold="false"
                                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" ItemStyle-Width="80px" HeaderStyle-Wrap="true"
                                                                    HeaderStyle-Width="80px" ItemStyle-HorizontalAlign ="Right">
                                                                </telerik:GridBoundColumn>
                                                         </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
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
        <table id="tblGrp" runat="server">
            <tr>
                <td>
                    <asp:HiddenField ID="hfGroupId" runat="server" />
                    <asp:HiddenField ID="hfCopyInsert" runat="server" Value="N" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    <asp:HiddenField ID="hfReportName" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                     </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
