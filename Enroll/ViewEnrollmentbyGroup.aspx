<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ViewEnrollmentbyGroup.aspx.vb"
    Inherits="Enroll_ViewEnrollmentbyGroup" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        div.RadGrid .rgRow > td, div.RadGrid .rgAltRow > td, div.RadGrid .rgEditRow > td, div.RadGrid .rgFooter > td
        {
            padding-top: 0px;
            padding-bottom: 0px;
        }
    </style>
</head>
<body>
    <form id="fmViewEnrollGroup" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmViewEnrollGroup" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpViewEnrollGroup" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbSearchGroup" runat="server">
            <script language="javascript" type="text/javascript">


                function imgFindbtn_OnClientClick(sender) {
                    ucSearchGroup("", "N");
                    return false;
                }

                function ucSearchGroupResult(grpnum, GrpId, Context, Name) {
                    $find("<%=ucGroupForGrid.ClientID %>" + "_rcbGroup").clearItems();
                    $find("<%=ucGroupForGrid.ClientID %>" + "_rcbGroup").clearSelection();
                    $find("<%=ucGroupForGrid.ClientID %>" + "_rcbGroup").set_text(grpnum);
                    $find("<%=ucGroupForGrid.ClientID %>" + "_rcbGroup").set_value(GrpId);
                    document.getElementById("lblGroupName").innerHTML = Name;
                    document.getElementById("<%= cbActive.ClientID %>").checked = false;
                    $find("<%= ralpViewEnrollGroup.ClientID %>").show("<%= tblViewEnrollGroup.ClientID %>");
                    PageMethods.GetEmpCount(GrpId, GetEmpCountSuccess, GetEmpCountFailure);
                }

                function rtsViewEnrollByGroup_OnClientTabSelected(sender, args) {
                    if (sender.findTabByText("Employees").get_selected()) {
                        BindEmployees();
                    }
                    if (sender.findTabByText("Plans").get_selected()) {
                        BindPlans();
                    }
                    return false;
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rcbComboBox_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "10" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbcombobox_OnClientItemsRequested(sender, args) {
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
                                    sender.hideDropDown();
                                    return false;
                                }
                            }
                        }
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <telerik:RadScriptBlock ID="rsbViewEnrollGroupEmpTab" runat="server">
            <script language="javascript" type="text/javascript">
                var avoidEmpRebind = "N";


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
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                    var tabStrip = $find("<%= rtsViewEnrollByGroup.ClientID %>");
                    if (tabStrip != null) {
                        if (tabStrip.get_selectedTab().get_text() == "Employees") {
                            BindEmptyEmployees();
                            var rgEmployees = $find("<%= rgEmployees.ClientID %>");
                            rgEmployees.get_masterTableView().hideFilterItem();
                            $telerik.findElement(rgEmployees.get_element(), "lnkEmpClearFilter").style.display = "none";
                        }

                    }
                    document.getElementById("<%= cbActive.ClientID %>").style.display = "none";
                    document.getElementById("<%= cbActive.ClientID %>").nextSibling.innerHTML = "";

                    var rgPlans = $find("<%= rgPlans.ClientID %>");
                    rgPlans.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgPlans.get_element(), "lnkPlnClearFilter").style.display = "none";

                    var rgPlanParticipants = $find("<%= rgPlanParticipants.ClientID %>");
                    rgPlanParticipants.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgPlanParticipants.get_element(), "lnkPlnPrtClearFilter").style.display = "none";
                    $find("<%= rbBeneficiaries.ClientID %>").set_visible(false);
                    $find("<%= rbFlex.ClientID %>").set_visible(false);
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null)
                        document.getElementById("lblGroupName").innerHTML = sender.get_selectedItem().get_attributes().getAttribute("name");

                    document.getElementById("<%= cbActive.ClientID %>").checked = false;
                    $find("<%= ralpViewEnrollGroup.ClientID %>").show("<%= tblViewEnrollGroup.ClientID %>");
                    PageMethods.GetEmpCount(sender.get_value(), GetEmpCountSuccess, GetEmpCountFailure);
                    return false;
                }

                function GetEmpCountSuccess(retList) {
                    if (retList.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= lblActive.ClientID %>").innerHTML = retList.split("|")[1];
                        document.getElementById("<%= lblEmpCount.ClientID %>").innerHTML = retList.split("|")[2];
                    }
                    else {
                        $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                        alert(retList.split("|")[1]);
                        return false;
                    }
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                    var tabStrip = $find("<%= rtsViewEnrollByGroup.ClientID %>");
                    if (tabStrip != null) {
                        if (tabStrip.get_selectedTab().get_text() == "Plans")
                            BindPlans();
                        else
                            BindEmployees();
                    }
                    return false;
                }

                function GetEmpCountFailure(result) {
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function rcbGroup_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("lblGroupName").innerHTML = "";
                        sender.clearItems;
                        sender.clearSelected;
                        var tabStrip = $find("<%= rtsViewEnrollByGroup.ClientID %>");
                        if (tabStrip != null) {
                            if (tabStrip.get_selectedTab().get_text() == "Plans") {
                                clearFilterPlans();
                                filterFunctionPlans();
                                BindEmptyPlans();
                            }
                            else
                                BindEmptyEmployees();
                        }
                    }
                    return false;
                }

                function rgEmployees_OnGridCreated(sender, args) {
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
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decidedHeight = 0;
                    if ($telerik.findElement(sender.get_element(), "lnkEmpShowFilter").innerHTML == "Hide Filter")
                        decidedHeight = browserWinHeight - 285;
                    else
                        decidedHeight = browserWinHeight - 255;

                    if (decidedHeight > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHeight + "px";
                    }
                }

                // To assign empty Grid
                function BindEmptyEmployees() {
                    var masterTableView = $find("<%= rgEmployees.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgEmployees_OnGridCreated($find("<%= rgEmployees.ClientID %>"), "");
                    }
                    return false;
                }

                function lnkEmpClearFilter_OnClientClick(sender) {
                    clearFilterEmployees();
                    filterFunctionEmployees();
                    BindEmployees();
                    return false;
                }

                function lnkEmpShowFilter_OnClientClick(sender) {
                    var rgEmployees = $find("<%= rgEmployees.ClientID %>");
                    if (sender.innerHTML == "Show Filter") {
                        sender.innerHTML = "Hide Filter";
                        rgEmployees.get_masterTableView().showFilterItem();
                        $telerik.findElement(rgEmployees.get_element(), "lnkEmpClearFilter").style.display = "";
                        rgEmployees_OnGridCreated($find("<%= rgEmployees.ClientID %>"), "");
                    }
                    else {
                        sender.innerHTML = "Show Filter";
                        rgEmployees.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgEmployees.get_element(), "lnkEmpClearFilter").style.display = "none";
                        clearFilterEmployees();
                        filterFunctionEmployees();
                        BindEmployees();
                    }
                    return false;
                }

                function imgRefreshEmp_OnClientClick(sender) {
                    BindEmployees();
                    return false;
                }

                function clearFilterEmployees() {
                    var rgEmployees = $find("<%= rgEmployees.ClientID %>");
                    var filterRow = $telerik.$(rgEmployees.get_element()).find(".rgFilterRow");
                    rgEmployees.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "fidSSN").value = "";
                    $telerik.findElement(filterRow[0], "name").value = "";
                    $telerik.findElement(filterRow[0], "firstName").value = "";
                    $telerik.findElement(filterRow[0], "annualSal").value = "";
                    $telerik.findElement(filterRow[0], "benAnnualSal").value = "";
                    $telerik.findElement(filterRow[0], "hireDate").value = "";
                    $telerik.findElement(filterRow[0], "termDate").value = "";
                    $telerik.findElement(filterRow[0], "eventCode").value = "";
                    var rcbCobraEmp = $telerik.findControl(filterRow[0], "rcbCobraEmp")
                    avoidEmpRebind = "Y";
                    if (rcbCobraEmp.get_value() != "All") {
                        rcbCobraEmp.findItemByText("All").select();
                    }
                    var rcbportalViewFlag = $telerik.findControl(filterRow[0], "rcbportalViewFlag")
                    if (rcbportalViewFlag.get_value() != "All") {
                        rcbportalViewFlag.findItemByText("All").select();
                    }
                    avoidEmpRebind = "N";
                    $telerik.findElement(filterRow[0], "description").value = "";
                    $telerik.findElement(filterRow[0], "portalViewFlag").value = "";
                    $telerik.findElement(filterRow[0], "benClassCode").value = "";
                    $telerik.findElement(filterRow[0], "benefitClassDesc").value = "";
                    $telerik.findElement(filterRow[0], "desigClsCode").value = "";
                    $telerik.findElement(filterRow[0], "benDescription").value = "";
                    $telerik.findElement(filterRow[0], "payDescription").value = "";
                    $telerik.findElement(filterRow[0], "member_id").value = "";
                    return false;
                }

                function filterFunctionEmployees() {
                    var rgEmployees = $find("<%= rgEmployees.ClientID %>");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("fidSSN").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("name").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("firstName").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("annualSal").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("benAnnualSal").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("hireDate").set_filterFunction("EqualTo");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("termDate").set_filterFunction("EqualTo");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("firstName").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("eventCode").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("description").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("benClassCode").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("benefitClassDesc").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("desigClsCode").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("benDescription").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("payDescription").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("member_id").set_filterFunction("StartsWith");
                    return false;
                }

                function rgEmployees_OnCommand(sender, args) {
                    if (avoidEmpRebind == "N") {
                        if (args.get_commandName() == "Filter" ||args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            BindEmployees();
                        }
                    }
                    args.set_cancel(true);
                    return false;
                }

                function rgEmployees_OnRowDataBound(sender, args) {
                    if ($find("<%= rgEmployees.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        document.getElementById("<%= cbActive.ClientID %>").style.display = "";
                        document.getElementById("<%= cbActive.ClientID %>").nextSibling.innerHTML = "Show Active Only";
                    }
                }


                function BindEmployees() {
                    
                    var masterTableView = $find("<%= rgEmployees.ClientID %>").get_masterTableView();
                    var grp_id = $find("<%=ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    if (masterTableView != null && grp_id != "") {
                        $find("<%= ralpViewEnrollGroup.ClientID %>").show("<%= tblViewEnrollGroup.ClientID %>");
                        PageMethods.GetEmployees(grp_id, document.getElementById("<%= cbActive.ClientID %>").checked, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetEmployeesSuccess, GetEmployeesFailure);
                    }
                    else
                        BindEmptyEmployees();

                    return false;
                }


                function GetEmployeesSuccess(retList) {
                    var masterTableView = $find("<%= rgEmployees.ClientID %>").get_masterTableView();
                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(retList[0].empRowCount);
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                            masterTableView.clearSelectedItems();
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());

                        }
                        else {
                            $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyEmployees();
                    }
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                    rgEmployees_OnGridCreated($find("<%= rgEmployees.ClientID %>"), "");
                    return false;
                }

                function GetEmployeesFailure(result) {
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function cbActive_OnClick(sender) {
                    var masterTableView = $find("<%= rgEmployees.ClientID %>").get_masterTableView();
                    var grp_id = $find("<%=ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    if (masterTableView != null && grp_id != "") {
                        $find("<%= ralpViewEnrollGroup.ClientID %>").show("<%= tblViewEnrollGroup.ClientID %>");
                        PageMethods.GetEmployees(grp_id, sender.checked, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetEmployeesSuccess, GetEmployeesFailure);
                    }
                    else
                        BindEmptyEmployees();
                }


                function lbGetEmpTabEmp_OnClientClick(sender, args) {
                    BindEmployees();
                    return false;
                }

                function rgEmployees_OnKeyDown(event) {
                    if (event.keyCode == 119) {
                        document.activeElement.blur();
                        setTimeout(function () { BindEmployees(); }, 100);
                    }
                }
                
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadScriptBlock ID="rsbViewEnrollGroupPlansTab" runat="server">
            <script language="javascript" type="text/javascript">
                var avoidPlanRebind = "N";

                function rgPlanParticipants_OnGridCreated(sender, args) {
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
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decidedHeight = ((browserWinHeight - 200) * 0.5);

                    if (sender.get_id() == "rgPlans") {
                        if (decidedHeight > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHeight + "px";
                        }
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    if (sender.get_id() == "rgPlanParticipants") {
                        if (decidedHeight > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHeight + "px";
                        }
                        if ($find("<%= rgPlanParticipants.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgPlanParticipants.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                // To assign empty Grid
                function BindEmptyPlans() {
                    var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        masterTableView.clearSelectedItems();
                        rgPlanParticipants_OnGridCreated($find("<%= rgPlans.ClientID %>"), "");
                    }
                    BindEmptyPlanTabEmp();
                    return false;
                }

                function lnkPlnClearFilter_OnClientClick(sender) {
                    clearFilterPlans();
                    filterFunctionPlans();
                    BindPlans();
                    return false;
                }

                function lnkPlnShowFilter_OnClientClick(sender) {
                    var rgPlans = $find("<%= rgPlans.ClientID %>");
                    if (sender.innerHTML == "Show Filter") {
                        sender.innerHTML = "Hide Filter";
                        rgPlans.get_masterTableView().showFilterItem();
                        $telerik.findElement(rgPlans.get_element(), "lnkPlnClearFilter").style.display = "";
                        rgPlanParticipants_OnGridCreated($find("<%= rgPlans.ClientID %>"), "");
                    }
                    else {
                        sender.innerHTML = "Show Filter";
                        rgPlans.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgPlans.get_element(), "lnkPlnClearFilter").style.display = "none";
                        clearFilterPlans();
                        filterFunctionPlans();
                        BindPlans();
                    }
                    return false;
                }

                function imgRefreshPlan_OnClientClick(sender) {
                    BindPlans();
                    return false;
                }

                function clearFilterPlans() {
                    var rgPlans = $find("<%= rgPlans.ClientID %>");
                    var filterRow = $telerik.$(rgPlans.get_element()).find(".rgFilterRow");
                    rgPlans.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "plnTypeCode").value = "";
                    $telerik.findElement(filterRow[0], "plnNum").value = "";
                    $telerik.findElement(filterRow[0], "plnFundTypeCode").value = "";
                    $telerik.findElement(filterRow[0], "description").value = "";
                    $telerik.findElement(filterRow[0], "effDate").value = "";
                    $telerik.findElement(filterRow[0], "termDate").value = "";
                    var rcbGrandFathPlnFlag = $telerik.findControl(filterRow[0], "rcbGrandFathPlnFlag")
                    avoidPlanRebind = "Y";
                    if (rcbGrandFathPlnFlag.get_value() != "All") {
                        rcbGrandFathPlnFlag.findItemByText("All").select();
                    }
                    var rcbnonBillFlag = $telerik.findControl(filterRow[0], "rcbnonBillFlag")
                    if (rcbnonBillFlag.get_value() != "All") {
                        rcbnonBillFlag.findItemByText("All").select();
                    }
                    avoidPlanRebind = "N";
                    return false;
                }

                function filterFunctionPlans() {
                    var rgPlans = $find("<%= rgPlans.ClientID %>");
                    rgPlans.get_masterTableView().getColumnByUniqueName("plnTypeCode").set_filterFunction("StartsWith");
                    rgPlans.get_masterTableView().getColumnByUniqueName("plnNum").set_filterFunction("StartsWith");
                    rgPlans.get_masterTableView().getColumnByUniqueName("plnFundTypeCode").set_filterFunction("StartsWith");
                    rgPlans.get_masterTableView().getColumnByUniqueName("description").set_filterFunction("StartsWith");
                    rgPlans.get_masterTableView().getColumnByUniqueName("effDate").set_filterFunction("EqualTo");
                    rgPlans.get_masterTableView().getColumnByUniqueName("termDate").set_filterFunction("EqualTo");
                    return false;
                }

                function rgPlans_OnCommand(sender, args) { 
                    args.set_cancel(true);
                    if (avoidPlanRebind == "N") {
                        if (args.get_commandName() == "Sort") {
                            BindPlans();
                        }
                    }
                    return false;
                }

                function rgPlans_OnRowSelected(sender, args) {
                    
                       if (args.get_itemIndexHierarchical() > -1) {
                        if (sender.get_masterTableView().get_dataItems().length != 0) {
                            if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnID") != "") {
                                BindPlanTabEmp(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnID"));
                                if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnTypeCode") == "FLEX")
                                    $find("<%= rbFlex.ClientID %>").set_visible(true);
                                else
                                    $find("<%= rbFlex.ClientID %>").set_visible(false);

                                if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnTypeCode") == "LIFE")
                                    $find("<%= rbBeneficiaries.ClientID %>").set_visible(true);
                                else
                                    $find("<%= rbBeneficiaries.ClientID %>").set_visible(false);
                            }
                        }
                        else
                            BindEmptyPlanTabEmp();
                    }
                    return false;
                }

                function rgPlanParticipants_OnRowSelected(sender, args) {
                    if (args.get_itemIndexHierarchical() > -1) {
                        if (sender.get_masterTableView().get_dataItems().length != 0) {
                            if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnPrtID") != "") {
                                BindPlanTabLoc();
                                BindPlanTabNet();
                                BindPlanTabCov();
                            }
                        }
                        else
                            BindEmptyPlanTabLoc();
                    }
                    return false;
                }

                function rgPlanParticipants_OnRowDataBound(sender, args) {
                   
                    var lblFooterEmpCount = $telerik.findElement(document, "lblFooterEmpCount");
                    lblFooterEmpCount.innerHTML = args.get_dataItem()["EmpCnt"];
                }

                // To assign empty Grid
                function BindEmptyPlanTabEmp() {
                    var masterTableView = $find("<%= rgPlanParticipants.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgPlanParticipants_OnGridCreated($find("<%= rgPlanParticipants.ClientID %>"), "");
                    }
                    $telerik.findElement(document, "lblFooterEmpCount").innerHTML = "0";
                    BindEmptyPlanTabLoc();
                    BindEmptyPlanTabNet();
                    BindEmptyPlanTabCov();
                    return false;
                }

                function lnkPlnPrtClearFilter_OnClientClick(sender) {
                    clearFilterPlanTabEmp();
                    filterFunctionPlanTabEmp();
                    if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length > 0)
                        BindPlanTabEmp($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnID"));
                    else
                        BindEmptyPlanTabEmp();
                    return false;
                }

                function lnkPlnPrtShowFilter_OnClientClick(sender) {
                    var rgPlanParticipants = $find("<%= rgPlanParticipants.ClientID %>");
                    if (sender.innerHTML == "Show Filter") {
                        sender.innerHTML = "Hide Filter";
                        rgPlanParticipants.get_masterTableView().showFilterItem();
                        $telerik.findElement(rgPlanParticipants.get_element(), "lnkPlnPrtClearFilter").style.display = "";
                        rgPlanParticipants_OnGridCreated($find("<%= rgPlanParticipants.ClientID %>"), "");
                    }
                    else {
                        sender.innerHTML = "Show Filter";
                        rgPlanParticipants.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgPlanParticipants.get_element(), "lnkPlnPrtClearFilter").style.display = "none";
                        clearFilterPlanTabEmp();
                        filterFunctionPlanTabEmp();
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length > 0)
                            BindPlanTabEmp($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnID"));
                        else
                            BindEmptyPlanTabEmp();
                    }
                    return false;
                }

                function imgRefreshPlanTabEmp_OnClientClick(sender) {
                    if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length > 0)
                        BindPlanTabEmp($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnID"));
                    else
                        BindEmptyPlanTabEmp();
                    return false;
                }

                function clearFilterPlanTabEmp() {
                    var rgPlanParticipants = $find("<%= rgPlanParticipants.ClientID %>");
                    var filterRow = $telerik.$(rgPlanParticipants.get_element()).find(".rgFilterRow");
                    rgPlanParticipants.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "fidSSN").value = "";
                    $telerik.findElement(filterRow[0], "effDate").value = "";
                    $telerik.findElement(filterRow[0], "termDate").value = "";
                    $telerik.findElement(filterRow[0], "partiesName").value = "";
                    $telerik.findElement(filterRow[0], "partiesFirstName").value = "";
                    $telerik.findElement(filterRow[0], "eventCode").value = "";
                    $telerik.findElement(filterRow[0], "description").value = "";
                    $telerik.findElement(filterRow[0], "createdBy").value = "";
                    $telerik.findElement(filterRow[0], "creationDate").value = "";
                    $telerik.findElement(filterRow[0], "lastUpdatedBy").value = "";
                    $telerik.findElement(filterRow[0], "lastUpdatedDate").value = "";
                    $telerik.findElement(filterRow[0], "member_id").value = "";
                    return false;
                }

                function filterFunctionPlanTabEmp() {
                    var rgPlanParticipants = $find("<%= rgPlanParticipants.ClientID %>");
                    rgPlanParticipants.get_masterTableView().getColumnByUniqueName("fidSSN").set_filterFunction("StartsWith");
                    rgPlanParticipants.get_masterTableView().getColumnByUniqueName("effDate").set_filterFunction("EqualTo");
                    rgPlanParticipants.get_masterTableView().getColumnByUniqueName("termDate").set_filterFunction("EqualTo");
                    rgPlanParticipants.get_masterTableView().getColumnByUniqueName("partiesName").set_filterFunction("StartsWith");
                    rgPlanParticipants.get_masterTableView().getColumnByUniqueName("partiesFirstName").set_filterFunction("StartsWith");
                    rgPlanParticipants.get_masterTableView().getColumnByUniqueName("eventCode").set_filterFunction("StartsWith");
                    rgPlanParticipants.get_masterTableView().getColumnByUniqueName("description").set_filterFunction("StartsWith");
                    rgPlanParticipants.get_masterTableView().getColumnByUniqueName("createdBy").set_filterFunction("StartsWith");
                    rgPlanParticipants.get_masterTableView().getColumnByUniqueName("creationDate").set_filterFunction("EqualTo");
                    rgPlanParticipants.get_masterTableView().getColumnByUniqueName("lastUpdatedBy").set_filterFunction("StartsWith");
                    rgPlanParticipants.get_masterTableView().getColumnByUniqueName("lastUpdatedDate").set_filterFunction("EqualTo");
                    rgPlanParticipants.get_masterTableView().getColumnByUniqueName("member_id").set_filterFunction("StartsWith");
                    return false;
                }

                function rgPlanParticipants_OnCommand(sender, args) {
                
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort") {
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length > 0)
                            BindPlanTabEmp($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnID"));
                        else
                            BindEmptyPlanTabEmp();
                    }
                    return false;
                }

                function rgLocations_OnCommand(sender, args) {
                    args.set_cancel(true);
                    return false;
                }

                function rgLocations_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (130 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (130 * 0.67) + "px";
                    }
                }

                // To assign empty Grid
                function BindEmptyPlanTabLoc() {
                    var masterTableView = $find("<%= rgLocations.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgLocations_OnGridCreated($find("<%= rgLocations.ClientID %>"), "");
                    }
                    return false;
                }

                function rgNetworks_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;
                    if (130 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (130 * 0.67) + "px";
                    }
                }

                // To assign empty Grid
                function BindEmptyPlanTabNet() {
                    var masterTableView = $find("<%= rgNetworks.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgNetworks_OnGridCreated($find("<%= rgNetworks.ClientID %>"), "");
                    }
                    return false;
                }


                function rgNetworks_OnCommand(sender, args) {
                    args.set_cancel(true);
                    return false;
                }

                function rgCoverages_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;
                    if (130 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (130 * 0.67) + "px";
                    }
                }

                // To assign empty Grid
                function BindEmptyPlanTabCov() {
                    var masterTableView = $find("<%= rgCoverages.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgCoverages_OnGridCreated($find("<%= rgCoverages.ClientID %>"), "");
                    }
                    return false;
                }

                function rgCoverages_OnCommand(sender, args) {
                    args.set_cancel(true);
                    return false;
                }

                function rbDependants_OnClientClicked(sender, args) {
                    var planPartMasterTableView = $find("<%= rgPlanParticipants.ClientID %>").get_masterTableView();
                    var firstName = "", lastName = "";
                    if (planPartMasterTableView.get_dataItems().length > 0) {
                        firstName = planPartMasterTableView.get_selectedItems()[0].getDataKeyValue("partiesFirstName");
                        lastName = planPartMasterTableView.get_selectedItems()[0].getDataKeyValue("partiesName");
                    }
                    if (firstName != "" && lastName != "")
                        $find("<%=  rwDependents.ClientID%>").set_title(" Dependents of " + firstName + " " + lastName + " ")
                    else
                        $find("<%=  rwDependents.ClientID%>").set_title(" Dependents ");

                    $find("<%=  rwDependents.ClientID%>").show();
                    BindPlanTabDepPlnParticipant();
                    BindPlanTabDepNetworks();
                    return false;
                }

                function rgDepPlnParticipant_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 20 + "px";
                    }
                    else {
                        scrollArea.style.height = "150px";
                    }
                }

                // To assign empty Grid
                function BindEmptyPlanTabDepPlnParticipant() {
                    var masterTableView = $find("<%= rgDepPlnParticipant.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgDepPlnParticipant_OnGridCreated($find("<%= rgDepPlnParticipant.ClientID %>"), "");
                    }
                    return false;
                }

                function rgDepPlnParticipant_OnCommand(sender, args) {
                    args.set_cancel(true);
                    return false;
                }

                function rwDepandents_OnClientShow(sender, args) {
                    BindEmptyPlanTabDepPlnParticipant();
                    BindEmptyPlanTabDepNetworks();
                }

                function rgDepNetworks_OnCommand(sender, args) {
                    args.set_cancel(true);
                    return false;
                }

                // To assign empty Grid
                function BindEmptyPlanTabDepNetworks() {
                    var masterTableView = $find("<%= rgDepNetworks.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                    }
                    return false;
                }


                function BindPlans() {
                    var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                    var grpID = $find("<%=ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();

                    if (masterTableView != null && grpID != "") {
                        $find("<%= ralpViewEnrollGroup.ClientID %>").show("<%= tblViewEnrollGroup.ClientID %>");
                        PageMethods.GetPlans(grpID, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetPlansSuccess, GetPlansFailure);
                    }
                    else
                        BindEmptyPlans();
                    return false;
                }


                function GetPlansSuccess(retList) {
                    var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                            masterTableView.clearSelectedItems();
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());

                        }
                        else {
                            $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyPlans();
                    }
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                    rgPlanParticipants_OnGridCreated($find("<%= rgPlans.ClientID %>"), "");
                    return false;
                }

                function GetPlansFailure(result) {
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                    alert(result.get_message());
                    return false;
                }


                function BindPlanTabEmp(plnID) {
                    var masterTableView = $find("<%= rgPlanParticipants.ClientID %>").get_masterTableView();
                    if (masterTableView != null && plnID != "") {
                        $find("<%= ralpViewEnrollGroup.ClientID %>").show("<%= tblViewEnrollGroup.ClientID %>");
                        PageMethods.GetPlanTabEmp(plnID, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetPlanTabEmpSuccess, GetPlanTabEmpFailure);
                    }
                    else
                        BindEmptyPlanTabEmp();

                    return false;
                }


                function GetPlanTabEmpSuccess(retList) {
                    var masterTableView = $find("<%= rgPlanParticipants.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(retList[0].EmpCnt);
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                            masterTableView.clearSelectedItems();
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());

                        }
                        else {
                            $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyPlanTabEmp();
                    }
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                    rgPlanParticipants_OnGridCreated($find("<%= rgPlanParticipants.ClientID %>"), "");
                    return false;
                }

                function GetPlanTabEmpFailure(result) {
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                    alert(result.get_message());
                    return false;
                }




                function BindPlanTabLoc() {
                    var masterTableView = $find("<%= rgLocations.ClientID %>").get_masterTableView();
                    var pln_prt_id = "";
                    if ($find("<%= rgPlanParticipants.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        pln_prt_id = $find("<%= rgPlanParticipants.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnPrtID");
                    }
                    if (masterTableView != null && pln_prt_id != "") {
                        $find("<%= ralpViewEnrollGroup.ClientID %>").show("<%= tblViewEnrollGroup.ClientID %>");
                        PageMethods.GetPlanTabLoc(pln_prt_id, GetPlanTabLocSuccess, GetPlanTabLocFailure);
                    }
                    else
                        BindEmptyPlanTabLoc();
                    return false;
                }


                function GetPlanTabLocSuccess(retList) {
                    var masterTableView = $find("<%= rgLocations.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                            masterTableView.clearSelectedItems();
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());

                        }
                        else {
                            $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyPlanTabLoc();
                    }
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                    rgLocations_OnGridCreated($find("<%= rgLocations.ClientID %>"), "");
                    return false;
                }

                function GetPlanTabLocFailure(result) {
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function BindPlanTabNet() {
                    var masterTableView = $find("<%= rgNetworks.ClientID %>").get_masterTableView();
                    var pln_prt_id = "";
                    if ($find("<%= rgPlanParticipants.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        pln_prt_id = $find("<%= rgPlanParticipants.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnPrtID");
                    }
                    if (masterTableView != null && pln_prt_id != "") {
                        PageMethods.GetPlanTabNet(pln_prt_id, GetPlanTabNetSuccess, GetPlanTabNetFailure);
                    }
                    else
                        BindEmptyPlanTabNet();
                    return false;
                }


                function GetPlanTabNetSuccess(retList) {
                    var masterTableView = $find("<%= rgNetworks.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                            masterTableView.clearSelectedItems();
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());

                        }
                        else {
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyPlanTabNet();
                    }
                    rgNetworks_OnGridCreated($find("<%= rgNetworks.ClientID %>"), "");
                    return false;
                }

                function GetPlanTabNetFailure(result) {
                    alert(result.get_message());
                    return false;
                }


                function BindPlanTabCov() {
                    var masterTableView = $find("<%= rgCoverages.ClientID %>").get_masterTableView();
                    var pln_prt_id = "";
                    if ($find("<%= rgPlanParticipants.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        pln_prt_id = $find("<%= rgPlanParticipants.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnPrtID");
                    }
                    if (masterTableView != null && pln_prt_id != "") {
                        PageMethods.GetPlanTabCov(pln_prt_id, GetPlanTabCovSuccess, GetPlanTabCovFailure);
                    }
                    else
                        BindEmptyPlanTabCov();
                    return false;
                }


                function GetPlanTabCovSuccess(retList) {
                    var masterTableView = $find("<%= rgCoverages.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                            masterTableView.clearSelectedItems();
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());

                        }
                        else {
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyPlanTabCov();
                    }
                    rgCoverages_OnGridCreated($find("<%= rgCoverages.ClientID %>"), "");
                    return false;
                }

                function GetPlanTabCovFailure(result) {
                    alert(result.get_message());
                    return false;
                }


                function rbFlex_OnClientClicked(sender, args) {
                    var PlaPartGrid = $find("<%= rgPlanParticipants.ClientID %>");
                    var PlanGrid = $find("<%= rgPlans.ClientID %>");
                    var PlnPartTermDate = PlaPartGrid.get_masterTableView().get_selectedItems()[0].getDataKeyValue("termDate");
                    if (PlnPartTermDate == null)
                        PlnPartTermDate = "";
                    else
                        PlnPartTermDate = PlnPartTermDate.trim();

                    var PlnPartEffDate = PlaPartGrid.get_masterTableView().get_selectedItems()[0].getDataKeyValue("effDate").trim();
                    var PlnTermDate = PlanGrid.get_masterTableView().get_selectedItems()[0].getDataKeyValue("termDate");
                    if (PlnTermDate == null)
                        PlnTermDate = "";
                    var FlxPlanNum = PlanGrid.get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnNum");

                    if (PlnPartTermDate != "") {
                        flxWindowTitle = "Flex Details for plan " + FlxPlanNum + " Eff: " + PlnPartEffDate + " Term: " + PlnPartTermDate;
                        $find("<%= rwFlex.ClientID %>").set_title(flxWindowTitle);
                    }
                    else {
                        flxWindowTitle = "Flex Details for plan " + FlxPlanNum + " Eff: " + PlnPartEffDate + " Term: " + PlnTermDate;
                        $find("<%= rwFlex.ClientID %>").set_title(flxWindowTitle);
                    }

                    $find("<%= rtsFlex.ClientID %>").findTabByText("Contributions").select();
                    $find("<%= rwFlex.ClientID %>").show();
                    if (PlaPartGrid.get_masterTableView().get_dataItems().length != 0 && PlaPartGrid.get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnPrtID") != "") {
                        BindrgFlex();
                        Bindrgparticipant();
                    }
                    else {
                        BindrgFlexEmptyGrid();
                        BindrgparticipantEmptyGrid();
                    }
                    return false;
                }

                function rbBeneficiaries_OnClientClicked(sender, args) {
                    var PlaPartGrid = $find("<%= rgPlanParticipants.ClientID %>");
                    $find("<%= rwBeneficiaries.ClientID %>").set_title("Plan Beneficiaries");

                    if (PlaPartGrid.get_masterTableView().get_dataItems().length != 0 && PlaPartGrid.get_masterTableView().get_selectedItems().length != 0) {
                        $find("<%= rwBeneficiaries.ClientID %>").show();
                        BindrgBeneficiaries();

                    }
                    else {
                        alert("Please select an employee");
                    }
                    return false;
                }

                function BindrgBeneficiaries() {
                    var plnpartItem = $find("<%= rgPlanParticipants.ClientID %>").get_masterTableView();
                    if (plnpartItem.get_dataItems().length != 0) {
                        $find("<%= ralpViewEnrollGroup.ClientID %>").show("<%= rwBeneficiaries.ClientID %>_C");
                        PageMethods.GetBeneficiaries("", plnpartItem.get_selectedItems()[0].getDataKeyValue("plnPrtID"), "Select", GetBeneficiariesSuccess, GetBeneficiariesFailure)
                    }
                    else
                        BindrgBeneficiariesEmptyGrid();

                    return false;
                }

                function GetBeneficiariesSuccess(BeneficiariesList) {
                    var rgBeneficiaries = $find("<%= rgBeneficiaries.ClientID %>").get_masterTableView();
                    if (BeneficiariesList.length > 0) {
                        if (BeneficiariesList[0].ErrMsg == "SUCCESS") {
                            rgBeneficiaries.set_dataSource(BeneficiariesList);
                            rgBeneficiaries.dataBind();
                            rgBeneficiaries_OnGridCreated($find("<%= rgBeneficiaries.ClientID %>"), '');
                            rgBeneficiaries.clearSelectedItems();
                            rgBeneficiaries.selectItem(rgBeneficiaries.get_dataItems()[0].get_element());
                        }
                        else {
                            $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwBeneficiaries.ClientID %>_C");
                            alert(BeneficiariesList[0].ErrMsg);
                        }
                    }
                    else {
                        BindrgBeneficiariesEmptyGrid();
                    }
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwBeneficiaries.ClientID %>_C");
                    return false;
                }

                function GetBeneficiariesFailure(result) {
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwBeneficiaries.ClientID %>_C");
                    alert(result.get_message());
                }


                function BindrgBeneficiariesEmptyGrid() {
                    var rgBeneficiaries = $find("<%= rgBeneficiaries.ClientID%>").get_masterTableView();
                    rgBeneficiaries.set_virtualItemCount(0);
                    rgBeneficiaries.set_dataSource(new Array());
                    rgBeneficiaries.dataBind();
                    rgBeneficiaries_OnGridCreated($find("<%= rgBeneficiaries.ClientID %>"), '');
                }

                function imgRefreshFlexCont_OnClientClick(sender) {
                    BindrgFlex();
                    return false;
                }

                function imgRefreshFlexContAcc_OnClientClick(sender) {
                    Bindrgparticipant();
                    return false;
                }

                function imgRefreshBeneficiaries_OnClientClick(sender) {
                    BindrgBeneficiaries();
                    return false;
                }


                function rwFlex_OnClientShow(sender, args) {
                    flex_OnGridCreated($find("<%= rgFlex.ClientID %>"), '');
                    flex_OnGridCreated($find("<%= rgparticipant.ClientID %>"), '');
                }

                function rtsFlex_OnClientTabSelected(sender, args) {
                    if (sender.findTabByText("Contributions").get_selected()) {
                        flex_OnGridCreated($find("<%= rgFlex.ClientID %>"), '');
                    }
                    if (sender.findTabByText("Contribution Accruals").get_selected()) {
                        flex_OnGridCreated($find("<%= rgparticipant.ClientID %>"), '');

                    }
                }

                function flex_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (220 > dataHeight) {
                        scrollArea.style.height = dataHeight + "px";
                    }
                    else {
                        scrollArea.style.height = "250px";
                    }
                    if ($find("<%= rwFlex.ClientID %>") != null) {
                        $find("<%= rwFlex.ClientID %>").set_height(document.getElementById("<%= tblFlexCont.ClientID %>").clientHeight + 60 + "px");
                    }
                }

                function rgFlex_OnCommand(sender, args) {
                    args.set_cancel(true);
                    return false;
                }

                function rgparticipant_OnCommand(sender, args) {
                    args.set_cancel(true);
                    return false;
                }

                function BindrgFlexEmptyGrid() {
                    var rgFlex = $find("<%= rgFlex.ClientID%>").get_masterTableView();
                    rgFlex.set_virtualItemCount(0);
                    rgFlex.set_dataSource(new Array());
                    rgFlex.dataBind();
                    flex_OnGridCreated($find("<%= rgFlex.ClientID %>"), '');
                }

                function BindrgparticipantEmptyGrid() {
                    var rgparticipant = $find("<%= rgparticipant.ClientID%>").get_masterTableView();
                    rgparticipant.set_virtualItemCount(0);
                    rgparticipant.set_dataSource(new Array());
                    rgparticipant.dataBind();
                    flex_OnGridCreated($find("<%= rgparticipant.ClientID %>"), '');
                }

                function BindrgFlex() {
                    var plnpartItem = $find("<%= rgPlanParticipants.ClientID %>").get_masterTableView();
                    if (plnpartItem.get_dataItems().length != 0) {
                        $find("<%= ralpViewEnrollGroup.ClientID %>").show("<%= rwFlex.ClientID %>_C");
                        PageMethods.GetFlexContribution(plnpartItem.get_selectedItems()[0].getDataKeyValue("plnPrtID"), GetFlxConSuccess, GetFlxConFailure);
                    }
                }

                function GetFlxConSuccess(FlexContributionList) {
                    var rgFlex = $find("<%= rgFlex.ClientID %>").get_masterTableView();
                    if (FlexContributionList.length > 0) {
                        if (FlexContributionList[0].ErrMsg == "SUCCESS") {
                            rgFlex.set_dataSource(FlexContributionList);
                            rgFlex.dataBind();
                            rgFlex.clearSelectedItems();
                            rgFlex.selectItem(rgFlex.get_dataItems()[0].get_element());
                            flex_OnGridCreated($find("<%= rgFlex.ClientID %>"), '');
                        }
                        else {
                            $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwFlex.ClientID %>_C");
                            alert(FlexContributionList[0].ErrMsg);
                        }
                    }
                    else {
                        BindrgFlexEmptyGrid();
                    }
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwFlex.ClientID %>_C");
                    return false;
                }

                function GetFlxConFailure(result) {
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwFlex.ClientID %>_C");
                    alert(result.get_message());
                    return false;
                }

                function Bindrgparticipant() {
                    var plnpartItem = $find("<%= rgPlanParticipants.ClientID %>").get_masterTableView();
                    if (plnpartItem.get_dataItems().length != 0) {
                        $find("<%= ralpViewEnrollGroup.ClientID %>").show("<%= rwFlex.ClientID %>_C");
                        PageMethods.GetFlexConPrt(plnpartItem.get_selectedItems()[0].getDataKeyValue("plnPrtID"), GetFlxConPrtSuccess, GetFlxConPrtFailure);
                    }
                }

                function GetFlxConPrtSuccess(FlexConPrtList) {
                    var rgparticipant = $find("<%= rgparticipant.ClientID %>").get_masterTableView();
                    if (FlexConPrtList.length > 0) {
                        if (FlexConPrtList[0].ErrMsg == "SUCCESS") {
                            rgparticipant.set_dataSource(FlexConPrtList);
                            rgparticipant.dataBind();
                            rgparticipant.clearSelectedItems();
                            rgparticipant.selectItem(rgparticipant.get_dataItems()[0].get_element());
                            flex_OnGridCreated($find("<%= rgparticipant.ClientID %>"), '');
                        }
                        else {
                            $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwFlex.ClientID %>_C");
                            alert(FlexConPrtList[0].ErrMsg);
                        }
                    }
                    else {
                        BindrgparticipantEmptyGrid();
                    }
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwFlex.ClientID %>_C");
                    return false;
                }

                function GetFlxConPrtFailure(result) {
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwFlex.ClientID %>_C");
                    alert(result.get_message());
                    return false;
                }

                function rwBeneficiaries_OnClientShow(sender, args) {
                    rgBeneficiaries_OnGridCreated($find("<%= rwBeneficiaries.ClientID %>" + "_C_rgBeneficiaries"), '');
                    $find("<%= rwBeneficiaries.ClientID %>").set_height(document.getElementById("<%= tblBeneficiaries.ClientID %>").clientHeight + 50 + "px");
                }

                function rgBeneficiaries_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (300 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgBeneficiaries.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgBeneficiaries.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = 300 + "px";
                        $find("<%= rgBeneficiaries.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgBeneficiaries.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }

                    if ($find("<%= rwBeneficiaries.ClientID %>") != null) {
                        $find("<%= rwBeneficiaries.ClientID %>").set_height(document.getElementById("<%= tblBeneficiaries.ClientID %>").clientHeight + 60 + "px");
                    }
                }

                function rgBeneficiaries_OnCommand(sender, args) {
                    args.set_cancel(true);
                    return false;
                }

                function BindPlanTabDepPlnParticipant() {
                    var masterTableView = $find("<%= rgDepPlnParticipant.ClientID %>").get_masterTableView();
                    var pln_prt_id = "";
                    var pln_id = ""
                    if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length > 0 && $find("<%= rgPlanParticipants.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        pln_prt_id = $find("<%= rgPlanParticipants.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnPrtPtyId");
                        pln_id = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnID");
                    }
                    if (masterTableView != null && pln_prt_id != "" && pln_id != "") {
                        $find("<%= ralpViewEnrollGroup.ClientID %>").show("<%= rwDependents.ClientID %>_C");
                        PageMethods.GetPlanTabDepPlnPart(pln_id, pln_prt_id, GetPlanTabDepPlnPartSuccess, GetPlanTabDepPlnPartFailure);
                    }
                    else
                        BindEmptyPlanTabDepPlnParticipant();
                    return false;
                }


                function GetPlanTabDepPlnPartSuccess(retList) {
                    var masterTableView = $find("<%= rgDepPlnParticipant.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                            masterTableView.clearSelectedItems();
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());

                        }
                        else {
                            $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwDependents.ClientID %>_C");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyPlanTabLoc();
                    }
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwDependents.ClientID %>_C");
                    rgDepPlnParticipant_OnGridCreated($find("<%= rgDepPlnParticipant.ClientID %>"), "");
                    return false;
                }

                function GetPlanTabDepPlnPartFailure(result) {
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwDependents.ClientID %>_C");
                    alert(result.get_message());
                    return false;
                }


                function BindPlanTabDepNetworks() {
                    var masterTableView = $find("<%= rgDepPlnParticipant.ClientID %>").get_masterTableView();
                    var pln_prt_id = "";
                    if (masterTableView.get_dataItems().length > 0) {
                        pln_prt_id = masterTableView.get_selectedItems()[0].getDataKeyValue("plnPrtID");
                    }
                    if (masterTableView != null && pln_prt_id != "") {
                        $find("<%= ralpViewEnrollGroup.ClientID %>").show("<%= rwDependents.ClientID %>_C");
                        PageMethods.GetPlanTabNet(pln_prt_id, GetPlanTabDepNetSuccess, GetPlanTabDepNetFailure);
                    }
                    else
                        BindEmptyPlanTabDepNetworks();
                    return false;
                }


                function GetPlanTabDepNetSuccess(retList) {
                    var masterTableView = $find("<%= rgDepNetworks.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                            masterTableView.clearSelectedItems();
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());

                        }
                        else {
                            $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwDependents.ClientID %>_C");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyPlanTabDepNetworks();
                    }
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwDependents.ClientID %>_C");
                    return false;
                }

                function GetPlanTabDepNetFailure(result) {
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwDependents.ClientID %>_C");
                    alert(result.get_message());
                    return false;
                }

                function rbRules_OnClientClicked(sender, args) {
                    var RuleNoteGrid = $find("<%= rwRuleNote.ClientID %>" + "_C_rgRuleNote").get_masterTableView();
                    if ($find("<%=ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() != "") {
                        var Grp_id = $find("<%=ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        var sortExp = RuleNoteGrid.get_sortExpressions().toString();
                        wsBackStage.GetRuleNotes(sortExp, Grp_id, GetRuleNotesSuccess, GetRuleNotesFailure)
                    }
                    else {
                        EmptyRuleNotes();
                    }

                    function GetRuleNotesSuccess(Result) {

                        if (Result.length > 0) {
                            if (Result[0].ErrMsg == "SUCCESS") {
                                RuleNoteGrid.set_dataSource(Result);
                                RuleNoteGrid.dataBind();
                                RuleNoteGrid.clearSelectedItems();
                                RuleNoteGrid.get_dataItems()[0].set_selected(true);
                                $find("<%= rwRuleNote.ClientID %>").show();
                                rgRuleNote_OnGridCreated($find("<%= rgRuleNote.ClientID  %>"), '');
                            }
                            else {
                                alert(Result[0].ErrMsg);
                            }
                        }
                        else {
                            EmptyRuleNotes();
                        }
                    }
                    function GetRuleNotesFailure(Result) {
                        alert(Result.get_message());
                    }

                    return false;
                }

                function EmptyRuleNotes() {
                    var RuleNoteGrid = $find("<%= rwRuleNote.ClientID %>" + "_C_rgRuleNote").get_masterTableView();
                    RuleNoteGrid.set_dataSource(new Array());
                    RuleNoteGrid.dataBind();
                    $get("divComments").innerText = "";
                    $find("<%=rwRuleNote.ClientID %>").show();
                    rgRuleNote_OnGridCreated($find("<%= rgRuleNote.ClientID  %>"), '');
                }

                function rgRuleNote_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if ((args != "Maximize") && (args != "Restore")) {
                        if ($find("<%= rwRuleNote.ClientID %>") != null)
                            rwRuleNoteHeight = $find("<%= rwRuleNote.ClientID %>").get_height();
                        else
                            rwRuleNoteHeight = "450";
                    }

                    var decidedHeight = rwRuleNoteHeight * 0.3;
                    var divCommentsHeight = "";

                    if (decidedHeight > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        divCommentsHeight = rwRuleNoteHeight - scrollArea.style.height.split("p")[0];
                    }
                    else {
                        scrollArea.style.height = decidedHeight + "px";
                        divCommentsHeight = rwRuleNoteHeight - scrollArea.style.height.split("p")[0];
                    }

                    if (sender.get_masterTableView().get_dataItems().length > 0) {
                        sender.get_masterTableView().clearSelectedItems();
                        sender.get_masterTableView().get_dataItems()[0].set_selected(true);
                    }

                    $get("divComments").style.height = divCommentsHeight - 133 + "px";
                }

                function rgRuleNote_OnRowSelected(sender, args) {
                    $get("divComments").innerText = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("Comments");
                }

                function rwRuleNote_OnClientCommand(sender, args) {
                    if (args.get_commandName() == "Maximize" || args.get_commandName() == "Restore") {
                        window.setTimeout(function () {
                            var senderElementStyle = GetRadWindow().get_popupElement().style;
                            if (args.get_commandName() == "Maximize")
                                rwRuleNoteHeight = senderElementStyle.height.split("p")[0];
                            else
                                rwRuleNoteHeight = "450";
                            rgRuleNote_OnGridCreated($find("<%= rgRuleNote.ClientID %>"), args.get_commandName());
                        }, 0);
                    }
                }

                function GetRadWindow() {
                    var oWindow = null;
                    if (window.radWindow) oWindow = window.radWindow;
                    else if (window.frameElement.radWindow) oWindow = window.frameElement.radWindow;
                    return oWindow;
                }

                function rbVolutartDep_OnClientClicked(sender, args) {
                    var CvgmasterTable = $find("<%= rgCoverages.ClientID %>").get_masterTableView();
                    var PlnmasterTable = $find("<%= rgPlanParticipants.ClientID %>").get_masterTableView();
                    var PlnId = PlnmasterTable.get_selectedItems()[0].getDataKeyValue("plnID");


                    if (PlnmasterTable.get_selectedItems().length > 0) {
                        RateScheduledType = PlnmasterTable.get_selectedItems()[0].getDataKeyValue("RateScheduleType");
                    }

                    if (RateScheduledType != "VOLUNTARY") {
                        alert("You can view dependent Coverage only for voluntary plans");
                        return false;
                    }

                    if (PlnId != "") {
                        var prt_cvg_id = "";
                        if ($find("<%= rgCoverages.ClientID %>").get_masterTableView().get_dataItems().length > 0)
                            prt_cvg_id = $find("<%= rgCoverages.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("prtCvgID");
                        if (prt_cvg_id != "") {
                            $find("<%= rwVoluntarry.ClientID %>").show();
                            BindVoluntary();

                        }
                        else
                            alert("Please select a record");
                        return false;
                    }
                }

                function rwVoluntarry_OnClientShow(sender, args) {
                    rgVoluntary_OnGridCreated($find("<%= rgVoluntary.ClientID %>"), '')
                }

                function rgVoluntary_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (250 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (250 * 0.67) + "px";
                    }
                }

                function imgRefreshVoluntary_OnClientClick(sender) {
                    BindVoluntary();
                    return false;
                }

                function BindEmptyVoluntary() {
                    var rgVoluntary = $find("<%= rwVoluntarry.ClientID %>" + "_C_rgVoluntary").get_masterTableView();
                    rgVoluntary.set_dataSource(new Array());
                    rgVoluntary.dataBind();
                    rgVoluntary_OnGridCreated($find("<%= rgVoluntary.ClientID  %>"), '');
                }

                function BindVoluntary() {
                    $find("<%= ralpViewEnrollGroup.ClientID %>").show("<%= rwVoluntarry.ClientID %>_C");
                    var masterTableView = $find("<%= rgVoluntary.ClientID %>").get_masterTableView();
                    var prt_cvg_id = "";
                    if ($find("<%= rgCoverages.ClientID %>").get_masterTableView().get_dataItems().length > 0)
                        prt_cvg_id = $find("<%= rgCoverages.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("prtCvgID");

                    if (masterTableView != null && prt_cvg_id != "") {
                        PageMethods.GetVolDepList(prt_cvg_id, GetVolDepListSuccess, GetVolDepListFailure);
                    }
                    else
                        alert("Please select a record");
                    return false;
                }

                function GetVolDepListSuccess(VolDepList) {
                    var masterTableView = $find("<%= rgVoluntary.ClientID %>").get_masterTableView();
                    if (VolDepList.length > 0) {
                        if (VolDepList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(VolDepList);
                            masterTableView.dataBind();
                            masterTableView.clearSelectedItems();
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                        else {
                            $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwVoluntarry.ClientID %>_C");
                            alert(VolDepList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyVoluntary($find("<%= rgVoluntary.ClientID %>"));
                    }
                    rgVoluntary_OnGridCreated($find("<%= rgVoluntary.ClientID %>"), '');
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwVoluntarry.ClientID %>_C");
                }

                function GetVolDepListFailure(result) {
                    $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= rwVoluntarry.ClientID %>_C");
                    alert(result.get_message());
                }


                function rbAgerated_OnClientClicked(sender, args) {
                    $find("<%= ralpViewEnrollGroup.ClientID %>").show("<%= tblViewEnrollGroup.ClientID %>");
                    var PlanGrid = $find("<%= rgPlanParticipants.ClientID %>");
                    var masterTableView = $find("<%= rgAgeRated.ClientID %>").get_masterTableView();
                    var PlnId = "";
                    var PrtCvgId = ""
                    var ValCvgDep = "";
                    if (PlanGrid.get_masterTableView().get_dataItems().length > 0) {
                        PlnId = PlanGrid.get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnID");
                    }

                    if ($find("<%= rgCoverages.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        PrtCvgId = $find("<%= rgCoverages.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("prtCvgID");
                        ValCvgDep = $find("<%= rgCoverages.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cvgDependents") != null ? $find("<%= rgCoverages.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cvgDependents") : "";
                    }

                    if (PlnId != "") {
                        wsBackStage.GetCoveragePlnRateType(PlnId, GetCoveragePlnRateTypeSuccess, GetCoveragePlnRateTypeFaliure);
                        return false;
                    }
                    else {
                        $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                        alert("Please select Coverage");
                    }
                    function GetCoveragePlnRateTypeSuccess(result) {
                        if (result == "INDIVIDUAL") {
                            wsBackStage.GetCvgDepents(masterTableView.get_sortExpressions().toString(), PrtCvgId, GetCvgDepentsSuccess, GetCvgDepentsFaliure);
                        }
                        else {
                            $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                            alert("You can view this option only for individual Age Rated Plans");
                        }
                        return false;
                    }
                    function GetCoveragePlnRateTypeFaliure(result) {
                        $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                        alert(result.get_message());
                    }

                    function GetCvgDepentsSuccess(resultValue) {

                        if (resultValue.length > 0) {
                            if (resultValue[0].ErrMsg == "SUCCESS") {
                                masterTableView.hideColumn(0);
                                masterTableView.set_virtualItemCount(resultValue[0].RowCount);
                                masterTableView.set_dataSource(resultValue);
                                $find('<%= rgAgeRated.ClientID%>').clearSelectedItems();
                                masterTableView.dataBind();

                                for (var Item = 0; Item < resultValue[0].RowCount; Item++) {
                                    var ChRow = $find('<%= rgAgeRated.ClientID%>').get_masterTableView().get_dataItems()[Item];
                                    if (resultValue[Item].Smoker == "Y") {
                                        document.getElementById(ChRow.findElement("_cbSmoker").id).checked = true
                                    }
                                    else {
                                        document.getElementById(ChRow.findElement("_cbSmoker").id).checked = false
                                    }

                                    document.getElementById(ChRow.findElement("_cbSmoker").id).disabled = true;
                                }
                                var CvgGrid = $find("<%=rgCoverages.clientID%>").get_masterTableView()
                                var SelectedRow = CvgGrid.get_selectedItems()[0]
                                var CvgEffDate = SelectedRow.getDataKeyValue("effDate");
                                var CvgTermDate = "";
                                if (SelectedRow.getDataKeyValue("termDate") != null) {
                                    CvgTermDate = SelectedRow.getDataKeyValue("termDate");
                                }

                                if (CvgTermDate != "") {
                                    $find("<%=rwAgeRated.ClientID %>").set_title("Age Rated Dependants - Eff Date: " + CvgEffDate + " Term Date: " + CvgTermDate)
                                }
                                else {
                                    $find("<%=rwAgeRated.ClientID %>").set_title("Age Rated Dependants - Eff Date: " + CvgEffDate)
                                }
                                $find("<%= rwAgeRated.ClientID %>").set_height(document.getElementById("<%= tblAgeRateds.ClientID %>").clientHeight + 150);
                                $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                                $find("<%=rwAgeRated.ClientID %>").show();
                            }
                            else {
                                $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                                alert(resultValue[0].ErrMsg);
                            }
                        }
                        else {
                            AgeRatedEmptyGrid();
                        }
                        $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                        return false;
                    }

                    function GetCvgDepentsFaliure(resultValue) {
                        $find("<%= ralpViewEnrollGroup.ClientID %>").hide("<%= tblViewEnrollGroup.ClientID %>");
                        alert(resultValue.get_message());
                    }
                    return false;
                }



                function AgeRatedEmptyGrid() {
                    $find("<%= rgAgeRated.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgAgeRated.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rwAgeRated.ClientID %>").set_height(document.getElementById("<%= tblAgeRateds.ClientID %>").clientHeight + 150);
                    $find("<%=rwAgeRated.ClientID %>").show();
                }

                function lbGetPlans_OnClientClick(sender, args) {
                    BindPlans();
                    return false;
                }

                function rgPlans_OnKeyDown(event) {
                    if (event.keyCode == 119) {
                        document.activeElement.blur();
                        setTimeout(function () { BindPlans(); }, 100);
                    }
                }

                function lbGetPlanPart_OnClientClick(sender, args) {
                    if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length > 0)
                        BindPlanTabEmp($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnID"));
                    else
                        BindEmptyPlanTabEmp();
                    return false;
                }

                function rgPlanParticipants_OnKeyDown(event) {
                    if (event.keyCode == 119) {
                        document.activeElement.blur();
                        setTimeout(function () {
                            if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length > 0)
                                BindPlanTabEmp($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnID"));
                            else
                                BindEmptyPlanTabEmp();
                        }, 100);
                    }
                }
           
            </script>
        </telerik:RadScriptBlock>
        <table id="tblViewEnrollGroup" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <table width="800px">
                        <tr>
                            <td style="width: 40px">
                                <asp:ImageButton ID="imgFindbtn" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Find" Width="20px" Height="20px" OnClientClick="return imgFindbtn_OnClientClick(this);" />
                            </td>
                            <td align="center" style="width: 120px">
                                <asp:Label ID="lblHdrNum" runat="server" Text="Group Num"></asp:Label>
                            </td>
                            <td align="left" style="width: 180px">
                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td align="left" style="width: 70px">
                                <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td align="left" style="width: 650px">
                                <asp:Label ID="lblGroupName" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsViewEnrollByGroup" runat="server" SelectedIndex="0" MultiPageID="rmpViewEnroll"
                        AutoPostBack="false" OnClientTabSelected="rtsViewEnrollByGroup_OnClientTabSelected">
                        <Tabs>
                            <telerik:RadTab Text="Employees" PageViewID="rpvEmployees">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Plans" PageViewID="rpvPlans">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="rmpViewEnroll" runat="server" Width="100%" SelectedIndex="0">
                        <telerik:RadPageView ID="rpvEmployees" runat="server" Width="100%">
                            <table width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td>
                                        <table width="100%" style="table-layout: fixed;">
                                            <tr>
                                                <td align="right" style="width: 60%">
                                                    <asp:CheckBox ID="cbActive" runat="server" Text="Show Active Only" AutoPostBack="false"
                                                        OnClick="return cbActive_OnClick(this);" Visible="true" />
                                                </td>
                                                <td align="right" style="width: 20%">
                                                    <asp:Label ID="lblActive" runat="server" SkinID="NoBold" ForeColor="Red"></asp:Label>
                                                </td>
                                                <td align="right" style="width: 20%">
                                                    <asp:Label ID="lblEmpCount" runat="server" SkinID="NoBold" ForeColor="Red"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgEmployees" runat="server" AllowFilteringByColumn="true" AllowPaging="true"
                                            PageSize="100" AllowSorting="true" OnKeyDown="rgEmployees_OnKeyDown(event);">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="6" />
                                                <ClientEvents OnGridCreated="rgEmployees_OnGridCreated" OnCommand="rgEmployees_OnCommand"
                                                    OnRowDataBound="rgEmployees_OnRowDataBound" />
                                            </ClientSettings>
                                            <PagerStyle AlwaysVisible="true" PageSizes="10,20,50,100" />
                                            <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                                <CommandItemTemplate>
                                                    <table id="tblEmpCmdItem" runat="server" width="100%" style="white-space: nowrap">
                                                        <tr>
                                                            <td align="left">
                                                                <asp:LinkButton ID="lbGetEmpTabEmp" runat="server" Text="Get Employees (F8)" AutoPostBack="false"
                                                                    OnClientClick="return lbGetEmpTabEmp_OnClientClick(this)" ToolTip="Get Employees (F8)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkEmpClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lnkEmpClearFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px">
                                                                <asp:LinkButton ID="lnkEmpShowFilter" runat="server" Text="Show Filter" Visible="true"
                                                                    OnClientClick="return lnkEmpShowFilter_OnClientClick(this);" CommandName="ShowFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefreshEmp" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    OnClientClick="return imgRefreshEmp_OnClientClick(this);" Width="18px" Height="18px"
                                                                    ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="fidSSN" DataType="System.String" FilterControlAltText="Filter fidSSN column"
                                                        HeaderText="SSN" SortExpression="fidSSN" UniqueName="fidSSN" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <HeaderStyle Font-Bold="True" Font-Italic="False" HorizontalAlign="Center" VerticalAlign="Top"
                                                            Width="115px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="member_id" DataType="System.String" FilterControlAltText="Filter member_id column"
                                                     HeaderText="Member ID" SortExpression="member_id" UniqueName="member_id" FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                     <HeaderStyle Font-Bold="true"  HorizontalAlign="Center" VerticalAlign="Top" Width="115" />
                                                     <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                     </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="name" DataType="System.String" FilterControlAltText="Filter name column"
                                                        HeaderText="Last Name" SortExpression="name" UniqueName="name" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="115px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="firstName" DataType="System.String" FilterControlAltText="Filter firstName column"
                                                        HeaderText="First Name" SortExpression="firstName" UniqueName="firstName" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="115px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="annualSal" FilterControlAltText="Filter annualSal  column"
                                                        HeaderText="Annual Salary" SortExpression="annualSal" UniqueName="annualSal"
                                                        DataFormatString="{0:n}" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                        CurrentFilterFunction="EqualTo">
                                                        <HeaderStyle Width="105px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" />
                                                        <ItemStyle Width="105px" HorizontalAlign="Right" VerticalAlign="top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridDateTimeColumn DataField="hireDate" DataType="System.DateTime" FilterControlAltText="Filter hireDate column"
                                                        HeaderText="Hire Date" SortExpression="hireDate" PickerType="None" UniqueName="hireDate"
                                                        FilterDateFormat="MM-dd-yyyy" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                        CurrentFilterFunction="EqualTo">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridDateTimeColumn DataField="termDate" DataType="System.DateTime" PickerType="None"
                                                        FilterControlAltText="Filter termDate column" HeaderText="Term Date" SortExpression="termDate"
                                                        FilterDateFormat="MM-dd-yyyy" UniqueName="termDate" FilterControlWidth="80%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridBoundColumn DataField="eventCode" DataType="System.String" FilterControlAltText="Filter eventCode column"
                                                        HeaderText="Event Code" SortExpression="eventCode" UniqueName="eventCode" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="105px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridCheckBoxColumn DataField="cobraFlag" FilterControlAltText="Filter cobraFlag column"
                                                        DataType="System.Decimal" HeaderText="Cobra?" SortExpression="cobraFlag" UniqueName="cobraFlag"
                                                        FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbCobraEmp" runat="server" OnClientSelectedIndexChanged="rcbCobraEmp_OnClientSelectedIndexChanged"
                                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                                Width="100%">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbCobraFlagEmp" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbCobraEmp_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("cobraFlag", args.get_item().get_value(), "NoFilter");
                                                                        else
                                                                            tableView.filter("cobraFlag", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridCheckBoxColumn>
                                                    <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description  column"
                                                        AutoPostBackOnFilter="true" HeaderText="Termination Event" SortExpression="description"
                                                        UniqueName="description" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                        <HeaderStyle Width="250px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridCheckBoxColumn DataField="portalViewFlag" FilterControlAltText="Filter portalViewFlag column"
                                                        HeaderText="Portal?" SortExpression="portalViewFlag" UniqueName="portalViewFlag"
                                                        FilterControlWidth="50%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbportalViewFlag" runat="server" OnClientSelectedIndexChanged="rcbportalViewFlag_OnClientSelectedIndexChanged"
                                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                                Width="100%">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbPortalViewFlag" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbportalViewFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("portalViewFlag", args.get_item().get_value(), "NoFilter");
                                                                        else
                                                                            tableView.filter("portalViewFlag", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridCheckBoxColumn>
                                                    <telerik:GridBoundColumn DataField="benClassCode" FilterControlAltText="Filter benClassCode  column"
                                                        HeaderText="Ben Class" SortExpression="benClassCode" UniqueName="benClassCode"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <HeaderStyle Width="90px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" />
                                                        <ItemStyle Width="90px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="benefitClassDesc" FilterControlAltText="Filter benefitClassDesc  column"
                                                        HeaderText="Benefit Class Desc" SortExpression="benefitClassDesc" UniqueName="benefitClassDesc"
                                                        FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <HeaderStyle Width="180px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" />
                                                        <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="desigClsCode" FilterControlAltText="Filter desigClsCode column"
                                                        HeaderText="Class Desig" SortExpression="desigClsCode" UniqueName="desigClsCode"
                                                        FilterControlWidth="75%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <HeaderStyle Width="90px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" />
                                                        <ItemStyle Width="90px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                     <telerik:GridBoundColumn DataField="benDescription" FilterControlAltText="Filter benDescription column"
                                                        HeaderText="Benefit Reporting Location" SortExpression="benDescription" UniqueName="benDescription"
                                                        FilterControlWidth="75%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <HeaderStyle Width="200px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" />
                                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                     <telerik:GridBoundColumn DataField="payDescription" FilterControlAltText="Filter payDescription column"
                                                        HeaderText="Department" SortExpression="payDescription" UniqueName="payDescription"
                                                        FilterControlWidth="75%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <HeaderStyle Width="200px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" />
                                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn> 
                                                    <telerik:GridBoundColumn DataField="benAnnualSal" FilterControlAltText="Filter benAnnualSal  column"
                                                        HeaderText="Benefit Annual Salary" SortExpression="benAnnualSal" UniqueName="benAnnualSal"
                                                        DataFormatString="{0:n}" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                        CurrentFilterFunction="EqualTo">
                                                        <HeaderStyle Width="110px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" />
                                                        <ItemStyle Width="110px" HorizontalAlign="Right" VerticalAlign="top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvPlans" runat="server" Width="100%">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgPlans" runat="server" AllowFilteringByColumn="true" AllowSorting="true"
                                            OnKeyDown="rgPlans_OnKeyDown(event);">
                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnGridCreated="rgPlanParticipants_OnGridCreated" OnCommand="rgPlans_OnCommand"
                                                    OnRowSelected="rgPlans_OnRowSelected" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                ClientDataKeyNames="plnID,plnTypeCode,plnNum,effDate,termDate">
                                                <CommandItemSettings ShowAddNewRecordButton="false" />
                                                <CommandItemTemplate>
                                                    <table id="tblEmpCmdItem" runat="server" width="100%" style="white-space: nowrap">
                                                        <tr>
                                                            <td align="left">
                                                                <asp:LinkButton ID="lbGetPlans" runat="server" Text="Get Plans (F8)" AutoPostBack="false"
                                                                    OnClientClick="return lbGetPlans_OnClientClick(this)" ToolTip="Get Plans (F8)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkPlnClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lnkPlnClearFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px">
                                                                <asp:LinkButton ID="lnkPlnShowFilter" runat="server" Text="Show Filter" Visible="true"
                                                                    CommandName="ShowFilter" OnClientClick="return lnkPlnShowFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefreshPlan" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshPlan_OnClientClick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridClientSelectColumn UniqueName="selectRow" HeaderText="Select">
                                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="30px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" />
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn DataField="plnTypeCode" DataType="System.String" FilterControlAltText="Filter plnTypeCode column"
                                                        HeaderText="Type" SortExpression="plnTypeCode" UniqueName="plnTypeCode" FilterControlWidth="80%"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="plnNum" FilterControlAltText="Filter plnNum column"
                                                        DataType="System.String" HeaderText="Pln Num" SortExpression="plnNum" UniqueName="plnNum"
                                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="plnFundTypeCode" DataType="System.String" FilterControlAltText="Filter plnFundTypeCode column"
                                                        HeaderText="Funding Type" SortExpression="plnFundTypeCode" UniqueName="plnFundTypeCode"
                                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                        HeaderText="Description" SortExpression="description" UniqueName="description"
                                                        DataType="System.String" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridCheckBoxColumn DataField="grandFathPlnFlag" FilterControlAltText="Filter grandFathPlnFlag column"
                                                        HeaderText="GFP?" SortExpression="grandFathPlnFlag" UniqueName="grandFathPlnFlag"
                                                        FilterControlWidth="50%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbGrandFathPlnFlag" runat="server" Width="80%" MarkFirstMatch="true"
                                                                Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                                OnClientSelectedIndexChanged="rcbGrandFathPlnFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbGrandFathPlnFlag" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbGrandFathPlnFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("grandFathPlnFlag", args.get_item().get_value(), "NoFilter");
                                                                        else
                                                                            tableView.filter("grandFathPlnFlag", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridCheckBoxColumn>
                                                    <telerik:GridDateTimeColumn DataField="effDate" DataType="System.DateTime" FilterControlAltText="Filter effDate column"
                                                        HeaderText="Eff Date" SortExpression="effDate" UniqueName="effDate" PickerType="None"
                                                        FilterDateFormat="MM-dd-yyyy" DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%"
                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridDateTimeColumn DataField="termDate" DataType="System.DateTime" FilterControlAltText="Filter termDate column"
                                                        HeaderText="Term Date" PickerType="None" FilterDateFormat="MM-dd-yyyy" SortExpression="termDate"
                                                        UniqueName="termDate" DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%"
                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridCheckBoxColumn DataField="nonBillFlag" FilterControlAltText="Filter nonBillFlag column"
                                                        HeaderText="Not Bill?" SortExpression="nonBillFlag" UniqueName="nonBillFlag"
                                                        FilterControlWidth="50%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbnonBillFlag" runat="server" Width="80%" MarkFirstMatch="true"
                                                                Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                                OnClientSelectedIndexChanged="rcbnonBillFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbnonBillFlag" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbnonBillFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("nonBillFlag", args.get_item().get_value(), "NoFilter");
                                                                        else
                                                                            tableView.filter("nonBillFlag", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                    </telerik:GridCheckBoxColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 100%">
                                        <table width="100%" style="table-layout: fixed;">
                                            <tr>
                                                <td style="width: 60%; vertical-align: top;">
                                                    <table width="100%" style="table-layout: fixed;">
                                                        <tr>
                                                            <td>
                                                                <telerik:RadGrid ID="rgPlanParticipants" runat="server" AllowFilteringByColumn="true"
                                                                    AllowSorting="true" CellPadding="0" CellSpacing="0" Width="100%" OnKeyDown="rgPlanParticipants_OnKeyDown(event);">
                                                                    <ClientSettings EnablePostBackOnRowClick="false">
                                                                        <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                        <ClientEvents OnGridCreated="rgPlanParticipants_OnGridCreated" OnCommand="rgPlanParticipants_OnCommand"
                                                                            OnRowSelected="rgPlanParticipants_OnRowSelected" OnRowDataBound="rgPlanParticipants_OnRowDataBound" />
                                                                    </ClientSettings>
                                                                    <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="plnID,plnPrtID,plnPrtPtyId,termDate,effDate,RateScheduleType,partiesName,partiesFirstName"
                                                                        CommandItemDisplay="Top" AllowSorting="true" AllowMultiColumnSorting="true" ShowFooter="true">
                                                                        <CommandItemSettings ShowAddNewRecordButton="false" />
                                                                        <CommandItemTemplate>
                                                                            <table id="tblEmpCmdItem" runat="server" width="100%" style="white-space: nowrap">
                                                                                <tr>
                                                                                    <td align="left">
                                                                                        <asp:LinkButton ID="lbGetPlanPart" runat="server" Text="Get Employees (F8)" AutoPostBack="false"
                                                                                            OnClientClick="return lbGetPlanPart_OnClientClick(this)" ToolTip="Get Employees (F8)">
                                                                                        </asp:LinkButton>
                                                                                    </td>
                                                                                    <td align="right" width="70px">
                                                                                        <asp:LinkButton ID="lnkPlnPrtClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                            OnClientClick="return lnkPlnPrtClearFilter_OnClientClick(this);">
                                                                                        </asp:LinkButton>
                                                                                    </td>
                                                                                    <td align="right" style="width: 63px;">
                                                                                        <asp:LinkButton ID="lnkPlnPrtShowFilter" runat="server" Text="Show Filter" Visible="true"
                                                                                            OnClientClick="return lnkPlnPrtShowFilter_OnClientClick(this);" CommandName="ShowFilter">
                                                                                        </asp:LinkButton>
                                                                                    </td>
                                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                                        <asp:ImageButton ID="imgRefreshPlanTabEmp" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshPlanTabEmp_OnClientClick(this);" />
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </CommandItemTemplate>
                                                                        <Columns>
                                                                            <telerik:GridClientSelectColumn UniqueName="selEmpRow" HeaderText="Select">
                                                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="50px" />
                                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="50px" />
                                                                            </telerik:GridClientSelectColumn>
                                                                            <telerik:GridBoundColumn DataField="fidSSN" DataType="System.String" FilterControlAltText="Filter fidSSN column"
                                                                                HeaderText="SSN" ReadOnly="True" SortExpression="fidSSN" UniqueName="fidSSN"
                                                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="member_id" DataType="System.String" FilterControlAltText="Filter member_id column"
                                                                            HeaderText="Member ID"   SortExpression="member_id" UniqueName="member_id" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" 
                                                                             FilterControlWidth="70%">
                                                                             <HeaderStyle  Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                             <ItemStyle HorizontalAlign="Left"  VerticalAlign="Top" />
                                                                             </telerik:GridBoundColumn>
                                                                            <telerik:GridDateTimeColumn DataField="effDate" DataType="System.DateTime" FilterControlAltText="Filter effDate column"
                                                                                HeaderText="Eff Date" SortExpression="effDate" UniqueName="effDate" PickerType="None"
                                                                                FilterDateFormat="MM-dd-yyyy" DataFormatString="{0:MM-dd-yyyy}" CurrentFilterFunction="EqualTo"
                                                                                AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="false" />
                                                                            </telerik:GridDateTimeColumn>
                                                                            <telerik:GridDateTimeColumn DataField="termDate" DataType="System.DateTime" FilterControlAltText="Filter termDate column"
                                                                                HeaderText="Term Date" PickerType="None" FilterDateFormat="MM-dd-yyyy" SortExpression="termDate"
                                                                                UniqueName="termDate" DataFormatString="{0:MM-dd-yyyy}" CurrentFilterFunction="EqualTo"
                                                                                AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                            </telerik:GridDateTimeColumn>
                                                                            <telerik:GridTemplateColumn DataField="partiesName" DataType="System.String" FilterControlAltText="Filter partiesName column"
                                                                                HeaderText="Last Name" SortExpression="partiesName" UniqueName="partiesName"
                                                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                                <ClientItemTemplate>
                                                                                    #=partiesName#
                                                                                </ClientItemTemplate>
                                                                                <FooterTemplate>
                                                                                    <asp:Label runat="server" Text="Total no of employees:"></asp:Label>
                                                                                    <asp:Label ID="lblFooterEmpCount" runat="server"></asp:Label>
                                                                                </FooterTemplate>
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="170px"
                                                                                    Wrap="false" />
                                                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" />
                                                                                <FooterStyle Font-Bold="true" HorizontalAlign="Left" VerticalAlign="Top" />
                                                                            </telerik:GridTemplateColumn>
                                                                            <telerik:GridBoundColumn DataField="partiesFirstName" DataType="System.String" FilterControlAltText="Filter partiesFirstName column"
                                                                                HeaderText="First Name" SortExpression="partiesFirstName" UniqueName="partiesFirstName"
                                                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                                    Wrap="false" />
                                                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="eventCode" FilterControlAltText="Filter eventCode column"
                                                                                AutoPostBackOnFilter="true" HeaderText="Event Code" SortExpression="eventCode"
                                                                                UniqueName="eventCode" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                                                <HeaderStyle Width="110px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" />
                                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                                                AutoPostBackOnFilter="true" HeaderText="Event Desc" SortExpression="description"
                                                                                UniqueName="description" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                                                <HeaderStyle Width="300px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" />
                                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="createdBy" DataType="System.String" FilterControlAltText="Filter createdBy column"
                                                                                HeaderText="Created By" SortExpression="createdBy" UniqueName="createdBy" CurrentFilterFunction="StartsWith"
                                                                                AutoPostBackOnFilter="true">
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                                    Wrap="false" />
                                                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" Wrap="true" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridDateTimeColumn DataField="creationDate" DataType="System.DateTime" FilterControlAltText="Filter creationDate column"
                                                                                HeaderText="Creation Date" SortExpression="creationDate" UniqueName="creationDate"
                                                                                FilterDateFormat="MM-dd-yyyy" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                                                    Wrap="false" />
                                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                            </telerik:GridDateTimeColumn>
                                                                            <telerik:GridBoundColumn DataField="lastUpdatedBy" DataType="System.String" FilterControlAltText="Filter lastUpdatedBy column"
                                                                                HeaderText="Updated By" SortExpression="lastUpdatedBy" UniqueName="lastUpdatedBy"
                                                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                                    Wrap="false" />
                                                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" Wrap="true" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridDateTimeColumn DataField="lastUpdatedDate" DataType="System.DateTime"
                                                                                FilterDateFormat="MM-dd-yyyy" FilterControlAltText="Filter lastUpdatedDate column"
                                                                                HeaderText="Updated Date" PickerType="None" SortExpression="lastUpdatedDate"
                                                                                UniqueName="lastUpdatedDate" DataFormatString="{0:MM-dd-yyyy}" CurrentFilterFunction="EqualTo"
                                                                                AutoPostBackOnFilter="true">
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                                                    Wrap="false" />
                                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                            </telerik:GridDateTimeColumn>
                                                                        </Columns>
                                                                    </MasterTableView>
                                                                </telerik:RadGrid>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td align="right">
                                                                <telerik:RadButton ID="rbFlex" runat="server" Text="Flex" AutoPostBack="false" OnClientClicked="rbFlex_OnClientClicked">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbBeneficiaries" runat="server" Text="Beneficiaries" AutoPostBack="false"
                                                                    OnClientClicked="rbBeneficiaries_OnClientClicked">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbRules" runat="server" Text="Rules" AutoPostBack="false"
                                                                    OnClientClicked="rbRules_OnClientClicked">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbDependants" runat="server" Text="Dependents" AutoPostBack="false"
                                                                    OnClientClicked="rbDependants_OnClientClicked">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                                <td style="width: 40%; vertical-align: top;">
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="vertical-align: top;">
                                                                <table id="tblLocations" runat="server" cellpadding="0" cellspacing="0" width="100%"
                                                                    style="table-layout: fixed">
                                                                    <tr>
                                                                        <td>
                                                                            <telerik:RadGrid ID="rgLocations" runat="server" CellSpacing="0" GridLines="None"
                                                                                AllowFilteringByColumn="false" AllowSorting="false" Width="100%">
                                                                                <ClientSettings>
                                                                                    <Selecting AllowRowSelect="true" />
                                                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="1" />
                                                                                    <ClientEvents OnCommand="rgLocations_OnCommand" OnGridCreated="rgLocations_OnGridCreated" />
                                                                                </ClientSettings>
                                                                                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None" AllowMultiColumnSorting="false"
                                                                                    AllowSorting="false">
                                                                                    <Columns>
                                                                                        <telerik:GridBoundColumn DataField="repLocCode" DataType="System.Int32" HeaderText="Location"
                                                                                            UniqueName="repLocCode">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="165px" />
                                                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridDateTimeColumn DataField="effDate" DataType="System.DateTime" HeaderText="Eff Date"
                                                                                            UniqueName="effDate">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                        </telerik:GridDateTimeColumn>
                                                                                        <telerik:GridDateTimeColumn DataField="termDate" DataType="System.DateTime" HeaderText="Term Date"
                                                                                            UniqueName="termDate">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px" />
                                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                        </telerik:GridDateTimeColumn>
                                                                                        <telerik:GridBoundColumn DataField="census_location" HeaderText="Census Location" UniqueName="census_location">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="90px" Wrap="False" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridBoundColumn DataField="createdBy" HeaderText="Created By" UniqueName="createdBy">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="90px" Wrap="False" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridDateTimeColumn DataField="creationDate" DataType="System.DateTime" HeaderText="Creation Date"
                                                                                            UniqueName="creationDate">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="110px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Wrap="False" />
                                                                                        </telerik:GridDateTimeColumn>
                                                                                        <telerik:GridBoundColumn DataField="lastUpdatedBy" HeaderText="Updated By" UniqueName="lastUpdatedBy">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="90px" Wrap="False" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridDateTimeColumn DataField="lastUpdateDate" DataType="System.DateTime"
                                                                                            HeaderText="Updated Date" UniqueName="lastUpdateDate">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Wrap="False" />
                                                                                        </telerik:GridDateTimeColumn>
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
                                                                <table id="tblNetworks" runat="server" cellpadding="0" cellspacing="0" width="100%"
                                                                    style="table-layout: fixed">
                                                                    <tr>
                                                                        <td>
                                                                            <telerik:RadGrid ID="rgNetworks" runat="server" GridLines="None" Width="100%" AllowSorting="false"
                                                                                AllowFilteringByColumn="false">
                                                                                <ClientSettings>
                                                                                    <Selecting AllowRowSelect="true" />
                                                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="1" />
                                                                                    <ClientEvents OnGridCreated="rgNetworks_OnGridCreated" OnCommand="rgNetworks_OnCommand" />
                                                                                </ClientSettings>
                                                                                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None" AllowMultiColumnSorting="false"
                                                                                    AllowSorting="false">
                                                                                    <Columns>
                                                                                        <telerik:GridBoundColumn DataField="ptyNum" DataType="System.Int32" HeaderText="Network"
                                                                                            UniqueName="ptyNum">
                                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="165px" />
                                                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridDateTimeColumn DataField="effDate" DataType="System.DateTime" HeaderText="Eff Date"
                                                                                            UniqueName="effDate">
                                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                        </telerik:GridDateTimeColumn>
                                                                                        <telerik:GridDateTimeColumn DataField="termDate" DataType="System.DateTime" HeaderText="Term Date"
                                                                                            UniqueName="termDate">
                                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                                                                        </telerik:GridDateTimeColumn>
                                                                                        <telerik:GridBoundColumn DataField="createdBy" HeaderText="Created By" UniqueName="createdBy">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="90px" Wrap="False" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridDateTimeColumn DataField="creationDate" DataType="System.DateTime" HeaderText="Creation Date"
                                                                                            UniqueName="creationDate">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="110px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Wrap="False" />
                                                                                        </telerik:GridDateTimeColumn>
                                                                                        <telerik:GridBoundColumn DataField="lastUpdatedBy" HeaderText="Updated By" UniqueName="lastUpdatedBy">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="90px" Wrap="False" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridDateTimeColumn DataField="lastUpdateDate" DataType="System.DateTime"
                                                                                            HeaderText="Updated Date" UniqueName="lastUpdateDate">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Wrap="False" />
                                                                                        </telerik:GridDateTimeColumn>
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
                                                                <table id="tblCoverage" runat="server" cellpadding="0" cellspacing="0" width="100%"
                                                                    style="table-layout: fixed">
                                                                    <tr>
                                                                        <td>
                                                                            <telerik:RadGrid ID="rgCoverages" runat="server" CellPadding="0" CellSpacing="0"
                                                                                AllowSorting="false" AllowFilteringByColumn="false" Width="100%">
                                                                                <ClientSettings>
                                                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="1" />
                                                                                    <Selecting AllowRowSelect="true" />
                                                                                    <ClientEvents OnGridCreated="rgCoverages_OnGridCreated" OnCommand="rgCoverages_OnCommand" />
                                                                                </ClientSettings>
                                                                                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None" AllowSorting="false"
                                                                                    AllowMultiColumnSorting="false" ClientDataKeyNames="prtCvgID,cvgDependents,plnCvgID,effDate,termDate">
                                                                                    <Columns>
                                                                                        <telerik:GridBoundColumn DataField="cvgTypeCode" DataType="System.Int32" HeaderText="Coverage"
                                                                                            UniqueName="cvgTypeCode">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="165px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="165px" Wrap="false" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridDateTimeColumn DataField="effDate" DataType="System.DateTime" HeaderText="Eff Date"
                                                                                            UniqueName="effDate">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" Wrap="False" />
                                                                                        </telerik:GridDateTimeColumn>
                                                                                        <telerik:GridDateTimeColumn DataField="termDate" DataType="System.DateTime" HeaderText="Term Date"
                                                                                            UniqueName="termDate">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="False" />
                                                                                        </telerik:GridDateTimeColumn>
                                                                                        <telerik:GridBoundColumn DataField="volume" DataType="System.Decimal" HeaderText="Volume"
                                                                                            UniqueName="volume">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" Wrap="False" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridBoundColumn DataField="rate" DataType="System.Decimal" HeaderText="Ind Rate"
                                                                                            UniqueName="rate">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="130px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="130px" Wrap="False" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridBoundColumn DataField="createdBy" HeaderText="Created By" UniqueName="createdBy">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="90px" Wrap="False" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridDateTimeColumn DataField="creationDate" DataType="System.DateTime" HeaderText="Creation Date"
                                                                                            UniqueName="creationDate">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="110px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Wrap="False" />
                                                                                        </telerik:GridDateTimeColumn>
                                                                                        <telerik:GridBoundColumn DataField="lastUpdatedBy" HeaderText="Updated By" UniqueName="lastUpdatedBy">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="90px" Wrap="False" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridDateTimeColumn DataField="lastUpdateDate" DataType="System.DateTime"
                                                                                            HeaderText="Updated Date" UniqueName="lastUpdateDate">
                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px"
                                                                                                Wrap="False" />
                                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Wrap="False" />
                                                                                        </telerik:GridDateTimeColumn>
                                                                                    </Columns>
                                                                                </MasterTableView>
                                                                            </telerik:RadGrid>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td align="right">
                                                                <table width="100%">
                                                                    <tr>
                                                                        <td align="right">
                                                                            <telerik:RadButton ID="rbAgerated" runat="server" Text="Age Rated Mem" AutoPostBack="false"
                                                                                OnClientClicked="rbAgerated_OnClientClicked">
                                                                            </telerik:RadButton>
                                                                            <telerik:RadButton ID="rbVolutartDep" runat="server" Text="Voluntary Dep" AutoPostBack="false"
                                                                                OnClientClicked="rbVolutartDep_OnClientClicked">
                                                                            </telerik:RadButton>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
        </table>
        <table id="tblRadWindows" runat="server">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwDependents" runat="server" Title="Dependents" Width="700px"
                        Modal="true" Height="400px" VisibleStatusbar="false" Behaviors="Close,move,resize"
                        OnClientShow="rwDepandents_OnClientShow">
                        <ContentTemplate>
                            <table id="tblDepParticipants" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgDepPlnParticipant" runat="server" AllowSorting="false" AllowFilteringByColumn="false"
                                            Width="100%">
                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                <ClientEvents OnGridCreated="rgDepPlnParticipant_OnGridCreated" OnCommand="rgDepPlnParticipant_OnCommand" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="plnPrtID">
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="plnPrtID" DataType="System.Int32" HeaderText="pln_prt_id"
                                                        UniqueName="plnPrtID" Visible="false">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="relationship" HeaderText="Relationship" UniqueName="relationship">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="fidSSN" HeaderText="SSN" UniqueName="fidSSN">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="member_id" HeaderText="Member ID" UniqueName="member_id">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" 
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                     <telerik:GridBoundColumn DataField="depID" DataType="System.Int32" HeaderText="Dep Id"
                                                        UniqueName="depID">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridDateTimeColumn DataField="effDate" DataType="System.DateTime" HeaderText="Eff Date"
                                                        UniqueName="effDate">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridDateTimeColumn DataField="termDate" DataType="System.DateTime" HeaderText="Term Date"
                                                        UniqueName="termDate">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridBoundColumn DataField="firstName" DataType="System.String" HeaderText="First Name"
                                                        UniqueName="firstName">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="midInitial" DataType="System.String" HeaderText="MI"
                                                        UniqueName="midInitial">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="name" DataType="System.String" HeaderText="Last Name"
                                                        UniqueName="name">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="suffix" DataType="System.String" HeaderText="Suffix"
                                                        UniqueName="suffix">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="50px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="depSSN" HeaderText="Dep SSN" UniqueName="depSSN"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="gender" DataType="System.String" HeaderText="Gender"
                                                        UniqueName="gender">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridDateTimeColumn DataField="birthDate" DataType="System.String" HeaderText="DOB"
                                                        UniqueName="birthDate">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridDateTimeColumn DataField="dateOfDeath" DataType="System.String" HeaderText="Date of Death"
                                                        UniqueName="dateOfDeath">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridDateTimeColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgDepNetworks" runat="server" CellSpacing="0" GridLines="None"
                                            AllowSorting="false" AllowFilteringByColumn="false" Width="100%">
                                            <ClientSettings>
                                                <ClientEvents OnCommand="rgDepNetworks_OnCommand" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None" AllowSorting="false"
                                                AllowMultiColumnSorting="false">
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="plnNetID" DataType="System.Int32" HeaderText="Network"
                                                        UniqueName="plnNetID">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="32%" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="32%" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridDateTimeColumn DataField="effDate" DataType="System.DateTime" HeaderText="Eff Date"
                                                        UniqueName="effDate">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridDateTimeColumn DataField="termDate" DataType="System.DateTime" HeaderText="Term Date"
                                                        UniqueName="termDate">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                                    </telerik:GridDateTimeColumn>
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
            <tr>
                <td>
                    <table id="tblFlex" runat="server" width="100%" style="table-layout: fixed; display: none;">
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwFlex" runat="server" Title="Flex Details" Width="800px"
                                    Modal="true" Height="350px" Behaviors="Move,close,Resize" Opacity="100" VisibleStatusbar="false"
                                    KeepInScreenBounds="true" OnClientShow="rwFlex_OnClientShow">
                                    <ContentTemplate>
                                        <table id="tblFlexCont" runat="server" cellpadding="0" cellspacing="0" width="100%"
                                            style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <telerik:RadTabStrip ID="rtsFlex" runat="server" MultiPageID="rmFlexModule" AutoPostBack="false"
                                                        OnClientTabSelected="rtsFlex_OnClientTabSelected" SelectedIndex="0">
                                                        <Tabs>
                                                            <telerik:RadTab Text="Contributions" PageViewID="rpvContributions" Selected="true">
                                                            </telerik:RadTab>
                                                            <telerik:RadTab Text="Contribution Accruals" PageViewID="rpvContributionAccruals">
                                                            </telerik:RadTab>
                                                        </Tabs>
                                                    </telerik:RadTabStrip>
                                                    <telerik:RadMultiPage ID="rmFlexModule" runat="server" SelectedIndex="0" Width="100%">
                                                        <telerik:RadPageView ID="rpvContributions" runat="server" Width="100%">
                                                            <table id="tblContribution" runat="server" width="100%">
                                                                <tr id="trFlxGrid" runat="server">
                                                                    <td align="center">
                                                                        <telerik:RadGrid ID="rgFlex" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                                                            Width="760px">
                                                                            <ClientSettings>
                                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="200px" FrozenColumnsCount="2" />
                                                                                <ClientEvents OnGridCreated="flex_OnGridCreated" OnCommand="rgFlex_OnCommand" />
                                                                                <Selecting AllowRowSelect="true" />
                                                                            </ClientSettings>
                                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" ClientDataKeyNames="prt_con_amt_id, amount, effective_date, termination_date, remarks, pln_prt_id, flx_ben_id, flx_ben_type">
                                                                                <CommandItemSettings ShowAddNewRecordButton="false" ShowRefreshButton="false" />
                                                                                <CommandItemTemplate>
                                                                                    <table id="tblEmpCmdItem" runat="server" width="100%" style="white-space: nowrap">
                                                                                        <tr>
                                                                                            <td align="left" style="white-space: nowrap">
                                                                                                <asp:Label ID="lblFlexCont" runat="server" Text="Flex Contribution" SkinID="NoBold"></asp:Label>
                                                                                            </td>
                                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                                <asp:ImageButton ID="imgRefreshFlexCont" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshFlexCont_OnClientClick(this);" />
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </CommandItemTemplate>
                                                                                <Columns>
                                                                                    <telerik:GridBoundColumn DataField="flx_ben_type" FilterControlAltText="Filter flx_ben_type column"
                                                                                        HeaderText="Flex Type" SortExpression="flx_ben_type" UniqueName="flx_ben_type">
                                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="False" Width="110px" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="False" Width="110px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="amount" FilterControlAltText="Filter amount column"
                                                                                        HeaderText="Amount" SortExpression="amount" UniqueName="amount">
                                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="False" Width="100px" />
                                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="top" Wrap="False" Width="100px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="effective_date" FilterControlAltText="Filter effective_date column"
                                                                                        HeaderText="Eff Date" SortExpression="effective_date" UniqueName="effective_date">
                                                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                                                        <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" Wrap="False" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="termination_date" FilterControlAltText="Filter termination_date column"
                                                                                        HeaderText="Term Date" SortExpression="termination_date" UniqueName="termination_date">
                                                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                                                        <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" Wrap="False" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="remarks" FilterControlAltText="Filter remarks column"
                                                                                        HeaderText="Remark" SortExpression="remarks" UniqueName="remarks">
                                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                                                    </telerik:GridBoundColumn>
                                                                                </Columns>
                                                                            </MasterTableView>
                                                                        </telerik:RadGrid>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </telerik:RadPageView>
                                                        <telerik:RadPageView ID="rpvContributionAccruals" runat="server" Width="100%">
                                                            <table id="tblParticipant" runat="server" width="100%">
                                                                <tr id="trConPrtGrid" runat="server">
                                                                    <td align="center">
                                                                        <telerik:RadGrid ID="rgparticipant" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                                                            PageSize="100" Width="760px">
                                                                            <ClientSettings>
                                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                                                <ClientEvents OnGridCreated="flex_OnGridCreated" OnCommand="rgparticipant_OnCommand" />
                                                                                <Selecting AllowRowSelect="true" />
                                                                            </ClientSettings>
                                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" ClientDataKeyNames="prt_con_id, pln_prt_id, pln_pay_id, flx_ben_id, contribution_date, amount, memo, auto_generated_flag, flx_ben_type, row_num">
                                                                                <CommandItemSettings ShowAddNewRecordButton="false" ShowRefreshButton="false" />
                                                                                <CommandItemTemplate>
                                                                                    <table id="tblEmpCmdItem" runat="server" width="100%" style="white-space: nowrap">
                                                                                        <tr>
                                                                                            <td align="left" style="white-space: nowrap">
                                                                                                <asp:Label ID="lblPartCont" runat="server" Text="Participant Contributions" SkinID="NoBold"></asp:Label>
                                                                                            </td>
                                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                                <asp:ImageButton ID="imgRefreshFlexContAcc" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshFlexContAcc_OnClientClick(this);" />
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </CommandItemTemplate>
                                                                                <Columns>
                                                                                    <telerik:GridBoundColumn DataField="flx_ben_type" FilterControlAltText="Filter flx_ben_type column"
                                                                                        HeaderText="Flex Benefit" SortExpression="flx_ben_type" UniqueName="flx_ben_type">
                                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="False" Width="100px" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="False" Width="100px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="row_num" FilterControlAltText="Filter row_num column"
                                                                                        HeaderText="Seq" SortExpression="row_num" UniqueName="row_num">
                                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="False" Width="50px" />
                                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="top" Wrap="False" Width="50px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="contribution_date" FilterControlAltText="Filter contribution_date column"
                                                                                        HeaderText="Contri Date" SortExpression="contribution_date" UniqueName="contribution_date">
                                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="False" Width="100px" />
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="top" Wrap="False" Width="100px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="amount" FilterControlAltText="Filter amount column"
                                                                                        HeaderText="Amount" SortExpression="amount" UniqueName="amount">
                                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="False" Width="80px" />
                                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="top" Wrap="False" Width="80px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="memo" FilterControlAltText="Filter memo column"
                                                                                        HeaderText="Comment" SortExpression="memo" UniqueName="memo">
                                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridCheckBoxColumn DataField="auto_generated_flag" HeaderText="Auto?" AllowSorting="false"
                                                                                        UniqueName="auto_generated_flag">
                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                                            Width="50px" />
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                                                    </telerik:GridCheckBoxColumn>
                                                                                </Columns>
                                                                            </MasterTableView>
                                                                        </telerik:RadGrid>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </telerik:RadPageView>
                                                    </telerik:RadMultiPage>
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
                    <telerik:RadWindow ID="rwBeneficiaries" runat="server" Title="Plan Beneficiaries"
                        VisibleOnPageLoad="false" Modal="true" Width="850px" Height="230px" Behaviors="Move,close,Resize"
                        Opacity="100" VisibleStatusbar="false" OnClientShow="rwBeneficiaries_OnClientShow">
                        <ContentTemplate>
                            <table id="tblBeneficiaries" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td align="center">
                                        <telerik:RadGrid ID="rgBeneficiaries" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                            Width="800px">
                                            <ValidationSettings ValidationGroup="vgBeneficiaries" />
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgBeneficiaries_OnGridCreated" OnCommand="rgBeneficiaries_OnCommand" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" ClientDataKeyNames="prtBnfID,relation">
                                                <CommandItemSettings ShowAddNewRecordButton="false" ShowRefreshButton="false" />
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No records to display
                                                    </center>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table id="tblBenCmItmTmplte" runat="server" width="100%">
                                                        <tr>
                                                            <td align="left" style="white-space: nowrap">
                                                                <asp:Label ID="lblBeneficiaries" runat="server" Text="Beneficiaries" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefreshBeneficiaries" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshBeneficiaries_OnClientClick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="primaryBenFlag" FilterControlAltText="Filter primaryBenFlag column"
                                                        HeaderText="Pri?" SortExpression="primaryBenFlag" UniqueName="primaryBenFlag">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="relation" FilterControlAltText="Filter relation column"
                                                        HeaderText="RelationShip" SortExpression="relation" UniqueName="relation">
                                                        <HeaderStyle Width="130px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="130px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="percentage" FilterControlAltText="Filter percentage  column"
                                                        HeaderText="Percentage" SortExpression="percentage" UniqueName="percentage">
                                                        <HeaderStyle Width="140px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="140px" HorizontalAlign="Right" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="title" FilterControlAltText="Filter title  column"
                                                        HeaderText="Title" SortExpression="title" UniqueName="title">
                                                        <HeaderStyle Width="70px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="70px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="LastName" FilterControlAltText="Filter LastName  column"
                                                        HeaderText="Last Name" SortExpression="LastName" UniqueName="LastName">
                                                        <HeaderStyle Width="130px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="130px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="middleInitial" FilterControlAltText="Filter middleInitial  column"
                                                        HeaderText="MI" SortExpression="middleInitial" UniqueName="middleInitial">
                                                        <HeaderStyle Width="50px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="50px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="firstName" FilterControlAltText="Filter firstName column"
                                                        HeaderText="First Name" SortExpression="firstName" UniqueName="firstName">
                                                        <HeaderStyle Width="140px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="140px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="gender" FilterControlAltText="Filter gender  column"
                                                        HeaderText="Gender" SortExpression="gender" UniqueName="gender">
                                                        <HeaderStyle Width="70px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="70px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridDateTimeColumn DataField="birthDate" HeaderText="Birth Date" DataFormatString="{0:MM-dd-yyyy}"
                                                        FilterControlWidth="70%" HeaderStyle-Width="110px" DataType="System.DateTime"
                                                        PickerType="DatePicker" SortExpression="birthDate" FilterDateFormat="MM-dd-yyyy"
                                                        UniqueName="birthDate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                        ItemStyle-Width="110px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                        HeaderStyle-Font-Bold="true">
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridBoundColumn DataField="addrLine1" FilterControlAltText="Filter addrLine1  column"
                                                        HeaderText="Address line 1" SortExpression="addrLine1" UniqueName="addrLine1">
                                                        <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="addrLine2" FilterControlAltText="Filter addrLine2  column"
                                                        HeaderText="Address line 2" SortExpression="addrLine2" UniqueName="addrLine2">
                                                        <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="city" FilterControlAltText="Filter city  column"
                                                        HeaderText="City" SortExpression="city" UniqueName="city">
                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="state" FilterControlAltText="Filter state  column"
                                                        HeaderText="State" SortExpression="state" UniqueName="state">
                                                        <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="80px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="zip" FilterControlAltText="Filter zip  column"
                                                        HeaderText="Zip" SortExpression="zip" UniqueName="zip">
                                                        <HeaderStyle Width="70px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="70px" HorizontalAlign="Right" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="homePhoNum" FilterControlAltText="Filter homePhoNum  column"
                                                        HeaderText="Home Phone Num" SortExpression="homePhoNum" UniqueName="homePhoNum">
                                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="150px" HorizontalAlign="Right" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="workPhoNum" FilterControlAltText="Filter workPhoNum  column"
                                                        HeaderText="Work Phone Num" SortExpression="workPhoNum" UniqueName="workPhoNum">
                                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="150px" HorizontalAlign="Right" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="cellPhoNum" FilterControlAltText="Filter cellPhoNum  column"
                                                        HeaderText="Cell Phone Num" SortExpression="cellPhoNum" UniqueName="cellPhoNum">
                                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="150px" HorizontalAlign="Right" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="email" FilterControlAltText="Filter email  column"
                                                        HeaderText="Email" SortExpression="email" UniqueName="email">
                                                        <HeaderStyle Width="170px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="170px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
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
            <tr>
                <td>
                    <telerik:RadWindow ID="rwRuleNote" runat="server" Modal="true" VisibleStatusbar="false"
                        Title="Plan Rule Notes" Behaviors="Close,Move,Maximize,Resize" Width="850px"
                        Height="450px" OnClientCommand="rwRuleNote_OnClientCommand">
                        <ContentTemplate>
                            <table id="tblNote" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgRuleNote" runat="server" AutoGenerateColumns="False" Width="100%"
                                            GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnCommand="function(){}" OnRowSelected="rgRuleNote_OnRowSelected" OnGridCreated="rgRuleNote_OnGridCreated" />
                                            </ClientSettings>
                                            <MasterTableView DataKeyNames="not_id,Comments" ClientDataKeyNames="not_id,Comments"
                                                AutoGenerateColumns="false">
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="typ_code" FilterControlAltText="Filter not_type_code column"
                                                        HeaderText="Note Type" SortExpression="not_type_code" UniqueName="not_type_code">
                                                        <HeaderStyle Font-Bold="true" Width="90px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        <ItemStyle Width="90px" HorizontalAlign="left" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="action_type" FilterControlAltText="Filter action_type column"
                                                        HeaderText="Action" SortExpression="action_type" UniqueName="action_type">
                                                        <HeaderStyle Font-Bold="true" Width="70px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        <ItemStyle Width="70px" HorizontalAlign="left" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="eff_date" FilterControlAltText="Filter eff_date column"
                                                        HeaderText="Eff Date" SortExpression="eff_date" UniqueName="eff_date" DataFormatString="{0:MM-dd-yyyy}">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="80px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="term_date" FilterControlAltText="Filter term_date column"
                                                        HeaderText="Term Date" SortExpression="term_date" UniqueName="term_date" DataFormatString="{0:MM-dd-yyyy}">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="80px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="creation_date" FilterControlAltText="Filter creation_date column"
                                                        HeaderText="Creation Date" SortExpression="creation_date" UniqueName="creation_date"
                                                        DataFormatString="{0:MM-dd-yyyy}">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="80px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="created_by" FilterControlAltText="Filter created_by column"
                                                        HeaderText="Created By" SortExpression="created_by" UniqueName="created_by">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblComments" runat="server" Text="Comments" Font-Bold="true"></asp:Label>
                                        <div id="divComments" style="overflow-y: auto; width: 99%;">
                                        </div>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwVoluntarry" runat="server" Modal="true" Title="Voluntary Dependents"
                        Width="700px" Height="400px" Behaviors="Move,Close,Resize" VisibleStatusbar="false"
                        OnClientShow="rwVoluntarry_OnClientShow">
                        <ContentTemplate>
                            <telerik:RadGrid ID="rgVoluntary" runat="server" CellSpacing="0" GridLines="None">
                                <ClientSettings>
                                    <ClientEvents OnGridCreated="rgVoluntary_OnGridCreated" OnCommand="function() {}" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                    <Selecting AllowRowSelect="true" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" ClientDataKeyNames="VolDepCovID,CvgTypCode">
                                    <CommandItemSettings ShowAddNewRecordButton="false" ShowRefreshButton="false" />
                                    <CommandItemTemplate>
                                        <table width="100%">
                                            <tr>
                                                <td align="left" style="white-space: nowrap">
                                                    <asp:Label ID="lblVoluntary" runat="server" Text="Voluntary Dependents" SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefreshVoluntary" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshVoluntary_OnClientClick(this)" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridBoundColumn DataField="CvgTypCode" DataType="System.Int32" FilterControlAltText="Filter CvgTypCode column"
                                            HeaderText="Coverage" SortExpression="CvgTypCode" UniqueName="CvgTypCode">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="VolRel" FilterControlAltText="Filter VolRel column"
                                            HeaderText="Dependent" SortExpression="VolRel" UniqueName="VolRel">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridDateTimeColumn DataField="BirthDate" DataType="System.DateTime" FilterControlAltText="Filter BirthDate column"
                                            HeaderText="Vol Birth Date" SortExpression="BirthDate" UniqueName="BirthDate">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                Wrap="false" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        </telerik:GridDateTimeColumn>
                                        <telerik:GridBoundColumn DataField="VolVolume" DataType="System.Decimal" FilterControlAltText="Filter VolVolume column"
                                            HeaderText="Vol Volume" SortExpression="VolVolume" UniqueName="VolVolume">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwAgeRated" runat="server" Title="Age Rated Dependents" Width="700px"
                        VisibleStatusbar="false" Height="400px" Modal="true" Behaviors="Close,move,resize"
                        EnableShadow="true" KeepInScreenBounds="true">
                        <ContentTemplate>
                            <table id="tblAgeRateds" runat="server" width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgAgeRated" runat="server" Width="100%" GroupPanelPosition="Top"
                                            AllowSorting="true" AllowPaging="false" AllowMultiRowSelection="true" PageSize="50">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                                                <ClientEvents OnCommand="function(){}" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center"
                                                HeaderStyle-Font-Bold="true" AllowMultiColumnSorting="true" CommandItemDisplay="None">
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No Age Rated records to display.</center>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridClientSelectColumn UniqueName="SelectColumn" Display="true" EditFormHeaderTextFormat="Sele?"
                                                        HeaderText="sel">
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn DataField="PtyID" DataType="System.Int32" FilterControlAltText="Filter pty_id column"
                                                        HeaderText="pty_id" ReadOnly="True" SortExpression="pty_id" UniqueName="pty_id"
                                                        Display="false">
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="Relationship" FilterControlAltText="Filter relationship column"
                                                        HeaderText="Relationship" SortExpression="relationship" UniqueName="relationship"
                                                        AllowSorting="false">
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="LastName" FilterControlAltText="Filter name column"
                                                        HeaderText="Last Name" SortExpression="name" UniqueName="name" AllowSorting="false">
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="FirstName" FilterControlAltText="Filter first_name column"
                                                        HeaderText="First Name" SortExpression="first_name" UniqueName="first_name" AllowSorting="false">
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="DOB" FilterControlAltText="Filter birth_date column"
                                                        HeaderText="DOB" SortExpression="birth_date" UniqueName="birth_date" AllowSorting="false">
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn HeaderText="Smoker?" UniqueName="Smoker" AllowSorting="false">
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="cbSmoker" runat="server" EnableViewState="true" />
                                                        </ItemTemplate>
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="EffDate" DataType="System.DateTime" FilterControlAltText="Filter EffDate column"
                                                        HeaderText="Age as of date" SortExpression="EffDate" UniqueName="EffDate" AllowSorting="false">
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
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
    </div>
    </form>
</body>
</html>
