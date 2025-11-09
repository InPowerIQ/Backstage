<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ARResendFaxOrMail.aspx.vb"
    Inherits="PM_ARResendFaxOrMail" %>

<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style>
        .tdPadding
        {
            padding-left: 0px !important;
        }
        .clsBorderTd
        {
            border-right: #cbdff2 1px solid;
            border-top: #cbdff2 1px solid;
            border-left: #cbdff2 1px solid;
            border-bottom: #cbdff2 1px solid;
        }
    </style>
</head>
<body>
    <form id="frmResendMailOrFax" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpARResendFaxOrMail" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptManager ID="rsmARResendFaxOrMail" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxManager ID="ramARQuery" runat="server" ClientEvents-OnRequestStart="OnRequestStart">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblResendFaxOrMail">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblResendFaxOrMail" LoadingPanelID="ralpARResendFaxOrMail" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>                       
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbARResendFaxOrMail" runat="server">
            <script language="javascript" type="text/javascript">
                var alertFlag = "YES";
                function pageLoad(sender, args) {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                    if ($find("<%= rtbARRefNo.ClientID %>").get_value() == "") {
                        alert("Please enter AR Ref #");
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
                            alert("Please enter Fax");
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
                //-------------------------------------------- resend button event - end ---------------------------------------------------------------------//


                function rbCancel_OnClientClicking(sender, args) {
                    if (confirm("Are you sure you want to Cancel this changes ?") == true) {
                    }
                    else {
                        args.set_cancel(true);
                        return false;
                    }
                }

                function OnRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("imgBtnAttach") >= 0))
                        args.set_enableAjax(false);
                    isAjax = true;
                    if ((args.get_eventTarget().indexOf("btnHcfaButton") >= 0))
                        args.set_enableAjax(false);
                    isAjax = true;
                }


                function rcbOutBoundType_OnClientSelectedIndexChanged(sender, args) {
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



                function rcbSDesc_OnClientKeyPressing(sender, args) {

                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }


                function SelectedIndexChange(sender, args) {

                    var GrpName = sender.get_selectedItem().get_attributes().getAttribute("name");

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



                window.onresize = function () {
                    rgARQueue_OnGridCreated($find("<%= rgARQueue.ClientID %>"), '');
                }

                function rgARQueue_OnGridCreated(sender, args) {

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
                function rgClaimDetails_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;

                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 20 + "px";

                    }
                    else {
                        scrollArea.style.height = (230 * 0.67) + "px";

                    }


                }


                function rbGetARRecord_OnClientClicking(sender, args) {
                    var ARRefno = $find("<%= rtbARRefNo.ClientID %>").get_value();

                    if (ARRefno == "") {
                        alert("Please enter AR Ref #")
                        args.set_cancel(true);
                    }

                }

                function rgARQueue_OnCommand(sender, args) {
                    if (args.get_commandName() == "Sort") {

                        var ARRefno = $find("<%= rtbARRefNo.ClientID %>").get_value();

                        if (ARRefno == "") {
                            args.set_cancel(true);
                        }
                    }
                    if (args.get_commandName() == "ExpandCollapse") {
                        sender.get_masterTableView().clearSelectedItems();
                        sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].set_selected(true);
                    }
                }




                function imgbtnAttach_OnClientClick(sender, selectIndex, claimDetail) {
                    var ClaimDetGrid = $find(sender.id.split("rgClaimDetails")[0] + "rgClaimDetails")
                    ClaimDetGrid.get_masterTableView().get_dataItems()[selectIndex].set_selected(true);
                    document.getElementById("<%= hfClmHdrId.ClientID %>").value = ClaimDetGrid.get_masterTableView().get_selectedItems()[0].getDataKeyValue("amd_clm_hdr_id");
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value = "Y";
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value = "N";
                                    break;
                                }
                            }
                        }
                    }
                    if (ClaimDetGrid.get_masterTableView().get_selectedItems()[0].getDataKeyValue("EdiClmCnt") == "1") {
                        document.getElementById("<%= btnHcfaButton.ClientID %>").click();
                    }
                    else {
                        PageMethods.getEdiClam(ClaimDetGrid.get_masterTableView().get_selectedItems()[0].getDataKeyValue("amd_clm_hdr_id"), getEdiClamSuccess, getEdiClamFailure);
                        return false;
                    }
                    return false;
                }

                function getEdiClamSuccess(claimNo) {
                    var rgEdiClm = $find("<%= rgEdiClm.ClientID %>").get_masterTableView();
                    if (claimNo.length > 0) {
                        if (claimNo[0].ErrMsg == "SUCCESS") {
                            rgEdiClm.set_virtualItemCount(claimNo[0].RowCount);
                            rgEdiClm.set_dataSource(claimNo);
                            rgEdiClm.dataBind();
                            $find("<%= rwHcfa.ClientID %>").show();

                        }
                        else {
                            alert(claimNo[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGridClmDetails();
                    }
                    rgEdiClm_GridCreated($find("<%=rgEdiClm.ClientID %>"), "");
                }

                function getEdiClamFailure() {
                    alert("Problem in getting Edi Claim details. Please contact Administrator.");
                    return false;
                }

                function rwHcfa_OnClientShow(sender, args) {
                    rgEdiClm_GridCreated($find("<%= rgEdiClm.ClientID %>"), '')
                }

                function rgEdiClm_GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (scrollArea != null) {
                        if (100 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = dataHeight + "px";
                        }
                    }
                }

                function rgEdiClm_OnRowDataBound(sender, args) {
                    $telerik.findElement(args.get_item().get_element(), "hfEdiClmBatHdrID").value = args.get_item().getDataKeyValue("edi_clm_hdr_id") + "|" + args.get_item().getDataKeyValue("edi_clm_bat_id");
                }

                function imgAttment_OnClientClick(item_index) {
                    var rgARQueue = $find("<%= rgARQueue.ClientID %>").get_masterTableView();
                    rgARQueue.clearSelectedItems();
                    rgARQueue.get_dataItems()[item_index].set_selected(true);
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_AR_QUEUE_TXN_ID";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPmARQueueTxnId").value = rgARQueue.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfShowAccumulator").value = "SHOW_ACCUM";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachments for Student: " + $find("<%= rgARQueue.ClientID %>").get_masterTableView().get_dataItems()[item_index].getDataKeyValue("studentname") + " / School: " +  $find("<%= rgARQueue.ClientID %>").get_masterTableView().get_dataItems()[item_index].getDataKeyValue("schoolname") + " / Category: " + $find("<%= rgARQueue.ClientID %>").get_masterTableView().get_dataItems()[item_index].getDataKeyValue("Category") + " / AR Ref# " + $find("<%= rgARQueue.ClientID %>").get_masterTableView().get_dataItems()[item_index].getDataKeyValue("pm_ar_queue_txn_id");
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();                                          
                    return false;
                }

                function lnkAllocation_OnClientClick(rgClaimLines, ItemIndex, ClmDetID, ProcCode, AMDclmHdrID) {

                    var rgPostedClaimDetails = $find("<%= rgPostedClaimDetails.ClientID %>");

                    $find(rgClaimLines).clearSelectedItems();
                    $find(rgClaimLines).get_masterTableView().get_dataItems()[ItemIndex].set_selected(true);
                    PageMethods.getPostedClmDetails(ClmDetID, getClmPostedSuccess, getClmPostedFailure);
                    function getClmPostedSuccess(PostedClaimList) {
                        if (PostedClaimList.length > 0) {
                            if (PostedClaimList[0].ErrMsg == "SUCCESS") {
                                rgPostedClaimDetails.get_masterTableView().set_virtualItemCount(PostedClaimList[0].RowCount);
                                rgPostedClaimDetails.get_masterTableView().set_dataSource(PostedClaimList);
                                rgPostedClaimDetails.get_masterTableView().dataBind();

                            }
                            else {
                                alert(PostedClaimList[0].ErrMsg);
                            }
                        }
                        else {
                            rgPostedClaimDetails.get_masterTableView().set_dataSource(new Array());
                            rgPostedClaimDetails.get_masterTableView().dataBind();
                        }
                        $find("<%= rwPostedClaimDetails.ClientID %>").show();
                        $find("<%= rwPostedClaimDetails.ClientID %>").set_title("Allocation Detail for Claim # " + AMDclmHdrID + "/ CPT: " + ProcCode);
                        rgPostedClaimDetails_GridCreated(rgPostedClaimDetails, "");
                        return false;
                    }
                    return false;
                }

                function getClmPostedFailure() {
                    alert("Problem in getting Allocation Details. Please contact administrator.")
                }


                function rgPostedClaimDetails_GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (scrollArea != null) {
                        if (100 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgPostedClaimDetails.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgPostedClaimDetails.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            $find("<%= rwPostedClaimDetails.ClientID%>").set_height(dataHeight + 120);
                        }
                        else {
                            scrollArea.style.height = "100px";
                            $find("<%= rgPostedClaimDetails.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            $find("<%= rwPostedClaimDetails.ClientID%>").set_height(230);
                        }
                    }

                }
                function rwPostedClaimDetails_OnClientBeforeShow(sender, args) {
                    rgPostedClaimDetails_GridCreated($find("<%= rgPostedClaimDetails.ClientID %>"), "");
                }
                function imgEdiClm_OnClientClick() {
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value = "Y";
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value = "N";
                                    break;
                                    return false;
                                }
                            }
                        }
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
        <table id="tblResendFaxOrMail" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table id="tblMail" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <table id="tblARRef" runat="server">
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblRefNo" runat="server" Text="AR Ref # :  ">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" width="110px">
                                            <telerik:RadTextBox ID="rtbARRefNo" runat="server" Width="90px" TabIndex="1">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" width="30px">
                                            <telerik:RadButton ID="rbGetARRecord" runat="server" Text="Get AR Records" TabIndex="2"
                                                ValidationGroup="vgPlanParticipants" OnClientClicking="rbGetARRecord_OnClientClicking">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfClmHdrId" runat="server" />
                                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                                <asp:Button ID="btnHcfaButton" runat="server" Style="display: none" />
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgARQueue" runat="server" AllowFilteringByColumn="false" AllowSorting="false"
                                    AllowPaging="true" Width="100%">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="rgARQueue_OnGridCreated" OnCommand="rgARQueue_OnCommand" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="none" CommandItemSettings-AddNewRecordText=""
                                        HierarchyLoadMode="ServerBind" AllowMultiColumnSorting="true" EditMode="InPlace"
                                        AllowSorting="false" TableLayout="Fixed" Width="100%" DataKeyNames="pm_ar_queue_txn_id,studentname,application_name,Category,schoolname,outbound_status, att_count"
                                        AllowFilteringByColumn="false" ClientDataKeyNames="pm_ar_queue_txn_id, studentname, schoolname, Category">
                                        <NoRecordsTemplate>
                                            <left>
                                    No records to display.</left>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" UniqueName="imgAttmentColumn">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgAttment" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                                        ToolTip="Attachments" Width="18px" Height="18px" />
                                                </ItemTemplate>
                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="40px"
                                                    Wrap="true" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn HeaderText="Application" DataField="application_name" AutoPostBackOnFilter="true"
                                                UniqueName="application_name">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Category" HeaderText="Category" AutoPostBackOnFilter="true"
                                                UniqueName="Category">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="action_desc" HeaderText="Action" AutoPostBackOnFilter="true"
                                                UniqueName="action_desc">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="resp_desc" HeaderText="Response" AutoPostBackOnFilter="true"
                                                UniqueName="resp_desc">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="pricarriername" HeaderText="Carrier Name" AutoPostBackOnFilter="true"
                                                UniqueName="pricarriername">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="outbound_type" HeaderText="Outbound Type" AutoPostBackOnFilter="true"
                                                UniqueName="outbound_type">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="110px" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="outbound_status" HeaderText="Outbound Status"
                                                AutoPostBackOnFilter="true" UniqueName="outbound_status">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="studentname" HeaderText="Student" AutoPostBackOnFilter="true"
                                                UniqueName="studentname">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="130px" Wrap="true"
                                                    VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="followup_date" HeaderText="Followup Date" DataType="System.DateTime"
                                                AutoPostBackOnFilter="true" UniqueName="followup_date" DataFormatString="{0:MM-dd-yyyy}">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="status" HeaderText="Status" AutoPostBackOnFilter="true"
                                                UniqueName="status">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <%-- <telerik:GridBoundColumn DataField="resolved_user" HeaderText="Resolved User" AutoPostBackOnFilter="true"
                                                DataType="System.String" UniqueName="resolved_user">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ResolvedDate" HeaderText="Resolved Date" AutoPostBackOnFilter="true"
                                                DataFormatString="{0:MM-dd-yyyy h:mm:ss tt}" DataType="System.DateTime" UniqueName="ResolvedDate">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>--%>
                                            <telerik:GridBoundColumn DataField="schoolname" HeaderText="School Name" AutoPostBackOnFilter="true"
                                                UniqueName="schoolname" Visible="true">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Width="150px"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Wrap="true" Font-Bold="true" Width="150px"
                                                    VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <%-- <telerik:GridBoundColumn DataField="port_user" HeaderText="Portal User" AutoPostBackOnFilter="true"
                                                DataType="System.String" UniqueName="port_user">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="Systemclosedflag" HeaderText="System Closed?"
                                                AutoPostBackOnFilter="true" DataType="System.String" UniqueName="Systemclosedflag">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top"
                                                    Wrap="true" />
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbSystemFlag" runat="server" Enabled="false" Checked='<%# IIf(Eval("Systemclosedflag")="Y","True","False") %>' />
                                                </ItemTemplate>
                                            </telerik:GridTemplateColumn>--%>
                                            <%--  <telerik:GridBoundColumn DataField="Owner" HeaderText="Owner" AutoPostBackOnFilter="true"
                                                DataType="System.String" UniqueName="Owner">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="usercompleteFlag" HeaderText="User Completed?"
                                                AutoPostBackOnFilter="true" DataType="System.String" UniqueName="userCompleteFlag">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbuserComplte" runat="server" Enabled="false" Checked='<%# IIf(Eval("usercompleteFlag")="Y","True","False") %>' />
                                                </ItemTemplate>
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>--%>
                                            <%--   <telerik:GridBoundColumn DataField="Reason" HeaderText="Reason" AutoPostBackOnFilter="true"
                                                DataType="System.String" UniqueName="Reason">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>--%>
                                            <%-- <telerik:GridBoundColumn DataField="Corrected_note" HeaderText="Corrected Notes"
                                                AutoPostBackOnFilter="true" DataType="System.String" UniqueName="Corrected_note">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="180px" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="CorrectedFlag" HeaderText="Corrected?" AutoPostBackOnFilter="true"
                                                DataType="System.String" UniqueName="CorrectedFlag">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbCorrected" runat="server" Enabled="false" Checked='<%# IF(Eval("CorrectedFlag") Is DBNull.Value, "False", IIF(Eval("CorrectedFlag")="Y","True","False")) %>' />
                                                </ItemTemplate>
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" />
                                                <HeaderStyle HorizontalAlign="Right" Font-Bold="true" Width="80px" VerticalAlign="Top"
                                                    Wrap="false" />
                                            </telerik:GridTemplateColumn>--%>
                                        </Columns>
                                        <NestedViewSettings DataSourceID="sdsClaimDetails">
                                            <ParentTableRelation>
                                                <telerik:GridRelationFields DetailKeyField="pm_ar_queue_txn_id" MasterKeyField="pm_ar_queue_txn_id" />
                                            </ParentTableRelation>
                                        </NestedViewSettings>
                                        <NestedViewTemplate>
                                            <table id="tblDetList" runat="server" width="70%" style="table-layout: fixed">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgClaimDetails" runat="server" Width="100%" OnItemDataBound="rgClaimDetails_OnItemDataBound"
                                                            OnItemCommand="rgClaimDetails_OnItemCommand">
                                                            <ClientSettings>
                                                                <Selecting AllowRowSelect="true" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                <ClientEvents OnGridCreated="rgClaimDetails_OnGridCreated" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="amd_clm_hdr_id,EdiClmCnt"
                                                                TableLayout="Fixed" ClientDataKeyNames="amd_clm_hdr_id,EdiClmCnt">
                                                                <CommandItemSettings />
                                                                <Columns>
                                                                    <telerik:GridTemplateColumn UniqueName="hcfaColumn" HeaderText="">
                                                                        <ItemTemplate>
                                                                            <asp:ImageButton ID="imgBtnAttach" runat="server" ImageUrl="~/Picture/ViewIcon.png"
                                                                                ToolTip="Preview" />
                                                                        </ItemTemplate>
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                        <HeaderStyle Width="40px" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Claim # " DataField="amd_clm_hdr_id" SortExpression="amd_clm_hdr_id"
                                                                        UniqueName="claimdetno">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="60px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="DOS" DataField="DateOfService" SortExpression="DateOfService"
                                                                        UniqueName="procCode">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Amount Charged" DataField="amtCharge" SortExpression="amtCharge"
                                                                        DataFormatString="{0:n}" UniqueName="amtCharge">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="60px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Provider" DataField="provName" SortExpression="provName"
                                                                        UniqueName="provName">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="170px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Provider NPI" DataField="hc_npi" SortExpression="hc_npi"
                                                                        UniqueName="hc_npi">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Provider TIN" DataField="hc_tin" SortExpression="hc_tin"
                                                                        UniqueName="hc_tin">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Payment Posted" DataField="payment_posted" SortExpression="payment_posted"
                                                                        DataFormatString="{0:n}" UniqueName="payment_posted">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="60px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Adjustments Posted" DataField="adjustment_posted"
                                                                        SortExpression="adjustment_posted" DataFormatString="{0:n}" UniqueName="adjustment_posted">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Open Amount" DataField="clm_open_amt" SortExpression="clm_open_amt"
                                                                        DataFormatString="{0:n}" UniqueName="clmDetOpenAmt">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="60px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="AR Amonut" DataField="AR_amt" SortExpression="AR_amt"
                                                                        DataFormatString="{0:n}" UniqueName="AR_amt">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="60px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Followup Date" DataField="followup_date" SortExpression="followup_date"
                                                                        DataFormatString="{0:MM-dd-yyyy}" UniqueName="followup_date">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="80px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Resolved Date" DataField="Resolved_on" SortExpression="Resolved_on"
                                                                        DataFormatString="{0:MM-dd-yyyy h:mm:ss tt}" UniqueName="Resolved_on">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="130px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Resolved User" DataField="ResolvedUser" SortExpression="ResolvedUser"
                                                                        UniqueName="ResolvedUser">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridTemplateColumn DataField="system_closed_flag" FilterControlAltText="Filter system_closed_flag column"
                                                                        HeaderText="System Closed?" AutoPostBackOnFilter="true" FilterControlWidth="65%"
                                                                        DataType="System.String" SortExpression="system_closed_flag" UniqueName="system_closed_flag"
                                                                        AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                                        <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" />
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true"
                                                                            Width="60px" />
                                                                        <ItemTemplate>
                                                                            <asp:CheckBox ID="cbclmSystemFlag" runat="server" Enabled="false" Checked='<%# IIf(Eval("system_closed_flag")="Y","True","False") %>' />
                                                                        </ItemTemplate>
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Notes" DataField="notes" SortExpression="notes"
                                                                        UniqueName="notes">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="180px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Claim Notes" DataField="this_claim_notes" SortExpression="this_claim_notes"
                                                                        UniqueName="this_claim_notes">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="200px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Status" DataField="status" SortExpression="status"
                                                                        UniqueName="status">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="50px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                                <NestedViewSettings>
                                                                    <ParentTableRelation>
                                                                        <telerik:GridRelationFields DetailKeyField="claimNo" MasterKeyField="claimNo" />
                                                                    </ParentTableRelation>
                                                                </NestedViewSettings>
                                                                <NestedViewTemplate>
                                                                    <telerik:RadGrid ID="rgClaimLines" runat="server" AllowFilteringByColumn="false"
                                                                        AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center" SkinID="Custom"
                                                                        OnItemDataBound="rgClaimLines_OnItemDataBound" Width="1130px">
                                                                        <ClientSettings>
                                                                            <Selecting AllowRowSelect="true" />
                                                                        </ClientSettings>
                                                                        <ItemStyle BackColor="#FFE4E1" />
                                                                        <AlternatingItemStyle BackColor="#FFE4E1" />
                                                                        <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="claimdetno,procCode, amd_clm_hdr_id"
                                                                            DataKeyNames="claimdetno,procCode, amd_clm_hdr_id">
                                                                            <CommandItemSettings />
                                                                            <Columns>
                                                                                <telerik:GridBoundColumn HeaderText="claimdetno" DataField="claimdetno" SortExpression="claimdetno"
                                                                                    UniqueName="claimdetno" Display="false">
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="CPT" DataField="procCode" SortExpression="procCode"
                                                                                    UniqueName="procCode" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                                    ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Left"
                                                                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="Modifier" DataField="Modifier" SortExpression="Modifier"
                                                                                    UniqueName="Modifier" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                                    ItemStyle-Wrap="true" HeaderStyle-Width="120px" ItemStyle-Width="120px" ItemStyle-HorizontalAlign="Left"
                                                                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="Dx Codes" DataField="DX_Code" SortExpression="DX_Code"
                                                                                    UniqueName="DX_Code" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                                    ItemStyle-Wrap="true" HeaderStyle-Width="120px" ItemStyle-Width="120px" ItemStyle-HorizontalAlign="Left"
                                                                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="Billed Amount" DataField="amtCharge" SortExpression="amtCharge"
                                                                                    DataFormatString="{0:n}" UniqueName="amtCharge" HeaderStyle-Font-Bold="true"
                                                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                                                                    ItemStyle-Width="90px" ItemStyle-HorizontalAlign="Right" HeaderStyle-Wrap="false"
                                                                                    HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="Open Amount" DataField="clmDetOpenAmt" SortExpression="clmDetOpenAmt"
                                                                                    DataFormatString="{0:n}" UniqueName="clmDetOpenAmt" HeaderStyle-Font-Bold="true"
                                                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                                                                    ItemStyle-Width="90px" ItemStyle-HorizontalAlign="Right" HeaderStyle-Wrap="false"
                                                                                    HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="AR Amount" UniqueName="AR_amt" DataField="AR_amt"
                                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="90px"
                                                                                    HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                    <ItemStyle HorizontalAlign="right" Width="90px" Wrap="false" VerticalAlign="Top" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="Description" DataField="cpt_desc" SortExpression="cpt_desc"
                                                                                    UniqueName="cpt_desc" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                                    ItemStyle-Wrap="true" HeaderStyle-Width="300px" ItemStyle-Width="300px" ItemStyle-HorizontalAlign="Left"
                                                                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridTemplateColumn HeaderText="">
                                                                                    <ItemTemplate>
                                                                                        <asp:LinkButton ID="lnkAllocation" ForeColor="blue" runat="server" Text="Allocations"
                                                                                            SkinID="lnktxt"></asp:LinkButton>
                                                                                        <asp:HiddenField ID="hfClmDetID" runat="server" />
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="100px"
                                                                                        Font-Size="8pt" />
                                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="100px"
                                                                                        Font-Size="8pt" Wrap="false" />
                                                                                </telerik:GridTemplateColumn>
                                                                            </Columns>
                                                                        </MasterTableView>
                                                                    </telerik:RadGrid>
                                                                </NestedViewTemplate>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                            </table>
                                            <asp:SqlDataSource ID="sdsClaimDetails" runat="server" ProviderName="System.Data.OracleClient">
                                            </asp:SqlDataSource>
                                        </NestedViewTemplate>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsQueueQuery" runat="server" ProviderName="System.Data.OracleClient">
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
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
                                                                    <telerik:RadTextBox ID="rtbPreCity" runat="server" Width="320px" MaxLength="40" ReadOnly="true"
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
                                                                <telerik:RadComboBoxItem Text="Fax" Value="FAX" Selected="true" />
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
                                            <telerik:RadButton ID="rbResend" runat="server" ToolTip="Resend" Text="Resend" AutoPostBack="true"
                                                ValidationGroup="vgARQueue" OnClientClicking="rbResend_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCancel" runat="server" ToolTip="Cancel" Text="Cancel" AutoPostBack="true"
                                                ValidationGroup="vgARQueue" OnClientClicking="rbCancel_OnClientClicking">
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
        <asp:SqlDataSource ID="sdsEmpty" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="Select * from Pm_ar_queue_txns Where Pm_ar_queue_txn_id  = :P_PM_AR_QUEUE_TXN_ID">
            <SelectParameters>
                <asp:Parameter Name="P_PM_AR_QUEUE_TXN_ID" DbType="Int32" DefaultValue="0" />
            </SelectParameters>
        </asp:SqlDataSource>
        <table>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwHcfa" runat="server" Behaviors="Close, Move" KeepInScreenBounds="true"
                        Title="Preview Hcfa" Opacity="100" VisibleStatusbar="false" DestroyOnClose="true"
                        Width="300px" Height="200px" Modal="true" OnClientShow="rwHcfa_OnClientShow">
                        <ContentTemplate>
                            <telerik:RadGrid ID="rgEdiClm" runat="server" AutoGenerateColumns="false" AllowSorting="false"
                                Width="280px">
                                <ClientSettings>
                                    <Scrolling AllowScroll="true" />
                                    <ClientEvents OnCommand="function(){}" OnGridCreated="rgEdiClm_GridCreated" OnRowDataBound="rgEdiClm_OnRowDataBound" />
                                </ClientSettings>
                                <MasterTableView HeaderStyle-HorizontalAlign="Center" ClientDataKeyNames="date_submitted, edi_clm_hdr_id, edi_clm_bat_id">
                                    <NoRecordsTemplate>
                                        <div style="text-align: center">
                                            There are no records to display
                                        </div>
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridTemplateColumn HeaderText="">
                                            <ItemTemplate>
                                                <asp:ImageButton ID="imgEdiClm" runat="server" ImageUrl="~/Picture/ViewIcon.png"
                                                    ToolTip="Preview" CommandName="Preview"  OnClientClick ="return imgEdiClm_OnClientClick(this)"/>
                                                <asp:HiddenField ID="hfEdiClmBatHdrID" runat="server" />
                                            </ItemTemplate>
                                            <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                            <HeaderStyle Width="30px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridBoundColumn HeaderText="Patient Acc" UniqueName="edi_clm_hdr_id" DataField="edi_clm_hdr_id"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Submitted Date" UniqueName="date_submitted"
                                            DataField="date_submitted" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                            HeaderStyle-Width="100px">
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid></ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwPostedClaimDetails" runat="server" EnableShadow="true" Behaviors="Close"
            Modal="true" Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true"
            OnClientBeforeShow="rwPostedClaimDetails_OnClientBeforeShow" Width="850px">
            <ContentTemplate>
                <table id="tblPostedClaims" runat="server" style="table-layout: fixed">
                    <tr>
                        <td align="center">
                            <telerik:RadGrid ID="rgPostedClaimDetails" runat="server" AllowFilteringByColumn="false"
                                AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center" Width="800px">
                                <ClientSettings>
                                    <ClientEvents OnCommand="function(){}" />
                                    <Scrolling UseStaticHeaders="true" AllowScroll="true" ScrollHeight="100px" />
                                    <Selecting AllowRowSelect="true" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False">
                                    <CommandItemSettings />
                                    <Columns>
                                        <telerik:GridBoundColumn HeaderText="Allocation Code" DataField="allocation_code"
                                            SortExpression="allocation_code" UniqueName="allocation_code" HeaderStyle-Font-Bold="true"
                                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="70px"
                                            ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="true"
                                            HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Allocation Date" DataField="allocation_date"
                                            SortExpression="allocation_date" UniqueName="allocation_date" HeaderStyle-Font-Bold="true"
                                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                            ItemStyle-Width="90px" ItemStyle-HorizontalAlign="center" HeaderStyle-Wrap="false"
                                            HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Amount" DataField="amount" SortExpression="amount"
                                            DataFormatString="{0:n}" UniqueName="amount" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                            ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Right"
                                            HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Allocation Description" DataField="alloc_description"
                                            SortExpression="alloc_description" UniqueName="alloc_description" HeaderStyle-Font-Bold="true"
                                            ItemStyle-VerticalAlign="Top" HeaderStyle-Width="250px" ItemStyle-Width="250px"
                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt"
                                            ItemStyle-Font-Size="8pt" ItemStyle-Wrap="true">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Transaction Type" DataField="txn_type" SortExpression="txn_type"
                                            UniqueName="txn_type" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                            ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Left"
                                            HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Memo" DataField="memo" SortExpression="memo"
                                            UniqueName="memo" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                            HeaderStyle-Width="120px" ItemStyle-Width="120px" ItemStyle-HorizontalAlign="Left"
                                            HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt"
                                            ItemStyle-Wrap="true">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Receipt Doc Num" UniqueName="document_num" DataField="document_num"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px"
                                            ItemStyle-VerticalAlign="Top" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Receipt Date" UniqueName="ReceiptDate" DataField="ReceiptDate"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="70px"
                                            ItemStyle-VerticalAlign="Top" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt"
                                            ItemStyle-Wrap="false">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Allocation Type" DataField="allocation_type"
                                            SortExpression="allocation_type" UniqueName="allocation_type" HeaderStyle-Font-Bold="true"
                                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="110px"
                                            ItemStyle-Width="110px" ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="false"
                                            HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>    
    <div id="divAttach" runat="server">
        <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
    </div>
    </form>
</body>
</html>
