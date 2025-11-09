<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EmployeePayrollInfo.aspx.vb"
    Inherits="Payroll_PayrollEmployeeInfo" %>

<%@ Register Src="~/Tools/Payroll/ucPayPartySearch.ascx" TagName="ucPayPartySearch"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmEmpPayrollInfo" runat="server">
        <telerik:RadScriptManager ID="rsmEmpPayrollInfo" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <div>
            <telerik:RadScriptBlock ID="rsbEmpPayrollinfo" runat="server">
                <script language="javascript" type="text/javascript">
                    var AllowRowSelect = "Y";
                    var AllowRowSelectRep = "N";
                    var SelectedIndex;
                    alertFlag = "YES"
                    var browserWinHeight = "";
                    var predecessorWagesXML;
                    var batchEditFlag = "NO";


                    function imgSave_OnClientClick(sender, args) {
                        if (!Page_ClientValidate("valEmployee")) {
                            args.set_cancel(true);
                        }
                        if (batchEditFlag == "Yes") {
                            if ($find("rgProdecessorWage").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("rgProdecessorWage").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgProdecessorWage.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgProdecessorWage.ClientID %>").get_masterTableView())) == true) {
                                    alert("Please save or cancel changes.");
                                    args.set_cancel(true);
                                }
                            }
                        }
                    }

                    function rbETDel_OnClientClicking(sender, args) {
                        if (!confirm("Are you sure you want to delete this Employee?") == true) {
                            args.set_cancel(true);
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


                    function rdpTerminationDate_OnValueChanged(sender, args) {
                        if (sender.get_selectedDate() != null) {
                            var rdpHireDate = $find(sender.get_id().replace("rdpTerminationDate", "rdpHireDate")).get_selectedDate();
                            if (rdpHireDate != null) {
                                if (new Date(sender.get_selectedDate()) < new Date(rdpHireDate)) {
                                    if (!confirm("Are you sure you want to enter Termination Date prior to Hire Date?")) {
                                        sender.clear();
                                    }
                                }
                            }
                        }
                    }


                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        $('.CheckSaveChanges').attr("onclick", "return CheckSaveChanges_onclick(this)");
                        var tabStrip = $find("<%= rtsEmpPayroll.ClientID %>");
                        if (tabStrip != null) {
                            if (tabStrip.get_selectedTab().get_text() == "State/ Local") {
                                rgState_OnGridCreated($find("<%= rgState.ClientID %>"), '');
                            }
                            if (tabStrip.get_selectedTab().get_text() == "Predecessor Wages") {
                                var rgProdecessorWage = $find("<%= rgProdecessorWage.ClientID %>");
                                rgProdecessorWage.get_masterTableView().hideFilterItem();
                                $telerik.findElement(rgProdecessorWage.get_element(), "lnkPreWageClearFilter").style.display = "none";
                                BindPredecessorWages();
                                batchEditFlag = "Yes";
                            }
                            if (tabStrip.get_selectedTab().get_text() != "Predecessor Wages") {
                                batchEditFlag = "NO";
                            }
                        }
                    }


                    function ComboBoxClear_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            sender.clearSelection();
                            //                        sender.set_text("");
                            //                        sender.set_value("");
                        }
                    }

                    function CheckSaveChanges_onclick(sender) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                            alert("Please save or cancel the Changes");
                            return false;
                        }
                        if (batchEditFlag == "Yes") {
                            if ($find("rgProdecessorWage").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("rgProdecessorWage").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgProdecessorWage.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgProdecessorWage.ClientID %>").get_masterTableView())) == true) {
                                    alert("Please save or cancel changes.");
                                    return false;
                                }
                            }
                        }
                    }

                    function TelerikCheckSaveChanges(sender, args) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }


                    function rdpEffDate_OnDateSelected(sender, args) {
                        if (sender.get_dateInput().get_selectedDate() != null) {
                            document.getElementById("<%= hfLeaveEffDate.ClientID%>").value = sender.get_dateInput().get_selectedDate().format("MM-01-yyyy");
                        }
                    }


                    function EmpPayrollInfobrowserWinHeight() {
                        browserWinHeight = document.body.clientHeight;
                        if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                            //Non-IE                  
                            browserWinHeight = window.innerHeight;
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            //IE 6+ in 'standards compliant mode'                   
                            browserWinHeight = document.documentElement.clientHeight;
                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            //IE 4 compatible                  
                            browserWinHeight = document.body.clientHeight;
                        }
                    }


                    function rgGroupInsured_OnGridCreated(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (52 > dataHeight)
                            scrollArea.style.height = dataHeight + 5 + "px";
                        else
                            scrollArea.style.height = 52 + "px";
                    }

                    function rgAddress_OnGridCreated(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (52 > dataHeight)
                            scrollArea.style.height = dataHeight + 5 + "px";
                        else
                            scrollArea.style.height = 52 + "px";
                    }


                    function rgGroupInsured_OnCommand(sender, args) {
                        if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                            if (!Page_ClientValidate("vgGroupInsured")) {
                                args.set_cancel(true);
                            }
                        }
                        else if (args.get_commandName() == "Edit" || args.get_commandName() == "InitInsert" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                            if (args.get_commandName() == "Edit") {
                                document.getElementById("<%= hfGrpRepLocID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("GRP_ID");
                                document.getElementById("<%= hfPayRepLocID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PAY_REP_LOC_ID");
                            }
                            if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                                alert("Please save or cancel the Changes");
                                args.set_cancel(true);
                            }
                            if (batchEditFlag == "Yes") {
                                if ($find("rgProdecessorWage").get_masterTableView().get_dataItems().length != 0) {
                                    if (($find("rgProdecessorWage").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgProdecessorWage.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgProdecessorWage.ClientID %>").get_masterTableView())) == true) {
                                        alert("Please save or cancel Changes.");
                                        args.set_cancel(true);
                                    }
                                }
                            }
                        }
                    }

                    function rddtPayReportingLocation_OnClientDropDownOpened(sender, args) {
                        AllowRowSelectRep = "Y";
                            setInterval(function () {
                                $("[id$='rddtPayReportingLocation_EmbeddedTree']").find(".rtPlus").closest("li").find(".rtChk:first").css("display", "none");
                                $("[id$='rddtPayReportingLocation_EmbeddedTree']").find('.rtMinus').closest('li').find('.rtChk:first').css('display', 'none');
                            }, 200);
                    }
                    function rddtPayReportingLocation_OnClientDropDownClosed(sender, args) {
                        triggerValidation();
                    }
                    function rddtPayReportingLocation_OnClientDropDownOpening(sender, args) {
                        var GrpID = document.getElementById("<%= hfGrpRepLocID.ClientID%>").value;
                        document.getElementById("<%= hfReportingLocationID.ClientID%>").value = sender.get_id();
                        if (GrpID != "") {
                            PageMethods.GetPayReportingLocation(GrpID, GetPayReportingLocationSuccess);
                        }
                        else {
                            alert("Please Select Group");
                        }
                    }
                    function triggerValidation() {
                        Page_ClientValidate();
                    }
                    function validatePage(sender, args) {
                        var rddtPayReportingLocation = sender.id.replace("cvPayReportingLocation", "rddtPayReportingLocation");
                        var dropDownTree = $find(rddtPayReportingLocation);
 
                        if (dropDownTree.get_entries().get_count() == 0 && (dropDownTree.get_defaultMessage() == "" || dropDownTree.get_defaultMessage() == "SELECT")) {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }
                    function rddtPayReportingLocation_OnClientLoad(sender, args) {
                       var GrpID = document.getElementById("<%= hfGrpRepLocID.ClientID%>").value;
                        document.getElementById("<%= hfReportingLocationID.ClientID%>").value = sender.get_id();
                        if (GrpID != "") {
                            PageMethods.GetPayReportingLocation(GrpID, GetPayReportingLocationSuccess);
                        }
                    }

                    function GetPayReportingLocationSuccess(result) {
                        var reportingLocationID = document.getElementById("<%= hfReportingLocationID.ClientID%>").value;
                        var tree = $find(reportingLocationID).get_embeddedTree();
                        tree.trackChanges();
                        tree.get_nodes().clear();

                        var nodes = result;
                        if (nodes.length == 1) {
                            var node = new Telerik.Web.UI.RadTreeNode();
                            node.set_defaultMessage(nodes.description);
                            node.set_value(nodes.pay_rep_loc_id);
                        }
                        else {
                            for (var i = 0; i < nodes.length; i++) {
                                var node = new Telerik.Web.UI.RadTreeNode();
                                node.set_text(nodes[i].description);
                                node.set_value(nodes[i].pay_rep_loc_id);

                                if (nodes[i].parent_rep_loc_id) {
                                    var parent = tree.findNodeByValue(nodes[i].parent_rep_loc_id);
                                    parent.get_nodes().add(node);
                                    parent.expand(); //any node with 1+ children will get expanded
                                } else {
                                    tree.get_nodes().add(node);
                                }
                            }
                            var allNodes = tree.get_allNodes();
                            for (var i = 0; i < allNodes.length; i++) {
                                if (allNodes[i].get_value() == document.getElementById("<%= hfPayRepLocID.ClientID %>").value) {
                                    allNodes[i].check();
                                }
                            }
                            var defaultValue = document.getElementById("<%= hfPayRepLocID.ClientID %>").value;
                            var selectedText = tree.findNodeByValue(defaultValue);
                            if (selectedText != null) {
                                var txt = selectedText.get_text();
                                tree.value = document.getElementById('<%=hfPayRepLocID.ClientID %>').value;
                                selectedText.set_checked(true);
                                $find(document.getElementById("<%= hfReportingLocationID.ClientID%>").value).set_defaultMessage(txt);
                            } else {
                                $find(document.getElementById("<%= hfReportingLocationID.ClientID%>").value).set_defaultMessage("SELECT");
                            }
                            tree.commitChanges();
                        }
                    }

                    function rddtPayReportingLocation_OnClientEntryAdding(sender, args) {
                        var tree = $find(sender.get_id());
                        var selectedNode = tree._manager._checkedNodes[0].get_value();
                        document.getElementById('<%=hfPayRepLocID.ClientID %>').value = selectedNode;
                        if (args.get_node()._children._array.length > 0) {
                            args.set_cancel(true);
                        }
                        else {
                            sender.get_entries().clear();
                            sender.closeDropDown();
                        }
                    }
                    function  rddtPayReportingLocation_OnClientEntryRemoving(sender, args) {
                        var tree = $find(sender.get_id());
                          tree.set_defaultMessage("SELECT");
                          if(tree != null){
                            sender.get_entries().clear();
                            sender.closeDropDown();
                          }
                    }
                    function rgAddress_OnCommand(sender, args) {
                        if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                            if (!Page_ClientValidate("vgAddress")) {
                                args.set_cancel(true);
                            }
                        }
                        else if (args.get_commandName() == "Edit" || args.get_commandName() == "InitInsert" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                            if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                                alert("Please save or cancel the Changes");
                                args.set_cancel(true);
                            }
                            if (batchEditFlag == "Yes") {
                                if ($find("rgProdecessorWage").get_masterTableView().get_dataItems().length != 0) {
                                    if (($find("rgProdecessorWage").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgProdecessorWage.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgProdecessorWage.ClientID %>").get_masterTableView())) == true) {
                                        alert("Please save or cancel Changes.");
                                        args.set_cancel(true);
                                    }
                                }
                            }
                        }
                    }

                    function rgRates_OnCommand(sender, args) {
                        if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                            if (!Page_ClientValidate("vgRates")) {
                                args.set_cancel(true);
                            }
                        }
                        else if (args.get_commandName() == "Edit" || args.get_commandName() == "InitInsert" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                            if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                                alert("Please save or cancel the Changes");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function rgBaseRateHistory_OnCommand(sender, args) {
                        if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                            if (!Page_ClientValidate("vgRateHistory")) {
                                args.set_cancel(true);
                            }
                        }
                        else if (args.get_commandName() == "Edit" || args.get_commandName() == "InitInsert" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                            if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                                alert("Please save or cancel the Changes");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function rgEarnings_OnCommand(sender, args) {
                        if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                            if (!Page_ClientValidate("vgEarnings")) {
                                args.set_cancel(true);
                            }
                        }
                        else if (args.get_commandName() == "Edit" || args.get_commandName() == "InitInsert" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                            if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                                alert("Please save or cancel the Changes");
                                args.set_cancel(true);
                            }
                        }
                    }


                    function rgPayroll_OnCommand(sender, args) {
                        if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                            if (!Page_ClientValidate("rgPayroll")) {
                                args.set_cancel(true);
                            }
                        }
                        else if (args.get_commandName() == "Edit" || args.get_commandName() == "Sort") {
                            if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                                alert("Please save or cancel the Changes");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function rgAddress_AddNewRecordButton_OnClientClick(sender) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == 0) {
                            alert("Please select Employee before enter Address");
                            return false;
                        }
                        if (batchEditFlag == "Yes") {
                            if ($find("rgProdecessorWage").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("rgProdecessorWage").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgProdecessorWage.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgProdecessorWage.ClientID %>").get_masterTableView())) == true) {
                                    alert("Please save or cancel changes.");
                                    return false;
                                }
                            }
                        }
                    }



                    function rgGroupInsured_AddNewRecordButton_OnClientClick(sender, args) {

                        document.getElementById("<%= hfPayRepLocID.ClientID %>").value = "";
                        document.getElementById("<%= hfGrpRepLocID.ClientID%>").value = "";
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (document.getElementById("<%= hfPtyID.ClientID %>").value == 0) {
                            alert("Please select Employee before enter Employment");
                            return false;
                        }
                        if (batchEditFlag == "Yes") {
                            if ($find("rgProdecessorWage").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("rgProdecessorWage").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgProdecessorWage.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgProdecessorWage.ClientID %>").get_masterTableView())) == true) {
                                    alert("Please save or cancel changes.");
                                    return false;
                                }
                            }
                        }
                    }


                    function imgFind_OnClientClicked(sender) {
                        if (batchEditFlag == "Yes") {
                            if ($find("rgProdecessorWage").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("rgProdecessorWage").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgProdecessorWage.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgProdecessorWage.ClientID %>").get_masterTableView())) == true) {
                                    alert("Please save or cancel changes.");
                                    return false;
                                }
                            }
                        }
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value != "yes") {
                            ucPayPartySearch();
                            return false;
                        }
                        else {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }



                    function ucPayPartySearchReturn(selPtyID) {
                        document.getElementById("<%= hfPtyID.ClientID %>").value = selPtyID;
                        document.getElementById("<%= btnRebind.ClientID %>").click();
                    }


                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }


                    function rgState_OnGridCreated(sender, args) {
                        EmpPayrollInfobrowserWinHeight();
                        var otherCtrlHt = 200;
                        var decideHeight = (browserWinHeight - otherCtrlHt) * 0.24;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else
                            scrollArea.style.height = decideHeight + "px";
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgLeave_OnGridCreated(sender, args) {
                        EmpPayrollInfobrowserWinHeight();
                        var otherCtrlHt = 200;
                        var decideHeight = (browserWinHeight - otherCtrlHt) * 0.24;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else
                            scrollArea.style.height = decideHeight + "px";
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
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

                    function imgAddFed_OnClientClick(sender) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please save or cancel the changes");
                            return false;
                        }

                        if ((document.getElementById("<%= hfGrpInsID.ClientID %>").value == "0") || (document.getElementById("<%= hfGrpInsID.ClientID %>").value == "")) {
                            alert("Please select an Employee");
                            return false;
                        }

                        if (document.getElementById("<%= hfEmpPayInfoID.ClientID %>").value == "") {
                            alert("No payroll record found for this Employee");
                            return false;
                        }
                    }

                    //                function imgEmptyAttachement_OnClientClick(sender) {
                    //                    alert("Please select an Employee");
                    //                    return false;
                    //                }

                    function rcbParameter_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var lblTaxCode = args.get_item().get_element().getElementsByTagName("span")[2].innerHTML;
                            var lblStates = args.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                            var lblPrmName = args.get_item().get_element().getElementsByTagName("span")[3].innerHTML;

                            document.getElementById(sender.get_id().replace("rcbParameter", "lblTaxAuth")).innerHTML = lblTaxCode;
                            document.getElementById(sender.get_id().replace("rcbParameter", "lblStateCode")).innerHTML = lblStates;
                            $find(sender.get_id().replace("rcbParameter", "rtbParamName")).set_value(lblPrmName);

                            document.getElementById("<%= hfParamID.ClientID %>").value = sender.get_value();
                            $find(sender.get_id().replace("rcbParameter", "rcbParamValue")).clearSelection();
                            $find(sender.get_id().replace("rcbParameter", "rcbParamValue")).clearItems();
                        }
                    }

                    function rcbParameter_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            document.getElementById(sender.get_id().replace("rcbParameter", "lblTaxAuth")).innerHTML = "";
                            document.getElementById(sender.get_id().replace("rcbParameter", "lblStateCode")).innerHTML = "";
                            $find(sender.get_id().replace("rcbParameter", "rtbParamName")).set_value("");
                            $find(sender.get_id().replace("rcbParameter", "rcbParamValue")).clearSelection();
                            $find(sender.get_id().replace("rcbParameter", "rcbParamValue")).clearItems();
                            $find(sender.get_id().replace("rcbParameter", "rtbParamVal")).set_value("");
                            document.getElementById("<%= hfParamID.ClientID %>").value = "";
                        }
                    }

                    function rcbParamValue_OnClientItemsRequested(sender, args) {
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

                    function rcbParamValue_OnClientItemsRequesting(sender, args) {
                        if (document.getElementById("<%= hfParamID.ClientID %>").value != "") {
                            args.get_context()["state_param_id"] = document.getElementById("<%= hfParamID.ClientID %>").value;
                        }
                        else if (document.getElementById("<%= hfParamID.ClientID %>").value == "") {
                            sender.clearItems();
                            alert("Please select Parameter");
                            args.set_cancel(true);
                        }
                    }

                    function rcbParamValue_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var rtbParamVal = $find(sender.get_id().replace("rcbParamValue", "rtbParamVal"));
                            rtbParamVal.set_value(sender.get_selectedItem().get_attributes().getAttribute("state_param_value"));

                        }
                    }

                    function rcbParamValue_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            var rtbParamVal = $find(sender.get_id().replace("rcbParamValue", "rtbParamVal"));
                            $find(sender.get_id().replace("rcbParamValue", "rtbParamVal")).set_value("");
                            sender.clearSelection();
                        }
                    }

                    function rcbParamValue_OnClientDropDownOpened(sender, args) {
                        sender.requestItems();
                    }


                    function rgState_OnCommand(sender, args) {
                        if (args.get_commandName() == "Edit") {
                            document.getElementById("<%= hfParamID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("STATE_PARAM_ID");
                        }
                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("vgState")) {
                                args.set_cancel(true);
                            }
                        }
                        else if (args.get_commandName() == "Edit" || args.get_commandName() == "InitInsert" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                            if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                                alert("Please save or cancel the Changes");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function radgrid_OnRowClick(sender, args) {
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                        }
                    }

                    function radgrid_OnRowSelecting(sender, args) { 
                        if (AllowRowSelect == "Y") {
                            if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                                if(AllowRowSelectRep == "N"){
                                alert("Please save or cancel the Changes");
                                }
                                else{
                                AllowRowSelectRep="N";
                                }
                                sender.ClientSettings.EnablePostBackOnRowClick = false;
                                args.set_cancel(true);
                                AllowRowSelect = "N";
                                sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                                AllowRowSelect = "Y";
                            }
                        }
                        if (batchEditFlag == "Yes") {
                            if ($find("rgProdecessorWage").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("rgProdecessorWage").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgProdecessorWage.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgProdecessorWage.ClientID %>").get_masterTableView())) == true) {
                                    alert("Please save or cancel Changes.");
                                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                                    args.set_cancel(true);
                                    batchEditFlag = "No";
                                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                                    batchEditFlag = "Yes";
                                }
                            }
                        }
                    }

                    function rgLeave_OnCommand(sender, args) {
                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("vgleave")) {
                                args.set_cancel(true);
                            }
                        }
                        else if (args.get_commandName() == "Edit" || args.get_commandName() == "InitInsert" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                                alert("Please save or cancel the Changes");
                                args.set_cancel(true);
                            }
                        }

                    }

                    function rgLeaveTransactions_OnCommand(sender, args) {

                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("vgleaveTransaction")) {
                                args.set_cancel(true);
                            }
                        }
                        else if (args.get_commandName() == "Edit" || args.get_commandName() == "InitInsert" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                                alert("Please save or cancel the Changes");
                                args.set_cancel(true);
                            }
                        }

                    }


                    function rgLeave_AddNewButton_OnClientClick(sender) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please save or cancel the Changes");
                            return false;
                        }

                        if (document.getElementById("<%= hfEmpPayInfoID.ClientID %>").value == "") {
                            alert("No payroll record found for this Employee");
                            return false;
                        }
                    }

                    function imgAddState_OnClientClick(sender, args) {
                        if (document.getElementById("<%= hfEmpPayInfoID.ClientID %>").value == "") {
                            alert("No payroll record found for this Employee");
                            return false;
                        }
                    }

                    function rtsEmpPayroll_OnClientTabSelecting(sender, args) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                        else if (document.getElementById("<%= hfGrpInsID.ClientID %>").value == "") {
                            alert("Please select an Employment");
                            args.set_cancel(true);
                            return false;
                        }
                        if (batchEditFlag == "Yes") {
                            if ($find("rgProdecessorWage").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("rgProdecessorWage").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgProdecessorWage.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgProdecessorWage.ClientID %>").get_masterTableView())) == true) {
                                    alert("Please save or cancel changes.");
                                    args.set_cancel(true);
                                }
                            }
                        }
                    }

                    // Modified By Vignesh Babu.S.S on 03-30-2017 for view only
                    function imgAttachement_OnClientClick(Index, EmpPayInfoID, GrpInsID) {
                        document.getElementById("<%= hfGrpInsID.ClientID %>").value = GrpInsID;
                        if (EmpPayInfoID == "") {
                            alert("No payroll record found for this Employee");
                            return false;
                        }
                        else {
                            if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                                alert("Please save or cancel the Changes");
                                return false;
                            }
                            else {
                                if (Index == $find("<%= rgGroupInsured.ClientID%>").get_selectedItems()[0].get_itemIndexHierarchical()) {
                                    var rgAttachment = $find("<%= ucClientAttachments.ClientID %>_rwAttachment_C_rgAttachment");
                                document.getElementById("<%=ucClientAttachments.ClientID %>_hfEmpPayInfoId").value = EmpPayInfoID;
                                document.getElementById("<%=ucClientAttachments.ClientID %>_hfCurrentContextAttchmtId").value = "EMP_PAY_INFO_ID";
                                document.getElementById("<%=ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                                //document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfGrpId").value = document.getElementById("<%= hfGrpID.ClientID %>").value;
                                //  document.getElementById("<%= btnAttch.ClientID %>").click();
                                if (document.getElementById("<%= hfMakeReadOnlyPage.ClientID %>").value == "True") {
                                    $telerik.findElement(rgAttachment.get_element(), "AddNewRecordButton").style.display = "none";
                                    $telerik.findElement(rgAttachment.get_element(), "InitInsertButton").style.display = "none";
                                    rgAttachment.get_masterTableView().getColumnByUniqueName("EditAttachCommandColumn").Display = false;
                                    rgAttachment.get_masterTableView().getColumnByUniqueName("AttachmtDeleteColumn").Display = false;
                                }
                                $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                                GetBindAttachments();
                                return false;
                            }
                            else {
                                var rgGroupInsured = $find("<%= rgGroupInsured.ClientID%>");
                                rgGroupInsured.get_masterTableView().clearSelectedItems();
                                rgGroupInsured.get_masterTableView().get_dataItems()[Index].set_selected(true);
                                document.getElementById("<%= btnAttch.ClientID %>").click();
                                    return false;
                                }
                            }
                        }
                    }


                    function rbDelete_OnClientClicking(sender, args) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                        else if (!confirm("Are you sure you want to delete the Fed Filing?")) {
                            args.set_cancel(true);
                        }
                    }

                    function rgLeaveTransactions_AddButton_OnClientClick(sender) {
                        if ($find("<%= rgLeave.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Leave before adding Transaction");
                            return false;
                        }

                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please save or cancel the Changes");
                            return false;
                        }
                    }


                    function rcbClientEarning_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var lblDataType = args.get_item().get_element().getElementsByTagName("span")[2].innerHTML;
                            document.getElementById(sender.get_id().replace("rcbClientEarning", "lblDataTyp")).innerHTML = lblDataType;
                        }
                    }



                    function rcbClientEarning_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            sender.clearSelection();
                            sender.set_text("");
                            sender.set_value("");
                            document.getElementById(sender.get_id().replace("rcbClientEarning", "lblDataTyp")).innerHTML = "";
                        }
                    }


                    function rgRates_OnGridCreated(sender, args) {
                        EmpPayrollInfobrowserWinHeight();
                        var otherCtrlHt = 200;
                        var decideHeight = (browserWinHeight - otherCtrlHt) * 0.24;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else
                            scrollArea.style.height = decideHeight + "px";
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgEarnings_OnGridCreated(sender, args) {
                        EmpPayrollInfobrowserWinHeight();
                        var otherCtrlHt = 200;
                        var decideHeight = (browserWinHeight - otherCtrlHt) * 0.24;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else
                            scrollArea.style.height = decideHeight + "px";
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgPayroll_OnGridCreated(sender, args) {
                        EmpPayrollInfobrowserWinHeight();
                        var otherCtrlHt = 200;
                        var decideHeight = (browserWinHeight - otherCtrlHt) * 0.24;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else
                            scrollArea.style.height = decideHeight + "px";
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rcbClientDeduction_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var lblDefaultPercent = args.get_item().get_element().getElementsByTagName("span")[3].innerHTML;
                            var lblDeductionDataType = args.get_item().get_element().getElementsByTagName("span")[4].innerHTML;

                            $find(sender.get_id().replace("rcbClientDeduction", "rntbPercentage")).set_value(lblDefaultPercent);
                            document.getElementById(sender.get_id().replace("rcbClientDeduction", "lblDeducDataTyp")).innerHTML = lblDeductionDataType;
                        }
                    }

                    function rcbClientDeduction_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            sender.clearSelection();
                            sender.set_text("");
                            sender.set_value("");
                            $find(sender.get_id().replace("rcbClientDeduction", "rntbPercentage")).set_value("");
                            document.getElementById(sender.get_id().replace("rcbClientDeduction", "lblDeducDataTyp")).innerHTML = "";
                        }
                    }

                    function rgDeduction_OnGridCreated(sender, args) {
                        EmpPayrollInfobrowserWinHeight();
                        var otherCtrlHt = 200;
                        var decideHeight = (browserWinHeight - otherCtrlHt) * 0.24;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else {
                            scrollArea.style.height = decideHeight + "px";

                        }
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }



                    function rgDeduction_OnCommand(sender, args) {
                        if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                            if (!Page_ClientValidate("vgDeduction")) {
                                args.set_cancel(true);
                            }
                        }
                        else if (args.get_commandName() == "Edit" || args.get_commandName() == "InitInsert" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                            if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                                alert("Please save or cancel the Changes");
                                args.set_cancel(true);
                            }
                        }

                    }

                    function rgRecipient_OnGridCreated(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (200 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = (200 * 0.67) + "px";
                        }

                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rbRecipients_OnClientClicked(sender, args) {
                        document.getElementById("<%= btnReceipient.ClientID %>").click();
                    }


                    function rwRecipients_OnClientShow(sender, args) {
                        rgRecipient_OnGridCreated($find("<%= rgRecipient.ClientID %>"), "");
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }


                    function rcbGroup_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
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
                                if (sender.get_items().getItem(0).get_text() == "ERROR") {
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

                    function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            document.getElementById(sender.get_id().replace("rcbGroup", "lblGROUPSNAME")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("name");
                            document.getElementById("<%= hfGrpRepLocID.ClientID %>").value = sender.get_value();
                            PageMethods.GetPayReportingLocation(sender.get_value(), GetPayReportingLocationSuccess);
                        }
                    }

                    function rcbEmpGroup_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            sender.clearSelection();
                            sender.set_text("");
                            sender.set_value("");
                            document.getElementById(sender.get_id().replace("rcbGroup", "lblGROUPSNAME")).innerHTML = "";
                        }
                    }

                    // ----------------- Deposit tab changes - Karthik ---------------

                    function rgDeposit_OnCommand(sender, args) {
                        if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                            if (!Page_ClientValidate("vgDeposit")) {
                                args.set_cancel(true);
                            }
                        }
                        else if (args.get_commandName() == "Edit" || args.get_commandName() == "InitInsert" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                            if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                                alert("Please save or cancel the Changes");
                                args.set_cancel(true);
                            }
                        }
                    }

                    //-------------- Predecessor Wages tab - begin --------------

                    function rgProdecessorWage_OnGridCreated(sender, args) {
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
                        browserWinHeight = (browserWinHeight - 320);

                        var scrollArea = sender.GridDataDiv;
                        var provdecidedHt = browserWinHeight * 0.34;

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

                    function rgProdecessorWage_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                            if ($find("<%= rgProdecessorWage.ClientID%>").get_masterTableView().get_selectedItems().length != 0) {
                                if ($find("rgProdecessorWage").get_masterTableView().get_dataItems() != 0) {
                                    if (($find("rgProdecessorWage").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgProdecessorWage.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgProdecessorWage.ClientID %>").get_masterTableView())) == true) {
                                        alert("Please save or cancel changes.");
                                        args.set_cancel(true);
                                        return false;
                                    }
                                }
                            }
                            BindPredecessorWages();
                            return false;
                        }
                    }


                    function BindPredecessorWages() {
                        $find("<%= ralpEmpPayrollInfo.ClientID%>").show("<%= tblEmp.ClientID%>");
                        var rgProdecessorWage = $find("<%= rgProdecessorWage.ClientID %>").get_masterTableView();
                        var predecessorWage_HasChanges = $find("<%=rgProdecessorWage.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgProdecessorWage.ClientID %>").get_masterTableView());
                        if (predecessorWage_HasChanges == true) {
                            ClearBatchEditingChanges($find("<%= rgProdecessorWage.ClientID%>"));
                        }
                        DeleteNegativeIndexItem($find("<%= rgProdecessorWage.ClientID%>"));
                        PageMethods.GetPredecessorWages(document.getElementById("<%= hfEmpPayInfoID.ClientID %>").value, rgProdecessorWage.get_sortExpressions().toString(), rgProdecessorWage.get_filterExpressions().toList(), GetPredecessorWagesSuccess, GetPredecessorWagesFailure);
                    }

                    function GetPredecessorWagesSuccess(result) {
                        var rgProdecessorWage = $find("<%= rgProdecessorWage.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgProdecessorWage.set_dataSource(result);
                                rgProdecessorWage.clearSelectedItems();
                                rgProdecessorWage.dataBind();
                                rgProdecessorWage_OnGridCreated($find("<%= rgProdecessorWage.ClientID%>"), '');
                                if (rgProdecessorWage.get_selectedItems().length == 0)
                                    rgProdecessorWage.selectItem(rgProdecessorWage.get_dataItems()[0].get_element());
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyPredecessorwages();
                        }
                        $find("<%= ralpEmpPayrollInfo.ClientID%>").hide("<%= tblEmp.ClientID%>");
                        return false;
                    }

                    function GetPredecessorWagesFailure(result) {
                        alert(result.get_message());
                        $find("<%= ralpEmpPayrollInfo.ClientID%>").hide("<%= tblEmp.ClientID%>");
                    }

                    function BindEmptyPredecessorwages() {
                        var rgProdecessorWage = $find("<%= rgProdecessorWage.ClientID%>").get_masterTableView();
                        rgProdecessorWage.clearSelectedItems();
                        rgProdecessorWage.set_virtualItemCount(0);
                        rgProdecessorWage.set_dataSource(new Array());
                        rgProdecessorWage.dataBind();
                        rgProdecessorWage_OnGridCreated($find("<%= rgProdecessorWage.ClientID %>"), '');
                    }


                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }


                    function AddNewRecordButtonPreWage_OnClientClick(sender) {
                        if (document.getElementById("<%= hfEmpPayInfoID.ClientID %>").value == "") {
                            alert("No payroll record found for this Employee");
                            return false;
                        }
                        if (document.getElementById("<%= hfEmpPayInfoID.ClientID %>").value != "") {
                            var rgProdecessorWage = $find("<%= rgProdecessorWage.ClientID %>");
                            var lnkPreWageShowFilter = $telerik.findElement($find("<%= rgProdecessorWage.ClientID %>").get_element(), "lnkPreWageShowFilter");
                            if (lnkPreWageShowFilter.innerHTML == "Hide Filter") {
                                alert("Please Hide Filter");
                                return false;
                            }
                            else {
                                var rgProdecessorWage = $find("<%= rgProdecessorWage.ClientID %>");
                                rgProdecessorWage.get_batchEditingManager().addNewRecord(rgProdecessorWage.get_masterTableView());
                                return false;
                            }
                        }
                    }

                    function ibSaveChanges_OnClientClick(sender, args) {
                        var currEditRow;
                        currEditRow = $find("<%= rgProdecessorWage.ClientID %>").get_batchEditingManager().get_currentlyEditedRow();
                        if (currEditRow == null) {
                            var rgProdecessorWage = $find("<%= rgProdecessorWage.ClientID %>");
                            var masterTableView = $find("<%= rgProdecessorWage.ClientID %>").get_masterTableView();
                            var result;
                            var GridHasChanges = rgProdecessorWage.get_batchEditingManager().hasChanges(masterTableView);
                            if (GridHasChanges == true) {
                                result = FormPredecessorWagesXML();
                                if (result == false) {
                                    return false;
                                }
                                PageMethods.InsUpdPredecessorWages("<EMP_PRED_WAGE>" + predecessorWagesXML + "</EMP_PRED_WAGE>", InsUpdPredecessorWagesSuccess, InsUpdPredecessorWagesFailure);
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

                    function InsUpdPredecessorWagesSuccess(result) {
                        if (result == "SUCCESS") {
                            ClearBatchEditingChanges($find("<%= rgProdecessorWage.ClientID %>"));
                            BindPredecessorWages();
                        }
                        else {
                            alert(result);
                        }
                    }

                    function InsUpdPredecessorWagesFailure(result) {
                        alert(result.get_message());
                    }

                    function ClearBatchEditingChanges(sender) {
                        $find("<%= rlbPredecessorWage.ClientId %>").get_items().clear();
                        predecessorWagesXML = "";
                        sender.get_batchEditingManager()._changes = {};
                        $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                        sender.repaint();
                        return false;
                    }

                    function FormPredecessorWagesXML() {
                        predecessorWagesXML = "";
                        var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                        // Update Items
                        var rlbPredecessorWage = $find("<%= rlbPredecessorWage.ClientID %>");
                        var listBoxItemCount = rlbPredecessorWage.get_items().get_count();
                        for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                            var item = rlbPredecessorWage.getItem(listItemIndex);
                            AppendPredecessorWagesXML(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1].replace(/,/g, ''), item.get_text().split("|")[2].replace(/,/g, ''), item.get_text().split("|")[3].replace(/,/g, ''), item.get_text().split("|")[4].replace(/,/g, ''), item.get_text().split("|")[5].replace(/,/g, ''), 'UPDATE');
                        }

                        // Insert Items
                        var masterTableView = $find("<%= rgProdecessorWage.ClientID%>").get_masterTableView();
                        var rgProdecessorWage = $find("<%= rgProdecessorWage.ClientID%>");
                        var dataItemCount = masterTableView.get_dataItems().length;
                        for (var ItemIndex = 0; ItemIndex < dataItemCount; ItemIndex++) {
                            var dataItem = masterTableView.get_dataItems()[ItemIndex];
                            if (dataItem.get_itemIndexHierarchical() < 0) {
                                var EMP_PRED_WAGE_ID, TAX_YEAR, WAGES, EE_FICA_TAX, ER_FICA_TAX, EE_MEDICARE_TAX, EE_MEDICARE2_TAX;
                                var EMP_PRED_WAGE_ID_cell, TAX_YEAR_cell, WAGES_cell, EE_FICA_TAX_cell, ER_FICA_TAX_cell, EE_MEDICARE_TAX_cell, EE_MEDICARE2_TAX_cell;
                                TAX_YEAR_cell = dataItem.get_cell("TAX_YEAR");
                                TAX_YEAR = rgProdecessorWage.get_batchEditingManager().getCellValue(TAX_YEAR_cell);
                                WAGES_cell = dataItem.get_cell("WAGES");
                                WAGES = rgProdecessorWage.get_batchEditingManager().getCellValue(WAGES_cell).replace(/,/g, '');
                                EE_FICA_TAX_cell = dataItem.get_cell("EE_FICA_TAX");
                                EE_FICA_TAX = rgProdecessorWage.get_batchEditingManager().getCellValue(EE_FICA_TAX_cell).replace(/,/g, '');
                                ER_FICA_TAX_cell = dataItem.get_cell("ER_FICA_TAX");
                                ER_FICA_TAX = rgProdecessorWage.get_batchEditingManager().getCellValue(ER_FICA_TAX_cell).replace(/,/g, '');
                                EE_MEDICARE_TAX_cell = dataItem.get_cell("EE_MEDICARE_TAX");
                                EE_MEDICARE_TAX = rgProdecessorWage.get_batchEditingManager().getCellValue(EE_MEDICARE_TAX_cell).replace(/,/g, '');
                                EE_MEDICARE2_TAX_cell = dataItem.get_cell("EE_MEDICARE2_TAX");
                                EE_MEDICARE2_TAX = rgProdecessorWage.get_batchEditingManager().getCellValue(EE_MEDICARE2_TAX_cell).replace(/,/g, '');
                                AppendPredecessorWagesXML("", TAX_YEAR, WAGES, EE_FICA_TAX, ER_FICA_TAX, EE_MEDICARE_TAX, EE_MEDICARE2_TAX, 'INSERT');
                            }
                            else
                                break;
                        }
                    }

                    function AppendPredecessorWagesXML(EMP_PRED_WAGE_ID, TAX_YEAR, WAGES, EE_FICA_TAX, ER_FICA_TAX, EE_MEDICARE_TAX, EE_MEDICARE2_TAX, MODE) {
                        predecessorWagesXML = predecessorWagesXML + "<PRED_WAGES>";
                        predecessorWagesXML = predecessorWagesXML + "<EMP_PRED_WAGE_ID>" + EMP_PRED_WAGE_ID + "</EMP_PRED_WAGE_ID>";
                        predecessorWagesXML = predecessorWagesXML + "<TAX_YEAR>" + TAX_YEAR + "</TAX_YEAR>";
                        predecessorWagesXML = predecessorWagesXML + "<WAGES>" + WAGES + "</WAGES>";
                        predecessorWagesXML = predecessorWagesXML + "<EE_FICA_TAX>" + EE_FICA_TAX + "</EE_FICA_TAX>";
                        predecessorWagesXML = predecessorWagesXML + "<ER_FICA_TAX>" + ER_FICA_TAX + "</ER_FICA_TAX>";
                        predecessorWagesXML = predecessorWagesXML + "<EE_MEDICARE_TAX>" + EE_MEDICARE_TAX + "</EE_MEDICARE_TAX>";
                        predecessorWagesXML = predecessorWagesXML + "<EE_MEDICARE2_TAX>" + EE_MEDICARE2_TAX + "</EE_MEDICARE2_TAX>";
                        predecessorWagesXML = predecessorWagesXML + "<EMP_PAY_INFO_ID>" + document.getElementById("<%= hfEmpPayInfoID.ClientID %>").value + "</EMP_PAY_INFO_ID>";
                        predecessorWagesXML = predecessorWagesXML + "<rec_mode>" + MODE + "</rec_mode>";
                        predecessorWagesXML = predecessorWagesXML + "</PRED_WAGES>";
                    }

                    function ibCancelChanges_OnClientClick(sender, args) {
                        var rgProdecessorWage = $find("<%= rgProdecessorWage.ClientID%>");
                        if (rgProdecessorWage.get_batchEditingManager().hasChanges(rgProdecessorWage.get_masterTableView()) == true) {
                            if (!confirm("There are Unsaved Changes. Are you sure you want to continue?")) {
                                return false;
                            }
                        }
                        DeleteNegativeIndexItem(rgProdecessorWage);
                        BindPredecessorWages();
                        return false;
                    }

                    function rgProdecessorWage_OnBatchEditOpened(sender, args) {
                        if (args.get_columnUniqueName() == "EE_MEDICARE2_TAX") {
                            rgProdecessorWage_OnGridCreated($find("<%= rgProdecessorWage.ClientID %>"), '');
                        }
                        return false;
                    }

                    function rgProdecessorWage_OnBatchEditClosed(sender, args) {
                        if (args.get_columnUniqueName() == "EE_MEDICARE2_TAX") {
                            rgProdecessorWage_OnGridCreated($find("<%= rgProdecessorWage.ClientID %>"), '');
                        }
                        return false;
                    }


                    function rgProdecessorWage_OnBatchEditCellValueChanged(sender, args) {
                        if (args.get_row().id.toString().indexOf("-") == -1) {
                            if (args.get_columnUniqueName() == "TAX_YEAR" || args.get_columnUniqueName() == "WAGES" || args.get_columnUniqueName() == "EE_FICA_TAX" || args.get_columnUniqueName() == "ER_FICA_TAX" || args.get_columnUniqueName() == "EE_MEDICARE_TAX" || args.get_columnUniqueName() == "EE_MEDICARE2_TAX") {
                                var dataItem = args.get_row().control;
                                var EMP_PRED_WAGE_ID = dataItem.getDataKeyValue("EMP_PRED_WAGE_ID");
                                var oldWAGES = dataItem.getDataKeyValue("WAGES");
                                var oldTAX_YEAR = dataItem.getDataKeyValue("TAX_YEAR");
                                var oldEE_FICA_TAX = dataItem.getDataKeyValue("EE_FICA_TAX");
                                var oldER_FICA_TAX = dataItem.getDataKeyValue("ER_FICA_TAX");
                                var oldEE_MEDICARE_TAX = dataItem.getDataKeyValue("EE_MEDICARE_TAX");
                                var oldEE_MEDICARE2_TAX = dataItem.getDataKeyValue("EE_MEDICARE2_TAX");

                                if (args.get_columnUniqueName() == "TAX_YEAR") {
                                    var NewTAX_YEAR = args.get_editorValue().toUpperCase();
                                    var NewWAGES = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "WAGES"));
                                    var NewEE_FICA_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "EE_FICA_TAX"));
                                    var NewER_FICA_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ER_FICA_TAX"));
                                    var NewEE_MEDICARE_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "EE_MEDICARE_TAX"));
                                    var NewEE_MEDICARE2_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "EE_MEDICARE2_TAX"));
                                }

                                if (args.get_columnUniqueName() == "WAGES") {
                                    var NewWAGES = args.get_editorValue().toUpperCase();
                                    var NewTAX_YEAR = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "TAX_YEAR"));
                                    var NewEE_FICA_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "EE_FICA_TAX"));
                                    var NewER_FICA_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ER_FICA_TAX"));
                                    var NewEE_MEDICARE_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "EE_MEDICARE_TAX"));
                                    var NewEE_MEDICARE2_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "EE_MEDICARE2_TAX"));
                                }
                                if (args.get_columnUniqueName() == "EE_FICA_TAX") {
                                    var NewEE_FICA_TAX = args.get_editorValue().toUpperCase();
                                    var NewWAGES = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "WAGES"));
                                    var NewTAX_YEAR = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "TAX_YEAR"));
                                    var NewER_FICA_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ER_FICA_TAX"));
                                    var NewEE_MEDICARE_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "EE_MEDICARE_TAX"));
                                    var NewEE_MEDICARE2_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "EE_MEDICARE2_TAX"));
                                }
                                if (args.get_columnUniqueName() == "ER_FICA_TAX") {
                                    var NewER_FICA_TAX = args.get_editorValue().toUpperCase();
                                    var NewWAGES = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "WAGES"));
                                    var NewTAX_YEAR = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "TAX_YEAR"));
                                    var NewEE_FICA_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "EE_FICA_TAX"));
                                    var NewEE_MEDICARE_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "EE_MEDICARE_TAX"));
                                    var NewEE_MEDICARE2_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "EE_MEDICARE2_TAX"));
                                }
                                if (args.get_columnUniqueName() == "EE_MEDICARE_TAX") {
                                    var NewEE_MEDICARE_TAX = args.get_editorValue().toUpperCase();
                                    var NewWAGES = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "WAGES"));
                                    var NewTAX_YEAR = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "TAX_YEAR"));
                                    var NewEE_FICA_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "EE_FICA_TAX"));
                                    var NewER_FICA_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ER_FICA_TAX"));
                                    var NewEE_MEDICARE2_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "EE_MEDICARE2_TAX"));
                                }
                                if (args.get_columnUniqueName() == "EE_MEDICARE2_TAX") {
                                    var NewEE_MEDICARE2_TAX = args.get_editorValue().toUpperCase();
                                    var NewWAGES = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "WAGES"));
                                    var NewTAX_YEAR = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "TAX_YEAR"));
                                    var NewEE_FICA_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "EE_FICA_TAX"));
                                    var NewER_FICA_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ER_FICA_TAX"));
                                    var NewEE_MEDICARE_TAX = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "EE_MEDICARE_TAX"));
                                }
                                var rlbPredecessorWage = $find("<%= rlbPredecessorWage.ClientID%>");
                                var matchItem = rlbPredecessorWage.findItemByValue(EMP_PRED_WAGE_ID);
                                if (matchItem == null) {
                                    var item = new Telerik.Web.UI.RadListBoxItem();
                                    item.set_text(NewTAX_YEAR + "|" + NewWAGES + "|" + NewEE_FICA_TAX + "|" + NewER_FICA_TAX + "|" + NewEE_MEDICARE_TAX + "|" + NewEE_MEDICARE2_TAX);
                                    item.set_value(EMP_PRED_WAGE_ID);
                                    rlbPredecessorWage.trackChanges();
                                    rlbPredecessorWage.get_items().add(item);
                                    rlbPredecessorWage.commitChanges();
                                }
                                else {
                                    if (NewTAX_YEAR != oldTAX_YEAR || NewWAGES != oldWAGES || NewEE_FICA_TAX != oldEE_FICA_TAX || NewER_FICA_TAX != oldER_FICA_TAX || NewEE_MEDICARE_TAX != oldEE_MEDICARE_TAX || NewEE_MEDICARE2_TAX != oldEE_MEDICARE2_TAX) {
                                        matchItem.set_text(NewTAX_YEAR + "|" + NewWAGES + "|" + NewEE_FICA_TAX + "|" + NewER_FICA_TAX + "|" + NewEE_MEDICARE_TAX + "|" + NewEE_MEDICARE2_TAX);
                                    }
                                    else {
                                        rlbPredecessorWage.trackChanges();
                                        rlbPredecessorWage.get_items().remove(matchItem);
                                        rlbPredecessorWage.commitChanges();
                                    }
                                }
                            }
                        }
                    }

                    function rgProdecessorWage_OnRowDataBound(sender, args) {
                        if (args.get_item().findElement("DeleteCommandPredecessor") != null) {
                            document.getElementById(args.get_item().findElement("DeleteCommandPredecessor").id).setAttribute("EMP_PRED_WAGE_ID", args.get_dataItem()["EMP_PRED_WAGE_ID"]);
                            document.getElementById(args.get_item().findElement("DeleteCommandPredecessor").id).setAttribute("TAX_YEAR", args.get_dataItem()["TAX_YEAR"]);
                            document.getElementById(args.get_item().findElement("DeleteCommandPredecessor").id).setAttribute("WAGES", args.get_dataItem()["WAGES"]);
                            document.getElementById(args.get_item().findElement("DeleteCommandPredecessor").id).setAttribute("onclick", "javascript:return DeletePredecessor(this);");
                        }
                    }

                    function DeletePredecessor(sender) {
                        var EMP_PRED_WAGE_ID = sender.getAttribute("EMP_PRED_WAGE_ID");
                        var TAX_YEAR = sender.getAttribute("TAX_YEAR");
                        var WAGES = sender.getAttribute("WAGES");
                        var rgProdecessorWage = $find("<%= rgProdecessorWage.ClientID%>");
                        if (confirm("Are you sure you want to delete the Wage - " + WAGES + " for " + TAX_YEAR + "?")) {
                            if (rgProdecessorWage.get_batchEditingManager().hasChanges(rgProdecessorWage.get_masterTableView()) == false) {
                                predecessorWagesXML = "";
                                AppendPredecessorWagesXML(EMP_PRED_WAGE_ID, '', '', '', '', '', '', 'DELETE');
                                PageMethods.InsUpdPredecessorWages("<EMP_PRED_WAGE>" + predecessorWagesXML + "</EMP_PRED_WAGE>", InsUpdPredecessorWagesSuccess, InsUpdPredecessorWagesFailure)
                            }
                            else {
                                alert("Please save or cancel the changes");
                            }
                        }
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

                    function lnkClearPredecesorFilter_OnClientClick(sender) {
                        ClearPredecessorWages();
                        return false;
                    }

                    function ClearPredecessorWages() {
                        var rgProdecessorWage = $find("<%= rgProdecessorWage.ClientID%>");
                        var FilterRow = $telerik.$(rgProdecessorWage.get_element()).find(".rgFilterRow");
                        $telerik.findElement(FilterRow[0], "TAX_YEAR").value = "";
                        $telerik.findElement(FilterRow[0], "WAGES").value = "";
                        $telerik.findElement(FilterRow[0], "EE_FICA_TAX").value = "";
                        $telerik.findElement(FilterRow[0], "ER_FICA_TAX").value = "";
                        $telerik.findElement(FilterRow[0], "EE_MEDICARE_TAX").value = "";
                        $telerik.findElement(FilterRow[0], "EE_MEDICARE2_TAX").value = "";
                        rgProdecessorWage.get_masterTableView().get_filterExpressions().clear();
                        BindPredecessorWages();
                    }

                    function lnkPreWageShowFilter_OnClientClick(sender) {

                        if ($find("<%= rgProdecessorWage.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("rgProdecessorWage").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgProdecessorWage.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgProdecessorWage.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                        }
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgProdecessorWage.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgProdecessorWage.ClientID%>").get_element(), "lnkPreWageClearFilter").style.display = "";
                            rgProdecessorWage_OnGridCreated($find("<%= rgProdecessorWage.ClientID%>"), '');
                        }
                        else {
                            $find("<%= rgProdecessorWage.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgProdecessorWage.ClientID%>").get_element(), "lnkPreWageClearFilter").style.display = "none";
                            ClearPredecessorWages();
                        }
                        return false;
                    }

                    function imgPreWageRefresh_OnClientClick(sender) {
                        if ($find("rgProdecessorWage").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("rgProdecessorWage").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgProdecessorWage.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgProdecessorWage.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                        }
                        BindPredecessorWages();
                        return false;
                    }

                    function rtbCancel_OnClientClicking(sender, args) {
                        if (batchEditFlag == "Yes") {
                            if ($find("rgProdecessorWage").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("rgProdecessorWage").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgProdecessorWage.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgProdecessorWage.ClientID %>").get_masterTableView())) == true) {
                                    alert("Please save or cancel changes.");
                                    args.set_cancel(true);
                                }
                            }
                        }
                    }

                    function rntbTaxYear_OnBlur(sender, args) {
                        //                    if (sender.get_value().length != 4) {
                        //                      alert("Field must be of form 'yyyy'");
                        //                      return false;
                        //                    }
                    }

                </script>
            </telerik:RadScriptBlock>
            <telerik:RadAjaxLoadingPanel ID="ralpEmpPayrollInfo" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramEmpPayrollInfo" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblEmp">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblEmp" LoadingPanelID="ralpEmpPayrollInfo" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <%-- <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnAttch">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEmp" LoadingPanelID="ralpEmpPayrollInfo" />
                        <telerik:AjaxUpdatedControl ControlID="divAttach" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAttachments">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAttachments" LoadingPanelID="ralpEmpPayrollInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>--%>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="btnReceipient">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblEmp" LoadingPanelID="ralpEmpPayrollInfo" />
                            <telerik:AjaxUpdatedControl ControlID="rwRecipients" LoadingPanelID="ralpEmpPayrollInfo" />
                            <telerik:AjaxUpdatedControl ControlID="tblRecipient" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpEmpPayrollInfo" />
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <%--<AjaxSettings> old
                <telerik:AjaxSetting AjaxControlID="btnReceipient">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rwRecipients" LoadingPanelID="ralpEmpPayrollInfo" />
                        <telerik:AjaxUpdatedControl ControlID="tblRecipient" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>--%>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="rgRecipient">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="rgRecipient" LoadingPanelID="ralpEmpPayrollInfo" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblRecipient">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblRecipient" LoadingPanelID="ralpEmpPayrollInfo" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <table id="tblEmp" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td>
                                    <fieldset>
                                        <telerik:RadDataForm ID="rdfEmployee" runat="server" DataKeyNames="PTY_ID" DataSourceCount="0"
                                            ResolvedRenderMode="Classic" DataSourceID="edsEmployee">
                                            <ValidationSettings ValidationGroup="valEmployee" />
                                            <ItemTemplate>
                                            </ItemTemplate>
                                            <InsertItemTemplate>
                                                <table id="tblEmployee" runat="server" cellspacing="0">
                                                    <tr>
                                                        <td>
                                                            <table cellspacing="0">
                                                                <tr>
                                                                    <td width="20px" align="left">
                                                                        <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                                            ToolTip="Enter value for Find" OnClientClick="return imgFind_OnClientClicked(this);" />
                                                                    </td>
                                                                    <td width="50px" align="left">
                                                                        <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                                                    </td>
                                                                    <td width="110px" align="left">
                                                                        <telerik:RadTextBox ID="rtbSSN" runat="server" MaxLength="12" Width="100px" TabIndex="1"
                                                                            onkeydown="PreventBackSpaceTemp(this, event);" Text='<%# Bind("FID_SSN") %>'
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblrfvSSN" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                        <asp:RequiredFieldValidator ID="rfvPatientSSN" runat="server" ControlToValidate="rtbSSN"
                                                                            Font-Size="Smaller" ErrorMessage="Please enter SSN" ForeColor="Red" ValidationGroup="valEmployee"
                                                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                    </td>
                                                                    <td width="70px" align="left">
                                                                        <asp:Label ID="lblFirstName" runat="server" Text="First Name "></asp:Label>
                                                                    </td>
                                                                    <td width="160px" align="left">
                                                                        <telerik:RadTextBox ID="rtbFstName" runat="server" Width="150px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            Text='<%# Bind("FIRST_NAME") %>' Style="text-transform: uppercase" TabIndex="2"
                                                                            MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblFstName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                        <asp:RequiredFieldValidator ID="rfvFstName" runat="server" ControlToValidate="rtbFstName"
                                                                            Font-Size="Smaller" ErrorMessage="Please enter First Name" ForeColor="Red" ValidationGroup="valEmployee"
                                                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                    </td>
                                                                    <td width="30px" align="left">
                                                                        <asp:Label ID="lblMI" runat="server" Text="MI"></asp:Label>
                                                                    </td>
                                                                    <td width="60px" align="left">
                                                                        <telerik:RadTextBox ID="rtbMI" runat="server" Width="50px" Text='<%# Bind("MIDDLE_INITIAL") %>'
                                                                            MaxLength="10" Style="text-transform: uppercase" TabIndex="3" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                    <td width="70px" align="left">
                                                                        <asp:Label ID="lblLstName" runat="server" Text="Last Name "></asp:Label>
                                                                    </td>
                                                                    <td width="130px" align="left">
                                                                        <telerik:RadTextBox ID="rtbLastName" runat="server" Width="120px" Style="text-transform: uppercase"
                                                                            TabIndex="4" MaxLength="40" onkeydown="PreventBackSpaceTemp(this, event);" Text='<%# Bind("NAME") %>'
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblLname" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                        <asp:RequiredFieldValidator ID="rfvLastName" runat="server" ControlToValidate="rtbLastName"
                                                                            Font-Size="Smaller" ErrorMessage="Please enter Last Name" ForeColor="Red" ValidationGroup="valEmployee"
                                                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                    </td>
                                                                    <td width="50px" align="left">
                                                                        <asp:Label ID="lblSuffix" runat="server" Text="Suffix "></asp:Label>
                                                                    </td>
                                                                    <td width="60px" align="left">
                                                                        <%--<telerik:RadTextBox ID="rtbSuffix" runat="server" Width="50px" TabIndex="5" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("SUFFIX") %>'>
                                                                    </telerik:RadTextBox>--%>
                                                                        <telerik:RadComboBox ID="rcbSuffix" runat="server" Width="50px" SelectedValue='<%# Bind("SUFFIX") %>'
                                                                            AllowCustomText="true" EmptyMessage="" TabIndex="5" OnClientKeyPressing="OnClientKeyPressing"
                                                                            Filter="StartsWith" MarkFirstMatch="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="II" Value="II" />
                                                                                <telerik:RadComboBoxItem Text="III" Value="III" />
                                                                                <telerik:RadComboBoxItem Text="IV" Value="IV" />
                                                                                <telerik:RadComboBoxItem Text="V" Value="V" />
                                                                                <telerik:RadComboBoxItem Text="VI" Value="VI" />
                                                                                <telerik:RadComboBoxItem Text="VII" Value="VII" />
                                                                                <telerik:RadComboBoxItem Text="VIII" Value="VIII" />
                                                                                <telerik:RadComboBoxItem Text="JR" Value="JR" />
                                                                                <telerik:RadComboBoxItem Text="SR" Value="SR" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td>
                                                            <table cellspacing="0">
                                                                <tr>
                                                                    <td width="20px" align="left">
                                                                        <%--  <asp:ImageButton ID="imgNew" runat="server" Height="18px" Width="18px" ToolTip="Add New Employee"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" />--%>
                                                                    </td>
                                                                    <td width="50px" align="left">
                                                                        <asp:Label ID="lblGender" runat="server" Width="100%" Text="Gender"></asp:Label>
                                                                    </td>
                                                                    <td width="110px" align="left">
                                                                        <%-- <telerik:RadTextBox ID="rtbGender" Text='<%# IIF(Eval("GENDER")="M","Male","Female") %>'
                                                                        runat="server" Width="80px" TabIndex="6" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </telerik:RadTextBox>--%>
                                                                        <telerik:RadComboBox ID="rcbGender" runat="server" Width="100px" SelectedValue='<%# Bind("GENDER") %>'
                                                                            TabIndex="6" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="Male" Value="M" Selected="true" />
                                                                                <telerik:RadComboBoxItem Text="Female" Value="F" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </td>
                                                                    <td width="70px" align="left">
                                                                        <asp:Label ID="lblDOB" runat="server" Text="DOB"></asp:Label>
                                                                    </td>
                                                                    <td width="160px" align="left">
                                                                        <%--  <telerik:RadTextBox ID="rtbDOB" runat="server" TabIndex="7" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: center" Width="100px"
                                                                        Text='<%# Bind("BIRTH_DATE", "{0:MM-dd-yyyy}") %>'>
                                                                    </telerik:RadTextBox>--%>
                                                                        <telerik:RadDatePicker ID="rdpDOB" runat="server" Width="115px" AutoPostBack="false"
                                                                            DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy"
                                                                            MaxDate="01/01/3000" DbSelectedDate='<%# Bind("BIRTH_DATE") %>' DateInput-TabIndex="7">
                                                                        </telerik:RadDatePicker>
                                                                        <asp:Label ID="lblEDOB" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                        <asp:RequiredFieldValidator ID="rfvDOB" runat="server" ControlToValidate="rdpDOB"
                                                                            Font-Size="Smaller" ErrorMessage="Please select DOB" ForeColor="Red" ValidationGroup="valEmployee"
                                                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                    </td>
                                                                    <td width="95px" align="left">
                                                                        <asp:Label ID="lblMaritalStatus" runat="server" Text="Marital Status"></asp:Label>
                                                                    </td>
                                                                    <td>
                                                                        <%-- <telerik:RadTextBox ID="rtbMaritalStatus" Width="100px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("MARITAL_STATUS") %>'
                                                                        TabIndex="8">
                                                                    </telerik:RadTextBox>--%>
                                                                        <telerik:RadComboBox ID="rcbMaritalStatus" runat="server" Width="110px" AutoPostBack="false"
                                                                            SelectedValue='<%# Bind("MARITAL_STATUS") %>' TabIndex="8" OnClientKeyPressing="OnClientKeyPressing"
                                                                            Filter="StartsWith" MarkFirstMatch="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="Single" Value="SINGLE" />
                                                                                <telerik:RadComboBoxItem Text="Married" Value="MARRIED" />
                                                                                <telerik:RadComboBoxItem Text="Widowed" Value="WIDOWED" />
                                                                                <telerik:RadComboBoxItem Text="Divorced" Value="DIVORCED" />
                                                                                <telerik:RadComboBoxItem Text="Separated" Value="SEPARATED" />
                                                                                <telerik:RadComboBoxItem Text="Unknown" Value="UNKNOWN" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td width="100%" style="height: 20px" align="center" colspan="2">
                                                            <telerik:RadButton ID="imgSave" runat="server" Text="Save" CommandName="PerformInsert"
                                                                TabIndex="9" ToolTip="Save" ValidationGroup="valPreCerts" OnClientClicking="imgSave_OnClientClick">
                                                            </telerik:RadButton>
                                                            <telerik:RadButton ID="rtbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                                ToolTip="Cancel" TabIndex="10" OnClientClicking="rtbCancel_OnClientClicking">
                                                            </telerik:RadButton>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <table id="tblEmployee" runat="server" cellspacing="0">
                                                    <tr>
                                                        <td>
                                                            <table cellspacing="0">
                                                                <tr>
                                                                    <td width="20px" align="left">
                                                                        <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                                            ToolTip="Enter value for Find" OnClientClick="return imgFind_OnClientClicked(this);" />
                                                                    </td>
                                                                    <td width="50px" align="left">
                                                                        <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                                                    </td>
                                                                    <td width="110px" align="left">
                                                                        <telerik:RadTextBox ID="rtbSSN" runat="server" MaxLength="12" Width="100px" TabIndex="1"
                                                                            onkeydown="PreventBackSpaceTemp(this, event);" Text='<%# Bind("FID_SSN") %>'
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblrfvSSN" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                        <asp:RequiredFieldValidator ID="rfvPatientSSN" runat="server" ControlToValidate="rtbSSN"
                                                                            Font-Size="Smaller" ErrorMessage="Please enter SSN" ForeColor="Red" ValidationGroup="valEmployee"
                                                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                    </td>
                                                                    <td width="70px" align="left">
                                                                        <asp:Label ID="lblFirstName" runat="server" Text="First Name "></asp:Label>
                                                                    </td>
                                                                    <td width="160px" align="left">
                                                                        <telerik:RadTextBox ID="rtbFstName" runat="server" Width="150px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            Text='<%# Bind("FIRST_NAME") %>' Style="text-transform: uppercase" TabIndex="2"
                                                                            MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblFstName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                        <asp:RequiredFieldValidator ID="rfvFstName" runat="server" ControlToValidate="rtbFstName"
                                                                            Font-Size="Smaller" ErrorMessage="Please enter First Name" ForeColor="Red" ValidationGroup="valEmployee"
                                                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                    </td>
                                                                    <td width="30px" align="left">
                                                                        <asp:Label ID="lblMI" runat="server" Text="MI"></asp:Label>
                                                                    </td>
                                                                    <td width="60px" align="left">
                                                                        <telerik:RadTextBox ID="rtbMI" runat="server" Width="50px" Text='<%# Bind("MIDDLE_INITIAL") %>'
                                                                            MaxLength="10" Style="text-transform: uppercase" TabIndex="3" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                    <td width="70px" align="left">
                                                                        <asp:Label ID="lblLastName" runat="server" Text="Last Name "></asp:Label>
                                                                    </td>
                                                                    <td width="130px" align="left">
                                                                        <telerik:RadTextBox ID="rtbLastName" runat="server" Width="120px" Style="text-transform: uppercase"
                                                                            TabIndex="4" MaxLength="40" onkeydown="PreventBackSpaceTemp(this, event);" Text='<%# Bind("NAME") %>'
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblLname" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                        <asp:RequiredFieldValidator ID="rfvLastName" runat="server" ControlToValidate="rtbLastName"
                                                                            Font-Size="Smaller" ErrorMessage="Please enter Last Name" ForeColor="Red" ValidationGroup="valEmployee"
                                                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                    </td>
                                                                    <td width="50px" align="left">
                                                                        <asp:Label ID="lblSuffix" runat="server" Text="Suffix "></asp:Label>
                                                                    </td>
                                                                    <td width="60px" align="left">
                                                                        <%-- <telerik:RadTextBox ID="rtbSuffix" runat="server" Width="50px" TabIndex="5" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("SUFFIX") %>'>
                                                                    </telerik:RadTextBox>--%>
                                                                        <telerik:RadComboBox ID="rcbSuffix" runat="server" Width="50px" SelectedValue='<%# Bind("SUFFIX") %>'
                                                                            EmptyMessage="" AllowCustomText="true" TabIndex="5" OnClientKeyPressing="OnClientKeyPressing"
                                                                            Filter="StartsWith" MarkFirstMatch="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="II" Value="II" />
                                                                                <telerik:RadComboBoxItem Text="III" Value="III" />
                                                                                <telerik:RadComboBoxItem Text="IV" Value="IV" />
                                                                                <telerik:RadComboBoxItem Text="V" Value="V" />
                                                                                <telerik:RadComboBoxItem Text="VI" Value="VI" />
                                                                                <telerik:RadComboBoxItem Text="VII" Value="VII" />
                                                                                <telerik:RadComboBoxItem Text="VIII" Value="VIII" />
                                                                                <telerik:RadComboBoxItem Text="JR" Value="JR" />
                                                                                <telerik:RadComboBoxItem Text="SR" Value="SR" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td>
                                                            <table cellspacing="0">
                                                                <tr>
                                                                    <td width="20px" align="left">
                                                                        <%-- <asp:ImageButton ID="imgNew" runat="server" Height="18px" Width="18px" ToolTip="Add New Employee"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" />--%>
                                                                    </td>
                                                                    <td width="50px" align="left">
                                                                        <asp:Label ID="lblGender" runat="server" Width="100%" Text="Gender"></asp:Label>
                                                                    </td>
                                                                    <td width="110px" align="left">
                                                                        <%--<telerik:RadTextBox ID="rtbGender" Text='<%# IIF(Eval("GENDER")="M","Male","Female") %>'
                                                                        runat="server" Width="80px" TabIndex="6" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </telerik:RadTextBox>--%>
                                                                        <telerik:RadComboBox ID="rcbGender" runat="server" Width="100px" SelectedValue='<%# Bind("GENDER") %>'
                                                                            TabIndex="6" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="Male" Value="M" Selected="true" />
                                                                                <telerik:RadComboBoxItem Text="Female" Value="F" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </td>
                                                                    <td width="70px" align="left">
                                                                        <asp:Label ID="lblDOB" runat="server" Text="DOB"></asp:Label>
                                                                    </td>
                                                                    <td width="160px" align="left">
                                                                        <%-- <telerik:RadTextBox ID="rtbDOB" runat="server" TabIndex="7" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: center" Width="100px"
                                                                        Text='<%# Bind("BIRTH_DATE", "{0:MM-dd-yyyy}") %>'>
                                                                    </telerik:RadTextBox>--%>
                                                                        <telerik:RadDatePicker ID="rdpDOB" runat="server" Width="115px" AutoPostBack="false"
                                                                            DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy"
                                                                            MaxDate="01/01/3000" DbSelectedDate='<%# Bind("BIRTH_DATE") %>' DateInput-TabIndex="7">
                                                                        </telerik:RadDatePicker>
                                                                        <asp:Label ID="lblEDOB" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                        <asp:RequiredFieldValidator ID="rfvDOB" runat="server" ControlToValidate="rdpDOB"
                                                                            Font-Size="Smaller" ErrorMessage="Please select DOB" ForeColor="Red" ValidationGroup="valEmployee"
                                                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                    </td>
                                                                    <td width="95px" align="left">
                                                                        <asp:Label ID="lblMaritalStatus" runat="server" Text="Marital Status"></asp:Label>
                                                                    </td>
                                                                    <td>
                                                                        <%--<telerik:RadTextBox ID="rtbMaritalStatus" Width="100px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("MARITAL_STATUS") %>'
                                                                        TabIndex="8">
                                                                    </telerik:RadTextBox>--%>
                                                                        <telerik:RadComboBox ID="rcbMaritalStatus" runat="server" Width="110px" AutoPostBack="false"
                                                                            SelectedValue='<%# Bind("MARITAL_STATUS") %>' TabIndex="8" OnClientKeyPressing="OnClientKeyPressing"
                                                                            Filter="StartsWith" MarkFirstMatch="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="Single" Value="SINGLE" />
                                                                                <telerik:RadComboBoxItem Text="Married" Value="MARRIED" />
                                                                                <telerik:RadComboBoxItem Text="Widowed" Value="WIDOWED" />
                                                                                <telerik:RadComboBoxItem Text="Divorced" Value="DIVORCED" />
                                                                                <telerik:RadComboBoxItem Text="Separated" Value="SEPARATED" />
                                                                                <telerik:RadComboBoxItem Text="Unknown" Value="UNKNOWN" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td width="100%" style="height: 20px" align="center" colspan="2">
                                                            <telerik:RadButton ID="imgSave" runat="server" Text="Update" CommandName="Update"
                                                                TabIndex="9" ToolTip="Update" ValidationGroup="valPreCerts" OnClientClicking="imgSave_OnClientClick">
                                                            </telerik:RadButton>
                                                            <telerik:RadButton ID="rtbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                                ToolTip="Cancel" TabIndex="10" OnClientClicking="rtbCancel_OnClientClicking">
                                                            </telerik:RadButton>
                                                            <%--<telerik:RadButton ID="imgDelete" runat="server" Text="Delete" CommandName="Delete"
                                                            TabIndex="11" ToolTip="Delete" OnClientClicking="rbETDel_OnClientClicking">
                                                        </telerik:RadButton>--%>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </EditItemTemplate>
                                            <EmptyDataTemplate>
                                                <table id="tblEmployee" runat="server" cellspacing="0">
                                                    <tr>
                                                        <td>
                                                            <table cellspacing="0">
                                                                <tr>
                                                                    <td width="20px" align="left">
                                                                        <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                                            ToolTip="Search Employee" OnClientClick="return imgFind_OnClientClicked(this);" />
                                                                    </td>
                                                                    <td width="50px" align="left">
                                                                        <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                                                    </td>
                                                                    <td width="110px" align="left">
                                                                        <telerik:RadTextBox ID="rtbSSN" runat="server" MaxLength="12" Width="100px" ReadOnly="true"
                                                                            TabIndex="1" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblrfvSSN" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                        <asp:RequiredFieldValidator ID="rfvPatientSSN" runat="server" ControlToValidate="rtbSSN"
                                                                            Font-Size="Smaller" ErrorMessage="Please enter SSN" ForeColor="Red" ValidationGroup="valEmployee"
                                                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                    </td>
                                                                    <td width="70px" align="left">
                                                                        <asp:Label ID="lblFirstName" runat="server" Text="First Name "></asp:Label>
                                                                    </td>
                                                                    <td width="160px" align="left">
                                                                        <telerik:RadTextBox ID="rtbFstName" ReadOnly="true" runat="server" Width="150px"
                                                                            Style="text-transform: uppercase" TabIndex="2" MaxLength="40" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblFstName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                        <asp:RequiredFieldValidator ID="rfvFstName" runat="server" ControlToValidate="rtbFstName"
                                                                            Font-Size="Smaller" ErrorMessage="Please enter First Name" ForeColor="Red" ValidationGroup="valEmployee"
                                                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                    </td>
                                                                    <td width="30px" align="left">
                                                                        <asp:Label ID="lblMI" runat="server" Text="MI"></asp:Label>
                                                                    </td>
                                                                    <td width="60px" align="left">
                                                                        <telerik:RadTextBox ID="rtbMI" runat="server" ReadOnly="true" Width="50px" MaxLength="10"
                                                                            Style="text-transform: uppercase" TabIndex="3" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                    <td width="70px" align="left">
                                                                        <asp:Label ID="lblLastName" runat="server" Text="Last Name "></asp:Label>
                                                                    </td>
                                                                    <td width="130px" align="left">
                                                                        <telerik:RadTextBox ID="rtbLastName" runat="server" Width="120px" Style="text-transform: uppercase"
                                                                            TabIndex="4" MaxLength="40" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblLname" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                        <asp:RequiredFieldValidator ID="rfvLastName" runat="server" ControlToValidate="rtbLastName"
                                                                            Font-Size="Smaller" ErrorMessage="Please enter Last Name" ForeColor="Red" ValidationGroup="valEmployee"
                                                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                    </td>
                                                                    <td width="50px" align="left">
                                                                        <asp:Label ID="lblSuffix" runat="server" Text="Suffix "></asp:Label>
                                                                    </td>
                                                                    <td width="60px" align="left">
                                                                        <%--  <telerik:RadTextBox ID="rtbSuffix" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="50px" ReadOnly="true" TabIndex="5">
                                                                    </telerik:RadTextBox>--%>
                                                                        <telerik:RadComboBox ID="rcbSuffix" runat="server" Width="50px" SelectedValue='<%# Bind("SUFFIX") %>'
                                                                            EmptyMessage="" AllowCustomText="true" TabIndex="5" OnClientKeyPressing="OnClientKeyPressing"
                                                                            Filter="StartsWith" MarkFirstMatch="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="II" Value="II" />
                                                                                <telerik:RadComboBoxItem Text="III" Value="III" />
                                                                                <telerik:RadComboBoxItem Text="IV" Value="IV" />
                                                                                <telerik:RadComboBoxItem Text="V" Value="V" />
                                                                                <telerik:RadComboBoxItem Text="VI" Value="VI" />
                                                                                <telerik:RadComboBoxItem Text="VII" Value="VII" />
                                                                                <telerik:RadComboBoxItem Text="VIII" Value="VIII" />
                                                                                <telerik:RadComboBoxItem Text="JR" Value="JR" />
                                                                                <telerik:RadComboBoxItem Text="SR" Value="SR" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td>
                                                            <table cellspacing="0">
                                                                <tr>
                                                                    <td width="20px" align="left">
                                                                        <%--<asp:ImageButton ID="imgNew" runat="server" Height="18px" Width="18px" ToolTip="Add New Employee"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" />--%>
                                                                    </td>
                                                                    <td width="50px" align="left">
                                                                        <asp:Label ID="lblGender" runat="server" Text="Gender"></asp:Label>
                                                                    </td>
                                                                    <td width="110px" align="left">
                                                                        <%--  <telerik:RadTextBox ID="rtbGender" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="80px" ReadOnly="true" TabIndex="6">
                                                                    </telerik:RadTextBox>--%>
                                                                        <telerik:RadComboBox ID="rcbGender" runat="server" Width="100px" SelectedValue='<%# Bind("GENDER") %>'
                                                                            TabIndex="6" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="Male" Value="M" Selected="true" />
                                                                                <telerik:RadComboBoxItem Text="Female" Value="F" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </td>
                                                                    <td width="70px" align="left">
                                                                        <asp:Label ID="lblDOB" runat="server" Text="DOB"></asp:Label>
                                                                    </td>
                                                                    <td width="160px" align="left">
                                                                        <%-- <telerik:RadTextBox ID="rtbDOB" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="100px" TabIndex="7" ReadOnly="true">
                                                                    </telerik:RadTextBox>--%>
                                                                        <telerik:RadDatePicker ID="rdpDOB" runat="server" Width="115px" AutoPostBack="false"
                                                                            DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy"
                                                                            MaxDate="01/01/3000" DbSelectedDate='<%# Bind("BIRTH_DATE") %>' DateInput-TabIndex="7">
                                                                        </telerik:RadDatePicker>
                                                                        <asp:Label ID="lblEDOB" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                        <asp:RequiredFieldValidator ID="rfvDOB" runat="server" ControlToValidate="rdpDOB"
                                                                            Font-Size="Smaller" ErrorMessage="Please select DOB" ForeColor="Red" ValidationGroup="valEmployee"
                                                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                    </td>
                                                                    <td width="95px" align="left">
                                                                        <asp:Label ID="lblMaritalStatus" runat="server" Text="Marital Status"></asp:Label>
                                                                    </td>
                                                                    <td>
                                                                        <%--   <telerik:RadTextBox ID="rtbMaritalStatus" Width="100px" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" TabIndex="8">
                                                                    </telerik:RadTextBox>--%>
                                                                        <telerik:RadComboBox ID="rcbMaritalStatus" runat="server" Width="110px" AutoPostBack="false"
                                                                            SelectedValue='<%# Bind("MARITAL_STATUS") %>' TabIndex="8" OnClientKeyPressing="OnClientKeyPressing"
                                                                            Filter="StartsWith" MarkFirstMatch="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="Single" Value="SINGLE" />
                                                                                <telerik:RadComboBoxItem Text="Married" Value="MARRIED" />
                                                                                <telerik:RadComboBoxItem Text="Widowed" Value="WIDOWED" />
                                                                                <telerik:RadComboBoxItem Text="Divorced" Value="DIVORCED" />
                                                                                <telerik:RadComboBoxItem Text="Separated" Value="SEPARATED" />
                                                                                <telerik:RadComboBoxItem Text="Unknown" Value="UNKNOWN" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </EmptyDataTemplate>
                                            <ValidationSettings CommandsToValidate="PerformInsert, Update" ValidationGroup="vgEmployee" />
                                        </telerik:RadDataForm>
                                    </fieldset>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <%--<telerik:RadDataForm ID="rdfEmployment" runat="server" DataSourceCount="0" ResolvedRenderMode="Classic"
                        DataKeyNames="GRP_INS_ID" DataSourceID="edsEmpmnt">
                        <ItemTemplate>
                        </ItemTemplate>
                        <EditItemTemplate>
                            <table>
                                <tr>
                                    <td width="40px" align="right">
                                        <asp:ImageButton ID="imgNew" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/AddRecord.gif"
                                            CommandName="InitInsert" />
                                        <asp:ImageButton ID="imgAttachement" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                            Width="18px" ToolTip="Attachments" Height="18px" OnClientClick="return imgAttachement_OnClientClick(this);" />
                                    </td>
                                    <td>
                                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblAnnualSal" runat="server" Text="Annual Salary"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblHireDate" runat="server" Text="Hire Date"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="30px" align="right">
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbGrpNum" runat="server" TabIndex="52" onkeydown="PreventBackSpaceTemp(this, event);"
                                            Text='<%#Eval("GROUPS.GRP_NUM")%>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Width="180px">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbName" runat="server" TabIndex="52" Text='<%#Eval("GROUPS.NAME")%>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <telerik:RadNumericTextBox ID="rtbAnnualSalery" runat="server" MaxLength="12" NumberFormat-DecimalDigits="2"
                                            Text='<%# Bind("ANNUAL_SALARY") %>' NumberFormat-GroupSeparator="" TabIndex="53"
                                            Width="130px" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            EnabledStyle-HorizontalAlign="Right">
                                        </telerik:RadNumericTextBox>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbHireDate" runat="server" TabIndex="54" Width="100px" onkeydown="PreventBackSpaceTemp(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: center" Text='<%# Bind("HIRE_DATE", "{0:MM-dd-yyyy}")%>'>
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbTermDate" TabIndex="55" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" Style="text-align: center" Text='<%# Bind("TERMINATION_DATE", "{0:MM-dd-yyyy}")%>'>
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                            </table>
                        </EditItemTemplate>
                        <EmptyDataTemplate>
                            <table>
                                <tr>
                                    <td width="30px" align="right">
                                        <asp:ImageButton ID="imgEmptyAttachement" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                            Width="18px" ToolTip="Attachments" Height="18px" OnClientClick="return imgEmptyAttachement_OnClientClick(this);" />
                                    </td>
                                    <td>
                                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblAnnualSal" runat="server" Text="Annual Salary"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblHireDate" runat="server" Text="Hire Date"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="30px" align="right">
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbGrpNum" runat="server" ReadOnly="true" TabIndex="52" onkeydown="PreventBackSpaceTemp(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="180px">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbName" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                                            runat="server" ReadOnly="true" TabIndex="52" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <telerik:RadNumericTextBox ID="rtbAnnualSalery" runat="server" MaxLength="12" NumberFormat-DecimalDigits="2"
                                            NumberFormat-GroupSeparator="" TabIndex="53" ReadOnly="true" EnabledStyle-HorizontalAlign="Right"
                                            Width="130px">
                                        </telerik:RadNumericTextBox>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbHireDate" onkeydown="PreventBackSpaceTemp(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" ReadOnly="true" TabIndex="54"
                                            Width="100px">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbTermDate" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="55" ReadOnly="true" Width="100px">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                            </table>
                        </EmptyDataTemplate>
                        <ValidationSettings CommandsToValidate="PerformInsert, Update" ValidationGroup="vgEmployee" />
                    </telerik:RadDataForm>--%>
                    </td>
                </tr>
                <tr>
                    <td>
                        <%--<telerik:RadDataForm ID="rdfAddress" runat="server" DataSourceCount="0" ResolvedRenderMode="Classic"
                        DataKeyNames="ADD_ID, STATE" DataSourceID="edsAddress">
                        <ItemTemplate>
                        </ItemTemplate>
                        <EditItemTemplate>
                            <table>
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td width="30px" align="right">
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblAddress" runat="server" Text="Address"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblAddress2" runat="server" Text="Address2"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblCity" runat="server" Text="City"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="State" runat="server" Text="State"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblZip" runat="server" Text="Zip"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td width="20px" align="left">
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbAddress" runat="server" Style="text-transform: uppercase"
                                                        TabIndex="101" Width="260px" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        ReadOnly="true" Text='<%# Bind("ADDRESS_1")%>' MaxLength="60">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbAddress2" TabIndex="102" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" runat="server" Style="text-transform: uppercase"
                                                        Width="260px" Text='<%# Bind("ADDRESS_2")%>' MaxLength="60">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbCity" runat="server" Width="130px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" Style="text-transform: uppercase"
                                                        MaxLength="30" TabIndex="103" Text='<%# Bind("CITY")%>'>
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rcbTaxState" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" TabIndex="104" Text='<%# Eval("STATE") %>'
                                                        Width="50px">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbZip" runat="server" Width="110px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" TabIndex="105" MaxLength="10"
                                                        Text='<%# Bind("ZIP")%>'>
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td width="100%" style="height: 20px" align="center" colspan="2">
                                                    <telerik:RadButton ID="imgSave" runat="server" Text="Update" CommandName="Update"
                                                        TabIndex="75" ToolTip="Update" ValidationGroup="valPreCerts" OnClientClicking="imgSave_OnClientClick">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rtbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                        ToolTip="Cancel" TabIndex="76">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="imgDelete" runat="server" Text="Delete" CommandName="Delete"
                                                        TabIndex="77" ToolTip="Delete">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </EditItemTemplate>
                        <EmptyDataTemplate>
                            <table>
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td width="30px" align="right">
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblAddress" runat="server" Text="Address"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblAddress2" runat="server" Text="Address2"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblCity" runat="server" Text="City"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="State" runat="server" Text="State"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblZip" runat="server" Text="Zip"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td width="20px" align="left">
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbAddress" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" ReadOnly="true" Width="260px"
                                                        MaxLength="60" TabIndex="101">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbAddress2" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" Width="260px" MaxLength="60"
                                                        TabIndex="102">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbCity" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="130px" MaxLength="30" TabIndex="103">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbTaxState" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" TabIndex="104" Width="50px">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbZip" runat="server" Width="110px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" MaxLength="10" TabIndex="105">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </EmptyDataTemplate>
                        <ValidationSettings CommandsToValidate="PerformInsert, Update" ValidationGroup="vgEmployee" />
                    </telerik:RadDataForm>--%>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgGroupInsured" GroupPanelPosition="Top" AllowSorting="True"
                            Font-Size="8pt" PageSize="10" AllowPaging="true" Width="100%" TabIndex="6" runat="server"
                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" AllowAutomaticUpdates="True"
                            AllowAutomaticInserts="true" AllowAutomaticDeletes="true" DataSourceID="edsGroupInsured"
                            AllowFilteringByColumn="False">
                            <ValidationSettings CommandsToValidate="PerformInsert" ValidationGroup="vgGroupInsured" />
                            <ClientSettings EnablePostBackOnRowClick="true">
                                <ClientEvents OnCommand="rgGroupInsured_OnCommand" OnRowClick="radgrid_OnRowClick"
                                    OnRowSelecting="radgrid_OnRowSelecting" OnGridCreated="rgGroupInsured_OnGridCreated" />
                                <Selecting AllowRowSelect="True" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                            </ClientSettings>
                            <PagerStyle AlwaysVisible="false" Mode="NextPrevAndNumeric" />
                            <MasterTableView AutoGenerateColumns="False" EditMode="InPlace" DataKeyNames="GRP_INS_ID,GRP_ID,PAY_REP_LOC_ID" ClientDataKeyNames="GRP_INS_ID,GRP_ID,PAY_REP_LOC_ID"
                                CommandItemDisplay="Top" DataSourceID="edsGroupInsured" Width="100%" AllowMultiColumnSorting="True">
                                <CommandItemSettings AddNewRecordText="Add Employment" />
                                <CommandItemTemplate>
                                    <table id="tblCmItmTmplte" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Employment" OnClientClick="return rgGroupInsured_AddNewRecordButton_OnClientClick(this)"
                                                    CommandName="InitInsert" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" OnClientClick="return rgGroupInsured_AddNewRecordButton_OnClientClick(this)"
                                                    Text="Add Employment" SkinID="NoBold"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap;" width="70px">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CssClass="CheckSaveChanges"
                                                    CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="width: 63px; white-space: nowrap">
                                                <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CssClass="CheckSaveChanges"
                                                    CommandName="ShowFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 20px;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    CssClass="CheckSaveChanges" Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                        UniqueName="EditCommandColumn">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn ItemStyle-VerticalAlign="Top" UniqueName="Attachment"
                                        AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgAttachment" runat="server" ToolTip="Attachments" ImageUrl="~/Picture/paper_clip.png"
                                                Width="18px" Height="18px" />
                                        </ItemTemplate>
                                        <HeaderStyle VerticalAlign="Top" Wrap="false" Width="30px"></HeaderStyle>
                                        <ItemStyle HorizontalAlign="Center" Wrap="false" Width="30px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="GROUPS.GRP_NUM" FilterControlAltText="Filter GROUPS.GRP_NUM column"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Group Num"
                                        FilterControlWidth="70%" SortExpression="GROUPS.GRP_NUM" UniqueName="GROUPS.GRP_NUM">
                                        <InsertItemTemplate>
                                            <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                                TabIndex="501" SelectedValue='<%# Bind("GRP_ID") %>' Width="80%" DropDownWidth="400px"
                                                EnableLoadOnDemand="true" MarkFirstMatch="true" DataTextField="grp_num" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                OnClientDropDownClosed="rcbEmpGroup_OnClientDropDownClosed" Filter="StartsWith"
                                                OnClientItemsRequested="rcbGroup_OnClientItemsRequested" ChangeTextOnKeyBoardNavigation="true"
                                                AutoPostBack="false" HighlightTemplatedItems="true" AllowCustomText="true">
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
                                                <WebServiceSettings Path="EmployeePayrollInfo.aspx" Method="GetGroupsEmpPayrollInfo">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvGroup" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvGroup" runat="server" ControlToValidate="rcbGroup"
                                                ErrorMessage="Please select Group Num" ForeColor="Red" ValidationGroup="vgGroupInsured"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblGRP_NUM" SkinID="NoBold" runat="server" Text='<%# Eval("GROUPS.GRP_NUM") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Width="150px" HorizontalAlign="Center" />
                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="GROUPS.NAME" FilterControlAltText="Filter GROUPS.NAME column"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Name"
                                        FilterControlWidth="70%" SortExpression="GROUPS.NAME" UniqueName="GROUPS.NAME">
                                        <InsertItemTemplate>
                                            <asp:Label ID="lblGROUPSNAME" SkinID="NoBold" runat="server"></asp:Label>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblGROUPSNAME" SkinID="NoBold" runat="server" Text='<%# Eval("GROUPS.NAME") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Width="250px" HorizontalAlign="Center" />
                                        <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ANNUAL_SALARY" FilterControlAltText="Filter ANNUAL_SALARY column"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Annual Salary"
                                        DataType="System.Decimal" FilterControlWidth="70%" SortExpression="ANNUAL_SALARY"
                                        UniqueName="ANNUAL_SALARY">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rtbAnnualSalary" runat="server" MaxLength="10" NumberFormat-DecimalDigits="2"
                                                Text='<%# Bind("ANNUAL_SALARY") %>' TabIndex="501" Width="80%" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" EnabledStyle-HorizontalAlign="Right">
                                            </telerik:RadNumericTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblANNUAL_SALARY" SkinID="NoBold" runat="server" Text='<%# Eval("ANNUAL_SALARY", "{0:n2}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Width="130px" HorizontalAlign="Center" />
                                        <ItemStyle Width="130px" HorizontalAlign="Right" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="HIRE_DATE" DataType="System.DateTime" FilterControlAltText="Filter HIRE_DATE column"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Hire Date"
                                        FilterControlWidth="70%" SortExpression="HIRE_DATE" UniqueName="HIRE_DATE">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpHireDate" DateInput-DateFormat="MM-dd-yyyy" runat="server"
                                                DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" Width="100px" DbSelectedDate='<%# Bind("HIRE_DATE")%>'>
                                                <DateInput ID="diHireDate" runat="server" TabIndex="502">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblrfvHIRE_DATE" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvHIRE_DATE" runat="server" ControlToValidate="rdpHireDate"
                                                ErrorMessage="Please select Hire Date" ForeColor="Red" ValidationGroup="vgGroupInsured"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblHIRE_DATE" SkinID="NoBold" runat="server" Text='<%# Eval("HIRE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Width="150px" HorizontalAlign="Center" />
                                        <ItemStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                        FilterControlAltText="Filter TERMINATION_DATE column" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="EqualTo" HeaderText="Term Date" FilterControlWidth="70%"
                                        SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpTerminationDate" DateInput-DateFormat="MM-dd-yyyy"
                                                DateInput-ClientEvents-OnValueChanged="rdpTerminationDate_OnValueChanged" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                runat="server" Width="100px" DbSelectedDate='<%# Bind("TERMINATION_DATE")%>'>
                                                <DateInput ID="diTerminationDate" runat="server" TabIndex="503">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <%--  <br /><asp:CompareValidator ID="cvTermDate" runat="server" ControlToValidate="rdpTerminationDate"
                                            Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="vgGroupInsured"
                                            ForeColor="Red" Type="Date" ControlToCompare="rdpHireDate" ErrorMessage="To Date should be <br>greater than Hire Date"></asp:CompareValidator>--%>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblTERMINATION_DATE" SkinID="NoBold" runat="server" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Width="120px" HorizontalAlign="Center" />
                                        <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PORTAL_VIEW_FLAG" FilterControlAltText="Filter PORTAL_VIEW_FLAG column"
                                        HeaderText="Portal?" SortExpression="PORTAL_VIEW_FLAG" UniqueName="PORTAL_VIEW_FLAG">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbPortal" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("PORTAL_VIEW_FLAG").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbPortal_OnClientSelectedIndexChanged" Width="80%"
                                                Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbActive" runat="server">
                                                <script type="text/javascript">
                                                    function rcbPortal_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("PORTAL_VIEW_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("PORTAL_VIEW_FLAG", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="cbPortal" runat="server" Checked='<%# IIf(Eval("PORTAL_VIEW_FLAG") = "Y", "True", "False") %>'
                                                TabIndex="504" />
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="cbPortal" runat="server" Checked="true" TabIndex="504" />
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbPortal" runat="server" Checked='<%# IIf(Eval("PORTAL_VIEW_FLAG") = "Y", "True", "False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="60px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="REPORTING_LOCATIONS1.DESCRIPTION" FilterControlAltText="Filter REPORTING_LOCATIONS1.DESCRIPTION column" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                        HeaderText="Department" SortExpression="REPORTING_LOCATIONS1.DESCRIPTION" UniqueName="REPORTING_LOCATIONS1.DESCRIPTION">
                                        <EditItemTemplate>
                                            <telerik:RadDropDownTree ID="rddtPayReportingLocation" runat="server" DataFieldID="pay_rep_loc_id" DataFieldParentID="parent_rep_loc_id"
                                                DataTextField="description" DataValueField="rep_loc_code" TextMode="FullPath" SelectedValue='<%# Bind("PAY_REP_LOC_ID") %>' AutoPostBack="false"
                                                OnClientDropDownOpened="rddtPayReportingLocation_OnClientDropDownOpened" OnClientDropDownClosed="rddtPayReportingLocation_OnClientDropDownClosed"
                                                ExpandNodeOnSingleClick="true" CheckBoxes="SingleCheck" DropDownSettings-Width="50%"
                                                OnNodeDataBound="rddtPayReportingLocation_NodeDataBound" OnClientLoad="rddtPayReportingLocation_OnClientLoad"
                                                OnClientEntryAdding="rddtPayReportingLocation_OnClientEntryAdding" OnClientEntryAdded="triggerValidation" OnClientEntryRemoved="triggerValidation" OnClientEntryRemoving="rddtPayReportingLocation_OnClientEntryRemoving">
                                            </telerik:RadDropDownTree>
                                            <asp:Label ID="lblcvPayReportingLocation" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                             <asp:CustomValidator runat="server" ID="cvPayReportingLocation" ClientValidationFunction="validatePage" ValidationGroup="vgGroupInsured" Display="Dynamic"
                                                ErrorMessage="Please select Department" ForeColor="Red"></asp:CustomValidator>                                            
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblREP_LOC" SkinID="NoBold" runat="server" Text='<%# Eval("REPORTING_LOCATIONS1.DESCRIPTION") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                        UniqueName="DeleteCommandColumn" ConfirmTextFields="GROUPS.GRP_NUM" ConfirmTextFormatString="Are you sure you want to delete the Grp Num- {0}?">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                            <HeaderStyle Font-Bold="True"></HeaderStyle>
                            <ItemStyle VerticalAlign="Top"></ItemStyle>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsGroupInsured" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                            EnableInsert="true" EnableDelete="true" EnableFlattening="False" EnableUpdate="True"
                            EntitySetName="GROUP_INSURED" Include="GROUPS,EMP_PAYROLL_INFO,REPORTING_LOCATIONS1" OrderBy="
                            CASE WHEN ANYELEMENT(SELECT VALUE(r.EMPLOYEE_STATUS) FROM it.EMP_PAYROLL_INFO as r WHERE r.grp_ins_id = it.grp_ins_id AND r.EMPLOYEE_STATUS = 'ACTIVE') IS NOT NULL THEN
                                    1
                                ELSE
                                    2 
                                END,it.TERMINATION_DATE DESC, it.HIRE_DATE DESC, it.GROUPS.NAME">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="hfPtyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                                <asp:Parameter Name="COBRA_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="PORTAL_VIEW_FLAG" DbType="String" DefaultValue="Y" />
                                <asp:Parameter Name="COBRA_SUBSIDY_FLAG" DbType="String" DefaultValue="N" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:Parameter Name="PORTAL_VIEW_FLAG" DbType="String" />
                                <asp:ControlParameter ControlID="hfPayRepLocID" Name="PAY_REP_LOC_ID" DbType="Int32" PropertyName="Value" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgAddress" GroupPanelPosition="Top" AllowSorting="True" Font-Size="8pt"
                            PageSize="10" AllowPaging="true" Width="100%" TabIndex="6" runat="server" AllowAutomaticDeletes="True"
                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" AllowAutomaticInserts="True"
                            AllowAutomaticUpdates="True" DataSourceID="edsAddresses" AllowFilteringByColumn="False">
                            <ValidationSettings ValidationGroup="vgAddress" />
                            <ClientSettings EnablePostBackOnRowClick="true">
                                <ClientEvents OnCommand="rgAddress_OnCommand" OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting"
                                    OnGridCreated="rgAddress_OnGridCreated" />
                                <Selecting AllowRowSelect="True" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                            </ClientSettings>
                            <PagerStyle AlwaysVisible="false" Mode="NextPrevAndNumeric" />
                            <MasterTableView AutoGenerateColumns="False" EditMode="InPlace" ClientDataKeyNames="STATE"
                                DataKeyNames="ADD_ID, STATE" CommandItemDisplay="Top" DataSourceID="edsAddresses"
                                Width="100%" AllowMultiColumnSorting="True">
                                <CommandItemSettings AddNewRecordText="Add Address" />
                                <CommandItemTemplate>
                                    <table id="tblCmItmTmplte" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Address" OnClientClick="return rgAddress_AddNewRecordButton_OnClientClick(this)"
                                                    CommandName="InitInsert" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Address"
                                                    OnClientClick="return rgAddress_AddNewRecordButton_OnClientClick(this)" SkinID="NoBold"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap;" width="70px">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CssClass="CheckSaveChanges"
                                                    CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="width: 63px; white-space: nowrap">
                                                <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CssClass="CheckSaveChanges"
                                                    CommandName="ShowFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    CssClass="CheckSaveChanges" Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                        UniqueName="EditCommandColumn">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="ADDRESS_1" FilterControlAltText="Filter ADDRESS_1 column"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Address"
                                        FilterControlWidth="50%" SortExpression="ADDRESS_1" UniqueName="ADDRESS_1">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbAddress" runat="server" MaxLength="60" Text='<%# Bind("ADDRESS_1") %>'
                                                Style="text-transform: uppercase" TextMode="MultiLine" TabIndex="501" Width="90%"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvAddress" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvAddress" runat="server" ControlToValidate="rtbAddress"
                                                ErrorMessage="Please enter Address" ForeColor="Red" ValidationGroup="vgAddress"
                                                Display="Dynamic">
                                            </asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblADDRESS_1" SkinID="NoBold" runat="server" Text='<%# Eval("ADDRESS_1") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Width="200px" HorizontalAlign="Center" />
                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ADDRESS_2" FilterControlAltText="Filter ADDRESS_2 column"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Address2"
                                        FilterControlWidth="50%" SortExpression="ADDRESS_2" UniqueName="ADDRESS_2">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbAddress2" runat="server" MaxLength="60" Text='<%# Bind("ADDRESS_2") %>'
                                                Style="text-transform: uppercase" TextMode="MultiLine" TabIndex="502" Width="90%"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblADDRESS_2" SkinID="NoBold" runat="server" Text='<%# Eval("ADDRESS_2") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Width="200px" HorizontalAlign="Center" />
                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CITY" FilterControlAltText="Filter CITY column"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="City"
                                        FilterControlWidth="50%" SortExpression="CITY" UniqueName="CITY">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbCity" runat="server" MaxLength="30" Text='<%# Bind("CITY") %>'
                                                Style="text-transform: uppercase" TabIndex="503" Width="90%" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvCity" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvCity" runat="server" ControlToValidate="rtbCity"
                                                ErrorMessage="Please enter City" ForeColor="Red" ValidationGroup="vgAddress"
                                                Display="Dynamic">
                                            </asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblCITY" SkinID="NoBold" runat="server" Text='<%# Eval("CITY") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Width="130px" HorizontalAlign="Center" />
                                        <ItemStyle Width="130px" HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="STATE" FilterControlAltText="Filter STATE column"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="State"
                                        FilterControlWidth="50%" SortExpression="STATE" UniqueName="STATE">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbState" runat="server" DataTextField="STATE_CODE" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                OnClientDropDownClosed="ComboBoxClear_OnClientDropDownClosed" OnClientKeyPressing="OnClientKeyPressing"
                                                SelectedValue='<%# Bind("STATE") %>' AppendDataBoundItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                HighlightTemplatedItems="true" MarkFirstMatch="true" DataValueField="STATE_CODE"
                                                DataSourceID="sdsPayrollStates" EmptyMessage="Select" Filter="StartsWith" TabIndex="504"
                                                DropDownWidth="320px" Width="80%">
                                                <Items>
                                                </Items>
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblHdrClientState" runat="server" Text="State Code"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px;" align="left">
                                                                <asp:Label ID="lblHdrClientStateName" runat="server" Text="State Name"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;">
                                                                <asp:Label ID="lblState" runat="server" SkinID="NoBold" Text='<%# Eval("STATE_CODE") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 200px;">
                                                                <asp:Label ID="lblStateName" runat="server" SkinID="NoBold" Text='<%# Eval("STATE_NAME") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvState" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvState" runat="server" ControlToValidate="rcbState"
                                                ErrorMessage="Please select State" ForeColor="Red" ValidationGroup="vgAddress"
                                                Display="Dynamic">
                                            </asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblSTATE" SkinID="NoBold" runat="server" Text='<%# Eval("STATE") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Width="70px" HorizontalAlign="Center" />
                                        <ItemStyle Width="70px" HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ZIP" FilterControlAltText="Filter ZIP column"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Zip"
                                        FilterControlWidth="50%" SortExpression="ZIP" UniqueName="ZIP">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbZip" runat="server" MaxLength="10" Text='<%# Bind("ZIP") %>'
                                                Style="text-transform: uppercase" TabIndex="505" Width="80%" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvZip" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvZip" runat="server" ControlToValidate="rtbZip"
                                                ErrorMessage="Please enter Zip" ForeColor="Red" ValidationGroup="vgAddress" Display="Dynamic">
                                            </asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblZIP" SkinID="NoBold" runat="server" Text='<%# Eval("ZIP") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Width="80px" HorizontalAlign="Center" />
                                        <ItemStyle Width="80px" HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                                        FilterControlWidth="70%" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                        HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" Culture="en-US" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'
                                                Width="100px">
                                                <DateInput ID="diEffDate" runat="server" TabIndex="506" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblrfvEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="EffDate" runat="server" ControlToValidate="rdpEffDate"
                                                ErrorMessage="Please enter Eff Date" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                                        AutoPostBackOnFilter="true" HeaderText="Active?" SortExpression="ACTIVE_FLAG"
                                        UniqueName="ACTIVE_FLAG">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbActive" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbActive_OnClientSelectedIndexChanged" Width="80%"
                                                Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbActive" runat="server">
                                                <script type="text/javascript">
                                                    function rcbActive_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="cbActiveFlag" runat="server" Checked='<%# IIf(Eval("ACTIVE_FLAG") = "Y", "True", "False") %>'
                                                TabIndex="507" />
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="cbActiveFlag" runat="server" Checked="true" />
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbActive" runat="server" Checked='<%# IIf(Eval("ACTIVE_FLAG") = "Y", "True", "False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="100px"
                                            Font-Bold="true" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                        FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                        FilterControlWidth="70%" SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpTermDate" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Culture="en-US"
                                                DbSelectedDate='<%# Bind("TERMINATION_DATE") %>' Width="100px">
                                                <DateInput ID="diTermDate" TabIndex="508" runat="server" DateFormat="MM-dd-yyyy"
                                                    DisplayDateFormat="MM-dd-yyyy">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <br />
                                            <asp:CompareValidator ID="cvTermDate" runat="server" ControlToValidate="rdpTermDate"
                                                Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="vgAddress" ForeColor="Red"
                                                Type="Date" ControlToCompare="rdpEffDate" ErrorMessage="To Date should be <br>greater than Eff Date"></asp:CompareValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                        UniqueName="DeleteCommandColumn" ConfirmTextFields="ADDRESS_1" ConfirmTextFormatString="Are you sure you want to delete the Address- {0}?">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                            <HeaderStyle Font-Bold="True"></HeaderStyle>
                            <ItemStyle VerticalAlign="Top"></ItemStyle>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfMakeReadOnlyPage" runat="server" Value="False" />
                        <asp:HiddenField ID="hfPtyID" runat="server" />
                        <%-- <asp:HiddenField ID="hfPtySelID" runat="server" />--%>
                        <asp:HiddenField ID="hfGrpInsID" runat="server" />
                        <%--  <asp:HiddenField ID="hfAddId" runat="server" />--%>
                        <asp:HiddenField ID="hfStateCode" runat="server" />
                        <asp:HiddenField ID="hfParamID" runat="server" />
                        <%-- <asp:HiddenField ID="hfParamValID" runat="server" />
                    <asp:HiddenField ID="hfParamName" runat="server" />--%>
                        <asp:HiddenField ID="hfSaveChanges" runat="server" />
                        <asp:HiddenField ID="hfEmpPayInfoID" runat="server" />
                        <asp:HiddenField ID="hfGrpID" runat="server" />
                        <asp:HiddenField ID="hfPlanParticipantCnt" runat="server" />
                        <asp:HiddenField ID="hfLeaveEffDate" runat="server" />
                        <asp:HiddenField ID="hfClientPayInfoId" runat="server" />
                        <asp:HiddenField ID="hfReportingLocationID" runat="server" />
                        <asp:HiddenField ID="hfPayRepLocID" runat="server" />
                        <asp:HiddenField ID="hfGrpRepLocID" runat="server" />
                        <asp:Button ID="btnRebind" runat="server" Style="display: none" />
                        <asp:Button ID="btnAttch" runat="server" Style="display: none" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadTabStrip ID="rtsEmpPayroll" runat="server" SelectedIndex="0" MultiPageID="rmpEmpPayroll"
                            OnClientTabSelecting="rtsEmpPayroll_OnClientTabSelecting" AutoPostBack="true"
                            ResolvedRenderMode="Classic">
                            <Tabs>
                                <telerik:RadTab Text="Payroll" PageViewID="rpvPayroll" Selected="True">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Rates" PageViewID="rpvRates">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Earnings" PageViewID="rpvEarnings">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Deductions" PageViewID="rpvDeduction">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Fed Filing" PageViewID="rpvEmpFed">
                                </telerik:RadTab>
                                <telerik:RadTab Text="State/ Local" PageViewID="rpvEmpState">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Deposit" PageViewID="rpvDeposit">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Leave" PageViewID="rpvLeave">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Predecessor Wages" PageViewID="rpvPredecessorWages" Value="Predecessor">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                        <telerik:RadMultiPage ID="rmpEmpPayroll" runat="server" RenderSelectedPageOnly="true"
                            Width="100%" SelectedIndex="0">
                            <telerik:RadPageView ID="rpvPayroll" runat="server">
                                <telerik:RadGrid ID="rgPayroll" runat="server" Width="500px" AllowAutomaticDeletes="True"
                                    DataSourceID="edsPayroll" AllowAutomaticUpdates="True" AllowSorting="true">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="rgPayroll_OnGridCreated" OnCommand="rgPayroll_OnCommand"
                                            OnRowClick="radgrid_OnRowClick" />
                                    </ClientSettings>
                                    <ValidationSettings ValidationGroup="rgPayroll" />
                                    <MasterTableView EditMode="InPlace" DataKeyNames="EMP_PAY_INFO_ID" DataSourceID="edsPayroll"
                                        AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                        <CommandItemSettings ShowAddNewRecordButton="false" RefreshText="" />
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter PayrollEdit column"
                                                UpdateText="Update" UniqueName="PayrollEdit">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="FILING_STATUS_TYPE" FilterControlAltText="Filter FILING_STATUS_TYPE column"
                                                HeaderText="Filing" SortExpression="FILING_STATUS_TYPE" UniqueName="FILING_STATUS_TYPE"
                                                FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbFiling" runat="server" Width="110px" AutoPostBack="false"
                                                        SelectedValue='<%# Bind("FILING_STATUS_TYPE") %>' TabIndex="200" OnClientKeyPressing="OnClientKeyPressing"
                                                        Filter="StartsWith" MarkFirstMatch="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="" Value="" />
                                                            <telerik:RadComboBoxItem Text="W2" Value="W2" />
                                                            <telerik:RadComboBoxItem Text="1099" Value="1099" />
                                                            <telerik:RadComboBoxItem Text="1099-MISC" Value="1099-MISC" />
                                                            <telerik:RadComboBoxItem Text="1099-NEC" Value="1099-NEC" />
                                                            <telerik:RadComboBoxItem Text="NOTW2/1099" Value="NOTW2/1099" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblErrFiling" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvFiling" runat="server" Display="Dynamic" ForeColor="Red"
                                                        ControlToValidate="rcbFiling" ValidationGroup="rgPayroll" ErrorMessage="Please select Filing"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblcode" runat="server" SkinID="NoBold" Text='<%# Eval("FILING_STATUS_TYPE") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                    Width="230px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                    Width="230px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="OWNER_FLAG" HeaderText="Owner?" SortExpression="OWNER_FLAG" UniqueName="OWNER_FLAG">
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbOwnerFlag" runat="server" Checked='<%# IIf(Eval("OWNER_FLAG") = "Y", "True", "False") %>'
                                                        TabIndex="504" />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbOwnerFlag" runat="server" Checked='<%# IIf(Eval("OWNER_FLAG") = "Y", "True", "False") %>'
                                                        Enabled="false" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="60px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </telerik:RadPageView>
                            <%-- Added Rates tab - done by Reshma.R on 11-17-2016--%>
                            <telerik:RadPageView ID="rpvRates" runat="server">
                                <table>
                                    <tr style="vertical-align: top">
                                        <td>
                                            <telerik:RadGrid ID="rgRate" runat="server" AllowAutomaticDeletes="True" DataSourceID="edsRate"
                                                AllowFilteringByColumn="false" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                                Width="450px" AllowSorting="true">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgRates_OnGridCreated" OnCommand="rgRates_OnCommand"
                                                        OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                                </ClientSettings>
                                                <ValidationSettings ValidationGroup="vgRates" />
                                                <MasterTableView EditMode="InPlace" DataKeyNames="EMP_ADD_RATE_ID" DataSourceID="edsRate"
                                                    AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                    <CommandItemTemplate>
                                                        <table id="tblCmItmTmplte" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" ToolTip="Add Rate" OnClientClick="return imgAddFed_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddFed_OnClientClick(this);"
                                                                        CommandName="InitInsert" Text="Add Rate" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;" width="70px">
                                                                    <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CssClass="CheckSaveChanges"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="width: 63px; white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CssClass="CheckSaveChanges"
                                                                        CommandName="ShowFilter"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" CssClass="CheckSaveChanges" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter RateEdit column"
                                                            InsertText="Save" UpdateText="Update" UniqueName="RateEdit">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="CLIENT_RATE_SCHEDULES.DESCRIPTION" FilterControlAltText="Filter CLIENT_RATE_SCHEDULES.DESCRIPTION column"
                                                            AutoPostBackOnFilter="true" HeaderText="Hourly Rate" DataType="System.String"
                                                            FilterControlWidth="70%" SortExpression="CLIENT_RATE_SCHEDULES.DESCRIPTION" UniqueName="CLIENT_RATE_SCHEDULES.DESCRIPTION">
                                                            <InsertItemTemplate>
                                                                <telerik:RadComboBox ID="rcbHourlyRate" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                                    TabIndex="300" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                                    OnClientKeyPressing="OnClientKeyPressing" DataSourceID="sdsClientRateSchedules"
                                                                    EmptyMessage="Select" Width="80%" DataTextField="DESCRIPTION" DataValueField="cli_rate_sch_id">
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblHourlyRate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvHourlyRate" runat="server" ControlToValidate="rcbHourlyRate"
                                                                    ErrorMessage="Please select Hourly Rate" Display="Dynamic" ForeColor="Red" ValidationGroup="vgRates"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblDescription" SkinID="NoBold" runat="server" Text='<%# Eval("CLIENT_RATE_SCHEDULES.DESCRIPTION") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDescription" SkinID="NoBold" runat="server" Text='<%# Eval("CLIENT_RATE_SCHEDULES.DESCRIPTION") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="AMOUNT" FilterControlAltText="Filter AMOUNT column"
                                                            AutoPostBackOnFilter="true" HeaderText="Amount" DataType="System.Decimal" FilterControlWidth="70%"
                                                            SortExpression="AMOUNT" UniqueName="AMOUNT">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbAmount" MaxLength="9" TabIndex="301" Text='<%# Bind("AMOUNT") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" NumberFormat-DecimalDigits="2"
                                                                    runat="server" Type="Number" Style="text-align: right;">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblHourlyAmount" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvHourlyAmount" runat="server" ControlToValidate="rntbAmount"
                                                                    ErrorMessage="Please enter Amount" Display="Dynamic" ForeColor="Red" ValidationGroup="vgRates"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblHourlyAmount" SkinID="NoBold" runat="server" Text='<%#String.Format("{0:n2}", Eval("AMOUNT")) %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="right" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Hourly Rate - {0}?"
                                                            FilterControlAltText="Filter column column" UniqueName="RateDeleteColumn" ConfirmTextFields="CLIENT_RATE_SCHEDULES.DESCRIPTION">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsRate" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="EMP_ADDITIONAL_RATES" Include="CLIENT_RATE_SCHEDULES">
                                                <InsertParameters>
                                                    <asp:Parameter Name="CLI_RATE_SCH_ID" DbType="Int32" />
                                                </InsertParameters>
                                            </asp:EntityDataSource>
                                            <asp:SqlDataSource ID="sdsClientRateSchedules" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT 
                                                     crsv.cli_rate_sch_id                                                   
                                                   , crsv.description
                                                   , crsv.rate_seq
                                            FROM 
                                                    client_rate_schedule_view crsv
                                                    
                                            WHERE 
                                                   rate_seq BETWEEN 2 
                                                   AND 
                                                    (
                                                        SELECT 
                                                            no_of_rates 
                                                        FROM 
                                                            client_payroll_info 
                                                        WHERE 
                                                            client_pay_info_id = (SELECT
                                                                                          client_pay_info_id
                                                                                    FROM
                                                                                          emp_payroll_info
                                                                                    WHERE
                                                                                           GRP_INS_ID = :P_GRP_INS_ID ) )  
                                                            AND NOT EXISTS(SELECT 1 FROM emp_additional_rates WHERE cli_rate_sch_id = crsv.cli_rate_sch_id 
                                                            AND emp_pay_info_id=:P_EMP_PAY_INFO_ID)
                                            ORDER BY
                                                    crsv.rate_seq ">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="hfEmpPayInfoID" Name="P_EMP_PAY_INFO_ID" Type="Int32"
                                                        PropertyName="Value" />
                                                    <asp:ControlParameter ControlID="hfGrpInsID" Name="P_GRP_INS_ID" DbType="Int32" PropertyName="Value" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                        <td>
                                            <telerik:RadGrid ID="rgUnitRate" runat="server" AllowAutomaticDeletes="True" DataSourceID="edsUnitRate"
                                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" Width="450px" AllowSorting="true">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgRates_OnGridCreated" OnCommand="rgRates_OnCommand"
                                                        OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                                </ClientSettings>
                                                <ValidationSettings ValidationGroup="vgRates" />
                                                <MasterTableView EditMode="InPlace" DataKeyNames="EMP_ADD_RATE_ID" DataSourceID="edsUnitRate"
                                                    AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                    <CommandItemTemplate>
                                                        <table id="tblCmItmTmplte" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" ToolTip="Add Unit Rate" OnClientClick="return imgAddFed_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddFed_OnClientClick(this);"
                                                                        CommandName="InitInsert" Text="Add Unit Rate" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;" width="70px">
                                                                    <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CssClass="CheckSaveChanges"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="width: 63px; white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CssClass="CheckSaveChanges"
                                                                        CommandName="ShowFilter"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" CssClass="CheckSaveChanges" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter UnitRatesEdit column"
                                                            InsertText="Save" UpdateText="Update" UniqueName="UnitRatesEdit">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="CLIENT_EARNINGS.EARNINGS.EARNING_CODE" FilterControlAltText="Filter CLIENT_EARNINGS.EARNINGS.EARNING_CODE column"
                                                            AutoPostBackOnFilter="true" HeaderText="Earning" DataType="System.String" FilterControlWidth="70%"
                                                            SortExpression="CLIENT_EARNINGS.EARNINGS.EARNING_CODE" UniqueName="CLIENT_EARNINGS.EARNINGS.EARNING_CODE">
                                                            <InsertItemTemplate>
                                                                <telerik:RadComboBox ID="rcbUnitRate" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                                    HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                                    EmptyMessage="Select" TabIndex="300" Width="80%" DataSourceID="sdsClientEarningsView"
                                                                    DataTextField="EARNING_CODE" DataValueField="CLIENT_EARNING_ID">
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblUnitRate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvUnitRate" runat="server" ControlToValidate="rcbUnitRate"
                                                                    ErrorMessage="Please select Earning" Display="Dynamic" ForeColor="Red" ValidationGroup="vgRates"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblEarningCode" SkinID="NoBold" runat="server" Text='<%# Eval("CLIENT_EARNINGS.EARNINGS.EARNING_CODE") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEarningCode" SkinID="NoBold" runat="server" Text='<%# Eval("CLIENT_EARNINGS.EARNINGS.EARNING_CODE") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="AMOUNT" FilterControlAltText="Filter AMOUNT column"
                                                            AutoPostBackOnFilter="true" HeaderText="Amount" DataType="System.Decimal" FilterControlWidth="70%"
                                                            SortExpression="AMOUNT" UniqueName="AMOUNT">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbUnitRateAmount" MaxLength="9" TabIndex="301" Text='<%# Bind("AMOUNT") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" NumberFormat-DecimalDigits="2"
                                                                    runat="server" Type="Number" Style="text-align: right;">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblRateAmount" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvUnitRateAmount" runat="server" ControlToValidate="rntbUnitRateAmount"
                                                                    ErrorMessage="Please enter Amount" Display="Dynamic" ForeColor="Red" ValidationGroup="vgRates"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblRateAmount" SkinID="NoBold" runat="server" Text='<%#String.Format("{0:n2}", Eval("AMOUNT")) %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="right" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the UnitRate - {0}?"
                                                            FilterControlAltText="Filter column column" UniqueName="UnitRatesDeleteColumn"
                                                            ConfirmTextFields="CLIENT_EARNINGS.EARNINGS.EARNING_CODE">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsUnitRate" runat="server" DefaultContainerName="PayWorkEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="EMP_ADDITIONAL_RATES" Include="CLIENT_EARNINGS.EARNINGS">
                                                <InsertParameters>
                                                    <asp:Parameter Name="CLIENT_EARNING_ID" DbType="Int32" />
                                                </InsertParameters>
                                            </asp:EntityDataSource>
                                            <asp:SqlDataSource ID="sdsClientEarningsView" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT
                                                                csev.client_earning_id
                                                                ,csev.earning_code
                                                                ,csev.client_earning_desc
                                                                ,csev.data_type
                                                                ,csev.description
                                                                ,csev.include_in_addl_check_flag
                                                                ,csev.in_out_earn_flag
                                                          FROM
	                                                            client_earnings_view csev
                                                          WHERE
                                                                grp_id=:P_GRP_ID 
                                                                AND data_type = 'UNITS'  
                                                                AND NOT EXISTS
                                                                             (SELECT 1 FROM emp_additional_rates
                                                                                WHERE
                                                                                    client_earning_id = csev.client_earning_id 
                                                                                AND 
                                                                                    emp_pay_info_id=:P_EMP_PAY_INFO_ID)">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="hfEmpPayInfoID" Name="P_EMP_PAY_INFO_ID" Type="Int32"
                                                        PropertyName="Value" />
                                                    <asp:ControlParameter ControlID="hfGrpID" Name="P_GRP_ID" Type="Int32" PropertyName="Value" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="2">
                                            <telerik:RadGrid ID="rgBaseRateHistory" runat="server" AllowAutomaticDeletes="True"
                                                DataSourceID="edsBaseRateHistory" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                                Width="908px" AllowSorting="true">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgRates_OnGridCreated" OnCommand="rgBaseRateHistory_OnCommand"
                                                        OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                                </ClientSettings>
                                                <ValidationSettings ValidationGroup="vgRateHistory" />
                                                <MasterTableView EditMode="InPlace" DataKeyNames="PAY_RATE_HISTORY_ID" DataSourceID="edsBaseRateHistory"
                                                    AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                    <CommandItemTemplate>
                                                        <table id="tblRateHistCmdItem" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" ToolTip="Add Rate History" OnClientClick="return imgAddFed_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddFed_OnClientClick(this);"
                                                                        CommandName="InitInsert" Text="Add Rate History" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;" width="70px">
                                                                    <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CssClass="CheckSaveChanges"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="width: 63px; white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CssClass="CheckSaveChanges"
                                                                        CommandName="ShowFilter"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" CssClass="CheckSaveChanges" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter UnitRatesEdit column"
                                                            InsertText="Save" UpdateText="Update" UniqueName="RateHistoryEdit">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="BASE_RATE" FilterControlAltText="Filter BASE_RATE column"
                                                            AutoPostBackOnFilter="true" HeaderText="Base Rate" DataType="System.Decimal"
                                                            FilterControlWidth="70%" SortExpression="BASE_RATE" UniqueName="BASE_RATE">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbBaseRate" MaxLength="9" TabIndex="351" Text='<%# Bind("BASE_RATE") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" NumberFormat-DecimalDigits="2"
                                                                    runat="server" Type="Number" Style="text-align: right;">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblBaseRateMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvBaseRate" runat="server" ControlToValidate="rntbBaseRate"
                                                                    ErrorMessage="Please enter Rate" Display="Dynamic" ForeColor="Red" ValidationGroup="vgRateHistory"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblBaseRate" SkinID="NoBold" runat="server" Text='<%#String.Format("{0:n2}", Eval("BASE_RATE")) %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="right" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="RATE_TYPE" FilterControlAltText="Filter RATE_TYPE column"
                                                            AutoPostBackOnFilter="true" HeaderText="Rate Type" DataType="System.String" FilterControlWidth="70%"
                                                            SortExpression="RATE_TYPE" UniqueName="RATE_TYPE">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbRateType" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                                    HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                                    TabIndex="352" Width="80%" SelectedValue='<%# Bind("RATE_TYPE") %>'>
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="HOURLY" Value="HOURLY" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="SALARY" Value="SALARY" />
                                                                        <telerik:RadComboBoxItem Text="COMMISSION" Value="COMMISSION" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblRateTypeMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvRateType" runat="server" ControlToValidate="rcbRateType"
                                                                    ErrorMessage="Please select Type" Display="Dynamic" ForeColor="Red" ValidationGroup="vgRateHistory"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEarningCode" SkinID="NoBold" runat="server" Text='<%#String.Format("{0:n2}", Eval("RATE_TYPE")) %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                            AutoPostBackOnFilter="true" HeaderText="Eff Date" DataType="System.DateTime"
                                                            FilterControlWidth="70%" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE">
                                                            <EditItemTemplate>
                                                                <telerik:RadDatePicker ID="rdpEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                    DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" Culture="en-US" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'
                                                                    Width="100px">
                                                                    <DateInput ID="diEffDate" runat="server" TabIndex="353" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblEffDateMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                                                    ErrorMessage="Please select Eff Date" Display="Dynamic" ForeColor="Red" ValidationGroup="vgRateHistory"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="END_DATE" FilterControlAltText="Filter END_DATE column"
                                                            AutoPostBackOnFilter="true" HeaderText="End Date" DataType="System.DateTime"
                                                            FilterControlWidth="70%" SortExpression="END_DATE" UniqueName="END_DATE">
                                                            <EditItemTemplate>
                                                                <telerik:RadDatePicker ID="rdpEndDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                    DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" Culture="en-US" DbSelectedDate='<%# Bind("END_DATE") %>'
                                                                    Width="100px">
                                                                    <DateInput ID="diEndDate" runat="server" TabIndex="354" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEndDate" runat="server" SkinID="NoBold" Text='<%# Eval("END_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Base Rate - '{0}'?"
                                                            FilterControlAltText="Filter column column" UniqueName="RateHistDeleteColumn"
                                                            ConfirmTextFields="BASE_RATE">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsBaseRateHistory" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="PAYROLL_RATE_HISTORY" OrderBy="it.EFFECTIVE_DATE DESC, it.END_DATE DESC">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfEmpPayInfoID" PropertyName="Value" Name="EMP_PAY_INFO_ID"
                                                        DbType="Int32" />
                                                </InsertParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <%-------End--%>
                            <telerik:RadPageView ID="rpvEarnings" runat="server" Width="100%">
                                <telerik:RadGrid ID="rgEarnings" runat="server" AllowAutomaticDeletes="True" DataSourceID="edsEarnings"
                                    AllowAutomaticInserts="True" AllowAutomaticUpdates="True" Width="100%" AllowSorting="true">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                        <ClientEvents OnGridCreated="rgEarnings_OnGridCreated" OnCommand="rgEarnings_OnCommand"
                                            OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                    </ClientSettings>
                                    <ValidationSettings ValidationGroup="vgEarnings" />
                                    <MasterTableView EditMode="InPlace" DataKeyNames="EMP_SCH_EARN_ID" DataSourceID="edsEarnings"
                                        AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                        <CommandItemTemplate>
                                            <table id="tblCmItmTmplte" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            CommandName="InitInsert" ToolTip="Add Earning" OnClientClick="return imgAddFed_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddFed_OnClientClick(this);"
                                                            CommandName="InitInsert" Text="Add Earning" SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap;" width="70px">
                                                        <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CssClass="CheckSaveChanges"
                                                            CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="width: 63px; white-space: nowrap">
                                                        <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CssClass="CheckSaveChanges"
                                                            CommandName="ShowFilter"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            CssClass="CheckSaveChanges" Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter EarningsEdit column"
                                                InsertText="Save" UpdateText="Update" UniqueName="EarningsEdit">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="CLIENT_EARNINGS.EARNINGS.EARNING_CODE" FilterControlAltText="Filter CLIENT_EARNINGS.EARNINGS.EARNING_CODE column"
                                                HeaderText="Earning" SortExpression="CLIENT_EARNINGS.EARNINGS.EARNING_CODE" UniqueName="CLIENT_EARNINGS.EARNINGS.EARNING_CODE"
                                                FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbClientEarning" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                        HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                        DataSourceID="sdsClientEarning" OnClientSelectedIndexChanged="rcbClientEarning_OnClientSelectedIndexChanged"
                                                        OnClientDropDownClosed="rcbClientEarning_OnClientDropDownClosed" EmptyMessage="Select"
                                                        Width="80%" SelectedValue='<%# Bind("CLIENT_EARNING_ID") %>' DataTextField="earning_code"
                                                        DropDownWidth="775px" DataValueField="client_earning_id" TabIndex="10000">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 125px; white-space: nowrap" align="left">
                                                                        <asp:Label ID="lblHdrEarningCode" runat="server" Text="Earning Code"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 190px; white-space: nowrap" align="left">
                                                                        <asp:Label ID="lblHdrClientEarning" runat="server" Text="Client Earning Desc"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 110px; white-space: nowrap" align="left">
                                                                        <asp:Label ID="lblHdrDataType" runat="server" Text="Data Type"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 220px; white-space: nowrap" align="left">
                                                                        <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 80px; white-space: nowrap" align="left">
                                                                        <asp:Label ID="lblHdrInOut" runat="server" Text="In/Out?"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table style="table-layout: fixed">
                                                                <tr>
                                                                    <td style="width: 125px;" align="left">
                                                                        <asp:Label ID="lblEarningCode" runat="server" SkinID="NoBold" Text='<%# Eval("EARNING_CODE") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="width: 190px;" align="left">
                                                                        <asp:Label ID="lblClientDesc" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_EARNING_DESC") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="width: 110px;" align="left">
                                                                        <asp:Label ID="lblDataType" runat="server" SkinID="NoBold" Text='<%# Eval("DATA_TYPE") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="width: 220px;" align="left">
                                                                        <asp:Label ID="lbldesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="width: 80px;" align="left">
                                                                        <asp:Label ID="lblInOut" runat="server" SkinID="NoBold" Text='<%# Eval("IN_OUT_EARN_FLAG") %>'></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblErrClient" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvClientEarning" runat="server" Display="Dynamic"
                                                        ForeColor="Red" ControlToValidate="rcbClientEarning" ValidationGroup="vgEarnings"
                                                        ErrorMessage="Please select Earning"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblcode" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_EARNINGS.EARNINGS.EARNING_CODE") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblcode" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_EARNINGS.EARNINGS.EARNING_CODE") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                    Width="130px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                    Width="130px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CLIENT_EARNINGS.DATA_TYPE" FilterControlAltText="Filter CLIENT_EARNINGS.DATA_TYPE column"
                                                HeaderText="Data Type" SortExpression="CLIENT_EARNINGS.DATA_TYPE" UniqueName="CLIENT_EARNINGS.DATA_TYPE"
                                                FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                DataType="System.String">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblDataTyp" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_EARNINGS.DATA_TYPE") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:Label ID="lblDataTyp" runat="server" SkinID="NoBold"></asp:Label>
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDataTyp" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_EARNINGS.DATA_TYPE") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                    Width="130px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                    Width="130px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="UNITS" FilterControlAltText="Filter UNITS column"
                                                HeaderText="Units" SortExpression="UNITS" UniqueName="UNITS" FilterControlWidth="60%"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataType="System.Decimal">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbUnits" MaxLength="9" TabIndex="10001" Text='<%# Bind("UNITS") %>'
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" NumberFormat-DecimalDigits="2"
                                                        runat="server" Type="Number" Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblErrUnits" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvUnits" runat="server" Display="Dynamic" ForeColor="Red"
                                                        ControlToValidate="rntbUnits" ValidationGroup="vgEarnings" ErrorMessage="Please enter Units"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblUnits" runat="server" SkinID="NoBold" Text='<%# Eval("UNITS", "{0:n2}") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                    Width="130px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                    Width="130px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="AMOUNT" FilterControlAltText="Filter AMOUNT column"
                                                HeaderText="Amount" SortExpression="AMOUNT" UniqueName="AMOUNT" FilterControlWidth="60%"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataType="System.Decimal">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbAmount" MaxLength="9" TabIndex="10002" Text='<%# Bind("AMOUNT") %>'
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" NumberFormat-DecimalDigits="2"
                                                        runat="server" Type="Number" Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblAmount" runat="server" SkinID="NoBold" Text='<%# Eval("AMOUNT", "{0:n2}") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                    Width="130px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                    Width="130px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                                                FilterControlWidth="70%" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                        DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" Culture="en-US" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'
                                                        Width="100px">
                                                        <DateInput ID="diEffDate" runat="server" TabIndex="10003" DateFormat="MM-dd-yyyy"
                                                            DisplayDateFormat="MM-dd-yyyy">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblrfvEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="EffDate" runat="server" ControlToValidate="rdpEffDate"
                                                        ErrorMessage="Please enter Eff Date" ForeColor="Red" Display="Dynamic" ValidationGroup="vgEarnings"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                                FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                                FilterControlWidth="70%" SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpTermDate" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                        DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Culture="en-US"
                                                        DbSelectedDate='<%# Bind("TERMINATION_DATE") %>' Width="100px">
                                                        <DateInput ID="diTermDate" TabIndex="10004" runat="server" DateFormat="MM-dd-yyyy"
                                                            DisplayDateFormat="MM-dd-yyyy">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <br />
                                                    <asp:CompareValidator ID="cvTermDate" runat="server" ControlToValidate="rdpTermDate"
                                                        Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="vgEarnings" ForeColor="Red"
                                                        Type="Date" ControlToCompare="rdpEffDate" ErrorMessage="To Date should be <br>greater than Eff Date"></asp:CompareValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CLIENT_EARNINGS.INCLUDE_IN_ADDL_CHECK_FLAG"
                                                DataType="System.String" FilterControlAltText="Filter Template column" HeaderText="Incl in addl check?"
                                                FilterControlWidth="70%" SortExpression="Template" AllowSorting="false" UniqueName="Template"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" AllowFiltering="false">
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbCheckFlag" runat="server" Enabled="false" />
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbCheckFlag" runat="server" Enabled="false" Checked='<%# If(Eval("CLIENT_EARNINGS.INCLUDE_IN_ADDL_CHECK_FLAG") Is DBNull.Value, "False", If(Eval("CLIENT_EARNINGS.INCLUDE_IN_ADDL_CHECK_FLAG") = "Y", "True", "False")) %>' />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Earning - {0}?"
                                                FilterControlAltText="Filter column column" UniqueName="EarningsDeleteColumn"
                                                ConfirmTextFields="CLIENT_EARNINGS.EARNINGS.EARNING_CODE">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvDeduction" runat="server" Width="100%">
                                <table width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgDeduction" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                                AllowAutomaticUpdates="True" AllowSorting="True" Width="100%" DataSourceID="edsDeduction">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                    <ClientEvents OnGridCreated="rgDeduction_OnGridCreated" OnRowClick="radgrid_OnRowClick"
                                                        OnCommand="rgDeduction_OnCommand" OnRowSelecting="radgrid_OnRowSelecting" />
                                                </ClientSettings>
                                                <ValidationSettings ValidationGroup="vgDeduction" />
                                                <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" CommandItemDisplay="Top"
                                                    DataKeyNames="EMP_SCH_DED_ID" EditMode="InPlace" DataSourceID="edsDeduction">
                                                    <CommandItemTemplate>
                                                        <table id="tblCmItmTmplte" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" ToolTip="Add Deduction" OnClientClick="return imgAddFed_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Deduction"
                                                                        SkinID="NoBold" OnClientClick="return imgAddFed_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;" width="70px">
                                                                    <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CssClass="CheckSaveChanges"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="width: 63px; white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CssClass="CheckSaveChanges"
                                                                        CommandName="ShowFilter"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        CssClass="CheckSaveChanges" Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter DedcutionEdit column"
                                                            InsertText="Save" UpdateText="Update" UniqueName="DedcutionEdit">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="CLIENT_DEDUCTIONS.DEDUCTIONS.DEDUCTION_CODE"
                                                            FilterControlAltText="Filter CLIENT_DEDUCTIONS.DEDUCTIONS.DEDUCTION_CODE column"
                                                            HeaderText="Deduction" SortExpression="CLIENT_DEDUCTIONS.DEDUCTIONS.DEDUCTION_CODE"
                                                            UniqueName="CLIENT_DEDUCTIONS.DEDUCTIONS.DEDUCTION_CODE" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                            <InsertItemTemplate>
                                                                <telerik:RadComboBox ID="rcbClientDeduction" runat="server" MarkFirstMatch="true"
                                                                    HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith"
                                                                    OnClientKeyPressing="OnClientKeyPressing" DataSourceID="sdsClientDeduction" OnClientSelectedIndexChanged="rcbClientDeduction_OnClientSelectedIndexChanged"
                                                                    OnClientDropDownClosed="rcbClientDeduction_OnClientDropDownClosed" TabIndex="6000"
                                                                    EmptyMessage="Select" Width="80%" SelectedValue='<%# Bind("CLIENT_DEDUCTION_ID") %>'
                                                                    DataTextField="deduction_code" DropDownWidth="600px" DataValueField="client_deduction_id">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 110px; white-space: nowrap" align="left">
                                                                                    <asp:Label ID="lblHdrDeductionCode" runat="server" Text="Deduction Code"></asp:Label>
                                                                                </td>
                                                                                <td style="width: 180px; white-space: nowrap" align="left">
                                                                                    <asp:Label ID="lblHdrClientDeduction" runat="server" Text="Client Deduction Desc"></asp:Label>
                                                                                </td>
                                                                                <td style="width: 130px; white-space: nowrap" align="left">
                                                                                    <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                                                </td>
                                                                                <td style="display: none;">
                                                                                    <asp:Label ID="lblHdrPercen" runat="server" Text="Percentage"></asp:Label>
                                                                                </td>
                                                                                <td style="display: none;">
                                                                                    <asp:Label ID="lblHdrDeducDataType" runat="server" Text="Percentage"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table style="table-layout: fixed">
                                                                            <tr>
                                                                                <td style="width: 110px;" align="left">
                                                                                    <asp:Label ID="lblDedeductionCode" runat="server" SkinID="NoBold" Text='<%# Eval("DEDUCTION_CODE") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="width: 180px;" align="left">
                                                                                    <asp:Label ID="lblClientDeducDesc" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_DEDUCTION_DESC") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="width: 130px; white-space: nowrap" align="left">
                                                                                    <asp:Label ID="lblDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="display: none;">
                                                                                    <asp:Label ID="lblDefaultPercent" runat="server" SkinID="NoBold" Text='<%# Eval("DEFAULT_PERCENT") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="display: none;">
                                                                                    <asp:Label ID="lblDeductionDataType" runat="server" SkinID="NoBold" Text='<%# Eval("DATA_TYPE") %>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblErrClient" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvClientDeduction" runat="server" Display="Dynamic"
                                                                    ForeColor="Red" ControlToValidate="rcbClientDeduction" ValidationGroup="vgDeduction"
                                                                    ErrorMessage="Please select Deduction"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblcode" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_DEDUCTIONS.DEDUCTIONS.DEDUCTION_CODE") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblcode" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_DEDUCTIONS.DEDUCTIONS.DEDUCTION_CODE") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="150px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="150px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="CLIENT_DEDUCTIONS.DATA_TYPE" FilterControlAltText="Filter CLIENT_DEDUCTIONS.DATA_TYPE column"
                                                            HeaderText="Data Type" SortExpression="CLIENT_DEDUCTIONS.DATA_TYPE" UniqueName="CLIENT_DEDUCTIONS.DATA_TYPE"
                                                            FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                            DataType="System.String">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblDeducDataTyp" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_DEDUCTIONS.DATA_TYPE") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:Label ID="lblDeducDataTyp" runat="server" SkinID="NoBold"></asp:Label>
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDeducDataTyp" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_DEDUCTIONS.DATA_TYPE") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="130px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="130px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PERCENTAGE" FilterControlAltText="Filter PERCENTAGE column"
                                                            HeaderText="Percentage" SortExpression="PERCENTAGE" UniqueName="PERCENTAGE" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataType="System.Decimal">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbPercentage" MaxLength="6" Text='<%# Bind("PERCENTAGE") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" TabIndex="6001" NumberFormat-DecimalDigits="2"
                                                                    runat="server" Type="Number" NumberFormat-GroupSeparator="" Style="text-align: right;">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblErrPercentage" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvPercentage" runat="server" Display="Dynamic" ForeColor="Red"
                                                                    ControlToValidate="rntbPercentage" ValidationGroup="vgDeduction" ErrorMessage="Please enter Percentage"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPercentage" runat="server" SkinID="NoBold" Text='<%# Eval("PERCENTAGE", "{0:n2}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="150px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="150px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="AMOUNT" FilterControlAltText="Filter AMOUNT column"
                                                            HeaderText="Amount" SortExpression="AMOUNT" UniqueName="AMOUNT" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataType="System.Decimal">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbAmount" MaxLength="9" Text='<%# Bind("AMOUNT") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" NumberFormat-DecimalDigits="2"
                                                                    TabIndex="6002" runat="server" Type="Number" Style="text-align: right;">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblErrAmount" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvAmount" runat="server" Display="Dynamic" ForeColor="Red"
                                                                    ControlToValidate="rntbAmount" ValidationGroup="vgDeduction" ErrorMessage="Please enter Amount"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDedcAmt" runat="server" SkinID="NoBold" Text='<%# Eval("AMOUNT", "{0:n2}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="130px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="130px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="CLIENT_MATCH_HDRS.MATCH_CODE" FilterControlAltText="Filter CLIENT_MATCH_HDRS.MATCH_CODE column"
                                                            HeaderText="ER Match" SortExpression="CLIENT_MATCH_HDRS.MATCH_CODE" UniqueName="CLIENT_MATCH_HDRS.MATCH_CODE"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbMatch" runat="server" DataTextField="match_code" SelectedValue='<%# Bind("CLI_MCH_HDR_ID") %>'
                                                                    DataValueField="cli_mch_hdr_id" Filter="StartsWith" HighlightTemplatedItems="true"
                                                                    AppendDataBoundItems="true" TabIndex="6003" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                                    DataSourceID="sdsMatcth" DropDownWidth="400px" EmptyMessage="Select" OnClientKeyPressing="OnClientKeyPressing"
                                                                    OnClientDropDownClosed="ComboBoxClear_OnClientDropDownClosed">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 100px;" align="left">
                                                                                    <asp:Label ID="lblHdrClientMatchCode" runat="server" Text="Match Codes"></asp:Label>
                                                                                </td>
                                                                                <td style="width: 300px;" align="left">
                                                                                    <asp:Label ID="lblHdrClientMatchDescription" runat="server" Text="Description"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 100px;">
                                                                                    <asp:Label ID="lblFrequencyCode" runat="server" SkinID="NoBold" Text='<%# Eval("MATCH_CODE") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="width: 300px;">
                                                                                    <asp:Label ID="lblFrequencyDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPayFrequency" runat="server" Text='<%# Eval("CLIENT_MATCH_HDRS.MATCH_CODE") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="ER_PERCENT" FilterControlAltText="Filter ER_PERCENT column"
                                                            HeaderText="ER Percent" SortExpression="ER_PERCENT" UniqueName="ER_PERCENT" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataType="System.Decimal">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbERPercent" MaxLength="8" Text='<%# Bind("ER_PERCENT") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" NumberFormat-DecimalDigits="4"
                                                                    TabIndex="6004" runat="server" Type="Number" NumberFormat-GroupSeparator="" Style="text-align: right;">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblErrERPercent" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvERPercent" runat="server" Display="Dynamic" ForeColor="Red"
                                                                    ControlToValidate="rntbERPercent" ValidationGroup="vgDeduction" ErrorMessage="Please enter ER Percent"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblErPercen" runat="server" SkinID="NoBold" Text='<%# Eval("ER_PERCENT", "{0:n4}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="150px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="150px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="ER_AMOUNT" FilterControlAltText="Filter ER_AMOUNT column"
                                                            HeaderText="ER Amount" SortExpression="ER_AMOUNT" UniqueName="ER_AMOUNT" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataType="System.Decimal">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbERAmt" MaxLength="9" Text='<%# Bind("ER_AMOUNT") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" NumberFormat-DecimalDigits="2"
                                                                    TabIndex="6005" runat="server" Type="Number" Style="text-align: right;">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblErrERAmount" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvERAmount" runat="server" Display="Dynamic" ForeColor="Red"
                                                                    ControlToValidate="rntbERAmt" ValidationGroup="vgDeduction" ErrorMessage="Please enter ER Amount"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblErAmt" runat="server" SkinID="NoBold" Text='<%# Eval("ER_AMOUNT", "{0:n2}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="150px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="150px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="GARNISHMENT_MIN_WAGE" FilterControlAltText="Filter GARNISHMENT_MIN_WAGE column"
                                                            HeaderText="Garnis Min Wage" SortExpression="GARNISHMENT_MIN_WAGE" UniqueName="GARNISHMENT_MIN_WAGE"
                                                            FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                            DataType="System.Decimal">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbGarMinWage" MaxLength="9" Text='<%# Bind("GARNISHMENT_MIN_WAGE") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" NumberFormat-DecimalDigits="2"
                                                                    runat="server" TabIndex="6006" Type="Number" Style="text-align: right;">
                                                                </telerik:RadNumericTextBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblGarMinWage" runat="server" SkinID="NoBold" Text='<%# Eval("GARNISHMENT_MIN_WAGE", "{0:n2}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="130px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="130px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PAY_RECIPIENTS.PAYEE_SHORT_NAME" FilterControlAltText="Filter PAY_RECIPIENTS.PAYEE_SHORT_NAME column"
                                                            HeaderText="Payee" SortExpression="PAY_RECIPIENTS.PAYEE_SHORT_NAME" UniqueName="PAY_RECIPIENTS.PAYEE_SHORT_NAME"
                                                            FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbpayee" TabIndex="6007" runat="server" MarkFirstMatch="true"
                                                                    HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith"
                                                                    OnClientKeyPressing="OnClientKeyPressing" DataSourceID="sdsPayee" OnClientDropDownClosed="ComboBoxClear_OnClientDropDownClosed"
                                                                    EmptyMessage="Select" Width="80%" SelectedValue='<%# Bind("PAY_REC_ID") %>' DataTextField="payee_short_name"
                                                                    DropDownWidth="680px" DataValueField="pay_rec_id">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 160px; white-space: nowrap" align="left">
                                                                                    <asp:Label ID="lblHdrShortName" runat="server" Text="Payee Short Name"></asp:Label>
                                                                                </td>
                                                                                <td style="width: 180px; white-space: nowrap" align="left">
                                                                                    <asp:Label ID="lblHdrFullName" runat="server" Text="Payee Full Name"></asp:Label>
                                                                                </td>
                                                                                <td style="width: 130px; white-space: nowrap" align="left">
                                                                                    <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table style="table-layout: fixed">
                                                                            <tr>
                                                                                <td style="width: 160px;" align="left">
                                                                                    <asp:Label ID="lblPyeShtName" runat="server" SkinID="NoBold" Text='<%# Eval("PAYEE_SHORT_NAME") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="width: 180px;" align="left">
                                                                                    <asp:Label ID="lblFulName" runat="server" SkinID="NoBold" Text='<%# Eval("PAYEE_FULL_NAME") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="width: 130px; white-space: nowrap" align="left">
                                                                                    <asp:Label ID="lblRef" runat="server" SkinID="NoBold" Text='<%# Eval("REFERENCE") %>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblShrtName" runat="server" SkinID="NoBold" Text='<%# Eval("PAY_RECIPIENTS.PAYEE_SHORT_NAME") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="150px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="150px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="GARNISHMENT_PRIORITY" FilterControlAltText="Filter GARNISHMENT_PRIORITY column"
                                                            HeaderText="Priority" SortExpression="GARNISHMENT_PRIORITY" UniqueName="GARNISHMENT_PRIORITY"
                                                            FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                            DataType="System.Int32">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbGarPriority" MaxLength="3" TabIndex="6008" Text='<%# Bind("GARNISHMENT_PRIORITY") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" NumberFormat-DecimalDigits="0"
                                                                    runat="server" Type="Number" Style="text-align: right;">
                                                                </telerik:RadNumericTextBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblGarPriority" runat="server" SkinID="NoBold" Text='<%# Eval("GARNISHMENT_PRIORITY") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="130px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="130px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                                                            FilterControlWidth="70%" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                            HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadDatePicker ID="rdpDeduEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                    DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" Culture="en-US" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'
                                                                    Width="100px">
                                                                    <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="6009"
                                                                        DisplayDateFormat="MM-dd-yyyy">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblrfvDeducEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpDeduEffDate"
                                                                    ErrorMessage="Please enter Eff Date" ForeColor="Red" Display="Dynamic" ValidationGroup="vgDeduction"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                                            FilterControlWidth="70%" SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadDatePicker ID="rdpDeducTermDate" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                    DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Culture="en-US"
                                                                    DbSelectedDate='<%# Bind("TERMINATION_DATE") %>' Width="100px">
                                                                    <DateInput ID="diTermDate" runat="server" TabIndex="6010" DateFormat="MM-dd-yyyy"
                                                                        DisplayDateFormat="MM-dd-yyyy">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <br />
                                                                <asp:CompareValidator ID="cvTermDate" runat="server" ControlToValidate="rdpDeducTermDate"
                                                                    Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="vgDeduction" ForeColor="Red"
                                                                    Type="Date" ControlToCompare="rdpDeduEffDate" ErrorMessage="To Date should be <br>greater than Eff Date"></asp:CompareValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="CLIENT_DEDUCTIONS.INCLUDE_IN_ADDL_CHECK_FLAG"
                                                            DataType="System.String" FilterControlAltText="Filter Template column" HeaderText="Incl in addl check?"
                                                            FilterControlWidth="70%" SortExpression="Template" AllowSorting="false" AllowFiltering="false"
                                                            UniqueName="Template" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbcheckFlag" runat="server" Enabled="false" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbcheckFlag" runat="server" Enabled="false" Checked='<%# If(Eval("CLIENT_DEDUCTIONS.INCLUDE_IN_ADDL_CHECK_FLAG") Is DBNull.Value, "False", If(Eval("CLIENT_DEDUCTIONS.INCLUDE_IN_ADDL_CHECK_FLAG") = "Y", "True", "False")) %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="EMP_LIMIT_AMOUNT" FilterControlAltText="Filter EMP_LIMIT_AMOUNT column"
                                                            HeaderText="EE Limit Amount" SortExpression="EMP_LIMIT_AMOUNT" UniqueName="EMP_LIMIT_AMOUNT"
                                                            FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                            DataType="System.Decimal">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbLimitAmt" MaxLength="9" Text='<%# Bind("EMP_LIMIT_AMOUNT") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" NumberFormat-DecimalDigits="2"
                                                                    TabIndex="6011" runat="server" Type="Number" Style="text-align: right;">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblErrLimitAmt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvERLimitAmount" runat="server" Display="Dynamic"
                                                                    ForeColor="Red" ControlToValidate="rntbLimitAmt" ValidationGroup="vgDeduction"
                                                                    ErrorMessage="Please enter EE Limit Amount"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblLmtAmt" runat="server" SkinID="NoBold" Text='<%# Eval("EMP_LIMIT_AMOUNT", "{0:n2}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Font-Bold="False" Width="130px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="EARN_DED_FREQUENCIES.FRQ_CODE" FilterControlAltText="Filter EARN_DED_FREQUENCIES.FRQ_CODE column"
                                                            HeaderText="Emp Limit Frq" SortExpression="EARN_DED_FREQUENCIES.FRQ_CODE" UniqueName="EARN_DED_FREQUENCIES.FRQ_CODE"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbEmpFreq" runat="server" DataTextField="frq_code" SelectedValue='<%# Bind("EMP_LIMIT_EARN_DED_FRQ_ID") %>'
                                                                    DataValueField="earn_ded_frq_id" Filter="StartsWith" HighlightTemplatedItems="true"
                                                                    OnClientDropDownClosed="ComboBoxClear_OnClientDropDownClosed" MarkFirstMatch="true"
                                                                    ChangeTextOnKeyBoardNavigation="true" DataSourceID="sdsEmpFrqCode" DropDownWidth="380px"
                                                                    OnClientKeyPressing="OnClientKeyPressing" TabIndex="6012" EmptyMessage="Select">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 130px;" align="left">
                                                                                    <asp:Label ID="lblHdrFrequencyCode" runat="server" Text="Frq Code"></asp:Label>
                                                                                </td>
                                                                                <td align="left">
                                                                                    <asp:Label ID="lblHdrFrequencyDescription" runat="server" Text="Description"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 130px;">
                                                                                    <asp:Label ID="lblFrequencyCode" runat="server" SkinID="NoBold" Text='<%# Eval("FRQ_CODE") %>'></asp:Label>
                                                                                </td>
                                                                                <td align="left">
                                                                                    <asp:Label ID="lblFrequencyDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEarnDedFrqCode" runat="server" Text='<%# Eval("EARN_DED_FREQUENCIES.FRQ_CODE") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="ER_LIMIT_AMOUNT" FilterControlAltText="Filter ER_LIMIT_AMOUNT column"
                                                            HeaderText="ER Limit Amount" SortExpression="ER_LIMIT_AMOUNT" UniqueName="ER_LIMIT_AMOUNT"
                                                            FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                            DataType="System.Decimal">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbErLimitAmt" MaxLength="9" Text='<%# Bind("ER_LIMIT_AMOUNT") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" NumberFormat-DecimalDigits="2"
                                                                    TabIndex="6013" runat="server" Type="Number" Style="text-align: right;">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblErrERLimitAmt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvEELimitAmount" runat="server" Display="Dynamic"
                                                                    ForeColor="Red" ControlToValidate="rntbErLimitAmt" ValidationGroup="vgDeduction"
                                                                    ErrorMessage="Please enter ER Limit Amount"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblErAmount" runat="server" SkinID="NoBold" Text='<%# Eval("ER_LIMIT_AMOUNT", "{0:n2}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Font-Bold="False" Width="130px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="EARN_DED_FREQUENCIES1.FRQ_CODE" FilterControlAltText="Filter EARN_DED_FREQUENCIES1.FRQ_CODE column"
                                                            HeaderText="ER Limit Frq" SortExpression="EARN_DED_FREQUENCIES1.FRQ_CODE" UniqueName="EARN_DED_FREQUENCIES1.FRQ_CODE"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbErFreq" runat="server" DataTextField="frq_code" SelectedValue='<%# Bind("ER_LIMIT_EARN_DED_FRQ_ID") %>'
                                                                    DataValueField="earn_ded_frq_id" Filter="StartsWith" HighlightTemplatedItems="true"
                                                                    OnClientDropDownClosed="ComboBoxClear_OnClientDropDownClosed" MarkFirstMatch="true"
                                                                    ChangeTextOnKeyBoardNavigation="true" DataSourceID="sdsEmpFrqCode" DropDownWidth="350px"
                                                                    OnClientKeyPressing="OnClientKeyPressing" TabIndex="6014" EmptyMessage="Select">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 130px;" align="left">
                                                                                    <asp:Label ID="lblHdrFreqCode" runat="server" Text="Frq Code"></asp:Label>
                                                                                </td>
                                                                                <td align="left">
                                                                                    <asp:Label ID="lblHdrFreqDescription" runat="server" Text="Description"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 130px;">
                                                                                    <asp:Label ID="lblFreqCode" runat="server" SkinID="NoBold" Text='<%# Eval("FRQ_CODE") %>'></asp:Label>
                                                                                </td>
                                                                                <td align="left">
                                                                                    <asp:Label ID="lblFreqDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblErnFreqCode" runat="server" Text='<%# Eval("EARN_DED_FREQUENCIES1.FRQ_CODE") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Deduction - {0}?"
                                                            FilterControlAltText="Filter column column" UniqueName="DeductionDeleteColumn"
                                                            ConfirmTextFields="CLIENT_DEDUCTIONS.DEDUCTIONS.DEDUCTION_CODE">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr align="right">
                                        <td>
                                            <telerik:RadButton ID="rbRecipients" runat="server" AutoPostBack="false" Text="Recipients"
                                                OnClientClicking="TelerikCheckSaveChanges" OnClientClicked="rbRecipients_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvEmpFed" runat="server" Width="100%">
                                <telerik:RadDataForm ID="rdfTaxFiling" runat="server" DataSourceCount="0" ResolvedRenderMode="Classic"
                                    DataSourceID="edsTaxFiling" DataKeyNames="EMP_TAX_FILE_STA_ID">
                                    <ItemTemplate>
                                    </ItemTemplate>
                                    <InsertItemTemplate>
                                        <table id="tblTax" runat="server" style="table-layout: fixed">
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lbl2020Flag" runat="server" Text="2020 W4?"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblPriorFilingStatus" runat="server" Text="Prior 2020 Filing Status"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblAllowance" runat="server" Text="Allowance"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblAdd" runat="server" Text="Addl %"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblAmt" runat="server" Text="Addl Amt"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <asp:CheckBox ID="cb2020Flag" runat="server" Checked='<%# IIf(Eval("W4_2020_FLAG") = "Y", "True", "False") %>' TabIndex="801" />
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbFilingStatus" runat="server" SelectedValue='<%# Bind("FEDERAL_FILING_STATUS") %>'
                                                        HighlightTemplatedItems="true" MarkFirstMatch="true" AutoPostBack="false" Width="200px"
                                                        Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" TabIndex="802" EmptyMessage="Select"
                                                        OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="SINGLE" Value="SINGLE" />
                                                            <telerik:RadComboBoxItem runat="server" Text="MARRIED" Value="MARRIED" />
                                                            <telerik:RadComboBoxItem runat="server" Text="MARRIED_USE_SINGLE_RATE" Value="MARRIED_USE_SINGLE_RATE" />
                                                            <telerik:RadComboBoxItem runat="server" Text="NONRESIDENT_ALIEN" Value="NONRESIDENT_ALIEN" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblErrTax" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvFilingStatus" runat="server" Display="Dynamic"
                                                        ValidationGroup="vgTaxFiling" ErrorMessage="Please select Filing Status" ControlToValidate="rcbFilingStatus"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbAllowance" runat="server" Width="50px" MaxLength="3"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="803" NumberFormat-DecimalDigits="0"
                                                        Style="text-align: right" Text='<%# Bind("EXEMPTIONS") %>'>
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblExemption" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvExemption" runat="server" Display="Dynamic" ForeColor="Red"
                                                        ValidationGroup="vgTaxFiling" ControlToValidate="rntbAllowance" ErrorMessage="Please enter Allowance"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbAddl" runat="server" TabIndex="804" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        NumberFormat-GroupSeparator="" Text='<%# Bind("ADDITIONAL_PERCENT") %>' MaxLength="9"
                                                        NumberFormat-DecimalDigits="4" Width="60px" Style="text-align: right">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblAddl" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvAddl" runat="server" Display="Dynamic" ValidationGroup="vgTaxFiling"
                                                        ErrorMessage="Please enter Addl%" ControlToValidate="rntbAddl" ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbAddlamt" runat="server" Width="90px" TabIndex="805"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("ADDITIONAL_AMOUNT") %>'
                                                        NumberFormat-DecimalDigits="2" MaxLength="9" Style="text-align: right">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblAddlAmt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvAddlAmt" runat="server" Display="Dynamic" ValidationGroup="vgTaxFiling"
                                                        ErrorMessage="Please enter Addl Amt" ControlToValidate="rntbAddlamt" ForeColor="Red"></asp:RequiredFieldValidator>
                                                    <br />
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lblTwoJobs" runat="server" Text="Two Jobs?"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblNewFilingStatus" runat="server" Text="New 2020 Filing Status"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblDependentAmount" runat="server" Text="Dependent Amt"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblOtherIncAmount" runat="server" Text="Other Income Amt"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblDeductionAmount" runat="server" Text="Deduction Amt"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <asp:CheckBox ID="cbTwoJobs" runat="server" Checked='<%# IIf(Eval("TWO_JOBS_FLAG") = "Y", "True", "False") %>' TabIndex="806" />
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbNewFilingStatus" runat="server" AppendDataBoundItems="True" MarkFirstMatch="true" Width="200px" SelectedValue='<%# Bind("W4_2020_FED_FILING_STATUS") %>' TabIndex="807">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Value="Select" Text="Select" />
                                                            <telerik:RadComboBoxItem Text="Single or Married filing separately" Value="S" />
                                                            <telerik:RadComboBoxItem Text="Married filing jointly" Value="M" />
                                                            <telerik:RadComboBoxItem Text="Head of household" Value="H" />
                                                            <telerik:RadComboBoxItem Text="Non-Resident Alien" Value="NRA" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbDepenAmount" runat="server" MaxLength="9" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right"
                                                        Width="120px" NumberFormat-DecimalDigits="2" Text='<%# Bind("DEPENDENTS_AMOUNT") %>' TabIndex="808">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbOtherIncAmount" runat="server" MaxLength="9" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right"
                                                        Width="120px" NumberFormat-DecimalDigits="2" Text='<%# Bind("OTHER_INCOME_AMOUNT") %>' TabIndex="809">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbDeductAmount" runat="server" MaxLength="9" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right"
                                                        Width="120px" NumberFormat-DecimalDigits="2" Text='<%# Bind("DEDUCTIONS_AMOUNT") %>' TabIndex="810">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lblEIC" runat="server" Text="EIC Filing Status"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbEIC" runat="server" MarkFirstMatch="true" Width="195px"
                                                        HighlightTemplatedItems="true" TabIndex="811" SelectedValue='<%# Bind("EIC_FILING_STATUS") %>'
                                                        Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="NONE" Value="NONE" />
                                                            <telerik:RadComboBoxItem runat="server" Text="SINGLE" Value="SINGLE" />
                                                            <telerik:RadComboBoxItem runat="server" Text="MARRIED_ONE_CERTIFIC" Value="MARRIED_ONE_CERTIFICATE" />
                                                            <telerik:RadComboBoxItem runat="server" Text="MARRIED_TWO_CERTIFIC" Value="MARRIED_TWO_CERTIFICATES" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblManEIC" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvEIC" runat="server" Display="Dynamic" ValidationGroup="vgTaxFiling"
                                                        ErrorMessage="Please select EIC Filing Status" ControlToValidate="rcbEIC" ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                                <td style="white-space: nowrap" valign="top">
                                                    <asp:CheckBox ID="cbExempt" runat="server" Text="Exempt Federal Withholding?" TabIndex="812"
                                                        Checked='<%# IIf(Eval("IGNORE_CALC_FLAG") = "Y", "True", "False") %>' />
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td valign="top">
                                                    <legend>
                                                        <asp:Label ID="lblExemptTax" runat="server" Text="Exempt from Tax"></asp:Label>
                                                    </legend>
                                                    <table style="table-layout: fixed">
                                                        <tr>
                                                            <td style="white-space: nowrap; width: 200px" valign="top">
                                                                <asp:CheckBox ID="cbFICA" runat="server" Text="FICA (Soc Sec Medicare)" TabIndex="813"
                                                                    Checked='<%# IIf(Eval("FICA_EXEMPT_FLAG") = "Y", "True", "False") %>' />
                                                            </td>
                                                            <td style="white-space: nowrap; width: 200px" valign="top">
                                                                <asp:CheckBox ID="cbFUTA" runat="server" Text="FUTA" TabIndex="814" Checked='<%# IIf(Eval("FUTA_EXEMPT_FLAG") = "Y", "True", "False") %>' />
                                                            </td>
                                                            <td style="white-space: nowrap" valign="top">
                                                                <asp:CheckBox ID="cbSUTA" runat="server" Text="SUTA" TabIndex="815" Checked='<%# IIf(Eval("SUTA_EXEMPT_FLAG") = "Y", "True", "False") %>' />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <legend>
                                                        <asp:Label ID="lblW2cb" runat="server" Text="W2 Check Boxes"></asp:Label>
                                                    </legend>
                                                    <table style="table-layout: fixed">
                                                        <tr>
                                                            <td style="white-space: nowrap; width: 200px">
                                                                <asp:CheckBox ID="cbStatutory" runat="server" Text="Statutory Employee?" TabIndex="816"
                                                                    Checked='<%# IIf(Eval("STATUTORY_EMPLOYEE_FLAG") = "Y", "True", "False") %>' />
                                                            </td>
                                                            <td style="white-space: nowrap; width: 200px">
                                                                <asp:CheckBox ID="cbThirdPty" runat="server" Text="Third Party Sick Pay" TabIndex="817"
                                                                    Checked='<%# IIf(Eval("THIRD_PTY_SICKPAY_FLAG") = "Y", "True", "False") %>' />
                                                            </td>
                                                            <td style="white-space: nowrap">
                                                                <asp:CheckBox ID="cbPlan" runat="server" Text="Retirement Plan" TabIndex="818" Checked='<%# IIf(Eval("RETIREMENT_PLAN_FLAG") = "Y", "True", "False") %>' />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <legend>
                                                        <asp:Label ID="lblEmployerCr" runat="server" Text="Employer Tax Credit"></asp:Label>
                                                    </legend>
                                                    <table style="table-layout: fixed">
                                                        <tr>
                                                            <td style="white-space: nowrap">
                                                                <asp:CheckBox ID="cbHire" runat="server" Text="HIRE Act Eligible" TabIndex="819"
                                                                    Checked='<%# IIf(Eval("HIREACT_ELIGIBLE_FLAG") = "Y", "True", "False") %>' />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                        <table style="table-layout: fixed" align="center">
                                            <tr align="center">
                                                <td valign="top">
                                                    <telerik:RadButton ID="rbSave" runat="server" CommandName="PerformInsert" Text="Save"
                                                        ToolTip="Save" ValidationGroup="vgTaxFiling" TabIndex="820">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbCancel" runat="server" CommandName="Cancel" Text="Cancel"
                                                        ToolTip="Cancel" TabIndex="821">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <table id="tblTax" runat="server" style="table-layout: fixed">
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lbl2020Flag" runat="server" Text="2020 W4?"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblPriorFilingStatus" runat="server" Text="Prior 2020 Filing Status"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblAllowance" runat="server" Text="Allowance"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblAdd" runat="server" Text="Addl %"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblAmt" runat="server" Text="Addl Amt"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <asp:CheckBox ID="cb2020Flag" runat="server" Checked='<%# IIf(Eval("W4_2020_FLAG") = "Y", "True", "False") %>' TabIndex="801" />
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbFilingStatus" runat="server" SelectedValue='<%# Bind("FEDERAL_FILING_STATUS") %>'
                                                        MarkFirstMatch="true" AutoPostBack="false" Width="200px" Filter="StartsWith"
                                                        HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" TabIndex="802"
                                                        OnClientKeyPressing="OnClientKeyPressing" EmptyMessage="Select">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="SINGLE" Value="SINGLE" />
                                                            <telerik:RadComboBoxItem runat="server" Text="MARRIED" Value="MARRIED" />
                                                            <telerik:RadComboBoxItem runat="server" Text="MARRIED_USE_SINGLE_RATE" Value="MARRIED_USE_SINGLE_RATE" />
                                                            <telerik:RadComboBoxItem runat="server" Text="NONRESIDENT_ALIEN" Value="NONRESIDENT_ALIEN" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblPriorFilingStats" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvFilingStatus" runat="server" Display="Dynamic"
                                                        ValidationGroup="vgTaxFiling" ErrorMessage="Please select Filing Status" ControlToValidate="rcbFilingStatus"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbAllowance" runat="server" Width="50px" MaxLength="3"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="803" NumberFormat-DecimalDigits="0"
                                                        Style="text-align: right" Text='<%# Bind("EXEMPTIONS") %>'>
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblExemption" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvExemption" runat="server" Display="Dynamic" ForeColor="Red"
                                                        ValidationGroup="vgTaxFiling" ControlToValidate="rntbAllowance" ErrorMessage="Please enter Allowance"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbAddl" runat="server" MaxLength="9" TabIndex="804"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-GroupSeparator="" Text='<%# Bind("ADDITIONAL_PERCENT") %>'
                                                        NumberFormat-DecimalDigits="4" Width="60px" Style="text-align: right">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblAddl" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvAddl" runat="server" Display="Dynamic" ValidationGroup="vgTaxFiling"
                                                        ErrorMessage="Please enter Addl%" ControlToValidate="rntbAddl" ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbAddlamt" runat="server" TabIndex="805" Width="90px"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("ADDITIONAL_AMOUNT") %>'
                                                        NumberFormat-DecimalDigits="2" MaxLength="9" Style="text-align: right">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblAddlAmt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvAddlAmt" runat="server" Display="Dynamic" ValidationGroup="vgTaxFiling"
                                                        ErrorMessage="Please enter Addl Amt" ControlToValidate="rntbAddlamt" ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lblTwoJobs" runat="server" Text="Two Jobs?"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblNewfilingstatus" runat="server" Text="New 2020 Filing Status"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblDependentAmount" runat="server" Text="Dependent Amt"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblOtherIncAmount" runat="server" Text="Other Income Amt"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblDeductionAmount" runat="server" Text="Deduction Amt"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <asp:CheckBox ID="cbTwoJobs" runat="server" Checked='<%# IIf(Eval("TWO_JOBS_FLAG") = "Y", "True", "False") %>' TabIndex="806" />
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbNewFilingStatus" runat="server" SelectedValue='<%# Bind("W4_2020_FED_FILING_STATUS") %>'
                                                        AppendDataBoundItems="True" MarkFirstMatch="true" Width="200px" TabIndex="807">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Value="Select" Text="Select" />
                                                            <telerik:RadComboBoxItem Text="Single or Married filing separately" Value="S" />
                                                            <telerik:RadComboBoxItem Text="Married filing jointly" Value="M" />
                                                            <telerik:RadComboBoxItem Text="Head of household" Value="H" />
                                                            <telerik:RadComboBoxItem Text="Non-Resident Alien" Value="NRA" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbDepenAmount" runat="server" MaxLength="9" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right"
                                                        Width="120px" NumberFormat-DecimalDigits="2" Text='<%# Bind("DEPENDENTS_AMOUNT") %>' TabIndex="808">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbOtherIncAmount" runat="server" MaxLength="9" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right"
                                                        Width="120px" NumberFormat-DecimalDigits="2" Text='<%# Bind("OTHER_INCOME_AMOUNT") %>' TabIndex="809">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbDeductAmount" runat="server" MaxLength="9" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right"
                                                        Width="120px" NumberFormat-DecimalDigits="2" Text='<%# Bind("DEDUCTIONS_AMOUNT") %>' TabIndex="810">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lblEIC" runat="server" Text="EIC Filing Status"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbEIC" runat="server" MarkFirstMatch="true" Width="195px"
                                                        HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" TabIndex="811"
                                                        Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" SelectedValue='<%# Bind("EIC_FILING_STATUS") %>'>
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="NONE" Value="NONE" />
                                                            <telerik:RadComboBoxItem runat="server" Text="SINGLE" Value="SINGLE" />
                                                            <telerik:RadComboBoxItem runat="server" Text="MARRIED_ONE_CERTIFIC" Value="MARRIED_ONE_CERTIFICATE" />
                                                            <telerik:RadComboBoxItem runat="server" Text="MARRIED_TWO_CERTIFIC" Value="MARRIED_TWO_CERTIFICATES" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblManEIC" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvEIC" runat="server" Display="Dynamic" ValidationGroup="vgTaxFiling"
                                                        ErrorMessage="Please select EIC Filing Status" ControlToValidate="rcbEIC" ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                                <td style="white-space: nowrap" valign="top">
                                                    <asp:CheckBox ID="cbExempt" runat="server" Text="Exempt Federal Withholding?" TabIndex="812"
                                                        Checked='<%# IIf(Eval("IGNORE_CALC_FLAG") = "Y", "True", "False") %>' />
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td valign="top">
                                                    <legend>
                                                        <asp:Label ID="lblExemptTax" runat="server" Text="Exempt from Tax"></asp:Label>
                                                    </legend>
                                                    <table style="table-layout: fixed">
                                                        <tr>
                                                            <td style="white-space: nowrap; width: 200px">
                                                                <asp:CheckBox ID="cbFICA" runat="server" Text="FICA (Soc Sec Medicare)" TabIndex="813"
                                                                    Checked='<%# IIf(Eval("FICA_EXEMPT_FLAG") = "Y", "True", "False") %>' />
                                                            </td>
                                                            <td style="white-space: nowrap; width: 200px">
                                                                <asp:CheckBox ID="cbFUTA" runat="server" Text="FUTA" TabIndex="814" Checked='<%# IIf(Eval("FUTA_EXEMPT_FLAG") = "Y", "True", "False") %>' />
                                                            </td>
                                                            <td style="white-space: nowrap">
                                                                <asp:CheckBox ID="cbSUTA" runat="server" Text="SUTA" TabIndex="815" Checked='<%# IIf(Eval("SUTA_EXEMPT_FLAG") = "Y", "True", "False") %>' />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    </fieldset>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <legend>
                                                        <asp:Label ID="lblW2cb" runat="server" Text="W2 Check Boxes"></asp:Label>
                                                    </legend>
                                                    <table style="table-layout: fixed">
                                                        <tr>
                                                            <td style="white-space: nowrap; width: 200px">
                                                                <asp:CheckBox ID="cbStatutory" runat="server" Text="Statutory Employee?" TabIndex="816"
                                                                    Checked='<%# IIf(Eval("STATUTORY_EMPLOYEE_FLAG") = "Y", "True", "False") %>' />
                                                            </td>
                                                            <td style="white-space: nowrap; width: 200px">
                                                                <asp:CheckBox ID="cbThirdPty" runat="server" Text="Third Party Sick Pay" TabIndex="817"
                                                                    Checked='<%# IIf(Eval("THIRD_PTY_SICKPAY_FLAG") = "Y", "True", "False") %>' />
                                                            </td>
                                                            <td style="white-space: nowrap">
                                                                <asp:CheckBox ID="cbPlan" runat="server" Text="Retirement Plan" TabIndex="818" Checked='<%# IIf(Eval("RETIREMENT_PLAN_FLAG") = "Y", "True", "False") %>' />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <legend>
                                                        <asp:Label ID="lblEmployerCr" runat="server" Text="Employer Tax Credit"></asp:Label>
                                                    </legend>
                                                    <table style="table-layout: fixed">
                                                        <tr>
                                                            <td style="white-space: nowrap">
                                                                <asp:CheckBox ID="cbHire" runat="server" Text="HIRE Act Eligible" TabIndex="819"
                                                                    Checked='<%# IIf(Eval("HIREACT_ELIGIBLE_FLAG") = "Y", "True", "False") %>' />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                        <table style="table-layout: fixed" align="center">
                                            <tr align="center">
                                                <td valign="top">
                                                    <telerik:RadButton ID="rbUpdate" runat="server" CommandName="Update" Text="Update"
                                                        OnClientClicking="TelerikCheckSaveChanges" TabIndex="820" ToolTip="Update" ValidationGroup="vgTaxFiling">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                        OnClientClicking="TelerikCheckSaveChanges" TabIndex="821" ToolTip="Cancel">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbDelete" runat="server" CommandName="Delete" Text="Delete"
                                                        TabIndex="822" ToolTip="Delete" OnClientClicking="rbDelete_OnClientClicking">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </EditItemTemplate>
                                    <EmptyDataTemplate>
                                        <table id="tblEmpty" runat="server" style="table-layout: fixed">
                                            <tr>
                                                <td rowspan="9" valign="top" style="width: 50px">
                                                    <asp:ImageButton ID="imgAddFed" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        ToolTip="Fed Filing" Width="18px" Height="18px" CommandName="InitInsert" OnClientClick="return imgAddFed_OnClientClick(this);" />
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lbl2020Flag" runat="server" Text="2020 W4?"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblFiling" runat="server" Text="Prior 2020 Filing Status"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblAllowance" runat="server" Text="Allowance"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblAdd" runat="server" Text="Addl %"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblAmt" runat="server" Text="Addl Amt"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <asp:CheckBox ID="cb2020Flag" runat="server" TabIndex="801" />
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbFilingStatus" runat="server" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                        HighlightTemplatedItems="true" AutoPostBack="false" TabIndex="802" Width="200px">
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblErrTax" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvFilingStatus" runat="server" Display="Dynamic"
                                                        ValidationGroup="vgTaxFiling" ErrorMessage="Please select Filing Status" ControlToValidate="rcbFilingStatus"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbAllowance" runat="server" Width="50px" MaxLength="3"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="803" Style="text-align: right">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblExemption" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvExemption" runat="server" Display="Dynamic" ForeColor="Red"
                                                        ValidationGroup="vgTaxFiling" ControlToValidate="rntbAllowance" ErrorMessage="Please enter Allowance"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbAddl" runat="server" Width="60px" TabIndex="804"
                                                        MaxLength="9" NumberFormat-DecimalDigits="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Style="text-align: right">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblAddl" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvAddl" runat="server" Display="Dynamic" ValidationGroup="vgTaxFiling"
                                                        ErrorMessage="Please enter Addl%" ControlToValidate="rntbAddl" ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbAddlamt" runat="server" TabIndex="805" Width="90px"
                                                        NumberFormat-DecimalDigits="2" MaxLength="9" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Style="text-align: right">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblAddlAmt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvAddlAmt" runat="server" Display="Dynamic" ValidationGroup="vgTaxFiling"
                                                        ErrorMessage="Please enter Addl Amt" ControlToValidate="rntbAddlamt" ForeColor="Red"></asp:RequiredFieldValidator>
                                                    <br />
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lblTwoJobs" runat="server" Text="Two Jobs?"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblfilingstatus" runat="server" Text="New 2020 Filing Status"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblDependentAmount" runat="server" Text="Dependent Amt"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblOtherIncAmount" runat="server" Text="Other Income Amt"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblDeductionAmount" runat="server" Text="Deduction Amt"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <asp:CheckBox ID="cbTwoJobs" runat="server" TabIndex="806" />
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbNewFilingStatus" runat="server" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                        HighlightTemplatedItems="true" AutoPostBack="false" Width="200px" TabIndex="807">
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbDepenAmount" runat="server" MaxLength="9" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right"
                                                        Width="120px" NumberFormat-DecimalDigits="2" TabIndex="808">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbOtherIncAmount" runat="server" MaxLength="9" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right"
                                                        Width="120px" NumberFormat-DecimalDigits="2" TabIndex="809">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbDeductAmount" runat="server" MaxLength="9" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right"
                                                        Width="120px" NumberFormat-DecimalDigits="2" TabIndex="810">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lblEIC" runat="server" Text="EIC Filing Status"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbEIC" runat="server" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                        HighlightTemplatedItems="true" Width="200px" TabIndex="811">
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td style="white-space: nowrap" valign="top">
                                                    <asp:CheckBox ID="cbExempt" runat="server" Text="Exempt Federal Withholding?" TabIndex="812" />
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td valign="top">
                                                    <legend>
                                                        <asp:Label ID="lblExemptTax" runat="server" Text="Exempt from Tax"></asp:Label>
                                                    </legend>
                                                    <table style="table-layout: fixed">
                                                        <tr>
                                                            <td style="white-space: nowrap; width: 250px">
                                                                <asp:CheckBox ID="cbFICA" runat="server" TabIndex="813" Text="FICA (Soc Sec Medicare)" />
                                                            </td>
                                                            <td style="white-space: nowrap; width: 210px">
                                                                <asp:CheckBox ID="cbFUTA" runat="server" Text="FUTA" TabIndex="814" />
                                                            </td>
                                                            <td style="white-space: nowrap">
                                                                <asp:CheckBox ID="cbSUTA" runat="server" Text="SUTA" TabIndex="815" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <legend>
                                                        <asp:Label ID="lblW2cb" runat="server" Text="W2 Check Boxes"></asp:Label>
                                                    </legend>
                                                    <table style="table-layout: fixed">
                                                        <tr>
                                                            <td style="white-space: nowrap; width: 250px">
                                                                <asp:CheckBox ID="cbStatutory" runat="server" TabIndex="816" Text="Statutory Employee?" />
                                                            </td>
                                                            <td style="white-space: nowrap; width: 210px">
                                                                <asp:CheckBox ID="cbThirdPty" runat="server" TabIndex="817" Text="Third Party Sick Pay" />
                                                            </td>
                                                            <td style="white-space: nowrap">
                                                                <asp:CheckBox ID="cbPlan" runat="server" TabIndex="818" Text="Retirement Plan" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <legend>
                                                        <asp:Label ID="lblEmployerCr" runat="server" Text="Employer Tax Credit"></asp:Label>
                                                    </legend>
                                                    <table style="table-layout: fixed">
                                                        <tr>
                                                            <td style="white-space: nowrap">
                                                                <asp:CheckBox ID="cbHire" runat="server" Text="HIRE Act Eligible" TabIndex="819" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </EmptyDataTemplate>
                                    <ValidationSettings CommandsToValidate="PerformInsert, Update" ValidationGroup="vgTaxFiling" />
                                </telerik:RadDataForm>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvEmpState" runat="server" Width="100%">
                                <table width="100%" runat="server" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgState" runat="server" Width="100%" AllowSorting="true" AllowAutomaticDeletes="true"
                                                AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowFilteringByColumn="false"
                                                DataSourceID="edsState">
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgState_OnGridCreated" OnCommand="rgState_OnCommand"
                                                        OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                </ClientSettings>
                                                <ValidationSettings ValidationGroup="vgState" />
                                                <MasterTableView EditMode="InPlace" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                    ClientDataKeyNames="STATE_PARAM_VALUE_ID,STATE_PARAM_ID,PARAM_NAME" DataKeyNames="EMP_STATE_LOC_PRM_ID,STATE_PARAM_ID"
                                                    AutoGenerateColumns="false" DataSourceID="edsState">
                                                    <CommandItemTemplate>
                                                        <table id="tblCmdItmTemplate" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" ToolTip="Add State/ Local" OnClientClick="return imgAddState_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddState_OnClientClick(this);"
                                                                        CommandName="InitInsert" Text="Add State/ Local" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;" width="70px">
                                                                    <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CssClass="CheckSaveChanges"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="width: 63px; white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CssClass="CheckSaveChanges"
                                                                        CommandName="ShowFilter"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        CssClass="CheckSaveChanges" Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter StateEdit column"
                                                            InsertText="Save" UpdateText="Update" UniqueName="StateEditColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="STATE_LOCAL_PARAMETERS.TAX_AUTHORITIES.TAX_AUTH_CODE"
                                                            FilterControlAltText="Filter STATE_LOCAL_PARAMETERS.TAX_AUTHORITIES.TAX_AUTH_CODE column"
                                                            HeaderText="Tax Authority" SortExpression="STATE_LOCAL_PARAMETERS.TAX_AUTHORITIES.TAX_AUTH_CODE"
                                                            UniqueName="STATE_LOCAL_PARAMETERS.TAX_AUTHORITIES.TAX_AUTH_CODE" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataType="System.String">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblTaxAuth" runat="server" SkinID="NoBold" Text='<%# Eval("STATE_LOCAL_PARAMETERS.TAX_AUTHORITIES.TAX_AUTH_CODE") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:Label ID="lblTaxAuth" runat="server" SkinID="NoBold"></asp:Label>
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblTaxAuth" runat="server" SkinID="NoBold" Text='<%# Eval("STATE_LOCAL_PARAMETERS.TAX_AUTHORITIES.TAX_AUTH_CODE") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="130px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="130px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="STATE_LOCAL_PARAMETERS.PAYROLL_STATES.STATE_CODE"
                                                            FilterControlAltText="Filter STATE_LOCAL_PARAMETERS.PAYROLL_STATES.STATE_CODE column"
                                                            HeaderText="State" SortExpression="STATE_LOCAL_PARAMETERS.PAYROLL_STATES.STATE_CODE"
                                                            UniqueName="STATE_LOCAL_PARAMETERS.PAYROLL_STATES.STATE_CODE" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataType="System.String">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblStateCode" runat="server" SkinID="NoBold" Text='<%# Eval("STATE_LOCAL_PARAMETERS.PAYROLL_STATES.STATE_CODE") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:Label ID="lblStateCode" runat="server" SkinID="NoBold"></asp:Label>
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblStateCode" runat="server" SkinID="NoBold" Text='<%# Eval("STATE_LOCAL_PARAMETERS.PAYROLL_STATES.STATE_CODE") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="80px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="80px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="STATE_LOCAL_PARAMETERS.DESCRIPTION" FilterControlAltText="Filter STATE_LOCAL_PARAMETERS.DESCRIPTION column"
                                                            HeaderText="Parameter" SortExpression="STATE_LOCAL_PARAMETERS.DESCRIPTION" UniqueName="STATE_LOCAL_PARAMETERS.DESCRIPTION"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                            DataType="System.String">
                                                            <InsertItemTemplate>
                                                                <telerik:RadComboBox ID="rcbParameter" runat="server" DataSourceID="sdsParameter"
                                                                    SelectedValue='<%# Bind("STATE_PARAM_ID") %>' OnClientDropDownClosed="rcbParameter_OnClientDropDownClosed"
                                                                    ShowMoreResultsBox="true" EnableLoadOnDemand="true" DataValueField="state_param_id"
                                                                    DataTextField="param_desc" AutoPostBack="false" TabIndex="701" OnClientSelectedIndexChanged="rcbParameter_OnClientSelectedIndexChanged"
                                                                    OnClientKeyPressing="OnClientKeyPressing" DropDownWidth="600px" Filter="StartsWith"
                                                                    HighlightTemplatedItems="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                                    Width="90%" EmptyMessage="Select">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 220px;" align="left">
                                                                                    <asp:Label ID="lblHdrParameter" runat="server" Text="Parameter"></asp:Label>
                                                                                </td>
                                                                                <td style="width: 100px;" align="left">
                                                                                    <asp:Label ID="lblHdrState" runat="server" Text="State"></asp:Label>
                                                                                </td>
                                                                                <td style="width: 150px;" align="left">
                                                                                    <asp:Label ID="lblHdrTaxAuth" runat="server" Text="Tax Authority"></asp:Label>
                                                                                </td>
                                                                                <td style="display: none">
                                                                                    <asp:Label ID="lblHdrPrmName" runat="server" Text="Tax Authority"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 220px;">
                                                                                    <asp:Label ID="lblParamDesc" runat="server" SkinID="NoBold" Text='<%# Eval("PARAM_DESC") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="width: 100px;">
                                                                                    <asp:Label ID="lblStates" runat="server" SkinID="NoBold" Text='<%# Eval("STATE_CODE") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="width: 150px;">
                                                                                    <asp:Label ID="lblTaxCode" runat="server" SkinID="NoBold" Text='<%# Eval("TAX_AUTH_CODE") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="display: none">
                                                                                    <asp:Label ID="lblPrmName" runat="server" SkinID="NoBold" Text='<%# Eval("PARAM_NAME") %>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblErrParam" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvStateParam" runat="server" Display="Dynamic" ForeColor="Red"
                                                                    ControlToValidate="rcbParameter" ValidationGroup="vgState" ErrorMessage="Please select a Parameter"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblEmployerGL" runat="server" Text='<%# Eval("STATE_LOCAL_PARAMETERS.DESCRIPTION") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEmployerGL" runat="server" Text='<%# Eval("STATE_LOCAL_PARAMETERS.DESCRIPTION") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="220px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="STATE_PARAM_VALUES.DESCRIPTION" FilterControlAltText="Filter STATE_PARAM_VALUES.DESCRIPTION column"
                                                            HeaderText="Param Value" SortExpression="STATE_PARAM_VALUES.DESCRIPTION" UniqueName="STATE_PARAM_VALUES.DESCRIPTION"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%"
                                                            DataType="System.String">
                                                            <InsertItemTemplate>
                                                                <telerik:RadComboBox ID="rcbParamValue" runat="server" EnableLoadOnDemand="true"
                                                                    SelectedValue='<%# Bind("STATE_PARAM_VALUE_ID") %>' AppendDataBoundItems="true"
                                                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" DropDownWidth="400px"
                                                                    EmptyMessage="Select" Width="90%" HighlightTemplatedItems="true" AutoPostBack="false"
                                                                    TabIndex="702" OnClientDropDownClosed="rcbParamValue_OnClientDropDownClosed"
                                                                    OnClientDropDownOpened="rcbParamValue_OnClientDropDownOpened" OnClientKeyPressing="OnClientKeyPressing"
                                                                    OnClientSelectedIndexChanged="rcbParamValue_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbParamValue_OnClientItemsRequesting"
                                                                    OnClientItemsRequested="rcbParamValue_OnClientItemsRequested">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 250px;">
                                                                                    <asp:Label ID="lblDescription" runat="server" Text="Description">
                                                                                    </asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblParamValue" runat="server" Text="Param Value">
                                                                                    </asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ClientItemTemplate>
                                                          <table>
                                                               <tr>
                                                                   <td align="left" style="width: 250px;" >
                                                                        #= Attributes.state_param_value_desc #     
                                                                   </td>
                                                                   <td align="left" style="width: 100px;">
                                                                              #= Attributes.state_param_value #
                                                                   </td>
                                                                   
                                                              </tr>
                                                            </table>
                                                                    </ClientItemTemplate>
                                                                    <WebServiceSettings Path="EmployeePayrollInfo.aspx" Method="ParamValue">
                                                                    </WebServiceSettings>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblErrParamDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvParam" runat="server" Display="Dynamic" ForeColor="Red"
                                                                    ControlToValidate="rcbParamValue" ValidationGroup="vgState" ErrorMessage="Please select a value"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbParamValue" runat="server" EnableLoadOnDemand="true"
                                                                    ChangeTextOnKeyBoardNavigation="true" OnClientDropDownClosed="rcbParamValue_OnClientDropDownClosed"
                                                                    AppendDataBoundItems="true" MarkFirstMatch="true" DropDownWidth="400px" EmptyMessage="Select"
                                                                    Width="90%" HighlightTemplatedItems="true" AutoPostBack="false" TabIndex="702"
                                                                    Text='<%# Eval("STATE_PARAM_VALUES.DESCRIPTION") %>' OnClientKeyPressing="OnClientKeyPressing"
                                                                    OnClientSelectedIndexChanged="rcbParamValue_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbParamValue_OnClientItemsRequesting"
                                                                    OnClientItemsRequested="rcbParamValue_OnClientItemsRequested" OnClientDropDownOpened="rcbParamValue_OnClientDropDownOpened">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 250px;">
                                                                                    <asp:Label ID="lblDescription" runat="server" Text="Description">
                                                                                    </asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblParamValue" runat="server" Text="Param Value">
                                                                                    </asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ClientItemTemplate>
                                                          <table>
                                                               <tr>
                                                                   <td align="left" style="width: 250px;" >
                                                                        #= Attributes.state_param_value_desc #     
                                                                   </td>
                                                                   <td align="left" style="width: 100px;">
                                                                              #= Attributes.state_param_value #
                                                                   </td>
                                                                   
                                                              </tr>
                                                            </table>
                                                                    </ClientItemTemplate>
                                                                    <WebServiceSettings Path="EmployeePayrollInfo.aspx" Method="ParamValue">
                                                                    </WebServiceSettings>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblErrParamDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvParam" runat="server" Display="Dynamic" ForeColor="Red"
                                                                    ControlToValidate="rcbParamValue" ValidationGroup="vgState" ErrorMessage="Please select a value"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblStateValues" runat="server" Text='<%# Eval("STATE_PARAM_VALUES.DESCRIPTION") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="220px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PARAM_NAME" FilterControlAltText="Filter PARAM_NAME column"
                                                            FilterControlWidth="90%" HeaderText="Parameter (in Table)" SortExpression="PARAM_NAME"
                                                            DataType="System.String" UniqueName="PARAM_NAME" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true">
                                                            <%--    <InsertItemTemplate>
                                                            <asp:Label ID="lblName" runat="server" SkinID="NoBold"></asp:Label>
                                                        </InsertItemTemplate>--%>
                                                            <EditItemTemplate>
                                                                <%--<asp:Label ID="lblName" runat="server" SkinID="NoBold"  Text='<%# Bind("PARAM_NAME") %>'></asp:Label>--%>
                                                                <telerik:RadTextBox ID="rtbParamName" runat="server" Text='<%# Bind("PARAM_NAME") %>'
                                                                    Width="200px" MaxLength="60" ReadOnly="true" Style="text-transform: uppercase"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblName" runat="server" SkinID="NoBold" Text='<%# Eval("PARAM_NAME") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PARAM_VALUE" FilterControlAltText="Filter PARAM_VALUE column"
                                                            FilterControlWidth="90%" HeaderText="Value (in Table)" SortExpression="PARAM_VALUE"
                                                            UniqueName="PARAM_VALUE" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbParamVal" runat="server" Text='<%# Bind("PARAM_VALUE") %>'
                                                                    Width="200px" MaxLength="60" ReadOnly="true" Style="text-transform: uppercase"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblNote" runat="server" SkinID="NoBold" Text='<%# Eval("PARAM_VALUE") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="220px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Tax Authority - {0}?"
                                                            FilterControlAltText="Filter column column" UniqueName="StateDeleteColumn" ConfirmTextFields="STATE_LOCAL_PARAMETERS.TAX_AUTHORITIES.TAX_AUTH_CODE">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvDeposit" runat="server">
                                <telerik:RadGrid ID="rgDeposit" runat="server" AllowAutomaticDeletes="True" DataSourceID="edsDeposit"
                                    AllowFilteringByColumn="false" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                    Width="100%" AllowSorting="true">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="rgEarnings_OnGridCreated" OnCommand="rgDeposit_OnCommand"
                                            OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                    </ClientSettings>
                                    <ValidationSettings ValidationGroup="vgDeposit" />
                                    <MasterTableView EditMode="InPlace" DataKeyNames="DIR_DEP_ID" DataSourceID="edsDeposit"
                                        AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                        <CommandItemTemplate>
                                            <table id="tblCmItmTmplte" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="AddNewRecordButtonDeposit" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            CommandName="InitInsert" ToolTip="Add Deposit" OnClientClick="return imgAddFed_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkAddBtnDeposit" runat="server" OnClientClick="return imgAddFed_OnClientClick(this);"
                                                            CommandName="InitInsert" Text="Add Deposit" SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap;" width="70px">
                                                        <asp:LinkButton ID="lnkImgClearFilterDeposit" runat="server" Text="Clear Filter"
                                                            CssClass="CheckSaveChanges" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="width: 63px; white-space: nowrap">
                                                        <asp:LinkButton ID="lnkImgShowFilterDeposit" runat="server" Text="Show Filter" CssClass="CheckSaveChanges"
                                                            CommandName="ShowFilter"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" CssClass="CheckSaveChanges" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter DepositEdit column"
                                                InsertText="Save" UpdateText="Update" UniqueName="DepositEdit">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="ACCOUNT_TYPE" FilterControlAltText="Filter ACCOUNT_TYPE column"
                                                AutoPostBackOnFilter="true" HeaderText="Account Type" DataType="System.String"
                                                FilterControlWidth="70%" SortExpression="ACCOUNT_TYPE" UniqueName="ACCOUNT_TYPE"
                                                CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbAccntType" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                        Width="120px" TabIndex="400" HighlightTemplatedItems="true" SelectedValue='<%# Bind("ACCOUNT_TYPE") %>'
                                                        ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                        DataValueField="ACCOUNT_TYPE" DataTextField="ACCOUNT_TYPE">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="SAVING" Value="SAVING" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="CHECKING" Value="CHECKING" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblAccntTypeMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblITAccntType" SkinID="NoBold" runat="server" Text='<%# Eval("ACCOUNT_TYPE") %>'></asp:Label>
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbAccountType" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                        Width="80px" OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                        DataValueField="ACCOUNT_TYPE" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACCOUNT_TYPE").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbAccountType_OnClientSelectedIndexChanged" DataTextField="ACCOUNT_TYPE">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                            <telerik:RadComboBoxItem runat="server" Text="SAVING" Value="SAVING" />
                                                            <telerik:RadComboBoxItem runat="server" Text="CHECKING" Value="CHECKING" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbAccountType" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbAccountType_OnClientSelectedIndexChanged(sender, args) {
                                                                var ownerTableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    ownerTableView.filter("ACCOUNT_TYPE", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    ownerTableView.filter("ACCOUNT_TYPE", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="BANK_NAME" FilterControlAltText="Filter BANK_NAME column"
                                                AutoPostBackOnFilter="true" HeaderText="Bank Name" DataType="System.String" FilterControlWidth="70%"
                                                SortExpression="BANK_NAME" UniqueName="BANK_NAME" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbBankName" runat="server" Text='<%# Bind("BANK_NAME") %>'
                                                        Width="100px" MaxLength="40" TabIndex="401" Style="text-transform: uppercase">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblBankNameMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvBankName" runat="server" ControlToValidate="rtbBankName"
                                                        ErrorMessage="Please enter Name" Display="Dynamic" ForeColor="Red" ValidationGroup="vgDeposit"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblBankName" SkinID="NoBold" runat="server" Text='<%# Eval("BANK_NAME") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ROUTING_NUMBER" FilterControlAltText="Filter ROUTING_NUMBER column"
                                                AutoPostBackOnFilter="true" HeaderText="Routing Number" DataType="System.String"
                                                FilterControlWidth="70%" SortExpression="ROUTING_NUMBER" UniqueName="ROUTING_NUMBER"
                                                CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbRoutingNum" runat="server" Text='<%# Bind("ROUTING_NUMBER") %>'
                                                        Width="100px" TabIndex="402" MaxLength="20" Style="text-transform: uppercase">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblRoutingNumMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvRoutingNum" runat="server" ControlToValidate="rtbRoutingNum"
                                                        ErrorMessage="Please enter Routing No." Display="Dynamic" ForeColor="Red" ValidationGroup="vgDeposit"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRoutingNum" SkinID="NoBold" runat="server" Text='<%# Eval("ROUTING_NUMBER") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ACCOUNT_NUMBER" FilterControlAltText="Filter ACCOUNT_NUMBER column"
                                                AutoPostBackOnFilter="true" HeaderText="Account Number" DataType="System.String"
                                                FilterControlWidth="70%" SortExpression="ACCOUNT_NUMBER" UniqueName="ACCOUNT_NUMBER"
                                                CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbAccNum" runat="server" Text='<%# Bind("ACCOUNT_NUMBER") %>'
                                                        Width="100px" MaxLength="20" TabIndex="403" Style="text-transform: uppercase">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblAccNumMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvAccNum" runat="server" ControlToValidate="rtbAccNum"
                                                        ErrorMessage="Please enter Acc Num" Display="Dynamic" ForeColor="Red" ValidationGroup="vgDeposit"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblAccNum" SkinID="NoBold" runat="server" Text='<%# Eval("ACCOUNT_NUMBER") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DISTRIBUTION_AMOUNT" FilterControlAltText="Filter DISTRIBUTION_AMOUNT column"
                                                AutoPostBackOnFilter="true" HeaderText="Distribution Amount" DataType="System.Decimal"
                                                FilterControlWidth="70%" SortExpression="DISTRIBUTION_AMOUNT" UniqueName="DISTRIBUTION_AMOUNT"
                                                CurrentFilterFunction="EqualTo">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbDistAmt" runat="server" Text='<%# Bind("DISTRIBUTION_AMOUNT") %>'
                                                        Width="100px" MaxLength="10" TabIndex="404" NumberFormat-DecimalDigits="2" Style="text-transform: uppercase; text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblDistAmtMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvDistAmt" runat="server" ControlToValidate="rntbDistAmt"
                                                        ErrorMessage="Please enter Dist Amt" Display="Dynamic" ForeColor="Red" ValidationGroup="vgDeposit"></asp:RequiredFieldValidator>
                                                    <asp:RangeValidator ID="rvDisAmount" runat="server" MinimumValue="-999999.99" MaximumValue="999999.99"
                                                        ControlToValidate="rntbDistAmt" Display="Dynamic" ValidationGroup="vgDeposit"
                                                        ForeColor="Red" Type="Currency" Text="Field must be of <br/> form 999G999D99"
                                                        Font-Size="11px"></asp:RangeValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDistAmt" SkinID="NoBold" runat="server" Text='<%# String.Format("{0:n2}", Eval("DISTRIBUTION_AMOUNT")) %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Right" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DISTRIBUTION_PERCENT" FilterControlAltText="Filter DISTRIBUTION_PERCENT column"
                                                AutoPostBackOnFilter="true" HeaderText="Distribution Percent" DataType="System.Decimal"
                                                FilterControlWidth="70%" SortExpression="DISTRIBUTION_PERCENT" UniqueName="DISTRIBUTION_PERCENT"
                                                CurrentFilterFunction="EqualTo">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbDistPercent" runat="server" Text='<%# Bind("DISTRIBUTION_PERCENT") %>'
                                                        Width="100px" TabIndex="405" MaxLength="7" NumberFormat-DecimalDigits="2" Style="text-transform: uppercase; text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblDistPercentMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvDistPercent" runat="server" ControlToValidate="rntbDistPercent"
                                                        ErrorMessage="Please enter Dist Percent" Display="Dynamic" ForeColor="Red" ValidationGroup="vgDeposit"></asp:RequiredFieldValidator>
                                                    <asp:RangeValidator ID="rvDistPercent" runat="server" MinimumValue="-999.99" MaximumValue="999.99"
                                                        ControlToValidate="rntbDistPercent" Display="Dynamic" ValidationGroup="vgDeposit"
                                                        ForeColor="Red" Type="Currency" Text="Field must be of <br/> form 999D99" Font-Size="11px"></asp:RangeValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDistPercent" SkinID="NoBold" runat="server" Text='<%# String.Format("{0:n2}", Eval("DISTRIBUTION_PERCENT")) %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Right" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DEPOSIT_TO_TYPE" FilterControlAltText="Filter DEPOSIT_TO_TYPE column"
                                                AutoPostBackOnFilter="true" HeaderText="Deposit To Type" DataType="System.String"
                                                FilterControlWidth="70%" SortExpression="DEPOSIT_TO_TYPE" UniqueName="DEPOSIT_TO_TYPE"
                                                CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbDepToType" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                        DataTextField="DEPOSIT_TO_TYPE" TabIndex="406" HighlightTemplatedItems="true"
                                                        Width="120px" ChangeTextOnKeyBoardNavigation="true" DataValueField="DEPOSIT_TO_TYPE"
                                                        SelectedValue='<%# Bind("DEPOSIT_TO_TYPE") %>' OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="NET" Value="NET" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="DISTRIBUTION" Value="DISTRIBUTION" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblDepToTypeMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDepToType" SkinID="NoBold" runat="server" Text='<%# Eval("DEPOSIT_TO_TYPE") %>'></asp:Label>
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbDepositToType" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                        DataValueField="DEPOSIT_TO_TYPE" Width="100px" OnClientKeyPressing="OnClientKeyPressing"
                                                        ChangeTextOnKeyBoardNavigation="true" DataTextField="DEPOSIT_TO_TYPE" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DEPOSIT_TO_TYPE").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbDepositToType_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                            <telerik:RadComboBoxItem runat="server" Text="NET" Value="NET" />
                                                            <telerik:RadComboBoxItem runat="server" Text="DISTRIBUTION" Value="DISTRIBUTION" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbDepositToType" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbDepositToType_OnClientSelectedIndexChanged(sender, args) {
                                                                var ownerTableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    ownerTableView.filter("DEPOSIT_TO_TYPE", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    ownerTableView.filter("DEPOSIT_TO_TYPE", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DISTRIBUTION_SEQ" FilterControlAltText="Filter DISTRIBUTION_SEQ column"
                                                AutoPostBackOnFilter="true" HeaderText="Distribution Seq" DataType="System.Decimal"
                                                FilterControlWidth="70%" SortExpression="DISTRIBUTION_SEQ" UniqueName="DISTRIBUTION_SEQ"
                                                CurrentFilterFunction="EqualTo">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbDistSeq" NumberFormat-DecimalDigits="0" TabIndex="407"
                                                        Text='<%# Bind("DISTRIBUTION_SEQ") %>' MaxLength="3" runat="server" Width="80px"
                                                        Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblDistSeqMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvDistSeq" runat="server" ControlToValidate="rntbDistSeq"
                                                        ErrorMessage="Please enter Dist Seq" Display="Dynamic" ForeColor="Red" ValidationGroup="vgDeposit"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDistSeq" SkinID="NoBold" runat="server" Text='<%# Eval("DISTRIBUTION_SEQ") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Right" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Deposit - {0}?"
                                                FilterControlAltText="Filter column column" UniqueName="DepositDeleteColumn"
                                                ConfirmTextFields="BANK_NAME">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsDeposit" runat="server" DefaultContainerName="PayWorkEntities"
                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                    EntitySetName="DIRECT_DEPOSITS">
                                    <InsertParameters>
                                        <asp:Parameter Name="DISTRIBUTION_TYPE" DbType="String" DefaultValue="All" />
                                        <asp:Parameter Name="CHECK_NUM_FORMAT_WIDTH" DbType="String" DefaultValue="7" />
                                    </InsertParameters>
                                </asp:EntityDataSource>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvLeave" runat="server">
                                <table width="100%" runat="server" style="table-layout: fixed;">
                                    <tr>
                                        <td width="100%">
                                            <telerik:RadGrid ID="rgLeave" runat="server" AllowSorting="true" AllowAutomaticDeletes="true"
                                                AllowAutomaticInserts="true" Width="100%" AllowAutomaticUpdates="true" DataSourceID="edsLeave">
                                                <ClientSettings EnablePostBackOnRowClick="true">
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                    <ClientEvents OnGridCreated="rgLeave_OnGridCreated" OnRowClick="radgrid_OnRowClick"
                                                        OnCommand="rgLeave_OnCommand" OnRowSelecting="radgrid_OnRowSelecting" />
                                                </ClientSettings>
                                                <ValidationSettings ValidationGroup="vgleave" />
                                                <MasterTableView EditMode="InPlace" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                    AutoGenerateColumns="false" DataKeyNames="LEAVE_ACCRUAL_ID" DataSourceID="edsLeave">
                                                    <CommandItemTemplate>
                                                        <table id="tblCmdItmTemplate" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewRecordButtons" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" ToolTip="Add Leave" OnClientClick="return rgLeave_AddNewButton_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddBtns" runat="server" CommandName="InitInsert" Text="Add Leave"
                                                                        SkinID="NoBold" OnClientClick="return rgLeave_AddNewButton_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;" width="70px">
                                                                    <asp:LinkButton ID="lnkImgClearFilters" runat="server" Text="Clear Filter" CssClass="CheckSaveChanges"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="width: 63px; white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkImgShowFilters" runat="server" Text="Show Filter" CssClass="CheckSaveChanges"
                                                                        CommandName="ShowFilter"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefreshs" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        CssClass="CheckSaveChanges" Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter LeaveEdit column"
                                                            InsertText="Save" UpdateText="Update" UniqueName="LeaveEditColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                            FilterControlWidth="80%" HeaderText="Year" SortExpression="EFFECTIVE_DATE" DataType="System.Int64"
                                                            UniqueName="EFFECTIVE_DATE" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <InsertItemTemplate>
                                                                <telerik:RadDatePicker ID="rdpEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                    ClientEvents-OnDateSelected="rdpEffDate_OnDateSelected" DatePopupButton-Visible="false"
                                                                    Culture="en-US" Width="100px">
                                                                    <DateInput ID="diEffDate" runat="server" TabIndex="1001" DisplayDateFormat="yyyy"
                                                                        DateFormat="yyyy">
                                                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblrfvEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                                                    ErrorMessage="Please enter year" ForeColor="Red" Display="Dynamic" ValidationGroup="vgleave"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblEffectiveDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE", "{0:yyyy}") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEffectiveDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE", "{0:yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC"
                                                            FilterControlAltText="Filter CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC column"
                                                            FilterControlWidth="90%" HeaderText="Leave Desc" SortExpression="CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC"
                                                            DataType="System.String" UniqueName="CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <InsertItemTemplate>
                                                                <telerik:RadComboBox ID="rcbTimeCode" runat="server" DataTextField="CLIENT_PAY_TIME_DESC"
                                                                    SelectedValue='<%# Bind("CLI_PAY_TIME_ID") %>' DataValueField="CLI_PAY_TIME_ID"
                                                                    HighlightTemplatedItems="true" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                                                    OnClientDropDownClosed="ComboBoxClear_OnClientDropDownClosed" DataSourceID="sdsTimecode"
                                                                    MarkFirstMatch="true" TabIndex="1002" AppendDataBoundItems="true" Width="90%"
                                                                    ChangeTextOnKeyBoardNavigation="true" Height="250px" EmptyMessage="Select">
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 120px; white-space: nowrap">
                                                                                    <asp:Label ID="lblPayTimeCodes" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_PAY_TIME_DESC") %>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblrfvTimeCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvTimeCode" runat="server" ControlToValidate="rcbTimeCode"
                                                                    ErrorMessage="Please select Leave Desc" Display="Dynamic" ForeColor="Red" ValidationGroup="vgleave"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblAwarBal" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAwaBal" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="OPENING_BALANCE" FilterControlAltText="Filter OPENING_BALANCE column"
                                                            FilterControlWidth="80%" HeaderText="Bal Adj" SortExpression="OPENING_BALANCE"
                                                            DataType="System.Decimal" UniqueName="OPENING_BALANCE" CurrentFilterFunction="EqualTo"
                                                            AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblOpnBalance" runat="server" SkinID="NoBold" Text='<%# Eval("OPENING_BALANCE", "{0:n5}") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblOpnBal" runat="server" SkinID="NoBold" Text='<%# Eval("OPENING_BALANCE", "{0:n5}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="ACCRUED_BALANCE" FilterControlAltText="Filter ACCRUED_BALANCE column"
                                                            FilterControlWidth="80%" HeaderText="Accrued" SortExpression="ACCRUED_BALANCE"
                                                            DataType="System.Decimal" UniqueName="ACCRUED_BALANCE" CurrentFilterFunction="EqualTo"
                                                            AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblAccrBalance" runat="server" SkinID="NoBold" Text='<%# Eval("ACCRUED_BALANCE", "{0:n5}") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAccrBal" runat="server" SkinID="NoBold" Text='<%# Eval("ACCRUED_BALANCE", "{0:n5}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="AWARDED_BALANCE" FilterControlAltText="Filter AWARDED_BALANCE column"
                                                            FilterControlWidth="80%" HeaderText="Taken" SortExpression="AWARDED_BALANCE"
                                                            DataType="System.Decimal" UniqueName="AWARDED_BALANCE" CurrentFilterFunction="EqualTo"
                                                            AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblAwarBalance" runat="server" SkinID="NoBold" Text='<%# Eval("AWARDED_BALANCE", "{0:n5}") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAwarBal" runat="server" SkinID="NoBold" Text='<%# Eval("AWARDED_BALANCE", "{0:n5}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="AVAILABLE_BALANCE" FilterControlAltText="Filter AVAILABLE_BALANCE column"
                                                            FilterControlWidth="80%" HeaderText="End Bal" SortExpression="AVAILABLE_BALANCE"
                                                            DataType="System.Decimal" UniqueName="AVAILABLE_BALANCE" CurrentFilterFunction="EqualTo"
                                                            AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblAvaBlnce" runat="server" SkinID="NoBold" Text='<%# Eval("AVAILABLE_BALANCE", "{0:n5}") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAvaBal" runat="server" SkinID="NoBold" Text='<%# Eval("AVAILABLE_BALANCE", "{0:n5}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="LIABILITY_AMOUNT" FilterControlAltText="Filter LIABILITY_AMOUNT column"
                                                            FilterControlWidth="80%" HeaderText="Liability Amt" SortExpression="LIABILITY_AMOUNT"
                                                            DataType="System.Decimal" UniqueName="LIABILITY_AMOUNT" CurrentFilterFunction="EqualTo"
                                                            AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblLiabAmount" runat="server" SkinID="NoBold" Text='<%# Eval("LIABILITY_AMOUNT", "{0:n2}") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblLiabAmount" runat="server" SkinID="NoBold" Text='<%# Eval("LIABILITY_AMOUNT", "{0:n2}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="AVAILABLE_DATE" FilterControlAltText="Filter AVAILABLE_DATE column"
                                                            FilterControlWidth="80%" HeaderText="Available Date" SortExpression="AVAILABLE_DATE"
                                                            DataType="System.DateTime" UniqueName="AVAILABLE_DATE" CurrentFilterFunction="EqualTo"
                                                            AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadDatePicker ID="rdpAvailbleDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                    Culture="en-US" DbSelectedDate='<%# Bind("AVAILABLE_DATE") %>' Width="100px">
                                                                    <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                        TabIndex="1003">
                                                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblrfvAvaDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="EffDate" runat="server" ControlToValidate="rdpAvailbleDate"
                                                                    ErrorMessage="Please enter Available Date" ForeColor="Red" Display="Dynamic"
                                                                    ValidationGroup="vgleave"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("AVAILABLE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                            UniqueName="LeaveDeleteColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsLeave" runat="server" DefaultContainerName="AdminPayrollEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="LEAVE_ACCRUALS" Include="CLIENT_PAY_TIME_CODES, EMP_PAYROLL_INFO"
                                                OrderBy="it.[EFFECTIVE_DATE] DESC, it.CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC">
                                                <InsertParameters>
                                                    <asp:Parameter Name="CARRIED_OVER_FLAG" DbType="String" DefaultValue="N" />
                                                    <asp:ControlParameter ControlID="hfLeaveEffDate" DbType="DateTime" Name="EFFECTIVE_DATE" />
                                                </InsertParameters>
                                                <%-- <UpdateParameters>
                                                <asp:Parameter Name="CARRIED_OVER_FLAG" DbType="String" DefaultValue="N" />
                                            </UpdateParameters>--%>
                                            </asp:EntityDataSource>
                                            <asp:SqlDataSource ID="sdsTimecode" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT 
                                                                  CLIENT_PAY_TIME_DESC
                                                                , CLI_PAY_TIME_ID                                                                                    
                                                           FROM 
                                                                  CLIENT_PAY_TIME_CODES 
                                                           WHERE 
                                                                  CLIENT_PAY_INFO_ID=: P_CLIENT_PAY_INFO_ID">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="hfClientPayInfoId" Name="P_CLIENT_PAY_INFO_ID" Type="Int32"
                                                        PropertyName="Value" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                </table>
                                <table width="100%" runat="server" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgLeaveTransactions" runat="server" AllowSorting="true" AllowAutomaticInserts="true"
                                                Width="100%" AutoGenerateColumns="false" DataSourceID="edsTransaction">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="1" />
                                                    <ClientEvents OnGridCreated="rgLeave_OnGridCreated" OnRowClick="radgrid_OnRowClick"
                                                        OnCommand="rgLeaveTransactions_OnCommand" OnRowSelecting="radgrid_OnRowSelecting" />
                                                </ClientSettings>
                                                <ValidationSettings ValidationGroup="vgleaveTransaction" />
                                                <MasterTableView EditMode="InPlace" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                    DataKeyNames="LEAVE_ACCR_TXN_ID" AutoGenerateColumns="false" DataSourceID="edsTransaction">
                                                    <CommandItemTemplate>
                                                        <table id="tblCmdItmTemplate" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" ToolTip="Add Transaction" OnClientClick="return rgLeaveTransactions_AddButton_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Transaction"
                                                                        SkinID="NoBold" OnClientClick="return rgLeaveTransactions_AddButton_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;" width="70px">
                                                                    <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CssClass="CheckSaveChanges"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="width: 63px; white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CssClass="CheckSaveChanges"
                                                                        CommandName="ShowFilter"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        CssClass="CheckSaveChanges" Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter LeavetranEdit column"
                                                            InsertText="Save" UniqueName="LeaveTranEditColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="TXN_CATEGORY" FilterControlAltText="Filter TXN_CATEGORY column"
                                                            FilterControlWidth="80%" HeaderText="Category" SortExpression="TXN_CATEGORY"
                                                            DataType="System.String" UniqueName="TXN_CATEGORY" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblTxnCategory" runat="server" SkinID="NoBold" Text='<%# Eval("TXN_CATEGORY") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblTxnCategory" runat="server" SkinID="NoBold" Text='<%# Eval("TXN_CATEGORY") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="OPENING_BALANCE" FilterControlAltText="Filter OPENING_BALANCE column"
                                                            FilterControlWidth="80%" HeaderText="Bal Adj" SortExpression="OPENING_BALANCE"
                                                            DataType="System.Decimal" UniqueName="OPENING_BALANCE" CurrentFilterFunction="EqualTo"
                                                            AutoPostBackOnFilter="true">
                                                            <InsertItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbOpeningBal" MaxLength="12" NumberFormat-DecimalDigits="5"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2001" Text='<%# Bind("OPENING_BALANCE") %>'
                                                                    runat="server" Width="100px" Style="text-align: right;">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblrfvOpnBal" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvOpenBal" runat="server" ControlToValidate="rntbOpeningBal"
                                                                    ErrorMessage="Please enter Bal Adj" Display="Dynamic" ForeColor="Red" ValidationGroup="vgleaveTransaction"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblOpnBal" runat="server" SkinID="NoBold" Text='<%# Eval("OPENING_BALANCE", "{0:n5}") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblOpnBal" runat="server" SkinID="NoBold" Text='<%# Eval("OPENING_BALANCE", "{0:n5}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="ACCRUED_AMOUNT" FilterControlAltText="Filter ACCRUED_AMOUNT column"
                                                            FilterControlWidth="80%" HeaderText="Accrued" SortExpression="ACCRUED_AMOUNT"
                                                            DataType="System.Decimal" UniqueName="ACCRUED_AMOUNT" CurrentFilterFunction="EqualTo"
                                                            AutoPostBackOnFilter="true">
                                                            <InsertItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbAccruedAmt" MaxLength="12" NumberFormat-DecimalDigits="5"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2002" Text='<%# Bind("ACCRUED_AMOUNT") %>'
                                                                    runat="server" Width="100px" Style="text-align: right;">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblrfvAccruedAmt" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvAccrAmt" runat="server" ControlToValidate="rntbAccruedAmt"
                                                                    ErrorMessage="Please enter Accrued" Display="Dynamic" ForeColor="Red" ValidationGroup="vgleaveTransaction"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblAccrBalance" runat="server" SkinID="NoBold" Text='<%# Eval("ACCRUED_AMOUNT", "{0:n5}") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAccrBal" runat="server" SkinID="NoBold" Text='<%# Eval("ACCRUED_AMOUNT", "{0:n5}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="AWARDED_AMOUNT" FilterControlAltText="Filter AWARDED_AMOUNT column"
                                                            FilterControlWidth="80%" HeaderText="Taken" SortExpression="AWARDED_AMOUNT" DataType="System.Decimal"
                                                            UniqueName="AWARDED_AMOUNT" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <InsertItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbAwarAmt" MaxLength="12" NumberFormat-DecimalDigits="5"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2003" Text='<%# Bind("AWARDED_AMOUNT") %>'
                                                                    runat="server" Width="100px" Style="text-align: right;">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblrfvAwarAmt" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvAwarAmt" runat="server" ControlToValidate="rntbAwarAmt"
                                                                    ErrorMessage="Please enter Taken" Display="Dynamic" ForeColor="Red" ValidationGroup="vgleaveTransaction"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblAwarBalance" runat="server" SkinID="NoBold" Text='<%# Eval("AWARDED_AMOUNT", "{0:n5}") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAwarBal" runat="server" SkinID="NoBold" Text='<%# Eval("AWARDED_AMOUNT", "{0:n5}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="LIABILITY_AMOUNT" FilterControlAltText="Filter LIABILITY_AMOUNT column"
                                                            FilterControlWidth="80%" HeaderText="Liability Amt" SortExpression="LIABILITY_AMOUNT"
                                                            DataType="System.Decimal" UniqueName="LIABILITY_AMOUNT" CurrentFilterFunction="EqualTo"
                                                            AutoPostBackOnFilter="true">
                                                            <InsertItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbliability" MaxLength="12" NumberFormat-DecimalDigits="2"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2004" Text='<%# Bind("LIABILITY_AMOUNT") %>'
                                                                    runat="server" Width="100px" Style="text-align: right;">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblrfvLiabilityAmt" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvLiabilityAmt" runat="server" ControlToValidate="rntbliability"
                                                                    ErrorMessage="Please enter Liability Amt" Display="Dynamic" ForeColor="Red" ValidationGroup="vgleaveTransaction"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblLiabAmount" runat="server" SkinID="NoBold" Text='<%# Eval("LIABILITY_AMOUNT", "{0:n2}") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblLiabAmount" runat="server" SkinID="NoBold" Text='<%# Eval("LIABILITY_AMOUNT", "{0:n2}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="160px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PAYROLL_HDRS.PAYROLL_TXNS.CHECK_DATE" FilterControlAltText="Filter PAYROLL_HDRS.PAYROLL_TXNS.CHECK_DATE column"
                                                            FilterControlWidth="80%" HeaderText="Check Date" SortExpression="PAYROLL_HDRS.PAYROLL_TXNS.CHECK_DATE"
                                                            DataType="System.DateTime" UniqueName="PAYROLL_HDRS.PAYROLL_TXNS.CHECK_DATE"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblCheckDate" runat="server" SkinID="NoBold"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblCheckDate" runat="server" SkinID="NoBold" Text='<%# Eval("PAYROLL_HDRS.PAYROLL_TXNS.CHECK_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="COMMENTS" FilterControlAltText="Filter COMMENTS column"
                                                            FilterControlWidth="80%" HeaderText="Comment" SortExpression="COMMENTS" UniqueName="COMMENTS"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <InsertItemTemplate>
                                                                <telerik:RadTextBox ID="rtbComment" runat="server" MaxLength="240" Text='<%# Bind("COMMENTS") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2005" Width="100%" Style="text-transform: uppercase">
                                                                </telerik:RadTextBox>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblComment" runat="server" SkinID="NoBold" Text='<%# Eval("COMMENTS") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblCmmnt" runat="server" SkinID="NoBold" Text='<%# Eval("COMMENTS") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="TXN_TYPE" FilterControlAltText="Filter TXN_TYPE column"
                                                            FilterControlWidth="80%" HeaderText="Txn Type" SortExpression="TXN_TYPE" DataType="System.String"
                                                            UniqueName="TXN_TYPE" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblTxnType" runat="server" SkinID="NoBold" Text='<%# Eval("TXN_TYPE") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblTxnType" runat="server" SkinID="NoBold" Text='<%# Eval("TXN_TYPE") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PORTAL_SESSIONS.PORTAL_USERS.USERNAME" FilterControlAltText="Filter PORTAL_SESSIONS.PORTAL_USERS.USERNAME column"
                                                            FilterControlWidth="80%" HeaderText="Portal User" SortExpression="PORTAL_SESSIONS.PORTAL_USERS.USERNAME"
                                                            DataType="System.String" UniqueName="PORTAL_SESSIONS.PORTAL_USERS.USERNAME" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblUsername" runat="server" SkinID="NoBold"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblUsername" runat="server" SkinID="NoBold" Text='<%# Eval("PORTAL_SESSIONS.PORTAL_USERS.USERNAME") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="CREATED_BY" FilterControlAltText="Filter CREATED_BY column"
                                                            FilterControlWidth="80%" HeaderText="Created By" SortExpression="CREATED_BY"
                                                            DataType="System.String" UniqueName="CREATED_BY" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblCreatedBy" runat="server" SkinID="NoBold" Text='<%# Eval("CREATED_BY") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblCreatedBy" runat="server" SkinID="NoBold" Text='<%# Eval("CREATED_BY") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridDateTimeColumn DataField="CREATION_DATE" DataType="System.DateTime"
                                                            FilterControlAltText="Filter CREATION_DATE column" HeaderText="Creation Date"
                                                            SortExpression="CREATION_DATE" UniqueName="CREATION_DATE" CurrentFilterFunction="EqualTo"
                                                            PickerType="None" FilterDateFormat="MM-dd-yyyy" AutoPostBackOnFilter="true" DataFormatString="{0:MM-dd-yyyy}"
                                                            FilterControlWidth="70%" EnableTimeIndependentFiltering="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                                Wrap="False" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="False" />
                                                        </telerik:GridDateTimeColumn>
                                                        <%-- <telerik:GridTemplateColumn DataField="CREATION_DATE" FilterControlAltText="Filter CREATION_DATE column"
                                                        FilterControlWidth="80%" HeaderText="Creation Date" SortExpression="CREATION_DATE"
                                                        DataType="System.DateTime" UniqueName="CREATION_DATE" CurrentFilterFunction="EqualTo"
                                                        AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblCreatedDate" runat="server" SkinID="NoBold" Text='<%# Eval("CREATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                    </telerik:GridTemplateColumn>--%>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsTransaction" runat="server" DefaultContainerName="PayWorkEntities"
                                                EnableFlattening="False" EnableInsert="True" EntitySetName="LEAVE_ACCRUAL_TXNS"
                                                Include="PAYROLL_HDRS.PAYROLL_TXNS, PORTAL_SESSIONS.PORTAL_USERS" OrderBy="it.[LEAVE_ACCR_TXN_ID] DESC">
                                                <InsertParameters>
                                                    <asp:Parameter Name="ACTIVE_FLAG" DbType="String" DefaultValue="Y" />
                                                    <asp:ControlParameter ControlID="rgLeave" Name="LEAVE_ACCRUAL_ID" DbType="Int32"
                                                        PropertyName="SelectedValue" />
                                                </InsertParameters>
                                                <%--  <UpdateParameters>
                                                <asp:Parameter Name="ACTIVE_FLAG" DbType="String" DefaultValue="Y" />
                                                <asp:ControlParameter ControlID="rgLeave" Name="LEAVE_ACCRUAL_ID" DbType="Int32"
                                                    PropertyName="SelectedValue" />
                                            </UpdateParameters>--%>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvPredecessorWages" runat="server">
                                <table width="100%" runat="server" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgProdecessorWage" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                                AllowSorting="True" Width="100%" AllowFilteringByColumn="true">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgProdecessorWage_OnGridCreated" OnCommand="rgProdecessorWage_OnCommand"
                                                        OnBatchEditCellValueChanged="rgProdecessorWage_OnBatchEditCellValueChanged" OnRowDataBound="rgProdecessorWage_OnRowDataBound"
                                                        OnBatchEditOpened="rgProdecessorWage_OnBatchEditOpened" OnBatchEditClosed="rgProdecessorWage_OnBatchEditClosed" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                </ClientSettings>
                                                <ValidationSettings ValidationGroup="valPredecessorWages" />
                                                <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                    BatchEditingSettings-EditType="Row" EditMode="Batch" BatchEditingSettings-OpenEditingEvent="Click"
                                                    ClientDataKeyNames="TAX_YEAR, WAGES, EE_FICA_TAX, ER_FICA_TAX, EE_MEDICARE_TAX, EE_MEDICARE2_TAX,EMP_PRED_WAGE_ID">
                                                    <CommandItemSettings AddNewRecordText="Add Predecessor Wage" />
                                                    <CommandItemTemplate>
                                                        <table id="tblCmItmTmpltePrewages" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewRecordButtonPreWage" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" ToolTip="Add Predecessor Wage" OnClientClick="return AddNewRecordButtonPreWage_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap; width: 50px;">
                                                                    <asp:LinkButton ID="lnkAddBtnPreWages" runat="server" CommandName="InitInsert" Text="Add Predecessor Wage"
                                                                        SkinID="NoBold" OnClientClick="return AddNewRecordButtonPreWage_OnClientClick(this);"></asp:LinkButton>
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
                                                                <td align="right" style="white-space: nowrap;" width="70px">
                                                                    <asp:LinkButton ID="lnkPreWageClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkClearPredecesorFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="width: 63px; white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkPreWageShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkPreWageShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgPreWageRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgPreWageRefresh_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridTemplateColumn DataField="TAX_YEAR" FilterControlAltText="Filter TAX_YEAR column"
                                                            HeaderText="Tax Year" SortExpression="TAX_YEAR" UniqueName="TAX_YEAR" CurrentFilterFunction="EqualTo"
                                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" DataType="System.Int64">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbTaxYear" runat="server" Width="80px" MaxLength="4"
                                                                    TabIndex="3001" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    <NumberFormat DecimalDigits="0" GroupSeparator="" />
                                                                    <NegativeStyle Resize="None" />
                                                                    <ClientEvents OnBlur="rntbTaxYear_OnBlur" />
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lbltaxyear" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvTaxYear" runat="server" ControlToValidate="rntbTaxYear"
                                                                    ValidationGroup="valPredecessorWages" Display="Dynamic" ErrorMessage="Please enter Tax Year"
                                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                                <asp:RegularExpressionValidator ID="rfevTaxYear" runat="server" ControlToValidate="rntbTaxYear"
                                                                    ForeColor="Red" ValidationExpression="^[0-9]{4}$" Style="text-align: left;" Display="Dynamic"
                                                                    ValidationGroup="valPredecessorWages" ErrorMessage="Field must be of form 'yyyy'"
                                                                    font-family="Verdana" Font-Size="8pt">
                                                                </asp:RegularExpressionValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                              #= TAX_YEAR #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                            <ItemStyle Width="70px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="WAGES" FilterControlAltText="Filter WAGES column"
                                                            HeaderText="Wages" SortExpression="WAGES" UniqueName="WAGES" CurrentFilterFunction="EqualTo"
                                                            FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbwages" runat="server" MaxLength="12" Style="text-align: right"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-DecimalDigits="2"
                                                                    NumberFormat-GroupSeparator="," ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3002"
                                                                    Width="110px" MinValue="0">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblwages" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvWages" runat="server" ErrorMessage="Please enter Wages"
                                                                    ValidationGroup="valPredecessorWages" ForeColor="Red" Display="Dynamic" ControlToValidate="rntbwages"></asp:RequiredFieldValidator>
                                                                <asp:RangeValidator ID="rvWages" runat="server" MinimumValue="0" MaximumValue="99,999,999.99"
                                                                    ControlToValidate="rntbwages" ValidationGroup="valPredecessorWages" ForeColor="Red"
                                                                    Display="Dynamic" Type="Currency" Text="Field must be of form 99G999G999D99"></asp:RangeValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                              #= WAGES #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                            <ItemStyle Width="100px" HorizontalAlign="right" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="EE_FICA_TAX" FilterControlAltText="Filter EE_FICA_TAX column"
                                                            HeaderText="EE Soc Sec Tax" SortExpression="EE_FICA_TAX" UniqueName="EE_FICA_TAX"
                                                            CurrentFilterFunction="EqualTo" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbEEFICATax" runat="server" NumberFormat-DecimalDigits="2"
                                                                    MaxLength="13" TabIndex="3003" Width="110px" Style="text-align: right;" ClientEvents-OnKeyPress=" RestrictEnterKey"
                                                                    MinValue="0" NumberFormat-GroupSeparator=",">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblEEFICATax" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvEEFICATax" runat="server" ControlToValidate="rntbEEFICATax"
                                                                    ValidationGroup="valPredecessorWages" Display="Dynamic" ErrorMessage="Please enter EE Soc Sec Tax"
                                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                                <asp:RangeValidator ID="rvEEFICATax" runat="server" MinimumValue="0" MaximumValue="9,999,999,999.99"
                                                                    ControlToValidate="rntbEEFICATax" ValidationGroup="valPredecessorWages" ForeColor="Red"
                                                                    Display="Dynamic" Type="Currency" Text="Field must be of form 9G999G999G999D99"></asp:RangeValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                              #= EE_FICA_TAX #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                            <ItemStyle Width="100px" HorizontalAlign="right" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="ER_FICA_TAX" FilterControlAltText="Filter ER_FICA_TAX column"
                                                            HeaderText="ER Soc Sec Tax" SortExpression="ER_FICA_TAX" UniqueName="ER_FICA_TAX"
                                                            CurrentFilterFunction="EqualTo" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbERFICATax" runat="server" NumberFormat-DecimalDigits="2"
                                                                    MaxLength="13" TabIndex="3004" Width="110px" Style="text-align: right;" ClientEvents-OnKeyPress=" RestrictEnterKey"
                                                                    MinValue="0" NumberFormat-GroupSeparator=",">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblERFICATax" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvERFICATax" runat="server" ControlToValidate="rntbERFICATax"
                                                                    ValidationGroup="valPredecessorWages" Display="Dynamic" ErrorMessage="Please enter ER Soc Sec Tax"
                                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                                <asp:RangeValidator ID="rvERFICATax" runat="server" MinimumValue="0" MaximumValue="9,999,999,999.99"
                                                                    ControlToValidate="rntbERFICATax" ValidationGroup="valPredecessorWages" ForeColor="Red"
                                                                    Display="Dynamic" Type="Currency" Text="Field must be of form 9G999G999G999D99"></asp:RangeValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                              #= ER_FICA_TAX #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                            <ItemStyle Width="100px" HorizontalAlign="right" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="EE_MEDICARE_TAX" FilterControlAltText="Filter EE_MEDICARE_TAX column"
                                                            HeaderText="EE Medicare Tax" SortExpression="EE_MEDICARE_TAX" UniqueName="EE_MEDICARE_TAX"
                                                            CurrentFilterFunction="EqualTo" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbEEMedicareTax" runat="server" NumberFormat-DecimalDigits="2"
                                                                    MaxLength="13" TabIndex="3005" Width="110px" Style="text-align: right;" ClientEvents-OnKeyPress=" RestrictEnterKey"
                                                                    MinValue="0" NumberFormat-GroupSeparator=",">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblEEMedicareTax" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvEEMedicareTax" runat="server" ControlToValidate="rntbEEMedicareTax"
                                                                    ValidationGroup="valPredecessorWages" Display="Dynamic" ErrorMessage="Please enter EE Medicare Tax"
                                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                                <asp:RangeValidator ID="rvEEMedicareTax" runat="server" MinimumValue="0" MaximumValue="9,999,999,999.99"
                                                                    ControlToValidate="rntbEEMedicareTax" ValidationGroup="valPredecessorWages" ForeColor="Red"
                                                                    Display="Dynamic" Type="Currency" Text="Field must be of form 9G999G999G999D99"></asp:RangeValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                              #= EE_MEDICARE_TAX #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                            <ItemStyle Width="100px" HorizontalAlign="right" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="EE_MEDICARE2_TAX" FilterControlAltText="Filter EE_MEDICARE2_TAX column"
                                                            HeaderText="EE Medicare2 Tax" SortExpression="EE_MEDICARE2_TAX" UniqueName="EE_MEDICARE2_TAX"
                                                            CurrentFilterFunction="EqualTo" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbEEMedicare2Tax" runat="server" NumberFormat-DecimalDigits="2"
                                                                    MaxLength="13" TabIndex="3006" Width="110px" Style="text-align: right;" ClientEvents-OnKeyPress=" RestrictEnterKey"
                                                                    MinValue="0" NumberFormat-GroupSeparator=",">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblEEMedicare2Tax" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvEEMedicare2Tax" runat="server" ControlToValidate="rntbEEMedicare2Tax"
                                                                    ValidationGroup="valPredecessorWages" Display="Dynamic" ErrorMessage="Please enter EE Medicare2 Tax"
                                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                                <asp:RangeValidator ID="rvEEMedicare2Tax" runat="server" MinimumValue="0" MaximumValue="9,999,999,999.99"
                                                                    ControlToValidate="rntbEEMedicare2Tax" ValidationGroup="valPredecessorWages"
                                                                    Display="Dynamic" ForeColor="Red" Type="Currency" Text="Field must be of form 9G999G999G999D99"></asp:RangeValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                              #= EE_MEDICARE2_TAX #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                            <ItemStyle Width="100px" HorizontalAlign="right" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandPredecessor">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <telerik:RadListBox ID="rlbPredecessorWage" runat="server" Style="display: none;">
                                            </telerik:RadListBox>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                        </telerik:RadMultiPage>
                    </td>
                </tr>
            </table>
            <table id="tblRecipient" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwRecipients" runat="server" Behaviors="Move, Close" Width="850px"
                            VisibleStatusbar="false" Modal="true" VisibleOnPageLoad="false" Title="Recipients"
                            OnClientShow="rwRecipients_OnClientShow">
                            <ContentTemplate>
                                <table id="tblRecipientWindow" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgRecipient" runat="server" AllowFilteringByColumn="false" AutoGenerateColumns="false"
                                                AllowSorting="true" DataSourceID="edsRecipients">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="1" />
                                                    <ClientEvents OnGridCreated="rgRecipient_OnGridCreated" />
                                                </ClientSettings>
                                                <ValidationSettings ValidationGroup="vgRecipients" />
                                                <MasterTableView EditMode="InPlace" CommandItemDisplay="Top" DataKeyNames="PAY_REC_ID"
                                                    AllowMultiColumnSorting="true" DataSourceID="edsRecipients" AutoGenerateColumns="false">
                                                    <CommandItemTemplate>
                                                        <table id="tblCmItmTmplte" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px"></td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddBtn" Enabled="false" runat="server" CommandName="InitInsert"
                                                                        Text="Recipients" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;" width="70px">
                                                                    <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="width: 63px; white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridTemplateColumn DataField="PAYEE_SHORT_NAME" FilterControlAltText="Filter PAYEE_SHORT_NAME column"
                                                            HeaderText="Payee Short Name" SortExpression="PAYEE_SHORT_NAME" UniqueName="PAYEE_SHORT_NAME"
                                                            FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                            DataType="System.String">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPercentage" runat="server" SkinID="NoBold" Text='<%# Eval("PAYEE_SHORT_NAME") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="190px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="190px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PAYEE_FULL_NAME" FilterControlAltText="Filter PAYEE_FULL_NAME column"
                                                            HeaderText="Payee Full Name" SortExpression="PAYEE_FULL_NAME" UniqueName="PAYEE_FULL_NAME"
                                                            FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                            DataType="System.String">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblFullName" runat="server" SkinID="NoBold" Text='<%# Eval("PAYEE_FULL_NAME") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="190px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="190px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="ADDRESS1" FilterControlAltText="Filter ADDRESS1 column"
                                                            HeaderText="Address1" SortExpression="ADDRESS1" UniqueName="ADDRESS1" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataType="System.String">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAdd1" runat="server" SkinID="NoBold" Text='<%# Eval("ADDRESS1") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="240px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="240px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="ADDRESS2" FilterControlAltText="Filter ADDRESS2 column"
                                                            HeaderText="Address2" SortExpression="ADDRESS2" UniqueName="ADDRESS2" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataType="System.String">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAdd2" runat="server" SkinID="NoBold" Text='<%# Eval("ADDRESS2") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="240px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="240px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="CITY" FilterControlAltText="Filter CITY column"
                                                            HeaderText="City" SortExpression="CITY" UniqueName="CITY" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataType="System.String">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblCity" runat="server" SkinID="NoBold" Text='<%# Eval("CITY") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="120px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="ZIP" FilterControlAltText="Filter ZIP column"
                                                            HeaderText="Zip" SortExpression="ZIP" UniqueName="ZIP" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataType="System.String">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblZip" runat="server" SkinID="NoBold" Text='<%# Eval("ZIP") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="110px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="110px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="STATE" FilterControlAltText="Filter STATE column"
                                                            HeaderText="State" SortExpression="STATE" UniqueName="STATE" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataType="System.String">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblState" runat="server" SkinID="NoBold" Text='<%# Eval("STATE") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="80px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="80px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                                                            FilterControlWidth="70%" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                            HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblReceipEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                                            FilterControlWidth="70%" SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblReceipTermDate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="REFERENCE" FilterControlAltText="Filter REFERENCE column"
                                                            HeaderText="Reference" SortExpression="REFERENCE" UniqueName="REFERENCE" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataType="System.String">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblRef" runat="server" SkinID="NoBold" Text='<%# Eval("REFERENCE") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="240px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="false"
                                                                Width="240px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                                            HeaderText="Memo" SortExpression="MEMO" UniqueName="MEMO" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataType="System.String">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblMemo" runat="server" SkinID="NoBold" Text='<%# Eval("MEMO") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="250px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Wrap="true"
                                                                Width="250px" />
                                                        </telerik:GridTemplateColumn>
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
            <asp:EntityDataSource ID="edsPayroll" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                EnableDelete="true" EnableUpdate="true" EntitySetName="EMP_PAYROLL_INFO" Where="it.EMP_PAY_INFO_ID=@P_EMP_PAY_INFO_ID">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfEmpPayInfoID" Name="P_EMP_PAY_INFO_ID" Type="Int32"
                        PropertyName="Value" />
                </WhereParameters>
                <UpdateParameters>
                    <asp:Parameter Name="OWNER_FLAG" DbType="String" />
                </UpdateParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsEmployee" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                EnableDelete="true" EnableInsert="true" EnableUpdate="true" EntitySetName="PARTIES">
                <InsertParameters>
                    <asp:Parameter DbType="String" DefaultValue="PER" Name="PTY_TYPE" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:Parameter Name="PTY_NUM" DbType="String" />
                </UpdateParameters>
            </asp:EntityDataSource>
            <%--<asp:EntityDataSource ID="edsEmpmnt" runat="server" DefaultContainerName="PayrollEmpHrInfo"
            EnableDelete="true" EnableInsert="true" EnableUpdate="true" EntitySetName="GROUP_INSURED"
            Include="GROUPS">
            <InsertParameters>
                <asp:Parameter Name="COBRA_FLAG" DbType="String" DefaultValue="N" />
                <asp:Parameter Name="PORTAL_VIEW_FLAG" DbType="String" DefaultValue="Y" />
                <asp:Parameter Name="COBRA_SUBSIDY_FLAG" DbType="String" DefaultValue="N" />
                <asp:ControlParameter ControlID="hfPtySelID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
            </InsertParameters>
            <UpdateParameters>
                <asp:Parameter Name="COBRA_FLAG" DbType="String" DefaultValue="N" />
                <asp:Parameter Name="PORTAL_VIEW_FLAG" DbType="String" DefaultValue="Y" />
                <asp:Parameter Name="COBRA_SUBSIDY_FLAG" DbType="String" DefaultValue="N" />
                <asp:ControlParameter ControlID="hfPtySelID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
            </UpdateParameters>
        </asp:EntityDataSource>--%>
            <%-- <asp:EntityDataSource ID="edsAddress" runat="server" ConnectionString="name=ucAddress"
            DefaultContainerName="ucAddress" AutoSort="true" EnableFlattening="False" EntitySetName="ADDRESSES"
            EnableDelete="True" EnableInsert="True" EnableUpdate="True" Include="ADDRESS_TYPES"
            OrderBy="it.[ACTIVE_FLAG] DESC, it.[EFFECTIVE_DATE] DESC, it.[TERMINATION_DATE] DESC">
            <InsertParameters>
                <asp:Parameter Name="ACTIVE_FLAG" DbType="String" DefaultValue="Y" />
                <asp:ControlParameter Name="PTY_ID" ControlID="hfAddId" DbType="String" PropertyName="Value" />
            </InsertParameters>
            <UpdateParameters>
                <asp:Parameter Name="ACTIVE_FLAG" DbType="String" DefaultValue="Y" />
                <asp:ControlParameter Name="PTY_ID" ControlID="hfAddId" DbType="String" PropertyName="Value" />
            </UpdateParameters>
        </asp:EntityDataSource>--%>
            <asp:EntityDataSource ID="edsAddresses" runat="server" DefaultContainerName="ucAddress"
                EnableFlattening="False" EntitySetName="ADDRESSES" EnableDelete="True" EnableInsert="True"
                EnableUpdate="True" Include="ADDRESS_TYPES" OrderBy="it.[ACTIVE_FLAG] DESC, it.[EFFECTIVE_DATE] DESC, it.[TERMINATION_DATE] DESC">
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPtyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                    <asp:Parameter Name="ACTIVE_FLAG" DbType="String" DefaultValue="Y" />
                </InsertParameters>
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsPayrollStates" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT STATE_CODE
                                             ,PAYROLL_STATE_ID
                                             ,STATE_NAME                                            
                                       FROM  
                                             payroll_states
                                       ORDER BY 
                                              STATE_CODE ASC"></asp:SqlDataSource>
            <asp:EntityDataSource ID="edsTaxFiling" runat="server" EnableDelete="true" EnableInsert="true"
                DefaultContainerName="PayrollEmpHrInfo" EnableUpdate="true" EnableFlattening="false"
                EntitySetName="EMP_TAX_FILING_STATUS" Include="EMP_PAYROLL_INFO">
                <InsertParameters>
                    <asp:Parameter Name="IGNORE_CALC_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="FICA_EXEMPT_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="FUTA_EXEMPT_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="SUTA_EXEMPT_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="STATUTORY_EMPLOYEE_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="THIRD_PTY_SICKPAY_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="RETIREMENT_PLAN_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="HIREACT_ELIGIBLE_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="W4_2020_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="TWO_JOBS_FLAG" DbType="String" DefaultValue="N" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:Parameter Name="IGNORE_CALC_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="FICA_EXEMPT_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="FUTA_EXEMPT_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="SUTA_EXEMPT_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="STATUTORY_EMPLOYEE_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="THIRD_PTY_SICKPAY_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="RETIREMENT_PLAN_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="HIREACT_ELIGIBLE_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="W4_2020_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="TWO_JOBS_FLAG" DbType="String" DefaultValue="N" />
                </UpdateParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsEarnings" runat="server" DefaultContainerName="PayWorkEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="EMP_SCH_EARNINGS" Include="CLIENT_EARNINGS.EARNINGS, EMP_PAYROLL_INFO, CLIENT_EARNINGS"
                OrderBy="CASE WHEN it.termination_date IS NULL THEN
                                              1
                                         ELSE
                                              2
                                         END,
                                            it.termination_date desc">
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsClientEarning" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="           SELECT
                                               csev.client_earning_id
                                             , csev.earning_code               
                                             , csev.client_earning_desc
                                             , csev.data_type
                                             , csev.description
                                             , csev.in_out_earn_flag
                                        FROM
                                             client_earnings_view    csev
                                        WHERE
                                            csev.grp_id= :P_GRP_ID 
                                             AND 
                                                  NOT EXISTS
                                                           (SELECT 
                                                                  1 
                                                             FROM 
                                                                 emp_sch_earnings ese
                                                            WHERE 
                                                                 ese.client_earning_id = csev.client_earning_id 
                                                                 AND ese.emp_pay_info_id= :P_EMP_PAY_INFO_ID
                                                                 AND ese.termination_date IS NULL)">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfGrpID" Name="P_GRP_ID" Type="Int32" PropertyName="Value" />
                    <asp:ControlParameter ControlID="hfEmpPayInfoID" Name="P_EMP_PAY_INFO_ID" Type="Int32"
                        PropertyName="Value" />
                </SelectParameters>
            </asp:SqlDataSource>
            <asp:EntityDataSource ID="edsDeduction" runat="server" DefaultContainerName="PayWorkEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="EMP_SCH_DEDUCTIONS" Include="CLIENT_DEDUCTIONS.DEDUCTIONS, CLIENT_DEDUCTIONS, EARN_DED_FREQUENCIES, EMP_PAYROLL_INFO, CLIENT_MATCH_HDRS, PAY_RECIPIENTS, EARN_DED_FREQUENCIES1"
                OrderBy="CASE WHEN it.termination_date IS NULL THEN
                                              1
                                         ELSE
                                              2
                                         END, 
                                              it.termination_date DESC,it.garnishment_priority">
                <InsertParameters>
                    <asp:Parameter Name="EMP_LIMIT_FLAG" Type="String" DefaultValue="N" />
                </InsertParameters>
                <%--  <UpdateParameters>
                <asp:Parameter Name="EMP_LIMIT_FLAG" Type="String" DefaultValue="N" />
            </UpdateParameters>--%>
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsClientDeduction" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
                                csdv.client_deduction_id
                              , csdv.deduction_code
                              , csdv.client_deduction_desc
                              , csdv.description
                              , csdv.default_percent
                              , csdv.data_type
                        FROM
                               client_deductions_view   csdv
                        WHERE
                               csdv.grp_id= :P_GRP_ID
                               AND 
                                     NOT EXISTS(
                                                SELECT 
                                                       1 
                                                  FROM 
				                                         emp_sch_deductions 
			                                     WHERE 
				                                        client_deduction_id = csdv.client_deduction_id 
				                                        AND emp_pay_info_id= :P_EMP_PAY_INFO_ID
				                                        AND termination_date IS NULL) ">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfGrpID" Name="P_GRP_ID" Type="Int32" PropertyName="Value" />
                    <asp:ControlParameter ControlID="hfEmpPayInfoID" Name="P_EMP_PAY_INFO_ID" Type="Int32"
                        PropertyName="Value" />
                </SelectParameters>
            </asp:SqlDataSource>
            <asp:SqlDataSource ID="sdsMatcth" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
                                  cli_mch_hdr_id
                                , match_code
                                , description
                            FROM
                                  client_match_view
                            WHERE
                                  grp_id = :P_GRP_ID">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfGrpID" Name="P_GRP_ID" Type="Int32" PropertyName="Value" />
                </SelectParameters>
            </asp:SqlDataSource>
            <asp:SqlDataSource ID="sdsEmpFrqCode" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT 
                                earn_ded_frq_id
                              , frq_code
                              , description 
                          FROM 
                              earn_ded_frequencies 
                          WHERE 
                                limit_flag='Y'"></asp:SqlDataSource>
            <%--<asp:SqlDataSource ID="sdsErFrqCode" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT 
                                earn_ded_frq_id
                              , frq_code
                              , description 
                          FROM 
                              earn_ded_frequencies 
                          WHERE 
                                limit_flag='Y'"></asp:SqlDataSource>--%>
            <asp:SqlDataSource ID="sdsPayee" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
                                   pay_rec_id
                                 , emp_pay_info_id
                                 , payee_short_name
                                 , payee_full_name
                                 , reference
                            FROM
                                   emp_payee_view
                            WHERE
                                  emp_pay_info_id = :P_EMP_PAY_INFO_ID">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfEmpPayInfoID" Name="P_EMP_PAY_INFO_ID" Type="Int32"
                        PropertyName="Value" />
                </SelectParameters>
            </asp:SqlDataSource>
            <asp:EntityDataSource ID="edsRecipients" runat="server" DefaultContainerName="PayWorkEntities"
                EnableFlattening="False" EntitySetName="PAY_RECIPIENTS">
                <InsertParameters>
                    <asp:Parameter Name="MEDICAL_SUPPORT_FLAG" DbType="String" DefaultValue="Y" />
                </InsertParameters>
                <%-- <UpdateParameters>
                <asp:Parameter Name="MEDICAL_SUPPORT_FLAG" DbType="String" DefaultValue="Y" />
            </UpdateParameters>--%>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsState" runat="server" Include="STATE_LOCAL_PARAMETERS.TAX_AUTHORITIES, STATE_LOCAL_PARAMETERS.PAYROLL_STATES, EMP_PAYROLL_INFO, STATE_PARAM_VALUES, STATE_LOCAL_PARAMETERS"
                DefaultContainerName="AdminPayrollEntities" EnableFlattening="False" EntitySetName="EMP_STATE_LOCAL_PARAMS"
                EnableInsert="true" EnableDelete="true" EnableUpdate="true" OrderBy="it.STATE_LOCAL_PARAMETERS.PAYROLL_STATES.STATE_CODE, it.STATE_LOCAL_PARAMETERS.DISPLAY_ORDER">
                <UpdateParameters>
                    <asp:Parameter DbType="Int32" Name="STATE_PARAM_VALUE_ID" />
                </UpdateParameters>
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsParameter" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
                                                                param_desc
                               , state_param_id
                               , param_name
                               , state_code
                               , tax_auth_code
                               , display_order
                         FROM
                              state_local_params_view    slpv
                         WHERE
                                 (STATE_CODE = :P_STATE_CODE OR 
                                         (state_code IN 
                                                      (SELECT 
                                                             state 
                                                       FROM 
                                                             client_work_sites 
                                                       WHERE 
                                                              client_pay_info_id = (SELECT
                                                                                          client_pay_info_id
                                                                                    FROM
                                                                                          emp_payroll_info
                                                                                    WHERE
                                                                                           GRP_INS_ID = :P_GRP_INS_ID )))) 
                                           AND NOT EXISTS(SELECT 
                                                                    1 
                                                           FROM 
                                                               emp_state_local_params 
                                                           WHERE 
                                                               state_param_id = slpv.state_param_id 
                                                               AND emp_pay_info_id = (SELECT 
						                                                                    emp_pay_info_id
						                                                                FROM
						                                                                    emp_payroll_info
						                                                                WHERE
      							                                                            GRP_INS_ID = :P_GRP_INS_ID))
                                  ORDER BY
                                        slpv.state_code 
                                      , slpv.display_order">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfGrpInsID" Name="P_GRP_INS_ID" DbType="Int32" PropertyName="Value" />
                    <asp:ControlParameter ControlID="hfStateCode" Name="P_STATE_CODE" DbType="String"
                        PropertyName="Value" />
                </SelectParameters>
            </asp:SqlDataSource>
            <asp:Button ID="btnReceipient" runat="server" Style="display: none" />
            <div id="divAttach" runat="server">
                <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
            </div>
            <UC:ucPayPartySearch ID="ucPayPartySearch" runat="server" />
        </div>
    </form>
</body>
</html>
