<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PreAuthResendFaxOrMail.aspx.vb" Inherits="PM_PreAuthResendFaxOrMail" %>

<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style>
        .tdPadding {
            padding-left: 0px !important;
        }

        .clsBorderTd {
            border-right: #cbdff2 1px solid;
            border-top: #cbdff2 1px solid;
            border-top: #cbdff2 1px solid;
            border-left: #cbdff2 1px solid;
            border-bottom: #cbdff2 1px solid;
        }
    </style>
</head>
<body>
    <form id="frmAuthResendMailOrFax" runat="server">
        <telerik:RadAjaxLoadingPanel ID="ralpPreAuthResendMailOrFax" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmPreAuthResendMailOrFax" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramPreAuth" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpPreAuthResendMailOrFax" />
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPreAuthResendMailOrFax" runat="server">
            <script type="text/javascript" language="javascript">

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                function pageLoad(sender, args) {
                    BindEmptyrgPreAuthQueue();

                    if ($find("<%= rcbOutBoundType.ClientID %>") != null) {
                        var rcbOutBoundType = $find("<%= rcbOutBoundType.ClientID %>").get_value();

                        if (rcbOutBoundType == "FAX") {
                            document.getElementById("<%= tdFax.ClientID %>").style.display = "";
                            document.getElementById("<%= tdMail.ClientID %>").style.display = "none";

                        }
                        else if (rcbOutBoundType == "MAIL") {
                            document.getElementById("<%= tdFax.ClientID %>").style.display = "none";
                            document.getElementById("<%= tdMail.ClientID %>").style.display = "";

                        }
                        else {
                            document.getElementById("<%= tdFax.ClientID %>").style.display = "none";
                            document.getElementById("<%= tdMail.ClientID %>").style.display = "none";

                        }
                    }
                    if ($find("<%= rtbPreOutBoundType.ClientID %>") != null) {
                        var rcbOutBoundType = $find("<%= rtbPreOutBoundType.ClientID %>").get_value();

                        if (rcbOutBoundType == "FAX") {

                            document.getElementById("<%= tdPreFax.ClientID %>").style.display = "";
                            document.getElementById("<%= tdPreMail.ClientID %>").style.display = "none";
                        }
                        else if (rcbOutBoundType == "MAIL") {

                            document.getElementById("<%= tdPreFax.ClientID %>").style.display = "none";
                            document.getElementById("<%= tdPreMail.ClientID %>").style.display = "";

                        }
                        else {

                            document.getElementById("<%= tdPreFax.ClientID %>").style.display = "none";
                            document.getElementById("<%= tdPreMail.ClientID %>").style.display = "none";
                        }
                    }
                }
                //-------------------------------------------- Resend button event - start ---------------------------------------------------------------------//
                function rbResend_OnClientClicking(sender, args) {

                    if ($find("<%= rtbPreAuthTxnId.ClientID %>").get_value() == "") {
                        alert("Please enter Pre Auth Ref#");
                        args.set_cancel(true);
                        return false;
                    }

                    if ($find("<%= rcbOutBoundType.ClientID %>").get_value() == "") {
                        alert("Please select OutBound Type");
                        args.set_cancel(true);
                        return false;
                    }

                    if ($find("<%= rcbOutBoundType.ClientID %>").get_value() == "FAX") {
                        if ($find("<%= rtbFax.ClientID %>").get_value() == "") {
                            alert("Please enter Fax #");
                            args.set_cancel(true);
                            return false;
                        }

                        if ($find("<%= rtbFax.ClientID %>").get_value().length < 10) {
                            alert("Please enter valid Fax #");
                            args.set_cancel(true);
                            return false;
                        }
                    }

                    else if ($find("<%= rcbOutBoundType.ClientID %>").get_value() == "MAIL") {

                        if (($find("<%= rtbCarName.ClientID %>").get_value()).trim() == "") {
                            alert("Please enter Mail To Carrier Name");
                            args.set_cancel(true);
                            return false;
                        }
                        if (($find("<%= rtbAddress1.ClientID %>").get_value()).trim() == "") {
                            alert("Please enter Mail To Address 1");
                            args.set_cancel(true);
                            return false;
                        }

                        if (($find("<%= rtbCity.ClientID %>").get_value()).trim() == "") {
                            alert("Please enter Mail To City");
                            args.set_cancel(true);
                            return false;
                        }
                        if (($find("<%= rtbState.ClientID %>").get_value()).trim() == "") {
                            alert("Please enter Mail To State");
                            args.set_cancel(true);
                            return false;
                        }

                        if (($find("<%= rtbCarrZip.ClientID %>").get_value()).trim() == "") {
                            alert("Please enter Mail To Zip");
                            args.set_cancel(true);
                            return false;
                        }
                    }

                    if (($find("<%= rtbNotes.ClientID %>").get_value()).trim() == "") {
                        alert("Please enter notes.");
                        args.set_cancel(true);
                        return false;
                    }

                }

                function rbResend_OnClientClicked(sender, args) {
                    var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID %>").get_masterTableView();
                    var AdsPreAuthQueTxnId = rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("ads_pre_aut_que_txn_id");
                    var AdsPreAuthCallRespId = rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("ads_pre_auth_call_resp_id");
                    var CarrierName = $find("<%= rtbCarName.ClientID %>").get_value();
                    var Address1 = $find("<%= rtbAddress1.ClientID %>").get_value();
                    var Address2 = $find("<%= rtbAddr2.ClientID %>").get_value();
                    var City = $find("<%= rtbCity.ClientID %>").get_value();
                    var State = $find("<%= rtbState.ClientID %>").get_value();
                    var Zip = $find("<%= rtbCarrZip.ClientID %>").get_value();
                    var OutboundType = $find("<%= rcbOutBoundType.ClientID %>").get_value();
                    var AttentionTo = "";
                    AttentionTo = $find("<%= rtbFaxAttention.ClientID %>").get_value();
                    if (OutboundType == "MAIL") {
                        AttentionTo = $find("<%= rtbAttention.ClientID %>").get_value();
                    }
                    var FaxNumber = $find("<%= rtbFax.ClientID %>").get_value();
                    var resdescription = $find("<%= rtbNotes.ClientID%>").get_value();
                    PageMethods.ResendPreAuth(AdsPreAuthQueTxnId, CarrierName, Address1, Address2, City, State, Zip, OutboundType, AttentionTo, FaxNumber,
                        resdescription, AdsPreAuthCallRespId, GetPreAuthQueSuccess, GetPreAuthQueFailure);
                }

                function GetPreAuthQueSuccess(retMsg) {

                    if (retMsg == "SUCCESS") {
                        alert("Sent Successfully.");
                        BindrgPreAuthQueue();
                    }
                    else {
                        alert(retMsg);
                        return false;
                    }
                }

                function GetPreAuthQueFailure(retMsg) {
                    alert(retMsg.get_message());
                    return false;

                }

                //-------------------------------------------- resend button event - end ---------------------------------------------------------------------//

                function rbCancel_OnClientClicking(sender, args) {

                    if (confirm("Are you sure you want to Cancel this changes ?") == true) {
                        $find("<%= rtbPreAuthTxnId.ClientID%>").set_value("");
                        $find("<%= rtbFax.ClientID %>").set_value("");
                        $find("<%= rtbAddress1.ClientID %>").set_value("");
                        $find("<%= rtbAddr2.ClientID %>").set_value("");
                        $find("<%= rtbCity.ClientID %>").set_value("");
                        $find("<%= rtbState.ClientID %>").set_value("");
                        $find("<%= rtbCarrZip.ClientID %>").set_value("");
                        $find("<%= rtbNotes.ClientID %>").set_value("");
                        $find("<%= rtbAttention.ClientID %>").set_value("");
                        $find("<%= rtbCarName.ClientID %>").set_value("");
                        $find("<%= rtbPreOutBoundType.ClientID %>").set_value("");
                        $find("<%= rmtbPreFax.ClientID %>").set_value("");
                        $find("<%= rtbPreAddress1.ClientID %>").set_value("");
                        $find("<%= rtbPreAddress2.ClientID %>").set_value("");
                        $find("<%= rtbPreCity.ClientID %>").set_value("");
                        $find("<%= rtbPreZip.ClientID %>").set_value("");
                        $find("<%= rtbPreState.ClientID %>").set_value("");
                        $find("<%= rtbMailPreAttension.ClientID %>").set_value("");
                        $find("<%= rtbPreName.ClientID %>").set_value("");
                        document.getElementById("<%= trOutBoundType.ClientID %>").style.display = "none";
                        BindEmptyrgPreAuthQueue();
                    }
                    else {
                        args.set_cancel(true);
                    }
                    return false;
                }

                function rgPreAuthQueue_OnGridcreated(sender, args) {
                    var browserWinHeight;
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                        BrowserWidth = document.body.clientWidth;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                        BrowserWidth = document.body.clientWidth;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                        BrowserWidth = document.body.clientWidth;
                    }
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if ($find("<%= rcbOutBoundType.ClientID %>") != null) {
                        var rcbOutBoundType = $find("<%= rcbOutBoundType.ClientID %>").get_value();

                        if (rcbOutBoundType == "FAX") {
                            var decideHt = browserWinHeight - 280;
                        }
                        if (rcbOutBoundType == "MAIL") {
                            var decideHt = browserWinHeight - 410;
                        }
                        if (rcbOutBoundType == "") {
                            var decideHt = browserWinHeight - 250;
                        }

                    }
                    else {
                        var decideHt = browserWinHeight - 250;
                    }


                    if (dataHeight < decideHt) {
                        scrollArea.style.height = dataHeight + 20 + "px";
                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "20px";
                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }

                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rbGetPreAuthRecords_OnClientClicked(sender, args) {
                    var PreAuthId = $find("<%= rtbPreAuthTxnId.ClientID %>").get_value();
                    $find("<%= rtbFax.ClientID %>").set_value("");
                    $find("<%= rtbAddress1.ClientID %>").set_value("");
                    $find("<%= rtbAddr2.ClientID %>").set_value("");
                    $find("<%= rtbCity.ClientID %>").set_value("");
                    $find("<%= rtbState.ClientID %>").set_value("");
                    $find("<%= rtbCarrZip.ClientID %>").set_value("");
                    $find("<%= rtbNotes.ClientID %>").set_value("");
                    $find("<%= rtbAttention.ClientID %>").set_value("");
                    $find("<%= rtbCarName.ClientID %>").set_value("");
                    $find("<%= rtbPreOutBoundType.ClientID %>").set_value("");
                    $find("<%= rmtbPreFax.ClientID %>").set_value("");
                    $find("<%= rtbPreAddress1.ClientID %>").set_value("");
                    $find("<%= rtbPreAddress2.ClientID %>").set_value("");
                    $find("<%= rtbPreCity.ClientID %>").set_value("");
                    $find("<%= rtbPreZip.ClientID %>").set_value("");
                    $find("<%= rtbPreState.ClientID %>").set_value("");
                    $find("<%= rtbMailPreAttension.ClientID %>").set_value("");
                    $find("<%= rtbPreName.ClientID %>").set_value("");
                    if (PreAuthId == "") {
                        document.getElementById("<%= trOutBoundType.ClientID %>").style.display = "none";
                        alert("Please enter Pre Auth Txn #");
                        BindEmptyrgPreAuthQueue();
                        return false;
                    }

                    else {
                        BindrgPreAuthQueue();
                    }
                    return false;
                }

                function BindrgPreAuthQueue() {
                    if ($find("<%= rtbPreAuthTxnId.ClientID %>").get_value() != "") {
                        $find("<%= ralpPreAuthResendMailOrFax.ClientID%>").show("<%= tblAuthResendMailOrFax.ClientID%>");
                        PageMethods.GetPreAuth($find("<%= rtbPreAuthTxnId.ClientID %>").get_value(), GetPreAuthSuccess, GetPreAuthFailure);
                    }
                    else {
                        BindEmptyrgPreAuthQueue();
                    }
                    return false;
                }

                function GetPreAuthSuccess(PreAuthlist) {
                    var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView();
                    if (PreAuthlist.length > 0) {
                        if (PreAuthlist[0].ErrMsg == "SUCCESS") {
                            rgPreAuthQueue.set_dataSource(PreAuthlist);
                            rgPreAuthQueue.clearSelectedItems();
                            rgPreAuthQueue.dataBind();
                            rgPreAuthQueue_OnGridcreated($find("<%= rgPreAuthQueue.ClientID%>"), '');
                            if (rgPreAuthQueue.get_selectedItems().length == 0)
                                rgPreAuthQueue.selectItem(rgPreAuthQueue.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(PreAuthlist[0].ErrMsg);
                            BindEmptyrgPreAuthQueue();
                        }
                        if (PreAuthlist[0].outbound_status == "SENT") {
                            if (PreAuthlist[0].outbound_type == "MAIL") {
                                document.getElementById("<%= trOutBoundType.ClientID %>").style.display = "";
                                document.getElementById("<%= tdPreMail.ClientID %>").style.display = "";
                                document.getElementById("<%= tdMail.ClientID %>").style.display = "";
                                document.getElementById("<%= tdPreFax.ClientID %>").style.display = "none";
                                document.getElementById("<%= tdFax.ClientID %>").style.display = "none";
                                $find("<%= rcbOutBoundType.ClientID %>").findItemByValue("MAIL").select();
                                if (PreAuthlist[0].outbound_type == null) {
                                    $find("<%= rtbPreOutBoundType.ClientID %>").set_value("");
                                }
                                else {
                                    $find("<%= rtbPreOutBoundType.ClientID %>").set_value(PreAuthlist[0].outbound_type);
                                }

                                if (PreAuthlist[0].carriername == null) {
                                    $find("<%= rtbPreName.ClientID %>").set_value("");
                                }
                                else {
                                    $find("<%= rtbPreName.ClientID %>").set_value(PreAuthlist[0].carriername);
                                    $find("<%= rtbCarName.ClientID %>").set_value(PreAuthlist[0].carriername);
                                }
                                if (PreAuthlist[0].attention_to == null) {
                                    $find("<%= rtbMailPreAttension.ClientID %>").set_value("");
                                }
                                else {
                                    $find("<%= rtbMailPreAttension.ClientID %>").set_value(PreAuthlist[0].attention_to);
                                    $find("<%= rtbAttention.ClientID %>").set_value(PreAuthlist[0].attention_to);
                                }
                                if (PreAuthlist[0].address1 == null) {
                                    $find("<%= rtbPreAddress1.ClientID %>").set_value("");
                                }
                                else {
                                    $find("<%= rtbPreAddress1.ClientID %>").set_value(PreAuthlist[0].address1);
                                    $find("<%= rtbAddress1.ClientID %>").set_value(PreAuthlist[0].address1);
                                }
                                if (PreAuthlist[0].address2 == null) {
                                    $find("<%= rtbPreAddress2.ClientID %>").set_value("");
                                }
                                else {
                                    $find("<%= rtbPreAddress2.ClientID %>").set_value(PreAuthlist[0].address2);
                                    $find("<%= rtbAddr2.ClientID %>").set_value(PreAuthlist[0].address2);
                                }
                                if (PreAuthlist[0].city == null) {
                                    $find("<%= rtbPreCity.ClientID %>").set_value("");
                                }
                                else {
                                    $find("<%= rtbPreCity.ClientID %>").set_value(PreAuthlist[0].city);
                                    $find("<%= rtbCity.ClientID %>").set_value(PreAuthlist[0].city);
                                }
                                if (PreAuthlist[0].state == null) {
                                    $find("<%= rtbPreState.ClientID %>").set_value("");
                                }
                                else {
                                    $find("<%= rtbPreState.ClientID %>").set_value(PreAuthlist[0].state);
                                    $find("<%= rtbState.ClientID %>").set_value(PreAuthlist[0].state);
                                }
                                if (PreAuthlist[0].zip == null) {
                                    $find("<%= rtbPreZip.ClientID %>").set_value("");
                                }
                                else {
                                    $find("<%= rtbPreZip.ClientID %>").set_value(PreAuthlist[0].zip);
                                    $find("<%= rtbCarrZip.ClientID %>").set_value(PreAuthlist[0].zip);
                                }
                                if (PreAuthlist[0].res_description == null) {
                                    $find("<%= rtbNotes.ClientID %>").set_value("");
                                }
                                else {
                                    $find("<%= rtbNotes.ClientID %>").set_value(PreAuthlist[0].res_description);
                                }
                            }
                            else if (PreAuthlist[0].outbound_type == "FAX") {
                                document.getElementById("<%= trOutBoundType.ClientID %>").style.display = "";
                                document.getElementById("<%= tdPreFax.ClientID %>").style.display = "";
                                document.getElementById("<%= tdFax.ClientID %>").style.display = "";
                                document.getElementById("<%= tdMail.ClientID %>").style.display = "none";
                                document.getElementById("<%= tdPreMail.ClientID %>").style.display = "none";
                                $find("<%= rcbOutBoundType.ClientID %>").findItemByValue("FAX").select();

                                if (PreAuthlist[0].outbound_type == null) {
                                    $find("<%= rtbPreOutBoundType.ClientID %>").set_value("");
                                }
                                else {
                                    $find("<%= rtbPreOutBoundType.ClientID %>").set_value(PreAuthlist[0].outbound_type);
                                }

                                if (PreAuthlist[0].fax_number == null) {
                                    $find("<%= rmtbPreFax.ClientID %>").set_value("");
                                }
                                else {
                                    $find("<%= rmtbPreFax.ClientID %>").set_value(PreAuthlist[0].fax_number);
                                    $find("<%= rtbFax.ClientID %>").set_value(PreAuthlist[0].fax_number);
                                }
                                if (PreAuthlist[0].attention_to == null) {
                                    $find("<%= rtbPreAttension.ClientID %>").set_value("");
                                }
                                else {
                                    $find("<%= rtbPreAttension.ClientID %>").set_value(PreAuthlist[0].attention_to);
                                    $find("<%= rtbFaxAttention.ClientID %>").set_value(PreAuthlist[0].attention_to);
                                }
                                if (PreAuthlist[0].res_description == null) {
                                    $find("<%= rtbNotes.ClientID %>").set_value("");
                                }
                                else {
                                    $find("<%= rtbNotes.ClientID %>").set_value(PreAuthlist[0].res_description);
                                }
                            }
                            document.getElementById("<%=tdlblError.ClientID %>").style.display = "none";
                        }
                        else {

                            $find("<%= ralpPreAuthResendMailOrFax.ClientID%>").hide("<%= tblAuthResendMailOrFax.ClientID%>");
                            if (PreAuthlist[0].ErrMsg == "SUCCESS") {
                                document.getElementById("<%=tdlblError.ClientID %>").style.display = "";
                            }
                            document.getElementById("<%= trOutBoundType.ClientID %>").style.display = "none";
                        }
                    }
                    else {
                        $find("<%= ralpPreAuthResendMailOrFax.ClientID%>").hide("<%= tblAuthResendMailOrFax.ClientID%>");
                        document.getElementById("<%= trOutBoundType.ClientID %>").style.display = "none";
                        BindEmptyrgPreAuthQueue();
                        return false;
                    }
                    $find("<%= ralpPreAuthResendMailOrFax.ClientID%>").hide("<%= tblAuthResendMailOrFax.ClientID%>");
                    return false;
                }

                function GetPreAuthFailure(PreAuthlist) {
                    $find("<%= ralpPreAuthResendMailOrFax.ClientID%>").hide("<%= tblAuthResendMailOrFax.ClientID%>");
                    alert(PreAuthlist.get_message());
                }

                function BindEmptyrgPreAuthQueue() {
                    var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID %>").get_masterTableView();
                    rgPreAuthQueue.clearSelectedItems();
                    rgPreAuthQueue.set_virtualItemCount(0);
                    rgPreAuthQueue.set_dataSource(new Array());
                    rgPreAuthQueue.dataBind();
                    rgPreAuthQueue_OnGridcreated($find("<%= rgPreAuthQueue.ClientID %>"), '');
                    document.getElementById("<%=tdlblError.ClientID%>").style.display = "none";
                    return false;
                }

                function imgAtttach_OnClientClick(sender, args) {
                    var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID %>").get_masterTableView();
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "ADS_PRE_AUTH_CALL_RESP_ID";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPmAdsPreAuthCallRespId").value = rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("ads_pre_auth_call_resp_id");
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfShowAccumulator").value = "SHOW_ACCUM";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachments for Student: " + rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("studentname") + " / School: " + rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("school_name") + " / Record Status: " + rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("record_status") + " / Injury ID: " + rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("inj_inc_id");
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();
                    return false;
                }

                function rcbOutBoundType_OnClientSelectedIndexChanged(sender, args) {
                    var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID %>").get_masterTableView();
                    var rcbOutBoundType = $find("<%= rcbOutBoundType.ClientID %>").get_value();
                    var rtbPreOutBoundType = $find("<%=rtbPreOutBoundType.ClientID%>").get_value();
                    var rtbPreAttension = $find("<%=rtbPreAttension.ClientID%>").get_value();
                    var rtbMailPreAttension = $find("<%= rtbMailPreAttension.ClientID %>").get_value();
                    if (rcbOutBoundType == "FAX") {
                        document.getElementById("<%= tdFax.ClientID %>").style.display = "";
                        document.getElementById("<%= tdMail.ClientID %>").style.display = "none";
                    }
                    else if (rcbOutBoundType == "MAIL") {
                        document.getElementById("<%= tdFax.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdMail.ClientID %>").style.display = "";
                    }

                    else {
                        document.getElementById("<%= tdFax.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdMail.ClientID %>").style.display = "none";
                    }

                    if (rtbPreOutBoundType == "FAX" && rcbOutBoundType == "MAIL") {
                        $find("<%= rtbCarName.ClientID %>").set_value("");
                        $find("<%= rtbAddress1.ClientID %>").set_value("");
                        $find("<%= rtbAddr2.ClientID %>").set_value("");
                        $find("<%= rtbState.ClientID %>").set_value("");
                        $find("<%= rtbCity.ClientID %>").set_value("");
                        $find("<%= rtbCarrZip.ClientID %>").set_value("");
                        $find("<%= rtbCarName.ClientID %>").set_value(rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("carriername"));
                        $find("<%=rtbAttention.ClientID%>").set_value(rtbPreAttension);

                    }
                    else if (rtbPreOutBoundType == "MAIL" && rcbOutBoundType == "FAX") {
                        $find("<%=rtbFaxAttention.ClientID%>").set_value(rtbMailPreAttension);

                    }

                }

                function GetFailure(result) {
                    $find("<%= ralpPreAuthResendMailOrFax.ClientID%>").hide("<%= tblAuthResendMailOrFax.ClientID%>");
                    alert(result.get_message());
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
            </script>
        </telerik:RadScriptBlock>
        <table id="tblAuthResendMailOrFax" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table id="tblResendMailOrFax" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <table id="tblInjId" runat="server">
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblPreAuthTxnId" runat="server" Text="Pre Auth Txn #">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" width="110px">
                                            <telerik:RadTextBox ID="rtbPreAuthTxnId" runat="server" Width="100px" TabIndex="1" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" width="30px">
                                            <telerik:RadButton ID="rbGetPreAuthRecords" runat="server" Text="Get Pre Auth Records" TabIndex="2"
                                                ValidationGroup="" OnClientClicked="rbGetPreAuthRecords_OnClientClicked" AutoPostBack="false">
                                            </telerik:RadButton>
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
                    <telerik:RadGrid ID="rgPreAuthQueue" runat="server" AllowFilteringByColumn="false" AllowSorting="false"
                        AllowPaging="true" Width="100%">
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnCommand="function(){}" OnGridCreated="rgPreAuthQueue_OnGridcreated" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <GroupingSettings CaseSensitive="false" />
                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="none" CommandItemSettings-AddNewRecordText=""
                            AllowMultiColumnSorting="true" EditMode="InPlace"
                            AllowSorting="false" TableLayout="Fixed" Width="100%" AllowFilteringByColumn="false"
                            ClientDataKeyNames="ads_pre_aut_que_txn_id, record_status, inj_inc_id, carriername, outbound_type, outbound_req_date, outbound_status, res_description, ads_pre_auth_call_resp_id, studentname, followup_date, school_name">
                            <NoRecordsTemplate>
                                <left>
                                    No records to display.
                                </left>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" UniqueName="imgAttmentColumn">
                                    <ItemTemplate>
                                        <asp:ImageButton ID="imgAttment" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                            OnClientClick="return imgAtttach_OnClientClick(this);" ToolTip="Attachments" Width="20px" Height="20px" />
                                    </ItemTemplate>
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="40px"
                                        Wrap="true" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn HeaderText="Injury ID" DataField="inj_inc_id"
                                    UniqueName="inj_inc_id">
                                    <ItemStyle Font-Bold="False" VerticalAlign="Top" HorizontalAlign="Right" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="60px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Record Status" DataField="record_status"
                                    UniqueName="record_status">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="carriername" HeaderText="Carrier Name"
                                    UniqueName="carriername">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="220px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="outbound_req_date" HeaderText="Fax Date" DataType="System.DateTime"
                                    UniqueName="outbound_req_date" DataFormatString="{0:MM-dd-yyyy}">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="outbound_type" HeaderText="Outbound Type"
                                    UniqueName="outbound_type">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="outbound_status" HeaderText="Outbound Status"
                                    UniqueName="outbound_status">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="studentname" HeaderText="Student"
                                    UniqueName="studentname">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="140px" Wrap="true"
                                        VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="followup_date" HeaderText="Followup Date" DataType="System.DateTime"
                                    UniqueName="followup_date" DataFormatString="{0:MM-dd-yyyy}">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="school_name" HeaderText="School Name"
                                    UniqueName="school_name" Visible="true">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Width="150px"
                                        Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Wrap="true" Font-Bold="true" Width="170px"
                                        VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td id="tdlblError" runat="server" align="center">
                    <asp:Label ID="lblError" runat="server" Text="There is no fax/mail information for this pre auth transaction." ForeColor="Red" Width="920px"> </asp:Label>
                </td>
            </tr>
        </table>
        <table>
            <tr id="trOutBoundType" runat="server" style="display: none">
                <td>
                    <table id="tblOutboundType" runat="server" class="clsBorderTd">
                        <tr>
                            <td>
                                <table class="clsBorderTd">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblSentPrevious" runat="server" Text="Previously sent by :"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 180px; white-space: nowrap">
                                            <asp:Label ID="lblPreOutBoundType" runat="server" Text="OutBound Type:"></asp:Label>
                                            <telerik:RadTextBox ID="rtbPreOutBoundType" runat="server" Width="60px" MaxLength="60"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="True" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td id="tdPreFax" runat="server" valign="top">
                                            <table>
                                                <tr>
                                                    <td valign="top" id="tdlblPreFax" runat="server" style="width: 10px; white-space: nowrap">
                                                        <asp:Label ID="lblPreFax" runat="server" Text="Fax #"></asp:Label>
                                                    </td>
                                                    <td valign="top" id="tdlPreFax" runat="server" style="width: 150px; white-space: nowrap">
                                                        <telerik:RadMaskedTextBox ID="rmtbPreFax" runat="server" Width="130px" Mask="(###)###-####"
                                                            ReadOnly="True" Height="20px" RoundNumericRanges="false" ZeroPadNumericRanges="true"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            NumericRangeAlign="Left" AllowEmptyEnumerations="false">
                                                        </telerik:RadMaskedTextBox>
                                                    </td>
                                                    <td id="tdlblPreAttension" valign="top" runat="server" style="width: 50px; white-space: nowrap">
                                                        <asp:Label ID="lblPreAttension" runat="server" Text="Attention:"></asp:Label>
                                                    </td>
                                                    <td id="tdPreAttension" valign="top" runat="server" style="width: 270px; white-space: nowrap">
                                                        <telerik:RadTextBox ID="rtbPreAttension" runat="server" Width="280px" MaxLength="60"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td id="tdPreMail" runat="server" valign="top">
                                            <table>
                                                <tr>
                                                    <td id="tdlblPreName" valign="top" runat="server" style="width: 35px; white-space: nowrap">
                                                        <asp:Label ID="lblPreName" runat="server" Text="Name:"></asp:Label>
                                                    </td>
                                                    <td id="tdPreName" valign="top" runat="server" style="width: 350px; white-space: nowrap">
                                                        <telerik:RadTextBox ID="rtbPreName" runat="server" Width="320px" ReadOnly="True"
                                                            MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td id="tdPreLblMailAttension" valign="top" runat="server" style="width: 35px; white-space: nowrap">
                                                        <asp:Label ID="lblPreMailAttension" runat="server" Text="Attention:"></asp:Label>
                                                    </td>
                                                    <td id="tdPreMailAttension" valign="top" runat="server" style="width: 275px; white-space: nowrap">
                                                        <telerik:RadTextBox ID="rtbMailPreAttension" runat="server" Width="250px" MaxLength="60"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td id="tdlblPreAddress1" valign="top" runat="server" style="width: 35px; white-space: nowrap">
                                                        <asp:Label ID="lblPreAddress1" runat="server" Text="Address 1:"></asp:Label>
                                                    </td>
                                                    <td id="tdPreAddress1" valign="top" runat="server" style="width: 330px; white-space: nowrap">
                                                        <telerik:RadTextBox ID="rtbPreAddress1" runat="server" Width="320px" MaxLength="60"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td id="tdlblPreAddress2" valign="top" runat="server" style="width: 35px; white-space: nowrap">
                                                        <asp:Label ID="lblPreAddress2" runat="server" Text="Address 2:"></asp:Label>
                                                    </td>
                                                    <td id="tdPreAddress2" valign="top" runat="server" style="width: 275px; white-space: nowrap">
                                                        <telerik:RadTextBox ID="rtbPreAddress2" runat="server" Width="250px" MaxLength="60"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td id="tdlblPreCity" valign="top" runat="server" style="width: 25px; white-space: nowrap">
                                                        <asp:Label ID="lblPreCity" runat="server" Text="City:"></asp:Label>
                                                    </td>
                                                    <td id="tdPreCity" valign="top" runat="server" style="width: 330px; white-space: nowrap">
                                                        <telerik:RadTextBox ID="rtbPreCity" runat="server" Width="320px" MaxLength="30" ReadOnly="true"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td colspan="2">
                                                        <table cellpadding="0" cellspacing="0">
                                                            <tr>
                                                                <td id="tdlblPreState" valign="top" runat="server" style="width: 62px; white-space: nowrap">
                                                                    <asp:Label ID="lblPreState" runat="server" Text="State: "></asp:Label>
                                                                </td>
                                                                <td id="tdPreState" valign="top" runat="server" style="width: 75px; white-space: nowrap">
                                                                    <telerik:RadTextBox ID="rtbPreState" runat="server" Width="50px" MaxLength="2" ReadOnly="true"
                                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                                <td id="tdlblPreZip" valign="top" runat="server" style="width: 35px; white-space: nowrap">
                                                                    <asp:Label ID="lblPreZip" runat="server" Text="Zip: "></asp:Label>
                                                                </td>
                                                                <td id="tdPreZip" valign="top" runat="server" style="width: 170px; white-space: nowrap">
                                                                    <telerik:RadTextBox ID="rtbPreZip" runat="server" Width="140px" MaxLength="10" ReadOnly="true"
                                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </telerik:RadTextBox>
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
                        <tr>
                            <td>
                                <table class="clsBorderTd">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblSentNow" runat="server" Text="Resend To :"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 180px; white-space: nowrap">
                                            <asp:Label ID="lblOutboundType" runat="server" Text="OutBound Type:"></asp:Label>
                                            <telerik:RadComboBox ID="rcbOutBoundType" runat="server" EmptyMessage="Select" Width="60px"
                                                OnClientSelectedIndexChanged="rcbOutBoundType_OnClientSelectedIndexChanged">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="Fax" Value="FAX" />
                                                    <telerik:RadComboBoxItem Text="Mail" Value="MAIL" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblOutBoundStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td id="tdFax" runat="server" valign="top">
                                            <table>
                                                <tr>
                                                    <td valign="top" id="tdFaxlbl" runat="server" style="width: 10px; white-space: nowrap">
                                                        <asp:Label ID="lblFax" runat="server" Text="Fax #"></asp:Label>
                                                    </td>
                                                    <td valign="top" id="tdFaxText" runat="server" style="width: 150px; white-space: nowrap">
                                                        <telerik:RadMaskedTextBox ID="rtbFax" runat="server" Width="130px" Mask="(###)###-####"
                                                            Height="20px" RoundNumericRanges="false" ZeroPadNumericRanges="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            NumericRangeAlign="Left" AllowEmptyEnumerations="false">
                                                        </telerik:RadMaskedTextBox>
                                                    </td>
                                                    <td id="tdAttension" valign="top" runat="server" style="width: 50px; white-space: nowrap">
                                                        <asp:Label ID="lblFaxAttention" runat="server" Text="Attention:"></asp:Label>
                                                    </td>
                                                    <td id="tdAtten" valign="top" runat="server" style="width: 270px; white-space: nowrap">
                                                        <telerik:RadTextBox ID="rtbFaxAttention" runat="server" Width="280px" MaxLength="60"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td id="tdMail" runat="server" valign="top">
                                            <table>
                                                <tr>
                                                    <td id="Td4" valign="top" runat="server" style="width: 35px; white-space: nowrap">
                                                        <asp:Label ID="lblCarName" runat="server" Text="Name:"></asp:Label>
                                                    </td>
                                                    <td id="Td5" valign="top" runat="server" style="width: 350px; white-space: nowrap">
                                                        <telerik:RadTextBox ID="rtbCarName" runat="server" Width="320px" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblCarMailStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </td>
                                                    <td id="Td6" valign="top" runat="server" style="width: 35px; white-space: nowrap">
                                                        <asp:Label ID="lblAtt" runat="server" Text="Attention:"></asp:Label>
                                                    </td>
                                                    <td id="Td7" valign="top" runat="server" style="width: 275px; white-space: nowrap">
                                                        <telerik:RadTextBox ID="rtbAttention" runat="server" Width="250px" MaxLength="60"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td id="Td8" valign="top" runat="server" style="width: 35px; white-space: nowrap">
                                                        <asp:Label ID="lblAdress1" runat="server" Text="Address 1:"></asp:Label>
                                                    </td>
                                                    <td id="Td9" valign="top" runat="server" style="width: 330px; white-space: nowrap">
                                                        <telerik:RadTextBox ID="rtbAddress1" runat="server" Width="320px" MaxLength="60"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblAddr1star" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </td>
                                                    <td id="Td10" valign="top" runat="server" style="width: 35px; white-space: nowrap">
                                                        <asp:Label ID="lblAddr2" runat="server" Text="Address 2:"></asp:Label>
                                                    </td>
                                                    <td id="Td11" valign="top" runat="server" style="width: 275px; white-space: nowrap">
                                                        <telerik:RadTextBox ID="rtbAddr2" runat="server" Width="250px" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td id="Td12" valign="top" runat="server" style="width: 25px; white-space: nowrap">
                                                        <asp:Label ID="lblCity" runat="server" Text="City:"></asp:Label>
                                                    </td>
                                                    <td id="Td13" valign="top" runat="server" style="width: 330px; white-space: nowrap">
                                                        <telerik:RadTextBox ID="rtbCity" runat="server" Width="320px" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblCityStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </td>
                                                    <td colspan="2">
                                                        <table cellpadding="0" cellspacing="0">
                                                            <tr>
                                                                <td id="Td14" valign="top" runat="server" style="width: 62px; white-space: nowrap">
                                                                    <asp:Label ID="lblState" runat="server" Text="State: "></asp:Label>
                                                                </td>
                                                                <td id="Td15" valign="top" runat="server" style="width: 75px; white-space: nowrap">
                                                                    <telerik:RadTextBox ID="rtbState" runat="server" Width="50px" MaxLength="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblStateStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                </td>
                                                                <td id="Td16" valign="top" runat="server" style="width: 35px; white-space: nowrap">
                                                                    <asp:Label ID="lblCarrZip" runat="server" Text="Zip: "></asp:Label>
                                                                </td>
                                                                <td id="Td17" valign="top" runat="server" style="width: 170px; white-space: nowrap">
                                                                    <telerik:RadTextBox ID="rtbCarrZip" runat="server" Width="140px" MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblZipStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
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
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td id="TdNotes" valign="top" runat="server">
                                            <asp:Label ID="lblRespNotes" Text="Notes:" runat="server"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbNotes" runat="server" Width="880px" MaxLength="4000" TextMode="MultiLine">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblNotesStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td align="center" colspan="5">
                                <telerik:RadButton ID="rbResend" runat="server" ToolTip="Resend" Text="Resend" AutoPostBack="false"
                                    ValidationGroup="vgPreAuthQueue" OnClientClicking="rbResend_OnClientClicking" OnClientClicked="rbResend_OnClientClicked">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbCancel" runat="server" ToolTip="Cancel" Text="Cancel" AutoPostBack="false"
                                    ValidationGroup="vgPreAuthQueue" OnClientClicking="rbCancel_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <div id="divAttach" runat="server">
            <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
        </div>
    </form>
</body>
</html>
