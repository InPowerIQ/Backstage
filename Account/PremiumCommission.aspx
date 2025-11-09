<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PremiumCommission.aspx.vb"
    Inherits="Account_PremiumCommission" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucLocationForGrid.ascx" TagName="ucLocationForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style runat="server" type="text/css">
        .rbDecorated
        {
            width: 110px;
        }
    </style>
</head>
<body>
    <form id="fmPremComm" runat="server">
    <asp:ScriptManager ID="smPremComm" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </asp:ScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPremComm" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbPremComm" runat="server">
        <script type="text/javascript" language="javascript">
            var searchButton = "", alertFlag = "YES", alertPartyFlag = "YES", alertFeeFlag = "YES", party_context = "";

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

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                var rtbEarnGroupName = $find("<%= rtbEarnGroupName.ClientID %>");
                var rtbCashGroupName = $find("<%= rtbCashGroupName.ClientID %>");
                var grpname;
                if (sender.get_text() != "")
                    grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                else
                    grpname = "";
                if (sender.get_id().toString().indexOf("ucEarnGroupForGrid") != -1) {
                    rtbEarnGroupName.set_value(grpname);
                    var hfContextGrpID = document.getElementById("<%= ucLocationForGrid.ClientID %>_hfContextGrpID");
                    hfContextGrpID.value = sender.get_value();
                    var rcbLocation = $find("<%= ucLocationForGrid.ClientID %>_rcbLocation");
                    rcbLocation.clearSelection();
                    rcbLocation.enable();
                    document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                    rcbLocation.get_items().clear();
                    document.getElementById("<%= hfEarnGrpID.ClientID %>").value = sender.get_value();
                    $find("<%= rtbLocDesc.ClientID %>").set_value("");
                }
                else {
                    rtbCashGroupName.set_value(grpname);
                    document.getElementById("<%= hfCashGrpID.ClientID %>").value = sender.get_value();
                }
            }

            function rcbGroup_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    if (sender.get_id().toString().indexOf("ucEarnGroupForGrid") != -1) {
                        $find("<%= rtbEarnGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfEarnGrpID.ClientID %>").value = "";
                        document.getElementById("<%= ucLocationForGrid.ClientID %>_hfContextGrpID").value = "";
                        var rcbLocation = $find("<%= ucLocationForGrid.ClientID %>_rcbLocation");
                        rcbLocation.clearSelection();
                        rcbLocation.disable();
                        document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                        rcbLocation.get_items().clear();
                        $find("<%= rtbLocDesc.ClientID %>").set_value("");
                    }
                    else {
                        $find("<%= rtbCashGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfCashGrpID.ClientID %>").value = "";
                    }
                    sender.clearSelection();
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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

            
           function ibSearchGroup_OnClientClick(sender) {
                if (sender.id.toString().indexOf("ibEarnSearchGroup") != -1) {
                    searchButton = "EARN";
                }
                else
                    searchButton = "CASH";
                ucSearchGroup('', 'N');
                return false;
            }

            function ucSearchGroupResult(grp_num, grp_id, aca_rep_basis, grp_name) {
                if (searchButton == "EARN") {
                    $find("<%= rtbEarnGroupName.ClientID %>").set_value(grp_name);
                    var rcbGroup = $find("<%= ucEarnGroupForGrid.ClientID %>_rcbGroup");
                    rcbGroup.set_text(grp_num);
                    document.getElementById("<%= hfEarnGrpID.ClientID %>").value = grp_id;
                    document.getElementById("<%= ucLocationForGrid.ClientID %>_hfContextGrpID").value = grp_id;
                    var rcbLocation = $find("<%= ucLocationForGrid.ClientID %>_rcbLocation");
                    rcbLocation.clearSelection();
                    rcbLocation.enable();
                    document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                    rcbLocation.get_items().clear();
                    $find("<%= rtbLocDesc.ClientID %>").set_value("");
                }
                else {
                    $find("<%= rtbCashGroupName.ClientID %>").set_value(grp_name);
                    var rcbGroup = $find("<%= ucCashGroupForGrid.ClientID %>_rcbGroup");
                    rcbGroup.set_text(grp_num);
                    document.getElementById("<%= hfCashGrpID.ClientID %>").value = grp_id;
                }
            }

            function rcbDisbType_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }

            function rbGenReport_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("valEarned")) {
                    args.set_cancel(true);
                }
                if (document.getElementById("<%= hfEarnPtyId.ClientID %>").value == "") {
                    alert("Please enter Party Number");
                    args.set_cancel(true);
                }
            }

            function OnClientClicked(sender, args) {
                var result;
                var reportname;
                var paramlist;
                var p_rec_from_date;
                var p_rec_to_date;
                var p_ernd_from_date;
                var p_ernd_to_date;
                var hfEarnPtyId;
                var rntbBillMonth = $find("<%= rntbBillMonth.ClientID %>").get_value();
                var rntbBillYear = $find("<%= rntbBillYear.ClientID %>").get_value();
                var p_bill_date = new Date(rntbBillMonth + "-01-" + rntbBillYear).format("dd-MMM-yyyy");
                if ($find("<%= rdpRecFromDate.ClientID %>").get_selectedDate() != null) {
                    p_rec_from_date = $find("<%= rdpRecFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                }
                else {
                    p_rec_from_date = "";
                }
                if ($find("<%= rdpRecDateTo.ClientID %>").get_selectedDate() != null) {
                    p_rec_to_date = $find("<%= rdpRecDateTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                }
                else {
                    p_rec_to_date = "";
                }
                if ($find("<%= rdpErndDateFrom.ClientID %>").get_selectedDate() != null) {
                    p_ernd_from_date = $find("<%= rdpErndDateFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                }
                else {
                    p_ernd_from_date = "";
                }
                if ($find("<%= rdpErndToDate.ClientID %>").get_selectedDate() != null) {
                    p_ernd_to_date = $find("<%= rdpErndToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                }
                else {
                    p_ernd_to_date = "";
                }
                if (document.getElementById("hfEarnPtyId").value != null) {
                    hfEarnPtyId = document.getElementById("hfEarnPtyId").value;
                }
                else {
                    hfEarnPtyId = "";
                }
                var hfEarnGrpID = document.getElementById("hfEarnGrpID").value;
                var hfRepLocId = document.getElementById("hfRepLocId").value;
                var rcbParties = $find("<%= rcbParties.ClientID %>").get_text();
                var rcbPlanType = $find("<%= rcbPlanType.ClientID %>").get_value();
                var hfPlnFeeID = document.getElementById("hfPlnFeeID").value;
                var hfCashGrpID = document.getElementById("hfCashGrpID").value;
                var hfCashPtyId = document.getElementById("hfCashPtyId").value;
                var rcbPartyType = $find("<%= rcbPartyType.ClientID %>").get_value();
                var rcbParty = $find("<%= rcbParty.ClientID %>").get_text();
                var cbAdd;
                var cbLife;
                var cbLtd;
                var cbStd;
                if (document.getElementById("<%= cbAdd.ClientID %>").checked == true) {
                    cbAdd = "Y";
                }
                else {
                    cbAdd = "N";
                }

                if (document.getElementById("<%= cbLife.ClientID %>").checked == true) {
                    cbLife = "Y";
                }
                else {
                    cbLife = "N";
                }

                if (document.getElementById("<%= cbLtd.ClientID %>").checked == true) {
                    cbLtd = "Y";
                }
                else {
                    cbLtd = "N";
                }

                if (document.getElementById("<%= cbStd.ClientID %>").checked == true) {
                    cbStd = "Y";
                }
                else {
                    cbStd = "N";
                }
                var rbGenReport = $find("<%= rbGenReport.ClientID %>").get_id();
                if (sender.get_id() == rbGenReport) {
                    $find('<%= ralpPremComm.ClientID %>').show('<%= tblPremComm.ClientID %>');
                    reportname = "prem_commission_rep";
                    var rdfparam = "+p_bill_date=" + p_bill_date + "+p_grp_id=" + hfEarnGrpID + "+p_rep_loc_id=" + hfRepLocId + "+p_pty_id=" + hfEarnPtyId + "+p_pty_num=" + rcbParties + "+p_pln_typ_id=" + rcbPlanType + "+p_fee_typ_id=" + hfPlnFeeID;
                    var trdxparam = "+P_BILL_DATE=" + p_bill_date + "+P_GRP_ID=" + hfEarnGrpID + "+P_REP_LOC_ID=" + hfRepLocId + "+P_PTY_ID=" + hfEarnPtyId + "+P_PTY_NUM=" + rcbParties + "+P_PLN_TYP_ID=" + rcbPlanType + "+P_FEE_TYP_ID=" + hfPlnFeeID;                
                    //Report Conversion
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunPremiumCommissionReport(trdxparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName(reportname, "PDF", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                            }

                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName(reportname, "PDF", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                        else {
                            PageMethods.RunPremiumCommissionReport(trdxparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                    }
                }
                else {
                    $find('<%= ralpPremComm.ClientID %>').show('<%= tblPremComm.ClientID %>');
                    reportname = "prem_referral_comm_rep";
                    paramlist = "+P_grp_id=" + hfCashGrpID + "+p_from_rec_date=" + p_rec_from_date + "+p_to_rec_date=" + p_rec_to_date + "+p_pty_id=" + hfCashPtyId + "+p_pty_typ_id=" + rcbPartyType + "+p_pty_num=" + rcbParty + "+p_from_earned_date=" + p_ernd_from_date + "+p_to_earned_date=" +
                                   p_ernd_to_date + "+p_unum_add_flag=" + cbAdd + "+p_unum_life_flag=" + cbLife + "+p_unum_ltd_flag=" + cbLtd + "+p_unum_ltd_std=" + cbStd;
                    wsBackStage.GetReportFileName(reportname, "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                }
            }



            function GetReportFileNameSuccess(retVal) {
                retVal = retVal.split("|");
                if (retVal[0] == "SUCCESS") {
                    document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal.split("|")[1]);
                }
                $find('<%= ralpPremComm.ClientID %>').hide('<%= tblPremComm.ClientID %>');
            }

            function GetReportFileNameFailure(result) {
                $find('<%= ralpPremComm.ClientID %>').hide('<%= tblPremComm.ClientID %>');
                alert(result.get_message());
            }

            function rcbParties_OnClientSelectedIndexChanged(sender, args) {
                if (args.get_item() != null) {
                    document.getElementById("<%= hfEarnPtyId.ClientID %>").value = sender.get_value();
                    $find("<%= rtbPartyName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                }
            }

            function rcbParties_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    $find("<%= rtbPartyName.ClientID %>").set_value("");
                    document.getElementById("<%= hfEarnPtyId.ClientID %>").value = "";
                    sender.clearSelection();
                }
            }

            function rcbParties_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }

            function rcbParties_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["from"] = "EARN";
            }

            function rcbParties_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() == "Error") {
                        var err_msg = sender.get_items().getItem(0).get_attributes().getAttribute("err_msg");
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertPartyFlag == "YES") {
                            alertPartyFlag = "NO";
                            alert(err_msg);
                            return false;
                        }
                    }
                    else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Session Expired");
                        }
                        sender.get_items().clear();
                    }
                }
            }

            function rcbPlanType_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbPlanType_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() == "Error") {
                        var err_msg = sender.get_items().getItem(0).get_attributes().getAttribute("err_msg");
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert(err_msg);
                            return false;
                        }
                    }
                    else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Session Expired");
                        }
                        sender.get_items().clear();
                    }
                }
            }

            function rcbPlanType_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.get_highlightedItem().select();
                    }
                }
            }

            function rcbPlanType_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    sender.clearSelection();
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

            function rcbParty_OnClientSelectedIndexChanged(sender, args) {
                var rtbName = $find("<%= rtbName.ClientID %>");
                var name;
                if (sender.get_text() != "")
                    name = sender.get_selectedItem().get_attributes().getAttribute("name");
                else
                    name = "";
                rtbName.set_value(name);
                document.getElementById("<%= hfCashPtyId.ClientID %>").value = sender.get_value();
            }

            function rcbParty_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }

            function rcbParty_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    $find("<%= rtbName.ClientID %>").set_value("");
                    document.getElementById("<%= hfCashPtyId.ClientID %>").value = "";
                }
            }

            function rcbParty_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["from"] = "CASH";
                args.get_context()["pty_typ_id"] = $find("<%= rcbPartyType.CLientID %>").get_value();
            }

            function rcbParty_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() == "Error") {
                        var err_msg = sender.get_items().getItem(0).get_attributes().getAttribute("err_msg");
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertPartyFlag == "YES") {
                            alertPartyFlag = "NO";
                            alert(err_msg);
                            return false;
                        }
                    }
                    else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Session Expired");
                        }
                        sender.get_items().clear();
                    }
                }
            }

            function rcbLocation_OnClientSelectedIndexChanged(sender, args) {
                var rtbLocDesc = $find("<%= rtbLocDesc.ClientID %>");
                var desc;
                if (sender.get_text() != "")
                    desc = sender.get_selectedItem().get_attributes().getAttribute("description");
                else
                    desc = "";
                rtbLocDesc.set_value(desc);
                document.getElementById("<%= hfRepLocID.ClientID %>").value = sender.get_value();
            }

            function rcbLocation_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    $find("<%= rtbLocDesc.ClientID %>").set_value("");
                    document.getElementById("<%= hfRepLocID.ClientID %>").value = "";
                }
            }

            function rcbFeeType_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbFeeType_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() == "Error") {
                        var err_msg = sender.get_items().getItem(0).get_attributes().getAttribute("err_msg");
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFeeFlag == "YES") {
                            alertFeeFlag = "NO";
                            alert(err_msg);
                            return false;
                        }
                    }
                    else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Session Expired");
                        }
                        sender.get_items().clear();
                    }
                }
            }

            function rcbFeeType_OnClientSelectedIndexChanged(sender, args) {
                if (args.get_item() != null) {
                    document.getElementById("<%= hfPlnFeeID.ClientID %>").value = sender.get_value();                  
                }
            }

            function rcbFeeType_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    document.getElementById("<%= hfPlnFeeID.ClientID %>").value = "";
                    sender.clearSelection();
                }
            }

            function ibSearchLocation_OnClientClick(sender, args) {
                if (document.getElementById("<%= hfEarnGrpId.ClientID %>").value == "") {
                    alert("Please select Group");
                }
                else
                    ucLocation();
                return false;
            }

            function ucLocationReturn(rep_loc_id, description) {
                document.getElementById("<%= hfRepLocID.ClientID %>").value = rep_loc_id;
                $find("<%= rtbLocDesc.ClientID %>").set_value(description);
            }

            // Party search
            function ibSearchParty_OnClientClick(sender, args) {
                if (sender.id.toString().indexOf("Earn") != -1) {
                    party_context = "EARN";
                }
                else {
                    party_context = "CASH";
                }
                var rgParties = $find("<%= rgParties.ClientID %>");
                $find("<%= rtbPtyNum.ClientID %>").set_value("");
                $find("<%= rtbFirstName.ClientID %>").set_value("");
                $find("<%= rtbPtyName.ClientID %>").set_value("");
                BindEmptyPartiesGrid();
                $find("<%= rwParties.ClientID %>").show();
                return false;
            }

            function BindEmptyPartiesGrid() {
                var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
                rgParties.clearSelectedItems();
                rgParties.set_dataSource(new Array());
                rgParties.dataBind();
                rgParties_OnGridCreated($find("<%= rgParties.ClientID %>"), '');
            }

            function rbFndParties_OnClientClicking(sender, args) {
                var rtbPtyNum = $find("<%= rtbPtyNum.ClientID %>").get_value();
                var rtbFirstName = $find("<%= rtbFirstName.ClientID %>").get_value();
                var rtbPtyName = $find("<%= rtbPtyName.ClientID %>").get_value();
                if (rtbPtyNum == "" && rtbFirstName == "" && rtbPtyName == "") {
                    alert("Please enter Search Condition");
                }
                else
                    BindPartiesGrid();
                args.set_cancel(true);
            }

            function BindPartiesGrid() {
                var rtbPtyNum = $find("<%= rtbPtyNum.ClientID %>").get_value();
                var rtbFirstName = $find("<%= rtbFirstName.ClientID %>").get_value();
                var rtbPtyName = $find("<%= rtbPtyName.ClientID %>").get_value();
                var sortExpressions = $find("<%= rgParties.ClientID %>").get_masterTableView().get_sortExpressions();
                var filterExpression = "";
                if (rtbPtyNum != "") {
                    filterExpression = "AND p.pty_num like '" + rtbPtyNum + "%'";
                }
                if (rtbFirstName != "") {
                    filterExpression = filterExpression + "AND p.first_name like '" + rtbFirstName + "%'";
                }
                if (rtbPtyName != "") {
                    filterExpression = filterExpression + "AND p.name like '" + rtbPtyName + "%'";
                }
                sortExpressionsAsSQL = sortExpressions.toString();
                $find("<%= ralpParties.ClientID %>").show("<%= tblFindParties.ClientID %>");
                var pty_typ_id;
                if (party_context == "CASH")
                    pty_typ_id = $find("<%= rcbPartyType.ClientID %>").get_value();
                else
                    pty_typ_id = "";
                PageMethods.GetPartyList(sortExpressionsAsSQL, filterExpression, pty_typ_id, party_context, GetPartyListSuccess, GetPartyListFailure);
                return false;
            }

            function GetPartyListSuccess(PartiesList) {
                var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
                if (PartiesList.length > 0) {
                    if (PartiesList[0].ErrMsg == "SUCCESS") {
                        rgParties.clearSelectedItems();
                        rgParties.set_virtualItemCount(PartiesList[0].RowCount);
                        rgParties.set_dataSource(PartiesList)
                        rgParties.dataBind();

                        //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                        var grid = $find("<%= rgParties.ClientID %>");
                        var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                        for (var i = 0; i < altRow.length; i++) {
                            altRow[i].style.background = "#E0E0E0";
                        }
                        rgParties_OnGridCreated($find('<%= rgParties.ClientID %>'), '');
                    }
                    else {
                        alert(PartiesList[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyPartiesGrid();
                }

                $find("<%= rwParties.ClientID %>").set_height(document.getElementById("<%= tblFindParties.ClientID %>").clientHeight + 50 + "px");
                $find("<%= rwParties.ClientID %>").set_width(document.getElementById("<%= rgParties.ClientID %>").clientWidth + 30 + "px");
                $find("<%= ralpParties.ClientID %>").hide("<%= tblFindParties.ClientID %>");
            }

            function GetPartyListFailure(result) {
                alert(result.get_message());
            }

            function rgParties_OnGridCreated(sender, args) {
                var browserWinHeight = document.body.clientHeight;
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
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var decideHeight = browserWinHeight / 2;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function rgParties_OnCommand(sender, args) {
                args.set_cancel(true);
                var rtbPtyNum = $find("<%= rtbPtyNum.ClientID %>").get_value();
                var rtbFirstName = $find("<%= rtbFirstName.ClientID %>").get_value();
                var rtbPtyName = $find("<%= rtbPtyName.ClientID %>").get_value();
                if (rtbPtyNum == "" && rtbFirstName == "" && rtbPtyName == "") {
                    BindEmptyPartiesGrid();
                }
                else
                    BindPartiesGrid();
            }

            function rgParties_OnRowSelected(sender, args) {
                if (party_context == "EARN") {
                    var rcbParties = $find("<%= rcbParties.ClientID %>");
                    rcbParties.set_text(args.get_item()._dataItem.pty_num);
                    $find("<%= rtbPartyName.ClientID %>").set_value(args.get_item()._dataItem.name);
                    document.getElementById("<%= hfEarnPtyId.ClientID %>").value = $find("<%= rgParties.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("pty_id");
                }
                else {
                    var rcbParty = $find("<%= rcbParty.ClientID %>");
                    rcbParty.set_text(args.get_item()._dataItem.pty_num);
                    $find("<%= rtbName.ClientID %>").set_value(args.get_item()._dataItem.name);
                    document.getElementById("<%= hfCashPtyId.ClientID %>").value = $find("<%= rgParties.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("pty_id");
                }
                $find("<%= rwParties.ClientID %>").close();
            }

            //Fee Type search option
            function ibSearchFeeTypes_OnClientClick(sender, args) {
                var grid = $find("<%= rgFeeTypes.ClientID %>");
                $find("<%= rtbCode.ClientID %>").set_value("");
                $find("<%= rtbDesc.ClientID %>").set_value("");
                BindEmptyFeeTypeGrid();
                $find("<%= rwFeeTypes.ClientID %>").show();
                return false;
            }

            function BindEmptyFeeTypeGrid() {
                var rgFeeTypes = $find("<%= rgFeeTypes.ClientID %>").get_masterTableView();
                rgFeeTypes.clearSelectedItems();
                rgFeeTypes.set_dataSource(new Array());
                rgFeeTypes.dataBind();
                rgFeeTypes_OnGridCreated($find("<%= rgFeeTypes.ClientID %>"), '');
            }

            function rbFndFeeTypes_OnClientClicking(sender, args) {
                var rtbCode = $find("<%= rtbCode.ClientID %>").get_value();
                var rtbDesc = $find("<%= rtbDesc.ClientID %>").get_value();
                if (rtbCode == "" && rtbDesc == "") {
                    alert("Please enter Search Condition");
                }
                else
                    BindFeeTypesGrid();
                args.set_cancel(true);
            }

            function BindFeeTypesGrid() {
                var rtbCode = $find("<%= rtbCode.ClientID %>").get_value();
                var rtbDesc = $find("<%= rtbDesc.ClientID %>").get_value();
                var sortExpressions = $find("<%= rgFeeTypes.ClientID %>").get_masterTableView().get_sortExpressions();
                var filterExpression = "";
                if (rtbCode != "")
                    filterExpression = "ft.fee_code like '" + rtbCode + "%'";
                if (rtbDesc != "") {
                    if (filterExpression == "")
                        filterExpression = "ft.description like '" + rtbDesc + "%'";
                    else
                        filterExpression = filterExpression + "AND ft.description like '" + rtbDesc + "%'";
                }
                sortExpressionsAsSQL = sortExpressions.toString();
                $find("<%= ralpParties.ClientID %>").show("<%= tblFindFeeTypes.ClientID %>");
                PageMethods.GetFeeTypesList(sortExpressionsAsSQL, filterExpression, GetFeeTypesListSuccess, GetFeeTypesListFailure);
                return false;
            }

            function GetFeeTypesListSuccess(FeeTypesList) {
                var rgFeeTypes = $find("<%= rgFeeTypes.ClientID %>").get_masterTableView();
                if (FeeTypesList.length > 0) {
                    if (FeeTypesList[0].ErrMsg == "SUCCESS") {
                        rgFeeTypes.clearSelectedItems();
                        rgFeeTypes.set_virtualItemCount(FeeTypesList[0].RowCount);
                        rgFeeTypes.set_dataSource(FeeTypesList)
                        rgFeeTypes.dataBind();

                        //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                        var grid = $find("<%= rgFeeTypes.ClientID %>");
                        var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                        for (var i = 0; i < altRow.length; i++) {
                            altRow[i].style.background = "#E0E0E0";
                        }
                        rgFeeTypes_OnGridCreated($find('<%= rgFeeTypes.ClientID %>'), '');
                    }
                    else {
                        alert(FeeTypesList[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyFeeTypeGrid();
                }

                $find("<%= rwFeeTypes.ClientID %>").set_height(document.getElementById("<%= tblFindFeeTypes.ClientID %>").clientHeight + 50 + "px");
                $find("<%= rwFeeTypes.ClientID %>").set_width(document.getElementById("<%= rgFeeTypes.ClientID %>").clientWidth + 30 + "px");
                $find("<%= ralpParties.ClientID %>").hide("<%= tblFindFeeTypes.ClientID %>");
            }

            function GetFeeTypesListFailure(result) {
                alert(result.get_message());
            }

            function rgFeeTypes_OnGridCreated(sender, args) {
                var browserWinHeight = document.body.clientHeight;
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
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var decideHeight = browserWinHeight / 2;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function rgFeeTypes_OnCommand(sender, args) {
                args.set_cancel(true);
                var rtbCode = $find("<%= rtbCode.ClientID %>").get_value();
                var rtbDesc = $find("<%= rtbDesc.ClientID %>").get_value();
                if (rtbCode == "" && rtbDesc == "") {
                    BindEmptyFeeTypeGrid();
                }
                else
                    BindFeeTypesGrid();
            }

            function rgFeeTypes_OnRowSelected(sender, args) {
                document.getElementById("<%= hfPlnFeeID.ClientID %>").value = $find("<%= rgFeeTypes.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("pln_fee_id");
                var rcbFeeType = $find("<%= rcbFeeType.ClientID %>");
                rcbFeeType.set_text(args.get_item()._dataItem.fee_code);
                $find("<%= rwFeeTypes.ClientID %>").close();
            }

            function rntbBillYear_OnBlur(sender, args) {
                var year = sender.get_value();
                if (parseInt(year) < 1900 || parseInt(year) > 3000) {
                    alert("The year should be in the format 'YYYY'");
                    sender.set_value("");
                    sender.focus();
                }
            }

            function rntbBillMonth_OnBlur(sender, args) {
                var month = sender.get_value();
                if (parseInt(month) < 1 || parseInt(month) > 12) {
                    alert("The month should be from 1 to 12");
                    sender.set_value("");
                    sender.focus();
                }
            }

            function rcbPartyType_OnClientBlur(sender, args) {
                if (sender.get_text() == "")
                    sender.clearSelection();
            }

            function rbCashedGenRep_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("valCashed")) {
                    args.set_cancel(true);
                }
                rdpErndDateFrom = $find("<%= rdpErndDateFrom.ClientID %>").get_selectedDate();
                rdpErndToDate = $find("<%= rdpErndToDate.ClientID %>").get_selectedDate();
                if ((rdpErndDateFrom == null && rdpErndToDate != null) || (rdpErndToDate == null && rdpErndDateFrom != null)) {
                    alert("Please check the Earned date Range");
                    args.set_cancel(true);
                }
            }      
            
            function getRadWindow() {
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow;
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblPremComm" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsPremComm" runat="server" MultiPageID="rmPremComm">
                        <Tabs>
                            <telerik:RadTab Text="On Earned Basis" Value="OnEarned" PageViewID="rpvOnEarned">
                            </telerik:RadTab>
                            <telerik:RadTab Text="On Cashed Basis" Value="OnCashed" PageViewID="rpvOnCashed">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="rmPremComm" runat="server" Width="100%" SelectedIndex="0">
                        <telerik:RadPageView ID="rpvOnEarned" runat="server" Width="100%">
                            <fieldset style="width: 670px;">
                                <legend>Earned</legend>
                                <table>
                                    <tr>
                                        <td height="30px" style="width: 20px;">
                                        </td>
                                        <td style="width: 78px;">
                                            <asp:Label ID="lblBillYear" runat="server" Text="Bill Year"></asp:Label>
                                        </td>
                                        <td style="width: 160px;">
                                            <telerik:RadNumericTextBox ID="rntbBillYear" runat="server" Width="100px" TabIndex="1">
                                                <NumberFormat DecimalDigits="0" GroupSeparator="" />
                                                <ClientEvents OnBlur="rntbBillYear_OnBlur" OnKeyPress="RestrictEnterKey" />
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblMandYear" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td style="width: 72px;">
                                            <asp:Label ID="lblBillMonth" runat="server" Text="Bill Month"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadNumericTextBox ID="rntbBillMonth" runat="server" Width="100px" TabIndex="2">
                                                <NumberFormat DecimalDigits="0" GroupSeparator="" />
                                                <ClientEvents OnBlur="rntbBillMonth_OnBlur" OnKeyPress="RestrictEnterKey" />
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblMandMonth" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="2">
                                        </td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvBillYear" runat="server" ControlToValidate="rntbBillYear"
                                                ValidationGroup="valEarned" InitialValue="" ErrorMessage="Please enter Bill Year"
                                                ForeColor="Red" Display="Dynamic">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td>
                                        </td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvBillMonth" runat="server" ControlToValidate="rntbBillMonth"
                                                ValidationGroup="valEarned" InitialValue="" ErrorMessage="Please enter Bill Month"
                                                ForeColor="Red" Display="Dynamic">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                            <fieldset style="width: 670px;">
                                <legend>Groups</legend>
                                <table>
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="ibEarnSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                                            <uc:ucsearchgroup id="ucEarnSearchGroup" runat="server" />
                                        </td>
                                        <td height="30px">
                                            <asp:Label ID="lblEarnGrpNum" runat="server" Text="Group"></asp:Label>
                                        </td>
                                        <td width="160px" align="left">
                                            <uc:ucGroupForGrid ID="ucEarnGroupForGrid" runat="server" />
                                        </td>
                                        <td>
                                            <asp:Label ID="lblEarnGrpName" runat="server" Text="Group Name"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbEarnGroupName" runat="server" Width="250px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="ibSearchLocation" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Location" Width="18px" Height="18px" OnClientClick="return ibSearchLocation_OnClientClick(this);" />
                                        </td>
                                        <td height="30px">
                                            <asp:Label ID="lblLocation" runat="server" Text="Bill Location"></asp:Label>
                                        </td>
                                        <td>
                                            <uc:ucLocationForGrid ID="ucLocationForGrid" runat="server" />
                                        </td>
                                        <td>
                                            <asp:Label ID="lblLocDesc" runat="server" Text="Description"></asp:Label>
                                        </td>
                                        <td style="width: 313px">
                                            <telerik:RadTextBox ID="rtbLocDesc" runat="server" Width="250px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td height="30px">
                                            <asp:ImageButton ID="ibSearchEarnParty" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Party" Width="18px" Height="18px" OnClientClick="return ibSearchParty_OnClientClick(this);" />
                                        </td>
                                        <td>
                                            <asp:Label ID="lblCarrier" runat="server" Text="Party Number"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadComboBox ID="rcbParties" runat="server" EmptyMessage="" ChangeTextOnKeyBoardNavigation="true"
                                                EnableVirtualScrolling="true" Width="150px" MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbParties_OnClientSelectedIndexChanged"
                                                OnClientKeyPressing="rcbParties_OnClientKeyPressing" AppendDataBoundItems="true"
                                                HighlightTemplatedItems="true" OnClientBlur="rcbParties_OnClientBlur" EnableLoadOnDemand="true"
                                                OnClientItemsRequesting="rcbParties_OnClientItemsRequesting" TabIndex="5" OnClientItemsRequested="rcbParties_OnClientItemsRequested"
                                                DropDownWidth="550px" Filter="StartsWith">
                                                <WebServiceSettings Path="PremiumCommission.aspx" Method="GetParties">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblPtyNum" runat="server" Text="Party Num">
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
                                                            <td align="left" style="width: 100px;">
                                                                #= Text #
                                                              </td>                                                              
                                                               <td align="left" >
                                                                    #= Attributes.name #     
                                                               </td>                                               
                                                       </tr>
                                                 </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>                                            
                                        </td>
                                        <td>
                                            <asp:Label ID="lblPartyName" runat="server" Text="Name"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbPartyName" runat="server" Width="250px" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>                                    
                                    <tr>
                                        <td height="30px">
                                        </td>
                                        <td>
                                            <asp:Label ID="lblPlnType" runat="server" Text="Plan Type"></asp:Label>
                                        </td>
                                        <td colspan="3">
                                            <telerik:RadComboBox ID="rcbPlanType" runat="server" EmptyMessage="" OnClientBlur="rcbPlanType_OnClientBlur"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" Width="150px" AppendDataBoundItems="true"
                                                TabIndex="6" OnClientKeyPressing="rcbPlanType_OnClientKeyPressing" Filter="StartsWith"
                                                ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPlanType_OnClientItemsRequesting"
                                                OnClientItemsRequested="rcbPlanType_OnClientItemsRequested" DropDownWidth="150px">
                                                <WebServiceSettings Path="PremiumCommission.aspx" Method="GetPlanTypes">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 150px;">
                                                                <asp:Label ID="lblCode" runat="server" Text="Code">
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
                                                    </tr>
                                                </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td height="30px">
                                            <asp:ImageButton ID="ibSearchFeeTypes" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Fee Type" Width="18px" Height="18px" OnClientClick="return ibSearchFeeTypes_OnClientClick(this);" />
                                        </td>
                                        <td>
                                            <asp:Label ID="lblFeeType" runat="server" Text="Fee Type"></asp:Label>
                                        </td>
                                        <td colspan="3">
                                            <telerik:RadComboBox ID="rcbFeeType" runat="server" EmptyMessage="" Height="400px" OnClientBlur="rcbFeeType_OnClientBlur"
                                                OnClientSelectedIndexChanged="rcbFeeType_OnClientSelectedIndexChanged" EnableVirtualScrolling="true" MarkFirstMatch="true" 
                                                HighlightTemplatedItems="true" Width="150px" AppendDataBoundItems="true" TabIndex="7"
                                                OnClientKeyPressing="rcbPlanType_OnClientKeyPressing" Filter="StartsWith" EnableItemCaching="false"
                                                ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbFeeType_OnClientItemsRequesting"
                                                OnClientItemsRequested="rcbFeeType_OnClientItemsRequested" DropDownWidth="500px">
                                                <WebServiceSettings Path="PremiumCommission.aspx" Method="GetFeeTypes">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table style="table-layout: fixed;">
                                                        <tr>
                                                            <td align="left" style="width: 140px;">
                                                                <asp:Label ID="lblFeeCode" runat="server" Text="Code">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 210px;">
                                                                <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 200px;">
                                                                <asp:Label ID="lblCollectFlag" runat="server" Text="Collect Clm Rsv Flag">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                <table style="table-layout:fixed;">
                                                    <tr>
                                                        <td align="left" valign="top" style="width: 120px;">
                                                            #= Text #
                                                        </td>            
                                                        <td align="left" valign="top" style="width: 250px;">
                                                            #= Attributes.desc #
                                                        </td>
                                                        <td align="center" valign="top" style="width: 200px;">
                                                            #= Attributes.flag #
                                                        </td>                           
                                                    </tr>
                                                </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                            <table>
                                <tr>
                                    <td width="200px">
                                    </td>
                                    <td>
                                        <telerik:RadButton ID="rbGenReport" Text="Generate Report" runat="server" TabIndex="8" AutoPostBack="false"
                                            ValidationGroup="valEarned" OnClientClicking="rbGenReport_OnClientClicking" OnClientClicked="OnClientClicked" onkeydown="RestrictEnterKey">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvOnCashed" runat="server" Width="100%">
                            <fieldset style="width: 550px;">
                                <table>
                                    <tr>
                                        <td style="width: 12px;">
                                        </td>
                                        <td style="width: 255px;">
                                            <asp:Label ID="lblCommFor" runat="server" Text="Commission For"></asp:Label>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblExcTreaty" runat="server" Text="Exclude UNUM Treaty"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                        </td>
                                        <td>
                                            <telerik:RadComboBox ID="rcbPartyType" runat="server" DataSourceID="sdsPartyType"
                                                AllowCustomText="true" Width="150px" TabIndex="11" EmptyMessage="Select" DataTextField="DESCRIPTION"
                                                HighlightTemplatedItems="true" DataValueField="PTY_TYP_ID" AppendDataBoundItems="true"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                OnClientBlur="rcbPartyType_OnClientBlur">
                                                <HeaderTemplate>
                                                    <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <%# Eval("DESCRIPTION")%>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:SqlDataSource ID="sdsPartyType" ProviderName="System.Data.OracleClient" runat="server"
                                                SelectCommand="SELECT 
                                         pt.description
                                        ,pt.pty_typ_id
                                    FROM 
                                        party_types pt                                        
                                    WHERE
                                        pt.pty_typ_code IN ('AGN','BRO')
                                    ORDER BY
                                        pt.description
                                        "></asp:SqlDataSource>
                                        </td>
                                        <td>
                                            <asp:CheckBox ID="cbAdd" Text="ADD" runat="server" TabIndex="12" />&nbsp;&nbsp;&nbsp;
                                            <asp:CheckBox ID="cbLife" Text="LIFE" runat="server" TabIndex="13" />&nbsp;&nbsp;&nbsp;
                                            <asp:CheckBox ID="cbLtd" Text="LTD" runat="server" TabIndex="14" />&nbsp;&nbsp;&nbsp;
                                            <asp:CheckBox ID="cbStd" Text="STD" runat="server" TabIndex="15" />
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                            <table>
                                <tr>
                                    <td>
                                    </td>
                                    <td height="30px">
                                        <asp:Label ID="lblRecDateFrom" runat="server" Text="Received From"></asp:Label>
                                    </td>
                                    <td width="170px" align="left">
                                        <telerik:RadDatePicker ID="rdpRecFromDate" runat="server" CssClass="rsAdvDatePicker"
                                            MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                                            Width="100px">
                                            <DateInput ID="diRecFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="16">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblRecFromMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblRecDateTo" runat="server" Text="To"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadDatePicker ID="rdpRecDateTo" runat="server" CssClass="rsAdvDatePicker"
                                            MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                                            Width="100px">
                                            <DateInput ID="diRecDateTo" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="17">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblRecToMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                    </td>
                                    <td>
                                        <asp:RequiredFieldValidator ID="rfvRecFromDate" runat="server" ControlToValidate="rdpRecFromDate"
                                            ValidationGroup="valCashed" InitialValue="" ErrorMessage="Please Select From Date"
                                            ForeColor="Red" Display="Dynamic">
                                        </asp:RequiredFieldValidator>
                                    </td>
                                    <td>
                                    </td>
                                    <td>
                                        <asp:RequiredFieldValidator ID="rfvRecDateTo" runat="server" ControlToValidate="rdpRecDateTo"
                                            ValidationGroup="valCashed" InitialValue="" ErrorMessage="Please Select To Date"
                                            ForeColor="Red" Display="Dynamic">
                                        </asp:RequiredFieldValidator>
                                        <asp:CompareValidator ID="cvRecDateTo" runat="server" ControlToValidate="rdpRecDateTo"
                                            Type="Date" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="valCashed"
                                            ControlToCompare="rdpRecFromDate" ErrorMessage="To Date should be greater than or equal to From Date"></asp:CompareValidator>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:ImageButton ID="ibSearchCashParty" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                            ToolTip="Search Party" Width="18px" Height="18px" OnClientClick="return ibSearchParty_OnClientClick(this);" />
                                    </td>
                                    <td>
                                        <asp:Label ID="lblParty" runat="server" Text="Party"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadComboBox ID="rcbParty" runat="server" EmptyMessage="" ChangeTextOnKeyBoardNavigation="true"
                                            EnableVirtualScrolling="true" Width="150px" MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbParty_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="rcbParty_OnClientKeyPressing" AppendDataBoundItems="true"
                                            HighlightTemplatedItems="true" OnClientBlur="rcbParty_OnClientBlur" EnableLoadOnDemand="true"
                                            OnClientItemsRequesting="rcbParty_OnClientItemsRequesting" TabIndex="18" OnClientItemsRequested="rcbParty_OnClientItemsRequested"
                                            DropDownWidth="550px" Filter="StartsWith">
                                            <WebServiceSettings Path="PremiumCommission.aspx" Method="GetParties">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 80px;">
                                                            <asp:Label ID="lblPtyNum" runat="server" Text="Party Num">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 140px;">
                                                            <asp:Label ID="lblFirstName" runat="server" Text="First Name">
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
                                                               <td align="left" style="width: 140px;">
                                                                    #= Attributes.first_name #     
                                                               </td>
                                                               <td align="left" >
                                                                    #= Attributes.name #     
                                                               </td>                                               
                                                       </tr>
                                                 </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblPtyName" runat="server" Text="Name"></asp:Label>
                                    </td>
                                    <td style="width: 313px">
                                        <telerik:RadTextBox ID="rtbName" runat="server" Width="250px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:ImageButton ID="ibCashSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                            ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                                        <uc:ucsearchgroup id="ucCashSearchGroup" runat="server" />
                                    </td>
                                    <td height="30px">
                                        <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                    </td>
                                    <td width="160px" align="left">
                                        <uc:ucGroupForGrid ID="ucCashGroupForGrid" runat="server" />
                                    </td>
                                    <td>
                                        <asp:Label ID="lblGroupName" runat="server" Text="Group Name"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbCashGroupName" runat="server" Width="250px" onkeydown="PreventBackSpaceTemp(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                    </td>
                                    <td height="30px">
                                        <asp:Label ID="lblErndDateFrom" runat="server" Text="Earned From"></asp:Label>
                                    </td>
                                    <td width="170px" align="left">
                                        <telerik:RadDatePicker ID="rdpErndDateFrom" runat="server" CssClass="rsAdvDatePicker"
                                            MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                                            Width="100px">
                                            <DateInput ID="diErndDateFrom" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="20">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblErndToDate" runat="server" Text="To"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadDatePicker ID="rdpErndToDate" runat="server" CssClass="rsAdvDatePicker"
                                            MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                                            Width="100px">
                                            <DateInput ID="diErndToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="21">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="4">
                                    </td>
                                    <td>
                                        <asp:CompareValidator ID="cvErndToDate" runat="server" ControlToValidate="rdpErndToDate"
                                            Type="Date" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="valCashed"
                                            ControlToCompare="rdpErndDateFrom" ErrorMessage="Please check the Earned date Range"></asp:CompareValidator>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td style="width: 208px;">
                                    </td>
                                    <td>
                                        <telerik:RadButton ID="rbCashedGenRep" Text="Generate Report" runat="server" TabIndex="22" AutoPostBack="false"
                                            OnClientClicking="rbCashedGenRep_OnClientClicking" ValidationGroup="valCashed" OnClientClicked="OnClientClicked" >
                                        </telerik:RadButton>
                                         <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                        </telerik:RadButton>
                                        <asp:HiddenField ID="hfReportName" runat="server" />
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfEarnPtyId" Value="" runat="server" />
        <asp:HiddenField ID="hfCashPtyId" Value="" runat="server" />
        <asp:HiddenField ID="hfRepLocId" Value="" runat="server" />
        <asp:HiddenField ID="hfCashGrpID" Value="" runat="server" />
        <asp:HiddenField ID="hfEarnGrpID" Value="" runat="server" />
        <asp:HiddenField ID="hfPlnFeeID" Value="" runat="server" />
        <telerik:RadWindow ID="rwParties" runat="server" AutoSize="True" Behaviors="Close, Move"
            Modal="True" Title="Parties" VisibleStatusbar="false" KeepInScreenBounds="true">
            <ContentTemplate>
                <table id="tblFindParties" runat="server" width="100%" style="white-space: nowrap;
                    table-layout: fixed;">
                    <tr>
                        <td style="width: 75px;">
                        </td>
                        <td style="width: 70px;">
                            <asp:Label ID="lblPartyNum" runat="server" Text="Party Num"></asp:Label>
                        </td>
                        <td style="width: 120px;">
                            <telerik:RadTextBox ID="rtbPtyNum" runat="server" TabIndex="32" Width="100px">
                            </telerik:RadTextBox>
                        </td>
                        <td style="width: 70px;">
                            <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbFirstName" runat="server" TabIndex="33" Width="150px">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                        </td>
                    </tr>
                    <tr>
                        <td>
                        </td>
                        <td>
                            <asp:Label ID="lblPartName" runat="server" Text="Name"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbPtyName" runat="server" TabIndex="34" Width="100px">
                            </telerik:RadTextBox>
                        </td>
                        <td colspan="3">
                        </td>
                    </tr>
                    <tr align="center">
                        <td colspan="6">
                            <telerik:RadButton ID="rbFndParties" Text="Find Parties" runat="server" OnClientClicking="rbFndParties_OnClientClicking"
                                TabIndex="35">
                            </telerik:RadButton>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="6">
                            <telerik:RadGrid ID="rgParties" runat="server" AllowFilteringByColumn="false" AllowPaging="false"
                                AllowSorting="true" AutoGenerateColumns="false" GridLines="None" PageSize="1"
                                Width="600px" AllowMultiRowSelection="false">
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings ClientEvents-OnCommand="rgParties_OnCommand" ClientEvents-OnRowSelected="rgParties_OnRowSelected"
                                    ClientEvents-OnGridCreated="rgParties_OnGridCreated">
                                    <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                                </ClientSettings>
                                <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                                    TableLayout="Fixed" ClientDataKeyNames="pty_id" Width="580px">
                                    <NoRecordsTemplate>
                                        <center>
                                            No records to display.</center>
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                        </telerik:GridClientSelectColumn>
                                        <telerik:GridBoundColumn DataField="pty_num" FilterControlAltText="Filter pty_num column"
                                            HeaderText="Party Num" SortExpression="pty_num" UniqueName="pty_num">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="100px" />
                                            <ItemStyle HorizontalAlign="Left" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="first_name" FilterControlAltText="Filter first_name column"
                                            HeaderText="First Name" SortExpression="first_name" UniqueName="first_name">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="150px" />
                                            <ItemStyle HorizontalAlign="Left" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name column"
                                            HeaderText="Name" SortExpression="name" UniqueName="name">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" />
                                            <ItemStyle HorizontalAlign="Left" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                    <EditFormSettings>
                                        <EditColumn FilterControlAltText="Filter EditCommandColumn column">
                                        </EditColumn>
                                    </EditFormSettings>
                                </MasterTableView>
                                <HeaderContextMenu EnableImageSprites="true" CssClass="GridContextMenu GridContextMenu_Default">
                                </HeaderContextMenu>
                            </telerik:RadGrid>
                            <telerik:RadAjaxLoadingPanel ID="ralpParties" runat="server">
                            </telerik:RadAjaxLoadingPanel>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwFeeTypes" runat="server" AutoSize="True" Behaviors="Close, Move"
            Modal="True" Title="Fee Types" VisibleStatusbar="false" KeepInScreenBounds="true">
            <ContentTemplate>
                <table id="tblFindFeeTypes" runat="server" width="100%" style="white-space: nowrap;
                    table-layout: fixed;">
                    <tr>
                        <td style="width: 40px;">
                        </td>
                        <td style="width: 35px;">
                            <asp:Label ID="lblCode" runat="server" Text="Code"></asp:Label>
                        </td>
                        <td style="width: 130px;">
                            <telerik:RadTextBox ID="rtbCode" runat="server" TabIndex="31" Width="100px">
                            </telerik:RadTextBox>
                        </td>
                        <td style="width: 70px;">
                            <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                        </td>
                        <td style="width: 120px;">
                            <telerik:RadTextBox ID="rtbDesc" runat="server" TabIndex="32">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                        </td>
                    </tr>
                    <tr align="center">
                        <td colspan="6">
                            <telerik:RadButton ID="rbFndFeeTypes" Text="Find Plan Type" runat="server" OnClientClicking="rbFndFeeTypes_OnClientClicking"
                                TabIndex="33">
                            </telerik:RadButton>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="6">
                            <telerik:RadGrid ID="rgFeeTypes" runat="server" AllowFilteringByColumn="false" AllowPaging="false"
                                AllowSorting="true" AutoGenerateColumns="false" GridLines="None" PageSize="1"
                                Width="500px" AllowMultiRowSelection="false">
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings ClientEvents-OnCommand="rgFeeTypes_OnCommand" ClientEvents-OnRowSelected="rgFeeTypes_OnRowSelected"
                                    ClientEvents-OnGridCreated="rgFeeTypes_OnGridCreated">
                                    <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                                </ClientSettings>
                                <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                                    TableLayout="Fixed" ClientDataKeyNames="pln_fee_id" Width="480px">
                                    <NoRecordsTemplate>
                                        <center>
                                            No records to display.</center>
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                        </telerik:GridClientSelectColumn>
                                        <telerik:GridBoundColumn DataField="fee_code" FilterControlAltText="Filter fee_code column"
                                            HeaderText="Code" SortExpression="fee_code" UniqueName="fee_code">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="150px" />
                                            <ItemStyle HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="desc" FilterControlAltText="Filter desc column"
                                            HeaderText="Description" SortExpression="description" UniqueName="desc">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" />
                                            <ItemStyle HorizontalAlign="Left" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="clm_flag" FilterControlAltText="Filter desc column"
                                            HeaderText="Collect Clm Rsv Flag" SortExpression="collect_clm_rsv_flag" UniqueName="clm_flag">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" />
                                            <ItemStyle HorizontalAlign="Left" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                    <EditFormSettings>
                                        <EditColumn FilterControlAltText="Filter EditCommandColumn column">
                                        </EditColumn>
                                    </EditFormSettings>
                                </MasterTableView>
                                <HeaderContextMenu EnableImageSprites="true" CssClass="GridContextMenu GridContextMenu_Default">
                                </HeaderContextMenu>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </form>
</body>
</html>
