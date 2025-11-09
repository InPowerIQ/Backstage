<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupClientReportingLocations.aspx.vb" Inherits="Groups_SetupClientReportingLocations" %>


<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
     <style type="text/css">
        .rootNode {
            font-size: 13px;
            font-weight: bold;
        }
    </style>
</head>

<body>
    <form id="frmClientReportingLocation" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmSetupClientReportingLocation" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>


            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpClientReportingLocation" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <%-- <telerik:RadAjaxManager ID="ramtreeview" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="rtvPayReportingLocation">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tbltreeview" LoadingPanelID="ralpClientReportingLocation" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>--%>
            <style>
                #rwRepLocation_C_rcbRepLocBranchOf_DropDown .rcbScroll.rcbWidth {
                    height: 290.984px;
                }
            </style>
            <telerik:RadScriptBlock ID="rsbSetupClientReportingLocation" runat="server">
                <script lang="javascript" type="text/javascript">
                    var alertFlag = "YES";
                   <%-- function Test() {
                        setTimeout(Test123, 500);
                    }
                    function Test123() {
                        alert('Hi');
                        var treeView = $find("<%=rtvPayReportingLocation.ClientID%>")
                        if (treeView && treeView.get_allNodes()) {
                            //clearInterval(IsTreeViewLoaded);
                            var nodes = treeView.get_allNodes();
                            for (var i = 0; i < nodes.length; i++)
                              
                                    if (nodes[i]._hasChildren() == true) {
                                        var parentnode = nodes[i];
                                        
                                        parentnode.expand();
                                    }
                                
                        }


                    }--%>
                    function pageLoad() {

                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        if ($find("<%= rgReportingDepartment.ClientID%>") != null) {

                            if ($telerik.findElement($find("<%= rgReportingDepartment.ClientID %>").get_element(), "lnkRepLocShwFiltr").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgReportingDepartment.ClientID %>").get_element(), "lnkRepLocShwFiltr").click();
                            }
                        }
                    }

                    // Group Combobox starts
                    function rbViewAPInvioce_Click1() {
                       
                        var rcsvalue = $('#rcbGroupNum_Input').val();
                        if (rcsvalue == "") {
                            alert('Please Select Group');

                        }
                        else {

                            //alert("value avilable");
                            return true;
                        }
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("grpnum"));
                                sender.commitChanges();
                            }
                        }

                    }
                    function rcbGroup_OnClientKeyPressing(sender, args) {
                   
                    }

                    function rcbGroup_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["grpUniversity"] = "N";
                        args.get_context()["Corporate"] = "N";
                    }

                    function rcbGroup_OnClientSelectedIndexChanging(sender, args) {
                        if (args.get_item() != null) {
                            args.get_item().set_text(args.get_item().get_attributes().getAttribute("grpnum"));
                        }
                    }

                    function OnClientItemsRequested(sender, args) {

                        if (sender.get_items().get_count() != 0) {
                            if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                                var item = sender.findItemByValue(sender.get_value());
                                if (item != null) {
                                    //item.select();
                                }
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
                                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                        return false;
                                    }
                                }
                            }
                        }
                    }

                    function rcbGrp_OnClientSelectedIndexChanged(sender, args) {
                        $find("<%= rcbRepLocBranchOf.ClientID%>").set_value("");
                        $find("<%= rcbRepLocBranchOf.ClientID%>").clearSelection();
                        $find("<%= rcbRepLocBranchOf.ClientID%>").clearItems();
                        document.getElementById("<%= hfParentRepoLocId.ClientID %>").value = "";
                        document.getElementById("<%= hfSelectedGrpId.ClientID %>").value = sender.get_value();
                        document.getElementById("<%= hfGroups.ClientID %>").value = sender.get_text();
                        if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value > 0) {
                            BindRepLocGrid();
                        }
                        else {
                            BindEmptyClientReportingLocation();
                        }
                    }

                    function rcbGroup_OnClientDropDownClosed(sender, args) {
                        if ($find("<%= rcbGroupNum.ClientID%>").get_value() == "") {
                            $find("<%= rcbGroupNum.ClientID%>").set_value("");
                            $find("<%= rcbGroupNum.ClientID%>").clearSelection();
                            $find("<%= rcbGroupNum.ClientID%>").clearItems();
                            document.getElementById("<%= hfSelectedGrpId.ClientID %>").value = "";
                            BindEmptyClientReportingLocation();
                        }
                    }

                    function rcbGroupNum_OnClientDropDownOpening(sender, args) {
                        if ($find("<%= rcbGroupNum.ClientID%>").get_value() == "") {
                            $find("<%= rcbGroupNum.ClientID%>").set_value("");
                            $find("<%= rcbGroupNum.ClientID%>").clearSelection();
                            $find("<%= rcbGroupNum.ClientID%>").clearItems();
                            document.getElementById("<%= hfSelectedGrpId.ClientID %>").value = "";
                            BindEmptyClientReportingLocation();
                        }
                    }


                    //ReportingDepartment Grid binding Starts

                    function BindEmptyClientReportingLocation() {

                        var rgReportingDepartment = $find("<%= rgReportingDepartment.ClientID%>").get_masterTableView();
                        rgReportingDepartment.clearSelectedItems();
                        rgReportingDepartment.set_virtualItemCount(0);
                        rgReportingDepartment.set_dataSource(new Array());
                        rgReportingDepartment.dataBind();
                        return false;
                    }

                    function rgReportingDepartment_OnGridCreated(sender, args) {
                        var browserWinHeight;
                        if (typeof (window.innerWidth) == 'number') {
                            browserWinHeight = window.innerHeight;
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;
                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;
                        }
                        if (sender.get_id() == "rgReportingDepartment") {
                            if ($find("<%= rgReportingDepartment.ClientID %>") != null) {
                                var rgReportingDepartment = $find("<%= rgReportingDepartment.ClientID %>");
                                var scrollArea = rgReportingDepartment.GridDataDiv;
                                var provdecidedHt = browserWinHeight - 450;
                                if (scrollArea != null) {
                                    var dataHeight = rgReportingDepartment.get_masterTableView().get_element().clientHeight;
                                    if (provdecidedHt > dataHeight) {
                                        scrollArea.style.height = dataHeight + 17 + "px";
                                        rgReportingDepartment.GridHeaderDiv.style.marginRight = "0px";
                                        rgReportingDepartment.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        scrollArea.style.height = provdecidedHt + "px";
                                        rgReportingDepartment.GridHeaderDiv.style.marginRight = "17px";
                                        rgReportingDepartment.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                }
                            }
                        }
                    }

                    function lnkRepLocShwFiltr_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            if ($find("<%= rcbGroupNum.ClientID%>").get_value() == "") {
                                alert("Please select a Group");
                                return false;
                            }
                            else {
                                $find("<%= rgReportingDepartment.ClientID%>").get_masterTableView().showFilterItem();
                                sender.innerHTML = "Hide Filter";
                                $telerik.findElement($find("<%= rgReportingDepartment.ClientID%>").get_element(), "lnkRepLocClrFiltr").style.display = "";
                            }
                        }
                        else {
                            $find("<%= rgReportingDepartment.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgReportingDepartment.ClientID%>").get_element(), "lnkRepLocClrFiltr").style.display = "none";
                            clearFilterReportingLocation();
                        }
                        return false;
                    }

                    function lnkRepLocClrFiltr_OnClientClick() {
                        clearFilterReportingLocation();
                        return false;
                    }

                    function clearFilterReportingLocation() {

                        var rgReportingDepartment = $find("<%= rgReportingDepartment.ClientID %>");
                        var filterRow = $telerik.$(rgReportingDepartment.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "rep_loc_code").value = "";
                        $telerik.findElement(filterRow[0], "description").value = "";
                        $telerik.findElement(filterRow[0], "parent_rep_loc_code").value = "";
                        rgReportingDepartment.get_masterTableView().get_filterExpressions().clear();
                        BindRepLocGrid();
                        return false;
                    }

                    function imgRefresh_OnClientClick() {
                        if ($find("<%= rcbGroupNum.ClientID%>").get_value() == "") {
                            alert("Please select a Group");
                        }
                        else {
                            BindRepLocGrid();
                        }
                        return false;
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                        else {
                            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                                if (sender.get_text() != "" && sender.get_value() == "") {
                                    sender.requestItems("", true);
                                }
                            }
                        }
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                            args.set_cancel(true);
                        }
                    }

                    function CheckBox_OnKeyDown(sender, args) {
                        return !((args.keyCode == 10) || (args.keyCode == 13) || (args.keyCode == 8));
                    }


                    function BindRepLocGrid() {
                        $find("<%= ralpClientReportingLocation.ClientID%>").show("<%= tblSetupClientReportingLocation.ClientID%>");
                        var masterTableView = $find("<%= rgReportingDepartment.ClientID %>").get_masterTableView();
                        PageMethods.GetRepLocSel(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetRepLocSuccess, GetRepLocFailure);
                        return false;
                    }

                    function GetRepLocSuccess(result) {

                        var rgReportingDepartment = $find("<%= rgReportingDepartment.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgReportingDepartment.clearSelectedItems();
                                rgReportingDepartment.set_virtualItemCount(result[0].RowCount);
                                rgReportingDepartment.set_dataSource(result);
                                rgReportingDepartment.dataBind();
                            }
                            else {
                                BindEmptyClientReportingLocation();
                                $find("<%= ralpClientReportingLocation.ClientID%>").hide("<%= tblSetupClientReportingLocation.ClientID%>");
                            }
                        }
                        else {
                            BindEmptyClientReportingLocation();
                            $find("<%= ralpClientReportingLocation.ClientID%>").hide("<%= tblSetupClientReportingLocation.ClientID%>");

                        }
                        rgReportingDepartment_OnGridCreated($find("<%= rgReportingDepartment.ClientID %>"), '');
                        $find("<%= ralpClientReportingLocation.ClientID%>").hide("<%= tblSetupClientReportingLocation.ClientID%>");
                        return false;
                    }

                    function GetRepLocFailure(result) {
                        BindEmptyClientReportingLocation();
                        $find("<%= ralpClientReportingLocation.ClientID %>").hide("<%= tblSetupClientReportingLocation.ClientID%>");
                        currentUpdatedControl = "";
                        alert(result.get_message());
                        return false;
                    }
                    //ReportingDepartment Grid binding Ends

                    //Manage ReportingDepartment functionality starts

                    function imgAddRepLocRecord_OnClientClick(sender, args) {
                        if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value == 0) {
                            alert("Please select a Group");
                            return false;
                        }
                        $find("<%=rtbRepDepartment.ClientID %>").set_value("");
                        $find("<%=rtbRepLocDescription.ClientID %>").set_value("");
                        $find("<%= rcbRepLocBranchOf.ClientID%>").set_value("");
                        $find("<%= rcbRepLocBranchOf.ClientID %>").clearSelection();
                        document.getElementById("<%= hfParentRepoLocId.ClientID %>").value = "";
                        ValidatorEnable(document.getElementById("<%= rfvDepartment.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvRepLocDescription.ClientID %>"), false);
                        var GrpNum = document.getElementById("<%= hfGroups.ClientID %>").value;
                        $find("<%= rwRepLocation.ClientID %>").set_title("Add Department - " + GrpNum);
                        $find("<%= rwRepLocation.ClientID %>").show();
                        return false;
                    }

                    function rgReportingDepartment_OnRowDataBound(sender, args) {

                        var flagColor = args.get_dataItem()["client_dept_flag_color"];

                        if (flagColor == "N") {
                            $('#' + args.get_item()._element.id).find("td:nth-child(4)").css("color", "red");

                        } else {
                            $('#' + args.get_item()._element.id).find("td:nth-child(4)").css("color", "Black");
                        }


                        <%--if (flagColor == "N") {

                            var rgReportingDepartment = $find("<%= rgReportingDepartment.ClientID %>").get_masterTableView();
                            //console.log(rgReportingDepartment);
                            
                            if (rgReportingDepartment._dataItems[rgReportingDepartment._dataItems.length - 1]._dataItem.client_dept_flag_color == "N") {
                                $('#' + args.get_item()._element.id).find("td:nth-child(4)").css("color", "red");                               
                            }
                            // $("'#"+args.get_item()._element.id+"'").find("td:nth-child(4)").css("background-color", "yellow");
                            //$("'#" + rgReportingDepartment._data.UniqueID +"'").find("td:nth-child(4)").css("background-color", "yellow");                           
                            //$("#rgReportingDepartment_GridData table tbody tr td:nth-child(4)")
                        }--%>



                    }

                    function rgReportingDepartment_OnCommand(sender, args) {
                        args.set_cancel(true);
                        var editedIndex = args.get_commandArgument();
                        ValidatorEnable(document.getElementById("<%= rfvDepartment.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvRepLocDescription.ClientID %>"), false);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindRepLocGrid();
                            args.set_cancel(true);
                        }
                        else if (args.get_commandName() == "Edit") {
                            $find("<%= rcbRepLocBranchOf.ClientID%>").set_value("");
                            $find("<%= rcbRepLocBranchOf.ClientID%>").clearSelection();
                            $find("<%= rcbRepLocBranchOf.ClientID%>").clearItems();
                            document.getElementById("<%=hfParentRepoLocId.ClientID %>").value = "";

                            document.getElementById("<%= hfRepLocId.ClientID %>").value = $find("rgReportingDepartment").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["rep_loc_id"];
                                var replocid = $find("rgReportingDepartment").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["rep_loc_id"];
                                var department = $find("rgReportingDepartment").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["rep_loc_code"];
                                var description = $find("rgReportingDepartment").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["description"];
                            var branchof = $find("rgReportingDepartment").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["parent_rep_loc_code"];
                            document.getElementById("<%=hfParentRepoLocId.ClientID %>").value = $find("rgReportingDepartment").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["parent_rep_loc_id"];
                                var GrpNum = document.getElementById("<%= hfGroups.ClientID %>").value;

                                $find("<%= rtbRepDepartment.ClientID %>").set_value(department);
                                $find("<%= rtbRepLocDescription.ClientID %>").set_value(description);
                                if (branchof != null) {
                                    $find("<%= rcbRepLocBranchOf.ClientID %>").set_text(branchof);
                            }
                            else {
                                $find("<%= rcbRepLocBranchOf.ClientID %>").set_text("");
                                }
                                $find("<%= rwRepLocation.ClientID %>").set_title("Edit Department - " + GrpNum);
                                $find("<%= rwRepLocation.ClientID %>").show();
                            }
                            else if (args.get_commandName() == "Delete") {
                                var replocid = $find("rgReportingDepartment").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["rep_loc_id"];
                                var loccode = $find("rgReportingDepartment").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["rep_loc_code"];
                                if (confirm("Are you sure you want to delete the Reporting Department - " + loccode + "?")) {
                                    $find("<%= ralpClientReportingLocation.ClientID%>").hide("<%= tblSetupClientReportingLocation.ClientID%>");
                                mode = "DELETE";
                                PageMethods.MngReportingLocaiton(mode, "", "", "", "", replocid, MngReportingLocaitoneSuccess, MngReportingLocaitoneFailure);
                                args.set_cancel(true);
                            }
                        }
                    }

                    //Branchof Combobox functionality starts

                    function rcbRepLocBranchOf_OnClientItemsRequesting(sender, args) {
                        args.get_context()["BillFlag"] = "N";
                        args.get_context()["GrpID"] = document.getElementById("<%= hfSelectedGrpId.ClientID %>").value;
                        args.get_context()["Department"] = $find("<%= rtbRepDepartment.ClientID%>").get_value().trim();
                        args.get_context()["matchStr"] = sender.get_text().toLocaleUpperCase().trim();
                    }

                    function rcbRepLocBranchOf_OnClientDropDownOpening(sender, args) {
                        sender.requestItems(true);
                    }

                    function rcbRepLocBranchOf_OnClientDropDownClosed() {
                        if ($find("<%= rcbRepLocBranchOf.ClientID%>").get_value() == "") {
                            $find("<%= rcbRepLocBranchOf.ClientID%>").set_value("");
                            $find("<%= rcbRepLocBranchOf.ClientID%>").clearSelection();
                            $find("<%= rcbRepLocBranchOf.ClientID%>").clearItems();
                            document.getElementById("<%= hfParentRepoLocId.ClientID %>").value = "";
                        }
                    }

                    function rcbRepLocBranchOf_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            document.getElementById("<%=hfParentRepoLocId.ClientID %>").value = sender.get_selectedItem().get_value();
                            sender.set_value(sender.get_selectedItem().get_value());
                        }
                        else {
                            document.getElementById("<%=hfParentRepoLocId.ClientID %>").value = "";
                        }
                    }

                    function rbtnReplocSave_OnClientClicked(sender, args) {
                        var rtbDepartment = $find("<%= rtbRepDepartment.ClientID%>").get_value().toLocaleUpperCase().trim();
                        var rtbDescription = $find("<%= rtbRepLocDescription.ClientID%>").get_value().toLocaleUpperCase().trim();
                        var parentreplocid = document.getElementById("<%=hfParentRepoLocId.ClientID %>").value;
                        var branchof = $find("<%= rcbRepLocBranchOf.ClientID%>").get_text();
                        var grpid = document.getElementById("<%= hfSelectedGrpId.ClientID %>").value;
                        var replocid = document.getElementById("<%= hfRepLocId.ClientID %>").value;
                        //var billflag = "N";
                        //var cobra = "N";
                        //var portal = "Y";
                        //var adjdetails = "N";
                        //var summary = "N";
                        //var ratebreak = "N";
                        //var censusbreal = "N";
                        //var clidepflag = "Y";
                        if (rtbDepartment == branchof) {
                            alert("Department should not be the same as Branch of");
                            return false;
                        }
                        ValidatorEnable(document.getElementById("<%= rfvDepartment.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvRepLocDescription.ClientID %>"), true);
                        if (!Page_ClientValidate("vgReportLocation")) {
                            args.set_cancel(true);
                        }
                        else {

                            $find("<%= ralpClientReportingLocation.ClientID%>").hide("<%= tblSetupClientReportingLocation.ClientID%>");
                            if (replocid == "") {
                                var mode = "INSERT";
                            }
                            else {
                                var mode = "UPDATE";
                            }
                            /*PageMethods.MngReportingLocaiton(mode, rtbDepartment, rtbDescription, billflag, cobra, portal, adjdetails, summary, ratebreak, censusbreal, parentreplocid, grpid, clidepflag, replocid, MngReportingLocaitoneSuccess, MngReportingLocaitoneFailure);*/
                            PageMethods.MngReportingLocaiton(mode, rtbDepartment, rtbDescription, parentreplocid, grpid, replocid, MngReportingLocaitoneSuccess, MngReportingLocaitoneFailure);
                        }
                        return false;
                    }

                    function MngReportingLocaitoneSuccess(result) {
                        $find("<%= ralpClientReportingLocation.ClientID%>").hide("<%= tblSetupClientReportingLocation.ClientID%>");
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfRepLocation.ClientID%>").value = result.split("|")[1];
                                $find("<%= rwRepLocation.ClientID%>").close();
                                document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                            BindRepLocGrid();
                        }
                        else {
                            alert(result);
                        }
                        return false;
                    }

                    function MngReportingLocaitoneFailure(result) {
                        $find("<%= ralpClientReportingLocation.ClientID%>").hide("<%= tblSetupClientReportingLocation.ClientID%>");
                        alert(result.get_message());
                        return false;
                    }

                    function rbtnReplocCancel_OnClientClicked(sender, args) {
                        $find("<%=rtbRepDepartment.ClientID %>").set_value("");
                        $find("<%=rtbRepLocDescription.ClientID %>").set_value("");
                        $find("<%= rcbRepLocBranchOf.ClientID%>").set_value("");
                        document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                        $find("<%= rcbRepLocBranchOf.ClientID %>").clearSelection();
                        $find("<%= rcbRepLocBranchOf.ClientID %>").hideDropDown();
                        ValidatorEnable(document.getElementById("<%= rfvDepartment.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvRepLocDescription.ClientID %>"), false);
                        $find("<%= rwRepLocation.ClientID %>").close();
                    }

                    function rwRepLocation_OnClientClose(sender, args) {
                        $find("<%=rtbRepDepartment.ClientID %>").set_value("");
                        $find("<%=rtbRepLocDescription.ClientID %>").set_value("");
                        $find("<%= rcbRepLocBranchOf.ClientID%>").set_value("");
                        $find("<%= rcbRepLocBranchOf.ClientID %>").clearSelection();
                        document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                        $find("<%= rcbRepLocBranchOf.ClientID %>").hideDropDown();
                        ValidatorEnable(document.getElementById("<%= rfvDepartment.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvRepLocDescription.ClientID %>"), false);
                        $find("<%= rwRepLocation.ClientID %>").close();
                    }

                    function rbPreview_OnClientClicked(sender, args) {
                        if ($find("<%= rcbGroupNum.ClientID%>").get_value() == "")
                        {
                            alert("Please select a Group");
                            return false;
                        }
                        var grpId = document.getElementById('<%= hfSelectedGrpId.ClientID %>').value; // Assuming hfSelectedGrpId is the ID of your hidden field
                        PageMethods.GetReportingLocations(grpId, onGetReportingLocationsSuccess, onGetReportingLocationsFailure);
                    }

                    <%--function onGetDataSuccess(dataList) {
                                             
                        var treeView = $find("<%= rtvRepLocTree.ClientID %>");
                        treeView.get_nodes().clear();
                        for (var i = 0; i < dataList.length; i++)
                        {
                            var node = new Telerik.Web.UI.RadTreeNode();
                            node.set_text(dataList[i].description);                         
                            // Set other properties of the node as needed                        
                            treeView.get_nodes().add(node);
                        }
                        
                        $find("<%= rwClientReportingLocation.ClientID %>").show();
                    }--%>

                    function onGetReportingLocationsSuccess(dataList)
                    {
                        var treeView = $find("<%= rtvRepLocTree.ClientID %>");
                        treeView.get_nodes().clear();                      
                        var nodeDictionary = {};                     
                        for (var i = 0; i < dataList.length; i++) {
                            var currentNode = new Telerik.Web.UI.RadTreeNode();
                            currentNode.set_text(dataList[i].description);                          
                            nodeDictionary[dataList[i].rep_loc_id] = currentNode;
                        }
                        for (var i = 0; i < dataList.length; i++) {
                            var currentNode = nodeDictionary[dataList[i].rep_loc_id];
                            var parentID = dataList[i].parent_rep_loc_id;

                            if (parentID && nodeDictionary[parentID]) {
                                var parentNode = nodeDictionary[parentID];
                                parentNode.get_nodes().add(currentNode);
                                parentNode.expand();
                            } else {
                                treeView.get_nodes().add(currentNode); 
                            }
                        }
                        $find("<%= rwClientReportingLocation.ClientID %>").show();
                        return false;
                    }
                    function onGetReportingLocationsFailure(dataList) {
                        alert(dataList.get_message());
                        return false;
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblSetupClientReportingLocation" runat="server" width="100%">
                <tr>
                    <td>
                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num:"></asp:Label>
                        <telerik:RadComboBox ID="rcbGroupNum" runat="server" Width="200px" OnClientKeyPressing="rcbGroup_OnClientKeyPressing"
                            OnClientSelectedIndexChanging="rcbGroup_OnClientSelectedIndexChanging" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                            OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" OnClientDropDownOpening="rcbGroupNum_OnClientDropDownOpening"
                            OnClientItemsRequested="OnClientItemsRequested" EnableTextSelection="true" TabIndex="1" OnClientSelectedIndexChanged="rcbGrp_OnClientSelectedIndexChanged"
                            AutoPostBack="false" EnableLoadOnDemand="true" HighlightTemplatedItems="true" MarkFirstMatch="true" DropDownWidth="400px"
                            Filter="StartsWith">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 100px;">
                                            <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                        </td>
                                        <td align="left">
                                            <asp:Label ID="lblGroupName" runat="server" Text="Name">
                                            </asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                                    <table >
                                    <tr>
                                        <td align="left" style="width: 80px;">
                                            #= Text #
                                        </td>
                                        <td align="left"  >
                                            #= Attributes.name #     
                                        </td>
                                    </tr>
                                </table>
                            </ClientItemTemplate>
                            <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                        <asp:Label ID="lblGroupMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <telerik:RadButton ID="rbPreview" runat="server" Text="Preview"  OnClientClicked="rbPreview_OnClientClicked" AutoPostBack="false">
                        </telerik:RadButton>
                    </td>
                    <td></td>
                </tr>
                <tr>
                    <td></td>
                </tr>
                <tr>
                    <td>
                        <table id="tblReportingLocation" runat="server" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgReportingDepartment" runat="server" AutoGenerateColumns="false" AllowPaging="true" AllowSorting="true"
                                        AllowFilteringByColumn="true" HeaderStyle-Font-Bold="true" Width="98%" ShowStatusBar="false" PageSize="10" GridLines="None">
                                        <PagerStyle AlwaysVisible="true" />
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <ClientEvents OnGridCreated="rgReportingDepartment_OnGridCreated" OnCommand="rgReportingDepartment_OnCommand" OnRowDataBound="rgReportingDepartment_OnRowDataBound" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowSorting="true" AllowMultiColumnSorting="true" AllowFilteringByColumn="true"
                                            ClientDataKeyNames="client_dept_flag_color">
                                            <NoRecordsTemplate>
                                                <div style="text-align: center">
                                                    No records to display
                                                </div>
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblMenuDetails" runat="server" width="100%">
                                                    <tr>
                                                        <td style="white-space: nowrap; width: 20px; vertical-align: text-top">
                                                            <asp:ImageButton ID="imgAddReportingLocation" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                OnClientClick=" return imgAddRepLocRecord_OnClientClick(this);" ToolTip="Add Department" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddRepLocRecord_OnClientClick(this);"
                                                                Text="Add Payroll Department" SkinID="NoBold"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                            <asp:LinkButton ID="lnkRepLocClrFiltr" runat="server" Text="Clear Filter"
                                                                OnClientClick="return lnkRepLocClrFiltr_OnClientClick(this)"
                                                                CommandName="ClearFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 58px; vertical-align: top">
                                                            <asp:LinkButton ID="lnkRepLocShwFiltr" runat="server" Text="Hide Filter"
                                                                OnClientClick="return lnkRepLocShwFiltr_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefresh_OnClientClick (this)" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30px"
                                                        Wrap="false" />
                                                    <ItemStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30px"
                                                        Wrap="false" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridBoundColumn DataField="rep_loc_code" SortExpression="rep_loc_code"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                    UniqueName="rep_loc_code" HeaderText="Department">
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="description" SortExpression="description"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                    UniqueName="description" HeaderText="Description">
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="parent_rep_loc_code" SortExpression="parent_rep_loc_code"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                    UniqueName="parent_rep_loc_code" HeaderText="Branch of">
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" UniqueName="Delete" CommandName="Delete">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                </telerik:GridButtonColumn>
                                                
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                        <asp:HiddenField ID="hfSelectedGrpId" runat="server" />
                    </td>
                </tr>
            </table>
            <table id="tblRepLocWind" runat="server" width="100%" style="display: none;">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwRepLocation" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move, Close" Width="450px" Height="275px" OnClientClose="rwRepLocation_OnClientClose" Style="justify-content: center; display: flex">
                            <ContentTemplate>
                                <table width="100%" style="padding-left: 1%; margin-top: 2%;">
                                    <tr>
                                        <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%; padding-left: 10%">
                                            <asp:Label ID="lblRepLocation" runat="server" Text="Department:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                            <telerik:RadTextBox ID="rtbRepDepartment" runat="server" TabIndex="1" Style="text-transform: uppercase"
                                                MaxLength="10" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManDepartment" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvDepartment" runat="server" ControlToValidate="rtbRepDepartment"
                                                Display="Dynamic" ErrorMessage="Please enter Department" ForeColor="Red" ValidationGroup="vgReportLocation"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%; padding-left: 10%">
                                            <asp:Label ID="lblRepLocDescription" runat="server" Text="Description:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                            <telerik:RadTextBox ID="rtbRepLocDescription" runat="server" TabIndex="2" Style="text-transform: uppercase"
                                                MaxLength="60" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManRepLocDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvRepLocDescription" runat="server" ControlToValidate="rtbRepLocDescription"
                                                Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgReportLocation"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%; padding-left: 10%">
                                            <asp:Label ID="lblBranchOf" runat="server" Text="Branch Of:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                            <telerik:RadComboBox ID="rcbRepLocBranchOf" runat="server" MarkFirstMatch="true" Style="overflow: auto!important"
                                                Filter="Contains" TabIndex="4" Width="60%" OnClientKeyPressing="OnClientKeyPressing"
                                                HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" DataValueField="rep_loc_id"
                                                DataTextField="rep_loc_code" OnClientItemsRequested="OnClientItemsRequested"
                                                OnClientDropDownOpening="rcbRepLocBranchOf_OnClientDropDownOpening" OnClientDropDownClosed="rcbRepLocBranchOf_OnClientDropDownClosed"
                                                OnClientItemsRequesting="rcbRepLocBranchOf_OnClientItemsRequesting" DropDownWidth="200px"
                                                EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbRepLocBranchOf_OnClientSelectedIndexChanged">
                                                <WebServiceSettings Path="SetupClientReportingLocations.aspx" Method="GetRepLocBranchOf">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                                <asp:Label ID="lblRepLocBranchof" runat="server" Text="Location">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                            <table >
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                               #= Text #
                                                            </td> 
                                                        </tr>
                                                    </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                </table>
                                <table width="70%" style="margin-left: 13%; margin-top: 2%">
                                    <tr align="center">
                                        <td colspan="4" align="center" valign="top">
                                            <telerik:RadButton ID="rbtnReplocSave" runat="server" Text="Save" TabIndex="16" ValidationGroup="vgReportLocation"
                                                Width="100px" AutoPostBack="false" OnClientClicked="rbtnReplocSave_OnClientClicked">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbtnReplocCancel" runat="server" TabIndex="17" Text="Cancel"
                                                Width="100px" OnClientClicked="rbtnReplocCancel_OnClientClicked" AutoPostBack="false"
                                                CausesValidation="false">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                        <asp:HiddenField ID="hfGroups" runat="server" />
                        <asp:HiddenField ID="hfRepLocation" runat="server" />
                        <asp:HiddenField ID="hfParentRepoLocId" runat="server" Value="" />
                        <asp:HiddenField ID="hfRepLocId" runat="server" />
                    </td>
                </tr>
                <br />
                <tr>
                    <td>
                       
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwClientReportingLocation" runat="server" Modal="true" VisibleStatusbar="false"
                Behaviors="Move, Close" Width="450px" Height="600px" Style="justify-content: center; display: flex">
                <ContentTemplate>
                    <%-- <telerik:RadTreeView RenderMode="Lightweight" ID="RadTreeView1" runat="server" Width="300px" Height="350px">
                        <DataBindings>
                            <telerik:RadTreeNodeBinding Expanded="True"></telerik:RadTreeNodeBinding>
                        </DataBindings>
                    </telerik:RadTreeView>--%>
                    <%-- <table id="tbltreeview" runat="server">
                        <tr>
                            <td align="left" valign="top" width="200px">--%>
                  <%--  <telerik:RadTreeView ID="rtvPayReportingLocation" runat="server"
                        ShowLineImages="true">
                    </telerik:RadTreeView>--%>
                    <%-- </td>
                        </tr>
                    </table>--%>
                    <telerik:RadTreeView RenderMode="Lightweight" runat="server" ID="rtvRepLocTree" 
                        DataFieldID="rep_loc_id" DataTextField="description" DataFieldParentID="parent_rep_loc_id" CheckBoxes="false" >
                        <DataBindings>
    <telerik:RadTreeNodeBinding TextField="description"></telerik:RadTreeNodeBinding>
    <telerik:RadTreeNodeBinding Depth="0" Checkable="false" TextField="description" Expanded="true"
        CssClass="rootNode"></telerik:RadTreeNodeBinding>
</DataBindings>
                                         </telerik:RadTreeView>                   
                </ContentTemplate>
            </telerik:RadWindow>
        </div>
    </form>
</body>
</html>







