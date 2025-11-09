<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ApproveEFT.aspx.vb" Inherits="MailRoom_ApproveEFTBatch" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />

    <style>
        .rgFooter td {
            background-color: rgb(204, 229, 255) !important;
        }

        .eft_error_msg span {
            margin-left: -31px;
        }

        .eft_des_error span {
            margin-left: -20px
        }

        .custome_page span#rgApproveEFTBatch_ctl00_ctl03_ctl01_GoToPageTextBox_wrapper, .custome_page span#rgApproveEFTBatch_ctl00_ctl03_ctl01_ChangePageSizeTextBox_wrapper {
            width: 40px !important;
        }

        .custome_page span#rgApproveEFTBatch_ctl00_ctl03_ctl01_GoToPageLabel, .custome_page span#rgApproveEFTBatch_ctl00_ctl03_ctl01_ChangePageSizeLabel, .custome_page span#rgApproveEFTBatch_ctl00_ctl03_ctl01_PageOfLabel {
            font-size: 12px !important;
            vertical-align: unset !important;
        }

        .custome_page .rgWrap.rgAdvPart {
            text-align: left !important;
        }
    </style>
</head>
<body>
    <form id="fmApproveEFT" runat="server">
        <div>
            <telerik:RadAjaxLoadingPanel ID="ralpEFTBatch" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptManager ID="rsmEFTBatch" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxManager ID="ramEFTBatch" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblApproveEFT">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblApproveEFT" LoadingPanelID="ralpEFTBatch" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbApproveEFT" runat="server">
                <script type="text/javascript">
                    var chk_reg_id, eft_appr_req_id, prov_amt, comments = "", removeSelTrmtItem = true;
                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        BindEmptyApprovePreviews();
                    }

                    function OnGridCreated(sender, args) {
                        var browserWinHeight;
                        if (typeof (window.innerWidth) == 'number') {
                            browserWinHeight = window.innerHeight;
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;
                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;
                        }
                        if (sender.get_id() == "rgApproveEFTBatch") {
                            browserWinHeight = (browserWinHeight - 65);
                            var scrollArea = sender.GridDataDiv;
                            var provdecidedHt = browserWinHeight * 0.58;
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
                        if (sender.get_id() == "rwDetails_C_rgEFTDetails") {
                            var scrollArea = sender.GridDataDiv;
                            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                            var rwDetails = $find("<%=rwDetails.ClientID%>");
                            var otherCtrlHt = 425;
                            var decideHt = browserWinHeight - otherCtrlHt;
                            if (sender.get_id() == "rwDetails_C_rgEFTDetails") {
                                if (decideHt > dataHeight) {
                                    scrollArea.style.height = dataHeight + 20 + "px";
                                }
                                else {
                                    scrollArea.style.height = decideHt + "px";
                                }
                            }
                            if (rwDetails != null) {
                                rwDetails.set_height(document.getElementById("<%= tblDetails.ClientID %>").clientHeight + 50 + "px");
                            }
                        }
                        if (sender.get_id() == "rwPrintPreview_C_rgPrintPreview") {

                            var scrollArea = sender.GridDataDiv;
                            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                            var otherCtrlHt = 425;
                            var decideHt = browserWinHeight - otherCtrlHt;
                            if (sender.get_id() == "rwPrintPreview_C_rgPrintPreview") {
                                if (decideHt > dataHeight) {
                                    scrollArea.style.height = dataHeight + 20 + "px";
                                    sender.GridHeaderDiv.style.marginRight = "0px";
                                }
                                else {
                                    scrollArea.style.height = decideHt + "px";
                                }
                            }

                        }

                    }
                    function rwDetails_OnClientShow(sender, args) {
                        OnGridCreated($find("<%= rgEFTDetails.ClientID %>"), '');
                    }

                    function doConvert(numberInput) {
                        let oneToTwenty = ['', 'One ', 'Two ', 'Three ', 'Four ', 'Five ', 'Six ', 'Seven ', 'Eight ', 'Nine ', 'Ten ',
                            'Eleven ', 'Twelve ', 'Thirteen ', 'Fourteen ', 'Fifteen ', 'Sixteen ', 'Seventeen ', 'Eighteen ', 'Nineteen '];
                        let tenth = ['', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety'];
                        let num = ('0000000' + numberInput).slice(-7).match(/^(\d{1})(\d{1})(\d{2})(\d{1})(\d{2})$/);
                        console.log(num);
                        if (!num) return;
                        let outputText = num[1] != 0 ? (oneToTwenty[Number(num[1])] || `${tenth[num[1][0]]} ${oneToTwenty[num[1][1]]}`) + ' Million ' : '';
                        outputText += num[2] != 0 ? (oneToTwenty[Number(num[2])] || `${tenth[num[2][0]]} ${oneToTwenty[num[2][1]]}`) + 'Hundred ' : '';
                        outputText += num[3] != 0 ? (oneToTwenty[Number(num[3])] || `${tenth[num[3][0]]} ${oneToTwenty[num[3][1]]}`) + ' Thousand ' : '';
                        outputText += num[4] != 0 ? (oneToTwenty[Number(num[4])] || `${tenth[num[4][0]]} ${oneToTwenty[num[4][1]]}`) + 'Hundred ' : '';
                        outputText += num[5] != 0 ? (oneToTwenty[Number(num[5])] || `${tenth[num[5][0]]} ${oneToTwenty[num[5][1]]} `) : '';
                        return outputText;
                    }

                    function rbApprovedConvert_OnClientClicked(sender, args) {
                        var selcount = $find("<%= rgApproveEFTBatch.ClientID %>").get_masterTableView().get_selectedItems().length;
                        var l_Count = $find("<%= rgApprovePreviews.ClientID %>").get_masterTableView().get_dataItems().length;
                        var l_AppcheckCount = $find("<%= rgApprovePreviews.ClientID %>").get_masterTableView().get_dataItems().length;
                        var rowCnt = 0;
                        var xmlApproveData = "<AchApproval>";
                        if (l_Count > 0) {
                            for (rowCnt; rowCnt < l_Count; rowCnt++) {
                                var xmleftapprreqId, xmlCheckRegId;
                                if (l_AppcheckCount > 0) {
                                    xmleftapprreqId = ($find("rgApprovePreviews").get_masterTableView().get_dataItems()[rowCnt].getDataKeyValue("eft_appr_req_id"));
                                    xmlCheckRegId = ($find("rgApprovePreviews").get_masterTableView().get_dataItems()[rowCnt].getDataKeyValue("chk_reg_id"));
                                    comments = ($find("rgApprovePreviews").get_masterTableView().get_dataItems()[rowCnt].getDataKeyValue("comments"));
                                    var rtbComments = document.getElementById("<%= rtbComments.ClientID%>").value;
                                    var partsOfStr = xmleftapprreqId.split(',');
                                    var xmleftapprreqIds = "";
                                    for (let i = 0; i < partsOfStr.length; i++) {
                                        xmleftapprreqIds = xmleftapprreqIds + "<eftapprreqid>"
                                            + partsOfStr[i]
                                            + "</eftapprreqid>"
                                    }
                                    var partsOfStrs = xmlCheckRegId.split(',');
                                    var xmlCheckRegIds = "";
                                    for (let i = 0; i < partsOfStrs.length; i++) {
                                        xmlCheckRegIds = xmlCheckRegIds + "<chkregid>"
                                            + partsOfStrs[i]
                                            + "</chkregid>"
                                    }
                                }
                                xmlApproveData = xmlApproveData
                                    + "<ApprovalAcc>"
                                    + "<accountnumber>" + ($find("rgApprovePreviews").get_masterTableView().get_dataItems()[rowCnt].getDataKeyValue("iss_acc_num")) + "</accountnumber>"
                                    + "<amountchk>" + ($find("rgApprovePreviews").get_masterTableView().get_dataItems()[rowCnt].getDataKeyValue("prov_amt")) + "</amountchk>"
                                    + "<bnkaccid>" + ($find("rgApprovePreviews").get_masterTableView().get_dataItems()[rowCnt].getDataKeyValue("bnk_acc_id")) + "</bnkaccid>"
                                    + "<check_registers>"
                                    + xmlCheckRegIds
                                    + "</check_registers>";
                                var updateListBox = $find("<%= rlbComments.ClientID %>")
                                var iss_acc_num = $find("rgApprovePreviews").get_masterTableView().get_dataItems()[rowCnt].getDataKeyValue("iss_acc_num")
                                var comments = "<comments>";
                                for (i = 0; i < updateListBox.get_items().get_count(); i++) {

                                    var lb_filter_text = updateListBox.get_items().getItem(i).get_value();
                                    if (lb_filter_text == iss_acc_num) {
                                        comments = comments + updateListBox.get_items().getItem(i).get_text();
                                    }
                                }
                                comments = comments + "</comments>"
                                xmlApproveData = xmlApproveData
                                    + comments
                                    + "</ApprovalAcc>";
                            }
                            xmlApproveData = xmlApproveData + "</AchApproval>"
                        }

                        if (selcount == 0) {
                            alert("Please select atleast one EFT Payment.");
                            args.set_cancel(true);
                        }
                        else {

                            var words = doConvert(selcount);
                            var res = confirm("Are you sure you want to approve the currently selected " + selcount + " ( " + words.trim() + " ) Approval for EFT Payment(s)? ");
                            if (res == false) {
                                args.set_cancel(true);
                            }
                            PageMethods.SendApproveRequest(xmlApproveData, ApprovedSuccess, ApprovedFailure);
                            return ralpEFTBatch = $find("<%= ralpEFTBatch.ClientID%>");
                            $find("<%=rgApproveEFTBatch.ClientID %>").get_masterTableView().dataBind();
                        }
                    }


                    function ApprovedSuccess(result) {
                        var rgPreviewSummary = $find("<%= rgApprovePreviews.ClientID %>").get_masterTableView();
                        if (result.split("|")[0] == "ERROR") {
                            alert(result);
                            document.getElementById("<%= btnEFTBatch.ClientID %>").click();
                            return false;
                        }
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                document.body.style.cursor = 'default';
                                if (rgPreviewSummary != null) {
                                    rgPreviewSummary.set_dataSource(result);
                                    rgPreviewSummary.dataBind();
                                }
                                OnGridCreated($find("<%= rgApprovePreviews.ClientID %>"), '');
                            }

                        }
                        alert("Approved");
                        document.getElementById("<%= btnEFTBatch.ClientID %>").click();
                        OnGridCreated($find("<%= rgApproveEFTBatch.ClientID %>"), '');
                        return false;
                    }
                    function ApprovedFailure(error) {
                        document.body.style.cursor = 'default';
                        alert(result.get_message());
                    }

                    function rbConvert_OnClientClicked(sender, args) {
                        var getlength = $find("<%= rgApproveEFTBatch.ClientID %>").get_masterTableView().get_dataItems().length;
                        var selcount = $find("<%= rgApproveEFTBatch.ClientID %>").get_masterTableView().get_selectedItems().length;
                        if ($find("<%= rtbDesc.ClientID %>").get_value().trim() != "") {
                            if (getlength == 0) {
                                alert("There is no EFT payments to convert to check.");
                                args.set_cancel(true);
                            }
                            else {
                                if (selcount == 0) {
                                    alert("Please select atleast one EFT Payment.");
                                    args.set_cancel(true);
                                }
                                else {
                                    var words = doConvert(selcount);
                                    var res = confirm("Are you sure you want to convert the currently selected " + selcount + " ( " + words.trim() + " ) EFT Payment(s)?");
                                    if (res == false) {
                                        args.set_cancel(true);
                                    }
                                }
                            }
                        }
                    }
                    function rbDetails_OnClientClicked(sender, args) {
                        var itemIndex = sender.get_element().parentNode.parentNode.rowIndex - 1;
                        var selRowBef = $telerik.$($find("<%=rgApproveEFTBatch.ClientID %>").get_element()).find(".rgSelectedRow").length;
                        $find("<%= rgApproveEFTBatch.ClientID %>").get_masterTableView().selectItem(itemIndex);
                        var selRowAft = $telerik.$($find("<%=rgApproveEFTBatch.ClientID %>").get_element()).find(".rgSelectedRow").length;
                        chk_reg_id = $find("<%= rgApproveEFTBatch.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("chk_reg_id");
                        if (selRowBef != selRowAft)
                            $find("<%= rgApproveEFTBatch.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                        prov_amt = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' }).format($find("<%= rgApproveEFTBatch.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("prov_amt"));
                        PageMethods.GetApproveEFTpaymentDetails(chk_reg_id, getClaimSuccess, getClaimFailure);
                    }
                    function getClaimSuccess(result) {
                        var rgEFTDetails = $find("<%= rgEFTDetails.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                document.body.style.cursor = 'default';
                                $find("<%=rwDetails.ClientID %>").show();
                                $find("<%= rwDetails.ClientID %>").set_title("Details - Payment# " + chk_reg_id + "  Amount - " + prov_amt);
                                if (rgEFTDetails != null) {
                                    rgEFTDetails.set_dataSource(result);
                                    rgEFTDetails.dataBind();
                                }
                                OnGridCreated($find("<%= rgEFTDetails.ClientID %>"), '');
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                    }
                    function getClaimFailure(result) {
                        document.body.style.cursor = 'default';
                        alert(result.get_message());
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
                    function GetRadWindow() {
                        var oWindow = null;
                        if (window.radWindow) oWindow = window.radWindow; //Will work in Moz in all cases, including clasic dialog
                        else if (window.frameElement.radWindow) oWindow = window.frameElement.radWindow; //IE (and Moz az well) 
                        return oWindow;
                    }

                    function rgDetails_oncommand(sender, args) {
                        args.set_cancel(true);
                    }

                    function rgPrintPreview_oncommand(sender, args) {
                        args.set_cancel(true);
                    }
                    function rgApprovePreviews_oncommand(sender, args) {
                        args.set_cancel(true);
                    }
                    function OpenWindow() {
                        GetRadWindow().BrowserWindow.pageLoad();
                        var page = GetRadWindow().BrowserWindow.CheckWindowOpen("MAILROOM/PRINTERAANDEOBS.ASPX?Context=Redirect&FormValue=" + "" + document.getElementById("<%= hfBatID.ClientID %>").value);
                        if (page != "already_exist")
                            GetRadWindow().BrowserWindow.openNewWindow("MAILROOM/PRINTERAANDEOBS.ASPX?Context=Redirect&Formvalue=" + "" + document.getElementById("<%= hfBatID.ClientID %>").value, "Print ERA/EOBs", null);
                    }

                    function rgApproveEFTBatch_OnRowClick(sender, args) {
                        if (sender.get_masterTableView().getColumnByUniqueName("selColumn") == null) {
                            sender.ClientSettings.Selecting.AllowRowSelect = false;
                            sender.ClientSettings.EnableRowHoverStyle = false;
                        }
                    }

                    function rgApproveEFTBatch_RowSelected(sender, args) {
                        var grid = sender;
                        var clientSelectColumn = grid.get_masterTableView().getColumnByUniqueName("selColumn");
                        if (clientSelectColumn != null && args.get_tableView().get_id() == grid.get_masterTableView().get_id()) {
                            var isChecked = args.get_item().get_cell(clientSelectColumn.get_uniqueName()).getElementsByTagName("input")[0].checked;
                            if (isChecked && removeSelTrmtItem) {
                                var rlbselParti = $find("<%= rlbEFTRecord.ClientID %>");
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text("");
                                item.set_value(args.getDataKeyValue("chk_reg_id"));
                                rlbselParti.trackChanges();
                                rlbselParti.get_items().add(item);
                                if (rlbselParti.get_items().get_count() != 0) {
                                    var selected_chk_reg_ids = [];
                                    var selectedItems = [];
                                    var dataItems = grid.get_masterTableView().get_dataItems();
                                    for (var i = 0; i < dataItems.length; i++) {
                                        var isChecked = dataItems[i].get_cell(clientSelectColumn.get_uniqueName()).getElementsByTagName("input")[0].checked;
                                        if (isChecked) {
                                            var chk_reg_id = dataItems[i].getDataKeyValue("chk_reg_id");
                                            selected_chk_reg_ids.push(chk_reg_id);
                                            var itemData = dataItems[i].get_dataItem();
                                            if (!itemData) {
                                                itemData = { chk_reg_id: chk_reg_id };
                                            }
                                            itemData.eft_appr_req_id = dataItems[i].getDataKeyValue("eft_appr_req_id");
                                            itemData.chk_reg_id = dataItems[i].getDataKeyValue("chk_reg_id");
                                            itemData.iss_bnk_name = dataItems[i].getDataKeyValue("iss_bnk_name");
                                            itemData.bnk_code = dataItems[i].getDataKeyValue("bnk_code");
                                            itemData.bnk_acc_id = dataItems[i].getDataKeyValue("bnk_acc_id");
                                            itemData.iss_acc_num = dataItems[i].getDataKeyValue("iss_acc_num");
                                            itemData.prov_amt = dataItems[i].getDataKeyValue("prov_amt");
                                            itemData.contact_person = dataItems[i].getDataKeyValue("contact_person");
                                            itemData.contact_phone_num = dataItems[i].getDataKeyValue("contact_phone_num");
                                            itemData.contact_email = dataItems[i].getDataKeyValue("contact_email");
                                            itemData.comments = dataItems[i].getDataKeyValue("comments");
                                            selectedItems.push(itemData);
                                        }
                                    }
                                    var totalAmount = 0;
                                    for (var i = 0; i < selectedItems.length; i++) {
                                        var provAmt = parseFloat(selectedItems[i].prov_amt);
                                        if (!isNaN(provAmt)) {
                                            totalAmount += provAmt;
                                        }
                                    }
                                    var lblamount = document.getElementById("<%= lblamount.ClientID %>");
                                    lblamount.innerHTML = "$" + totalAmount.toFixed(2);
                                    var groupedItems = selectedItems.reduce((acc, obj) => {
                                        const key = obj.bnk_code + obj.iss_acc_num;
                                        if (!acc[key]) {
                                            acc[key] = { iss_acc_num: obj.iss_acc_num, prov_amt: 0, items: [], bnk_code: obj.bnk_code, iss_bnk_name: obj.iss_bnk_name, contact_person: obj.contact_person, contact_phone_num: obj.contact_phone_num, contact_email: obj.contact_email, bnk_acc_id: obj.bnk_acc_id, eft_appr_req_id: obj.eft_appr_req_id, comments: obj.comments };
                                        }
                                        acc[key].prov_amt += parseFloat(obj.prov_amt);
                                        var filtered = $.grep(selectedItems, function (el) {
                                            return el.bnk_acc_id == obj.bnk_acc_id;
                                        });
                                        var eftapprreqid = filtered.map(function (a) { return a.eft_appr_req_id }).join(',');
                                        acc[key].eft_appr_req_id = eftapprreqid;
                                        var result = filtered.map(function (a) { return a.chk_reg_id }).join(',');
                                        acc[key].chk_reg_id = result;
                                        acc[key].items.push(obj);
                                        return acc;
                                    }, {});
                                    var groupedArray = Object.values(groupedItems);
                                    var rgApprovePreviews = $find("<%= rgApprovePreviews.ClientID %>");
                                    rgApprovePreviews.get_masterTableView().set_dataSource(groupedArray);
                                    rgApprovePreviews.get_masterTableView().dataBind();
                                }
                            }
                        }
                    }

                    function OnGetDataSuccess(selectedItems) {
                        var rgApprovePreviews = $find("<%= rgApprovePreviews.ClientID %>");
                        rgApprovePreviews.get_masterTableView().set_dataSource(selectedItems);
                        rgApprovePreviews.get_masterTableView().dataBind();
                    }

                    function rgApproveEFTBatch_RowDeselected(sender, args) {
                        var grid = sender;
                        var clientSelectColumn = grid.get_masterTableView().getColumnByUniqueName("selColumn");
                        if (clientSelectColumn != null && args.get_tableView().get_id() == grid.get_masterTableView().get_id()) {
                            var isChecked = args.get_item().get_cell(clientSelectColumn.get_uniqueName()).getElementsByTagName("input")[0].checked;
                            if (!isChecked && removeSelTrmtItem) {
                                var rlbselParti = $find("<%= rlbEFTRecord.ClientID %>");
                                var item = rlbselParti.findItemByValue(args.getDataKeyValue("chk_reg_id"));
                                if (item) {
                                    rlbselParti.trackChanges();
                                    rlbselParti.get_items().remove(item);
                                    rlbselParti.commitChanges();
                                }
                                var selected_chk_reg_ids = [];
                                var selectedItems = [];
                                var dataItems = grid.get_masterTableView().get_dataItems();
                                for (var i = 0; i < dataItems.length; i++) {
                                    var isChecked = dataItems[i].get_cell(clientSelectColumn.get_uniqueName()).getElementsByTagName("input")[0].checked;
                                    if (isChecked) {
                                        var chk_reg_id = dataItems[i].getDataKeyValue("chk_reg_id");
                                        selected_chk_reg_ids.push(chk_reg_id);
                                        var itemData = dataItems[i].get_dataItem();
                                        if (!itemData) {
                                            itemData = { chk_reg_id: chk_reg_id };
                                        }
                                        itemData.eft_appr_req_id = dataItems[i].getDataKeyValue("eft_appr_req_id");
                                        itemData.chk_reg_id = dataItems[i].getDataKeyValue("chk_reg_id");
                                        itemData.iss_bnk_name = dataItems[i].getDataKeyValue("iss_bnk_name");
                                        itemData.bnk_code = dataItems[i].getDataKeyValue("bnk_code");
                                        itemData.bnk_acc_id = dataItems[i].getDataKeyValue("bnk_acc_id");
                                        itemData.iss_acc_num = dataItems[i].getDataKeyValue("iss_acc_num");
                                        itemData.prov_amt = dataItems[i].getDataKeyValue("prov_amt");
                                        itemData.contact_person = dataItems[i].getDataKeyValue("contact_person");
                                        itemData.contact_phone_num = dataItems[i].getDataKeyValue("contact_phone_num");
                                        itemData.contact_email = dataItems[i].getDataKeyValue("contact_email");
                                        itemData.comments = dataItems[i].getDataKeyValue("comments");
                                        selectedItems.push(itemData);

                                    }
                                }

                                var totalAmount = 0;
                                for (var i = 0; i < selectedItems.length; i++) {
                                    var provAmt = parseFloat(selectedItems[i].prov_amt);
                                    if (!isNaN(provAmt)) {
                                        totalAmount += provAmt;
                                    }
                                }
                                var lblamount = document.getElementById("<%= lblamount.ClientID %>");
                                lblamount.innerHTML = "$" + totalAmount.toFixed(2);
                                var groupedItems = selectedItems.reduce((acc, obj) => {
                                    const key = obj.bnk_code + obj.iss_acc_num;
                                    if (!acc[key]) {
                                        acc[key] = { iss_acc_num: obj.iss_acc_num, prov_amt: 0, items: [], bnk_code: obj.bnk_code, iss_bnk_name: obj.iss_bnk_name, contact_person: obj.contact_person, contact_phone_num: obj.contact_phone_num, contact_email: obj.contact_email, bnk_acc_id: obj.bnk_acc_id, eft_appr_req_id: obj.eft_appr_req_id, comments: obj.comments };
                                    }
                                    acc[key].prov_amt += parseFloat(obj.prov_amt);
                                    var filtered = $.grep(selectedItems, function (el) {
                                        return el.bnk_acc_id == obj.bnk_acc_id;
                                    });
                                    var eftapprreqid = filtered.map(function (a) { return a.eft_appr_req_id }).join(',');
                                    acc[key].eft_appr_req_id = eftapprreqid;
                                    var result = filtered.map(function (a) { return a.chk_reg_id }).join(',');
                                    acc[key].chk_reg_id = result;
                                    acc[key].items.push(obj);
                                    return acc;
                                }, {});
                                var groupedArray = Object.values(groupedItems);
                                var rgApprovePreviews = $find("<%= rgApprovePreviews.ClientID %>");
                                rgApprovePreviews.get_masterTableView().set_dataSource(groupedArray);
                                rgApprovePreviews.get_masterTableView().dataBind();
                            }
                        }
                    }

                    function BindEmptyApprovePreviews() {
                        var rgApprovePreviews = $find("<%= rgApprovePreviews.ClientID%>").get_masterTableView();
                        rgApprovePreviews.set_virtualItemCount(0);
                        rgApprovePreviews.set_dataSource(new Array());
                        rgApprovePreviews.dataBind();
                    }
                    function imgRecordString_OnClientClick(index) {
                        var rgApprovePreviews = $find("<%= rgApprovePreviews.ClientID %>").get_masterTableView();
                        rgApprovePreviews.clearSelectedItems();
                        var iss_acc_num = rgApprovePreviews.get_dataItems()[index].get_dataItem()["iss_acc_num"]
                        document.getElementById("<%= hfChkRegId.ClientID %>").value = iss_acc_num
                        $find("<%= rwRecordString.ClientID %>").show();
                        return false;
                    }

                    function rwRecordString_OnClientShow(sender, args) {
                        var updateListBox = $find("<%= rlbComments.ClientID %>")
                        var iss_acc_num = document.getElementById("<%= hfChkRegId.ClientID %>").value;
                        for (i = 0; i < updateListBox.get_items().get_count(); i++) {
                            var lb_filter_text = updateListBox.get_items().getItem(i).get_value();
                            if (lb_filter_text == iss_acc_num) {
                                comments = updateListBox.get_items().getItem(i).get_text();
                            }
                        }
                        if (comments != "") {
                            document.getElementById("<%= rtbComments.ClientID %>").value = comments;
                        }
                        else {
                            document.getElementById("<%= rtbComments.ClientID %>").value = "";
                        }
                        return false;
                    }

                    function rwRecordString_OnClientClose(sender, args) {
                        var updateListBox = $find("<%= rlbComments.ClientID %>")
                        var item = new Telerik.Web.UI.RadListBoxItem();
                        var rtbComments = document.getElementById("<%= rtbComments.ClientID%>").value;
                        var iss_acc_num = document.getElementById("<%= hfChkRegId.ClientID %>").value;
                        item.set_text(rtbComments);
                        item.set_value(iss_acc_num);
                        for (i = 0; i < updateListBox.get_items().get_count(); i++) {
                            var lb_filter_text = updateListBox.get_items().getItem(i).get_value();
                            if (lb_filter_text == iss_acc_num) {
                                var removeItem = updateListBox.findItemByValue(iss_acc_num);
                                updateListBox.trackChanges();
                                updateListBox.get_items().remove(removeItem);
                                updateListBox.commitChanges();
                            }
                        }
                        updateListBox.trackChanges();
                        updateListBox.get_items().add(item);
                        updateListBox.commitChanges();
                        return false;
                    }
                    function rgApprovePreviews_onRowDataBound(sender, args) {
                        var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                        Comments = sender.get_masterTableView().getCellByColumnUniqueName(Row, "Comments");
                        Comments.onclick = function () { imgRecordString_OnClientClick(args.get_item().get_itemIndexHierarchical()) };
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblApproveEFT" runat="server" cellpadding="0" style="table-layout: fixed" width="100%" cellspacing="0">
                <tr>
                    <td>
                        <br />
                        <fieldset id="ApproveEFTDesc" style="border-width: 2px; margin-left: 4px; width: 98%;">
                            <table id="tblApproveEFTFile" runat="server" style="table-layout: fixed" width="100%">
                                <tr>
                                    <td>
                                        <table id="tblApproveEFTBatch" runat="server" width="100%" style="padding-top: 10px">
                                            <tr align="Left">
                                                <td style="width: 10%;" align="middle">
                                                    <telerik:RadButton ID="rbApproveEFT" runat="server" ToolTip="Approve Request"
                                                        Visible="true" TabIndex="2" Text="Approve Request" Width="200px">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbApproveConvert" runat="server" CommandName="Approve" ToolTip="Approve"
                                                        Text="Approve" Visible="false" OnClientClicked="rbApprovedConvert_OnClientClicked" Width="100px">
                                                    </telerik:RadButton>

                                                    <telerik:RadButton ID="rbApproveCancel" Visible="false" runat="server" ToolTip="Cancel"
                                                        Text="Cancel" Width="100px">
                                                    </telerik:RadButton>
                                                </td>
                                                <td align="Center" style="padding-right: 210px">
                                                    <asp:Label ID="lbldes" runat="server" Text="Description :"></asp:Label>
                                                    <telerik:RadTextBox ID="rtbDesc" runat="server" Width="60%" Style="text-transform: uppercase"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblApprBatchName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:Label ID="lblERCode" runat="server" Text="" ForeColor="Red" SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td align="Center">
                                                    <telerik:RadButton ID="rbConvertCheck" runat="server" ToolTip="Convert to Check Payments"
                                                        Visible="true" TabIndex="2" Text="Convert to Check Payments" Width="200px">
                                                    </telerik:RadButton>

                                                    <telerik:RadButton ID="rbConvert" runat="server" CommandName="Convert" ToolTip="Convert"
                                                        Text="Convert" Visible="false" OnClientClicked="rbConvert_OnClientClicked" Width="100px" ValidationGroup="vgCreatePayment">
                                                    </telerik:RadButton>

                                                    <telerik:RadButton ID="rbCancel" Visible="false" runat="server" ToolTip="Cancel"
                                                        Text="Cancel" Width="100px">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                            <tr align="Middle">
                                                <td class="eft_des_error" style="width: 25%;" align="middle"></td>
                                                <td style="width: 25%;padding-right:150px" align="Center">
                                                    <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDesc"
                                                        Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgCreatePayment"></asp:RequiredFieldValidator>
                                                </td>
                                                <td style="width: 25%;" align="Center"></td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </fieldset>
                        <br />
                        <table id="tblefttotal" runat="server" width="100%" style="table-layout: fixed; margin-top: -20px;">
                            <tr>
                                <td style="padding-left: 30px">
                                    <asp:Label ID="lblTotal" runat="server" Text="Current Listed Amount:"></asp:Label>
                                    <asp:Label ID="lblamount" runat="server" Width="60px" ForeColor="#0011ff"></asp:Label>
                                </td>

                                <td colspan="3">
                                    <asp:Label ID="lblAllEFTTotal" runat="server" Text="All EFT Amount:"></asp:Label>
                                    <asp:Label ID="lblAllEFTAmount" runat="server" Width="60px" ForeColor="red"></asp:Label>
                                </td>
                            </tr>
                        </table>
                        <table id="tblEFTDetails" class="hide_section" runat="server" width="100%" style="table-layout: fixed">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgApproveEFTBatch" runat="server" AutoGenerateColumns="false" PagerStyle-PageButtonCount="5"
                                        AllowPaging="true" PageSize="10" PagerStyle-AlwaysVisible="true" Width="100%" AllowFilteringByColumn="false"
                                        HeaderStyle-Font-Bold="true" ShowStatusBar="false" AllowSorting="true" EnableLinqExpressions="false" AllowMultiRowSelection="true">
                                        <PagerStyle CssClass="custome_page" Mode="NextPrevNumericAndAdvanced" />
                                        <GroupingSettings CaseSensitive="false" />
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" EnableDragToSelectRows="false" />
                                            <Selecting UseClientSelectColumnOnly="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <ClientEvents OnGridCreated="OnGridCreated" OnRowClick="rgApproveEFTBatch_OnRowClick" OnRowSelected="rgApproveEFTBatch_RowSelected" OnRowDeselected="rgApproveEFTBatch_RowDeselected" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="chk_reg_id, eft_appr_req_id, iss_bnk_name, bnk_acc_id, iss_acc_num , prov_amt, bnk_code, contact_person, contact_email, contact_phone_num,comments" DataKeyNames="chk_reg_id" AllowSorting="true" CommandItemDisplay="Top"
                                            AllowMultiColumnSorting="true">
                                            <CommandItemSettings AddNewRecordText="" />
                                            <CommandItemTemplate>
                                                <table width="100%">
                                                    <tr>
                                                        <td align="left">
                                                            <asp:Label ID="lblCEFTPayments" runat="server" Text="Approve EFT"></asp:Label>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                CommandName="ClearFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                CommandName="ShowFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <NoRecordsTemplate>
                                                <div style="text-align: center">
                                                    No records to display.
                                                </div>
                                            </NoRecordsTemplate>
                                            <ColumnGroups>
                                                <telerik:GridColumnGroup HeaderText="Recipient" Name="Recipient" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true">
                                                </telerik:GridColumnGroup>
                                                <telerik:GridColumnGroup HeaderText="Issuer" Name="Issuer" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true">
                                                </telerik:GridColumnGroup>
                                            </ColumnGroups>
                                            <Columns>
                                                <telerik:GridClientSelectColumn UniqueName="selColumn" Visible="false" Display="false">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Middle" Font-Bold="true" Width="20px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="20px" />
                                                </telerik:GridClientSelectColumn>
                                                <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                    AllowFiltering="false" AllowSorting="false">
                                                    <ItemTemplate>
                                                        <telerik:RadButton ID="rbDetails" runat="server" Text="Details" AutoPostBack="false"
                                                            Style="text-align: left" Width="60px" OnClientClicked="rbDetails_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </ItemTemplate>
                                                    <HeaderStyle Width="60px"></HeaderStyle>
                                                    <ItemStyle HorizontalAlign="Center" Width="60px" VerticalAlign="Middle" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="chk_reg_id" FilterControlWidth="68%" AutoPostBackOnFilter="true"
                                                    AllowFiltering="true" FilterControlAltText="Filter chk_reg_id column" HeaderText="Payment#"
                                                    SortExpression="chk_reg_id" DataField="chk_reg_id">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblchkregid" runat="server" Text='<%# Eval("chk_reg_id") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Middle" />
                                                    <ItemStyle HorizontalAlign="Left" Width="50px" VerticalAlign="Middle" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="eft_appr_req_id" FilterControlWidth="68%" AutoPostBackOnFilter="true"
                                                    AllowFiltering="true" FilterControlAltText="Filter eft_appr_req_id column" HeaderText="Req#"
                                                    SortExpression="eft_appr_req_id" DataField="eft_appr_req_id">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblappreqid" runat="server" Text='<%# Eval("eft_appr_req_id") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Middle" />
                                                    <ItemStyle HorizontalAlign="Left" Width="50px" VerticalAlign="Middle" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="requested_by" FilterControlWidth="68%" AutoPostBackOnFilter="true"
                                                    AllowFiltering="true" FilterControlAltText="Filter requested_by column" HeaderText="Request By"
                                                    SortExpression="requested_by" DataField="requested_by">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblrequestedby" runat="server" Text='<%# Eval("requested_by") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Middle" />
                                                    <ItemStyle HorizontalAlign="Left" Width="50px" VerticalAlign="Middle" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="request_datetime" FilterControlWidth="68%" AutoPostBackOnFilter="true"
                                                    AllowFiltering="true" FilterControlAltText="Filter request_datetime column" HeaderText="Req DateTime"
                                                    SortExpression="request_datetime" DataField="request_datetime">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblrequestdatetime" runat="server" Text='<%# Eval("request_datetime") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Middle" />
                                                    <ItemStyle HorizontalAlign="Left" Width="50px" VerticalAlign="Middle" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="iss_grp_id" FilterControlWidth="58%" AutoPostBackOnFilter="true" HeaderText="Group#"
                                                    FilterControlAltText="Filter iss_grp_id column" SortExpression="iss_grp_id" DataField="iss_grp_id"
                                                    ColumnGroupName="Issuer">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblGrpID" runat="server" Text='<%# Eval("iss_grp_id") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="40px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Left" Width="40px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="iss_bnk_name" FilterControlWidth="85%" AutoPostBackOnFilter="true" HeaderText="Bank Name"
                                                    FilterControlAltText="Filter iss_bnk_name column" SortExpression="iss_bnk_name" DataField="iss_bnk_name"
                                                    ColumnGroupName="Issuer">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblBankAcc" runat="server" Text='<%# Eval("iss_bnk_name") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="iss_acc_num" FilterControlWidth="67%" AutoPostBackOnFilter="true" HeaderText="Account#" FilterControlAltText="Filter iss_acc_num column" SortExpression="iss_acc_num" DataField="iss_acc_num"
                                                    ColumnGroupName="Issuer">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblIssAcc" runat="server" Text='<%# Eval("iss_acc_num") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="65px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Left" Width="50px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="prov_amt" DataType="System.Decimal" AutoPostBackOnFilter="true"
                                                    FilterControlWidth="68%" FilterControlAltText="Filter prov_amt column" HeaderText="Amount" SortExpression="prov_amt" DataField="prov_amt">
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Right" Width="50px" VerticalAlign="Top" />
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblAmtCharged" runat="server" SkinID="NoBold" Width="68px" Text='<%# String.Format("{0:n2}", Eval("prov_amt")) %>'></asp:Label>
                                                    </ItemTemplate>
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="prov_tin" HeaderText="SSN/TIN" AutoPostBackOnFilter="true"
                                                    FilterControlWidth="67%" FilterControlAltText="Filter prov_tin column" SortExpression="prov_tin" DataField="prov_tin"
                                                    ColumnGroupName="Recipient">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblssn" runat="server" Text='<%# Eval("prov_tin") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Left" Width="50px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="prov_name" HeaderText="Name" AutoPostBackOnFilter="true"
                                                    FilterControlWidth="89%" FilterControlAltText="Filter prov_name column" SortExpression="prov_name" DataField="prov_name"
                                                    ColumnGroupName="Recipient">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblFirstName" runat="server" Text='<%# Eval("prov_name") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Left" Width="150px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="prov_bnk_name" FilterControlWidth="85%" AutoPostBackOnFilter="true" HeaderText="Bank Name" FilterControlAltText="Filter prov_bnk_name column" SortExpression="prov_bnk_name" DataField="prov_bnk_name"
                                                    ColumnGroupName="Recipient">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblBankAccName" runat="server" Text='<%# Eval("prov_bnk_name") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="prov_acc_num" FilterControlWidth="67%" AutoPostBackOnFilter="true" HeaderText="Account#" FilterControlAltText="Filter prov_acc_num column" SortExpression="prov_acc_num" DataField="prov_acc_num"
                                                    ColumnGroupName="Recipient">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblAccNum" runat="server" Text='<%# Eval("prov_acc_num") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Left" Width="50px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="creation_date" FilterControlWidth="68%" AutoPostBackOnFilter="true" HeaderText="Creation Date" FilterControlAltText="Filter creation_date column" SortExpression="creation_date" DataField="creation_date"
                                                    ColumnGroupName="Recipient">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblCreationDate" runat="server" Text='<%# Eval("creation_date", "{0:MM-dd-yyyy}") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Left" Width="50px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <telerik:RadListBox ID="rlbEFTRecord" runat="server" Style="display: none;"></telerik:RadListBox>
                                    <telerik:RadListBox ID="rlbComments" runat="server" Style="display: none;"></telerik:RadListBox>
                                </td>
                            </tr>

                        </table>
                        <table id="tblRequestPreviews" runat="server" width="100%" style="table-layout: fixed; margin-top: 42px; margin-left: 110px">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgApprovePreviews" runat="server" AutoGenerateColumns="false"
                                        AllowSorting="false" Width="1200px" Height="200px">
                                        <ClientSettings>
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <ClientEvents OnGridCreated="OnGridCreated" OnCommand="rgApprovePreviews_oncommand" OnRowDataBound="rgApprovePreviews_onRowDataBound" />
                                        </ClientSettings>
                                        <MasterTableView TableLayout="Fixed" AutoGenerateColumns="false" GroupLoadMode="Client" ClientDataKeyNames="chk_reg_id, eft_appr_req_id,iss_acc_num, iss_bnk_name, prov_amt, bnk_code, contact_person, contact_email, contact_phone_num, bnk_acc_id, comments" CommandItemDisplay="Top"
                                            AllowMultiColumnSorting="true">
                                            <CommandItemSettings AddNewRecordText="" />
                                            <CommandItemTemplate>
                                                <table width="100%">
                                                    <tr>
                                                        <td align="left">
                                                            <asp:Label ID="lblCSummary" runat="server" Text="Summary"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <NoRecordsTemplate>
                                                <div style="text-align: center">
                                                    There are no records to display
                                                </div>
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridBoundColumn HeaderText="Bank Name" DataField="iss_bnk_name"
                                                    HeaderStyle-Width="40px" ItemStyle-Width="50px">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                        Width="30px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Bank Code" DataField="bnk_code"
                                                    HeaderStyle-Width="30px" ItemStyle-Width="40px">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                        Width="30px" />
                                                    <ItemStyle HorizontalAlign="Left" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Account#" UniqueName="iss_acc_num" DataField="iss_acc_num"
                                                    HeaderStyle-Width="20px" ItemStyle-Width="30px">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                        Width="30px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="False" Width="30px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Amount" DataType="System.Decimal" UniqueName="prov_amt" DataField="prov_amt" DataFormatString="{0:n2}"
                                                    HeaderStyle-Width="30px" ItemStyle-Width="30px">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                        Width="30px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="False" Width="30px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Email" DataField="contact_email"
                                                    HeaderStyle-Width="30px" ItemStyle-Width="30px">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                        Width="30px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="False" Width="30px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn UniqueName="Comments" FilterControlWidth="88%" AutoPostBackOnFilter="true" HeaderText="Comments"
                                                    FilterControlAltText="Filter comments column" SortExpression="comments" DataField="comments">
                                                    <ClientItemTemplate>
                                                         <img id="imgRecordString" runat="server" ToolTip="View" src="../Picture/view.jpg"
                                                                 Width="18px" Height="18px" >
                                                         </img>
                                                    </ClientItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="20px" VerticalAlign="Middle" />
                                                    <ItemStyle HorizontalAlign="Center" Width="20px" VerticalAlign="Middle" />
                                                </telerik:GridTemplateColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                        <telerik:RadWindow ID="rwRecordString" runat="server" Title="Comments" VisibleStatusbar="false"
                            Width="750px" Height="200px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
                            KeepInScreenBounds="true" OnClientShow="rwRecordString_OnClientShow" OnClientClose="rwRecordString_OnClientClose">
                            <ContentTemplate>
                                <table id="tblRecordstring" runat="server">
                                    <tr>
                                        <td id="tdRecordStringText" valign="top" style="width: 400px" colspan="3" runat="server">
                                            <asp:TextBox ID="rtbComments" runat="server" TextMode="MultiLine" Width="700px" Height="105px"
                                                onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="4000"></asp:TextBox>
                                            <%--<telerik:RadTextBox ID="rtbComments" runat="server" TextMode="MultiLine"
                                                Width="700px" Height="105px" onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="4000">
                                            </telerik:RadTextBox>--%>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                        <table>
                            <tr>
                                <td>
                                    <telerik:RadWindow ID="rwDetails" runat="server" Modal="true" Title="Details" Behaviors="Move,Close"
                                        Width="655px" Height="250px" VisibleStatusbar="false" OnClientShow="rwDetails_OnClientShow">
                                        <ContentTemplate>
                                            <table id="tblDetails" runat="server" width="100%" style="table-layout: fixed;">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgEFTDetails" runat="server"
                                                            AllowSorting="false" Width="630px">
                                                            <ClientSettings>
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                <ClientEvents OnGridCreated="OnGridCreated" OnCommand="rgDetails_oncommand" />
                                                            </ClientSettings>
                                                            <MasterTableView ClientDataKeyNames="ChkRegId,AmountPaid" TableLayout="Fixed" DataKeyNames="ChkRegId,AmountPaid" AutoGenerateColumns="false">
                                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" />
                                                                <ItemStyle VerticalAlign="Top" />
                                                                <NoRecordsTemplate>
                                                                    <div style="text-align: center">
                                                                        There are no records to display
                                                                    </div>
                                                                </NoRecordsTemplate>
                                                                <Columns>
                                                                    <telerik:GridBoundColumn HeaderText="Claim Ref#" DataField="ClaimRef"
                                                                        HeaderStyle-Width="30px" ItemStyle-Width="30px">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Amount" DataType="System.Decimal" DataFormatString="{0:n2}" DataField="AmountPaid"
                                                                        HeaderStyle-Width="40px" ItemStyle-Width="30px">
                                                                        <ItemStyle HorizontalAlign="Right" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Patient Name " UniqueName="PatName" DataField="PatName"
                                                                        HeaderStyle-Width="60px" ItemStyle-Width="30px">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="MemberID" UniqueName="MemberId" DataField="MemberId"
                                                                        HeaderStyle-Width="30px" ItemStyle-Width="30px">
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                        <asp:HiddenField ID="hfSelDate" runat="server" />
                                                        <asp:HiddenField ID="hfDate" runat="server" />
                                                        <asp:HiddenField ID="hfChkRegId" runat="server" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </ContentTemplate>
                                    </telerik:RadWindow>
                                </td>
                            </tr>
                        </table>
                        <asp:Button ID="btnEFTBatch" runat="server" Style="display: none;" />
                        <asp:Button ID="btnEFTUndoBatch" runat="server" Style="display: none;" />
                        <asp:HiddenField ID="hfBatID" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
