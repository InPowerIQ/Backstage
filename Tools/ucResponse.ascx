<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucResponse.ascx.vb" Inherits="Tools_ucResponse" %>
<telerik:RadAjaxLoadingPanel ID="ralpResponse" runat="server">
</telerik:RadAjaxLoadingPanel>
<style>
    .RadInput textarea.riTextBox {
        height: 10px;
    }
</style>
<telerik:RadScriptBlock ID="rsbResponse" runat="server">
    <script type="text/javascript">
        var tblRespAttachHt = 0;
        var rgRespAttachHt = 0;
        function imgRespHist_OnClientClick(sender) {
            BindResType();
            return false;
        }

        function BindResType() {
            $find("<%= ralpResponse.ClientID %>").show("<%= rgCallResponse.ClientID %>");
            var rgCallResponse = $find("<%= rgCallResponse.ClientID %>").get_masterTableView();
            wsPreAuthQueue.GetResponseType(document.getElementById("<%= hfAdsPreAutQueTxnId.ClientID %>").value, rgCallResponse.get_sortExpressions().toString(), GetCallSuccess, GetCallFailure);
        }

        function GetCallSuccess(ResponseList) {
            var rgCallResponse = $find("<%= rgCallResponse.ClientID %>").get_masterTableView();
            if (ResponseList.length > 0) {
                if (ResponseList[0].ErrMsg == "SUCCESS") {
                    rgCallResponse.set_virtualItemCount(ResponseList[0].RowCount);
                    rgCallResponse.set_pageSize(ResponseList[0].RowCount);
                    rgCallResponse.set_dataSource(ResponseList);
                    rgCallResponse.dataBind();                    
                    $find("<%= rwResponseType.ClientID  %>").show();
                }
                else {
                    alert(ResponseList[0].ErrMsg);
                }
            }
            else {
                EmptyGrid();
            }
            $find("<%= ralpResponse.ClientID %>").hide("<%= rgCallResponse.ClientID %>");
        }

        function GetCallFailure() {
            $find("<%= ralpResponse.ClientID %>").hide("<%= rgCallResponse.ClientID %>");
            alert("Problem in getting History. Please contact Administrator.")
        }

        function rgCallResponse_OnRowDataBound(sender, args) {            
            var description = args.get_dataItem()["description"];
            var lnkViewAttachments = args.get_item().findElement("lnkViewAttachments");
            if (description == "Sent Medical Records") {
                lnkViewAttachments.style.display = "";
            }
            else {
                lnkViewAttachments.style.display = "none";
            }                
        }

        function rgCallResponse_OnCommand(sender, args) {
            args.set_cancel(true);
            if (args.get_commandName() == "Sort") {
                BindResType();
            }
        }

        function EmptyGrid() {
            $find("<%=rgCallResponse.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%=rgCallResponse.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwResponseType.ClientID  %>").show();
            return false;
        }

        function rgCallResponse_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (scrollArea != null) {
                if (300 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgCallResponse.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgCallResponse.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = "280px";
                    $find("<%= rgCallResponse.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgCallResponse.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }
        }

        function rwResponseType_OnClientShow(sender, args) {
            rgCallResponse_GridCreated($find("<%= rgCallResponse.ClientID %>"), '');
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        // Added by Jeyashree on 24-Sep-2015
        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        //Added by Rajaganapathy P For Fax and email option
        function rcbOutBoundTypes_OnClientSelectedIndexChanged(sender, args) {
            var rcbOutBoundType = $find("<%= rcbOutBoundType.ClientID %>").get_value();

            if (document.getElementById("<%= hfFaxMailSplit.ClientID %>").value != null) {
                var Faxmail = document.getElementById("<%= hfFaxMailSplit.ClientID %>").value;
                var Address1, address2, city, zip, state, carrname, fax;

                carrname = Faxmail.split("|")[0];
                fax = Faxmail.split("|")[1];
                Address1 = Faxmail.split("|")[2];
                address2 = Faxmail.split("|")[3];
                city = Faxmail.split("|")[4];
                state = Faxmail.split("|")[5];
                zip = Faxmail.split("|")[6];

                if (carrname == "null" || carrname == undefined) {
                    carrname = "";
                }
                if (fax == "null" || fax == undefined) {
                    fax = "";
                }
                if (Address1 == "null" || Address1 == undefined) {
                    Address1 = "";
                }
                if (address2 == "null" || address2 == undefined) {
                    address2 = "";
                }
                if (city == "null" || city == undefined) {
                    city = "";
                }
                if (state == "null" || state == undefined) {
                    state = "";
                }
                if (zip == "null" || zip == undefined) {
                    zip = "";
                }
            }

            if (rcbOutBoundType == "FAX") {
                document.getElementById("<%= tdrcbOutBoundTypes.ClientID %>").style.width = "77px";

                document.getElementById("<%= tdMail.ClientID %>").style.display = "none";
                document.getElementById("<%= tdFax.ClientID %>").style.display = "";
                document.getElementById("<%= tdrbPreview.ClientID %>").style.width = "80px";
                document.getElementById("<%= tdFax.ClientID %>").style.width = "515px";

                $find("<%= rtbFax.ClientID %>").set_value(fax);
                $find("<%= rtbCarName.ClientID %>").set_value("");
                $find("<%= rtbAttention.ClientID %>").set_value("");
                $find("<%= rtbAddress1.ClientID %>").set_value("");
                $find("<%= rtbAddr2.ClientID %>").set_value("");
                $find("<%= rtbCity.ClientID %>").set_value("");
                $find("<%= rtbState.ClientID %>").set_value("");
                $find("<%= rtbCarrZip.ClientID %>").set_value("");
            }
            else if (rcbOutBoundType == "MAIL") {
                document.getElementById("<%= tdrcbOutBoundTypes.ClientID %>").style.width = "77px";
                document.getElementById("<%= tdFax.ClientID %>").style.display = "none";
                document.getElementById("<%= tdMail.ClientID %>").style.display = "";
                document.getElementById("<%= tdMail.ClientID %>").style.width = "490px";
                document.getElementById("<%= tdrbPreview.ClientID %>").style.width = "95px";

                $find("<%= rtbFax.ClientID %>").set_value("");
                $find("<%= rtbFaxAttention.ClientID %>").set_value("");
                $find("<%= rtbCarName.ClientID %>").set_value(carrname);
                $find("<%= rtbAddress1.ClientID %>").set_value(Address1);
                $find("<%= rtbAddr2.ClientID %>").set_value(address2);
                $find("<%= rtbCity.ClientID %>").set_value(city);
                $find("<%= rtbState.ClientID %>").set_value(state);
                $find("<%= rtbCarrZip.ClientID %>").set_value(zip);
                showmail();
            }
            else {
                document.getElementById("<%= tdrbPreview.ClientID %>").style.width = "420px";
                document.getElementById("<%= tdMail.ClientID %>").style.display = "none";
                document.getElementById("<%= tdFax.ClientID %>").style.display = "none";
            }
        }

        function rtbMailtoAddress_OnClick(sender) {
            $find("<%= rwMailTo.ClientID %>").show();
            $find("<%= rtbCarName.ClientID %>").focus();
            return false;
        }

        function rbMailClose_OnClick(sender, args) {
            showmail();
            $find("<%= rwMailTo.ClientID %>").close();
        }

        function showmail() {
            var MailAddress = "";

            var rtbCarName = (($find("<%= rtbCarName.ClientID %>").get_value() != "") ? "| " + $find("<%= rtbCarName.ClientID %>").get_value() : "");
            var rtbAttention = (($find("<%= rtbAttention.ClientID %>").get_value() != "") ? "| " + $find("<%= rtbAttention.ClientID %>").get_value() : "");
            var rtbAddress1 = (($find("<%= rtbAddress1.ClientID %>").get_value() != "") ? "| " + $find("<%= rtbAddress1.ClientID %>").get_value() : "");
            var rtbAddr2 = (($find("<%= rtbAddr2.ClientID %>").get_value() != "") ? "| " + $find("<%= rtbAddr2.ClientID %>").get_value() : "");
            var rtbCity = (($find("<%= rtbCity.ClientID %>").get_value() != "") ? "| " + $find("<%= rtbCity.ClientID %>").get_value() : "");
            var rtbState = (($find("<%= rtbState.ClientID %>").get_value() != "") ? "| " + $find("<%= rtbState.ClientID %>").get_value() : "");
            var rtbCarrZip = (($find("<%= rtbCarrZip.ClientID %>").get_value() != "") ? "| " + $find("<%= rtbCarrZip.ClientID %>").get_value() : "");

            MailAddress = rtbCarName + rtbAttention + rtbAddress1 + rtbAddr2 + rtbCity + rtbState + rtbCarrZip;
            $find("<%= rtbMailtoAddress.ClientID %>").set_value(MailAddress.substring(2));
        }

        function imgAtttachment_OnClientClick(sender, args) {
            if ($find("<%= rgAttachDocument.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgAttachDocument.ClientID%>").get_masterTableView()) == false)
                BindEmptyAttachDocument();
            else
                rgAttachDocument_OnGridCreated($find("<%= rgAttachDocument.ClientID%>"), '');
            var attachTitle = "Attachments for PreAuth -" + " / Student: " + document.getElementById("ucPreAuthCueCard_hfStudName").value + " / School: " + document.getElementById("ucPreAuthCueCard_rwPreAuthCue_C_hfSchoolName").value + " / Injury ID - " + document.getElementById("ucPreAuthCueCard_rwPreAuthCue_C_hfInjuryId").value;
            $find("<%= rwRespAttachments.ClientID%>").set_title(attachTitle);
            $find("<%= rwRespAttachments.ClientID%>").show();
            return false;
        }

        function lnkViewAttachments_OnClientClick(sender, args) {
            var rowIndex = sender.parentElement.parentElement.rowIndex - 1;
            var AdsPreAuthCallRespId = $find("<%= rgCallResponse.ClientID%>").get_masterTableView().get_dataItems()[rowIndex].getDataKeyValue("ads_pre_auth_call_resp_id");            
            imgViewAttachments(AdsPreAuthCallRespId);
            return false;
        }

        function rcbRespStatus_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_text() == "Sent Medical Records" || sender.get_text() == "Followup") {                
                $find("<%= rdpFollowupDate.ClientID %>")._dateInput._textBoxElement.readOnly = false;
                $find("<%= rdpFollowupDate.ClientID %>")._dateInput.Owner._popupButton.style.display = "";
                document.getElementById("<%= lblFollowupDate.ClientID %>").style.display = "";                
            }
            else {
                $find("<%= rdpFollowupDate.ClientID %>")._dateInput._textBoxElement.readOnly = true;
                $find("<%= rdpFollowupDate.ClientID %>")._dateInput.Owner._popupButton.style.display = "none";
                $find("<%= rdpFollowupDate.ClientID %>").set_selectedDate(null);
                document.getElementById("<%= lblFollowupDate.ClientID %>").style.display = "none";
            }
            if (sender.get_text() == "Sent Medical Records") {
                wsPreAuthQueue.GetCoverSheetCount(document.getElementById("<%= hfProviderGrp.ClientID %>").value, GetCoverSheetCountSuccess, RunCoverSheetReportFailure);
            }
            else {
                $find("<%= rtbContactName.ClientID%>").set_value("");
                $find("<%= rdpStartDateofAuthorization.ClientID%>").set_selectedDate(null);
                $find("<%= rtbPendAuthNum.ClientID%>").set_value("");
                $find("<%= rntbRequestedVisitCount.ClientID%>").set_value("");
                document.getElementById("<%= trOutBoundType.ClientID %>").style.display = "none";
                $find("<%= rcbOutBoundType.ClientID %>").findItemByText("Select").select();
                $find("<%= rbPreviewMR.ClientID %>").set_visible(false);
                $find("<%= rcbProviders.ClientID%>").clearSelection();
                $find("<%= rcbProviders.ClientID%>").get_items().clear();
                document.getElementById("<%= trCoversheetEditableColumns.ClientID%>").style.display = "none";
                if ($find("<%= rgAttachDocument.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgAttachDocument.ClientID%>").get_masterTableView())) {
                    document.getElementById("<%= hfFilename.ClientID %>").value = "";
                    tblRespAttachHt = 0;
                    rgRespAttachHt = 0;
                    ClearBatchEditingChanges($find("<%= rgAttachDocument.ClientID %>"));
                    BindEmptyAttachDocument();
                }
            }
            lblrtbAuthNumber();
        }

        function GetCoverSheetCountSuccess(result) {
            if (result.split("|")[0] == "SUCCESS") {
                if (result.split("|")[1] == "Y") {
                    document.getElementById("<%= trOutBoundType.ClientID %>").style.display = "";
                    $find("<%= rbPreviewMR.ClientID %>").set_visible(true);
                    document.getElementById("<%= tdrcbOutBoundTypes.ClientID %>").style.width = "90px";
                    document.getElementById("<%= tdrbPreview.ClientID %>").style.width = "406px";
                    $find("<%= rcbProviders.ClientID%>").requestItems();
                    document.getElementById("<%= trCoversheetEditableColumns.ClientID%>").style.display = "";
                }
                else {
                    alert("You cannot send Fax/Mail without health center's address type as PRACTICE");
                    $find("<%= rcbRespStatus.ClientID%>").findItemByText("Select").select();
                }
                return false;
            }
        }

        function rbPreviewMR_OnClientClicking(sender, args) {            
            if ($find("<%= rcbProviders.ClientID%>").get_value() == "") {
                alert("Please select Provider");
                return false;
            }
            if ($find("<%= rtbContactName.ClientID%>").get_value() == "") {
                alert("Please enter Contact Name");
                return false;
            }

            if ($find("<%= rdpStartDateofAuthorization.ClientID%>").get_selectedDate() == null) {
                alert("Please select Start Date of Authorization");
                return false;
            }

            if ($find("<%= rntbRequestedVisitCount.ClientID%>").get_value() == "") {
                alert("Please enter Requested Visit Count");
                return false;
            }

            $find("<%= ralpResponse.ClientID %>").show("<%= rgCallResponse.ClientID %>");
            wsPreAuthQueue.GetPreauthAttachmentType(document.getElementById("<%= hfStuId.ClientID %>").value, GetPreauthAttachmentTypeSuccess, GetPreauthAttachmentTypeFailure);
        }

        function GetPreauthAttachmentTypeSuccess(result) {
            if (result.split("|")[0] == "SUCCESS") {
                wsPreAuthQueue.ExportPreauthAttachment(result.split("|")[1], ExportPreauthAttachmentSuccess, GetPreauthAttachmentTypeFailure);
            }
            else {
                alert(result.split("|")[1]);
            }
            return false;
        }

        function GetPreauthAttachmentTypeFailure(result) {
            $find("<%= ralpResponse.ClientID %>").hide("<%= rgCallResponse.ClientID %>");
            alert(result.get_message());
        }

        function ExportPreauthAttachmentSuccess(result) {
            var GrpLogoFilename = "";
            GrpLogoFilename = '<%= Session("blob_dir") %>' + result;
            var paramlist = "+P_INJ_INC_ID=" + document.getElementById("<%= hfMedRecInjuryID.ClientID %>").value + "+P_SHOW_PROV_ATT_FLAG=Y" + "+P_PM_RES_ID=" + document.getElementById("<%= hfPMResId.ClientID %>").value +
                "+P_STU_INS_INFO_ID=" + document.getElementById("<%= hfStuInsInfoID.ClientID %>").value + "+P_CONTACT_NAME=" + $find("<%= rtbContactName.ClientID%>").get_value() +
                "+P_START_DATE_AUTH=" + $find("<%= rdpStartDateofAuthorization.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+P_PENDING_AUTH_NUMBER=" + $find("<%= rtbPendAuthNum.ClientID%>").get_value() +
                "+P_REQ_VISIT_COUNT=" + $find("<%= rntbRequestedVisitCount.ClientID%>").get_value() + "+P_SHOW_COVERSHEET_FLAG=Y" + "+P_MED_REC_FLAG=Y" + "+P_ADD_PATH=N" + "+P_GRP_IMAGE=" + GrpLogoFilename;
            wsPreAuthQueue.RunCoverSheetReport(paramlist, "PreAuthCoverSheet", RunCoverSheetReportSuccess, RunCoverSheetReportFailure);
            return false;
        }

        function RunCoverSheetReportSuccess(retval) {
            if (retval.split("|")[0] == "SUCCESS") {
                document.getElementById("<%= hfRespParam.ClientID %>").value = retval.split("|")[1];
                $find("<%=rbRespFile.ClientID%>").click();
            }
            else {
                alert(retval.split("|")[0]);
            }
            $find("<%= ralpResponse.ClientID %>").hide("<%= rgCallResponse.ClientID %>");
            return false;
        }

        function RunCoverSheetReportFailure(result) {
            $find("<%= ralpResponse.ClientID %>").hide("<%= rgCallResponse.ClientID %>");
            alert(result.get_message());
        }

        function rcbProviders_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["grp_id"] = document.getElementById("<%= hfProviderGrp.ClientID %>").value;
        }

        function rcbProviders_OnClientDropDownClosed(sender, args) {
            document.getElementById("<%= hfPMResId.ClientID %>").value = $find("<%= rcbProviders.ClientID %>").get_value();
        }

        function rcbProviders_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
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
                            alert("Problem in getting Groups. Please contact administrator");
                            return false;
                        }
                    }
                }
                if (sender.get_items().get_count() == 1) {
                    sender.get_items().getItem(0).select();
                    sender.hideDropDown();
                    document.getElementById("<%= hfPMResId.ClientID %>").value = $find("<%= rcbProviders.ClientID %>").get_value();
                }
            }
        }

        function BindEmptyAttachDocument() {
            var rgAttachDocument = $find("<%= rgAttachDocument.ClientID %>").get_masterTableView();
            rgAttachDocument.clearSelectedItems();
            rgAttachDocument.set_dataSource(new Array());
            rgAttachDocument.dataBind();
            $find("<%= rwRespAttachments.ClientID %>").set_height(150);
        }

        function rgAttachDocument_OnGridCreated() {
            if ($find("<%= rgAttachDocument.ClientID %>") != null) {
                var dataHeight = 0;
                var rgAttachDocument = $find("<%= rgAttachDocument.ClientID %>");
                var scrollArea = rgAttachDocument.GridDataDiv;
                var provdecidedHt = 250;
                if (provdecidedHt < 50)
                    provdecidedHt = 50;

                if (scrollArea != null) {
                    if (rgRespAttachHt == 0)
                        dataHeight = rgAttachDocument.get_masterTableView().get_element().clientHeight;
                    else
                        dataHeight = rgRespAttachHt;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        rgAttachDocument.GridHeaderDiv.style.marginRight = "0px";
                        rgAttachDocument.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        rgAttachDocument.GridHeaderDiv.style.marginRight = "17px";
                        rgAttachDocument.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }

                if ($find("<%= rwRespAttachments.ClientID %>") != null) {
                    if (tblRespAttachHt == 0)
                        $find("<%= rwRespAttachments.ClientID %>").set_height(document.getElementById("<%= tblRespAttachments.ClientID %>").clientHeight + 50);
                    else
                        $find("<%= rwRespAttachments.ClientID %>").set_height(tblRespAttachHt + 50);
                }

            }
        }

        function ibAddAttachDoc_OnClientClick(sender) {
            $find("<%= rwAttachDocument.ClientID%>").show();
            return false;
        }

        function validateRadUpload(source, e) {
            e.IsValid = false;
            var ruAttachment = source.id.split("cvAttachment")[0] + "ruAttachment";
            var upload = $find(ruAttachment);
            e.IsValid = upload.getUploadedFiles().length != 0;
        }

        function ruAttachment_OnClientFileUploadFailed(sender, args) {
            alert("Problem while uploading. Please contact Administrator");
        }

        function rbAddAttach_OnClientClicking(sender, args) {
            ValidatorEnable(document.getElementById("<%= rfvAttDesc.ClientID %>"), true);
            if ($find("<%= rtbDesc.ClientID %>").get_value() == "") {
                args.set_cancel(true);
                return false;
            }
            else if ($find("<%= ruAttachment.ClientID %>").getUploadedFiles().length == 0) {
                alert("Please upload attachment");
                args.set_cancel(true);
                return false;
            }
            else if ($find("<%= ruAttachment.ClientID %>").getUploadedFiles()[0].length > 60) {
                alert("This file name including extension ( has " + $find("<%= ruAttachment.ClientID %>").getUploadedFiles()[0].length + " characters ) exceeds the allowed length of 60 characters.  Please fix the file name to attach.");
                args.set_cancel(true);
                return false;
            }
            else {
                tblRespAttachHt = 0;
                rgRespAttachHt = 0;
                document.getElementById("<%= hfblobfile.ClientID %>").value = "Y";
            }
        }

        function BindAddAttachments() {
            document.getElementById("<%= hfblobfile.ClientID %>").value = "N";
            var hfFilename;
            hfFilename = document.getElementById("<%= hfFilename.ClientID %>").value;
            att_type = "OB_PREAUTH";
            att_desc = hfFilename.split("|")[0];
            att_filenmae = hfFilename.split("|")[1];
            $find("<%= rgAttachDocument.ClientID  %>").get_batchEditingManager().addNewRecord($find("<%= rgAttachDocument.ClientID %>").get_masterTableView());
            rgAttachDocument_OnGridCreated($find("<%= rgAttachDocument.ClientID%>"), '');
            $find("<%= rwAttachDocument.ClientID %>").close();
        }

        function rgAttachDocument_OnBatchEditOpened(sender, args) {
            args.get_cell().style.backgroundColor = "#FFFF99";
            args.get_row().style.backgroundColor = "#FFFF99";
            args.get_row().style.backgroundImage = "none";

            if (args.get_row().id.split("__")[1] < 0) {  // Insert 
                if (args.get_columnUniqueName() == "att_type") {
                    var lbatt_type = $telerik.findElement(args.get_cell(), "lbatt_type")
                    if (lbatt_type.innerHTML == "") {
                        lbatt_type.innerHTML = att_type;
                        att_type = null;
                    }
                }
                if (args.get_columnUniqueName() == "att_description") {
                    var lbatt_description = $telerik.findElement(args.get_cell(), "lbatt_description")
                    if (lbatt_description.innerHTML == "") {
                        lbatt_description.innerHTML = att_desc;
                        att_desc = null;
                    }
                }
                if (args.get_columnUniqueName() == "att_filename") {
                    var lbatt_filename = $telerik.findElement(args.get_cell(), "lbatt_filename")
                    if (lbatt_filename.innerHTML == "") {
                        lbatt_filename.innerHTML = att_filenmae;
                        att_filenmae = null;
                    }
                }
            }
        }

        function rgAttachDocument_OnBatchEditClosed(sender, args) {
            rgAttachDocument_OnGridCreated($find("<%= rgAttachDocument.ClientID%>"), '');
        }

        function ClearBatchEditingChanges(sender) {
            AttachDocXML = "";
            sender.get_batchEditingManager()._changes = {};
            $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
            sender.repaint();
            return false;
        }

        function rbCancelAttach_OnClientClicked(sender, args) {
            $find("<% = rwAttachDocument.ClientID%>").close();
        }

        function rwAttachDocument_OnClientClose(sender, args) {
            $find("<%= rtbDesc.ClientID %>").set_value("");
            $find("<%= ruAttachment.ClientID %>").deleteFileInputAt(0);
            ValidatorEnable(document.getElementById("<%= rfvAttDesc.ClientID %>"), false);
        }

        function rwRespAttachments_OnClientBeforeClose() {
            tblRespAttachHt = document.getElementById("<%= tblRespAttachments.ClientID %>").clientHeight;
            rgRespAttachHt = $find("<%= rgAttachDocument.ClientID%>").get_masterTableView().get_element().clientHeight;
        }

    </script>
</telerik:RadScriptBlock>

<fieldset style="padding-bottom: 0px; padding-top: 0px">
    <legend>
        <table>
            <tr>
                <td>
                    <asp:Label ID="lblRespInfo" runat="server" Text="Response Info: "></asp:Label>
                </td>
            </tr>
        </table>
    </legend>
    <table>
        <tr>
            <td style="width: 85px; vertical-align: top">
                <asp:Label ID="lblRespType" Text="Response Type:" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
            </td>
            <td style="width: 193px; vertical-align: top">
                <telerik:RadComboBox ID="rcbRespStatus" runat="server" Width="175px" DataSourceID="sdsRespStatus"
                    DataTextField="description" DataValueField="res_typ_id" TabIndex="50" AppendDataBoundItems="true"
                    Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                    OnClientSelectedIndexChanged="rcbRespStatus_OnClientSelectedIndexChanged">
                    <Items>
                        <telerik:RadComboBoxItem Text="Select" Value="" Selected="true" />
                    </Items>
                </telerik:RadComboBox>
                <asp:Label ID="lblRespStatusMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
            </td>
            <td style="width: 83px; vertical-align: top; padding-left: 1px;">
                <asp:Label ID="lblFollowDate" runat="server" Text="FollowUp Date:" SkinID="clsPreauthlblFont"></asp:Label>
            </td>
            <td style="width: 115px; vertical-align: top; white-space: nowrap">
                <telerik:RadDatePicker ID="rdpFollowupDate" runat="server" DateInput-DateFormat="MM-dd-yyyy" Width="100px">
                    <DateInput ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="51" runat="server">
                    </DateInput>
                </telerik:RadDatePicker>
                <asp:Label ID="lblFollowupDate" runat="server" Text="*" ForeColor="Red" Style="display: none;"></asp:Label>
            </td>
            <td style="width: 120px; vertical-align: top">
                <asp:Label ID="lblRefNumber" runat="server" Text="Reference Number:" SkinID="clsPreauthlblFont"></asp:Label>
            </td>
            <td style="width: 155px; vertical-align: top">
                <telerik:RadTextBox ID="rtbReferenceNum" runat="server" MaxLength="20" TabIndex="52" onkeydown="PreventBackSpaceTemp(this, event);"
                    SkinID="clsPreAuthrtbFont" Width="140px" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadTextBox>
            </td>
            <td>
                <asp:ImageButton ID="imgRespHist" Width="20px" Height="20px" runat="server" ImageUrl="~/Picture/History.jpg"
                    CommandName="ViewCueCard" OnClientClick="return imgRespHist_OnClientClick(this);"
                    ToolTip="View Response History" />
            </td>
        </tr>
        <tr id="trCoversheetEditableColumns" runat="server" style="display: none; vertical-align: top">
            <td style="width: 200px; vertical-align: top">
                <asp:Label ID="lblContactName" runat="server" Text="Contact Name:" SkinID="clsPreauthlblFont"></asp:Label>
            </td>
            <td id="tdrtbContactName" style="width: 235px; vertical-align: top">
                <telerik:RadTextBox ID="rtbContactName" runat="server" TabIndex="53"
                    SkinID="clsPreAuthrtbFont" Width="175px" MaxLength="80" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadTextBox>
                <asp:Label ID="lblContactNameMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
            </td>
            <td style="width: 110px; vertical-align: top; padding-left: 1px">
                <asp:Label ID="lblStartDateofAuthorization" runat="server" Text="Start Date of Authorization:" SkinID="clsPreauthlblFont"></asp:Label>
            </td>
            <td id="tdrdpStartDateofAuthorization" style="width: 150px; vertical-align: top; white-space: nowrap">
                <telerik:RadDatePicker ID="rdpStartDateofAuthorization" runat="server" DateInput-DateFormat="MM-dd-yyyy" Width="100px">
                    <DateInput ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="54" runat="server">
                    </DateInput>
                </telerik:RadDatePicker>
                <asp:Label ID="lblStartDateofAuthorizationMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
            </td>
            <td style="width: 270px; vertical-align: top">
                <asp:Label ID="lblPendAuthNum" runat="server" Text="Pending Authorization / Case Number:" SkinID="clsPreauthlblFont"></asp:Label>
            </td>
            <td style="width: 200px; vertical-align: top">
                <telerik:RadTextBox ID="rtbPendAuthNum" runat="server" MaxLength="20" TabIndex="55" SkinID="clsPreAuthrtbFont" onkeydown="PreventBackSpaceTemp(this, event);"
                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="140px">
                </telerik:RadTextBox>
            </td>
            <td style="width: 180px; vertical-align: top">
                <asp:Label ID="lblRequestedVisitCount" runat="server" Text="Requested Visit Count:" SkinID="clsPreauthlblFont"></asp:Label>
            </td>
            <td id="tdrntbRequestedVisitCount" style="vertical-align: top; width: 260px;">
                <telerik:RadNumericTextBox ID="rntbRequestedVisitCount" runat="server" MaxLength="10" TabIndex="56" onkeydown="PreventBackSpaceTemp(this, event);"
                    SkinID="clsPreAuthrtbFont" Width="80px" ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-DecimalDigits="0">
                </telerik:RadNumericTextBox>
                <asp:Label ID="lblRequestedVisitCountMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
            </td>
        </tr>
    </table>
    <table>
        <tr id="trOutBoundType" runat="server" valign="top" style="display: none">
            <td style="width: 90px; vertical-align: top;">
                <asp:Label ID="lblOutboundType" runat="server" Text="OutBound Type:" SkinID="clsPreauthlblFont"></asp:Label>
            </td>
            <td id="tdrcbOutBoundTypes" runat="server" valign="top">
                <telerik:RadComboBox ID="rcbOutBoundType" runat="server" Width="60px"
                    OnClientSelectedIndexChanged="rcbOutBoundTypes_OnClientSelectedIndexChanged" TabIndex="57"
                    SkinID="clsPreAuthrtbFont">
                    <Items>
                        <telerik:RadComboBoxItem Text="Select" Value="Select" Selected="true" />
                        <telerik:RadComboBoxItem Text="Fax" Value="FAX" />
                        <telerik:RadComboBoxItem Text="Mail" Value="MAIL" />
                    </Items>
                </telerik:RadComboBox>
                <asp:Label ID="lblrcbOutBoundType" runat="server" Text="*" ForeColor="Red"></asp:Label>
            </td>
            <td id="tdFax" runat="server" style="display: none">
                <table>
                    <tr>
                        <td valign="top" id="tdlblFax" runat="server" style="width: 23px; white-space: nowrap">
                            <asp:Label ID="lblFax" runat="server" Text="Fax#" SkinID="clsPreauthlblFont"></asp:Label>
                        </td>
                        <td valign="top" id="tdrtbFax" runat="server" style="width: 158px">
                            <telerik:RadMaskedTextBox ID="rtbFax" runat="server" Width="140px" Mask="(###)###-####"
                                SkinID="clsPreAuthrtbFont" Height="20px" TabIndex="58" RoundNumericRanges="false"
                                ZeroPadNumericRanges="true" ClientEvents-OnKeyPress="RestrictEnterKey" NumericRangeAlign="Left"
                                AllowEmptyEnumerations="false">
                            </telerik:RadMaskedTextBox>
                            <asp:Label ID="lblFaxStar" runat="server" Text="*" ForeColor="Red" SkinID="clsPreauthlblFont"></asp:Label>
                        </td>
                        <td id="tblblAttention" valign="top" runat="server" style="width: 50px; white-space: nowrap">
                            <asp:Label ID="lblFaxAttention" runat="server" Text="Attention:" SkinID="clsPreauthlblFont"></asp:Label>
                        </td>
                        <td id="tdrtbAttention" valign="top" runat="server" style="width: 0px">
                            <telerik:RadTextBox ID="rtbFaxAttention" runat="server" Width="250px" MaxLength="60"
                                SkinID="clsPreAuthrtbFont" TabIndex="59" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                </table>
            </td>
            <td id="tdMail" valign="top" runat="server" style="display: none;">
                <telerik:RadTextBox ID="rtbMailToAddress" Width="470px" ReadOnly="true" runat="server"
                    TextMode="MultiLine" OnClick="Javascript:return rtbMailtoAddress_OnClick(this);"
                    TabIndex="60" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                    Height="20px">
                </telerik:RadTextBox>
            </td>
            <td style="width: 63px">
                <asp:Label ID="lblProviders" runat="server" Text="Provider:"></asp:Label>
            </td>
            <td runat="server" valign="top" style="width: 158px">
                <telerik:RadComboBox ID="rcbProviders" runat="server" DataValueField="pm_res_id" OnClientItemsRequesting="rcbProviders_OnClientItemsRequesting"
                    DataTextField="prov_name" Width="145px" DropDownWidth="200px" AutoPostBack="false" AppendDataBoundItems="true" OnClientDropDownClosed="rcbProviders_OnClientDropDownClosed"
                    EnableLoadOnDemand="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="false" OnClientItemsRequested="rcbProviders_OnClientItemsRequested"
                    MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                    <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetProvidersList">
                    </WebServiceSettings>
                    <ClientItemTemplate>
                    <table>
                        <tr>
                            <td align="left" width="150px">
                                #= Text #
                            </td>                              
                        </tr>
                    </table>
                    </ClientItemTemplate>
                </telerik:RadComboBox>
                <asp:Label ID="Label1" runat="server" Text="*" ForeColor="Red"></asp:Label>
            </td>
            <td id="tdrbPreview" runat="server" valign="top">
                <telerik:RadButton ID="rbPreviewMR" runat="server" Text="Preview" Width="80px" TabIndex="61"
                    OnClientClicking="rbPreviewMR_OnClientClicking" AutoPostBack="false" SkinID="clsPreAuthrtbFont">
                </telerik:RadButton>
            </td>
            <td valign="top" id="tdAttCorres" runat="server">
                <asp:ImageButton ID="imgAtttachment" runat="server" ImageUrl="~/Picture/paper_clip.png"
                    OnClientClick="return imgAtttachment_OnClientClick(this);" ToolTip="Attachments"
                    Width="18px" Height="18px" />
            </td>
        </tr>
    </table>
    <table>
        <tr>
            <td valign="top" style="width: 85px;">
                <asp:Label ID="lblRespComments" runat="server" Text="Caller Notes:" SkinID="clsPreauthlblFont"></asp:Label>
            </td>
            <td valign="top" colspan="6">
                <telerik:RadTextBox ID="rtbRespComments" runat="server" TextMode="MultiLine" Height="30px"
                    TabIndex="62" Width="872px">
                </telerik:RadTextBox>
                <asp:Label ID="lblRespCommentMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
            </td>
        </tr>
    </table>
    <asp:SqlDataSource ID="sdsRespStatus" runat="server" ProviderName="System.Data.OracleClient"
        SelectCommand="SELECT
          rt.res_typ_id
          , rt.description
FROM
         response_types rt
WHERE
        rt.res_typ_code != 'REMINDER'
ORDER BY
        rt.description
"></asp:SqlDataSource>
</fieldset>
<asp:HiddenField ID="hfAdsPreAutQueTxnId" runat="server" />
<asp:HiddenField ID="hfAddressInfo" runat="server" />
<asp:HiddenField ID="hfCarrierName" runat="server" />
<asp:HiddenField ID="hfFaxMailSplit" runat="server" />
<asp:HiddenField ID="hfOwner" runat="server" />
<asp:HiddenField ID="hfMedRecInjuryID" runat="server" />
<asp:HiddenField ID="hfRespParam" runat="server" />
<asp:HiddenField ID="hfProviderGrp" runat="server" />
<asp:HiddenField ID="hfPMResId" runat="server" />
<asp:HiddenField ID="hfStuId" runat="server" />
<asp:HiddenField ID="hfStuInsInfoID" runat="server" />
<asp:HiddenField ID="hfblobfile" runat="server" Value="N"></asp:HiddenField>
<asp:HiddenField ID="hfFilename" runat="server" />
<telerik:RadButton ID="rbRespFile" runat="server" Style="display: none;">
</telerik:RadButton>
<telerik:RadWindow ID="rwResponseType" Title="View Response History" runat="server" AutoSize="true"
    Width="420px" Height="350px" Behaviors="Close, Move" Modal="true" VisibleStatusbar="false"
    DestroyOnClose="true" KeepInScreenBounds="true" OnClientShow="rwResponseType_OnClientShow">
    <ContentTemplate>
        <table id="tblResponseType" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCallResponse" runat="server" AutoGenerateColumns="false" AllowSorting="true" PageSize="100"
                        Width="950px">
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnCommand="rgCallResponse_OnCommand" OnGridCreated="rgCallResponse_GridCreated" OnRowDataBound="rgCallResponse_OnRowDataBound" />
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" DataKeyNames="Caller" ClientDataKeyNames="ads_pre_auth_call_resp_id">
                            <NoRecordsTemplate>
                                <div style="text-align: center">
                                    There are no records to display
                                </div>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridBoundColumn HeaderText="User" UniqueName="Caller" DataField="Caller" SortExpression="Caller"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Response Type" UniqueName="description" DataField="description" SortExpression="description"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Provider Name" UniqueName="prov_name" DataField="prov_name" SortExpression="prov_name"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px">
                                    <ItemStyle HorizontalAlign="Center" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Followup Date" UniqueName="FollowDate" DataField="followup_date" SortExpression="followup_date"
                                    DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                    HeaderStyle-Width="100px">
                                    <ItemStyle HorizontalAlign="Center" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Comments" UniqueName="comments" DataField="comments" SortExpression="comments"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="200px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Called Date" UniqueName="Called_Date" DataField="Called_Date" SortExpression="Called_Date"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px">
                                    <ItemStyle HorizontalAlign="Center" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Call Reference #" UniqueName="reference_number" DataField="reference_number" SortExpression="reference_number"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px">
                                    <ItemStyle HorizontalAlign="Center" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn HeaderText="Attachments">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkViewAttachments" CommandName="Attachment" OnClientClick="return lnkViewAttachments_OnClientClick(this);" runat="server"
                                            Text='View' ForeColor="Blue"></asp:LinkButton>
                                    </ItemTemplate>
                                    <HeaderStyle Width="90px" Font-Bold="true" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="90px" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <tr>
                        <td>
                            <asp:Label ID="lblErrMsg" runat="server"></asp:Label>
                        </td>
                    </tr>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadWindow ID="rwMailTo" runat="server" Behaviors="Move" KeepInScreenBounds="true"
    Title="Mail To Info" Opacity="100" VisibleStatusbar="false" DestroyOnClose="true"
    Width="760px" Height="150px" Modal="true" OnClientShow="rwWebSiteAddress_OnClientShow">
    <ContentTemplate>
        <table>
            <tr>
                <td>
                    <table class="clsBorderTd">
                        <tr>
                            <td id="Td4" valign="top" runat="server" style="width: 35px; white-space: nowrap">
                                <asp:Label ID="lblCarName" runat="server" Text="Name:" SkinID="clsPreauthlblFont"></asp:Label>
                            </td>
                            <td id="Td5" valign="top" runat="server" style="width: 330px">
                                <telerik:RadTextBox ID="rtbCarName" runat="server" Width="320px" MaxLength="60" SkinID="clsPreAuthrtbFont"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblCarMailStar" runat="server" Text="*" ForeColor="Red" SkinID="clsPreauthlblFont"></asp:Label>
                            </td>
                            <td id="Td6" valign="top" runat="server" style="width: 35px; white-space: nowrap">
                                <asp:Label ID="lblAtt" runat="server" Text="Attention:" SkinID="clsPreauthlblFont"></asp:Label>
                            </td>
                            <td id="Td7" valign="top" runat="server" style="width: 275px">
                                <telerik:RadTextBox ID="rtbAttention" runat="server" Width="250px" MaxLength="60"
                                    SkinID="clsPreAuthrtbFont" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td id="Td8" valign="top" runat="server" style="width: 35px; white-space: nowrap">
                                <asp:Label ID="lblAdress1" runat="server" Text="Address 1:" SkinID="clsPreauthlblFont"></asp:Label>
                            </td>
                            <td id="Td9" valign="top" runat="server" style="width: 330px">
                                <telerik:RadTextBox ID="rtbAddress1" runat="server" Width="320px" MaxLength="60"
                                    SkinID="clsPreAuthrtbFont" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblAddr1star" runat="server" Text="*" ForeColor="Red" SkinID="clsPreauthlblFont"></asp:Label>
                            </td>
                            <td id="Td10" valign="top" runat="server" style="width: 35px; white-space: nowrap">
                                <asp:Label ID="lblAddr2" runat="server" Text="Address 2:" SkinID="clsPreauthlblFont"></asp:Label>
                            </td>
                            <td id="Td11" valign="top" runat="server" style="width: 275px">
                                <telerik:RadTextBox ID="rtbAddr2" runat="server" Width="250px" MaxLength="60" SkinID="clsPreAuthrtbFont"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td id="Td12" valign="top" runat="server" style="width: 25px; white-space: nowrap">
                                <asp:Label ID="lblCity" runat="server" Text="City:" SkinID="clsPreauthlblFont"></asp:Label>
                            </td>
                            <td id="Td13" valign="top" runat="server" style="width: 330px">
                                <telerik:RadTextBox ID="rtbCity" runat="server" Width="320px" MaxLength="40" SkinID="clsPreAuthrtbFont"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblCityStar" runat="server" Text="*" ForeColor="Red" SkinID="clsPreauthlblFont"></asp:Label>
                            </td>
                            <td colspan="2">
                                <table cellpadding="0" cellspacing="0">
                                    <tr>
                                        <td id="Td14" valign="top" runat="server" style="width: 55px; white-space: nowrap">
                                            <asp:Label ID="lblState" runat="server" Text="State: " SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td id="Td15" valign="top" runat="server" style="width: 75px">
                                            <telerik:RadTextBox ID="rtbState" runat="server" Width="50px" MaxLength="2" SkinID="clsPreAuthrtbFont"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblStateStar" runat="server" Text="*" ForeColor="Red" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td id="Td16" valign="top" runat="server" style="width: 20px; white-space: nowrap">
                                            <asp:Label ID="lblCarrZip" runat="server" Text="Zip: " SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td id="Td17" valign="top" runat="server" style="width: 170px">
                                            <telerik:RadTextBox ID="rtbCarrZip" runat="server" Width="140px" MaxLength="10" SkinID="clsPreAuthrtbFont"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblZipStar" runat="server" Text="*" ForeColor="Red" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td colspan="2" align="center">
                    <telerik:RadButton ID="rbMailClose" runat="server" AutoPostBack="false" OnClientClicked="rbMailClose_OnClick"
                        Text="Close">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadWindow ID="rwRespAttachments" runat="server" Behaviors="Move,Close" KeepInScreenBounds="true"
    Opacity="100" VisibleStatusbar="false" DestroyOnClose="true" OnClientBeforeClose="rwRespAttachments_OnClientBeforeClose"
    Width="760px" Height="350px" Modal="true">
    <ContentTemplate>
        <table id="tblRespAttachments" width="100%" runat="server">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgAttachDocument" runat="server" AllowSorting="false" AllowFilteringByColumn="false"
                        Width="100%" CommandItemDisplay="Top" AllowAutomaticDeletes="true" AllowAutomaticInserts="true">
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnCommand="function(){}" OnGridCreated="rgAttachDocument_OnGridCreated" OnBatchEditOpened="rgAttachDocument_OnBatchEditOpened"
                                OnBatchEditClosed="rgAttachDocument_OnBatchEditClosed" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top" EditMode="Batch" TableLayout="Fixed">
                            <BatchEditingSettings EditType="Row" OpenEditingEvent="MouseUp" />
                            <NoRecordsTemplate>
                                <div style="text-align: left">
                                    No records to display
                                </div>
                            </NoRecordsTemplate>
                            <CommandItemTemplate>
                                <table id="tblCmdItmResponse" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="ibAddAttachDoc" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Attach Document" OnClientClick="return ibAddAttachDoc_OnClientClick(this); " />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddAttachDoc" runat="server" Text="Attach Document" SkinID="NoBold"
                                                OnClientClick="return ibAddAttachDoc_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn HeaderText="Type" DataField="att_type" UniqueName="att_type" SortExpression="att_type"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter att_type column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="42px">
                                    <EditItemTemplate>
                                        <asp:Label ID="lbatt_type" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #= att_type #
                                    </ClientItemTemplate>
                                    <HeaderStyle Width="50px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Description" DataField="att_description" UniqueName="att_description" SortExpression="att_description"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter att_description column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="42px">
                                    <EditItemTemplate>
                                        <asp:Label ID="lbatt_description" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #= att_description #
                                    </ClientItemTemplate>
                                    <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Filename" DataField="att_filename" UniqueName="att_filename" SortExpression="att_filename"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter att_filename column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="42px">
                                    <EditItemTemplate>
                                        <asp:Label ID="lbatt_filename" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #= att_filename #
                                    </ClientItemTemplate>
                                    <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                    UniqueName="Delete">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadWindow ID="rwAttachDocument" runat="server" Behaviors="Move,Close" Modal="true" Title="Add Attachment for Response"
    DestroyOnClose="true" Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true" Height="200px"
    Width="520px" CenterIfModal="true" OnClientClose="rwAttachDocument_OnClientClose">
    <ContentTemplate>
        <table id="tblAttachDocument" runat="server" style="width: 100%;">
            <tr>
                <td valign="top">
                    <table width="100%" runat="server">
                        <tr>
                            <td style="width: 100px;">
                                <asp:Label ID="lblAttType" runat="server" Text="Type"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblAttTypeValue" runat="server" Text="OB_PREAUTH"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblDesc" runat="server" Text="Desc"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbDesc" runat="server" MaxLength="60" TabIndex="503" AutoCompleteType="Disabled"
                                    Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblAttImpDes" runat="server" Text="*" SkinID="clserror"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td></td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvAttDesc" runat="server" EnableClientScript="true"
                                    ControlToValidate="rtbDesc" ForeColor="Red" ValidationGroup="ValidateAttchmt"
                                    ErrorMessage="Please enter Description" Display="Dynamic"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td style="vertical-align: top;">
                                <asp:Label ID="lblFileName" runat="server" Text="Filename"></asp:Label>
                            </td>
                            <td style="vertical-align: top;">
                                <telerik:RadAsyncUpload ID="ruAttachment" runat="server" OnClientFileUploadFailed="ruAttachment_OnClientFileUploadFailed"
                                    TabIndex="505" MaxFileInputsCount="1" Width="280px">
                                </telerik:RadAsyncUpload>
                                <asp:CustomValidator ID="cvAttachment" runat="server" ClientValidationFunction="validateRadUpload"
                                    Display="Dynamic" ErrorMessage="Please upload the Attachment" ValidateEmptyText="true"
                                    ForeColor="Red" ValidationGroup="ValidateAttchmt">
                                </asp:CustomValidator>
                            </td>
                        </tr>
                        <tr>
                            <td align="center" colspan="2">
                                <telerik:RadButton ID="rbAddAttach" runat="server" AutoPostBack="true"
                                    TabIndex="506" Width="80px" Text="Add" OnClientClicking="rbAddAttach_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbCancelAttach" runat="server" Width="80px" AutoPostBack="false"
                                    TabIndex="507" Text="Cancel" OnClientClicked="rbCancelAttach_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>

