<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FlexChkRegister.aspx.vb"
    Inherits="Flex_FlexChkRegister" %>

<%@ Register Src="~/Tools/ucBankAccForGrid.ascx" TagName="ucBankAccForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucReportingLocation.ascx" TagName="ucReportingLocation"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmFlxChkReg" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmFlxRecepList" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpFlxChkReg" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramFlxChkReg" runat="server" ClientEvents-OnRequestStart="OnRequestStart">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tb1FlxChkReg">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tb1FlxChkReg" LoadingPanelID="ralpFlxChkReg" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbFlxChkReg" runat="server">
                <script language="javascript" type="text/javascript">

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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
                    function rcbBankAcc_OnClientSelectedIndexChanged(sender, args) {
                        var rcbFlxPlnNum = $find("<%= rcbFlxPlnNum.ClientID %>");
                    var rtbFlxChkBnkDesc = $find("<%= rtbFlxChkBnkDesc.ClientID %>");
                    if (sender.get_selectedItem() != null) {
                        rtbFlxChkBnkDesc.set_value(sender.get_selectedItem().get_attributes().getAttribute("Description"));
                    }
                    else {
                        rtbFlxChkBnkDesc.set_value("");
                    }

                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearSelection();
                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_items().clear();
                    $find("<%= rtbFlxChkGrpName.ClientID %>").set_value("");
                    document.getElementById("<%= hfFlxGrpID.ClientID %>").value = "";

                    $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").clearSelection();
                    $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").get_items().clear();
                    $find("<%= rtbFlxRepLoc.ClientID %>").set_value("");

                    document.getElementById("<%= hfFlxPlnTyp.ClientID %>").value = "";
                    $find("<%= rcbFlxChkPln.ClientID %>").clearSelection("");


                    rcbFlxPlnNum.clearSelection("");
                    rcbFlxPlnNum.get_items().clear();
                    rcbFlxPlnNum.clearItems();
                    $find("<%= rtbFlxChkPlnDesc.ClientID %>").set_value("");
                    $find("<%= rdpFlxChkFrmDate.ClientID %>").set_selectedDate("");
                    $find("<%= rdpFlxChkToDate.ClientID %>").set_selectedDate("");

                    $find("<%= rdpFlxChkClmDate.ClientID %>").set_selectedDate("");
                    $find("<%= rdpFlxChkClmTo.ClientID %>").set_selectedDate("");
                    $find("<%= rcbManualPayType.ClientID %>").clearSelection("");
                    $find("<%= rcbDebitPayType.ClientID %>").clearSelection("");
                    }

                    function rcbBankAcc_OnClientDropDownClosed(sender, args) {
                        var rcbFlxPlnNum = $find("<%= rcbFlxPlnNum.ClientID %>");
                    if (sender.get_value() == "") {
                        $find("<%= rtbFlxChkBnkDesc.ClientID %>").set_value("");
                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearSelection();
                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_items().clear();

                        $find("<%= rtbFlxChkGrpName.ClientID %>").set_value("");
                        document.getElementById("<%= hfFlxGrpID.ClientID %>").value = "";

                        $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").clearSelection();
                        $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").get_items().clear();
                        $find("<%= rtbFlxRepLoc.ClientID %>").set_value("");

                        document.getElementById("<%= hfFlxPlnTyp.ClientID %>").value = "";
                        $find("<%= rcbFlxChkPln.ClientID %>").clearSelection("");
                        rcbFlxPlnNum.clearSelection("");
                        rcbFlxPlnNum.get_items().clear();
                        rcbFlxPlnNum.clearItems();

                        $find("<%= rtbFlxChkPlnDesc.ClientID %>").set_value("");
                        $find("<%= rdpFlxChkFrmDate.ClientID %>").set_selectedDate("");
                        $find("<%= rdpFlxChkToDate.ClientID %>").set_selectedDate("");

                        $find("<%= rdpFlxChkClmDate.ClientID %>").set_selectedDate("");
                        $find("<%= rdpFlxChkClmTo.ClientID %>").set_selectedDate("");

                        $find("<%= rcbManualPayType.ClientID %>").clearSelection("");
                        $find("<%= rcbDebitPayType.ClientID %>").clearSelection("");
                        }
                    }

                    function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                        var rcbReportingLocation = $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                    var rcbFlxPlnNum = $find("<%= rcbFlxPlnNum.ClientID %>");
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbFlxChkGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfFlxGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                        document.getElementById("<%=ucReportingLocation.ClientID %>_hfGroupID").value = sender.get_value();

                        rcbReportingLocation.clearSelection();
                        rcbReportingLocation.get_items().clear();
                        $find("<%= rtbFlxRepLoc.ClientID %>").set_value("");

                        document.getElementById("<%= hfFlxPlnTyp.ClientID %>").value = "";
                        $find("<%= rcbFlxChkPln.ClientID %>").clearSelection("");

                        rcbFlxPlnNum.clearSelection("");
                        rcbFlxPlnNum.get_items().clear();
                        rcbFlxPlnNum.clearItems();
                        $find("<%= rtbFlxChkPlnDesc.ClientID %>").set_value("");
                        $find("<%= rdpFlxChkFrmDate.ClientID %>").set_selectedDate("");
                        $find("<%= rdpFlxChkToDate.ClientID %>").set_selectedDate("");

                        $find("<%= rdpFlxChkClmDate.ClientID %>").set_selectedDate("");
                        $find("<%= rdpFlxChkClmTo.ClientID %>").set_selectedDate("");

                        $find("<%= rcbManualPayType.ClientID %>").clearSelection("");
                        $find("<%= rcbDebitPayType.ClientID %>").clearSelection("");
                        }
                    }

                    function rcbGroup_DropDownClosed(sender, args) {
                        var rcbReportingLocation = $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                    var rcbFlxPlnNum = $find("<%= rcbFlxPlnNum.ClientID %>");

                    if (sender.get_value() == "") {
                        document.getElementById("<%=ucReportingLocation.ClientID %>_hfGroupID").value = "";
                        document.getElementById("<%= hfFlxGrpID.ClientID %>").value = "";
                        $find("<%= rtbFlxChkGrpName.ClientID %>").set_value("");

                        rcbReportingLocation.clearSelection();
                        rcbReportingLocation.get_items().clear();
                        $find("<%= rtbFlxRepLoc.ClientID %>").set_value("");

                        document.getElementById("<%= hfFlxPlnTyp.ClientID %>").value = "";
                        $find("<%= rcbFlxChkPln.ClientID %>").clearSelection("");

                        rcbFlxPlnNum.clearSelection("");
                        rcbFlxPlnNum.get_items().clear();
                        rcbFlxPlnNum.clearItems();
                        $find("<%= rtbFlxChkPlnDesc.ClientID %>").set_value("");
                        $find("<%= rdpFlxChkFrmDate.ClientID %>").set_selectedDate("");
                        $find("<%= rdpFlxChkToDate.ClientID %>").set_selectedDate("");

                        $find("<%= rdpFlxChkClmDate.ClientID %>").set_selectedDate("");
                        $find("<%= rdpFlxChkClmTo.ClientID %>").set_selectedDate("");

                        $find("<%= rcbManualPayType.ClientID %>").clearSelection("");
                        $find("<%= rcbDebitPayType.ClientID %>").clearSelection("");
                        }
                    }

                    function rcbReportingLocation_OnClientSelectedIndexChanged(sender, args) {
                        var rtbFlxRepLoc = $find("<%= rtbFlxRepLoc.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            rtbFlxRepLoc.set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        }
                        else {
                            rtbFlxRepLoc.set_value("");
                        }
                    }

                    function rcbFlxChkPln_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            document.getElementById("<%= hfFlxPlnTyp.ClientID %>").value = sender.get_value();
                        $find("<%= rcbFlxPlnNum.ClientID %>").get_items().clear();
                        $find("<%= rcbFlxPlnNum.ClientID %>").clearSelection("");
                        $find("<%= rtbFlxChkPlnDesc.ClientID %>").set_value("");
                        $find("<%= rdpFlxChkFrmDate.ClientID %>").set_selectedDate("");
                        $find("<%= rdpFlxChkToDate.ClientID %>").set_selectedDate("");

                        }
                    }

                    function rcbReportingLocation_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbFlxRepLoc.ClientID %>").set_value("");
                        }
                    }

                    function rcbFlxComboBox_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                                sender.commitChanges();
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

                    function cvFlxChkRegGroup_ClientValidationFunction(sender, args) {
                        var rcbGroup = $find(sender.id.replace("cvFlxChkRegGroup", "ucGroupForGrid_rcbGroup"));
                        if (rcbGroup.get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }

                    function rcbFlxPlnNum_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rcbFlxPlnNum.ClientID %>").clearSelection();
                        $find("<%= rtbFlxChkPlnDesc.ClientID %>").set_value("");
                            $find(sender.get_element().id.replace("rcbFlxPlnNum", "rdpFlxChkFrmDate")).set_selectedDate("");
                            $find(sender.get_element().id.replace("rcbFlxPlnNum", "rdpFlxChkToDate")).set_selectedDate("");
                        }
                    }

                    function rcbFlxChkPln_OnClientDropDownClosed(sender, args) {
                        var rcbFlxPlnNum = $find("<%= rcbFlxPlnNum.ClientID %>");
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfFlxPlnTyp.ClientID %>").value = "";
                        $find("<%= rcbFlxChkPln.ClientID %>").clearSelection("");
                        rcbFlxPlnNum.clearSelection("");
                        rcbFlxPlnNum.get_items().clear();
                        $find("<%= rtbFlxChkPlnDesc.ClientID %>").set_value("");
                        $find("<%= rdpFlxChkFrmDate.ClientID %>").set_selectedDate("");
                        $find("<%= rdpFlxChkToDate.ClientID %>").set_selectedDate("");
                        }
                    }

                    function rcbFlxPlnNum_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var ChkFrmDate = sender.get_selectedItem().get_attributes().getAttribute("effective_date");
                            $find(sender.get_id().replace("rcbFlxPlnNum", "rdpFlxChkFrmDate")).set_selectedDate(new Date(ChkFrmDate));
                            var ChkToDate = sender.get_selectedItem().get_attributes().getAttribute("termination_date");
                            $find(sender.get_id().replace("rcbFlxPlnNum", "rdpFlxChkToDate")).set_selectedDate(new Date(ChkToDate));
                            $find(sender.get_id().replace("rcbFlxPlnNum", "rtbFlxChkPlnDesc")).set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        }
                    }

                    function OnRequestStart(sender, args) {
                        if ((args.get_eventTarget().indexOf("rbPrintPDF") >= 0) || (args.get_eventTarget().indexOf("rbPrintExcel") >= 0))
                            args.set_enableAjax(false);
                        isAjax = true;
                    }

                    function rcbFlxPlnNum_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["grp_id"] = document.getElementById("<%= hfFlxGrpID.ClientID %>").value;
                        args.get_context()["pln_typ_id"] = $find("<%= rcbFlxChkPln.ClientID %>").get_value();
                    }

                    function rcbFlxPlnNum_OnClientItemsRequested(sender, args) {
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

                    function rbFormat_OnClientClicking(sender, args) {

                        if (!Page_ClientValidate("vgFlxChkRecepList")) {
                            args.set_cancel(true);
                        }

                        else {
                            var BankCode = $find("<%= ucBankAccForGrid.ClientID %>" + "_rcbBankAcc").get_value();
                            var GroupNum = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                            var Location = $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").get_value();
                            var PlanType = $find("<%= rcbFlxChkPln.ClientID %>").get_value();
                            var PlanNum = $find("<%= rcbFlxPlnNum.ClientID %>").get_value();
                            var P_CHK_FROM_DATE = ($find("<%= rdpFlxChkClmDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpFlxChkClmDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") : "";
                            var P_CHK_TO_DATE = ($find("<%= rdpFlxChkClmTo.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpFlxChkClmTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy") : "";
                            var P_PLN_START_DATE = ($find("<%= rdpFlxChkFrmDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpFlxChkFrmDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") : "";
                            var P_PLN_END_DATE = ($find("<%= rdpFlxChkToDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpFlxChkToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") : "";
                            var Manual = $find("<%= rcbManualPayType.ClientID %>").get_value();
                            var Debit = $find("<%= rcbDebitPayType.ClientID %>").get_value();
                            $find("<%=ralpFlxChkReg.ClientID%>").show("<%=tb1FlxChkReg.ClientID%>");
                            if (sender.get_id() == "rbPrintPDF") {
                                var trdxParamPdf = "+P_BNK_ACC_ID=" + BankCode + "+P_GRP_ID=" + GroupNum + "+P_CHK_FROM_DATE=" + P_CHK_FROM_DATE +
                                    "+P_CHK_TO_DATE=" + P_CHK_TO_DATE + "+P_PLN_TYP_ID=" + PlanType + "+P_PLN_ID=" + PlanNum +
                                    "+P_PLN_START_DATE=" + P_PLN_START_DATE + "+P_PLN_END_DATE=" + P_PLN_END_DATE +
                                    "+P_MANUAL_PAY_TYPE=" + Manual + "+P_DEBIT_PAY_TYPE=" + Debit + "+P_FOR_EXCEL=N" //common parameters

                                var rdfParamPdf = trdxParamPdf + "+P_REP_LOC_ID=" + Location + "+P_PTY_ID=" + "" + "P_MASK_SSN=N"
                                
                                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                                // If NewTechnology and rdf radio buttons are created
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                PageMethods.RunFlexCheckRegisterReport("pdf", trdxParamPdf, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                wsBackStage.GetReportFileName("flex_check_register", "PDF", rdfParamPdf, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                        }
                                    }
                                }
                                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        wsBackStage.GetReportFileName("flex_check_register", "PDF", rdfParamPdf, RunReportSuccess, RunReportFailure);
                                    }
                                    else {
                                        PageMethods.RunFlexCheckRegisterReport("pdf", trdxParamPdf, RunReportSuccess, RunReportFailure);
                                    }
                                }
                            }
                            if (sender.get_id() == "rbPrintExcel") {
                                var trdxParamXls = "+P_BNK_ACC_ID=" + BankCode + "+P_GRP_ID=" + GroupNum + "+P_CHK_FROM_DATE=" + P_CHK_FROM_DATE +
                                    "+P_CHK_TO_DATE=" + P_CHK_TO_DATE + "+P_PLN_TYP_ID=" + PlanType + "+P_PLN_ID=" + PlanNum +
                                    "+P_PLN_START_DATE=" + P_PLN_START_DATE + "+P_PLN_END_DATE=" + P_PLN_END_DATE +
                                    "+P_MANUAL_PAY_TYPE=" + Manual + "+P_DEBIT_PAY_TYPE=" + Debit + "+P_FOR_EXCEL=Y"

                                var rdfParamXls = trdxParamXls + "+P_REP_LOC_ID=" + Location + "+P_PTY_ID=" + "" + "P_MASK_SSN=N"                                
                                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                                // If NewTechnology and rdf radio buttons are created
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                PageMethods.RunFlexCheckRegisterReport("xlsx", trdxParamXls, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                wsBackStage.GetReportFileName("flex_check_register_xls", "DELIMITEDDATA_ONLY", rdfParamXls, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                        }
                                    }
                                }
                                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        wsBackStage.GetReportFileName("flex_check_register_xls", "DELIMITEDDATA_ONLY", rdfParamXls, RunReportSuccess, RunReportFailure);
                                    }
                                    else {
                                        PageMethods.RunFlexCheckRegisterReport("xlsx", trdxParamXls, RunReportSuccess, RunReportFailure);
                                    }
                                }
                            }
                        }
                    }

                    function RunReportSuccess(returnMsg) {
                        if (returnMsg.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[0]);
                    }
                    $find("<%= ralpFlxChkReg.ClientID %>").hide("<%= tb1FlxChkReg.ClientID %>");
                    }

                    function RunReportFailure(returnMsg) {
                        $find("<%= ralpFlxChkReg.ClientID %>").hide("<%= tb1FlxChkReg.ClientID %>");
                        alert(returnMsg.get_message());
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
            <table id="tb1FlxChkReg" runat="server" style="table-layout: fixed">
                <tr>
                    <td>
                        <table id="tblFlxReg" runat="server">
                            <tr>
                                <td>
                                    <table style="table-layout: fixed">
                                        <tr>
                                            <td valign="top" width="130px">
                                                <asp:Label ID="lblFlxChkBnkCde" runat="server" Text="Bank Code"></asp:Label>
                                            </td>
                                            <td>
                                                <UC:ucBankAccForGrid ID="ucBankAccForGrid" runat="server" />
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbFlxChkBnkDesc" runat="server" Width="250px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ReadOnly="true">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top">
                                                <asp:Label ID="lblFlxChkGrp" runat="server" Text="Group Number"></asp:Label>
                                            </td>
                                            <td>
                                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                                <asp:CustomValidator ID="cvFlxChkRegGroup" runat="server" ControlToValidate="rtbFlxChkGrpName"
                                                    Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select the Group "
                                                    ValidationGroup="vgFlxChkRecepList" ClientValidationFunction="cvFlxChkRegGroup_ClientValidationFunction"></asp:CustomValidator>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbFlxChkGrpName" runat="server" Width="250px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ReadOnly="true">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top">
                                                <asp:Label ID="lblFlxChkLoc" runat="server" Text="Location"></asp:Label>
                                            </td>
                                            <td>
                                                <UC:ucReportingLocation ID="ucReportingLocation" runat="server"></UC:ucReportingLocation>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbFlxRepLoc" runat="server" Width="250px" ReadOnly="true"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top">
                                                <asp:Label ID="lblFlxChkPln" runat="server" Text="Plan Type"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadComboBox ID="rcbFlxChkPln" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                    Filter="StartsWith" OnClientKeyPressing="rcbFlxComboBox_OnClientKeyPressing" EnableLoadOnDemand="true"
                                                    DataValueField="pln_typ_id" DataTextField="pln_typ_code" TabIndex="4" EmptyMessage="Select"
                                                    AutoPostBack="false" Width="130px" DataSourceID="sdsFlxPlan" OnClientSelectedIndexChanged="rcbFlxChkPln_OnClientSelectedIndexChanged"
                                                    OnClientDropDownClosed="rcbFlxChkPln_OnClientDropDownClosed">
                                                </telerik:RadComboBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top">
                                                <asp:Label ID="lblFlxChkPlnNum" runat="server" Text="Plan Number"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadComboBox ID="rcbFlxPlnNum" runat="server" MarkFirstMatch="true" OnClientKeyPressing="rcbFlxComboBox_OnClientKeyPressing"
                                                    Filter="StartsWith" OnClientDropDownClosed="rcbFlxPlnNum_OnClientDropDownClosed"
                                                    EnableLoadOnDemand="true" OnClientItemsRequesting="rcbFlxPlnNum_OnClientItemsRequesting"
                                                    OnClientItemsRequested="rcbFlxPlnNum_OnClientItemsRequested" TabIndex="5" HighlightTemplatedItems="true"
                                                    DropDownWidth="650px" AllowCustomText="true" Width="130px" AppendDataBoundItems="true"
                                                    DataTextField="pln_num" DataValueField="pln_id" OnClientSelectedIndexChanged="rcbFlxPlnNum_OnClientSelectedIndexChanged">
                                                    <WebServiceSettings Path="FlexChkRegister.aspx" Method="GetFlxPlnNum">
                                                    </WebServiceSettings>
                                                    <HeaderTemplate>
                                                        <table width="100%" style="table-layout: fixed">
                                                            <tr>
                                                                <td align="left" style="width: 100px;">
                                                                    <asp:Label ID="lblHdrPlnNum" runat="server" Text="Pln Num"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 150px;">
                                                                    <asp:Label ID="lblHdrEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 150px;">
                                                                    <asp:Label ID="lblHdrTermDate" runat="server" Text="Term Date"></asp:Label>
                                                                </td>
                                                                <td align="left">
                                                                    <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                           <td align="left" style="width: 100px;">
                                                             #= Attributes.pln_num #
                                                            </td>
                                                            <td align="left" style="width: 150px;">
                                                            #= Attributes.eff_date #
                                                            </td>
                                                            <td align="left" style="width: 150px;">
                                                            #= Attributes.term_date #
                                                            </td>
                                                            <td align="left">
                                                            #= Attributes.description #
                                                            </td>
                                                         </tr>
                                                    </table>
                                                    </ClientItemTemplate>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbFlxChkPlnDesc" runat="server" Width="250px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ReadOnly="true">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <asp:SqlDataSource ID="sdsFlxPlan" runat="server" ProviderName="System.Data.OracleClient"
                                            SelectCommand="SELECT 
	                                pln_typ_id
	                                ,pln_typ_code
                                FROM
	                                plan_types
                                WHERE 
	                                pln_typ_code in('FLEX', 'HRAPLUS')
                                ORDER BY
                                    pln_typ_code"></asp:SqlDataSource>
                                        <asp:SqlDataSource ID="sdsFlxPlnNum" runat="server" ProviderName="System.Data.OracleClient"></asp:SqlDataSource>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table style="table-layout: fixed">
                                        <tr>
                                            <td>
                                                <asp:Label ID="lblFlxChkFrmDate" runat="server" Text="Plan Start Date"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadDatePicker ID="rdpFlxChkFrmDate" runat="server" AutoPostBack="false"
                                                    Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                                    <DateInput ID="diFlxChkFrmDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="6"
                                                        DisplayDateFormat="MM-dd-yyyy">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </td>
                                            <td>
                                                <table style="table-layout: fixed">
                                                    <tr>
                                                        <td>
                                                            <asp:Label ID="lblFlxChkToDate" runat="server" Text="End"></asp:Label>
                                                        </td>
                                                        <td>
                                                            <telerik:RadDatePicker ID="rdpFlxChkToDate" runat="server" AutoPostBack="false" Width="100px"
                                                                DateInput-DateFormat="MM-dd-yyyy">
                                                                <DateInput ID="diFlxChkToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="7"
                                                                    DisplayDateFormat="MM-dd-yyyy">
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top" width="130px">
                                                <asp:Label ID="lblFlxChkClm" runat="server" Text="Claim paid From Date"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpFlxChkClmDate" runat="server" AutoPostBack="false"
                                                    MinDate="01-01-1900" Width="100px" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01/01/3000">
                                                    <DateInput ID="diFlxChkClmDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="8"
                                                        DisplayDateFormat="MM-dd-yyyy">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </td>
                                            <td>
                                                <table style="table-layout: fixed">
                                                    <tr>
                                                        <td valign="top" width="20px">
                                                            <asp:Label ID="lblFlxChkClmTo" runat="server" Text="To"></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadDatePicker ID="rdpFlxChkClmTo" runat="server" AutoPostBack="false" MinDate="01-01-1900"
                                                                Width="100px" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01/01/3000">
                                                                <DateInput ID="diFlxChkClmTo" runat="server" DateFormat="MM-dd-yyyy" TabIndex="9"
                                                                    DisplayDateFormat="MM-dd-yyyy">
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                            <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpFlxChkClmTo"
                                                                ForeColor="Red" Display="Dynamic" Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpFlxChkClmDate"
                                                                ErrorMessage="<br/>Invalid Date Range" ValidationGroup="vgFlxChkRecepList"></asp:CompareValidator>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top">
                                                <asp:Label ID="lblManuPayType" runat="server" Text="Manual Pay Type"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadComboBox ID="rcbManualPayType" runat="server" MarkFirstMatch="true" AppendDataBoundItems="true"
                                                    Filter="StartsWith" OnClientKeyPressing="rcbFlxComboBox_OnClientKeyPressing"
                                                    HighlightTemplatedItems="true" TabIndex="10" Width="130px" EmptyMessage="Select">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Value="" Text="" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="EDH" Value="EDH" />
                                                        <telerik:RadComboBoxItem runat="server" Text="CLIENT" Value="CLIENT" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top">
                                                <asp:Label ID="lblDebpayType" runat="server" Text="Debit Pay Type"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadComboBox ID="rcbDebitPayType" runat="server" MarkFirstMatch="true" AppendDataBoundItems="true"
                                                    Filter="StartsWith" OnClientKeyPressing="rcbFlxComboBox_OnClientKeyPressing"
                                                    HighlightTemplatedItems="true" TabIndex="11" Width="130px" EmptyMessage="Select">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Value="" Text="" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="EDH" Value="EDH" />
                                                        <telerik:RadComboBoxItem runat="server" Text="CLIENT" Value="CLIENT" />
                                                    </Items>
                                                </telerik:RadComboBox>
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
                        <asp:HiddenField ID="hfFlxGrpID" runat="server" />
                        <asp:HiddenField ID="hfFlxPlnTyp" runat="server" />
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td align="center">
                        <telerik:RadButton ID="rbPrintPDF" runat="server" Text="Print ( PDF )" ToolTip="Enter value Print(PDF)"
                            ValidationGroup="vgFlxChkRecepList" TabIndex="12" OnClientClicking="rbFormat_OnClientClicking">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbPrintExcel" runat="server" Text="Print ( Excel )" ToolTip="Enter value Print(Excel)"
                            ValidationGroup="vgFlxChkRecepList" TabIndex="13" OnClientClicking="rbFormat_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
        </div>
    </form>
</body>
</html>
