<%@ Page Language="VB" AutoEventWireup="false" CodeFile="IRSPayeeMaster.aspx.vb"
    Inherits="Claims_IRSPayeeMaster" %>

<%@ Register Src="~/Tools/ucIRSPayeeMaster.ascx" TagName="ucIRSPayee" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucIRSAssignedProvider.ascx" TagName="ucIRSAssignedProvider"
    TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmIRSPayee" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmIRSPayee" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpIRSPayee" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramIRSPayee" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpIRSPayee" />
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbIRSPayee" runat="server">
            <script type="text/javascript">

                var Mode = "";
                var currEditRow, name, firstName;
                var ptyID, assignSelectedItemFlag = "N";
                var AssignedProviderXML = "";
                var AlertFlag = "N";
                var compareFlag = "N";
                var Tin = "";
                var TinType = "SSN/TIN";
                var firstPayee = "";
                var secPayee = "";
                var addr = "";
                var ECSaddr = "";
                var city = "";
                var state = "";
                var Zip = "";
                var phoneNo = "";
                var accNo = "";
                var foreignCorp = "";
                var secNotice = true;
                var chk1099 = true;
                var W9verfied = "";
                var addrVerified = "";
                var IRSPayeesSuccessFlag = "N";
                function pageLoad() {
                    if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value == "") {
                        if ($telerik.findElement($find("<%= rgAssignedProvider.ClientID %>").get_element(), "lnkProvShowFilter").innerHTML == "Hide Filter") {
                            $telerik.findElement($find("<%= rgAssignedProvider.ClientID %>").get_element(), "lnkProvShowFilter").click();
                            BindEmptyAssignedProvider();
                        }

                        if ($telerik.findElement($find("<%= rgW9Attachment.ClientID %>").get_element(), "lnkShowHideFilter").innerHTML == "Hide Filter") {
                            $telerik.findElement($find("<%= rgW9Attachment.ClientID %>").get_element(), "lnkShowHideFilter").click();
                            BindEmptyW9Attachments();
                        }
                        $telerik.findElement(document, "ibAddPayee").style.display = 'none';
                        $telerik.findElement(document, "rbPayeeUpdate").style.display = 'none';
                        $telerik.findElement(document, "rbPayeeDelete").style.display = 'none';
                        document.getElementById("<%=cbIns1099.ClientID %>").checked = true;
                        document.getElementById("<%=cbInsNotice.ClientID %>").checked = true;
                    }
                    else {
                        $telerik.findElement(document, "rbPayeeUpdate").style.display = '';
                        $telerik.findElement(document, "rbPayeeCancel").style.display = '';
                        $telerik.findElement(document, "rbPayeeDelete").style.display = '';
                        $telerik.findElement(document, "rbPayeeInsert").style.display = 'none';
                    }
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                function EnterKeyRestriction(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }

                //----------------------------IRSPayee -Start-------------------------//

                function ibAddPayee_OnClientClick(sender) {
                    CompareValues();
                    if (compareFlag == "Y") {
                        compareFlag = "N";
                        return false;
                    }

                    if ($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAssignedProvider.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel the changes");
                        }

                        else {
                            document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value = "";
                            document.getElementById("<%= hfPayeeTin.ClientID %>").value = "";
                            BindEmptyIRSPayees();
                            BindEmptyAssignedProvider();
                            BindEmptyW9Attachments();
                        }
                    }
                    return false;
                }

                function BindEmptyIRSPayees() {
                    $find("<%= rtbTin.ClientID %>").set_value("");
                    $find("<%= rcbType.ClientID %>").set_value("");
                    $find("<%= rcbType.ClientID %>").set_text("SSN/TIN");
                    $find("<%= rtbFirstPayee.ClientID %>").set_value("");
                    $find("<%= rtbSecondPayee.ClientID %>").set_value("");
                    $find("<%= rtbAddress.ClientID %>").set_value("");
                    $find("<%= rtbEcsAdd.ClientID %>").set_value("");
                    $find("<%= rtbCity.ClientID %>").set_value("");
                    $find("<%= rtbState.ClientID %>").set_value("");
                    $find("<%= rtbZip.ClientID %>").set_value("");
                    $find("<%= rtbPhone.ClientID %>").set_value("");
                    $find("<%= rtbAccNum.ClientID %>").set_value("");
                    document.getElementById("<%= cbInsForeignCorp.ClientID %>").checked = false;
                    document.getElementById("<%= cbInsNotice.ClientID %>").checked = true;
                    document.getElementById("<%= cbIns1099.ClientID %>").checked = true;
                    document.getElementById("<%= cbInsw9.ClientID %>").checked = false;
                    document.getElementById("<%= cbInsaddverified.ClientID %>").checked = false;
                    $telerik.findElement(document, "ibAddPayee").style.display = '';
                    $telerik.findElement(document, "rbPayeeInsert").style.display = '';
                    $telerik.findElement(document, "rbPayeeCancel").style.display = '';
                    $telerik.findElement(document, "ibAddPayee").style.display = 'none';
                    $telerik.findElement(document, "rbPayeeUpdate").style.display = 'none';
                    $telerik.findElement(document, "rbPayeeDelete").style.display = 'none';
                    Tin = "";
                    TinType = "SSN/TIN";
                    firstPayee = "";
                    secPayee = "";
                    addr = "";
                    ECSaddr = "";
                    city = "";
                    state = "";
                    Zip = "";
                    phoneNo = "";
                    accNo = "";
                    foreignCorp = "";
                    secNotice = true;
                    chk1099 = true;
                    W9verfied = "";
                    addrVerified = "";
                }

                function SearchBtn_OnClientClicked(sender) {
                    CompareValues();
                    if (compareFlag == "Y") {
                        compareFlag = "N";
                        return false;
                    }
                    if ($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAssignedProvider.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel the changes");
                        }
                        else
                            ucIRSSearch();
                    }
                    else {
                        ucIRSSearch();
                    }

                    return false;
                }

                function CompareValues() {
                    if (($telerik.findControl(document, "rtbTin").get_value() != Tin) || (($telerik.findControl(document, "rcbType").get_text() != TinType)) ||
                ($find("<%=rtbFirstPayee.ClientID %>").get_value() != firstPayee) || ($find("<%=rtbSecondPayee.ClientID %>").get_value() != secPayee) ||
                ($find("<%=rtbAddress.ClientID %>").get_value() != addr) || ($find("<%=rtbEcsAdd.ClientID %>").get_value() != ECSaddr) ||
                ($find("<%=rtbCity.ClientID %>").get_value() != city) || ($find("<%=rtbState.ClientID %>").get_value() != state) ||
                ($find("<%=rtbZip.ClientID %>").get_value() != Zip) || ($find("<%=rtbPhone.ClientID %>").get_value() != phoneNo) ||
                ($find("<%=rtbAccNum.ClientID %>").get_value() != accNo) || (document.getElementById("<%=cbInsForeignCorp.ClientID %>").checked != foreignCorp) ||
                (document.getElementById("<%=cbInsNotice.ClientID %>").checked != secNotice) || (document.getElementById("<%=cbIns1099.ClientID %>").checked != chk1099) ||
                (document.getElementById("<%=cbInsw9.ClientId %>").checked != W9verfied) || (document.getElementById("<%=cbInsaddverified.ClientId %>").checked != addrVerified)) {
                        alert("Please save or cancel the changes");
                        compareFlag = "Y";
                        return false;
                    }
                }


                function rcbType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function ReturnSelectedPayee(IRSID, fid_ssn) {
                    document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value = IRSID;
                    document.getElementById("<%= hfPayeeTin.ClientID %>").value = fid_ssn;
                    BindIRSPayees();
                    return false;
                }

                function BindIRSPayees(sender, args) {
                    $find("<%= ralpIRSPayee.ClientID %>").show("<%= tblIRSPayee.ClientID %>");
                    PageMethods.IRSPayees(document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value, IRSPayeesSuccess, IRSPayeesFailure);
                    return false;
                }

                function IRSPayeesSuccess(result) {
                    if (result["ErrMsg"] == "SUCCESS") {
                        if (result["hfSelectedPayeeID"] == "") {
                            $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                            alert("No Records Found");
                            BindEmptyAssignedProvider();
                            BindEmptyW9Attachments();
                            return false;
                        }
                        document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value = result["irs_payee_id"];
                        $find("<%= rtbTin.ClientID %>").set_value(result["payee_tin"]);
                        Tin = result["payee_tin"];
                        if (result["tin_type"] == 1) {
                            $find("<%= rcbType.ClientID %>").set_text("EIN");
                            TinType = "EIN";
                        }
                        else if (result["tin_type"] == 2) {
                            $find("<%= rcbType.ClientID %>").set_text("SSN/TIN");
                            TinType = "SSN/TIN";
                        }
                        else if (result["tin_type"] == 3) {
                            $find("<%= rcbType.ClientID %>").set_text("N/A");
                            TinType = "N/A";
                        }

                        $find("<%= rtbFirstPayee.ClientID %>").set_value(result["first_payee_name"]);
                        firstPayee = result["first_payee_name"];
                        $find("<%= rtbSecondPayee.ClientID %>").set_value(result["second_payee_name"]);
                        secPayee = result["second_payee_name"];
                        $find("<%= rtbAddress.ClientID %>").set_value(result["address"]);
                        addr = result["address"];
                        $find("<%= rtbEcsAdd.ClientID %>").set_value(result["ecs_address"]);
                        ECSaddr = result["ecs_address"];
                        $find("<%= rtbCity.ClientID %>").set_value(result["city"]);
                        city = result["city"];
                        $find("<%= rtbState.ClientID %>").set_value(result["state"]);
                        state = result["state"]
                        $find("<%= rtbZip.ClientID %>").set_value(result["zip"]);
                        Zip = result["zip"];
                        $find("<%= rtbPhone.ClientID %>").set_value(result["phone"]);
                        phoneNo = result["phone"];
                        $find("<%= rtbAccNum.ClientID %>").set_value(result["account_number"]);
                        accNo = result["account_number"];
                        if (result["foreign_corp_flag"] == "Y") {
                            document.getElementById("<%= cbInsForeignCorp.ClientID %>").checked = true;
                            foreignCorp = true;
                        }
                        else {
                            document.getElementById("<%= cbInsForeignCorp.ClientID %>").checked = false;
                            foreignCorp = false;
                        }

                        if (result["second_tin_notice"] == "Y") {
                            document.getElementById("<%= cbInsNotice.ClientID %>").checked = true;
                            secNotice = true;
                        }
                        else {
                            document.getElementById("<%= cbInsNotice.ClientID %>").checked = false;
                            secNotice = false;
                        }
                        if (result["generate_flag"] == "Y") {
                            document.getElementById("<%= cbIns1099.ClientID %>").checked = true;
                            chk1099 = true;
                        }
                        else {
                            document.getElementById("<%= cbIns1099.ClientID %>").checked = false;
                            chk1099 = false;
                        }
                        if (result["w9_verified"] == "Y") {
                            document.getElementById("<%= cbInsw9.ClientID %>").checked = true;
                            W9verfied = true;
                        }
                        else {
                            document.getElementById("<%= cbInsw9.ClientID %>").checked = false;
                            W9verfied = false;
                        }
                        if (result["address_verified"] == "Y") {
                            document.getElementById("<%= cbInsaddverified.ClientID %>").checked = true;
                            addrVerified = true;
                        }
                        else {
                            document.getElementById("<%= cbInsaddverified.ClientID %>").checked = false;
                            addrVerified = false;
                        }
                        $telerik.findElement(document, "ibAddPayee").style.display = '';
                        $telerik.findElement(document, "rbPayeeInsert").style.display = 'none';
                        $telerik.findElement(document, "rbPayeeUpdate").style.display = '';
                        $telerik.findElement(document, "rbPayeeCancel").style.display = '';
                        $telerik.findElement(document, "rbPayeeDelete").style.display = '';
                        PageMethods.BindAssignedProvider(document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value,
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_filterExpressions().toList(),
                                                              BindAssignedProviderSuccess, BindAssignedProviderFailure);
                        IRSPayeesSuccessFlag = "Y";
                    }
                    else {
                        alert(result);
                        $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                        return false;
                    }
                    return false;
                }

                function BindAssignedProviderSuccess(AssignedProviderList) {
                    var rgAssignedProvider = $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView();
                    if (AssignedProviderList.length > 0) {
                        if (AssignedProviderList[0].ErrMsg == "SUCCESS") {
                            rgAssignedProvider.set_dataSource(AssignedProviderList);
                            rgAssignedProvider.dataBind();
                            rgAssignedProvider_OnGridCreated($find("<%= rgAssignedProvider.clientID %>"), '');
                            rgAssignedProvider.selectItem(rgAssignedProvider.get_dataItems()[0].get_element());
                        }
                        else {
                            $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                            alert(AssignedProviderList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyAssignedProvider();
                    }
                    if (IRSPayeesSuccessFlag == "Y") {
                        PageMethods.BindW9Attachments(document.getElementById("<%= hfPayeeTin.ClientID %>").value,
                            $find("<%= rgW9Attachment.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                            $find("<%= rgW9Attachment.ClientID %>").get_masterTableView().get_filterExpressions().toList(),
                            BindW9AttachmentsSuccess, BindW9FailureEvent);
                        IRSPayeesSuccessFlag = "N";
                        return false;
                    }
                        $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>"); 
                }

                function BindAssignedProviderFailure(result) {
                    $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                    alert(result.get_message());
                }

                function BindW9FailureEvent(result) {
                    $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                    alert(result.get_message());
                }

                function BindW9AttachmentsSuccess(W9AttachList) {
                    var rgW9Attachment = $find("<%= rgW9Attachment.ClientID %>").get_masterTableView();
                    if (W9AttachList.length > 0) {
                        if (W9AttachList[0].ErrMsg == "SUCCESS") {
                            AlertFlag = "Y";
                            rgW9Attachment.set_dataSource(W9AttachList);
                            rgW9Attachment.clearSelectedItems();
                            rgW9Attachment.dataBind();
                            rgW9Attachment_OnGridCreated($find("<%= rgW9Attachment.ClientID %>"), '');
                            if (rgW9Attachment.get_selectedItems().length == 0 || Mode == "DELETE")
                                rgW9Attachment.selectItem(rgW9Attachment.get_dataItems()[0].get_element());
                        }
                        else {
                            $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                            alert(W9AttachList[0].ErrMsg);
                        }
                    }
                    else {
                        $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                        BindEmptyW9Attachments();
                        return false;
                    }
                    $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                }

                function FailureEvent(result) {
                    $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                    alert(result.get_message());
                }

                function IRSPayeesFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                }

                function rbUpdate_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("ValidateIRSPayee")) {
                        args.set_cancel(true);
                    }
                    if ($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAssignedProvider.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value != "") {
                        $find("<%= ralpIRSPayee.ClientID %>").show("<%= tblIRSPayee.ClientID %>");
                        var irs_Payee_id;

                        Mode = "UPDATE";
                        irs_Payee_id = document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value;
                    }
                        ReturnValues(irs_Payee_id, Mode);
                        return false;
                }

                function rbPayeeSave_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("ValidateIRSPayee")) {
                        args.set_cancel(true);
                    }
                    else {
                        if ($find("<%= rgAssignedProvider.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else {
                            $find("<%= ralpIRSPayee.ClientID %>").show("<%= tblIRSPayee.ClientID %>");
                            var irs_Payee_id;
                            if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value == "") {
                                Mode = "INSERT";
                                irs_Payee_id = "";
                            }
                            ReturnValues(irs_Payee_id, Mode);
                            return false;
                        }
                    }
                }

                function ReturnValues(irs_Payee_id, Mode) {
                    irs_Payee_id = document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value;
                    var payee_tin = $find("<%= rtbTin.ClientID %>").get_value();
                    var tin_type = $find("<%= rcbType.ClientID %>").get_text();
                    if (tin_type == "EIN") {
                        tin_type = "1";
                    }
                    else if (tin_type == "SSN/TIN") {
                        tin_type = "2";
                    }
                    else {
                        tin_type = "3";
                    }
                    var first_payee_name = $find("<%= rtbFirstPayee.ClientID %>").get_value();
                    var second_payee_name = $find("<%= rtbSecondPayee.ClientID %>").get_value();
                    var address = $find("<%= rtbAddress.ClientID %>").get_value();
                    var ecs_address;
                    if ($find("<%= rtbEcsAdd.ClientID %>").get_value() != "") {
                        ecs_address = $find("<%= rtbEcsAdd.ClientID %>").get_value();
                    }
                    else {
                        ecs_address = $find("rtbEcsAdd").set_value("MANUALLY CREATED THIS PAYEE DETAILS");
                    }
                    var city = $find("<%= rtbCity.ClientID %>").get_value();
                    var state = $find("<%= rtbState.ClientID %>").get_value();
                    var zip = $find("<%= rtbZip.ClientID %>").get_value();
                    var phone = $find("<%= rtbPhone.ClientID %>").get_value();
                    var account_number = $find("<%= rtbAccNum.ClientID %>").get_value();
                    var foreign_corp_flag = ((document.getElementById("<%= cbInsForeignCorp.ClientID %>").checked == true) ? "Y" : "N");
                    var second_tin_notice = ((document.getElementById("<%= cbInsNotice.ClientID %>").checked == true) ? "Y" : "N");
                    var generate_flag = ((document.getElementById("<%= cbIns1099.ClientID %>").checked == true) ? "Y" : "N");
                    var w9_verified = ((document.getElementById("<%= cbInsw9.ClientID %>").checked == true) ? "Y" : "N");
                    var address_verified = ((document.getElementById("<%= cbInsaddverified.ClientID %>").checked == true) ? "Y" : "N");
                    var irs_year = 0;
                    if (Mode == "UPDATE") {
                        PageMethods.updateprint(irs_Payee_id, updateprintSuccess, FailureEvent);
                    }
                    if (Mode == "INSERT") {
                        InsUpdIRSPayees();
                    }
                    return false;
                }

                function InsUpdIRSPayees() {
                    var irs_Payee_id = document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value;
                    var payee_tin = $find("<%= rtbTin.ClientID %>").get_value();
                    var tin_type = $find("<%= rcbType.ClientID %>").get_text();
                    if (tin_type == "EIN") {
                        tin_type = "1";
                    }
                    else if (tin_type == "SSN/TIN") {
                        tin_type = "2";
                    }
                    else {
                        tin_type = "3";
                    }
                    var first_payee_name = $find("<%= rtbFirstPayee.ClientID %>").get_value();
                    var second_payee_name = $find("<%= rtbSecondPayee.ClientID %>").get_value();
                    var address = $find("<%= rtbAddress.ClientID %>").get_value();
                    var ecs_address;
                    if ($find("<%= rtbEcsAdd.ClientID %>").get_value() != "") {
                        ecs_address = $find("<%= rtbEcsAdd.ClientID %>").get_value();
                    }
                    else {
                        ecs_address = "MANUALLY CREATED THIS PAYEE DETAILS";
                    }
                    var city = $find("<%= rtbCity.ClientID %>").get_value();
                    var state = $find("<%= rtbState.ClientID %>").get_value();
                    var zip = $find("<%= rtbZip.ClientID %>").get_value();
                    var phone = $find("<%= rtbPhone.ClientID %>").get_value();
                    var account_number = $find("<%= rtbAccNum.ClientID %>").get_value();
                    var foreign_corp_flag = ((document.getElementById("<%= cbInsForeignCorp.ClientID %>").checked == true) ? "Y" : "N");
                    var second_tin_notice = ((document.getElementById("<%= cbInsNotice.ClientID %>").checked == true) ? "Y" : "N");
                    var generate_flag = ((document.getElementById("<%= cbIns1099.ClientID %>").checked == true) ? "Y" : "N");
                    var w9_verified = ((document.getElementById("<%= cbInsw9.ClientID %>").checked == true) ? "Y" : "N");
                    var address_verified = ((document.getElementById("<%= cbInsaddverified.ClientID %>").checked == true) ? "Y" : "N");
                    var irs_year = 0;
                    PageMethods.ManageIRSPayees(irs_Payee_id, Mode, payee_tin, tin_type, first_payee_name, second_payee_name, address, ecs_address,
                                                city, state, zip, phone, account_number, foreign_corp_flag, second_tin_notice, generate_flag,
                                                w9_verified, address_verified, irs_year, ManageIRSPayeesSuccess, FailureEvent);
                    return false;
                }

                function updateprintSuccess(result) {
                    if (result == "SUCCESS") {
                        InsUpdIRSPayees();
                        return false;
                    }
                    else {
                        $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                        alert(result);
                        BindIRSPayees();
                    }
                    return false;
                }

                function ManageIRSPayeesSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value = result.split("|")[1];
                        if (Mode == "DELETE") {
                            BindEmptyIRSPayees();
                            $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                            return false;
                        }
                        else {
                            $telerik.findElement(document, "rbPayeeUpdate").style.display = '';
                            $telerik.findElement(document, "rbPayeeCancel").style.display = '';
                            $telerik.findElement(document, "rbPayeeDelete").style.display = '';
                            $telerik.findElement(document, "rbPayeeInsert").style.display = 'none';

                        }
                        BindIRSPayees();
                    }
                    else if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                    return false;
                }

                function rbPayeeCancel_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value != "") {
                        if ($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAssignedProvider.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else {
                                BindIRSPayees();
                                return false;
                            }
                        }
                        else {
                            BindIRSPayees();
                            return false;
                        }
                    }
                    else {
                        BindEmptyIRSPayees();
                        return false;
                    }
                }



                function rbPayeeDelete_OnClientClicking(sender, args) {
                    var payee_tin = $find("<%= rtbTin.ClientID %>").get_value();
                    CompareValues();
                    if (compareFlag == "Y") {
                        compareFlag = "N";
                        return false;
                    }
                    if ($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAssignedProvider.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (confirm("Are you sure you want to delete the IRS payee for TIN - " + payee_tin + "?") == true) {
                        Mode = "DELETE";
                        $find("<%= ralpIRSPayee.ClientID %>").show("<%= tblIRSPayee.ClientID %>");
                        PageMethods.ManageIRSPayees(document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value, Mode, "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", ManageIRSPayeesSuccess, FailureEvent);
                    }
                    else {
                        args.set_cancel(true);
                    }
                }

                //------------------------IRSPayee -End------------------------------------//

                //------------------------AssignedProvider -Start--------------------------//

                function rgAssignedProvider_OnGridCreated(sender, args) {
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

                    var otherCtrlHt = 100;
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 0.15;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHeight > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgAssignedProvider.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgAssignedProvider.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decideHeight + "px";
                        $find("<%= rgAssignedProvider.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgAssignedProvider.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }

                function rgAssignedProvider_OnCommand(sender, args) {
                    args.set_cancel(true);
                    CompareValues();
                    if (compareFlag == "Y") {
                        compareFlag = "N";
                        return false;
                    }
                    if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value == "") {
                        alert("Please select/create a IRS Payee");
                        return false;
                    }
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        if ($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAssignedProvider.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel the changes.");
                                return false;
                            }
                        }
                        $find("<%= ralpIRSPayee.ClientID %>").show("<%= tblIRSPayee.ClientID %>");
                        $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().clearSelectedItems();
                        PageMethods.BindAssignedProvider(document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value,
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_filterExpressions().toList(),
                                                              BindAssignedProviderSuccess, BindAssignedProviderFailure);
                    }
                }

                function BindEmptyAssignedProvider() {
                    var rgAssignedProvider = $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView();
                    rgAssignedProvider.clearSelectedItems();
                    rgAssignedProvider.set_dataSource(new Array());
                    rgAssignedProvider.dataBind();
                    rgAssignedProvider_OnGridCreated($find("<%= rgAssignedProvider.ClientID %>"), '');
                }

                function AssignedProviderInsert_Click(sender) {
                    CompareValues();
                    if (compareFlag == "Y") {
                        compareFlag = "N";
                        return false;
                    }
                    if ($telerik.findElement($find("<%= rgAssignedProvider.ClientID %>").get_element(), "lnkProvShowFilter").innerHTML == "Hide Filter") {
                        alert("Please Hide Filter");
                        return false;
                    }
                    if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value == "") {
                        alert("Please select a IRS Payee or save if this is a new Payee");
                        return false;
                    }
                    document.getElementById("<%= hfprovid.ClientID %>").value = "";
                    $find("<%= rgAssignedProvider.ClientID %>").get_batchEditingManager().addNewRecord($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView());
                    return false;
                }

                function rgAssignedProvider_OnBatchEditOpening(sender, args) {
                    if (args.get_row().id.split("__")[1] >= 0) {
                        args.set_cancel(true);
                    }
                }

                function rgAssignedProvider_OnBatchEditOpened(sender, args) {
                    if (assignSelectedItemFlag == "Y") {
                        if (args.get_columnUniqueName() == "pty_id") {
                            $telerik.findControl(args.get_cell(), "rtbPtyID").set_value(ptyID);
                        }

                        if (args.get_columnUniqueName() == "parties_name") {
                            $telerik.findControl(args.get_cell(), "rtbPtyName").set_value(name);
                        }

                        if (args.get_columnUniqueName() == "first_name") {
                            $telerik.findControl(args.get_cell(), "rtbFirstName").set_value(firstName);
                        }
                    }

                    if (args.get_columnUniqueName() == "address") {
                        $telerik.findControl(args.get_cell(), "rtbAddress").set_value("100");
                        rgAssignedProvider_OnGridCreated($find("<%= rgAssignedProvider.ClientID %>"), '');
                        $telerik.findElement(document, "ImagFindAssignedProvider").focus();
                    }
                }

                function rgAssignedProvider_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "address") {
                        rgAssignedProvider_OnGridCreated($find("<%= rgAssignedProvider.ClientID %>"), '');
                    }
                }

                function rgAssignedProvider_OnRowDataBound(sender, args) {
                    if (args.get_item().findElement("DeleteCommand") != null) {
                        args.get_item().findElement("DeleteCommand").setAttribute("irs_pay_prov_id", args.get_dataItem()["irs_pay_prov_id"]);
                        args.get_item().findElement("DeleteCommand").setAttribute("parties_name", args.get_dataItem()["parties_name"]);
                        args.get_item().findElement("DeleteCommand").setAttribute("onclick", "javascript:return DeleteAssignedProvider(this);")
                    }
                }

                function lnkProvShowFilter_OnClientClick(sender, args) {
                    if ($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAssignedProvider.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel the changes.");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value == "") {
                            alert("Please select a IRS Payee or save if this is a new Payee");
                            return false;
                        }
                        CompareValues();
                        if (compareFlag == "Y") {
                            compareFlag = "N";
                            return false;
                        }
                        $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgAssignedProvider.ClientID %>").get_element(), "lnkProvClearFilter").style.display = "";
                        rgAssignedProvider_OnGridCreated($find("<%= rgAssignedProvider.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAssignedProvider.ClientID %>").get_element(), "lnkProvClearFilter").style.display = "none";
                        ClearFilterAssignedProvider();
                        rgAssignedProvider_OnGridCreated($find("<%= rgAssignedProvider.ClientID %>"), '');
                        if (AlertFlag == "Y") {
                            $find("<%= ralpIRSPayee.ClientID %>").show("<%= tblIRSPayee.ClientID %>");
                            PageMethods.BindAssignedProvider(document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value,
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_filterExpressions().toList(),
                                                              BindAssignedProviderSuccess, BindAssignedProviderFailure);
                        }
                    }
                    AlertFlag = "N";
                    return false;
                }

                function ClearFilterAssignedProvider(sender, args) {
                    var rgAssignedProvider = $find("<%= rgAssignedProvider.ClientID %>");
                    var filterRow = $telerik.$(rgAssignedProvider.get_element()).find(".rgFilterRow");
                    var name = $telerik.findElement(filterRow[0], "parties_name");
                    var first_name = $telerik.findElement(filterRow[0], "first_name");
                    var pty_id = $telerik.findElement(filterRow[0], "pty_id");
                    rgAssignedProvider.get_masterTableView().get_filterExpressions().clear();

                    if (name.value != "" || first_name.value != "" || pty_id.value != "") {
                        var rgAssignedProvider = $find("<%= rgAssignedProvider.CLientID %>").get_masterTableView();
                        $find("<%= ralpIRSPayee.ClientID %>").show("<%= tblIRSPayee.ClientID %>");
                        PageMethods.BindAssignedProvider(document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value,
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_filterExpressions().toList(),
                                                              BindAssignedProviderSuccess, BindAssignedProviderFailure);
                    }
                    name.value = "";
                    first_name.value = "";
                    pty_id.value = "";
                }

                function lnkProvClearFilter_OnClientClick(sender, args) {
                    ClearFilterAssignedProvider();
                    return false;
                }

                function imgRefresh_OnClientClick(sender) {
                    if ($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAssignedProvider.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel the changes.");
                            return false;
                        }
                    }
                    if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value != "") {
                        CompareValues();
                        if (compareFlag == "Y") {
                            compareFlag = "N";
                            return false;
                        }
                    }
                    if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value == "") {
                        alert("Please select the IRS Payee");
                        return false;
                    }
                    else {
                        $find("<%= ralpIRSPayee.ClientID %>").show("<%= tblIRSPayee.ClientID %>");
                        PageMethods.BindAssignedProvider(document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value,
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_filterExpressions().toList(),
                                                              BindAssignedProviderSuccess, BindAssignedProviderFailure);
                    }
                    return false;
                }

                function RebindGrid_onClientClick(sender) {
                    if ($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAssignedProvider.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value != "") {
                        CompareValues();
                        if (compareFlag == "Y") {
                            compareFlag = "N";
                            return false;
                        }
                    }
                    if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value == "") {
                        alert("Please select a IRS Payee or save if this is a new Payee");
                        return false;
                    }
                    else {
                        $find("<%= ralpIRSPayee.ClientID %>").show("<%= tblIRSPayee.ClientID %>");
                        DeleteNegativeIndexItem($find("<%= rgAssignedProvider.ClientID %>"));
                        PageMethods.BindAssignedProvider(document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value,
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_filterExpressions().toList(),
                                                              BindAssignedProviderSuccess, BindAssignedProviderFailure);
                    }

                    return false;
                }

                function FindAssignedProvider_OnClientClicked(sender) {
                    var rtbTin = $telerik.findControl(document, "rtbTin").get_value();
                    document.getElementById("<%= ucIRSAssignedProvider.ClientID %>" + "_hfSelectedTin").value = rtbTin;
                    currEditRow = $find("<%= rgAssignedProvider.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                    ucAssignedProviderSearch();
                    return false;
                }

                function ReturnSelectedProvider(count, ItemIndex) {
                    var grid = $find("ucIRSAssignedProvider_rwAssignedPayee_C_rgAssignedPayee");
                    var selectedRowCount = grid.get_masterTableView().get_selectedItems().length;
                    for (selectedItemIndex = 0; selectedItemIndex < selectedRowCount; selectedItemIndex++) {
                        ptyID = grid.get_masterTableView().get_selectedItems()[selectedItemIndex].get_cell("PTY_ID").innerHTML;
                        name = grid.get_masterTableView().get_selectedItems()[selectedItemIndex].getDataKeyValue("NAME");
                        firstName = grid.get_masterTableView().get_selectedItems()[selectedItemIndex].get_cell("FIRST_NAME").innerHTML;

                        if (currEditRow != "" && selectedItemIndex == 0) {
                            $find("<%= rgAssignedProvider.ClientID %>").get_batchEditingManager().openRowForEdit(currEditRow);
                            document.getElementById("<%= hfPtyId.ClientID %>").value = ptyID;
                            $telerik.findControl($find("rgAssignedProvider").get_batchEditingManager().get_currentlyEditedRow(), "rtbPtyName").set_value(name);
                            $telerik.findControl($find("rgAssignedProvider").get_batchEditingManager().get_currentlyEditedRow(), "rtbFirstName").set_value(firstName);
                            $telerik.findControl($find("rgAssignedProvider").get_batchEditingManager().get_currentlyEditedRow(), "rtbPtyID").set_value(ptyID);
                        }
                        else {
                            assignSelectedItemFlag = "Y";
                            $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().fireCommand("InitInsert", '');
                            assignSelectedItemFlag = "N";
                        }
                    }
                }

                function ibSaveChanges_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSelectedPayeeId.ClientID %>").value == "") {
                        alert("Please select a IRS Payee or save if this is a new Payee");
                        return false;
                    }
                    if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value != "") {
                        CompareValues();
                        if (compareFlag == "Y") {
                            compareFlag = "N";
                            return false;
                        }
                    }
                    $find("<%= ralpIRSPayee.ClientID %>").show("<%= tblIRSPayee.ClientID %>");
                    var rgAssignedProvider = $find("<%= rgAssignedProvider.ClientID %>");
                    var result;
                    var ptyIdList = new Array(), l_pty_id;
                    var dataItemCount = rgAssignedProvider.get_masterTableView().get_dataItems().length;
                    if (rgAssignedProvider.get_batchEditingManager().hasChanges(rgAssignedProvider.get_masterTableView()) == true) {
                        for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                            if (rgAssignedProvider.get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0) {
                                if ($telerik.findControl(rgAssignedProvider.get_masterTableView().getCellByColumnUniqueName(rgAssignedProvider.get_masterTableView().get_dataItems()[itemIndex], "pty_id"), "rtbPtyID") != null)
                                    l_pty_id = $telerik.findControl(rgAssignedProvider.get_masterTableView().getCellByColumnUniqueName(rgAssignedProvider.get_masterTableView().get_dataItems()[itemIndex], "pty_id"), "rtbPtyID").get_value();
                                else
                                    l_pty_id = rgAssignedProvider.get_masterTableView().getCellByColumnUniqueName(rgAssignedProvider.get_masterTableView().get_dataItems()[itemIndex], "pty_id").getElementsByTagName("div")[0].innerHTML;
                                ptyIdList.push(l_pty_id);
                            }
                            else
                                break;
                        }
                        ptyIdList.sort();  // sort the array.                        
                        var listCount = ptyIdList.length;
                        for (arrayIndex = 0; arrayIndex < listCount - 1; arrayIndex++) {
                            if (parseInt(ptyIdList[arrayIndex]) == parseInt(ptyIdList[arrayIndex + 1])) {       // Check for duplicate. 
                                $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                                alert("Row exists already with same IRS Payee Id,Party ID");
                                return false;
                            }
                        }
                        result = FormAssignedProviderXML();
                        PageMethods.InsAssignedProvider("<irs_pay>" + AssignedProviderXML + "</irs_pay>", AssignedProviderSuccess, AssignedProviderFailure);
                    }
                    else if (!rgAssignedProvider.get_batchEditingManager().hasChanges(rgAssignedProvider.get_masterTableView())) {
                        if (document.getElementById("<%= hfSelectedPayeeId.ClientID %>").value != "") {
                            $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                            alert("No changes to save");
                            return false;
                        }
                    }
                    return false;
                }

                function AssignedProviderSuccess(result) {
                    if (result == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgAssignedProvider.ClientID %>"));
                        DeleteNegativeIndexItem($find("<%= rgAssignedProvider.ClientID %>"));
                        PageMethods.BindAssignedProvider(document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value,
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_filterExpressions().toList(),
                                                              BindAssignedProviderSuccess, BindAssignedProviderFailure);
                    }
                    else {
                        $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                        alert(result);
                    }
                }

                function AssignedProviderFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                }

                function ibCancelChanges_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSelectedPayeeId.ClientID %>").value == "") {
                        alert("Please select a IRS Payee or save if this is a new Payee");
                        return false;
                    }

                    var rgAssignedProvider = $find("<%=rgAssignedProvider.ClientID %>");
                    var GridHasChanges = rgAssignedProvider.get_batchEditingManager().hasChanges(rgAssignedProvider.get_masterTableView());
                    if (GridHasChanges == true) {
                        if (confirm("There are unsaved changes.Are you sure you want to continue?") == false) {
                            return false;
                        }
                        else {
                            ClearBatchEditingChanges($find("<%= rgAssignedProvider.ClientID %>"));
                            DeleteNegativeIndexItem($find("<%= rgAssignedProvider.ClientID %>"));
                            $find("<%= ralpIRSPayee.ClientID %>").show("<%= tblIRSPayee.ClientID %>");
                            PageMethods.BindAssignedProvider(document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value,
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_filterExpressions().toList(),BindAssignedProviderSuccess, BindAssignedProviderFailure); 
                            return false;
                        }
                    }
                    else {
                        ClearBatchEditingChanges($find("<%= rgAssignedProvider.ClientID %>"));
                        DeleteNegativeIndexItem($find("<%= rgAssignedProvider.ClientID %>"));
                        $find("<%= ralpIRSPayee.ClientID %>").show("<%= tblIRSPayee.ClientID %>");
                       PageMethods.BindAssignedProvider(document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value,
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                                              $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_filterExpressions().toList(),BindAssignedProviderSuccess, BindAssignedProviderFailure);
                        return false;
                    }
                }

                function FormAssignedProviderXML() {
                    AssignedProviderXML = "";
                    var masterTableView = $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView();
                    var rgAssignedProvider = $find("<%= rgAssignedProvider.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (var ItemIndex = 0; ItemIndex < dataItemCount; ItemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[ItemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var irs_Payee_id, pty_id;
                            var irs_payee_id_cell, pty_id_cell;
                            irs_Payee_id = document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value
                            pty_id_cell = dataItem.get_cell("pty_id");
                            pty_id = rgAssignedProvider.get_batchEditingManager().getCellValue(pty_id_cell);
                            AppendAssignedProviderXML("", irs_Payee_id, pty_id, 'INSERT');
                        }
                        else
                            break;
                    }
                }

                function AppendAssignedProviderXML(irs_pay_prov_id, irs_Payee_id, pty_id, prov_mode) {
                    AssignedProviderXML = AssignedProviderXML + "<pay_rec><prov_mode>" + prov_mode + "</prov_mode>";
                    AssignedProviderXML = AssignedProviderXML + "<irs_pay_prov_id>" + irs_pay_prov_id + "</irs_pay_prov_id>";
                    AssignedProviderXML = AssignedProviderXML + "<irs_payee_id>" + irs_Payee_id + "</irs_payee_id>";
                    AssignedProviderXML = AssignedProviderXML + "<pty_id>" + pty_id + "</pty_id></pay_rec>";
                }

                function ClearBatchEditingChanges(sender) {
                    $find("<%= rlAssignedProvider.ClientID %>").get_items().clear();
                    AssignedProviderXML = "";
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                    sender.repaint();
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
                            else
                                break;
                        }
                    }
                }

                function DeleteAssignedProvider(sender) {
                    var irs_payee_id = document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value;
                    var parties_name = sender.getAttribute("parties_name");
                    var rgAssignedProvider = $find("<%= rgAssignedProvider.ClientID %>");
                    if (confirm("Are you sure you want to delete the Assigned Provider - " + parties_name + "?")) {
                        $find("<%= ralpIRSPayee.ClientID %>").show("<%= tblIRSPayee.ClientID %>");
                        var irs_pay_prov_id = sender.getAttribute("irs_pay_prov_id");
                        if (rgAssignedProvider.get_batchEditingManager().hasChanges(rgAssignedProvider.get_masterTableView()) == false) {
                            AssignedProviderXML = "";
                            AppendAssignedProviderXML(irs_pay_prov_id, '', '', 'DELETE');
                            PageMethods.InsAssignedProvider("<irs_pay>" + AssignedProviderXML + "</irs_pay>", AssignedProviderSuccess, AssignedProviderFailure)
                        }
                        else {
                            alert("Please save or cancel changes");
                        }
                    }
                    return false;
                }

                //------------------------AssignedProvider -End---------------------//

                //------------------------W9 Attachments -Start---------------------//

                function rgW9Attachment_OnGridCreated(sender, args) {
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
                    var decideHeight;
                    var otherCtrlHt = 100;
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 0.2;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 0 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";

                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgW9Attachment_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value != "") {
                        CompareValues();
                        if (compareFlag == "Y") {
                            compareFlag = "N";
                            return false;
                        }
                    }
                    var filterRow = $telerik.$($find("<%=rgW9Attachment.ClientID %>").get_element()).find(".rgFilterRow");
                    var creation_date = $telerik.findElement(filterRow[0], "creation_date");
                    if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value == "") {
                        alert("Please select/create a IRS Payee");
                    }
                    else if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        if ($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAssignedProvider.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel the changes.");
                                return false;
                            }
                        }
                        if (creation_date.value.indexOf("%") < 0 && creation_date.value.indexOf("-") < 0) {
                            if (creation_date.value.length >= 6) {
                                creation_date.value = creation_date.value.substring(0, 2) + "-" + creation_date.value.substring(2, 4) + "-" + creation_date.value.substring(4);
                            }
                        }
                        $find("<%= ralpIRSPayee.ClientID %>").show("<%= tblIRSPayee.ClientID %>");
                        PageMethods.BindW9Attachments(document.getElementById("<%= hfPayeeTin.ClientID %>").value,
                                                  $find("<%= rgW9Attachment.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                                  $find("<%= rgW9Attachment.ClientID %>").get_masterTableView().get_filterExpressions().toList(),
                                                  BindW9AttachmentsSuccess, BindW9FailureEvent);
                    }
                    return false;
                }

                function BindEmptyW9Attachments() {
                    var rgW9Attachment = $find("<%= rgW9Attachment.ClientID %>").get_masterTableView();
                    rgW9Attachment.clearSelectedItems();
                    rgW9Attachment.set_dataSource(new Array());
                    rgW9Attachment.dataBind();
                    rgW9Attachment_OnGridCreated($find("<%= rgW9Attachment.ClientID %>"), '');
                }

                function lnkShowHideFilter_OnClientClick(sender, args) {
                    if ($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAssignedProvider.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel the changes.");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value == "") {
                            alert("Please select /create a IRS Payee");
                            return false;
                        }
                        CompareValues();
                        if (compareFlag == "Y") {
                            compareFlag = "N";
                            return false;
                        }
                        $find("<%= rgW9Attachment.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgW9Attachment.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                        rgW9Attachment_OnGridCreated($find("<%= rgAssignedProvider.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgW9Attachment.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgW9Attachment.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                        clearFilterw9Attachments();
                    }
                    return false;
                }

                function clearFilterw9Attachments() {
                    var rgW9Attachment = $find("<%= rgW9Attachment.ClientID %>");
                    var filterRow = $telerik.$(rgW9Attachment.get_element()).find(".rgFilterRow");
                    var pty_id = $telerik.findElement(filterRow[0], "pty_id");
                    var description = $telerik.findElement(filterRow[0], "description");
                    var creation_date = $telerik.findElement(filterRow[0], "creation_date");

                    rgW9Attachment.get_masterTableView().get_filterExpressions().clear();

                    if (pty_id.value != "" || description.value != "" || creation_date.value != "") {
                        $find("<%= ralpIRSPayee.ClientID %>").show("<%= tblIRSPayee.ClientID %>");
                        PageMethods.BindW9Attachments(document.getElementById("<%= hfPayeeTin.ClientID %>").value,
                                                  $find("<%= rgW9Attachment.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                                  $find("<%= rgW9Attachment.ClientID %>").get_masterTableView().get_filterExpressions().toList(),
                                                  BindW9AttachmentsSuccess, BindW9FailureEvent);
                    }
                    pty_id.value = "";
                    description.value = "";
                    creation_date.value = "";
                }

                function lnkClearFilter_OnClientClick(sender, args) {
                    clearFilterw9Attachments();
                    return false;
                }

                function ImgAssignedProvAttachButton_Click(sender, args) {
                    if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value != "") {
                        CompareValues();
                        if (compareFlag == "Y") {
                            compareFlag = "N";
                            return false;
                        }
                    }
                    if ($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAssignedProvider.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (document.getElementById("<%= hfSelectedPayeeId.ClientID %>").value == "" || $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a Provider record");
                        return false;
                    }
                    else {
                        if ($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            document.getElementById("<%= ucClientAttachments.ClientID %>_hfCurrentContextAttchmtId").value = "PTY_ID";
                            document.getElementById("<%= ucClientAttachments.ClientID %>_hfPtyId").value = $find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pty_id");
                            document.getElementById("<%= ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                            $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                            GetBindAttachments();
                            return false;
                        }
                    }
                }

                function ucAttachmentClose() {
                    BindIRSPayees();
                }
                function ibVwAttachment_OnClientClick(sender) {
                    if (document.getElementById("<%= hfSelectedPayeeID.ClientID %>").value != "") {
                        CompareValues();
                        if (compareFlag == "Y") {
                            compareFlag = "N";
                        }
                        else if ($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAssignedProvider.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAssignedProvider.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel the changes");
                            }
                            else {
                                $find("<%= ralpIRSPayee.ClientID %>").show("<%= tblIRSPayee.ClientID %>")
                                var rgW9Attachment = $find("<%= rgW9Attachment.ClientID %>");
                                rgW9Attachment.clearSelectedItems();
                                rgW9Attachment.get_masterTableView().selectItem(sender.parentNode.parentNode.rowIndex - 1);
                                var att_id = rgW9Attachment.get_selectedItems()[0].getDataKeyValue("att_id");
                                wsClaims.GetAttachmentImage(att_id, GetAttachmentImageSuccess, GetAttachmentImageFailure);
                            }
                        }
                    }
                    return false;
                }

                function GetAttachmentImageSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= ucClientAttachments.ClientID %>_hfViewAttId").value = retval.split("|")[1];
                        document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_btnViewAttach").click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                    }
                    $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                }

                function GetAttachmentImageFailure(retval) {
                    $find("<%= ralpIRSPayee.ClientID %>").hide("<%= tblIRSPayee.ClientID %>");
                    alert(retval.get_message());
                }



                //------------------------W9 Attachments -Start---------------------//

            </script>
        </telerik:RadScriptBlock>
        <table id="tblIRSPayee" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table runat="server" width="100%" cellpadding="2">
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" style="width: 30px; white-space: nowrap">
                                            <asp:ImageButton ID="FindButton" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Payee" OnClientClick="return SearchBtn_OnClientClicked(this);" />&nbsp;
                                        </td>
                                        <td valign="top" style="width: 100px; white-space: nowrap">
                                            <asp:Label ID="lblTIN" runat="server" Text="TIN : ">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" style="width: 340px; white-space: nowrap">
                                            <telerik:RadTextBox ID="rtbTin" runat="server" MaxLength="9" ClientEvents-OnKeyPress="EnterKeyRestriction"
                                                Width="160px" TabIndex="1">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManTIN" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvTIN" runat="server" ControlToValidate="rtbTin"
                                                ForeColor="Red" ValidationGroup="ValidateIRSPayee" ErrorMessage="Please enter TIN"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" style="width: 128px">
                                            <asp:Label ID="lblTinType" runat="server" Text="TIN Type :">                                                     
                                            </asp:Label>
                                        </td>
                                        <td valign="top" style="width: 170px">
                                            <telerik:RadComboBox ID="rcbType" runat="server" AutoPostBack="false" Filter="StartsWith"
                                                MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" TabIndex="2" OnClientKeyPressing="rcbType_OnClientKeyPressing"
                                                Width="150px" HighlightTemplatedItems="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="EIN" Value="1" />
                                                    <telerik:RadComboBoxItem Text="SSN/TIN" Value="2" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="N/A" Value="3" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblManTinType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvType" runat="server" ControlToValidate="rcbType"
                                                ForeColor="Red" InitialValue="Select" ValidationGroup="ValidateIRSPayee" ErrorMessage="Please select Tin Type"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" style="width: 30px; white-space: nowrap">
                                            <asp:ImageButton ID="ibAddPayee" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add New IRS Payees" OnClientClick="return ibAddPayee_OnClientClick(this);" />
                                        </td>
                                        <td style="width: 100px" valign="top">
                                            <asp:Label ID="lblFirstPayee" runat="server" Text="First Payee<br/>Name : ">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 550px;" valign="top">
                                            <telerik:RadTextBox ID="rtbFirstPayee" runat="server" TabIndex="3" Style="text-transform: uppercase"
                                                Width="480px" MaxLength="40" ClientEvents-OnKeyPress="EnterKeyRestriction">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManFirst" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvFirst" runat="server" ControlToValidate="rtbFirstPayee"
                                                ValidationGroup="ValidateIRSPayee" ErrorMessage="Please enter First Payee Name"
                                                ForeColor="Red" Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <table>
                                    <tr>
                                        <td style="width: 30px">
                                        </td>
                                        <td style="width: 100px;" valign="top">
                                            <asp:Label ID="lblSecondPayee" runat="server" Text="Second Payee<br>Name : ">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 520px;" valign="top">
                                            <telerik:RadTextBox ID="rtbSecondPayee" runat="server" TabIndex="4" Width="480px"
                                                MaxLength="40" ClientEvents-OnKeyPress="EnterKeyRestriction" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td style="width: 30px">
                                        </td>
                                        <td style="width: 100px" valign="top">
                                            <asp:Label ID="lblAddress" runat="server" Text="Address : ">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 340px" valign="top">
                                            <telerik:RadTextBox ID="rtbAddress" runat="server" TabIndex="5" Style="text-transform: uppercase"
                                                Width="240px" MaxLength="40" ClientEvents-OnKeyPress="EnterKeyRestriction">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManAdd" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvAdd" runat="server" ControlToValidate="rtbAddress"
                                                ForeColor="Red" ValidationGroup="ValidateIRSPayee" ErrorMessage="Please enter Address"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td style="width: 125px" valign="top">
                                            <asp:Label ID="lblEcsAdd" runat="server" Text="ECS Address : ">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 80px" valign="top">
                                            <telerik:RadTextBox ID="rtbEcsAdd" runat="server" Width="350px" MaxLength="40" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="EnterKeyRestriction">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td style="width: 30px">
                                        </td>
                                        <td style="width: 100px" valign="top">
                                            <asp:Label ID="lblCity" runat="server" Text="City :">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 150px" valign="top">
                                            <telerik:RadTextBox ID="rtbCity" runat="server" Width="140px" TabIndex="6" MaxLength="40"
                                                ClientEvents-OnKeyPress="EnterKeyRestriction" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManCity" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvCity" runat="server" ControlToValidate="rtbCity"
                                                ForeColor="Red" ValidationGroup="ValidateIRSPayee" ErrorMessage="Please enter City"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td style="width: 40px" valign="top">
                                            <asp:Label ID="lblState" runat="server" Text="State : ">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 143px" valign="top">
                                            <telerik:RadTextBox ID="rtbState" runat="server" Width="40px" TabIndex="7" MaxLength="2"
                                                ClientEvents-OnKeyPress="EnterKeyRestriction" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManState" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvState" runat="server" ControlToValidate="rtbState"
                                                ForeColor="Red" ValidationGroup="ValidateIRSPayee" ErrorMessage="Please enter State"
                                                Display="Dynamic" wrap="false"></asp:RequiredFieldValidator>
                                        </td>
                                        <td style="width: 125px" valign="top">
                                            <asp:Label ID="lblZip" runat="server" Text="Zip : ">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 170px" valign="top">
                                            <telerik:RadTextBox ID="rtbZip" runat="server" Width="160px" TabIndex="8" MaxLength="9"
                                                ClientEvents-OnKeyPress="EnterKeyRestriction" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManZip" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvZip" runat="server" ControlToValidate="rtbZip"
                                                ForeColor="Red" ValidationGroup="ValidateIRSPayee" ErrorMessage="Please enter Zip"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td style="width: 30px">
                                        </td>
                                        <td style="width: 100px" valign="top">
                                            <asp:Label ID="lblPhone" runat="server" Text="Phone : ">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 340px" valign="top">
                                            <telerik:RadTextBox ID="rtbPhone" runat="server" Width="160px" TabIndex="9" MaxLength="15"
                                                ClientEvents-OnKeyPress="EnterKeyRestriction" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 125px" valign="top" colspan="3">
                                            <asp:Label ID="lblAccNum" runat="server" Text="Account Number : ">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 170px" valign="top">
                                            <telerik:RadTextBox ID="rtbAccNum" runat="server" TabIndex="10" Width="160px" MaxLength="20"
                                                ClientEvents-OnKeyPress="EnterKeyRestriction" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td style="width: 30px;">
                                        </td>
                                        <td style="width: 30px;" valign="top">
                                            <asp:CheckBox ID="cbInsForeignCorp" runat="server" TabIndex="11"></asp:CheckBox>
                                        </td>
                                        <td style="width: 90px" valign="top">
                                            <asp:Label ID="lblforeigncorp" runat="server" Text="Foreign Corp?">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 30px" valign="top">
                                            <asp:CheckBox ID="cbInsNotice" runat="server" TabIndex="12"></asp:CheckBox>
                                        </td>
                                        <td style="width: 80px" valign="top">
                                            <asp:Label ID="lblsecondnotice" runat="server" Text="2nd Notice?">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 30px;" valign="top">
                                            <asp:CheckBox ID="cbIns1099" runat="server" TabIndex="13"></asp:CheckBox>
                                        </td>
                                        <td style="width: 50px" valign="top">
                                            <asp:Label ID="lbl1099" runat="server" Text="1099?">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 30px" valign="top">
                                            <asp:CheckBox ID="cbInsw9" runat="server" TabIndex="14"></asp:CheckBox>
                                        </td>
                                        <td style="width: 80px" valign="top">
                                            <asp:Label ID="lblW9Verified" runat="server" Text="W9 Verified?">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 30px;" valign="top">
                                            <asp:CheckBox ID="cbInsaddverified" runat="server" TabIndex="15"></asp:CheckBox>
                                        </td>
                                        <td style="width: 100px" valign="top">
                                            <asp:Label ID="lblAddVerified" runat="server" Text="Address Verified?">
                                            </asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td width="100%" style="padding-left: 300px" align="center" colspan="2">
                                            <telerik:RadButton ID="rbPayeeInsert" runat="server" Text="Save" AutoPostBack="false"
                                                ToolTip="Save" ValidationGroup="ValidateIRSPayee" OnClientClicking="rbPayeeSave_OnClientClicking"
                                                TabIndex="16">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbPayeeUpdate" runat="server" Text="Update" CommandName="Update"
                                                AutoPostBack="false" TabIndex="17" ToolTip="Update" ValidationGroup="ValidateIRSPayee"
                                                OnClientClicking="rbUpdate_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbPayeeCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                AutoPostBack="false" OnClientClicking="rbPayeeCancel_OnClientClicking" ToolTip="Cancel"
                                                TabIndex="18">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbPayeeDelete" runat="server" Text="Delete" CommandName="Delete"
                                                AutoPostBack="false" TabIndex="19" OnClientClicking="rbPayeeDelete_OnClientClicking"
                                                ToolTip="Delete">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <uc:ucIRSPayee ID="ucIRSPayee" runat="server" />
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <table runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgAssignedProvider" runat="server" AutoGenerateColumns="false"
                                                GroupPanelPosition="top" GridLines="None" Width="100%" AllowSorting="true" AllowFilteringByColumn="true">
                                                <ValidationSettings ValidationGroup="ValAssignedProvider" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgAssignedProvider_OnGridCreated" OnCommand="rgAssignedProvider_OnCommand"
                                                        OnBatchEditClosed="rgAssignedProvider_OnBatchEditClosed" OnBatchEditOpening="rgAssignedProvider_OnBatchEditOpening"
                                                        OnBatchEditOpened="rgAssignedProvider_OnBatchEditOpened" OnRowDataBound="rgAssignedProvider_OnRowDataBound" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="irs_pay_prov_id,pty_id,irs_payee_id,parties_name"
                                                    AllowMultiColumnSorting="true" CommandItemDisplay="Top" EditMode="Batch" Width="100%">
                                                    <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                                    <CommandItemTemplate>
                                                        <table id="Table3" width="100%" runat="server">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        Visible="true" ToolTip="Add Assigned Provider" CommandName="InitInsert" OnClientClick="return AssignedProviderInsert_Click(this);" />
                                                                </td>
                                                                <td style="width: 70px; white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkAddNewReocrd" runat="server" CommandName="InitInsert" Text="Add Assigned Provider"
                                                                        OnClientClick="return AssignedProviderInsert_Click(this);" SkinID="NoBold" Visible="true"></asp:LinkButton>
                                                                </td>
                                                                <td style="white-space: nowrap; width: 20px" align="left">
                                                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                                        ToolTip="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                                                </td>
                                                                <td style="width: 75px; white-space: nowrap;" align="left">
                                                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td style="white-space: nowrap; width: 20px" align="left">
                                                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                        ToolTip="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                                                </td>
                                                                <td align="left" style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 70px; white-space: nowrap;" align="right">
                                                                    <asp:LinkButton ID="lnkProvClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkProvClearFilter_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="width: 63px; white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkProvShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkProvShowFilter_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="28px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        OnClientClick="return RebindGrid_onClientClick(this)" Width="18px" Height="18px"
                                                                        ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridTemplateColumn DataField="parties_name" HeaderText="Name" UniqueName="parties_name"
                                                            FilterControlAltText="Filter parties_name column" SortExpression="parties_name"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="65%" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbPtyName" runat="server" ReadOnly="true" Width="300px"
                                                                    ClientEvents-OnKeyPress="EnterKeyRestriction" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= parties_name #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="170px" />
                                                            <ItemStyle Wrap="false" VerticalAlign="Top" HorizontalAlign="Left" Width="170px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="first_name" HeaderText="First Name" UniqueName="first_name"
                                                            FilterControlAltText="Filter first_name column" FilterControlWidth="75%" SortExpression="first_name"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbFirstName" runat="server" ReadOnly="true" Width="190px"
                                                                    ClientEvents-OnKeyPress="EnterKeyRestriction" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= first_name #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="110px" />
                                                            <ItemStyle Wrap="false" VerticalAlign="Top" HorizontalAlign="Left" Width="110px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="pty_id" HeaderText="Party ID" UniqueName="pty_id"
                                                            CurrentFilterFunction="StartsWith" SortExpression="pty_id" FilterControlAltText="Filter pty_id column"
                                                            FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                                            <InsertItemTemplate>
                                                                <table>
                                                                    <tr style="white-space: nowrap; height: 10px">
                                                                        <td>
                                                                            <telerik:RadTextBox ID="rtbPtyID" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                Width="70%">
                                                                            </telerik:RadTextBox>
                                                                            <asp:ImageButton ID="ImagFindAssignedProvider" runat="server" Height="18px" Width="18px"
                                                                                Style="vertical-align: middle;" ImageUrl="~/Picture/FindImage.jpg" ToolTip="Search Provider"
                                                                                OnClientClick="return FindAssignedProvider_OnClientClicked(this)" />
                                                                            <asp:Label ID="lblManPartyID" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                            </br>
                                                                            <asp:RequiredFieldValidator ID="rfvPartyID" runat="server" ControlToValidate="rtbPtyID"
                                                                                ErrorMessage="Please select Party ID" ForeColor="Red" ValidationGroup="ValAssignedProvider"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </InsertItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= pty_id #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="100px" />
                                                            <ItemStyle Wrap="false" VerticalAlign="Top" HorizontalAlign="Left" Width="100px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="address" HeaderText="Address" UniqueName="address"
                                                            AllowFiltering="false">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbAddress" runat="server" ReadOnly="true" Width="340px"
                                                                    ClientEvents-OnKeyPress="EnterKeyRestriction" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= address #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Wrap="false" Font-Bold="true" Width="230px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                            <ItemStyle VerticalAlign="Top" Width="230px" HorizontalAlign="left" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommand">
                                                            <HeaderStyle Width="30px" Wrap="False" HorizontalAlign="Center" VerticalAlign="Top"
                                                                Font-Bold="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false"
                                                                Font-Bold="true" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <telerik:RadListBox ID="rlAssignedProvider" runat="server" Style="display: none">
                                            </telerik:RadListBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <uc:ucIRSAssignedProvider ID="ucIRSAssignedProvider" runat="server" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <tr>
                                    <td>
                                        <table id="tblw9Attachment" runat="server" style="table-layout: fixed" width="100%">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgW9Attachment" runat="server" AutoGenerateColumns="False" AllowPaging="false"
                                                        GridLines="None" AllowFilteringByColumn="true" Width="900px" AllowSorting="true">
                                                        <ClientSettings Selecting-AllowRowSelect="true">
                                                            <ClientEvents OnGridCreated="rgW9Attachment_OnGridCreated" OnCommand="rgW9Attachment_OnCommand" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <GroupingSettings CaseSensitive="false" />
                                                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                            ClientDataKeyNames="att_id" AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                                            <CommandItemTemplate>
                                                                <table width="100%">
                                                                    <tr>
                                                                        <td style="white-space: nowrap; width: 12%">
                                                                            <asp:Label ID="lblViewW9Attachment" runat="server" Text="W9 Attachments" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td>
                                                                            <asp:ImageButton ID="ImgAssignedProvAttachButton" runat="server" ToolTip="Attachments"
                                                                                ImageUrl="~/Picture/paper_clip.png" CommandName="AssignedProvAttachment" Width="18px"
                                                                                OnClientClick="return ImgAssignedProvAttachButton_Click(this);" Height="18px" />
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                Visible="true" OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="70px" style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                                OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap;" width="35px">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                OnClientClick="return imgRefresh_OnClientClick(this);" Width="18px" Height="18px"
                                                                                ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <NoRecordsTemplate>
                                                                No records to display.
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridBoundColumn HeaderText="Prov ID" UniqueName="pty_id" DataField="pty_id"
                                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="80%" AllowFiltering="true"
                                                                    AutoPostBackOnFilter="true" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left"
                                                                    HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px" ItemStyle-Width="100px"
                                                                    ItemStyle-VerticalAlign="Top">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Description" UniqueName="description" DataField="description"
                                                                    FilterControlWidth="70%" AllowFiltering="true" HeaderStyle-HorizontalAlign="Center"
                                                                    CurrentFilterFunction="StartsWith" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                                                    HeaderStyle-Width="250px" ItemStyle-Width="250px" AutoPostBackOnFilter="true"
                                                                    ItemStyle-VerticalAlign="Top">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridTemplateColumn DataField="creation_date" DataType="System.DateTime"
                                                                    FilterControlWidth="75%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                                    FilterControlAltText="Filter creation_date column" HeaderText="Creation Date"
                                                                    SortExpression="creation_date" UniqueName="creation_date">
                                                                    <ClientItemTemplate>
                                                                    #=creation_date#
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn FilterControlAltText="Filter column2 column" HeaderText=""
                                                                    UniqueName="VIEWATTACHMENT" AllowFiltering="false">
                                                                    <ItemTemplate>
                                                                        <asp:ImageButton ID="ibViewAttachment" runat="server" ToolTip="View" ImageUrl="~/Picture/ViewIcon.png"
                                                                            Width="18px" Height="18px" OnClientClick="return ibVwAttachment_OnClientClick(this);" />
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="5%" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                                </telerik:GridTemplateColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td>
                    <asp:HiddenField ID="hfSelectedPayeeID" runat="server" />
                    <asp:HiddenField ID="hfPayeeTin" runat="server" Value="0" />
                    <asp:HiddenField ID="hfPtyId" runat="server" />
                    <asp:HiddenField ID="hfprovid" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    <div id="divAttachment" runat="server">
        <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
    </div>
    </form>
</body>
</html>
