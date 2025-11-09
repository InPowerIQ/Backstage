<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CommFundAllocClient.aspx.vb"
    Inherits="Commission_CommFundAllocClient" %>

<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucCommGroupForGrid.ascx" TagName="ucCommGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchCommgroups.ascx" TagName="ucSearchCommGroups" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        #rgFundAllocation .rgRow {
            vertical-align: top !important;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <telerik:RadScriptManager ID="rsmFundAlloc" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpFundAlloc" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <div>
            <telerik:RadScriptBlock ID="rsbFundAlloc" runat="server">
                <script type="text/javascript">
                    var l_comm_pln_id = "", gridCmdName, clearfiltervar = "NO";
                    var CommFndId;
                    var agentPercentage = "";
                    var commPercentage = "";
                    var ecsPercentage = "";
                    var ReceivedComm = "";
                    var alertFlag = "YES";
                    var PlanXML = "";
                    var FundAllocationXML = "";
                    // Right click open row in rgplan-hide browser window
                    document.oncontextmenu = function () {
                        return false;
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

                    function pageLoad() {
                        BindEmptyCommFundPlan();
                        var rgPlan = $find("<%= rgPlan.ClientID %>");
                        rgPlan.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgPlan.get_element(), "lnkPlanClearFilter").style.display = "none";
                        var rgFundAllocation = $find("<%= rgFundAllocation.ClientID %>");
                        rgFundAllocation.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgFundAllocation.get_element(), "lnkClearFilter").style.display = "none";
                        BindEmptyCommFundAlloc();
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    }

                    function radGrid_OnGridCreated(sender, args) {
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
                        browserWinHeight = (browserWinHeight - 150);

                        var scrollArea = sender.GridDataDiv;
                        var provdecidedHt = browserWinHeight * 0.35;

                        if (provdecidedHt < 50)
                            provdecidedHt = 50;

                        if (scrollArea != null) {
                            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                            if (provdecidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 12 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = provdecidedHt + "px";
                                sender.GridHeaderDiv.style.marginRight = "17px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                        if ($find("rgFundAllocation") != undefined) {

                            var frozenScroll = $get(sender.get_id() + "_Frozen");
                            var allColumns = sender.get_masterTableView().get_columns();
                            var scrollLeftOffset = 0;
                            var allColumnsWidth = new Array;

                            for (var i = 0; i < allColumns.length; i++) {
                                allColumnsWidth[i] = allColumns[i].get_element().offsetWidth;
                            }

                            $get(sender.get_id() + "_GridData").onscroll = function (e) {
                                for (var i = 0; i < allColumns.length; i++) {
                                    if (!allColumns[i].get_visible()) {
                                        scrollLeftOffset += allColumnsWidth[i];
                                    }
                                }
                                var thisScrollLeft = this.scrollLeft;
                                this.scrollLeft = 0;
                                if (thisScrollLeft > 0) {
                                    if ($find("rgFundAllocation").GridDataDiv.clientWidth > 1000) {
                                        frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 200;
                                    }
                                    else {
                                        frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 330;
                                    }

                                }
                                scrollLeftOffset = 0;
                            }
                        }
                    }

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

                    function imgFind_OnClientClicked(sender, args) {
                        if ($find("<%= rgPlan.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlan.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgFundAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFundAllocation.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        ucSearchCommGroup();
                        return false;
                    }

                    function ucSearchCommGroupResult(CommGrpID, Name, ReceivableType, GrpID) {
                        document.getElementById("<%= hfCommGroupID.ClientID %>").value = CommGrpID;
                        $find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").clearSelection();
                        $find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").get_items().clear();
                        PageMethods.Selectgroup(document.getElementById("<%= hfCommGroupID.ClientID %>").value, SelectgroupSuccess, SelectgroupFailure);
                        BindPlans();
                    }

                    function SelectgroupSuccess(result) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            $find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").set_text(result[0].CGNAME);
                            $find("<%= rtbReceivableType.ClientID %>").set_value(result[0].RECEIVABLE_TYPE);
                            $find("<%= rtbGrpNum.ClientID %>").set_value(result[0].GRP_NUM);
                            $find("<%= rtbGrpName.ClientID %>").set_value(result[0].GNAME);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                        $find("<%= ralpFundAlloc.ClientID %>").hide("<%= tblFundAlloc.ClientID %>");
                        return false;
                    }

                    function SelectgroupFailure(result) {
                        $find("<%= ralpFundAlloc.ClientID %>").hide("<%= tblFundAlloc.ClientID %>");
                        alert(result.get_message());
                    }

                    function rcbGroupSel_OnClientSelectedIndexChanged(sender, args) {
                        if ($find("<%= rgPlan.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlan.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgFundAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFundAllocation.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        document.getElementById("<%=hfCommGroupID.ClientID %>").value = sender.get_value();
                        BindPlans();
                        PageMethods.Selectgroup(document.getElementById("<%= hfCommGroupID.ClientID %>").value, Selectgroup1Success, SelectgroupFailure);
                        return false;
                    }

                    function rcbGroupSel_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbReceivableType.ClientID %>").set_value("");
                            $find("<%= rtbGrpNum.ClientID %>").set_value("");
                            $find("<%= rtbGrpName.ClientID %>").set_value("");
                            document.getElementById("<%= hfCommGroupID.ClientID %>").value = "";
                            BindEmptyCommFundPlan();
                        }
                        return false;
                    }

                    function rcbGroupSel_OnClientDropDownOpening(sender, args) {
                        if ($find("<%= rgPlan.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlan.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgFundAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFundAllocation.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        $find("<%= ralpFundAlloc.ClientID %>").hide("<%= tblFundAlloc.ClientID %>");
                        return false;
                    }

                    function Selectgroup1Success(result) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            $find("<%= rtbReceivableType.ClientID %>").set_value(result[0].RECEIVABLE_TYPE);
                            $find("<%= rtbGrpNum.ClientID %>").set_value(result[0].GRP_NUM);
                            $find("<%= rtbGrpName.ClientID %>").set_value(result[0].GNAME);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                        $find("<%= ralpFundAlloc.ClientID %>").hide("<%= tblFundAlloc.ClientID %>");
                        return false;
                    }

                    //-------------------------------------F8 function Begin ---------------------------------------------//

                    function rgPlan_OnKeyDown(sender, evt) {
                        // F8 Shortcut
                        if (evt.keyCode == 119) {
                            document.activeElement.blur();
                            setTimeout(function () { $telerik.findElement($find("<%= rgPlan.ClientID %>").get_element(), "rbGetPlans").click(); }, 50);
                        }
                    }

                    function rbGetPlans_OnClientClicking(sender, args) {
                        var rgPlan = $find("<%= rgPlan.ClientID %>");
                        if (($find("<%= rgPlan.ClientID %>").get_masterTableView().get_dataItems().length != 0)) {
                            if (($find("<%= rgPlan.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPlan.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlan.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                                return false;
                            }
                        }
                        if ($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFundAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFundAllocation.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                                return false;
                            }
                        }
                        var filterRow = $telerik.$(rgPlan.get_element()).find(".rgFilterRow");
                        var plan_type = $telerik.findElement(filterRow[0], "plan_type");
                        var POLICY_NUMBER = $telerik.findElement(filterRow[0], "POLICY_NUMBER");
                        var carrier = $telerik.findElement(filterRow[0], "carrier");
                        var recd_comm_per = $telerik.findElement(filterRow[0], "recd_comm_per");
                        var eff_date = $telerik.findElement(filterRow[0], "rdpeffdate");
                        var term_date = $telerik.findElement(filterRow[0], "rdptrmdate");
                        var agent = $telerik.findElement(filterRow[0], "agent");
                        var renew_date = $telerik.findElement(filterRow[0], "rdprenewdate");
                        var GROUP_TYPE = $telerik.findElement(filterRow[0], "GROUP_TYPE");
                        var PRODUCT_TYPE = $telerik.findElement(filterRow[0], "PRODUCT_TYPE");
                        var CARRIER_NAME = $telerik.findElement(filterRow[0], "CARRIER_NAME");
                        var AGENT_NAME = $telerik.findElement(filterRow[0], "AGENT_NAME");
                        if (plan_type.value == "" && POLICY_NUMBER.value == "" && carrier.value == "" && recd_comm_per.value == "" && eff_date.value == "" && term_date.value == "" && agent.value == "" && renew_date.value == "" && GROUP_TYPE.value == "" && PRODUCT_TYPE.value == "" && CARRIER_NAME.value == "" && AGENT_NAME.value == "") {
                            alert("Please enter any one filter criteria.");
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%= ralpFundAlloc.ClientID %>").hide("<%= tblFundAlloc.ClientID %>");
                            BindPlans();
                        }
                        return false;
                    }

                    function rgFundAllocation_OnKeyDown(sender, evt) {
                        // F8 Shortcut
                        if (evt.keyCode == 119) {
                            document.activeElement.blur();
                            setTimeout(function () { $telerik.findElement($find("<%= rgFundAllocation.ClientID %>").get_element(), "rbGetFundAlloc").click(); }, 50);
                        }
                        // F4 Shortcut
                        var rgFundAllocation = $find("<%= rgFundAllocation.ClientID %>");
                        if (evt.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                            rgFundAllocation.get_batchEditingManager()._tryCloseEdits(rgFundAllocation.get_masterTableView());
                            if (rgFundAllocation.get_batchEditingManager().hasChanges(rgFundAllocation.get_masterTableView()) == true) {
                                alert("Please save or cancel changes");
                            }
                            else if (rgFundAllocation.get_batchEditingManager().get_currentlyEditedRow() != null) {
                                alert("Please save or cancel changes");
                            }
                            else {
                                if (rgFundAllocation.get_masterTableView().get_selectedItems().length > 0) {
                                    $find("<%= rwSelectRecord.ClientID %>").show();
                                $find("<%= rwSelectRecord.ClientID %>").set_height(document.getElementById("<%= tblSelectCurrentRec.ClientID %>").clientHeight + 70);
                                $find("<%= rntbAgenRepRec.ClientID %>").set_value(rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "AgentRepRecdPer").innerText.trim());
                                $find("<%= rntbAgenRepRec.ClientID %>").focus();
                                $find("<%= rntbAgenRepComm.ClientID %>").set_value(rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "AgentRepCommPer").innerText.trim());
                                $find("<%= rntECSAmount.ClientID %>").set_value(rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "ECSPer").innerText.trim());
                                $find("<%= rdpEfDate.ClientID %>").set_selectedDate(new Date(rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "EffDate").firstElementChild.innerText.trim()));
                                if (rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "TermDate").firstElementChild.innerText.trim() != "")
                                    $find("<%= rdpTermDat.ClientID %>").set_selectedDate(new Date(rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "TermDate").firstElementChild.innerText.trim()));
                                else
                                    $find("<%= rdpTermDat.ClientID %>").set_selectedDate(null);
                                $find("<%= rcbRecipient.ClientID %>").get_items().clear();
                                $find("<%= rcbRecipient.ClientID %>").clearSelection();
                                if (rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "Recipient").innerText.trim() != "") {
                                    $find("<%= rcbRecipient.ClientID %>").set_text(rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "Recipient").firstElementChild.innerText.trim());
                                    $find("<%= rcbRecipient.ClientID %>").set_value(rgFundAllocation.get_masterTableView().get_selectedItems()[0].getDataKeyValue("RECIPIENT_PTY_ID"));
                                }
                                else {
                                    $find("<%= rcbRecipient.ClientID %>").clearSelection();
                                }
                                $find("<%= rcbGLAcc.ClientID %>").get_items().clear();
                                $find("<%= rcbGLAcc.ClientID %>").clearSelection();
                                if (rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "GLNumber").innerText.trim() != "") {
                                    $find("<%= rcbGLAcc.ClientID %>").set_text(rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "GLNumber").firstElementChild.innerText.trim());
                                    $find("<%= rcbGLAcc.ClientID %>").set_value(rgFundAllocation.get_masterTableView().get_selectedItems()[0].getDataKeyValue("COMM_ACC_ID"));
                                }
                                else {
                                    $find("<%= rcbGLAcc.ClientID %>").clearSelection();
                                }
                                if (rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "Adj").getElementsByTagName("input")[0].checked == true) {
                                    document.getElementById("<%= cbAdjFlg.ClientID %>").checked = true;
                                }
                                else {
                                    document.getElementById("<%= cbAdjFlg.ClientID %>").checked = false;
                                    }
                                    Page_ClientValidate("vgFundAllocationF4");
                                }
                                else {
                                    alert("Please select a record to copy");
                                }
                            }
                            evt.preventDefault();
                        }
                    }

                    function rbGetFundAlloc_OnClientClicking(sender, args) {
                        var rgFundAllocation = $find("<%= rgFundAllocation.ClientID %>");
                        if (($find("<%= rgPlan.ClientID %>").get_masterTableView().get_dataItems().length != 0)) {
                            if (($find("<%= rgPlan.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPlan.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlan.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                                return false;
                            }
                        }
                        if ($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFundAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFundAllocation.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                                return false;
                            }
                        }
                        var filterRow = $telerik.$(rgFundAllocation.get_element()).find(".rgFilterRow");
                        var AgentRepRecdPer = $telerik.findElement(filterRow[0], "AgentRepRecdPer");
                        var AgentRepCommPer = $telerik.findElement(filterRow[0], "AgentRepCommPer");
                        var Recipient = $telerik.findElement(filterRow[0], "Recipient");
                        var GLNumber = $telerik.findElement(filterRow[0], "GLNumber");
                        var ECSPer = $telerik.findElement(filterRow[0], "ECSPer");
                        var EffDate = $telerik.findElement(filterRow[0], "rdpecda");
                        var TermDate = $telerik.findElement(filterRow[0], "rdpterdate");
                        var Adj = $telerik.findControl(filterRow[0], "rcbAdjFlag");


                        if (AgentRepRecdPer.value == "" && AgentRepCommPer.value == "" && Recipient.value == "" && GLNumber.value == "" && ECSPer.value == "" && EffDate.value == "" && TermDate.value == "" && Adj.get_value() == "All") {
                            alert("Please enter any one filter criteria.");
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%= ralpFundAlloc.ClientID %>").hide("<%= tblFundAlloc.ClientID %>");
                            BindFundAlloc();
                        }
                        return false;
                    }

                    //-------------------------------------F8 function End ---------------------------------------------//
                    //-------------------------------------F3 Begin ---------------------------------------------//

                    function imgHotKeys_OnMouseOver(sender, args) {
                        var grid = sender.id.split("_")[0];
                        var radToolTip = $find("<%= ucHotKeys.ClientID %>" + "_rtHotKey");
                        radToolTip.show();
                        $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                        if (grid == "rgFundAllocation") {
                            ShowHideHotKeys('N', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N');
                        }
                    }

                    function GetSelectedItem() {
                        var masterTableView = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView();
                        var currentRecIndex = $find("<%= rgFundAllocation.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];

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

                    function GetAddedRecordCount() {
                        var count = 0;
                        var totItemCount = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems().length;
                        for (itemIndex = 0; itemIndex < totItemCount; itemIndex++) {
                            if ($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0)
                                count++;
                            else
                                break;
                        }
                        return count;
                    }

                    function rntbAgenRecd_OnKeyDown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            eve.preventDefault();
                            var masterTableView = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView();
                            var AgentRepRecdPer = "";

                            if (GetSelectedItem() == false)
                                return false;

                            AgentRepRecdPer = masterTableView.getCellByColumnUniqueName(selectedItem, "AgentRepRecdPer").children[0].innerText.trim();
                            sender.control.set_value(AgentRepRecdPer.trim());
                        }
                    }

                    function rntbAgentComm_OnKeyDown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            eve.preventDefault();
                            var masterTableView = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView();
                            var AgentRepCommPer = "";

                            if (GetSelectedItem() == false)
                                return false;

                            AgentRepCommPer = masterTableView.getCellByColumnUniqueName(selectedItem, "AgentRepCommPer").children[0].innerText.trim();
                            sender.control.set_value(AgentRepCommPer.trim());
                        }
                    }

                    function rcbPartiesRecp_OnKeyDown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            eve.preventDefault();
                            var masterTableView = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView();
                            var rtbrecepPtyId = "";
                            if (GetSelectedItem() == false)
                                return false;

                            rtbrecepPtyId = masterTableView.getCellByColumnUniqueName(selectedItem, "RECIPIENT_PTY_ID").children[0].innerHTML.trim();
                            sender.control.get_items().clear();
                            sender.control.clearSelection();
                            sender.control.set_text(masterTableView.getCellByColumnUniqueName(selectedItem, "Recipient").children[0].innerHTML.trim());
                            sender.control.set_value(rtbrecepPtyId.trim());
                            $find(sender.control.get_id().replace("Recipient_rcbPartiesRecp", "RECIPIENT_PTY_ID_rtbrecepPtyId")).set_value(rtbrecepPtyId.trim());
                        }
                    }

                    function rcbGLAccount_OnKeyDown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            eve.preventDefault();
                            var masterTableView = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView();
                            var rtbcommaccid = "";
                            if (GetSelectedItem() == false)
                                return false;

                            rtbcommaccid = masterTableView.getCellByColumnUniqueName(selectedItem, "COMM_ACC_ID").children[0].innerHTML.trim();
                            sender.control.get_items().clear();
                            sender.control.clearSelection();
                            sender.control.set_text(masterTableView.getCellByColumnUniqueName(selectedItem, "GLNumber").children[0].innerHTML.trim());
                            sender.control.set_value(rtbcommaccid.trim());
                            $find(sender.control.get_id().replace("GLNumber_rcbGLAccount", "COMM_ACC_ID_rtbcommaccid")).set_value(rtbcommaccid.trim());
                        }
                    }

                    function rdpEffDate_onkeyDown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            eve.preventDefault();
                            var masterTableView = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView();
                            var EffDate = "";
                            if (GetSelectedItem() == false)
                                return false;

                            EffDate = masterTableView.getCellByColumnUniqueName(selectedItem, "EffDate").children[0].innerHTML;
                            sender.control.set_selectedDate(new Date(EffDate.trim()));
                        }
                    }

                    function rdpTermDate_onkeyDown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            eve.preventDefault();
                            var masterTableView = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView();
                            var TermDate = "";
                            if (GetSelectedItem() == false)
                                return false;

                            TermDate = masterTableView.getCellByColumnUniqueName(selectedItem, "TermDate").children[0].innerText.trim();
                            sender.control.set_value(TermDate);
                        }
                    }

                    function cbAllocFlag_onkeydown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            eve.preventDefault();
                            var masterTableView = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView();
                            var Adj = "";
                            if (GetSelectedItem() == false)
                                return false;
                            var AdjFlag = masterTableView.getCellByColumnUniqueName(masterTableView.get_selectedItems()[0], "Adj").getElementsByTagName("input")[0].checked;
                            if (AdjFlag == true) {
                                $telerik.findElement(masterTableView.get_element(), "cbAllocFlag").checked = true;
                            }
                            else {
                                $telerik.findElement(masterTableView.get_element(), "cbAllocFlag").checked = false;
                            }
                        }
                        if (!eve.shiftKey) {
                            if (eve.keyCode == '<%= Resources.ShortCutKeys.NextField %>') {
                                setTimeout(function () {                                
                                var rgFundAllocation = $find("<%= rgFundAllocation.ClientID %>");
                                rgFundAllocation.get_batchEditingManager()._tryCloseEdits(rgFundAllocation.get_masterTableView());
                                rgFundAllocation.clearSelectedItems();
                                rgFundAllocation.get_batchEditingManager().addNewRecord(rgFundAllocation.get_masterTableView());
                            }
                                , 40);

                            }
                        }
                    }

                    //-------------------------------------F3 End ---------------------------------------------//
                    //------------------------------------------------  Plan   ----------------------------------------------------//

                    function BindPlans() {
                        $find("<%= ralpFundAlloc.ClientID%>").show("<%= tblFundAlloc.ClientID%>");
                        var masterTableView = $find("<%= rgPlan.ClientID %>").get_masterTableView();
                        var rgplan = $find("<%= rgPlan.ClientID%>").get_masterTableView();
                        var PlanAdjust_HasChanges = $find("<%= rgPlan.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlan.ClientID %>").get_masterTableView());
                        if (PlanAdjust_HasChanges == true) {
                            ClearBatchEditingChanges($find("<%= rgPlan.ClientID%>"));
                        }
                        PageMethods.GetCommFundPlans(document.getElementById("<%= hfCommGroupID.ClientID %>").value, masterTableView.get_sortExpressions().toString(), getFilterExpressionQuery(), GetCommFundPlansSuccess, GetCommFundPlansFailure);
                        return false;
                    }

                    function GetCommFundPlansSuccess(CommFundList) {
                        var masterTableView = $find("<%= rgPlan.ClientID %>").get_masterTableView();
                        if (CommFundList.length > 0) {
                            if (CommFundList[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_dataSource(CommFundList);
                                masterTableView.clearSelectedItems();
                                masterTableView.dataBind();
                                radGrid_OnGridCreated($find("<%= rgPlan.ClientID %>"), '');

                                if (masterTableView.get_selectedItems().length == 0)
                                    masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                            }
                            else {
                                alert(CommFundList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyCommFundPlan();

                        }
                        ClearBatchEditingChanges($find("<%= rgPlan.ClientID %>"));
                        radGrid_OnGridCreated($find("<%= rgPlan.ClientID %>"), '');
                        $find("<%= ralpFundAlloc.ClientID %>").hide("<%= tblFundAlloc.ClientID %>");
                        return false;
                    }

                    function GetCommFundPlansFailure(result) {
                        $find("<%= ralpFundAlloc.ClientID %>").hide("<%= tblFundAlloc.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function lnkPlanShowHideFilter_OnClientClick(sender) {
                        if (($find("<%= rgPlan.ClientID %>").get_masterTableView().get_dataItems().length != 0)) {
                            if (($find("<%= rgPlan.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPlan.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlan.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                        }
                        if ($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFundAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFundAllocation.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                        }
                        if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgPlan.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgPlan.ClientID %>").get_element(), "lnkPlanClearFilter").style.display = "";
                        radGrid_OnGridCreated($find("<%= rgPlan.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgPlan.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPlan.ClientID %>").get_element(), "lnkPlanClearFilter").style.display = "none";
                            ClearPlanFilter();
                        }
                        return false;
                    }

                    function lnkPlanClearFilter_OnClientClick(sender) {
                        var rgPlan = $find("<%= rgPlan.ClientID %>");
                        if (($find("<%= rgPlan.ClientID %>").get_masterTableView().get_dataItems().length != 0)) {
                            if (($find("<%= rgPlan.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPlan.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlan.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        if ($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFundAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFundAllocation.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        ClearPlanFilter();
                        return false;
                    }

                    function ClearPlanFilter() {

                        var rgPlan = $find("<%= rgPlan.ClientID %>");
                        var filterRow = $telerik.$(rgPlan.get_element()).find(".rgFilterRow");

                        rgPlan.get_masterTableView().get_filterExpressions().clear();
                        $telerik.findElement(filterRow[0], "plan_type").value = "";
                        $telerik.findElement(filterRow[0], "POLICY_NUMBER").value = "";
                        $telerik.findElement(filterRow[0], "carrier").value = "";
                        $telerik.findElement(filterRow[0], "recd_comm_per").value = "";
                        $telerik.findControl(filterRow[0], "rdpeffdate").clear();
                        $telerik.findControl(filterRow[0], "rdptrmdate").clear();
                        $telerik.findElement(filterRow[0], "agent").value = "";
                        $telerik.findControl(filterRow[0], "rdprenewdate").clear();
                        $telerik.findElement(filterRow[0], "PRODUCT_TYPE").value = "";
                        $telerik.findElement(filterRow[0], "GROUP_TYPE").value = "";
                        $telerik.findElement(filterRow[0], "CARRIER_NAME").value = "";
                        $telerik.findElement(filterRow[0], "AGENT_NAME").value = "";
                        filterFuncPlans();
                        BindPlans();
                        return false;

                    }

                    function filterFuncPlans() {
                        var rgPlan = $find("<%= rgPlan.ClientID %>");
                        rgPlan.get_masterTableView().getColumnByUniqueName("plan_type").set_filterFunction("StartsWith");
                        rgPlan.get_masterTableView().getColumnByUniqueName("POLICY_NUMBER").set_filterFunction("StartsWith");
                        rgPlan.get_masterTableView().getColumnByUniqueName("carrier").set_filterFunction("StartsWith");
                        rgPlan.get_masterTableView().getColumnByUniqueName("recd_comm_per").set_filterFunction("EqualTo");
                        rgPlan.get_masterTableView().getColumnByUniqueName("eff_date").set_filterFunction("EqualTo");
                        rgPlan.get_masterTableView().getColumnByUniqueName("term_date").set_filterFunction("EqualTo");
                        rgPlan.get_masterTableView().getColumnByUniqueName("agent").set_filterFunction("StartsWith");
                        rgPlan.get_masterTableView().getColumnByUniqueName("renew_date").set_filterFunction("EqualTo");
                        rgPlan.get_masterTableView().getColumnByUniqueName("PRODUCT_TYPE").set_filterFunction("StartsWith");
                        rgPlan.get_masterTableView().getColumnByUniqueName("GROUP_TYPE").set_filterFunction("StartsWith");
                        rgPlan.get_masterTableView().getColumnByUniqueName("CARRIER_NAME").set_filterFunction("StartsWith");
                        rgPlan.get_masterTableView().getColumnByUniqueName("AGENT_NAME").set_filterFunction("StartsWith");
                        return false;
                    }

                    function getFilterExpressionQuery() {
                        var FilterExpressionQuery = "";
                        var l_filterExpression = "";

                        var rgPlan = $find("<%= rgPlan.ClientID%>");
                        var filterRow = $telerik.$(rgPlan.get_element()).find(".rgFilterRow");
                        if (filterRow.length >= 1) {
                            var plan_type = $telerik.findElement(filterRow[0], "plan_type");
                            var POLICY_NUMBER = $telerik.findElement(filterRow[0], "POLICY_NUMBER");
                            var carrier = $telerik.findElement(filterRow[0], "carrier");
                            var recd_comm_per = $telerik.findElement(filterRow[0], "recd_comm_per");
                            var eff_date = $telerik.findElement(filterRow[0], "rdpeffdate");
                            var term_date = $telerik.findElement(filterRow[0], "rdptrmdate");
                            var agent = $telerik.findElement(filterRow[0], "agent");
                            var renew_date = $telerik.findElement(filterRow[0], "rdprenewdate");
                            var PRODUCT_TYPE = $telerik.findElement(filterRow[0], "PRODUCT_TYPE");
                            var GROUP_TYPE = $telerik.findElement(filterRow[0], "GROUP_TYPE");
                            var CARRIER_NAME = $telerik.findElement(filterRow[0], "CARRIER_NAME");
                            var AGENT_NAME = $telerik.findElement(filterRow[0], "AGENT_NAME");

                            if (plan_type.value != "") {
                                FilterExpressionQuery = getFilterQuery("plan_type", plan_type.value, rgPlan.get_masterTableView().getColumnByUniqueName("plan_type").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (POLICY_NUMBER.value != "") {
                                FilterExpressionQuery = getFilterQuery("POLICY_NUMBER", POLICY_NUMBER.value, rgPlan.get_masterTableView().getColumnByUniqueName("POLICY_NUMBER").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (carrier.value != "") {
                                FilterExpressionQuery = getFilterQuery("carrier", carrier.value, rgPlan.get_masterTableView().getColumnByUniqueName("carrier").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (recd_comm_per.value != "") {
                                FilterExpressionQuery = getFilterQuery("recd_comm_per", recd_comm_per.value, rgPlan.get_masterTableView().getColumnByUniqueName("recd_comm_per").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (eff_date.value != "") {
                                FilterExpressionQuery = getFilterQuery("eff_date", new Date(eff_date.value).format("dd-MMM-yy"), rgPlan.get_masterTableView().getColumnByUniqueName("eff_date").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (term_date.value != "") {
                                FilterExpressionQuery = getFilterQuery("term_date", new Date(term_date.value).format("dd-MMM-yy"), rgPlan.get_masterTableView().getColumnByUniqueName("term_date").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (agent.value != "") {
                                FilterExpressionQuery = getFilterQuery("agent", agent.value, rgPlan.get_masterTableView().getColumnByUniqueName("agent").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (renew_date.value != "") {
                                FilterExpressionQuery = getFilterQuery("renew_date", new Date(renew_date.value).format("dd-MMM-yy"), rgPlan.get_masterTableView().getColumnByUniqueName("renew_date").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (PRODUCT_TYPE.value != "") {
                                FilterExpressionQuery = getFilterQuery("PRODUCT_TYPE", PRODUCT_TYPE.value, rgPlan.get_masterTableView().getColumnByUniqueName("PRODUCT_TYPE").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (GROUP_TYPE.value != "") {
                                FilterExpressionQuery = getFilterQuery("GROUP_TYPE", GROUP_TYPE.value, rgPlan.get_masterTableView().getColumnByUniqueName("GROUP_TYPE").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (CARRIER_NAME.value != "") {
                                FilterExpressionQuery = getFilterQuery("CARRIER_NAME", CARRIER_NAME.value, rgPlan.get_masterTableView().getColumnByUniqueName("CARRIER_NAME").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (AGENT_NAME.value != "") {
                                FilterExpressionQuery = getFilterQuery("AGENT_NAME", AGENT_NAME.value, rgPlan.get_masterTableView().getColumnByUniqueName("AGENT_NAME").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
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
                                FilterExpressionVal = " 1 = 1";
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
                                    FilterExpressionVal = String.format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, new Date(strExpression[0]).format("dd-MMM-yy"), new Date(strExpression[1]).format("dd-MMM-yy"));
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

                    function BindEmptyCommFundPlan() {
                        var masterTableView = $find("<%= rgPlan.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        radGrid_OnGridCreated($find("<%= rgPlan.ClientID %>"), "");
                        BindEmptyCommFundAlloc();
                        return false;
                    }

                    function ibDescSaveChanges_OnClientClick(sender) {
                        if ($find("<%= rgPlan.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                            return false;
                        }
                        var rgPlan = $find("<%= rgPlan.ClientID %>");
                        var masterTableView = $find("<%= rgPlan.ClientID %>").get_masterTableView();
                        var result;
                        var GridHasChanges = rgPlan.get_batchEditingManager().hasChanges(masterTableView);
                        if (GridHasChanges == true) {
                            result = FormPlanXML();
                            $find("<%= ralpFundAlloc.ClientID %>").show("<%= tblFundAlloc.ClientID %>");
                            PageMethods.ManagePlanXML("<comm_plan_rec>" + PlanXML + "</comm_plan_rec>", ManagePlanXMLSuccess, ManagePlanXMLFailure);
                        }
                        else {
                            alert("No changes to save");
                        }
                        return false;
                    }

                    function ManagePlanXMLSuccess(result) {
                        if (result.split("|")[0] == "ERROR") {
                            alert(result.split("|")[1]);
                        }
                        else {
                            BindPlans();
                        }
                        $find("<%= ralpFundAlloc.ClientID %>").hide("<%= tblFundAlloc.ClientID %>");
                    }

                    function ManagePlanXMLFailure(result) {
                        alert(result.get_message());
                    }

                    function FormPlanXML() {
                        PlanXML = "";

                        //Updating
                        var rlbPlans = $find("<%= rlbPlans.ClientID %>");
                        var listBoxItemCount = rlbPlans.get_items().get_count();
                        for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                            var item = rlbPlans.getItem(listItemIndex);
                            Plan_XMLForm(item.get_value(), item.get_text());
                        }
                    }

                    function Plan_XMLForm(comm_pln_id, proj_comm_percent) {
                        PlanXML = PlanXML + "<plans><comm_pln_id>" + comm_pln_id + "</comm_pln_id>"
                        PlanXML = PlanXML + "<proj_comm_percent>" + proj_comm_percent + "</proj_comm_percent></plans>"
                    }

                    function ibDescCancelChanges_OnClientClick(sender) {
                        var rgPlan = $find("<%= rgPlan.ClientID %>");
                        var rgFundAllocation = $find("<%= rgFundAllocation.ClientID %>");
                        if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                            alert("Please select Group");
                            return false;
                        }
                        else if (rgFundAllocation.get_batchEditingManager().hasChanges(rgFundAllocation.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgPlan.get_batchEditingManager().hasChanges(rgPlan.get_masterTableView())) {
                            if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                                return false;
                            }
                        }
                        BindPlans();
                        return false;
                    }

                    function DeleteNegativeIndexItem(sender, DeleteFirstRow) {
                        var masterTableView = $find("<%= rgFundAllocation.ClientID%>").get_masterTableView();
                        var itemCount = masterTableView.get_dataItems().length;
                        if (DeleteFirstRow == "Y") {
                            sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                        }
                        else if (itemCount > 0) {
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
                        $find("<%= rlbPlans.ClientID %>").get_items().clear();
                        sender.get_batchEditingManager()._changes = {};
                        $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                        sender.repaint();
                        return false;
                    }

                    function imgRefresh_OnClientClick(sender) {
                        var rgPlan = $find("<%= rgPlan.ClientID %>");
                        var rgFundAllocation = $find("<%= rgFundAllocation.ClientID %>");

                        if (rgPlan.get_batchEditingManager().hasChanges(rgPlan.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        if (rgFundAllocation.get_batchEditingManager().hasChanges(rgFundAllocation.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "")
                            BindEmptyCommFundPlan();
                        else
                            BindPlans();
                        return false;
                    }


                    function rgPlan_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort") {
                            if (($find("<%= rgPlan.ClientID %>").get_masterTableView().get_dataItems().length != 0)) {
                                if (($find("<%= rgPlan.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPlan.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlan.ClientID %>").get_masterTableView()) == true)) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                    return false;
                                }
                            }
                            if ($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFundAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFundAllocation.ClientID %>").get_masterTableView()) == true)) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                    return false;
                                }
                            }
                            var rgPlan = $find("<%= rgPlan.ClientID %>");
                            if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                                alert("Please select a Group");
                                return false;
                            }
                            BindPlans();
                            return false;
                        }
                    }

                    function rgPlan_OnRowSelecting(sender, args) {
                        l_comm_pln_id = args.getDataKeyValue("COMM_PLN_ID");
                        BindFundAlloc();
                    }

                    function rgPlan_OnRowDeselecting(sender, args) {
                        if ($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgFundAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFundAllocation.ClientID %>").get_masterTableView())) == true || $find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                args.set_cancel(true);
                            }
                        }
                    }

                    function rgPlan_OnBatchEditOpening(sender, args) {
                        if (window.event != null) {
                            if (window.event.which != undefined) {
                                if (window.event.which == 1 && args.get_row().id.split("__")[1] >= 0)
                                    args.set_cancel(true);
                            } else {
                                if (window.event.button == 1 && args.get_row().id.split("__")[1] >= 0)
                                    args.set_cancel(true);
                            }
                        }
                        if ($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgFundAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFundAllocation.ClientID %>").get_masterTableView())) == true || $find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel changes");
                                args.set_cancel(true);
                            }
                        }
                        $find("<%= ralpFundAlloc.ClientID %>").hide("<%= tblFundAlloc.ClientID %>");
                    }

                    function rgPlan_OnBatchEditClosed(sender, args) {
                        if (args.get_columnUniqueName() == "COMM_PLN_ID") {
                            radGrid_OnGridCreated($find("<%= rgPlan.ClientID %>"), '');
                        }
                    }

                    function rgPlan_OnBatchEditCellValueChanged(sender, args) {
                        if (args.get_row().id.toString().indexOf("-") == -1) {
                            if (args.get_columnUniqueName() == "COMM_PLN_ID" || args.get_columnUniqueName() == "recd_comm_per") {
                                var dataItem = args.get_row().control;
                                var comm_pln_id = dataItem.getDataKeyValue("COMM_PLN_ID");
                                var old_proj_comm_percent = dataItem.getDataKeyValue("recd_comm_per");
                                if (args.get_columnUniqueName() == "recd_comm_per") {
                                    var proj_comm_percent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recd_comm_per"));
                                }
                                var rlbPlans = $find("<%= rlbPlans.ClientID %>");
                                var matchItem = rlbPlans.findItemByValue(comm_pln_id);
                                if (matchItem == null) {
                                    var item = new Telerik.Web.UI.RadListBoxItem()
                                    item.set_text(proj_comm_percent);
                                    item.set_value(comm_pln_id);
                                    rlbPlans.trackChanges();
                                    rlbPlans.get_items().add(item);
                                    rlbPlans.commitChanges();
                                }
                                else {
                                    if (proj_comm_percent != old_proj_comm_percent) {
                                        matchItem.set_text(proj_comm_percent);
                                    }
                                    else {
                                        rlbPlans.trackChanges();
                                        rlbPlans.get_items().remove(matchItem);
                                        rlbPlans.commitChanges();
                                    }
                                }
                            }
                        }
                    }

                    //----------------------------------------- Plan End -----------------------------------------------------//
                    //----------------------------------------- FundAllocation -----------------------------------------------//

                    function rntbAgenRecd_OnBlur(sender, args) {
                        agentPercentage = sender.get_value();
                        ReceivedComm = $find("rgPlan").get_masterTableView().get_selectedItems()[0].get_dataItem().recd_comm_per;
                        var rntbPercentage = $find(sender.get_id().replace("AgentRepRecdPer_rntbAgenRecd", "ECSPer_rntbPercentage"));
                        if ((commPercentage == 0.00) || (agentPercentage == 0.00)) {
                            ecsPercentage = 0.00;
                            rntbPercentage.set_value(ecsPercentage);
                            return false;
                        }
                        else {
                            ecsPercentage = (agentPercentage / ReceivedComm) * commPercentage;
                            rntbPercentage.set_value(ecsPercentage);
                            return false;
                        }
                    }

                    function rntbAgentComm_OnBlur(sender, args) {
                        commPercentage = sender.get_value();
                        ReceivedComm = $find("rgPlan").get_masterTableView().get_selectedItems()[0].get_dataItem().recd_comm_per;
                        var rntbPercentage = $find(sender.get_id().replace("AgentRepCommPer_rntbAgentComm", "ECSPer_rntbPercentage"));
                        if ((commPercentage == 0.00) || (agentPercentage == 0.00)) {
                            ecsPercentage = 0.00;
                            rntbPercentage.set_value(ecsPercentage);
                            return false;
                        }
                        else {
                            ecsPercentage = (agentPercentage / ReceivedComm) * commPercentage;
                            rntbPercentage.set_value(ecsPercentage);
                            return false;
                        }
                    }

                    function rcbCommFundAlloc_OnClientItemsRequested(sender, args) {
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

                    function rgFundAllocation_Oncommand(sender, args) {
                        args.set_cancel(true);
                        if (clearfiltervar == "NO") {
                            if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                                if (($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0)) {
                                    if (($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFundAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFundAllocation.ClientID %>").get_masterTableView()) == true)) {
                                        alert("Please save or cancel the changes");
                                        args.set_cancel(true);
                                        return false;
                                    }
                                }
                                if ($find("<%= rgPlan.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                                    if (($find("<%= rgPlan.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPlan.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlan.ClientID %>").get_masterTableView()) == true)) {
                                        alert("Please save or cancel the changes");
                                        args.set_cancel(true);
                                        return false;
                                    }
                                }
                                BindFundAlloc();
                            }
                        }
                    }

                    function rcbPartiesRecp_OnClientDropDownClosed(sender, args) {
                        var rtbrecepPtyId = $find(sender.get_id().replace("Recipient_rcbPartiesRecp", "RECIPIENT_PTY_ID_rtbrecepPtyId"));
                        if (sender.get_value() != "") {
                            rtbrecepPtyId.set_value(sender.get_value());
                        }
                        else {
                            rtbrecepPtyId.set_value("");
                        }
                    }

                    function rcbPartiesRecp_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["Mode"] = gridCmdName;
                        args.get_context()["match"] = sender.get_text();
                    }

                    function cvPartiesRecp_ClientValidationFunction(sender, args) {
                        var rtbrecepPtyId = $find(sender.id.replace("Recipient_cvPartiesRecp", "RECIPIENT_PTY_ID_rtbrecepPtyId"));
                        if (rtbrecepPtyId.get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }

                    function rcbGLAccount_OnClientDropDownClosed(sender, args) {
                        var rtbcommaccid = $find(sender.get_id().replace("GLNumber_rcbGLAccount", "COMM_ACC_ID_rtbcommaccid"));
                        if (sender.get_value() != "") {
                            rtbcommaccid.set_value(sender.get_value());
                        }
                        else {
                            rtbcommaccid.set_value("");
                        }
                    }

                    function rcbGLAccount_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["match"] = sender.get_text();
                    }


                    function cvGLNum_ClientValidationFunction(sender, args) {
                        var rtbcommaccid = $find(sender.id.replace("GLNumber_cvGLNum", "COMM_ACC_ID_rtbcommaccid"));
                        if (rtbcommaccid.get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcb_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }


                    function lnkShowHideFilter_OnClientClick(sender) {
                        var rgPlan = $find("<%= rgPlan.ClientID %>");
                        var rgFundAllocation = $find("<%= rgFundAllocation.ClientID %>");
                        if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                        else if (rgFundAllocation.get_batchEditingManager().hasChanges(rgFundAllocation.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgPlan.get_batchEditingManager().hasChanges(rgPlan.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgFundAllocation.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgFundAllocation.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                        radGrid_OnGridCreated($find("<%= rgFundAllocation.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgFundAllocation.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgFundAllocation.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                            ClearFilter();
                        }
                        return false;
                    }

                    function lnkClearFilter_OnClientClick(sender) {
                        var rgPlan = $find("<%= rgPlan.ClientID %>");
                        if (($find("<%= rgPlan.ClientID %>").get_masterTableView().get_dataItems().length != 0)) {
                            if (($find("<%= rgPlan.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPlan.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlan.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        if ($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFundAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFundAllocation.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        ClearFilter();
                        return false;
                    }

                    function ClearFilter() {

                        var rgFundAllocation = $find("<%= rgFundAllocation.ClientID %>");
                        var filterRow = $telerik.$(rgFundAllocation.get_element()).find(".rgFilterRow");

                        rgFundAllocation.get_masterTableView().get_filterExpressions().clear();
                        $telerik.findElement(filterRow[0], "AgentRepRecdPer").value = "";
                        $telerik.findElement(filterRow[0], "AgentRepCommPer").value = "";
                        $telerik.findElement(filterRow[0], "Recipient").value = "";
                        $telerik.findElement(filterRow[0], "GLNumber").value = "";
                        $telerik.findElement(filterRow[0], "ECSPer").value = "";
                        $telerik.findControl(filterRow[0], "rdpecda").clear();
                        $telerik.findControl(filterRow[0], "rdpterdate").clear();
                        var rcbAdjFlag = $telerik.findControl(filterRow[0], "rcbAdjFlag");
                        rgFundAllocation.get_masterTableView().get_filterExpressions().clear();
                        if (rcbAdjFlag.get_value() != "All") {
                            clearfiltervar = "YES";
                            rcbAdjFlag.findItemByText("All").select();
                            clearfiltervar = "NO";
                        }
                        filterFuncFundAlloc();
                        BindFundAlloc();
                        return false;
                    }

                    function filterFuncFundAlloc() {
                        var rgFundAllocation = $find("<%= rgFundAllocation.ClientID %>");
                        rgFundAllocation.get_masterTableView().getColumnByUniqueName("AgentRepRecdPer").set_filterFunction("EqualTo");
                        rgFundAllocation.get_masterTableView().getColumnByUniqueName("AgentRepCommPer").set_filterFunction("EqualTo");
                        rgFundAllocation.get_masterTableView().getColumnByUniqueName("Recipient").set_filterFunction("StartsWith");
                        rgFundAllocation.get_masterTableView().getColumnByUniqueName("GLNumber").set_filterFunction("StartsWith");
                        rgFundAllocation.get_masterTableView().getColumnByUniqueName("ECSPer").set_filterFunction("EqualTo");
                        rgFundAllocation.get_masterTableView().getColumnByUniqueName("EffDate").set_filterFunction("EqualTo");
                        rgFundAllocation.get_masterTableView().getColumnByUniqueName("TermDate").set_filterFunction("EqualTo");
                        rgFundAllocation.get_masterTableView().getColumnByUniqueName("Adj").set_filterFunction("StartsWith");
                        return false;
                    }

                    function BindFundAlloc() {
                        $find("<%= ralpFundAlloc.ClientID%>").show("<%= tblFundAlloc.ClientID%>");
                        var masterTableView = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView();
                        var rgFundAllocation = $find("<%= rgFundAllocation.ClientID%>").get_masterTableView();
                        var FundAlloc_HasChanges = $find("<%= rgFundAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFundAllocation.ClientID %>").get_masterTableView());
                        if (FundAlloc_HasChanges == true) {
                            ClearBatchEditingChangesFund($find("<%= rgFundAllocation.ClientID%>"), $find("<%= rlbFund.ClientID %>"));
                        }
                        DeleteNegativeIndexItem($find("<%= rgFundAllocation.ClientID%>"), "N");
                        PageMethods.GetCommFundAlloc(l_comm_pln_id, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), getFilterExpressionAlloc(), GetCommFundAllocSuccess, GetCommFundAllocFailure);
                        return false;
                    }
                    function GetCommFundAllocSuccess(CommFundList) {
                        var masterTableView = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView();
                        if (CommFundList.length > 0) {
                            if (CommFundList[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_virtualItemCount(CommFundList[0].CommfundallocRowCount);
                                masterTableView.set_dataSource(CommFundList);
                                masterTableView.clearSelectedItems();
                                masterTableView.dataBind();
                                CommFndId = "";
                                radGrid_OnGridCreated($find("<%= rgFundAllocation.ClientID %>"), '');

                                if (masterTableView.get_selectedItems().length == 0)
                                    masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                            }
                            else {
                                alert(CommFundList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyCommFundAlloc();
                        }
                        ClearBatchEditingChangesFund($find("<%= rgFundAllocation.ClientID %>"), $find("<%= rlbFund.ClientID %>"));
                        radGrid_OnGridCreated($find("<%= rgFundAllocation.ClientID %>"), '');
                        $find("<%= ralpFundAlloc.ClientID %>").hide("<%= tblFundAlloc.ClientID %>");
                        return false;
                    }

                    function GetCommFundAllocFailure(result) {
                        $find("<%= ralpFundAlloc.ClientID %>").hide("<%= tblFundAlloc.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function BindEmptyCommFundAlloc() {
                        var masterTableView = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView();
                        DeleteNegativeIndexItem($find("<%= rgFundAllocation.ClientID%>"), "N");
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        radGrid_OnGridCreated($find("<%= rgFundAllocation.ClientID %>"), "");
                        return false;
                    }

                    function rgFundAllocation_OnRowDataBound(sender, args) {
                        var lbltermDate = args.get_item().findElement("lbltermDate");
                        if (CommFndId == args.get_item().get_dataItem().COMM_FND_ID) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                        }
                        if (args.get_item().get_dataItem().TermDate != null)
                            lbltermDate.innerHTML = args.get_dataItem()["TermDate"];
                        else
                            lbltermDate.innerHTML = "";

                        var cbAllocFlag = args.get_item().findElement("cbAllocFlag");
                        if (args.get_dataItem()["Adj"] == "Y") {
                            cbAllocFlag.checked = true;
                        }
                        else {
                            cbAllocFlag.checked = false;
                        }

                        if (args.get_item().findElement("FundAllocDelCmdClmn") != null) {
                            document.getElementById(args.get_item().findElement("FundAllocDelCmdClmn").id).setAttribute("COMM_FND_ID", args.get_dataItem()["COMM_FND_ID"]);
                            document.getElementById(args.get_item().findElement("FundAllocDelCmdClmn").id).setAttribute("Recipient", args.get_dataItem()["Recipient"]);
                            document.getElementById(args.get_item().findElement("FundAllocDelCmdClmn").id).setAttribute("INDEX", args.get_item().get_itemIndexHierarchical());
                            document.getElementById(args.get_item().findElement("FundAllocDelCmdClmn").id).setAttribute("onclick", "javascript:return DeleteRecipient(this);");
                        }
                    }

                    function getFilterExpressionAlloc() {
                        var FilterExpressionQuery = "";
                        var l_filterExpression = "";

                        var rgFundAllocation = $find("<%= rgFundAllocation.ClientID%>");
                        var filterRow = $telerik.$(rgFundAllocation.get_element()).find(".rgFilterRow");
                        if (filterRow.length >= 1) {
                            var AgentRepRecdPer = $telerik.findElement(filterRow[0], "AgentRepRecdPer");
                            var AgentRepCommPer = $telerik.findElement(filterRow[0], "AgentRepCommPer");
                            var Recipient = $telerik.findElement(filterRow[0], "Recipient");
                            var GLNumber = $telerik.findElement(filterRow[0], "GLNumber");
                            var ECSPer = $telerik.findElement(filterRow[0], "ECSPer");
                            var EffDate = $telerik.findElement(filterRow[0], "rdpecda");
                            var TermDate = $telerik.findElement(filterRow[0], "rdpterdate");
                            var rcbAdjFlag = $telerik.findControl(filterRow[0], "rcbAdjFlag");

                            if (AgentRepRecdPer.value != "") {
                                FilterExpressionQuery = getFilterQuery("AgentRepRecdPer", AgentRepRecdPer.value, rgFundAllocation.get_masterTableView().getColumnByUniqueName("AgentRepRecdPer").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (AgentRepCommPer.value != "") {
                                FilterExpressionQuery = getFilterQuery("AgentRepCommPer", AgentRepCommPer.value, rgFundAllocation.get_masterTableView().getColumnByUniqueName("AgentRepCommPer").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (Recipient.value != "") {
                                FilterExpressionQuery = getFilterQuery("Recipient", Recipient.value, rgFundAllocation.get_masterTableView().getColumnByUniqueName("Recipient").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (GLNumber.value != "") {
                                FilterExpressionQuery = getFilterQuery("GLNumber", GLNumber.value, rgFundAllocation.get_masterTableView().getColumnByUniqueName("GLNumber").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (ECSPer.value != "") {
                                FilterExpressionQuery = getFilterQuery("ECSPer", ECSPer.value, rgFundAllocation.get_masterTableView().getColumnByUniqueName("ECSPer").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (EffDate.value != "") {
                                FilterExpressionQuery = getFilterQuery("EffDate", new Date(EffDate.value).format("dd-MMM-yy"), rgFundAllocation.get_masterTableView().getColumnByUniqueName("EffDate").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (TermDate.value != "") {
                                FilterExpressionQuery = getFilterQuery("TermDate", new Date(TermDate.value).format("dd-MMM-yy"), rgFundAllocation.get_masterTableView().getColumnByUniqueName("TermDate").get_filterFunction());
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }

                            if (rcbAdjFlag.get_value() != "") {
                                var FilterFunction = "";
                                if (rcbAdjFlag.get_value() == "All") {
                                    FilterFunction = "NoFilter";
                                }
                                else {
                                    FilterFunction = "EqualTo";
                                }
                                FilterExpressionQuery = getFilterQuery("Adj", rcbAdjFlag.get_value(), FilterFunction);
                                if (FilterExpressionQuery != "") {
                                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                                }
                            }
                            return l_filterExpression;
                        }
                        else
                            return l_filterExpression;

                    }

                    function DeleteRecipient(sender) {
                        var masterTableView = $find("<%=rgFundAllocation.ClientID %>").get_masterTableView();
                        var rgPlan = $find("<%= rgPlan.ClientID %>");
                        if (rgPlan.get_batchEditingManager().hasChanges(rgPlan.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        var COMM_FND_ID = sender.getAttribute("COMM_FND_ID");
                        var Recipient = sender.getAttribute("Recipient");
                        var rgFundAllocation = $find("<%= rgFundAllocation.ClientID%>");
                        masterTableView.selectItem(masterTableView.get_dataItems()[sender.getAttribute("INDEX")].get_element());
                        if (rgFundAllocation.get_batchEditingManager().hasChanges(rgFundAllocation.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else {
                            if (confirm("Are you sure you want to delete the Fund Allocation - " + Recipient + "?")) {
                                if (rgFundAllocation.get_batchEditingManager().hasChanges(rgFundAllocation.get_masterTableView()) == false) {
                                    FundAllocationXML = "";
                                    FundAllocation_XMLForm(COMM_FND_ID, '', '', '', '', '', '', '', '', 'DELETE');
                                    PageMethods.ManageFundAllocationXML("<comm_fund_rec>" + FundAllocationXML + "</comm_fund_rec>", ManageFundAllocationXMLSuccess, ManageFundAllocationXMLFailure);
                                }
                            }
                        }
                        return false;
                    }

                    function AddNewRecord_OnClientClick(sender) {
                        var rgFundAllocation = $find("<%= rgFundAllocation.ClientID %>");
                        var lnkShowHideFilter = $telerik.findElement($find("<%= rgFundAllocation.ClientID %>").get_element(), "lnkShowHideFilter");
                        if (lnkShowHideFilter.innerHTML == "Hide Filter") {
                            alert("Please Hide Filter");
                            return false;
                        }
                        if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                            alert("Please Select Group");
                            return false;
                        }
                        else if ($find("<%= rgPlan.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlan.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if ($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems().length > 0 || $find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            rgFundAllocation.clearSelectedItems();
                            rgFundAllocation.get_batchEditingManager().addNewRecord(rgFundAllocation.get_masterTableView());
                            //$telerik.findControl(document, "rntbAgenRecd").focus();
                        }
                        return false;
                    }

                    function FundSaveChanges_OnClientClick(sender) {                             
                        if ($find("<%= rgFundAllocation.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {                            
                            var rcbPartiesRecp = $telerik.findControl($find("rgFundAllocation").get_batchEditingManager().get_currentlyEditedRow(), "rcbPartiesRecp");
                            var rcbGLAccount = $telerik.findControl($find("rgFundAllocation").get_batchEditingManager().get_currentlyEditedRow(), "rcbGLAccount");
                            var rdpEffDate = $telerik.findControl($find("rgFundAllocation").get_batchEditingManager().get_currentlyEditedRow(), "rdpEffDate");

                            if (rcbPartiesRecp != null && rcbGLAccount != null & rdpEffDate != null) {
                                if (rcbPartiesRecp.get_value() == "" && rcbGLAccount.get_value() == "" && rdpEffDate.get_selectedDate() == null) {
                                    DeleteNegativeIndexItem($find("<%= rgFundAllocation.ClientID %>"), "Y");
                                }
                            }                      

                        }

                        var rgFundAllocation = $find("<%= rgFundAllocation.ClientID %>");
                        var masterTableView = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView();
                        var GridHasChanges;
                        setTimeout(function ()
                        {
                            GridHasChanges = rgFundAllocation.get_batchEditingManager().hasChanges(masterTableView);
                            if (GridHasChanges == true) {
                                FormFundAllocationXML();

                                if (FundAllocationXML == "" && rgFundAllocation.get_batchEditingManager().hasChanges(masterTableView) == true) {

                                    FormFundAllocationXML();
                                }

                                if (FundAllocationXML != "") {

                                    $find("<%= ralpFundAlloc.ClientID %>").show("<%= tblFundAlloc.ClientID %>");
                                    PageMethods.ManageFundAllocationXML("<comm_fund_rec>" + FundAllocationXML + "</comm_fund_rec>", ManageFundAllocationXMLSuccess, ManageFundAllocationXMLFailure);

                                }
                            }
                            else {
                                alert("No changes to save");
                            }

                        }, 50);                        
                        
                        return false;
                    }

                    function ManageFundAllocationXMLSuccess(result) {
                        if (result.split("|")[0] == "ERROR") {
                            alert(result.split("|")[1]);
                        }
                        else {
                            BindFundAlloc();
                        }
                        $find("<%= ralpFundAlloc.ClientID %>").hide("<%= tblFundAlloc.ClientID %>");
                    }

                    function ManageFundAllocationXMLFailure(result) {
                        alert(result.get_message());
                    }

                    function FormFundAllocationXML() {
                        var result;
                        FundAllocationXML = "";
                        //Inserting
                        var masterTableView = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView();
                        var rgFundAllocation = $find("<%= rgFundAllocation.ClientID %>");
                        var dataItemCount = masterTableView.get_dataItems().length;
                        for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                            var dataItem = masterTableView.get_dataItems()[itemIndex];
                            if (dataItem.get_itemIndexHierarchical() < 0) {
                                var COMM_FND_ID, AGENT_REP_RECD_PERCENT, AGENT_REP_COMM_PERCENT, RECIPIENT_PTY_ID, COMM_ACC_ID, PERCENTAGE, EFFECTIVE_DATE, TERMINATION_DATE, ALLOC_ADJUST_FLAG;
                                AGENT_REP_RECD_PERCENT = rgFundAllocation.get_batchEditingManager().getCellValue(dataItem.get_cell("AgentRepRecdPer"));
                                AGENT_REP_COMM_PERCENT = rgFundAllocation.get_batchEditingManager().getCellValue(dataItem.get_cell("AgentRepCommPer"));
                                RECIPIENT_PTY_ID = rgFundAllocation.get_batchEditingManager().getCellValue(dataItem.get_cell("RECIPIENT_PTY_ID"));
                                COMM_ACC_ID = rgFundAllocation.get_batchEditingManager().getCellValue(dataItem.get_cell("COMM_ACC_ID"));
                                PERCENTAGE = rgFundAllocation.get_batchEditingManager().getCellValue(dataItem.get_cell("ECSPer"));
                                EFFECTIVE_DATE = rgFundAllocation.get_batchEditingManager().getCellValue(dataItem.get_cell("EffDate"));
                                if (rgFundAllocation.get_batchEditingManager().getCellValue(dataItem.get_cell("TermDate")) != "")
                                    TERMINATION_DATE = rgFundAllocation.get_batchEditingManager().getCellValue(dataItem.get_cell("TermDate"));
                                else
                                    TERMINATION_DATE = "";
                                ALLOC_ADJUST_FLAG = rgFundAllocation.get_batchEditingManager().getCellValue(dataItem.get_cell("Adj"));
                                if (ALLOC_ADJUST_FLAG == false) {
                                    ALLOC_ADJUST_FLAG = "N";
                                }
                                else {
                                    ALLOC_ADJUST_FLAG = "Y";
                                }
                                if (RECIPIENT_PTY_ID == "" && COMM_ACC_ID == "") {
                                    DeleteNegativeIndexItem($find("<%= rgFundAllocation.ClientID %>"), "Y");
                                    break;
                                }
                                else {

                                    FundAllocation_XMLForm("", AGENT_REP_RECD_PERCENT, AGENT_REP_COMM_PERCENT, RECIPIENT_PTY_ID, COMM_ACC_ID, PERCENTAGE, EFFECTIVE_DATE, TERMINATION_DATE, ALLOC_ADJUST_FLAG, 'INSERT');

                                }
                            }
                            else {
                                break;
                            }
                        }

                        //Updating
                        var rlbFund = $find("<%= rlbFund.ClientID %>");
                        var listBoxItemCount = rlbFund.get_items().get_count();
                        var listItemIndex;
                        for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                            var item = rlbFund.getItem(listItemIndex);
                            FundAllocation_XMLForm(item.get_value(), "", "", "", "", "", "", item.get_text().split("|")[0], item.get_text().split("|")[1], "UPDATE");
                        }
                    }

                    function FundAllocation_XMLForm(COMM_FND_ID, AGENT_REP_RECD_PERCENT, AGENT_REP_COMM_PERCENT, RECIPIENT_PTY_ID, COMM_ACC_ID, PERCENTAGE, EFFECTIVE_DATE, TERMINATION_DATE, ALLOC_ADJUST_FLAG, Mode) {
                        FundAllocationXML = FundAllocationXML + "<funds><percentage>" + PERCENTAGE + "</percentage>";
                        if (EFFECTIVE_DATE == "")
                            FundAllocationXML = FundAllocationXML + "<effective_date>" + "" + "</effective_date>";
                        else
                            FundAllocationXML = FundAllocationXML + "<effective_date>" + new Date(EFFECTIVE_DATE).format("dd-MMM-yyyy") + "</effective_date>";
                        if (TERMINATION_DATE == "")
                            FundAllocationXML = FundAllocationXML + "<termination_date>" + "" + "</termination_date>";
                        else
                            FundAllocationXML = FundAllocationXML + "<termination_date>" + new Date(TERMINATION_DATE).format("dd-MMM-yyyy") + "</termination_date>";
                        FundAllocationXML = FundAllocationXML + "<alloc_adjust_flag>" + ALLOC_ADJUST_FLAG + "</alloc_adjust_flag>";
                        FundAllocationXML = FundAllocationXML + "<recipient_pty_id>" + RECIPIENT_PTY_ID + "</recipient_pty_id>";
                        FundAllocationXML = FundAllocationXML + "<comm_pln_id>" + $find("<%= rgPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("COMM_PLN_ID") + "</comm_pln_id>";
                        FundAllocationXML = FundAllocationXML + "<comm_acc_id>" + COMM_ACC_ID + "</comm_acc_id>";
                        FundAllocationXML = FundAllocationXML + "<agent_rep_recd_percent>" + AGENT_REP_RECD_PERCENT + "</agent_rep_recd_percent>";
                        FundAllocationXML = FundAllocationXML + "<agent_rep_comm_percent>" + AGENT_REP_COMM_PERCENT + "</agent_rep_comm_percent>";
                        if (COMM_FND_ID == "")
                            FundAllocationXML = FundAllocationXML + "<comm_fnd_id>" + "" + "</comm_fnd_id>";
                        else
                            FundAllocationXML = FundAllocationXML + "<comm_fnd_id>" + COMM_FND_ID + "</comm_fnd_id>";
                        FundAllocationXML = FundAllocationXML + "<op_mode>" + Mode + "</op_mode></funds>"
                    }

                    function FundCancelChanges_OnClientClick(sender) {
                        var rgFundAllocation = $find("<%= rgFundAllocation.ClientID %>");
                        var rgPlan = $find("<%= rgPlan.ClientID %>");
                        if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                            alert("Please select Group");
                            return false;
                        }
                        else if (rgPlan.get_batchEditingManager().hasChanges(rgPlan.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgFundAllocation.get_batchEditingManager().hasChanges(rgFundAllocation.get_masterTableView()) == true) {
                            if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                                return false;
                            }
                        }
                        BindFundAlloc();
                        return false;
                    }

                    function ClearBatchEditingChangesFund(sender, listBox) {
                        var listBox = $find("<%= rlbFund.ClientID %>");
                        listBox.get_items().clear();
                        sender.get_batchEditingManager()._changes = {};
                        $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                        sender.repaint();
                        return false;
                    }

                    function imgRfrsh_OnClientClick(sender) {
                        var rgPlan = $find("<%= rgPlan.ClientID %>");
                        var rgFundAllocation = $find("<%= rgFundAllocation.ClientID %>");

                        if (rgFundAllocation.get_batchEditingManager().hasChanges(rgFundAllocation.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }

                        if (rgPlan.get_batchEditingManager().hasChanges(rgPlan.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "")
                            BindEmptyCommFundAlloc();
                        else
                            BindFundAlloc();
                        return false;
                    }

                    function rgFundAllocation_OnBatchEditClosed(sender, args) {
                        if (args.get_columnUniqueName() == "EffDate") {
                            radGrid_OnGridCreated($find("<%= rgFundAllocation.ClientID %>"), '');
                        }
                    }

                    function rgFundAllocation_OnBatchEditCellValueChanged(sender, args) {
                        if (args.get_row().id.toString().indexOf("-") == -1) {
                            if (args.get_columnUniqueName() == "COMM_FND_ID" || args.get_columnUniqueName() == "TermDate" || args.get_columnUniqueName() == "Adj") {
                                var dataItem = args.get_row().control;
                                var comm_fnd_id = dataItem.getDataKeyValue("COMM_FND_ID");
                                var old_termin_date = "";
                                if (dataItem.getDataKeyValue("TermDate") != null)
                                    old_termin_date = new Date(dataItem.getDataKeyValue("TermDate")).format("MM-dd-yyyy");
                                var old_alloc_adjust_flag = dataItem.getDataKeyValue("Adj");

                                if (args.get_columnUniqueName() == "TermDate") {
                                    TermDate = args.get_editorValue();
                                    if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Adj")) == true)
                                        Adj = "Y";
                                    else
                                        Adj = "N";
                                }

                                else if (args.get_columnUniqueName() == "Adj") {
                                    Adj = args.get_editorValue();
                                    if (args.get_editorValue() == true)
                                        Adj = "Y";
                                    else
                                        Adj = "N";
                                    TermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "TermDate"));
                                }

                                else {
                                    return false;
                                }

                                var rlbFund = $find("<%= rlbFund.ClientID %>");
                                var matchItem = rlbFund.findItemByValue(comm_fnd_id);
                                if (matchItem == null) {
                                    var item = new Telerik.Web.UI.RadListBoxItem()
                                    item.set_text(TermDate + "|" + Adj);
                                    item.set_value(comm_fnd_id);
                                    rlbFund.trackChanges();
                                    rlbFund.get_items().add(item);
                                    rlbFund.commitChanges();
                                }
                                else {
                                    if (TermDate != old_termin_date || Adj != old_alloc_adjust_flag) {
                                        matchItem.set_text(TermDate + "|" + Adj);
                                    }
                                    else {
                                        rlbFund.trackChanges();
                                        rlbFund.get_items().remove(matchItem);
                                        rlbFund.commitChanges();
                                    }
                                }
                            }
                        }
                    }

                    function rgFundAllocation_OnBatchEditOpening(sender, args) {

                        if ($find("<%= rgPlan.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlan.ClientID %>").get_masterTableView()) == true) {
                            if (args.get_columnUniqueName() == "TermDate") {
                                alert("Please save or cancel the changes");
                            }
                            args.set_cancel(true);
                            return false;
                        }

                        if (args.get_row().id.split("__")[1] >= 0) {
                            if (args.get_columnUniqueName() == "EffDate") {
                                args.set_cancel(true);
                            }
                            if (args.get_columnUniqueName() == "ECSPer") {
                                args.set_cancel(true);
                            }
                            if (args.get_columnUniqueName() == "GLNumber") {
                                args.set_cancel(true);
                            }
                            if (args.get_columnUniqueName() == "Recipient") {
                                args.set_cancel(true);
                            }
                            if (args.get_columnUniqueName() == "AgentRepCommPer") {
                                args.set_cancel(true);
                            }
                            if (args.get_columnUniqueName() == "AgentRepRecdPer") {
                                args.set_cancel(true);
                            }
                        }
                    }

                    function rgFundAllocation_OnBatchEditOpened(sender, args) {
                        if (args.get_row().id.split("__")[1] < 0) {
                            if (args.get_columnUniqueName() == "AgentRepRecdPer") {
                                var AgentRepRecdPer = $telerik.findControl(args.get_cell(), "rntbAgenRecd");
                                if (AgentRepRecdPer.get_value() == "")
                                    AgentRepRecdPer.set_value(".00");
                                $telerik.findControl(args.get_cell(), "rntbAgenRecd").focus();
                            }
                            if (args.get_columnUniqueName() == "AgentRepCommPer") {
                                var AgentRepCommPer = $telerik.findControl(args.get_cell(), "rntbAgentComm");
                                if (AgentRepCommPer.get_value() == "")
                                    AgentRepCommPer.set_value(".00");
                            }
                            if (args.get_columnUniqueName() == "ECSPer") {
                                var ECSPer = $telerik.findControl(args.get_cell(), "rntbPercentage");
                                if (ECSPer.get_value() == "")
                                    ECSPer.set_value(".00");
                            }
                            if (args.get_columnUniqueName() == "Adj") {
                                var Adj = $telerik.findElement(args.get_cell(), "cbAllocFlag");
                                if (Adj.value == "")
                                    $telerik.findElement(args.get_cell(), "cbAllocFlag").checked = false;
                            }

                            if (args.get_columnUniqueName() == "Adj") {
                                if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                                    var element = document.createElement("input");
                                    element.setAttribute("type", "checkbox");
                                    element.setAttribute("disabled", "true");
                                    element.style.textAlign = "center";
                                    args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                                    args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                                }
                            }
                        }
                        if (args.get_columnUniqueName() == "Recipient") {
                            if ($telerik.findControl(args.get_row(), "rtbrecepPtyId").get_value() == "") {
                                $telerik.findControl(args.get_cell(), "rcbPartiesRecp").get_items().clear();
                                $telerik.findControl(args.get_cell(), "rcbPartiesRecp").clearSelection();
                            }
                        }
                        if (args.get_columnUniqueName() == "GLNumber") {
                            if ($telerik.findControl(args.get_row(), "rtbcommaccid").get_value() == "") {
                                $telerik.findControl(args.get_cell(), "rcbGLAccount").get_items().clear();
                                $telerik.findControl(args.get_cell(), "rcbGLAccount").clearSelection();
                            }
                        }
                        radGrid_OnGridCreated($find("<%= rgFundAllocation.ClientID %>"), '');
                        return false;
                    }

                    function cvTermDate_ClientValidationFunction(sender, args) {
                        var EffDate;
                        var TermDate = $find(sender.id.replace("TermDate_Insert_cvTermDate", "TermDate_Insert_rdpTermDate")).get_selectedDate();

                        if ($telerik.findControl($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().getCellByColumnUniqueName(sender.parentNode.parentNode.parentNode.control, "EffDate"), "rdpEffDate") != null)
                            EffDate = $telerik.findControl($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().getCellByColumnUniqueName(sender.parentNode.parentNode.parentNode.control, "EffDate"), "rdpEffDate").get_selectedDate();
                        else
                            EffDate = new Date($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().getCellByColumnUniqueName(sender.parentNode.parentNode.parentNode.control, "EffDate").firstElementChild.innerHTML.trim());

                        if (EffDate > TermDate) {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }

                    //------------------------------- F4 option in radwindow functions - Begin------------------------//

                    function rbSaveRecord_OnClientClicked(sender, args) {
                        if (Page_ClientValidate("vgFundAllocationF4")) {
                            $find("<%= rwSelectRecord.ClientID %>").close();
                            $find("<%= ralpFundAlloc.ClientID %>").show("<%= tblFundAlloc.ClientID %>");
                            var comm_pln_id = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("COMM_PLN_ID");
                            var rntbAgenRepRec = $find("<%= rntbAgenRepRec.ClientID %>").get_value();
                            var rntbAgenRepComm = $find("<%= rntbAgenRepComm.ClientID %>").get_value();
                            var rntECSAmount = $find("<%= rntECSAmount.ClientID %>").get_value();
                            var rdpEfDate = $find("<%= rdpEfDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                            var rdpTermDat;
                            if ($find("<%= rdpTermDat.ClientID %>").get_selectedDate() != null)
                                rdpTermDat = $find("<%= rdpTermDat.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                            else
                                rdpTermDat = "";
                            var rcbRecipient = $find("<%= rcbRecipient.ClientID %>").get_value();
                            var rcbGLAcc = $find("<%= rcbGLAcc.ClientID %>").get_value();
                            var cbAdjFlg;
                            if (document.getElementById("<%= cbAdjFlg.ClientID %>").checked == true)
                                cbAdjFlg = "Y";
                            else
                                cbAdjFlg = "N";
                            PageMethods.SaveF4Record(comm_pln_id, rntbAgenRepRec, rntbAgenRepComm, rntECSAmount, rdpEfDate, rdpTermDat, rcbRecipient, rcbGLAcc, cbAdjFlg, SaveF4RecordSuccess, SaveF4RecordFailure);
                        }
                    }

                    function SaveF4RecordSuccess(result) {
                        if (result.split("|")[0] != "SUCCESS") {
                            alert(result.split("|")[1]);
                        }
                        else {
                            $find("<%= rwSelectRecord.ClientID %>").close();
                            CommFndId = result.split("|")[1];
                            BindFundAlloc();
                        }
                        $find("<%= ralpFundAlloc.ClientID %>").hide("<%= tblFundAlloc.ClientID %>");
                    }

                    function SaveF4RecordFailure(result) {
                        $find("<%= ralpFundAlloc.ClientID %>").hide("<%= tblFundAlloc.ClientID %>");
                        alert(result.get_message());
                    }

                    function rbCancelRecord_OnClientClicked(sender, args) {
                        $find("<%= rwSelectRecord.ClientID %>").close();
                    }

                    function rntbAgenRepRec_OnBlur(sender, args) {
                        var agentPercentage;
                        agentPercentage = sender.get_value();
                        if (agentPercentage == "") {
                            agentPercentage = 0;
                        }
                        var receivedComm = $find("<%= rgPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].get_dataItem().recd_comm_per;
                        var rntbPercentage = $find(sender.get_id().replace("rntbAgenRepRec", "rntECSAmount"));
                        var commPercentage = $find(sender.get_id().replace("rntbAgenRepRec", "rntbAgenRepComm")).get_value();
                        if ((commPercentage == 0) || (agentPercentage == 0)) {
                            rntbPercentage.set_value(0);
                        }
                        else {
                            rntbPercentage.set_value((agentPercentage / receivedComm) * commPercentage);
                        }
                    }

                    function rntbAgenRepComm_OnBlur(sender, args) {
                        var commPercent = sender.get_value();
                        if (commPercent == "") {
                            commPercent = 0;
                        }
                        var receivedComm = $find("<%= rgPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].get_dataItem().recd_comm_per;
                        var agentPercent = $find(sender.get_id().replace("rntbAgenRepComm", "rntbAgenRepRec")).get_value();
                        if ((commPercent == 0) || (agentPercent == 0)) {
                            $find(sender.get_id().replace("rntbAgenRepComm", "rntECSAmount")).set_value(0);
                        }
                        else {
                            $find(sender.get_id().replace("rntbAgenRepComm", "rntECSAmount")).set_value((agentPercent / receivedComm) * commPercent);
                        }
                    }

                    function rcbRecipient_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbGLAcc_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["match"] = sender.get_text();
                    }

                    function rcbGLAcc_OnClientSelectedIndexChanged(sender, args) {
                        Page_ClientValidate("vgFundAllocationF4");
                    }

                    function cvRecipient_ClientValidationFunction(sender, args) {
                        var rcbRecipient = $find("<%= rcbRecipient.ClientID %>");
                        if (rcbRecipient.get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }

                    function cvGLAcc_ClientValidationFunction(sender, args) {
                        var rcbGLAcc = $find("<%= rcbGLAcc.ClientID %>");
                        if (rcbGLAcc.get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }

                //------------------------------- F4 option in radwindow functions - End------------------------//

                </script>
            </telerik:RadScriptBlock>
            <UC:uchotkeys id="ucHotKeys" runat="server" />
            <table id="tblFundAlloc" runat="server">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td style="white-space: nowrap;">
                                    <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                        ToolTip="Search Commission Group" OnClientClick="return imgFind_OnClientClicked(this);" />
                                </td>
                                <td>
                                    <UC:ucCommGroupForGrid ID="ucCommGroupForGrid" runat="server" />
                                </td>
                                <td>
                                    <UC:ucSearchCommGroups ID="ucSearchCommGroups" runat="server" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:Label ID="lblType" runat="server" Text="Type">
                                    </asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbReceivableType" runat="server" ReadOnly="true" MaxLength="20"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        Width="90px">
                                    </telerik:RadTextBox>
                                </td>
                                <td>
                                    <asp:Label ID="lblgrpNum" runat="server" Text="Group #">
                                    </asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbGrpNum" runat="server" ReadOnly="true" Width="75px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                                <td width="5px"></td>
                                <td style="white-space: nowrap;">
                                    <asp:Label ID="lblGrpName" runat="server" Text="Group Name ">
                                    </asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="250px"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        EnabledStyle-HorizontalAlign="Left">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                        <table id="tblPlans" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgPlan" runat="server" AllowMultiColumnSorting="true" GroupPanelPosition="Top"
                                        AllowSorting="True" AllowFilteringByColumn="true" OnkeyDown="return rgPlan_OnKeyDown(this,event);">
                                        <ValidationSettings ValidationGroup="vgPlans" />
                                        <ClientSettings Selecting-AllowRowSelect="true">
                                            <ClientEvents OnGridCreated="radGrid_OnGridCreated" OnCommand="rgPlan_OnCommand"
                                                OnRowSelecting="rgPlan_OnRowSelecting" OnBatchEditOpening="rgPlan_OnBatchEditOpening"
                                                OnBatchEditClosed="rgPlan_OnBatchEditClosed" OnBatchEditCellValueChanged="rgPlan_OnBatchEditCellValueChanged"
                                                OnRowDeselecting="rgPlan_OnRowDeselecting" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                            EditMode="Batch" ClientDataKeyNames="COMM_PLN_ID, recd_comm_per">
                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="MouseUp" />
                                            <CommandItemSettings ShowAddNewRecordButton="false" />
                                            <NoRecordsTemplate>
                                                <left>
                                                No Records to display.</left>
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table width="100%">
                                                    <tr>
                                                        <td style="width: 20px;">
                                                            <asp:Label ID="lblPlansFund" runat="server" Text="Plans" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lnkPlan" runat="server" CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                        </td>
                                                        <td style="width: 5px; white-space: nowrap" align="right">
                                                            <asp:ImageButton ID="DescSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                ToolTip="Save Changes" OnClientClick="return ibDescSaveChanges_OnClientClick(this)" />
                                                        </td>
                                                        <td style="width: 50px; white-space: nowrap">
                                                            <asp:LinkButton ID="lnkDescSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibDescSaveChanges_OnClientClick(this)" />
                                                        </td>
                                                        <td style="width: 25px; white-space: nowrap" align="right">
                                                            <asp:ImageButton ID="DescCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                ToolTip="Cancel Changes" OnClientClick="return ibDescCancelChanges_OnClientClick(this)" />
                                                        </td>
                                                        <td style="width: 900px">
                                                            <asp:LinkButton ID="lnkDescCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibDescCancelChanges_OnClientClick(this)">
                                                            </asp:LinkButton>
                                                            &nbsp
                                                        <telerik:RadButton ID="rbGetPlans" runat="server" Text="Get Plans(F8)" OnClientClicking="rbGetPlans_OnClientClicking"
                                                            AutoPostBack="false">
                                                        </telerik:RadButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 400px;">
                                                            <asp:LinkButton ID="lnkPlanClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkPlanClearFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                            <asp:LinkButton ID="lnkPlanShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkPlanShowHideFilter_OnClientClick(this);">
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
                                                <telerik:GridTemplateColumn DataField="COMM_PLN_ID" FilterControlAltText="Filter COMM_PLN_ID column"
                                                    HeaderText="" UniqueName="COMM_PLN_ID" Display="false">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbcommplnid" runat="server" Width="0px">
                                                        </telerik:RadTextBox>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                     #= COMM_PLN_ID #
                                                    </ClientItemTemplate>
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="plan_type" FilterControlAltText="Filter plan_type column"
                                                    HeaderText="Plan Type" SortExpression="plan_type" UniqueName="plan_type" AllowFiltering="True"
                                                    FilterControlWidth="70%" AutoPostBackOnFilter="false" ReadOnly="true" CurrentFilterFunction="StartsWith">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="120px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="POLICY_NUMBER" FilterControlAltText="Filter POLICY_NUMBER column"
                                                    HeaderText="Policy Number" SortExpression="POLICY_NUMBER" UniqueName="POLICY_NUMBER"
                                                    AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="false" AllowSorting="true"
                                                    ReadOnly="true" CurrentFilterFunction="StartsWith">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="120px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="carrier" FilterControlAltText="Filter carrier column"
                                                    AllowFiltering="True" HeaderText="Carrier" SortExpression="carrier" UniqueName="carrier"
                                                    FilterControlWidth="70%" AutoPostBackOnFilter="false" AllowSorting="true" ReadOnly="true"
                                                    CurrentFilterFunction="StartsWith">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="120px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn DataField="recd_comm_per" FilterControlAltText="Filter recd_comm_per column"
                                                    HeaderText="Recd Comm %" SortExpression="recd_comm_per" UniqueName="recd_comm_per"
                                                    DataType="System.Decimal" AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="false"
                                                    AllowSorting="true" CurrentFilterFunction="EqualTo">
                                                    <EditItemTemplate>
                                                        <telerik:RadNumericTextBox ID="rntbProjCommPercent" NumberFormat-DecimalDigits="2"
                                                            runat="server" TabIndex="10" EnabledStyle-HorizontalAlign="Right" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" Width="80%" Type="Number" IncrementSettings-InterceptArrowKeys="false"
                                                            IncrementSettings-InterceptMouseWheel="false" MaxLength="6">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblEProjComm" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <asp:RangeValidator ID="rvProjCommPer" runat="server" MinimumValue="-999.99" MaximumValue="999.99"
                                                            ControlToValidate="rntbProjCommPercent" ValidationGroup="vgPlans" ForeColor="Red"
                                                            Display="Dynamic" Type="Currency" Text="<br/>Must be in range -999.99 to 999.99"></asp:RangeValidator>
                                                        </br>
                                                    <asp:RequiredFieldValidator ID="rfvProjRecd" runat="server" ControlToValidate="rntbProjCommPercent"
                                                        ValidationGroup="vgPlans" Display="Dynamic" ErrorMessage="Please enter Recd Comm %"
                                                        Font-Size="11px" ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                    #= recd_comm_per #
                                                    </ClientItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="150px" />
                                                    <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="150px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="eff_date" FilterControlAltText="Filter eff_date column"
                                                    HeaderText="Eff Date" SortExpression="eff_date" UniqueName="eff_date" AllowFiltering="True"
                                                    AutoPostBackOnFilter="false" FilterControlWidth="70%" AllowSorting="true" DataType="System.DateTime"
                                                    CurrentFilterFunction="EqualTo" ReadOnly="true">
                                                    <FilterTemplate>
                                                        <telerik:RadDatePicker ID="rdpeffdate" runat="server" Width="110px" MinDate="01-01-1990"
                                                            MaxDate="01-01-3000" DatePopupButton-Visible="false" AutoPostBack="false">
                                                            <DateInput ID="diEfdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="1" ClientEvents-OnBlur="rdpeffdate_OnBlur" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                                AutoPostBack="false">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <script type="text/javascript">
                                                            function rdpeffdate_OnBlur(sender, args) {
                                                                if (sender.get_value() != "") {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                }
                                                                else {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate();
                                                                }
                                                            }
                                                        </script>
                                                    </FilterTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="120px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="term_date" FilterControlAltText="Filter term_date column"
                                                    HeaderText="Term Date" SortExpression="term_date" UniqueName="term_date" AllowFiltering="True"
                                                    AutoPostBackOnFilter="false" FilterControlWidth="70%" AllowSorting="true" ReadOnly="true"
                                                    DataType="System.DateTime" CurrentFilterFunction="EqualTo">
                                                    <FilterTemplate>
                                                        <telerik:RadDatePicker ID="rdptrmdate" runat="server" Width="110px" MinDate="01-01-1990"
                                                            MaxDate="01-01-3000" DatePopupButton-Visible="false" AutoPostBack="false">
                                                            <DateInput ID="ditrmdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="2" ClientEvents-OnBlur="rdptrmdate_OnBlur" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                                AutoPostBack="false">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <script type="text/javascript">
                                                            function rdptrmdate_OnBlur(sender, args) {
                                                                if (sender.get_value() != "") {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                }
                                                                else {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate();
                                                                }
                                                            }
                                                        </script>
                                                    </FilterTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="120px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="agent" FilterControlAltText="Filter agent column"
                                                    HeaderText="Agent" SortExpression="agent" UniqueName="agent" AllowFiltering="True"
                                                    FilterControlWidth="70%" AutoPostBackOnFilter="false" AllowSorting="true" ReadOnly="true"
                                                    CurrentFilterFunction="StartsWith">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="120px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="renew_date" FilterControlAltText="Filter renew_date column"
                                                    HeaderText="Renew Date" SortExpression="renew_date" UniqueName="renew_date" AllowFiltering="True"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" AllowSorting="true" ReadOnly="true"
                                                    DataType="System.DateTime" CurrentFilterFunction="EqualTo">
                                                    <FilterTemplate>
                                                        <telerik:RadDatePicker ID="rdprenewdate" runat="server" Width="110px" MinDate="01-01-1990"
                                                            MaxDate="01-01-3000" DatePopupButton-Visible="false" AutoPostBack="false">
                                                            <DateInput ID="direnewdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="3" ClientEvents-OnBlur="rdprenewdate_OnBlur" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                                AutoPostBack="false">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <script type="text/javascript">
                                                            function rdprenewdate_OnBlur(sender, args) {
                                                                if (sender.get_value() != "") {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                }
                                                                else {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate();
                                                                }
                                                            }
                                                        </script>
                                                    </FilterTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="120px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="PRODUCT_TYPE" FilterControlAltText="Filter PRODUCT_TYPE column"
                                                    HeaderText="Product Type" SortExpression="PRODUCT_TYPE" UniqueName="PRODUCT_TYPE"
                                                    AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="false" AllowSorting="true"
                                                    ReadOnly="true" CurrentFilterFunction="StartsWith">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="120px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="GROUP_TYPE" FilterControlAltText="Filter GROUP_TYPE column"
                                                    HeaderText="Group Type" SortExpression="GROUP_TYPE" UniqueName="GROUP_TYPE" AllowFiltering="True"
                                                    FilterControlWidth="70%" AutoPostBackOnFilter="false" AllowSorting="true" ReadOnly="true"
                                                    CurrentFilterFunction="StartsWith">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="120px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="CARRIER_NAME" FilterControlAltText="Filter CARRIER_NAME column"
                                                    AllowFiltering="True" HeaderText="Carrier Name" SortExpression="CARRIER_NAME"
                                                    UniqueName="CARRIER_NAME" FilterControlWidth="70%" AutoPostBackOnFilter="false"
                                                    AllowSorting="true" ReadOnly="true" CurrentFilterFunction="StartsWith">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="300px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="AGENT_NAME" FilterControlAltText="Filter AGENT_NAME column"
                                                    HeaderText="Agent Name" SortExpression="AGENT_NAME" UniqueName="AGENT_NAME" AllowFiltering="True"
                                                    FilterControlWidth="70%" AutoPostBackOnFilter="false" AllowSorting="true" ReadOnly="true"
                                                    CurrentFilterFunction="StartsWith">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="350px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350px" />
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <telerik:RadListBox ID="rlbPlans" runat="server" Style="display: none;">
                                    </telerik:RadListBox>
                                </td>
                            </tr>
                        </table>
                        <table id="FundAllocation" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgFundAllocation" runat="server" AllowFilteringByColumn="true"
                                        AllowSorting="true" AutoGenerateColumns="false" AllowPaging="true" PageSize="100"
                                        PagerStyle-AlwaysVisible="true" OnkeyDown="return rgFundAllocation_OnKeyDown(this,event);"
                                        Width="100%">
                                        <ValidationSettings ValidationGroup="vgFundAllocation" EnableValidation="true" />
                                        <ClientSettings>
                                            <ClientEvents OnGridCreated="radGrid_OnGridCreated" OnCommand="rgFundAllocation_Oncommand"
                                                OnRowDataBound="rgFundAllocation_OnRowDataBound" OnBatchEditClosed="rgFundAllocation_OnBatchEditClosed"
                                                OnBatchEditCellValueChanged="rgFundAllocation_OnBatchEditCellValueChanged" OnBatchEditOpened="rgFundAllocation_OnBatchEditOpened"
                                                OnBatchEditOpening="rgFundAllocation_OnBatchEditOpening" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                            <Selecting AllowRowSelect="true" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                            EditMode="Batch" ClientDataKeyNames="RECIPIENT_PTY_ID, COMM_ACC_ID, AgentRepRecdPer, AgentRepCommPer, ECSPer, EffDate, TermDate, Adj, COMM_FND_ID, COMM_PLN_ID">
                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                            <CommandItemSettings AddNewRecordText="Add Fund Allocation" RefreshText="" />
                                            <NoRecordsTemplate>
                                                <left>
                                            No Records to display.
                                            </left>
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table width="100%">
                                                    <tr>
                                                        <td style="width: 20px;">
                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                OnClientClick="return AddNewRecord_OnClientClick(this);" CommandName="InitInsert"
                                                                ToolTip="Add Fund Allocation" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lnkFundAllocation" runat="server" Text="Add Fund Allocation"
                                                                OnClientClick="return AddNewRecord_OnClientClick(this);" CommandName="InitInsert" />
                                                        </td>
                                                        <td style="width: 5px; white-space: nowrap" align="right">
                                                            <asp:ImageButton ID="FundSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                ToolTip="Save Changes" OnClientClick="return FundSaveChanges_OnClientClick(this)" />
                                                        </td>
                                                        <td style="width: 50px; white-space: nowrap">
                                                            <asp:LinkButton ID="lnkFundSaveChanges" runat="server" Text="Save Changes" OnClientClick="return FundSaveChanges_OnClientClick(this)" />
                                                        </td>
                                                        <td style="width: 25px; white-space: nowrap" align="right">
                                                            <asp:ImageButton ID="FundCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                ToolTip="Cancel Changes" OnClientClick="return FundCancelChanges_OnClientClick(this)" />
                                                        </td>
                                                        <td style="width: 900px; white-space: nowrap;">
                                                            <asp:LinkButton ID="lnkFundCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return FundCancelChanges_OnClientClick(this)">
                                                            </asp:LinkButton>
                                                            &nbsp
                                                        <telerik:RadButton ID="rbGetFundAlloc" runat="server" Text="Get FundAllocation(F8)"
                                                            OnClientClicking="rbGetFundAlloc_OnClientClicking" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                            &nbsp
                                                        <asp:Label ID="lblF4" runat="server" Text="Please click on the record & press F4 to copy"
                                                            SkinID="NoBold"></asp:Label>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 400px;">
                                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 25px">
                                                            <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                                ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRfrsh_OnClientClick(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridTemplateColumn DataField="RECIPIENT_PTY_ID" UniqueName="RECIPIENT_PTY_ID"
                                                    Display="true" HeaderText="">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbrecepPtyId" runat="server" Width="60px" Enabled="false">
                                                        </telerik:RadTextBox>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                  #= RECIPIENT_PTY_ID#
                                                    </ClientItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblrecepPtyId" runat="server">
                                                        </asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Width="0px" Wrap="false" />
                                                    <ItemStyle VerticalAlign="Top" Width="0px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="COMM_FND_ID" UniqueName="COMM_FND_ID" HeaderText="">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbcommfndId" runat="server" Width="60px" Enabled="false">
                                                        </telerik:RadTextBox>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                  #= COMM_FND_ID#
                                                    </ClientItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblcommfndId" runat="server">
                                                        </asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Width="0px" Wrap="false" />
                                                    <ItemStyle VerticalAlign="Top" Width="0px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="COMM_ACC_ID" UniqueName="COMM_ACC_ID" Display="true"
                                                    HeaderText="">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbcommaccid" runat="server" Width="60px" Enabled="false">
                                                        </telerik:RadTextBox>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                  #= COMM_ACC_ID#
                                                    </ClientItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblcommaccid" runat="server">
                                                        </asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Width="0px" Wrap="false" />
                                                    <ItemStyle VerticalAlign="Top" Width="0px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="AgentRepRecdPer" FilterControlAltText="Filter AgentRepRecdPer column"
                                                    HeaderText="Agent Rep Recd%" SortExpression="AgentRepRecdPer" UniqueName="AgentRepRecdPer"
                                                    AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="false" DataType="System.Decimal"
                                                    CurrentFilterFunction="EqualTo">
                                                    <EditItemTemplate>
                                                        <telerik:RadNumericTextBox ID="rntbAgenRecd" NumberFormat-DecimalDigits="2" runat="server"
                                                            TabIndex="1" EnabledStyle-HorizontalAlign="Right" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            Width="80%" ClientEvents-OnBlur="rntbAgenRecd_OnBlur" Type="Number" OnKeyDown="return rntbAgenRecd_OnKeyDown(this,event);"
                                                            MaxLength="6">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblAgentRep" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <asp:RangeValidator ID="rvAgenRecd" runat="server" MinimumValue="-999.99" MaximumValue="999.99"
                                                            ControlToValidate="rntbAgenRecd" ValidationGroup="vgFundAllocation" ForeColor="Red"
                                                            Display="Dynamic" Type="Currency" Text="<br/>Must be in range -999.99 to 999.99"></asp:RangeValidator>
                                                        </br>
                                                    <asp:RequiredFieldValidator ID="rfvAgenRecd" runat="server" ControlToValidate="rntbAgenRecd"
                                                        ValidationGroup="vgFundAllocation" Display="Dynamic" ErrorMessage="Please enter Agent Recd %"
                                                        Font-Size="11px" ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                    #= AgentRepRecdPer #
                                                    </ClientItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="150px" />
                                                    <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="150px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="AgentRepCommPer" FilterControlAltText="Filter AgentRepCommPer column"
                                                    HeaderText="Agent Rep Comm%" SortExpression="AgentRepCommPer" UniqueName="AgentRepCommPer"
                                                    AllowFiltering="true" FilterControlWidth="70%" AutoPostBackOnFilter="false" DataType="System.Decimal"
                                                    CurrentFilterFunction="EqualTo">
                                                    <EditItemTemplate>
                                                        <telerik:RadNumericTextBox ID="rntbAgentComm" NumberFormat-DecimalDigits="2" runat="server"
                                                            TabIndex="1" EnabledStyle-HorizontalAlign="Right" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            Width="80%" Type="Number" ClientEvents-OnBlur="rntbAgentComm_OnBlur" OnKeyDown="return rntbAgentComm_OnKeyDown(this,event);"
                                                            MaxLength="6">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblagentComm" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <asp:RangeValidator ID="rvAgentComm" runat="server" MinimumValue="-999.99" MaximumValue="999.99"
                                                            ControlToValidate="rntbAgentComm" ValidationGroup="vgFundAllocation" ForeColor="Red"
                                                            Display="Dynamic" Type="Currency" Text="<br/>Must be in range -999.99 to 999.99"></asp:RangeValidator>
                                                        </br>
                                                    <asp:RequiredFieldValidator ID="rfvAgentcomm" runat="server" ControlToValidate="rntbAgentComm"
                                                        ValidationGroup="vgFundAllocation" Display="Dynamic" ErrorMessage="Please enter Agent Comm %"
                                                        Font-Size="11px" ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                     #= AgentRepCommPer #
                                                    </ClientItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="150px" />
                                                    <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="150px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="Recipient" HeaderText="Recipient" UniqueName="Recipient"
                                                    SortExpression="Recipient" FilterControlAltText="Filter Recipient column" FilterControlWidth="70%"
                                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                                    <EditItemTemplate>
                                                        <telerik:RadComboBox ID="rcbPartiesRecp" EnableLoadOnDemand="true" AppendDataBoundItems="true"
                                                            Height="200px" EnableVirtualScrolling="true" EmptyMessage="Select" runat="server"
                                                            TabIndex="1" Width="140px" DropDownWidth="350px" OnClientItemsRequesting="rcbPartiesRecp_OnClientItemsRequesting"
                                                            OnClientItemsRequested="rcbCommFundAlloc_OnClientItemsRequested" OnClientDropDownClosed="rcbPartiesRecp_OnClientDropDownClosed"
                                                            DataValueField="RECIPIENT_PTY_ID" DataTextField="Recipient" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                            OnKeyDown="return rcbPartiesRecp_OnKeyDown(this,event);" HighlightTemplatedItems="true"
                                                            MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 150px;">
                                                                            <asp:Label ID="lblPartyNum" runat="server" Text="Party Num"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 150px;">
                                                                            <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" valign="top" style="width: 150px; ">
                                                                 #= Text #
                                                            </td>                                                           
                                                             <td align="left" valign="top" style="width: 150px; " >
                                                                 #= Attributes.name #     
                                                            </td>
                                                        </tr>
                                                     </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="CommFundAllocClient.aspx" Method="GetRecipientParties">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblRecepName" runat="server" Text="*" ForeColor="Red" />
                                                        </br>
                                                    <asp:CustomValidator ID="cvPartiesRecp" runat="server" ControlToValidate="rcbPartiesRecp"
                                                        Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please select Recipient"
                                                        ValidationGroup="vgFundAllocation" Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvPartiesRecp_ClientValidationFunction"></asp:CustomValidator>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                     #= Recipient #
                                                    </ClientItemTemplate>
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="185px" Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="185px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="GLNumber" HeaderText="GL Number" UniqueName="GLNumber"
                                                    SortExpression="GLNumber" FilterControlAltText="Filter GLNumber column" FilterControlWidth="70%"
                                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                                    <EditItemTemplate>
                                                        <telerik:RadComboBox ID="rcbGLAccount" EnableLoadOnDemand="true" AppendDataBoundItems="true"
                                                            Height="200px" EmptyMessage="Select" runat="server" TabIndex="1" Width="140px"
                                                            DropDownWidth="350px" OnClientItemsRequesting="rcbGLAccount_OnClientItemsRequesting"
                                                            OnClientItemsRequested="rcbCommFundAlloc_OnClientItemsRequested" OnClientDropDownClosed="rcbGLAccount_OnClientDropDownClosed"
                                                            OnClientKeyPressing="rcb_OnClientKeyPressing" DataValueField="COMM_ACC_ID" OnKeyDown="return rcbGLAccount_OnKeyDown(this,event);"
                                                            HighlightTemplatedItems="true" MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 100px;">
                                                                            <asp:Label ID="lblGlAccHdr" runat="server" Text="GL Number"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 100px;">
                                                                            <asp:Label ID="lblGLDescHdr" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" valign="top" style="width: 100px; ">
                                                                 #= Text #
                                                            </td>                                                           
                                                             <td align="left" valign="top" >
                                                                 #= Attributes.description #     
                                                            </td>
                                                        </tr>
                                                     </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="CommFundAllocClient.aspx" Method="GetGLAccount">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblGLStar" runat="server" Text="*" ForeColor="Red" />
                                                        </br>
                                                    <asp:CustomValidator ID="cvGLNum" runat="server" ControlToValidate="rcbGLAccount"
                                                        Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please select GLNumber"
                                                        ValidationGroup="vgFundAllocation" Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvGLNum_ClientValidationFunction"></asp:CustomValidator>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                     #= GLNumber #
                                                    </ClientItemTemplate>
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="185px" Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="185px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="ECSPer" FilterControlAltText="Filter ECSPer column"
                                                    HeaderText="ECS %" SortExpression="ECSPer" UniqueName="ECSPer" AllowFiltering="True"
                                                    FilterControlWidth="70%" AutoPostBackOnFilter="false" DataType="System.Decimal"
                                                    CurrentFilterFunction="EqualTo">
                                                    <EditItemTemplate>
                                                        <telerik:RadNumericTextBox ID="rntbPercentage" NumberFormat-DecimalDigits="2" ReadOnly="true"
                                                            runat="server" EnabledStyle-HorizontalAlign="Right" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" Width="80%" Type="Number" MaxLength="6">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblPercentage" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <asp:RangeValidator ID="rvPercen" runat="server" MinimumValue="-999.99" MaximumValue="999.99"
                                                            ControlToValidate="rntbPercentage" ValidationGroup="vgFundAllocation" ForeColor="Red"
                                                            Display="Dynamic" Type="Currency" Text="<br/>Must be in range -999.99 to 999.99"></asp:RangeValidator>
                                                        </br>
                                                    <asp:RequiredFieldValidator ID="rfvInPercentage" runat="server" ControlToValidate="rntbPercentage"
                                                        ValidationGroup="vgFundAllocation" ValidateEmptyText="true" Display="Dynamic"
                                                        ErrorMessage="Please enter ECS %" ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                     #= ECSPer #
                                                    </ClientItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="150px" />
                                                    <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="150px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="EffDate" HeaderText="Eff Date" FilterControlAltText="Filter EffDate column"
                                                    AllowSorting="true" SortExpression="EffDate" UniqueName="EffDate" FilterControlWidth="70%"
                                                    DataType="System.DateTime" AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo">
                                                    <FilterTemplate>
                                                        <telerik:RadDatePicker ID="rdpecda" runat="server" Width="110px" MinDate="01-01-1990"
                                                            MaxDate="01-01-3000" DatePopupButton-Visible="false" AutoPostBack="false">
                                                            <DateInput ID="diEfdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="2" ClientEvents-OnBlur="rdpecda_OnBlur" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                                AutoPostBack="false">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <script type="text/javascript">
                                                            function rdpecda_OnBlur(sender, args) {
                                                                if (sender.get_value() != "") {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                }
                                                                else {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate();
                                                                }
                                                            }
                                                        </script>
                                                    </FilterTemplate>
                                                    <EditItemTemplate>
                                                        <telerik:RadDatePicker ID="rdpEffDate" runat="server" Width="110px" MinDate="01-01-1990"
                                                            MaxDate="01-01-3000">
                                                            <DateInput ID="diDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeyDown="return rdpEffDate_onkeyDown(this,event);">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblSterDate" runat="server" Text="*" ForeColor="Red" />
                                                        </br>
                                                    <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="rdpEffDate"
                                                        ValidationGroup="vgFundAllocation" ValidateEmptyText="true" Display="Dynamic"
                                                        ErrorMessage="Please enter Eff Date" ForeColor="Red" />
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                     #= EffDate #
                                                    </ClientItemTemplate>
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="150px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="TermDate" HeaderText="Term Date" FilterControlAltText="Filter TermDate column"
                                                    AllowSorting="true" SortExpression="TermDate" UniqueName="TermDate" FilterControlWidth="70%"
                                                    AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo" DataType="System.DateTime">
                                                    <FilterTemplate>
                                                        <telerik:RadDatePicker ID="rdpterdate" runat="server" Width="110px" MinDate="01-01-1990"
                                                            MaxDate="01-01-3000" DatePopupButton-Visible="false" AutoPostBack="false">
                                                            <DateInput ID="diterdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="2" ClientEvents-OnBlur="rdpterdate_OnBlur" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                                AutoPostBack="false">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <script type="text/javascript">
                                                            function rdpterdate_OnBlur(sender, args) {
                                                                if (sender.get_value() != "") {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                }
                                                                else {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate();
                                                                }
                                                            }
                                                        </script>
                                                    </FilterTemplate>
                                                    <InsertItemTemplate>
                                                        <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="110px" MinDate="01-01-1990"
                                                            MaxDate="01-01-3000">
                                                            <DateInput ID="diDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey" AutoPostBack="false"
                                                                onkeyDown="return rdpTermDate_onkeyDown(this,event);">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:CustomValidator ID="cvTermDate" runat="server" ForeColor="Red" ControlToValidate="rdpTermDate"
                                                            Display="Dynamic" ErrorMessage="<br>Term Date should not <br>be less than Eff Date. "
                                                            ValidationGroup="vgFundAllocation" ClientValidationFunction="cvTermDate_ClientValidationFunction">
                                                        </asp:CustomValidator>
                                                    </InsertItemTemplate>
                                                    <EditItemTemplate>
                                                        <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="110px" MinDate="01-01-1990"
                                                            MaxDate="01-01-3000">
                                                            <DateInput ID="diDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey" AutoPostBack="false"
                                                                onkeyDown="return rdpTermDate_onkeyDown(this,event);">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lbltermDate" runat="server" SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="150px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="Adj" FilterControlAltText="Filter Adj column"
                                                    HeaderText="Adj ?" SortExpression="Adj" UniqueName="Adj" AutoPostBackOnFilter="false"
                                                    FilterControlWidth="130%">
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbAllocFlag" runat="server" Checked="true" TabIndex="4" onkeydown="return cbAllocFlag_onkeydown(this,event);" />
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbAllocFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                    </ItemTemplate>
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbAdjFlag" runat="server" Width="100%" OnClientSelectedIndexChanged="rcbAdjFlag_OnClientSelectedIndexChanged"
                                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                            ChangeTextOnKeyBoardNavigation="true" SelectedValue='<%#TryCast(Container,GridItem).OwnerTableView.GetColumn("Adj").CurrentFilterValue %>'>
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsballoc_adjust_flag" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbAdjFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("Adj", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("Adj", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="70px"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="FundAllocDelCmdClmn"
                                                    FilterControlAltText="Filter DelFundAlloc column">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <telerik:RadListBox ID="rlbFund" runat="server" Style="display: none;">
                                    </telerik:RadListBox>
                                </td>
                            </tr>
                        </table>
                        <table id="tblSelectRecord" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadWindow ID="rwSelectRecord" runat="server" Modal="true" VisibleStatusbar="false"
                                        Behaviors="Move, Close" AutoSizeBehaviors="Default" Title="Add Fund Allocation"
                                        Width="740px" KeepInScreenBounds="true" Opacity="100">
                                        <ContentTemplate>
                                            <table id="tblSelectCurrentRec" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 105px; padding-left: 10px;">
                                                        <asp:Label ID="lblAgenreprec" runat="server" Text="Agent Rep Recd%"></asp:Label>
                                                    </td>
                                                    <td style="width: 150px;">
                                                        <telerik:RadNumericTextBox ID="rntbAgenRepRec" runat="server" Font-Bold="false" Width="100px"
                                                            MaxLength="6" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            TabIndex="101" ClientEvents-OnBlur="rntbAgenRepRec_OnBlur">
                                                            <EnabledStyle HorizontalAlign="Right" />
                                                            <NumberFormat DecimalDigits="2" />
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblAgenreprecd" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </td>
                                                    <td style="width: 113px;">
                                                        <asp:Label ID="lblAgenrepcomm" runat="server" Text="Agent Rep Comm%">
                                                        </asp:Label>
                                                    </td>
                                                    <td style="width: 150px;">
                                                        <telerik:RadNumericTextBox ID="rntbAgenRepComm" runat="server" Font-Bold="false"
                                                            Width="100px" MaxLength="6" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            TabIndex="102" ClientEvents-OnBlur="rntbAgenRepComm_OnBlur">
                                                            <EnabledStyle HorizontalAlign="Right" />
                                                            <NumberFormat DecimalDigits="2" />
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblAgentComm" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </td>
                                                    <td style="width: 50px;">
                                                        <asp:Label ID="lblECSAmoun" runat="server" Text="ECS %">
                                                        </asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadNumericTextBox ID="rntECSAmount" runat="server" Font-Bold="false" Width="100px"
                                                            MaxLength="6" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right; vertical-align: top"
                                                            Value="0.00" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                            <NumberFormat DecimalDigits="2" />
                                                        </telerik:RadNumericTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top"></td>
                                                    <td valign="top">
                                                        <asp:RangeValidator ID="rvAgenRepRec" runat="server" MinimumValue="-999.99" MaximumValue="999.99"
                                                            ControlToValidate="rntbAgenRepRec" ValidationGroup="vgFundAllocationF4" ForeColor="Red"
                                                            Display="Dynamic" Type="Currency" Text="Must be in range -999.99 to 999.99"></asp:RangeValidator>
                                                        <asp:RequiredFieldValidator ID="rfvAgenreprecd" runat="server" ErrorMessage="Please enter Agent Recd%"
                                                            ControlToValidate="rntbAgenRepRec" Display="Dynamic" Style="vertical-align: top;"
                                                            Font-Size="11px" ForeColor="Red" ValidationGroup="vgFundAllocationF4"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top"></td>
                                                    <td valign="top">
                                                        <asp:RangeValidator ID="rvAgenRepComm" runat="server" MinimumValue="-999.99" MaximumValue="999.99"
                                                            ControlToValidate="rntbAgenRepComm" ValidationGroup="vgFundAllocationF4" ForeColor="Red"
                                                            Display="Dynamic" Type="Currency" Text="Must be in range -999.99 to 999.99"></asp:RangeValidator>
                                                        <asp:RequiredFieldValidator ID="rfvAgentComm" runat="server" ErrorMessage="Please enter Agent Comm%"
                                                            ControlToValidate="rntbAgenRepComm" Display="Dynamic" Style="vertical-align: top;"
                                                            Font-Size="11px" ForeColor="Red" ValidationGroup="vgFundAllocationF4"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top"></td>
                                                    <td valign="top">
                                                        <asp:RangeValidator ID="rvECSAmount" runat="server" MinimumValue="-999.99" MaximumValue="999.99"
                                                            ControlToValidate="rntECSAmount" ValidationGroup="vgFundAllocationF4" ForeColor="Red"
                                                            Display="Dynamic" Type="Currency" Text="Must be in range -999.99 to 999.99"></asp:RangeValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="padding-left: 10px;">
                                                        <asp:Label ID="lblrecipient" runat="server" Text="Recipient"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbRecipient" runat="server" Filter="StartsWith" EnableLoadOnDemand="true"
                                                            ChangeTextOnKeyBoardNavigation="true" Height="300px" Width="130px" DropDownWidth="500px"
                                                            HighlightTemplatedItems="true" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                            TabIndex="103" OnClientItemsRequesting="rcbRecipient_OnClientItemsRequesting"
                                                            OnClientItemsRequested="rcbCommFundAlloc_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbGLAcc_OnClientSelectedIndexChanged">
                                                            <WebServiceSettings Path="CommFundAllocation.aspx" Method="GetRecipientParties">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table id="tblhdrrecp" runat="server" width="470px">
                                                                    <tr>
                                                                        <td style="width: 170px">
                                                                            <asp:Label ID="lblPtyNum" runat="server" Text="Pty Num"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 300px">
                                                                            <asp:Label ID="lblname" runat="server" Text="Name"></asp:Label>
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
                                       
                                        <td align="left" valign="top" style="width: 150px; white-space: normal;">
                                            #= Attributes.name #
                                        </td>
                                    </tr>
                                </table>
                                                            </ClientItemTemplate>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblRecpName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblGl" runat="server" Text="GL Number"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbGLAcc" runat="server" Filter="StartsWith" EnableLoadOnDemand="true"
                                                            ChangeTextOnKeyBoardNavigation="true" Height="300px" Width="130px" DropDownWidth="500px"
                                                            HighlightTemplatedItems="true" DataTextField="COMM_GL_NUMBER" MarkFirstMatch="true"
                                                            DataValueField="COMM_ACC_ID" OnClientKeyPressing="OnClientKeyPressing" TabIndex="104"
                                                            OnClientItemsRequesting="rcbGLAcc_OnClientItemsRequesting" OnClientItemsRequested="rcbCommFundAlloc_OnClientItemsRequested"
                                                            OnClientSelectedIndexChanged="rcbGLAcc_OnClientSelectedIndexChanged">
                                                            <WebServiceSettings Path="CommFundAllocClient.aspx" Method="GetGLAccount">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="width: 170px">
                                                                            <asp:Label ID="lblGlAccountHdr" runat="server" Text="GL Number"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 300px">
                                                                            <asp:Label ID="lblGLDescpHdr" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" valign="top" style="width: 100px; ">
                                                                 #= Text #
                                                            </td>                                                           
                                                             <td align="left" valign="top" >
                                                                 #= Attributes.description #     
                                                            </td>
                                                        </tr>
                                                     </table>
                                                            </ClientItemTemplate>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblGLacct" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadDatePicker ID="rdpEfDate" runat="server" Width="100px">
                                                            <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                TabIndex="105" onkeydown="PreventBackSpaceTemp(this, event);">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblEfDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top"></td>
                                                    <td valign="top">
                                                        <asp:CustomValidator ID="cvRecipient" runat="server" ControlToValidate="rcbRecipient"
                                                            Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please select Recipient"
                                                            ValidationGroup="vgFundAllocationF4" Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvRecipient_ClientValidationFunction"></asp:CustomValidator>
                                                    </td>
                                                    <td valign="top"></td>
                                                    <td valign="top">
                                                        <asp:CustomValidator ID="cvGLAcc" runat="server" ControlToValidate="rcbGLAcc" Display="Dynamic"
                                                            ValidateEmptyText="true" ErrorMessage="Please select GL Acc." ValidationGroup="vgFundAllocationF4"
                                                            Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvGLAcc_ClientValidationFunction"></asp:CustomValidator>
                                                    </td>
                                                    <td valign="top"></td>
                                                    <td valign="top">
                                                        <asp:RequiredFieldValidator ID="rfvEfDate" runat="server" ControlToValidate="rdpEfDate"
                                                            ValidationGroup="vgFundAllocationF4" Display="Dynamic" ErrorMessage="Please enter Eff Date"
                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="padding-left: 10px;">
                                                        <asp:Label ID="lbltermDate" runat="server" Text="Term Date"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadDatePicker ID="rdpTermDat" runat="server" Width="100px">
                                                            <DateInput ID="ditrmdate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                TabIndex="106" onkeydown="PreventBackSpaceTemp(this, event);">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td style="width: 40px;">
                                                        <asp:Label ID="lblAdj" runat="server" Text="Adj?"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:CheckBox ID="cbAdjFlg" runat="server" TabIndex="107" />
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top"></td>
                                                    <td valign="top">
                                                        <asp:CompareValidator ID="cvTrmDate" runat="server" ControlToCompare="rdpEfDate"
                                                            ForeColor="Red" ControlToValidate="rdpTermDat" Display="Dynamic" ErrorMessage="Term Date should be greater than Eff Date "
                                                            Operator="GreaterThanEqual" Type="Date" ValidationGroup="vgFundAllocationF4"
                                                            Font-Size="11px">
                                                        </asp:CompareValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td colspan="6" align="center">
                                                        <telerik:RadButton ID="rbSaveRecord" runat="server" AutoPostBack="false" Text=" Save "
                                                            TabIndex="108" CausesValidation="true" ValidationGroup="vgFundAllocationF4" OnClientClicked="rbSaveRecord_OnClientClicked">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbCancelRecord" runat="server" Text="Cancel" CausesValidation="false"
                                                            AutoPostBack="false" OnClientClicked="rbCancelRecord_OnClientClicked" TabIndex="109">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ContentTemplate>
                                    </telerik:RadWindow>
                                </td>
                            </tr>
                        </table>
                        <asp:HiddenField ID="hfCommGroupID" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
