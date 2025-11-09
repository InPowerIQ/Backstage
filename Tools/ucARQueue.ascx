<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucARQueue.ascx.vb" Inherits="Tools_ucARQueue" %>
<%@ Register Src="~/Tools/ucInsuranceInfo.ascx" TagName="ucInsuranceInfo" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucVWAttachments.ascx" TagName="ucVWAttachments" TagPrefix="UC" %>
<%--<%@ Register Src="~/Tools/ucPreAuthCueCard.ascx" TagName="ucPreAuthCueCard" TagPrefix="UC" %>--%>
<%@ Register Src="~/Tools/ucViewARQueue.ascx" TagName="ucViewARQueue" TagPrefix="UC" %>
<telerik:RadScriptBlock ID="rsbARUserCtrl" runat="server">
    <script type="text/javascript">
        var InitialARDate = "";
        // Added by Saranya.A on 11-02-2016 To Get Server Current Date
        wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
            InitialARDate = retDate;
        }, function GetServerCurrentDateFailure(retVal) {
            alert(retVal.get_message());
        });

        var Address1, address2, city, zip, state, carrname, fax;
        var browserWinHeight, browserWinWidth, ClaimListHeight;
        var stuopenclientHt;
        var claimdetailHt;
        var application_name;
        var IsBCBS;
        var RtbAuthDetails = "According to our records we did obtain authorization __________   approved for #units, from _____ to _____ Denial of the claim(s) was not justified and I am appealing the denial.";
        var rtbNoclaimDetails = "Per our call on _____________ we spoke to ____________________________ and was unable to locate our claim. I have attached the claim(s).  Please have our claims processed for payment.";
        var rtbReferralRequest1 = "PCP: " + '\n' + '\n' + "Office: " + '\n' + '\n' + "FAX:";
        var rtbReferralRequest2 = "Requesting Physician:" + '\n' + '\n' + "NPI:";
        var rtbFirstLevelAppeal = "You recently denied claim(s) for the above member and dates of service as _____________";
        var rtbMedicalRecords;
        var IsClaimAttachView = false;
        if ((typeof SpeechSynthesisUtterance) != "undefined") {
            var msg = new SpeechSynthesisUtterance();
        }
        var ClearARActFlag;


        function ucARQueue(pm_ar_queue_txn_id, stu_ins_info_id, stu_id, Owner, application, Category, ar_age, Followup_date, ClaimSource, grp_id, att_count, Stu, Scl, Carr, Category_code) {

            application_name = application;
            ClearARActFlag = 'Y';
            clearARRecords();
            EmptyAttachDetails();
            document.getElementById("<%= hfTxnID.ClientID %>").value = pm_ar_queue_txn_id;
            document.getElementById("<%= hfClaimSource.ClientID %>").value = ClaimSource;
            document.getElementById("<%= hfStuinsInfoID.ClientID %>").value = stu_ins_info_id;
            document.getElementById("<%= hfStudid.ClientID %>").value = stu_id;
            document.getElementById("<%= hfOwner.ClientID %>").value = Owner;
            document.getElementById("<%= hfRefreshClose.ClientID %>").value = "N";
            document.getElementById("<%= hfStuSclCarr.ClientID %>").value = Stu + "|" + Scl + "|" + Carr + "|" + att_count + "|" + Category_code;

            $find("<%= rwARQueueTxns.ClientID %>").show();
            $find("<%= rwARQueueTxns.ClientID %>").set_title("Application: " + application + " / Category: " + Category + " / AR Age: " + ar_age + " / Followup Date: " + Followup_date + " / Owner: " + Owner + " / AR Ref# " + pm_ar_queue_txn_id);

            l_needActFlag = "N";

            if ((typeof SpeechSynthesisUtterance) != "undefined") {
                msg.text = "";
                window.speechSynthesis.speak(msg);
            }

            document.getElementById("<%= btnARInital.ClientID %>").click();
            return false;
        }

        function rwARQueueTxns_OnClientBeforeShow(sender, args) {
            ResizeARWindow();
        }

        function ResizeARWindow() {
            if (typeof (window.innerWidth) == 'number') {
                //Non-IE                  
                browserWinHeight = window.innerHeight;
                browserWinWidth = window.innerWidth;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant mode'                   
                browserWinHeight = document.documentElement.clientHeight;
                browserWinWidth = document.documentElement.clientWidth;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible                  
                browserWinHeight = document.body.clientHeight;
                browserWinWidth = document.body.clientWidth;
            }
            var divResHt = document.getElementById("<%= divARResponse.ClientID %>");
            var decideHt = browserWinHeight - (divResHt.clientHeight + 150);
            if (decideHt < 100)
                decideHt = 100;

            if (decideHt != 0)
                ClaimListHeight = decideHt * 0.9;


            claimdetailHt = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().get_element().clientHeight;

            if ($find("<%= rgStuOpenARTxns.ClientID %>").get_masterTableView() != null) {
                stuopenclientHt = $find("<%= rgStuOpenARTxns.ClientID %>").get_masterTableView().get_element().clientHeight;
            }

            if ((claimdetailHt + stuopenclientHt + 50) > ClaimListHeight) {
                claimdetailHt = (ClaimListHeight / 2) + 20;
                stuopenclientHt = ClaimListHeight - claimdetailHt - 25;
            }

            rgClaimDetail_GridCreated($find("<%= rgClaimDetail.ClientID %>"), "");
            rgStuAR_GridCreated($find("<%= rgStuOpenARTxns.ClientID %>"), "");

            $find("<%= rwARQueueTxns.ClientID%>").set_width(browserWinWidth - 5);
            $find("<%= rwARQueueTxns.ClientID%>").set_height(browserWinHeight - 5);
        }


        // -----------------------------------------------Claim details scripts start-----------------------------------------------------------------//

        function rgClaimDetail_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (scrollArea != null) {
                if ((claimdetailHt) > dataHeight) {
                    if (dataHeight == 0)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else {
                        scrollArea.style.height = dataHeight + 1 + "px";
                        $find("<%= rgClaimDetail.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgClaimDetail.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
                else if (claimdetailHt == dataHeight) {
                    scrollArea.style.height = dataHeight + 1 + "px";
                    $find("<%= rgClaimDetail.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgClaimDetail.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = claimdetailHt + "px";
                    $find("<%= rgClaimDetail.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgClaimDetail.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "99%";
                }
            }

            if ($find("<%= rgClaimDetail.ClientID %>").get_masterTableView().get_selectedItems().length > 0)
                scrollArea.scrollTop = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;

        }

        function rgClaimDetail_OnHierarchyExpanded(sender, args) {
            var rgClaimLineDetails = $telerik.findControl(args.get_nestedViewItem(), "rgClaimLineDetails");

            $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().clearSelectedItems();
            args.get_gridDataItem().set_selected(true);
            rgClaimLineDetails.get_masterTableView().clearSelectedItems();
            if (rgClaimLineDetails.get_masterTableView().get_virtualItemCount() == 0) {
                rgClaimLineDetails.get_masterTableView().set_dataSource(new Array());
                rgClaimLineDetails.get_masterTableView().dataBind();
                PageMethods.getClmLineDetails(args.getDataKeyValue("claimNo"), getClmLineDetailsSuccess, getClmLineDetailsFailure);
                function getClmLineDetailsSuccess(ClaimLineList) {

                    if (ClaimLineList.length > 0) {
                        if (ClaimLineList[0].ErrMsg == "SUCCESS") {
                            rgClaimLineDetails.get_masterTableView().set_virtualItemCount(ClaimLineList[0].RowCount);
                            rgClaimLineDetails.get_masterTableView().set_dataSource(ClaimLineList);
                            rgClaimLineDetails.get_masterTableView().dataBind();

                        }
                        else {
                            alert(ClaimLineList[0].ErrMsg);
                        }
                    }
                    else {
                        rgClaimLineDetails.get_masterTableView().set_dataSource(new Array());
                        rgClaimLineDetails.get_masterTableView().dataBind();
                    }

                    ResizeARWindow();
                    rgClaimLineDetails_OnGridCreated(rgClaimLineDetails, "");
                }
            }
            else {
                ResizeARWindow();
            }
        }


        function getClmLineDetailsFailure() {
            alert("Problem in getting carrier website. Please contact Administrator.");
        }

        function rgClaimDetail_OnHierarchyCollapsed(sender, args) {
            $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().clearSelectedItems();
            args.get_gridDataItem().set_selected(true);
            ResizeARWindow();
        }

        function rgClaimDetail_OnCommand(sender, args) {

        }

        // -----------------------------------------------Claim details scripts end-----------------------------------------------------------------//

        function ClearAttOutBound() {

            var dataItems = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().get_dataItems();
            for (var item = 0; item < dataItems.length; item++) {
                dataItems[item].set_expanded(false);
            }

            if (document.getElementById("<%= lblRecipientDisp.ClientID %>") != null) {
                document.getElementById("<%= lblRecipientDisp.ClientID %>").innerHTML = l_recipient;
                document.getElementById("<%= hfRecipient.ClientID %>").value = l_recipient;
                document.getElementById("<%= tdOutBoundInfo.ClientID %>").style.display = "none";
                document.getElementById("<%= tdCoverSheetInfo.ClientID %>").style.display = "none";
                if (l_needActFlag == "Y") {
                    document.getElementById("<%= tdOutBoundInfo.ClientID %>").style.display = "";
                    document.getElementById("<%= tdCoverSheetInfo.ClientID %>").style.display = "";
                    document.getElementById("<%= tdPreview.ClientID %>").style.display = "";

                    if ($find("<%= rcbOutBoundType.ClientID %>").get_value() == "FAX") {
                        document.getElementById("<%= tdFax.ClientID %>").style.display = "";
                        document.getElementById("<%= tdMail.ClientID %>").style.display = "none";
                    }
                    else if ($find("<%= rcbOutBoundType.ClientID %>").get_value() == "MAIL") {
                        document.getElementById("<%= tdFax.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdMail.ClientID %>").style.display = "";
                    }
                    else {
                        document.getElementById("<%= tdFax.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdMail.ClientID %>").style.display = "none";
                    }

                }

                var rcbReason = $find("<%= rcbReason.ClientID %>");
                document.getElementById("<%= tdReason.ClientID %>").style.display = "none";


                document.getElementById("<%= tdCorrectNotes.ClientID %>").style.display = "none";

                if ($find("<%= rcbResponse.ClientID %>").get_value() != "") {
                    if (l_NextARCategory == "WRITEOFF") {
                        document.getElementById("<%= tdReason.ClientID %>").style.display = "";
                    }
                    else if (l_NextARCategory == "SUBMIT_CLAIM") {
                        document.getElementById("<%= tdCorrectNotes.ClientID %>").style.display = "";

                        if (document.getElementById("<%= cbCorrected.ClientID %>").checked == true) {
                            document.getElementById("<%= lblcorrNotes.ClientID %>").style.display = "";
                            $find("<%= rtbCorrectedNotes.ClientID %>").set_visible(true);
                        } else {
                            document.getElementById("<%= lblcorrNotes.ClientID %>").style.display = "none";
                            $find("<%= rtbCorrectedNotes.ClientID %>").set_visible(false);
                        }
                    }

                    $find("<%= rtbNxtARCat.ClientID %>").set_value(l_NetArDescription);
                }
                document.getElementById("<%= tdMedRec.ClientID %>").style.display = "";
                var list = $find("<%= rlbMRecord.ClientID %>");
                var items = list.get_items();
                for (var i = 0; i < items.get_count(); i++) {

                    if (list.getItem(i).get_text() == "HCFA") {
                        if (l_Nextcat_sys_defined_flag == "Y") {
                            list.getItem(i).set_visible(false);
                        }
                    }
                    else {
                        list.getItem(i).set_visible(true);
                    }
                }

                $find("<%= rtbCoverSheetValue.ClientID %>").set_visible(false);
                $find("<%= rtbCoverSheetValue2.ClientID %>").set_visible(false);

                if ($find("<%= rcbCvrSheet.ClientID %>").get_value() == "NO_AUTH" || $find("<%= rcbCvrSheet.ClientID %>").get_value() == "SEC_NO_AUTH") {
                    $find("<%= rtbCoverSheetValue.ClientID %>").set_visible(true);
                    $find("<%= rtbCoverSheetValue.ClientID %>").clear();
                    $find("<%= rtbCoverSheetValue.ClientID %>").set_value(RtbAuthDetails);
                }
                else if ($find("<%= rcbCvrSheet.ClientID %>").get_value() == "NO_CLAIM") {
                    $find("<%= rtbCoverSheetValue.ClientID %>").set_visible(true);
                    $find("<%= rtbCoverSheetValue.ClientID %>").clear();
                    $find("<%= rtbCoverSheetValue.ClientID %>").set_value(rtbNoclaimDetails);
                }

                else if ($find("<%= rcbCvrSheet.ClientID %>").get_value() == "CUSTOM") {
                    $find("<%= rtbCoverSheetValue.ClientID %>").set_visible(true);
                    $find("<%= rtbCoverSheetValue.ClientID %>").clear();
                    $find("<%= rtbCoverSheetValue.ClientID %>").set_value(rtbMedicalRecords);
                }

                if (list.findItemByValue("P_HCFA").get_text() == "HCFA") {
                    if (list.findItemByValue("P_HCFA").get_checked() == true) {
                        document.getElementById("<%= tdHCFAValues.ClientID %>").style.display = "";
                    }
                    else {
                        document.getElementById("<%= tdHCFAValues.ClientID %>").style.display = "none";
                    }
                }

                if (l_recipient == "PCP") {                  
                    document.getElementById("<%= tdCoverSheetlbl.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdCoverSheetrcb.ClientID %>").style.display = "none";                                      
                    list.set_visible(false);
                    $find("<%= rtbCoverSheetValue.ClientID %>").set_visible(true);
                    $find("<%= rtbCoverSheetValue.ClientID %>").clear();
                    $find("<%= rtbCoverSheetValue.ClientID %>").set_value(rtbReferralRequest1);
                    $find("<%= rtbCoverSheetValue2.ClientID %>").set_visible(true);
                    $find("<%= rtbCvrSheet.ClientID %>").set_visible(false);                                           

                }
            }

            ResizeARWindow();
        }

        function rcbAction_OnClientDropDownOpening(sender, args) {
            sender.requestItems();
        }

        function rcbCvrSheet_OnClientSelectedIndexChanged(sender, args) {
            $find("<%= rtbCoverSheetValue.ClientID %>").set_visible(false);
            $find("<%= rtbCoverSheetValue2.ClientID %>").set_visible(false);

            if (sender.get_value() != "") {
                if (sender.get_value() != "CUSTOM") {
                    $find("<%= rtbCvrSheet.ClientID %>").set_value(sender.get_text());
                }
                else {
                    $find("<%= rtbCvrSheet.ClientID %>").set_value("");
                }             
            }

            if (sender.get_value() == "NO_AUTH" || sender.get_value() == "SEC_NO_AUTH") {
                $find("<%= rtbCoverSheetValue.ClientID %>").set_visible(true);
                $find("<%= rtbCoverSheetValue.ClientID %>").clear();
                $find("<%= rtbCoverSheetValue.ClientID %>").set_value(RtbAuthDetails);
            }
            else if ($find("<%= rcbCvrSheet.ClientID %>").get_value() == "NO_CLAIM") {
                $find("<%= rtbCoverSheetValue.ClientID %>").set_visible(true);
                $find("<%= rtbCoverSheetValue.ClientID %>").clear();
                $find("<%= rtbCoverSheetValue.ClientID %>").set_value(rtbNoclaimDetails);
            }
            else if ($find("<%= rcbCvrSheet.ClientID %>").get_value() == "CUSTOM") {
                $find("<%= rtbCoverSheetValue.ClientID %>").set_visible(true);
                $find("<%= rtbCoverSheetValue.ClientID %>").clear();
                $find("<%= rtbCoverSheetValue.ClientID %>").set_value(rtbMedicalRecords);
            }
            ResizeARWindow();
        }

        function rcbCvrSheet_OnClientDropDownClosed(sender, args) {           
            if (sender.get_value() == "") {
                $find("<%= rtbCvrSheet.ClientID %>").set_value("");
            }
        }

        function rcbNewComplaintAppeal_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_value() != "") {
                $find("<%= rtbCvrSheet.ClientID %>").set_value(sender.get_text());
            }
        }

        function imgAttCorres_OnClientClick(sender, args) {
            var ARTxnID = document.getElementById("<%= hfTxnID.ClientID %>").value;
            document.getElementById("<%= hfHistContext.ClientID %>").value = "";
            document.getElementById("<%= hfCorresContext.ClientID %>").value = $find("<%= rwARQueueTxns.ClientID %>").get_title();
            imgAttachment(ARTxnID, document.getElementById("<%= hfCorresContext.ClientID %>").value, '<%= Session("Username") %>', document.getElementById("<%= hfOwner.ClientID %>").value);
            IsClaimAttachView = true;
            return false;
        }

        function cvEditTermdate_ClientValidationFunction(sender, args) {
            var rdpfollowupDate = $find("<%= rdpfollowupDate.ClientID %>");
            var nextFollowupDate = new Date(InitialARDate.getFullYear(), InitialARDate.getMonth(), InitialARDate.getDate() + Number($find("<%= rcbResponse.ClientID %>").get_selectedItem().get_attributes().getAttribute("next_action_in_days")));

            if (rdpfollowupDate.get_selectedDate() != null) {

                var maxdate = nextFollowupDate;
                var mindate = InitialARDate;

                if (rdpfollowupDate.get_selectedDate().format("yyyy-MM-dd") > maxdate.format("yyyy-MM-dd") || rdpfollowupDate.get_selectedDate().format("yyyy-MM-dd") < mindate.format("yyyy-MM-dd")) {
                    alert("Followup Date should be between " + mindate.format("MM-dd-yyyy") + " and " + maxdate.format("MM-dd-yyyy"));
                    args.IsValid = false;
                }
            }
        }

        // ----------------------------------------------- HCFA download option in claim details - start-----------------------------------------------------------------//

        function imgbtnAttach_OnClientClick(sender, selectIndex) {
            var rgClaimDetail = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView();
            rgClaimDetail.clearSelectedItems();
            rgClaimDetail.get_dataItems()[selectIndex].set_selected(true);
            document.getElementById("<%= hfAMDclmhdrID.ClientID %>").value = rgClaimDetail.get_selectedItems()[0].getDataKeyValue("claimNo");
            if (rgClaimDetail.get_selectedItems()[0].getDataKeyValue("EdiClmCnt") == "1") {
                document.getElementById("<%= btnHCFA.ClientID %>").click();
                document.getElementById("<%= hfEDIHCFA.ClientID %>").value = "";
            }
            else {
                PageMethods.getEdiClam(rgClaimDetail.get_selectedItems()[0].getDataKeyValue("claimNo"), getEdiClamSuccess, getEdiClamFailure);
                return false;
            }
            return false;
        }

        function getEdiClamSuccess(claimNo) {
            var rgEdiClm = $find("<%= rgEdiClm.ClientID %>").get_masterTableView();
            rgEdiClm.clearSelectedItems();
            if (claimNo.length > 0) {
                if (claimNo[0].ErrMsg == "SUCCESS") {
                    rgEdiClm.set_virtualItemCount(claimNo[0].RowCount);
                    rgEdiClm.set_dataSource(claimNo);
                    rgEdiClm.dataBind();
                    $find("<%= rwHcfa.ClientID %>").show();
                    $find("<%= rwHcfa.ClientID %>").set_title("Preview HCFA - Claim# " + document.getElementById("<%= hfAMDclmhdrID.ClientID %>").value);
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

        function EmptyGridClmDetails() {
            $find("<%=rgEdiClm.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%=rgEdiClm.ClientID %>").get_masterTableView().dataBind();

            return false;
        }


        function rgEdiClm_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (scrollArea != null) {
                if (100 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgEdiClm.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgEdiClm.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = dataHeight + "px";
                    $find("<%= rgEdiClm.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgEdiClm.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }
        }

        function rwHcfa_OnClientShow(sender, args) {
            rgEdiClm_GridCreated($find("<%= rgEdiClm.ClientID %>"), '')
        }

        function imgEdiClm_OnClientClick(sender, selectIndex) {
            var rgEdiClm = $find("<%= rgEdiClm.ClientID %>").get_masterTableView();
            rgEdiClm.clearSelectedItems();
            rgEdiClm.get_dataItems()[selectIndex].set_selected(true);
        }

        function rgEdiClm_OnRowDataBound(sender, args) {
            $telerik.findElement(args.get_item().get_element(), "hfEdiClmBatHdrID").value = args.get_item().getDataKeyValue("edi_clm_hdr_id") + "|" + args.get_item().getDataKeyValue("edi_clm_bat_id");
        }
        // ----------------------------------------------- HCFA download option in claim details - end-----------------------------------------------------------------//

        // ----------------------------------------------- Receipt History details - start-----------------------------------------------------------------//

        function rgReceiptDetail_GridCreated(sender, args) {

            var decidedHt = browserWinHeight - 200;

            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (decidedHt > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
                $find("<%= rgReceiptDetail.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                $find("<%= rgReceiptDetail.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
            else {
                scrollArea.style.height = decidedHt + "px";
                $find("<%= rgReceiptDetail.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                $find("<%= rgReceiptDetail.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }

            $find("<%= rwReceiptHistory.ClientID %>").set_height(document.getElementById("<%= tblReceiptHistory.ClientID %>").clientHeight + 50);
        }

        function lnkDocRec_OnClientClick(item_index) {

            var rgReceiptDetail = $find("<%= rgReceiptDetail.ClientID %>").get_masterTableView();
            rgReceiptDetail.clearSelectedItems();
            rgReceiptDetail.get_dataItems()[item_index].set_selected(true);
            document.getElementById("<%= hfERAFlagRecIdEraId.ClientID %>").value = rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("era_flag") + "|" + rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("pm_rec_id") + "|" + rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("edi_era_id") + "|" + rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("att_cnt");

            if (rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("era_flag") == "Y" && rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("edi_era_id") == null) {
                alert("No ERA Found");
                return false;
            }

            // For Single ERA or EOB
            if (rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("att_cnt") < 2) {
                document.getElementById("<%= btnViewAtt.ClientID %>").click();
            }

            // For More than one attachments
            else {
                document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_REC_ID"
                document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfPMRecId").value = rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("pm_rec_id");
                document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                document.getElementById("<%= ucVWAttachments.ClientID %>_hfWindowTitle").value = "Attachment for Claim# " + $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("claimNo") + " / Doc Num: " + rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("document_num")
                ucVWAttachments()
            }

            return false;
        }
        // ----------------------------------------------- Receipt History details - end-----------------------------------------------------------------//


        //------------------------------------ Calling insurance user control from Main Page - Start ----------------------------------------------------//
        function imgInsurance_OnClientClick(sender) {

            ucShowInsuranceInfo();

            return false;
        }
        //------------------------------------ Calling insurance user control from Main Page  - End -----------------------------------------------------//


        // ----------------------------------------------- Pre Auth Info -  Start -----------------------------------------------------------------//
        function imgPreAuth_OnClientClick(sender) {
            var rgPreAuthInfo = $find("<%= rgPreAuthInfo.ClientID %>");

            PageMethods.getPreAuthDetails(document.getElementById("<%= hfStudid.ClientID %>").value, getPreAuthDetailsSuccess, getPreAuthDetailsFailure);

            function getPreAuthDetailsSuccess(PreAuthDetailsList) {
                if (PreAuthDetailsList.length > 0) {
                    if (PreAuthDetailsList[0].ErrMsg == "SUCCESS") {
                        rgPreAuthInfo.get_masterTableView().set_virtualItemCount(PreAuthDetailsList[0].RowCount);
                        rgPreAuthInfo.get_masterTableView().set_dataSource(PreAuthDetailsList);
                        rgPreAuthInfo.get_masterTableView().dataBind();

                    }
                    else {
                        alert(PreAuthDetailsList[0].ErrMsg);
                    }
                }
                else {
                    rgPreAuthInfo.get_masterTableView().set_dataSource(new Array());
                    rgPreAuthInfo.get_masterTableView().dataBind();
                }
                $find("<%= rwPreAuthInfo.ClientID %>").show();
                $find("<%= rwPreAuthInfo.ClientID %>").set_title("Pre Auth Info for student: " + document.getElementById("<%= lblStuNameDisp.ClientID %>").innerHTML + " (" + document.getElementById("<%= lblSclDisp.ClientID %>").innerHTML + ")");
                rgPreAuthInfo_GridCreated(rgPreAuthInfo, "");
                return false;
            }
            return false;
        }

        function getPreAuthDetailsFailure() {
            alert("Problem in getting Pre Auth Details. Please contact administrator.");
        }

        function rgPreAuthInfo_OnCommand(sender, args) {
        }

        function rgPreAuthInfo_GridCreated(sender, args) {
            var decidedHt = browserWinHeight - 200;

            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (decidedHt > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
                sender.GridHeaderDiv.style.marginRight = "0px";
                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
            else {
                scrollArea.style.height = decidedHt + "px";
                sender.GridHeaderDiv.style.marginRight = "0px";
                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }

            $find("<%= rwPreAuthInfo.ClientID %>").set_height(document.getElementById("<%= tblPreAuth.ClientID %>").clientHeight + 50);

        }

        // Editing pre auth
        function ImgEditButton_onclientClick(selectIndex) {
            var rgPreAuthInfo = $find("<%= rgPreAuthInfo.ClientID %>").get_masterTableView();
            rgPreAuthInfo.clearSelectedItems();
            rgPreAuthInfo.get_dataItems()[selectIndex].set_selected(true);

            var inj_inc_id = rgPreAuthInfo.get_selectedItems()[0].getDataKeyValue("inj_inc_id");
            var priinsid = rgPreAuthInfo.get_selectedItems()[0].getDataKeyValue("stu_ins_info_id");
            var injDate = rgPreAuthInfo.get_selectedItems()[0].getDataKeyValue("injury_date");
            ucPreAuthCueCard(inj_inc_id, priinsid, injDate);
            return false;
        }
        // ----------------------------------------------- Pre Auth Info -  end -----------------------------------------------------------------//


        // ----------------------------------------------- Posted allocation details start -----------------------------------------------------------------//
        function Allocation_onclick(parentGrid, DetID, ClaimID, CPT, ItemIndex) {
            var rgPostedClaimDetails = $find("<%= rgPostedClaimDetails.ClientID %>");
            var ClaimLineGridTable = parentGrid.get_masterTableView();
            ClaimLineGridTable.clearSelectedItems();

            var dataItems = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().get_dataItems();
            for (var itemIndex = 0; itemIndex < dataItems.length; itemIndex++) {

                if (dataItems[itemIndex].getDataKeyValue("claimNo") == ClaimLineGridTable.get_dataItems()[ItemIndex].getDataKeyValue("amd_clm_hdr_id")) {
                    $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().clearSelectedItems();
                    dataItems[itemIndex].set_selected(true);

                    break;
                }
            }
            ClaimLineGridTable.get_dataItems()[ItemIndex].set_selected(true);

            BindAllocationDetails(DetID, ClaimID, CPT);

            return false;
        }

        function BindAllocationDetails(DetID, ClaimID, CPT) {
            PageMethods.getPostedClmDetails(DetID, getClmPostedSuccess, getClmPostedFailure);

            function getClmPostedSuccess(PostedClaimList) {
                var rgPostedClaimDetails = $find("<%= rgPostedClaimDetails.ClientID %>");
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
                $find("<%= rwPostedClaimDetails.ClientID %>").set_title("Allocation Detail for Claim # " + ClaimID + "/ CPT: " + CPT);
                rgPostedClaimDetails_GridCreated(rgPostedClaimDetails, "");
                return false;
            }

            function getClmPostedFailure() {
                alert("Problem in getting Allocation Details. Please contact administrator.")
            }
            return false;
        }


        function rgPostedClaimDetails_GridCreated(sender, args) {

            var decidedHt = browserWinHeight - 200;

            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (decidedHt > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
                sender.GridHeaderDiv.style.marginRight = "0px";
                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
            else {
                scrollArea.style.height = decidedHt + "px";
                sender.GridHeaderDiv.style.marginRight = "0px";
                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }

            $find("<%= rwPostedClaimDetails.ClientID %>").set_height(document.getElementById("<%= tblPostedClaims.ClientID %>").clientHeight + 50);
            sender.MasterTableView.get_element().style.fontSize = "8pt";
        }

        // ----------------------------------------------- Posted allocation details end -----------------------------------------------------------------//


        function rcbAction_OnClientItemsRequesting(sender, args) {
            args.get_context()["pm_ar_queue_txn_id"] = document.getElementById("<%= hfTxnID.ClientID %>").value;
        }

        //------------------------------------------------- Response drop down envent - Start -----------------------------------------------------------//
        function rcbResponse_OnClientItemsRequested(sender, args) {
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
                            alert("Problem in getting Response. Please contact administrator");
                            return false;
                        }
                    }
                }
            }
        }


        function rcbResponse_OnClientItemsRequesting(sender, args) {
            args.get_context()["pm_ar_queue_txn_id"] = document.getElementById("<%= hfTxnID.ClientID %>").value;
            args.get_context()["claimsource"] = document.getElementById("<%= hfClaimSource.ClientID %>").value;
        }

        function rcbResponse_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());

                }
            }
        }

        var l_needActFlag = "";
        var l_recipient = "";
        var l_Nextcat_sys_defined_flag;
        var l_NextARCategory;
        var l_NetArDescription;
        var l_ARRespCode = "";

        function rcbResponse_OnClientSelectedIndexChanging(sender, args) {
            ClearARActFlag = 'N';
            clearARRecords();
            document.getElementById("<%= hfRecipient.ClientID %>").value = "";
            document.getElementById("<%= hfAttID.ClientID %>").value = "";
            document.getElementById("<%= hfAttachCount.ClientID %>").value = "";
        }

        function rcbResponse_OnClientSelectedIndexChanged(sender, args) {

            document.getElementById("<%= lblRecipientDisp.ClientID %>").innerHTML = "";
            $find("<%= rtbCoverSheetValue.ClientID %>").set_visible(false);
            $find("<%= rtbCoverSheetValue2.ClientID %>").set_visible(false);
            document.getElementById("<%= tdHCFAValues.ClientID %>").style.display = "none";

            var rgClaimDetail = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView();
            if (sender.get_selectedItem().get_attributes().getAttribute("NextARCategory") == "ACTION_NEEDED") {
                if (rgClaimDetail.get_dataItems().length > 1) {
                    alert("Action Needed is allowed for transaction that has one claim");
                    sender.clearSelection();
                    sender.set_value("");
                    sender.set_text("");
                    return false;
                }
            }

            else if (sender.get_selectedItem().get_attributes().getAttribute("NextARCategory") == "UTAB") {
                if (rgClaimDetail.get_dataItems().length > 1) {
                    alert("UTAB is allowed for transaction that has one claim");
                    sender.clearSelection();
                    sender.set_value("");
                    sender.set_text("");
                    $find("<%= rtbNxtARCat.ClientID %>").set_value("");
                    return false;
                }
            }

            var list = $find("<%= rlbMRecord.ClientID %>");
            var items = list.get_checkedItems();
            for (var i = 0; i < items.length; i++) {
                list.get_checkedItems()[0].uncheck();
            }

            $find("<%= rtbCorrectedNotes.ClientID %>").set_value("");
            document.getElementById("<%= cbCorrected.ClientID %>").checked = false;
            var rcbReason = $find("<%= rcbReason.ClientID %>");

            rcbReason.clearSelection();
            rcbReason.set_value("");
            rcbReason.set_text("");

            document.getElementById("<%= tdReason.ClientID %>").style.display = "none";
            document.getElementById("<%= tdCorrectNotes.ClientID %>").style.display = "none";

            var rcbOutBoundType = $find("<%= rcbOutBoundType.ClientID %>");
            rcbOutBoundType.clearSelection();
            rcbOutBoundType.set_value("");
            rcbOutBoundType.set_text("");

            document.getElementById("<%= tdCvrSheet.ClientID %>").style.display = "";

            var rcbCvrSheet = $find("<%= rcbCvrSheet.ClientID %>");
            rcbCvrSheet.clearSelection();
            rcbCvrSheet.set_value("");
            rcbCvrSheet.set_text("");

            $find("<%= rtbFaxAttention.ClientID %>").set_value("");
            $find("<%= rtbAttention.ClientID %>").set_value("");
            $find("<%= rdpfollowupDate.ClientID %>").set_selectedDate(null);
            var nextFollowupDate = new Date(InitialARDate.getFullYear(), InitialARDate.getMonth(), InitialARDate.getDate() + Number(sender.get_selectedItem().get_attributes().getAttribute("next_action_in_days")));

            $find("<%= rdpfollowupDate.ClientID %>").set_selectedDate(new Date(nextFollowupDate));
            $find("<%= rdpfollowupDate.ClientID %>").set_enabled(false);
            if (sender.get_selectedItem().get_attributes().getAttribute("allowed_to_edit_days") == "Y") {
                $find("<%= rdpfollowupDate.ClientID %>").set_enabled(true);
            }
            document.getElementById("<%= tdOutBoundInfo.ClientID %>").style.display = "none";
            document.getElementById("<%= tdCoverSheetInfo.ClientID %>").style.display = "none";

            l_needActFlag = sender.get_selectedItem().get_attributes().getAttribute("need_outbound_action");
            l_recipient = sender.get_selectedItem().get_attributes().getAttribute("recipient");
            l_Nextcat_sys_defined_flag = sender.get_selectedItem().get_attributes().getAttribute("sys_defined_flag");
            l_NextARCategory = sender.get_selectedItem().get_attributes().getAttribute("NextARCategory");
            l_NetArDescription = sender.get_selectedItem().get_attributes().getAttribute("NextARDescription");
            l_ARRespCode = sender.get_selectedItem().get_attributes().getAttribute("ar_resp_code");

            if (l_NextARCategory == "WRITEOFF") {
                document.getElementById("<%= tdReason.ClientID %>").style.display = "";
            }
            else if (l_NextARCategory == "SUBMIT_CLAIM") {
                document.getElementById("<%= tdCorrectNotes.ClientID %>").style.display = "";
                document.getElementById("<%= lblcorrNotes.ClientID %>").style.display = "";
                $find("<%= rtbCorrectedNotes.ClientID %>").set_visible(true);
            }

            if (sender.get_value() != "") {

                $find("<%= rtbNxtARCat.ClientID %>").set_value(l_NetArDescription);
            }

            if (sender.get_selectedItem().get_attributes().getAttribute("need_outbound_action") == "Y") {
                document.getElementById("<%= tdFax.ClientID %>").style.display = "none";
                document.getElementById("<%= tdMail.ClientID %>").style.display = "none";
                document.getElementById("<%= tdOutBoundInfo.ClientID %>").style.display = "";
                document.getElementById("<%= tdCoverSheetInfo.ClientID %>").style.display = "";
                document.getElementById("<%= tdPreview.ClientID %>").style.display = "";
                document.getElementById("<%= lblRecipientDisp.ClientID %>").innerHTML = l_recipient;
                document.getElementById("<%= hfRecipient.ClientID %>").value = l_recipient;

                var list = $find("<%= rlbMRecord.ClientID %>");
                var items = list.get_items();

                if (sender.get_selectedItem().get_attributes().getAttribute("recipient") == "CARRIER") {
                    document.getElementById("<%= tdMedRec.ClientID %>").style.display = "";
                    for (var i = 0; i < items.get_count(); i++) {
                        items.getItem(0).enable();
                        if (list.getItem(i).get_text() == "Medical Record") {

                            list.getItem(i).set_visible(true);
                            list.getItem(i).set_checked(true);
                        }
                        if (list.getItem(i).get_text() == "HCFA") {
                            if (l_Nextcat_sys_defined_flag != "Y") {
                                list.getItem(i).set_visible(true);
                            }
                        }

                    }

                    document.getElementById("<%= tblRb.ClientID %>");
                    document.getElementById("<%= tdCoverSheetrcb.ClientID %>").style.display = "";
                    document.getElementById("<%= tdCoverSheetlbl.ClientID %>").style.display = "";
                    $find("<%= rtbCvrSheet.ClientID %>").set_visible(true); 
                    document.getElementById("<%= tdrcbOutBoundType.ClientID %>").style.display = "";
                }

                if (sender.get_selectedItem().get_attributes().getAttribute("recipient") == "PCP") {
                    document.getElementById("<%= tdCoverSheetlbl.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdCoverSheetrcb.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdMedRec.ClientID %>").style.display = "none";
                    $find("<%= rtbCoverSheetValue.ClientID %>").set_visible(true);
                    $find("<%= rtbCoverSheetValue.ClientID %>").clear();
                    $find("<%= rtbCoverSheetValue.ClientID %>").set_value(rtbReferralRequest1);
                    $find("<%= rtbCoverSheetValue2.ClientID %>").set_visible(true);
                    $find("<%= rtbCvrSheet.ClientID %>").set_visible(false); 
                }

                // Added for State Appeal
                if (sender.get_selectedItem().get_attributes().getAttribute("recipient") == "STATE") {
                    document.getElementById("<%= tdDenialReasontextbox.ClientID %>").style.display = "";
                    document.getElementById("<%= tdDenialReasonlabel.ClientID %>").style.display = "";
                    document.getElementById("<%= tdProviderBasedState.ClientID %>").style.display = "";
                    document.getElementById("<%= tdProState.ClientID %>").style.display = "";
                    document.getElementById("<%= tdOutBoundTypeMail.ClientID %>").style.display = "";
                    document.getElementById("<%= tdimgViewAllInbountAttment.ClientID %>").style.display = "";
                    document.getElementById("<%= tdNewComplaintAppeal.ClientID %>").style.display = "";
                    document.getElementById("<%= tdMail.ClientID %>").style.display = "";
                    document.getElementById("<%= tdCoverSheetlbl.ClientID %>").style.display = "";
                    $find("<%= rtbCvrSheet.ClientID %>").set_visible(true); 
                    document.getElementById("<%= tdCoverSheetrcb.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdrcbOutBoundType.ClientID %>").style.display = "none";
                    $find("<%= rtbCoverSheetValue.ClientID %>").set_visible(false);
                    $find("<%= rtbCoverSheetValue2.ClientID %>").set_visible(false);
                    document.getElementById("<%= tdMedRec.ClientID %>").style.display = "";

                    var list = $find("<%= rlbMRecord.ClientID %>");
                    var items = list.get_items();

                    for (var i = 0; i < items.get_count(); i++) {
                        if (list.getItem(i).get_text() == "Medical Record") {
                            list.getItem(i).set_visible(true);
                            list.getItem(i).set_checked(true);
                            var listbox = $find("<%= rlbMRecord.ClientID %>");
                            var item = listbox.get_items().getItem(0);
                            item.disable()
                        }
                        if (list.getItem(i).get_text() == "HCFA") {
                            list.getItem(i).set_visible(false);
                        }
                    }
                    document.getElementById("<%=tblRb.ClientID %>");

                    PageMethods.GetStateCode(document.getElementById("<%= hfTxnID.ClientID %>").value, GetStateCodeSuccess, GetStateCodeFailure);
                    function GetStateCodeSuccess(result) {

                        if (result[0] != "SUCCESS") {
                            alert(result[0]);
                            return false;
                        }
                        else {
                            if (result[1] == null) {
                                document.getElementById("<%= lblProviderBasedState.ClientID %>").innerHTML = "";
                                document.getElementById("<%= tdProState.ClientID %>").style.display = "none";
                            }
                            else {
                                document.getElementById("<%= lblProviderBasedState.ClientID %>").innerHTML = result[1];
                                document.getElementById("<%= tdProState.ClientID %>").style.display = "";
                                document.getElementById("<%= tdProviderBasedState.ClientID %>").style.display = "";
                            }
                        }
                    }

                    function GetStateCodeFailure(result) {
                        alert(result.get_message());
                        return false;
                    }

                    var rcbRecState = "";

                    if ($find("<%= rcbRecState.ClientID %>").get_selectedItem() == null) {
                        rcbRecState = "";
                    }
                    else {
                        rcbRecState = $find('<%=rcbRecState.ClientID %>').get_selectedItem().get_text();
                    }

                    PageMethods.GetAddress(rcbRecState, MailtoAddressSuccess1, MailtoAddressFailure1);

                    function MailtoAddressSuccess1(result) {
                        if (result[0] != "SUCCESS") {
                            alert(result[0]);
                            return false;
                        }
                        else {
                            if (result[1] != null) {
                                document.getElementById("<%= hfBindAddress.ClientID %>").value = result[1];
                                $find("<%= rtbCarName.ClientID %>").set_value(result[1].split("|")[1]);
                                $find("<%= rtbAddress1.ClientID %>").set_value(result[1].split("|")[2]);
                                $find("<%= rtbAddr2.ClientID %>").set_value(result[1].split("|")[3]);
                                $find("<%= rtbCity.ClientID %>").set_value(result[1].split("|")[4]);
                                $find("<%= rtbState.ClientID %>").set_value(result[1].split("|")[5]);
                                $find("<%= rtbCarrZip.ClientID %>").set_value(result[1].split("|")[6]);
                                $find("<%= rtbState.ClientID %>").disable();
                                showmail();
                            }
                        }
                    }

                    function MailtoAddressFailure1(result) {
                        alert(result.get_message());
                        return false;
                    }
                }
                else {
                    document.getElementById("<%= tdDenialReasontextbox.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdDenialReasonlabel.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdProviderBasedState.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdProState.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdOutBoundTypeMail.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdimgViewAllInbountAttment.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdNewComplaintAppeal.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdMail.ClientID %>").style.display = "none";
                    $find("<%= rtbState.ClientID %>").enable();
                }
            }
        }

        //------------------------------------------------- Response drop down envent - End -----------------------------------------------------------//


        function rgClmDetailHist_OnGridCreated(sender, args) {

            var decidedHt = browserWinHeight - 200;

            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (decidedHt > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
                $find("<%= rgClmDetailHist.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                $find("<%= rgClmDetailHist.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
            else {
                scrollArea.style.height = decidedHt + "px";
                $find("<%= rgClmDetailHist.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                if ((navigator.appName.indexOf("Internet Explorer") != -1) && (navigator.userAgent.indexOf("MSIE 9") != -1)) {
                    $find("<%= rgClmDetailHist.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "98.5%";
                }
                else {
                    $find("<%= rgClmDetailHist.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }

            $find("<%= rwARHistory.ClientID %>").set_height(document.getElementById("<%= tblARHistory.ClientID %>").clientHeight + 50);
            sender.MasterTableView.get_element().style.fontSize = "8pt";
        }

        function ExpandColumn_OnClientClick(Item_index) {
            var rgClaimDetail = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView();
            rgClaimDetail.clearSelectedItems();
            rgClaimDetail.get_dataItems()[item_index].set_selected(true)
        }


        //-------------------------------------------- Binding claim history and receipt history on client side - Start ------------------------------------------------------//
        function BindClaimHistory(pm_ar_q_txn_id, clm_hdr_id, DOS) {

            if (clm_hdr_id != "") {

                PageMethods.getClmDetailsHistory(pm_ar_q_txn_id, clm_hdr_id, getClmDetailsHistorySuccess, getClmDetailsHistoryFailure);
            }

            function getClmDetailsHistorySuccess(HistoryList) {

                var rgClmDetailHist = $find("<%= rgClmDetailHist.ClientID %>").get_masterTableView();
                rgClmDetailHist.clearSelectedItems();
                if (HistoryList.length > 0) {
                    if (HistoryList[0].ErrMsg == "SUCCESS") {
                        rgClmDetailHist.set_virtualItemCount(HistoryList[0].RowCount);
                        rgClmDetailHist.set_dataSource(HistoryList);
                        rgClmDetailHist.dataBind();
                    }
                    else {
                        alert(HistoryList[0].ErrMsg);
                        return false;
                    }
                }
                else {
                    rgClmDetailHist.set_dataSource(new Array());
                    rgClmDetailHist.dataBind();
                }
                $find("<%= rwARHistory.ClientID %>").set_title("AR History - Claim# " + clm_hdr_id + " / DOS: " + DOS);
                $find("<%= rwARHistory.ClientID %>").show();
                rgClmDetailHist_OnGridCreated($find("<%=rgClmDetailHist.ClientID %>"), "");
            }

            function getClmDetailsHistoryFailure() {
                alert("Problem in getting claim details history. Please contact Administrator.");
                return false;
            }

        }

        function BindReceiptDetails(Amd_clm_hdr_id, Dos) {

            if (Amd_clm_hdr_id != "") {
                PageMethods.getReceiptDetails(Amd_clm_hdr_id, getReceiptDetailsSuccess, getReceiptDetailsFailure);
            }

            function getReceiptDetailsSuccess(ReceiptList) {

                var rgReceiptDetail = $find("<%= rgReceiptDetail.ClientID %>").get_masterTableView();
                rgReceiptDetail.clearSelectedItems();
                if (ReceiptList.length > 0) {
                    if (ReceiptList[0].ErrMsg == "SUCCESS") {
                        rgReceiptDetail.set_virtualItemCount(ReceiptList[0].RowCount);
                        rgReceiptDetail.set_dataSource(ReceiptList);
                        rgReceiptDetail.dataBind();

                    }
                    else {
                        alert(ReceiptList[0].ErrMsg);
                        return false;
                    }
                }
                else {
                    rgReceiptDetail.set_dataSource(new Array());
                    rgReceiptDetail.dataBind();
                }

                $find("<%= rwReceiptHistory.ClientID %>").set_title("Receipt History - Claim# " + Amd_clm_hdr_id + " / DOS: " + Dos);
                $find("<%= rwReceiptHistory.ClientID %>").show();

                rgReceiptDetail_GridCreated($find("<%= rgReceiptDetail.ClientID %>"), "");

            }

            function getReceiptDetailsFailure() {

                alert("Problem in getting claim details history. Please contact Administrator.");
                return false;
            }
        }


        //-------------------------------------------- Binding claim history and receipt history on client side - End ---------------------------------------------------------------------//

        //-------------------------------------------- Save button event - start ---------------------------------------------------------------------//
        function rbSaveAR_OnClientClicking(sender, args) {

            if ($find("<%= rcbAction.ClientID %>").get_value() == "") {
                alert("Please select Contact Method.");
                args.set_cancel(true);
                return false;
            }
            if ($find("<%= rcbResponse.ClientID %>").get_value() == "") {
                alert("Please select Response.");
                args.set_cancel(true);
                return false;
            }

            if ($find("<%= rcbResponse.ClientID %>").get_value() != "") {

                if ($find("<%= rcbResponse.ClientID %>").get_selectedItem().get_attributes().getAttribute("NextARCategory") == "WRITEOFF") {
                    if ($find("<%= rcbReason.ClientID %>").get_value() == "") {
                        alert("Please select Reason.");
                        args.set_cancel(true);
                        return false;
                    }
                }
                if ($find("<%= rcbResponse.ClientID %>").get_selectedItem().get_attributes().getAttribute("NextARCategory") == "SUBMIT_CLAIM") {

                    if (document.getElementById("<%= cbCorrected.ClientID %>").checked == true) {

                        var DetailMasterTable = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView();
                        var dataCount = DetailMasterTable.get_dataItems().length
                        for (var i = 0; i < dataCount; i++) {
                            var GridRow = DetailMasterTable.get_dataItems()[i];
                            var PayerCtrlValue = GridRow.findControl("rtbclmPayCtrlNo").get_value();
                            var ClmNo = DetailMasterTable.get_dataItems()[i].getDataKeyValue("claimNo")
                            if (PayerCtrlValue == "") {
                                alert("Please enter Payer Control # for Claim # " + ClmNo + "");
                                args.set_cancel(true);
                                return false;
                                break;
                            }

                        }
                    }
                }

                if ($find("<%= rcbResponse.ClientID %>").get_selectedItem().get_attributes().getAttribute("need_outbound_action") == "Y") {

                    if ($find("<%= rcbOutBoundType.ClientID %>").get_value() == "" && document.getElementById("<%= lblRecipientDisp.ClientID %>").innerHTML != "STATE") {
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
                            alert("Please enter valid Fax#");
                            args.set_cancel(true);
                            return false;
                        }
                    }

                    else if ($find("<%= rcbOutBoundType.ClientID %>").get_value() == "MAIL" ||
                    (document.getElementById("<%= lblOutBoundTypeMail.ClientID %>").innerHTML == "Mail" && document.getElementById("<%= lblRecipientDisp.ClientID %>").innerHTML == "STATE")) {

                        if (($find("<%= rtbCarName.ClientID %>").get_value()).trim() == "") {
                            alert("Please enter Recipient Name");
                            args.set_cancel(true);
                            return false;
                        }
                        if (($find("<%= rtbAddress1.ClientID %>").get_value()).trim() == "") {
                            alert("Please enter Recipient Address 1");
                            args.set_cancel(true);
                            return false;
                        }

                        if (($find("<%= rtbCity.ClientID %>").get_value()).trim() == "") {
                            alert("Please enter Recipient City");
                            args.set_cancel(true);
                            return false;
                        }
                        if (($find("<%= rtbState.ClientID %>").get_value()).trim() == "") {
                            alert("Please enter Recipient State");
                            args.set_cancel(true);
                            return false;
                        }

                        if (($find("<%= rtbCarrZip.ClientID %>").get_value()).trim() == "") {
                            alert("Please enter Recipient Zip");
                            args.set_cancel(true);
                            return false;
                        }
                    }
                    if (l_needActFlag == "Y" && document.getElementById("<%= lblRecipientDisp.ClientID %>").innerHTML == "CARRIER") {

                        if ($find("<%= rcbCvrSheet.ClientID %>").get_value() == "") {
                            alert("Please Select Cover Sheet");
                            args.set_cancel(true);
                            return false;
                        }
                    }
                    if (document.getElementById("<%= lblAROutCount.ClientID %>").innerHTML == "0") {
                        if ($find("<%= rlbMRecord.ClientID %>").get_checkedItems().length == 0 && document.getElementById("<%= lblRecipientDisp.ClientID %>").innerHTML == "CARRIER") {
                            alert("Please select atleast one document type / Attach atleast one OUTBOUNDAR Document");
                            args.set_cancel(true);
                            return false;
                        }
                    }
                }

                if ($find("<%= rcbCvrSheet.ClientID %>").get_value() == "NO_CLAIM") {
                    if ($find("<%= rtbCoverSheetValue.ClientID %>").get_value() == "") {
                        alert("Please enter content for no claim on file.");
                        args.set_cancel(true);
                        return false;
                    }
                }

//                if ($find("<%= rcbCvrSheet.ClientID %>").get_value() == "CUSTOM") {
//                    if ($find("<%= rtbCoverSheetValue.ClientID %>").get_value() == "") {
//                        alert("Please enter content for medical records.");
//                        args.set_cancel(true);
//                        return false;
//                    }
//                }

                if (($find("<%= rtbNotes.ClientID %>").get_value()).trim() == "") {
                    alert("Please enter notes.");
                    args.set_cancel(true);
                    return false;
                }
            }


            var list = $find("<%= rlbMRecord.ClientID %>");
            var items = list.get_checkedItems();
            for (var i = 0; i < items.length; i++) {
                //  Direct downloading of document 
                if (list.get_checkedItems()[i].get_text() == "HCFA") {
                    var dataItems = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().get_dataItems();
                    var sum = "";
                    for (var item = 0; item < dataItems.length; item++) {
                        if ($find("<%= rgClaimDetail.ClientID %>").get_masterTableView().get_dataItems()[item].getDataKeyValue("EdiClmCnt") == "0") {
                            if (sum == "") {
                                sum = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().get_dataItems()[item].getDataKeyValue("claimNo");
                            }
                            else {
                                sum = sum + ", " + $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().get_dataItems()[item].getDataKeyValue("claimNo");
                            }
                            if (sum != "") {
                                alert("HCFA form not generated for the claim(s) " + sum);
                                args.set_cancel(true);
                                return false;
                            }
                        }
                    }
                }
            }

            if (document.getElementById("<%= lblRecipientDisp.ClientID %>").innerHTML == "STATE") {
                if ($find("<%= rcbNewComplaintAppeal.ClientID %>").get_value() == "") {
                    alert("Please select Cover Sheet.");
                    args.set_cancel(true);
                    return false;
                }
                if (($find("<%= rtbDenialReason.ClientID %>").get_value()).trim() == "") {
                    alert("Please enter Denial Reason");
                    args.set_cancel(true);
                    return false;
                }


                var rgInBoundAttach = $find("<%= rgInBoundAttach.ClientID%>").get_masterTableView();

                PageMethods.GetOutBoundAttCnt(document.getElementById("<%= hfTxnID.ClientID %>").value,
                function GetAlertSuccess(result) {
                    if (result == "0") {
                        // check records exists in Attach required doc button
                        PageMethods.GetAttCount(document.getElementById("<%= hfTxnID.ClientID %>").value,
                        function GetAttSuccess(retval) {
                            if (retval[0] == "SUCCESS") {
                                if (retval[1] == "0") {
                                    alert("Please attach atleast One Outbound Document");
                                    args.set_cancel(true);
                                    return false;
                                }
                                else {
                                    if (rgInBoundAttach.get_selectedItems().length == 0) {
                                        alert("Please attach atleast One Outbound Document");
                                        args.set_cancel(true);
                                        return false;
                                    }
                                    else {
                                        var att_id = "";
                                        var attreccount = rgInBoundAttach.get_selectedItems().length;
                                        for (var index = 0; index < attreccount; index++) {
                                            if (att_id == "") {
                                                att_id = rgInBoundAttach.get_selectedItems()[index].getDataKeyValue("att_id");
                                            }
                                            else {
                                                att_id = att_id + "," + rgInBoundAttach.get_selectedItems()[index].getDataKeyValue("att_id");
                                            }
                                        }
                                        document.getElementById("<%= hfAttID.ClientID%>").value = att_id;
                                        document.getElementById("<%= btnSaveHidden.ClientID %>").click();
                                    }
                                }
                            }
                            else {
                                document.getElementById("<%= btnSaveHidden.ClientID %>").click();
                            }
                        },

                        function GetAttFailure(retval) {
                            alert(retval.get_message());
                            args.set_cancel(true);
                        });
                    }
                    else {
                        document.getElementById("<%= btnSaveHidden.ClientID %>").click();
                    }
                },

                function GetAlertFailure(result) {
                    alert(result.get_message());
                    args.set_cancel(true);
                });
                return false;

            }

            else {
                document.getElementById("<%= btnSaveHidden.ClientID %>").click();
            }

        }
        //-------------------------------------------- Save button event - end ---------------------------------------------------------------------//


        //-------------------------------------------- Preview button event - start ---------------------------------------------------------------------//
        function rbPreviewMR_OnClientClicking(sender, args) {
            // added by sridevi 
            document.getElementById("<%= hfTypedValue1.ClientID %>").value = "";
            document.getElementById("<%= hfTypedValue2.ClientID %>").value = "";

            if ($find("<%= rcbResponse.ClientID %>").get_value() == "") {
                alert("Please select Response.");
                args.set_cancel(true);
                return false;
            }
            if ($find("<%= rcbOutBoundType.ClientID %>").get_value() == "" && document.getElementById("<%= lblRecipientDisp.ClientID %>").innerHTML != "STATE") {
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
                    alert("Please enter valid Fax#");
                    args.set_cancel(true);
                    return false;
                }
            }
            else if ($find("<%= rcbOutBoundType.ClientID %>").get_value() == "MAIL" ||
             (document.getElementById("<%= lblOutBoundTypeMail.ClientID %>").innerHTML == "Mail" && document.getElementById("<%= lblRecipientDisp.ClientID %>").innerHTML == "STATE")) {

                if (($find("<%= rtbCarName.ClientID %>").get_value()).trim() == "") {
                    alert("Please enter Recipient Name");
                    args.set_cancel(true);
                    return false;
                }
                if (($find("<%= rtbAddress1.ClientID %>").get_value()).trim() == "") {
                    alert("Please enter Recipient Address 1");
                    args.set_cancel(true);
                    return false;
                }

                if (($find("<%= rtbCity.ClientID %>").get_value()).trim() == "") {
                    alert("Please enter Recipient City");
                    args.set_cancel(true);
                    return false;
                }
                if (($find("<%= rtbState.ClientID %>").get_value()).trim() == "") {
                    alert("Please enter Recipient State");
                    args.set_cancel(true);
                    return false;
                }
                if (($find("<%= rtbCarrZip.ClientID %>").get_value()).trim() == "") {
                    alert("Please enter Recipient Zip");
                    args.set_cancel(true);
                    return false;
                }
            }

            if ($find("<%= rcbCvrSheet.ClientID %>").get_value() == "" && document.getElementById("<%= lblRecipientDisp.ClientID %>").innerHTML == "CARRIER") {
                alert("Please Select Cover Sheet");
                args.set_cancel(true);
                return false;
            }

            if (document.getElementById("<%= lblRecipientDisp.ClientID %>").innerHTML == "STATE") {

                if ($find("<%= rcbNewComplaintAppeal.ClientID %>").get_value() == "") {
                    alert("Please select Cover Sheet.");
                    args.set_cancel(true);
                    return false;
                }
                if (($find("<%= rtbDenialReason.ClientID %>").get_value()).trim() == "") {
                    alert("Please enter Denial Reason");
                    args.set_cancel(true);
                    return false;
                }
            }

            // Added by Sridevi on 01-05-2017
            document.getElementById("<%= hfTypedValue1.ClientID %>").value = $find("<%= rtbCoverSheetValue.ClientID %>").get_value();
            document.getElementById("<%= hfTypedValue2.ClientID %>").value = $find("<%= rtbCoverSheetValue2.ClientID %>").get_value();

            if ($find("<%= rcbCvrSheet.ClientID %>").get_value() == "NO_CLAIM") {
                if ($find("<%= rtbCoverSheetValue.ClientID %>").get_value() == "") {
                    alert("Please enter content for no claim on file.");
                    args.set_cancel(true);
                    return false;
                }
            }

//            if ($find("<%= rcbCvrSheet.ClientID %>").get_value() == "CUSTOM") {
//                if ($find("<%= rtbCoverSheetValue.ClientID %>").get_value() == "") {
//                    alert("Please enter content for medical records.");
//                    args.set_cancel(true);
//                    return false;
//                }
//            }

            if ($find("<%= rcbOutBoundType.ClientID %>").get_value() != "") {

                if (document.getElementById("<%= lblAROutCount.ClientID %>").innerHTML == "0") {

                    if ($find("<%= rlbMRecord.ClientID %>").get_checkedItems().length == 0 && document.getElementById("<%= lblRecipientDisp.ClientID %>").innerHTML == "CARRIER") {
                        alert("Please select atleast one document type / Attach atleast one OUTBOUNDAR Document");
                        args.set_cancel(true);
                        return false;
                    }
                }
            }



            var list = $find("<%= rlbMRecord.ClientID %>");
            var items = list.get_checkedItems();


            if (document.getElementById("<%= lblAROutCount.ClientID %>").innerHTML == "0") {
                if (items.length == 1) {
                    if (list.findItemByValue("P_HCFA").get_checked() == true) {
                        if (Number(document.getElementById("<%= lblHCFACount.ClientID %>").innerHTML) == 0) {
                            document.getElementById("<%= btnViewDoc.ClientID %>").click();
                            args.set_cancel(true);
                            return false;
                        }
                    }

                    else {
                        if (list.findItemByValue("P_HCFA").get_checked() == false) {
                            document.getElementById("<%= btnViewDoc.ClientID %>").click();
                            args.set_cancel(true);
                            return false;
                        }
                    }

                }
                else {
                    if (list.findItemByValue("P_HCFA").get_checked() == false) {
                        document.getElementById("<%= btnViewDoc.ClientID %>").click();
                        args.set_cancel(true);
                        return false;
                    }
                    else {
                        if (Number(document.getElementById("<%= lblHCFACount.ClientID %>").innerHTML) == 0) {
                            document.getElementById("<%= btnViewDoc.ClientID %>").click();
                            args.set_cancel(true);
                            return false;
                        }
                    }
                }
            }
        }
        //------------------------------- Preview button event - End ----------------------------------------------------//


        // -------------------------------Calling attachment window close - start ------------------------------------------------//
        function ucAttachmentClose() {

            if (document.getElementById("<%= hfRecipient.ClientID %>").value != "STATE") {
                if (IsClaimAttachView) {
                    document.getElementById("<%= btnAttClose.ClientID %>").click();
                    IsClaimAttachView = false;
                }
            }

            else {
                if (document.getElementById("<%= hfRecipient.ClientID %>").value == "STATE") {
                    document.getElementById("<%= tdCoverSheetrcb.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdrcbOutBoundType.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdOutBoundTypeMail.ClientID %>").style.display = "";
                    document.getElementById("<%= tdNewComplaintAppeal.ClientID %>").style.display = "";
                    document.getElementById("<%= tdCoverSheetlbl.ClientID %>").style.display = "";
                    $find("<%= rtbCvrSheet.ClientID %>").set_visible(true); 
                    $find("<%= rtbCoverSheetValue.ClientID %>").set_visible(false);
                    $find("<%= rtbCoverSheetValue2.ClientID %>").set_visible(false);
                    document.getElementById("<%= tdDenialReasonlabel.ClientID %>").style.display = "";
                    document.getElementById("<%= tdDenialReasontextbox.ClientID %>").style.display = "";
                    document.getElementById("<%= tdMail.ClientID %>").style.display = "";
                    document.getElementById("<%= tdimgViewAllInbountAttment.ClientID %>").style.display = "";
                    document.getElementById("<%= tdMedRec.ClientID %>").style.display = "";
                    PageMethods.GetStateCode(document.getElementById("<%= hfTxnID.ClientID %>").value, GetStateCodeSuccess, GetStateCodeFailure);
                    function GetStateCodeSuccess(result) {

                        if (result[0] != "SUCCESS") {
                            alert(result[0]);
                            return false;
                        }
                        else {
                            if (result[1] == null) {
                                document.getElementById("<%= lblProviderBasedState.ClientID %>").innerHTML = "";
                                document.getElementById("<%= tdProState.ClientID %>").style.display = "none";
                            }
                            else {
                                document.getElementById("<%= lblProviderBasedState.ClientID %>").innerHTML = result[1];
                                document.getElementById("<%= tdProState.ClientID %>").style.display = "";
                                document.getElementById("<%= tdProviderBasedState.ClientID %>").style.display = "";
                            }
                        }
                    }

                    function GetStateCodeFailure(result) {
                        alert(result.get_message());
                        return false;
                    }
                    var rcbRecState = "";

                    if ($find("<%= rcbRecState.ClientID %>").get_selectedItem() == null) {
                        rcbRecState = "";
                    }
                    else {
                        rcbRecState = $find('<%=rcbRecState.ClientID %>').get_selectedItem().get_text();
                    }
                    PageMethods.GetAddress(rcbRecState, MailtoAddressSuccess1, MailtoAddressFailure1);

                    function MailtoAddressSuccess1(result) {
                        if (result[0] != "SUCCESS") {
                            alert(result[0]);
                            return false;
                        }
                        else {
                            if (result[1] != null) {
                                document.getElementById("<%= hfBindAddress.ClientID %>").value = result[1];
                                $find("<%= rtbCarName.ClientID %>").set_value(result[1].split("|")[1]);
                                $find("<%= rtbAddress1.ClientID %>").set_value(result[1].split("|")[2]);
                                $find("<%= rtbAddr2.ClientID %>").set_value(result[1].split("|")[3]);
                                $find("<%= rtbCity.ClientID %>").set_value(result[1].split("|")[4]);
                                $find("<%= rtbState.ClientID %>").set_value(result[1].split("|")[5]);
                                $find("<%= rtbCarrZip.ClientID %>").set_value(result[1].split("|")[6]);
                                $find("<%= rtbState.ClientID %>").disable();
                                showmail();
                            }
                        }
                    }

                    function MailtoAddressFailure1(result) {
                        alert(result.get_message());
                        return false;
                    }

                    var list = $find("<%= rlbMRecord.ClientID %>");
                    var items = list.get_items();

                    for (var i = 0; i < items.get_count(); i++) {
                        if (list.getItem(i).get_text() == "HCFA") {
                            list.getItem(i).set_visible(false);
                        }
                        if (list.getItem(i).get_text() == "Medical Record") {
                            list.getItem(i).set_visible(true);
                            list.getItem(i).set_checked(true);
                            var listbox = $find("<%= rlbMRecord.ClientID %>");
                            var item = listbox.get_items().getItem(0);
                            item.disable()
                        }
                    }
                    document.getElementById("<%= tblRb.ClientID %>");
                }
                document.getElementById("<%= tdHCFAValues.ClientID %>").style.display = "none";
            }
        }
        // ---------------------------------Calling attachment window close - end -------------------------------------------------//


        function rbClearAR_OnClientClicking(sender, args) {
            var list = $find("<%= rlbMRecord.ClientID %>");
            var items = list.get_checkedItems();
            for (var i = 0; i < items.length; i++) {
                list.get_checkedItems()[0].uncheck();
            }

            document.getElementById("<%= tdHCFAValues.ClientID %>").style.display = "none";
            ClearARActFlag = 'Y';
            clearARRecords();
            return false;
        }

        function rbCloseAR_OnClientClicking(sender, args) {
            ClearARActFlag = 'Y';
            clearARRecords();
            $find("<%= rwIVR.ClientID %>").close();
            var dataItems = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().get_dataItems();
            for (var item = 0; item < dataItems.length; item++) {
                dataItems[item].set_expanded(false);
            }

            if (document.getElementById("<%= hfRefreshClose.ClientID %>").value == "N") {
                $find("<%= rwARQueueTxns.ClientID %>").close();
                args.set_cancel(true);
                return false;
            }
            else {
                document.getElementById("<%= btnCloseRefresh.ClientID %>").click();
            }

        }

        function rbCloseAR_OnClientClicked(sender, args) {
            ClearARActFlag = 'Y';
            clearARRecords();
            var dataItems = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().get_dataItems();
            for (var item = 0; item < dataItems.length; item++) {
                dataItems[item].set_expanded(false);
            }
        }

        function clearARRecords() {
            var rcbAction = $find("<%= rcbAction.ClientID %>");
            var rcbOutBoundType = $find("<%= rcbOutBoundType.ClientID %>");
            var rcbResponse = $find("<%= rcbResponse.ClientID %>");
            var rcbCvrSheet = $find("<%= rcbCvrSheet.ClientID %>");
            var rcbReason = $find("<%= rcbReason.ClientID %>");
            var rcbNewComplaintAppeal = $find("<%= rcbNewComplaintAppeal.ClientID %>");

            rcbNewComplaintAppeal.clearSelection();
            rcbNewComplaintAppeal.set_value("");
            rcbNewComplaintAppeal.set_text("");
            if (ClearARActFlag == 'Y') {
                rcbAction.clearSelection();
                rcbAction.set_value("");
                rcbAction.set_text("");
                $find("<%= rtbNotes.ClientID %>").set_value("");
            }

            rcbResponse.clearSelection();
            rcbResponse.set_value("");
            rcbResponse.set_text("");

            rcbOutBoundType.clearSelection();
            rcbOutBoundType.set_value("");
            rcbOutBoundType.set_text("");

            rcbCvrSheet.clearSelection();
            rcbCvrSheet.set_value("");
            rcbCvrSheet.set_text("");

            rcbReason.clearSelection();
            rcbReason.set_value("");
            rcbReason.set_text("");


            $find("<%= rtbCorrectedNotes.ClientID %>").set_value("");
            document.getElementById("<%= cbCorrected.ClientID %>").checked = false;
            $find("<%= rtbFax.ClientID %>").set_value("");
            $find("<%= rtbCarName.ClientID %>").set_value("");
            $find("<%= rtbAddress1.ClientID %>").set_value("");
            $find("<%= rtbAddr2.ClientID %>").set_value("");
            $find("<%= rtbCity.ClientID %>").set_value("");
            $find("<%= rtbState.ClientID %>").set_value("");
            $find("<%= rtbCarrZip.ClientID %>").set_value("");

            $find("<%= rtbFaxAttention.ClientID %>").set_value("");
            $find("<%= rtbAttention.ClientID %>").set_value("");
            $find("<%= rdpfollowupDate.ClientID %>").set_selectedDate(null);
            $find("<%= rdpfollowupDate.ClientID %>").set_enabled(false);
            $find("<%= rtbNxtARCat.ClientID %>").set_value("");
            $find("<%= rtbDenialReason.ClientID %>").set_value("");
            $find("<%= rtbMailToAddress.ClientID %>").set_value("");          
            $find("<%= rtbCvrSheet.ClientID %>").set_value("");
            var masterTable = $find("<%= rgInBoundAttach.ClientID %>").get_masterTableView();
            var row = masterTable.get_dataItems();
            for (var i = 0; i < row.length; i++) {
                masterTable.get_dataItems()[i].set_selected(false);
            }
        }



        function rcbOutBoundType_OnClientSelectedIndexChanged(sender, args) {
            var rcbOutBoundType = $find("<%= rcbOutBoundType.ClientID %>").get_value();
            if (document.getElementById("<%= lblFaxMail.ClientID %>") != null) {
                var Faxmail = document.getElementById("<%= lblFaxMail.ClientID %>").innerHTML.split("|");
                var Address1, address2, city, zip, state, carrname, fax;
                carrname = Faxmail[0];
                fax = Faxmail[1];
                Address1 = Faxmail[2];
                address2 = Faxmail[3];
                city = Faxmail[4];
                state = Faxmail[5];
                zip = Faxmail[6];
            }

            if (rcbOutBoundType == "FAX") {
                document.getElementById("<%= tdFax.ClientID %>").style.display = "";
                $find("<%= rtbFax.ClientID %>").set_value(fax);
                $find("<%= rtbCarName.ClientID %>").set_value("");
                $find("<%= rtbAttention.ClientID %>").set_value("");
                $find("<%= rtbAddress1.ClientID %>").set_value("");
                $find("<%= rtbAddr2.ClientID %>").set_value("");
                $find("<%= rtbCity.ClientID %>").set_value("");
                $find("<%= rtbState.ClientID %>").set_value("");
                $find("<%= rtbCarrZip.ClientID %>").set_value("");
                document.getElementById("<%= tdMail.ClientID %>").style.display = "none";
            }
            else if (rcbOutBoundType == "MAIL") {
                document.getElementById("<%= tdFax.ClientID %>").style.display = "none";
                document.getElementById("<%= tdMail.ClientID %>").style.display = "";
                $find("<%= rtbFax.ClientID %>").set_value("");
                $find("<%= rtbFaxAttention.ClientID %>").set_value("");
                $find("<%= rtbCarName.ClientID %>").set_value(carrname);
                $find("<%= rtbAddress1.ClientID %>").set_value(Address1);
                $find("<%= rtbAddr2.ClientID %>").set_value(address2);
                $find("<%= rtbCity.ClientID %>").set_value(city);
                $find("<%= rtbState.ClientID %>").set_value(state.trim());
                $find("<%= rtbCarrZip.ClientID %>").set_value(zip);
                showmail();
            }
            else {
                document.getElementById("<%= tdFax.ClientID %>").style.display = "none";
                document.getElementById("<%= tdMail.ClientID %>").style.display = "none";
            }
            ResizeARWindow();
        }

        function rwARQueueTxns_OnClientClose(sender, args) {

        }

        //-------------------------------- Carrier website details - start -----------------------------------------------//
        function imgWebsite_OnClientClick(sender) {
            BindUrl();
            return false;
        }

        function BindUrl() {
            var rgUrlWebsite = $find("<%= rgUrlWebsite.ClientID %>").get_masterTableView();
            wsPreAuthQueue.GetCarrierWebsite(document.getElementById("<%= hfStuinsInfoID.ClientID %>").value, GetCarrierWebsiteSuccess, GetCarrierWebsiteFailure);
        }

        function rgUrlWebsite_OnRowDataBound(sender, args) {
            // manually set the hyperlink's title
            var item = args.get_item();
            var dataItem = args.get_dataItem();
            var link = item.get_cell("urldescription").getElementsByTagName("a")[0];
            link.innerHTML = dataItem.URL;
            link.href = dataItem.URL;
            link.title = dataItem.URL;
        }

        function rgUrlWebsite_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (scrollArea != null) {
                if (100 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgUrlWebsite.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgUrlWebsite.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = dataHeight + "px";
                    $find("<%= rgUrlWebsite.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgUrlWebsite.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }
        }

        function GetCarrierWebsiteSuccess(UrlList) {
            var rgUrlWebsite = $find("<%= rgUrlWebsite.ClientID %>").get_masterTableView();
            if (UrlList.length > 0) {
                if (UrlList[0].ErrMsg == "SUCCESS") {
                    rgUrlWebsite.set_virtualItemCount(UrlList[0].RowCount);
                    rgUrlWebsite.set_dataSource(UrlList);
                    rgUrlWebsite.dataBind();
                    $find("<%= rwWebSiteAddress.ClientID  %>").show();
                }
                else {
                    alert(UrlList[0].ErrMsg);
                }
            }
            else {
                EmptyGridCarrierWebsite();
            }
        }

        function GetCarrierWebsiteFailure() {
            alert("Problem in getting carrier website. Please contact Administrator.")
        }

        function EmptyGridCarrierWebsite() {
            $find("<%=rgUrlWebsite.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%=rgUrlWebsite.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwWebSiteAddress.ClientID  %>").show();
            return false;
        }

        function rwWebSiteAddress_OnClientShow(sender, args) {
            rgUrlWebsite_GridCreated($find("<%= rgUrlWebsite.ClientID %>"), '')
        }
        //-----------------------------------Carrier website details - start ----------------------------------------//

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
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

        function rgClaimLineDetails_OnCommand(sender, args) {

        }

        function rgClaimLineDetails_OnGridCreated(sender, args) {

            sender.MasterTableView.get_element().style.fontSize = "8pt";
            sender.MasterTableView.get_element().style.backgroundColor = "#FFE4E1";
            sender.MasterTableView.get_element().style.vAlign = "top";
        }

        function rgClaimLineDetails_OnRowDataBound(sender, args) {
            var Row;

            Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "amtCharge").style.textAlign = "Right";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "AR_amt").style.textAlign = "Right";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "clmDetOpenAmt").style.textAlign = "Right";

            sender.get_masterTableView().getCellByColumnUniqueName(Row, "procCode").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "DX_Code").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "Modifier").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "amtCharge").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "clmDetOpenAmt").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "AR_amt").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "cpt_desc").style.verticalAlign = "top";
            Row.get_element().style.backgroundColor = "#FFE4E1";

            sender.get_masterTableView().getCellByColumnUniqueName(Row, "Allocation").onclick = function () { Allocation_onclick(sender, args.get_dataItem()['claimdetno'], args.get_dataItem()['amd_clm_hdr_id'], args.get_dataItem()['procCode'], args.get_item().get_itemIndexHierarchical()) };
        }


        function rgClaimLineDetails_OnRowSelecting(sender, args) {
            args.set_cancel(true);
        }

        //----------------------------------------- Separate Claims - start ------------------------------------------------//
        function lnkSepClaims_OnClientClick(sender) {

            document.getElementById("<%= rbSepClaims.ClientID %>").click();
            return false;
        }

        function rgCurTxnClms_GridCreated(sender, args) {

            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var decidedHt = browserWinHeight - 450;

            if (scrollArea != null) {
                if (decidedHt > dataHeight) {
                    if (dataHeight == 0) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = dataHeight + 10 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
                else {
                    scrollArea.style.height = "150px";
                    sender.GridHeaderDiv.style.marginRight = "0px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }
            $find("<%= rwSepClaims.ClientID %>").set_height(document.getElementById("<%= tblSepClaims.ClientID %>").clientHeight + 50);

        }

        function rwSepClaims_OnClientShow(sender, args) {
            rgCurTxnClms_GridCreated($find("<%= rgCurTxnClms.ClientID %>"), "");

            $find("<%= rtbSepCatNotes.ClientID %>").set_value("");
            $find("<%= rwSepClaims.ClientID%>").set_height(document.getElementById("<%= tblSepClaims.ClientID %>").offsetHeight + 50);
        }

        function rbCreatAR_OnClientClicking(sender, args) {
            if ($find("<%= rgCurTxnClms.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                alert("Please select atleast one claim.");
                args.set_cancel(true);
                return false;
            }

            if ($find("<%= rgCurTxnClms.ClientID%>").get_masterTableView().get_selectedItems().length == $find("<%= rgCurTxnClms.ClientID%>").get_masterTableView().get_dataItems().length) {
                alert("Please unselect atleast one claim.");
                args.set_cancel(true);
                return false;
            }

            if ($find("<%= rtbSepCatNotes.ClientID %>").get_value() == "") {
                alert("Please enter Notes.");
                args.set_cancel(true);
                return false;
            }

        }

        function set_Windowtitle(titlte) {
            $find("<%= rwARQueueTxns.ClientID %>").set_title(titlte);
        }

        //----------------------------------- Separate Claims - End -----------------------------------------------------//



        //----------------------------------- Preview documents - Start -----------------------------------//
        function rwPreviewDoc_OnClientShow(sender, args) {
            rgPreviewDoc_OnGridCreated($find("<%= rgPreviewDoc.ClientID %>"), '');
        }

        // Added by Sridevi to Fix rtbCoversheet values clearing issue
        function rwPreviewDoc_OnClientClose(sender, args) {
            $find("<%= rtbCoverSheetValue.ClientID %>").set_value(document.getElementById("<%= hfTypedValue1.ClientID %>").value);
            $find("<%= rtbCoverSheetValue2.ClientID %>").set_value(document.getElementById("<%= hfTypedValue2.ClientID %>").value);
        }


        function rgPreviewDoc_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var decidedHt = browserWinHeight - 200;

            if (decidedHt > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
                sender.GridHeaderDiv.style.marginRight = "0px";
                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
            else {
                scrollArea.style.height = decidedHt + "px";
                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }

            $find("<%= rwPreviewDoc.ClientID %>").set_height(document.getElementById("<%= tblPreviewDoc.ClientID %>").clientHeight + 50);

        }
        //----------------------------------- Preview documents - End -----------------------------------//


        function rlbMRecord_OnClientItemChecked(sender, args) {

            if (args.get_item().get_text() == "HCFA") {
                if (args.get_item().get_checked() == true) {
                    document.getElementById("<%= rdbCopyHCFA.ClientID %>").checked = true;
                    document.getElementById("<%= tdHCFAValues.ClientID %>").style.display = "";
                }
                else {
                    document.getElementById("<%= tdHCFAValues.ClientID %>").style.display = "none";
                }

                ResizeARWindow();
            }
        }

        function cbBCCorrected_clicked(sender) {
            if (sender.checked == true) {
                document.getElementById("<%= lblcorrNotes.ClientID %>").style.display = "";
                $find("<%= rtbCorrectedNotes.ClientID %>").set_visible(true);
            }
            else {
                document.getElementById("<%= lblcorrNotes.ClientID %>").style.display = "none";
                $find("<%= rtbCorrectedNotes.ClientID %>").set_visible(false);
            }
            ResizeARWindow();
        }

        //----------------------------------- Claim notes radwindow start -----------------------------------//
        function rtbclmNotes_OnClick(sender, itemIndex) {
            var rwClmNotes = $find(sender.id.replace("rtbclmNotes", "rwClmNotes"));
            var rgClaimDetail = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView();
            rgClaimDetail.clearSelectedItems();
            rgClaimDetail.get_dataItems()[itemIndex].set_selected(true);
            rwClmNotes.show();
            rwClmNotes.set_title("Notes for Claim# " + rgClaimDetail.get_dataItems()[itemIndex].getDataKeyValue("claimNo"));
            var rtbRwClmNotes = $find(sender.id.replace("rtbclmNotes", "rwClmNotes_C_rtbRwClmNotes"));
            rtbRwClmNotes.focus();
            rtbRwClmNotes.set_value(sender.value);
        }

        function rbClmNotesClose_OnClick(sender, args) {
            var rtbRwClmNotes = $find(sender.get_id().replace("rbClmNotesClose", "rtbRwClmNotes"));
            var rtbclmNotes = $find(sender.get_id().replace("rwClmNotes_C_rbClmNotesClose", "rtbclmNotes"));

            $find(sender.get_id().replace("rwClmNotes_C_rbClmNotesClose", "rwClmNotes")).close();
            rtbclmNotes.set_value(rtbRwClmNotes.get_value());
        }
        //----------------------------------- Claim notes radwindow end -----------------------------------//

        //----------------------------------- Mail to Radwindow - start -----------------------------------//
        function rtbMailtoAddress_OnClick(sender) {
            if (document.getElementById("<%= hfRecipient.ClientID %>").value == "STATE") {
                var rcbRecState = "";
                if ($find("<%= rcbRecState.ClientID %>").get_selectedItem() == null) {
                    rcbRecState = "";
                }
                else {
                    rcbRecState = $find('<%=rcbRecState.ClientID %>').get_selectedItem().get_text();
                }

                PageMethods.GetAddress(rcbRecState, MailtoAddressSuccess, MailtoAddressFailure);
                return false;
            }
            else {

                $find("<%= rwMailTo.ClientID %>").show();
                $find("<%= rtbCarName.ClientID %>").focus();
            }
        }

        function MailtoAddressSuccess(result) {
            if (result[0] != "SUCCESS") {
                alert(result[0]);
                return false;
            }
            else {
                $find("<%= rwMailTo.ClientID %>").show();
                $find("<%= rtbCarName.ClientID %>").focus();
                if (result[1] != null) {
                    document.getElementById("<%= hfBindAddress.ClientID %>").value = result[1];
                    $find("<%= rtbCarName.ClientID %>").set_value(result[1].split("|")[1]);
                    $find("<%= rtbAddress1.ClientID %>").set_value(result[1].split("|")[2]);
                    $find("<%= rtbAddr2.ClientID %>").set_value(result[1].split("|")[3]);
                    $find("<%= rtbCity.ClientID %>").set_value(result[1].split("|")[4]);
                    $find("<%= rtbState.ClientID %>").set_value(result[1].split("|")[5]);
                    $find("<%= rtbCarrZip.ClientID %>").set_value(result[1].split("|")[6]);
                    $find("<%= rwMailTo.ClientID %>").show();
                    $find("<%= rtbCarName.ClientID %>").focus();
                    $find("<%= rtbState.ClientID %>").disable();
                }
            }
        }

        function MailtoAddressFailure(result) {
            alert(result.get_message());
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
        //----------------------------------- Mail to Radwindow - end -----------------------------------//


        //----------------------------------- common notes Radwindow - start -----------------------------------//
        function rtbNotes_OnClick(sender) {
            $find("<%= rtbCommonNotes.ClientID %>").set_value($find("<%= rtbNotes.ClientID %>").get_value());
            $find("<%= rwCommonNotes.ClientID %>").show();
            $find("<%= rwCommonNotes.ClientID %>").set_title("Notes for Ref#" + document.getElementById("<%= hfTxnID.ClientID %>").value);
            $find("<%= rtbCommonNotes.ClientID %>").focus();
        }

        function rbCommonNotesClose_OnClick(sender, args) {
            $find("<%= rtbNotes.ClientID %>").set_value($find("<%= rtbCommonNotes.ClientID %>").get_value());
            $find("<%= rwCommonNotes.ClientID %>").close();
        }
        //----------------------------------- common notes Radwindow - end -----------------------------------//

        //----------------------------------- cover sheet info Radwindow - start -----------------------------------//
        function rtbCoverSheetValue_OnClick(sender) {

            document.getElementById("<%= tblCoverSheetNote2.ClientID %>").style.display = "none";
            document.getElementById("<%= tblCoverSheetNote1.ClientID %>").style.display = "inline";
            $find("<%= rtbRwCoverSheetNotes.ClientID %>").set_value($find(sender.id).get_value());
            $find("<%= rwCoverSheetNote.ClientID %>").show();
            $find("<%= rwCoverSheetNote.ClientID %>").set_title("Coversheet notes for " + $find("<%= rcbCvrSheet.ClientID %>").get_text());
            $find("<%= rtbRwCoverSheetNotes.ClientID %>").focus();
        }

        function rtbCoverSheetValue2_OnClick(sender) {
            document.getElementById("<%= tblCoverSheetNote1.ClientID %>").style.display = "none";
            document.getElementById("<%= tblCoverSheetNote2.ClientID %>").style.display = "inline";
            $find("<%= rtbRwCoverSheetNotes2.ClientID %>").set_value($find(sender.id).get_value());
            $find("<%= rwCoverSheetNote.ClientID %>").show();
            $find("<%= rwCoverSheetNote.ClientID %>").set_title("Coversheet notes for " + $find("<%= rcbCvrSheet.ClientID %>").get_text());
            $find("<%= rtbRwCoverSheetNotes2.ClientID %>").focus();
        }

        function rbCoversheetNoteClose_OnClick(sender, args) {
            $find("<%= rtbCoverSheetValue.ClientID %>").set_value($find("<%= rtbRwCoverSheetNotes.ClientID %>").get_value());
            $find("<%= rwCoverSheetNote.ClientID %>").close();
        }


        function rbCoversheetNoteClose2_OnClick(sender, args) {
            $find("<%= rtbCoverSheetValue2.ClientID %>").set_value($find("<%= rtbRwCoverSheetNotes2.ClientID %>").get_value());
            $find("<%= rwCoverSheetNote.ClientID %>").close();
        }

        //----------------------------------- cover sheet info Radwindow - end -----------------------------------//


        function rtbclmPayCtrlNo_OnClick(sender, itemIndex) {
            var rgClaimDetail = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView();
            rgClaimDetail.clearSelectedItems();
            rgClaimDetail.get_dataItems()[itemIndex].set_selected(true);
        }

        function TextBox_OnKeyDown(NextCtrlID, PrevCtrlID) {
            if ((event.shiftKey) && (event.keyCode == 9)) { // While Pressing Shift and Tab Key
                if (PrevCtrlID != "")
                    $find(PrevCtrlID).focus();

                return false;
            }
            else if (event.keyCode == 9) { // While Pressing Tab Key
                if (NextCtrlID != "")
                    $find(NextCtrlID).focus();

                return false;
            }
        }

        function imgARHistory_OnClientClick(sender, selectIndex) {
            var rgClaimDetail = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView();
            rgClaimDetail.clearSelectedItems();
            rgClaimDetail.get_dataItems()[selectIndex].set_selected(true);

            document.getElementById("<%= hfAMDclmhdrID.ClientID %>").value = rgClaimDetail.get_selectedItems()[0].getDataKeyValue("claimNo");
            var pm_ar_q_txn_id = rgClaimDetail.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
            var Dos = rgClaimDetail.get_selectedItems()[0].getDataKeyValue("dos");
            BindClaimHistory(pm_ar_q_txn_id, document.getElementById("<%= hfAMDclmhdrID.ClientID %>").value, Dos);
            return false;
        }

        function imgReceiptHist_OnClientClick(sender, selectIndex) {
            var rgClaimDetail = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView();
            rgClaimDetail.clearSelectedItems();
            rgClaimDetail.get_dataItems()[selectIndex].set_selected(true);

            document.getElementById("<%= hfAMDclmhdrID.ClientID %>").value = rgClaimDetail.get_selectedItems()[0].getDataKeyValue("claimNo");
            var Dos = rgClaimDetail.get_selectedItems()[0].getDataKeyValue("dos");
            BindReceiptDetails(document.getElementById("<%= hfAMDclmhdrID.ClientID %>").value, Dos);
            return false;
        }


        function rwARHistory_OnClientClose(sender, args) {
            IsClaimAttachView = false;
        }

        function rwReceiptHistory_OnClientClose(sender, args) {
            IsClaimAttachView = false;
        }

        function rwARHistory_OnClientShow(sender, args) {
            rgClmDetailHist_OnGridCreated($find("<%=rgClmDetailHist.ClientID %>"), "");
        }

        function rwReceiptHistory_OnClientShow(sender, args) {
            rgReceiptDetail_GridCreated($find("<%= rgReceiptDetail.ClientID %>"), "");
        }


        //----------------------------------- Edi history - start -----------------------------------//
        function rgEdiClaimHistories_OnCommand(sender, args) {
        }


        function img_onclick(sender, EDIClmHdrID, EDIBatchID) {
            document.getElementById("<%= hfEDIHCFA.ClientID %>").value = EDIClmHdrID + "|" + EDIBatchID;
            document.getElementById("<%= btnHCFA.ClientID %>").click();
            return false;
        }

        function rgEdiClaimHistories_OnRowDataBound(sender, args) {
            if (args.get_dataItem().EdiClmHdrID == null) {
                $telerik.findElement(args.get_item().get_element(), "EdiClmHdrID").style.display = "none";
            }

            var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()]
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "StatusDate").style.textAlign = "center";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "StatusDate").style.verticalAlign = "top";

            sender.get_masterTableView().getCellByColumnUniqueName(Row, "ClaimPatAcctNum").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "PayerClmID").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "Source").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "DocType").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "Status").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "ClaimStatus").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "Message").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "EDIClmBatID").style.verticalAlign = "top";
        }

        function imgEDIHistory_OnClientClick(sender, selectIndex) {
            var rgClaimDetail = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView();
            rgClaimDetail.clearSelectedItems();
            rgClaimDetail.get_dataItems()[selectIndex].set_selected(true);
            document.getElementById("<%= hfAMDclmhdrID.ClientID %>").value = rgClaimDetail.get_selectedItems()[0].getDataKeyValue("claimNo");
            var Dos = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("dos");
            BindEDIClaimHistories(rgClaimDetail.get_selectedItems()[0].getDataKeyValue("claimNo"), selectIndex, Dos);
            return false;
        }

        function BindEDIClaimHistories(l_AMD_Clm_Hdr_ID, selIndex, Dos) {
            PageMethods.GetEDIClaimHistories(l_AMD_Clm_Hdr_ID,
                    function GetEDIClaimHistoriesSuccess(result) {
                        $find("<%= rgEdiClaimHistories.ClientID %>").get_masterTableView().clearSelectedItems();
                        if (result.length > 0) {
                            if (result[0].ErrorMsg == "SUCCESS") {
                                $find("<%= rgEdiClaimHistories.ClientID %>").get_masterTableView().set_dataSource(result)
                                $find("<%= rgEdiClaimHistories.ClientID %>").get_masterTableView().dataBind();
                            }
                            else {
                                alert(result[0].ErrorMsg);

                                return false;
                            }
                        }
                        else {
                            $find("<%= rgEdiClaimHistories.ClientID %>").get_masterTableView().set_dataSource(new Array());
                            $find("<%= rgEdiClaimHistories.ClientID %>").get_masterTableView().dataBind();
                        }

                        $find("<%= rwEdiClaimHistories.ClientID %>").set_title("EDI History - Claim# " + document.getElementById("<%= hfAMDclmhdrID.ClientID %>").value + " / DOS: " + Dos);
                        $find("<%= rwEdiClaimHistories.ClientID %>").show();
                        rgEdiClaimHistories_OnGridCreated($find("<%= rgEdiClaimHistories.ClientID %>"), "");


                    }, function GetEDIClaimHistoriesFailure(result) {
                        alert(result.get_message());
                    });

        }

        function rgEdiClaimHistories_OnGridCreated(sender, args) {

            var decidedHt = browserWinHeight - 200;

            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (decidedHt > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = decidedHt + "px";
            }

            $find("<%= rwEdiClaimHistories.ClientID %>").set_height(document.getElementById("<%= tblEdiClaimHistories.ClientID %>").clientHeight + 50);

        }
        //----------------------------------- Edi history - end -----------------------------------//

        function rgClmDetailHist_OnRowDataBound(sender, args) {

            var Row;
            var AttaColumnCell;
            Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()]
            AttaColumnCell = sender.get_masterTableView().getCellByColumnUniqueName(Row, "AttaColumn");

            if (args.get_dataItem().att_count != 0) {
                AttaColumnCell.style.backgroundColor = "#FFB6C1";
            }
            args.get_item().get_element().getElementsByTagName("span")[0].parentElement.style.textAlign = "center";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "AttaColumn").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "last_updated_date").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "resolver").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "PortalUser").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "response").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "ThisClaimNotes").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "notes").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "category").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "user_name").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "sys_closed").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "AttaColumn").onclick = function () { AttacColumn_onclick(args.get_dataItem()['pm_ar_queue_txn_id'], args.get_item().get_itemIndexHierarchical()) };
        }


        function rgPostedClaimDetails_OnRowDataBound(sender, args) {
            var Row;

            Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];

            sender.get_masterTableView().getCellByColumnUniqueName(Row, "allocation_date").style.textAlign = "center";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "amount").style.textAlign = "Right";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "ReceiptDate").style.textAlign = "center";

            sender.get_masterTableView().getCellByColumnUniqueName(Row, "allocation_code").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "allocation_date").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "amount").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "alloc_description").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "txn_type").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "memo").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "document_num").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "ReceiptDate").style.verticalAlign = "top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "allocation_type").style.verticalAlign = "top";

        }


        function AttacColumn_onclick(pm_ar_queue_txn_id, item_index) {
            var rgClmDetailHist = $find("<%= rgClmDetailHist.ClientID %>").get_masterTableView();
            rgClmDetailHist.clearSelectedItems();
            rgClmDetailHist.get_dataItems()[item_index].set_selected(true);
            document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_AR_QUEUE_TXN_ID";
            document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfPmARQueueTxnId").value = rgClmDetailHist.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
            document.getElementById("<%= ucVWAttachments.ClientID %>_hfShowHierarchy").value = "N";
            document.getElementById("<%= ucVWAttachments.ClientID %>_hfWindowTitle").value = "Claim# " + document.getElementById("<%= hfAMDclmhdrID.ClientID %>").value + " / Date: " + rgClmDetailHist.get_selectedItems()[0].getDataKeyValue("last_updated_date") + " / User: " + rgClmDetailHist.get_selectedItems()[0].getDataKeyValue("user_name") + " / AR Ref# " + rgClmDetailHist.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
            ucVWAttachments();
            return false;
        }


        // Existing AR

        function rgStuAR_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;

            if (scrollArea != null) {
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (stuopenclientHt > dataHeight) {
                    if (dataHeight == 0)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else {
                        scrollArea.style.height = dataHeight + 1 + "px";
                        $find("<%= rgStuOpenARTxns.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgStuOpenARTxns.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }

                else if (stuopenclientHt == dataHeight) {
                    scrollArea.style.height = dataHeight + 1 + "px";
                    $find("<%= rgClaimDetail.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgClaimDetail.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = stuopenclientHt + "px";
                    $find("<%= rgStuOpenARTxns.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgStuOpenARTxns.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "99%";
                }
                if ($find("<%= rgStuOpenARTxns.ClientID %>").get_masterTableView().get_selectedItems().length > 0)
                    scrollArea.scrollTop = $find("<%= rgStuOpenARTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }

        }


        function imgExistARAttment_OnClientClick(index) {

            var rgStuOpenARTxns = $find("<%= rgStuOpenARTxns.ClientID %>").get_masterTableView();
            rgStuOpenARTxns.clearSelectedItems();
            rgStuOpenARTxns.get_dataItems()[index].set_selected(true);
            document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_AR_QUEUE_TXN_ID";
            document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfPmARQueueTxnId").value = rgStuOpenARTxns.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
            document.getElementById("<%= ucVWAttachments.ClientID %>_hfShowHierarchy").value = "N";
            document.getElementById("<%= ucVWAttachments.ClientID %>_hfWindowTitle").value = "Attachment for AR Ref# " + $find("<%= rgStuOpenARTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
            ucVWAttachments();
            return false;
        }
        var Pm_Ar_Queue_Txn_Id_Val;
        function lnkVwCategory_OnClientClick(Row_index) {
            var rgStuOpenARTxns = $find("<%= rgStuOpenARTxns.ClientID %>").get_masterTableView();
            rgStuOpenARTxns.clearSelectedItems();
            rgStuOpenARTxns.get_dataItems()[Row_index].set_selected(true);
            var stu_id = rgStuOpenARTxns.get_dataItems()[Row_index].getDataKeyValue("stu_id");
            var Pm_Ar_queue_txn_id = rgStuOpenARTxns.get_dataItems()[Row_index].getDataKeyValue("pm_ar_queue_txn_id");
            var stu_ins_info_id = rgStuOpenARTxns.get_dataItems()[Row_index].getDataKeyValue("stu_ins_info_id");
            var StudentName = rgStuOpenARTxns.get_dataItems()[Row_index].getDataKeyValue("studentname");
            var CarrierName = rgStuOpenARTxns.get_dataItems()[Row_index].getDataKeyValue("pricarriername");
            var School = rgStuOpenARTxns.get_dataItems()[Row_index].getDataKeyValue("schoolname");
            var Owner = rgStuOpenARTxns.get_dataItems()[Row_index].getDataKeyValue("Owner");
            var application = rgStuOpenARTxns.get_dataItems()[Row_index].getDataKeyValue("application_name");
            Pm_Ar_Queue_Txn_Id_Val = rgStuOpenARTxns.get_dataItems()[Row_index].getDataKeyValue("pm_ar_queue_txn_id");
            GetVWARInfoRecords(stu_id, stu_ins_info_id, Pm_Ar_queue_txn_id, StudentName, CarrierName, School, document.getElementById("<%= hfTxnID.ClientID %>").value, Owner, document.getElementById("<%= hfOwner.ClientID %>").value, application_name, application, document.getElementById("<%= hfStuinsInfoID.ClientID %>").value, document.getElementById("<%= lblCarrierDisp.ClientID %>").innerHTML);
            return false;
        }

        function CloseWindowExistAR() {
            document.getElementById("<%= btnCloseExist.ClientID  %>").click();
        }


        function rbAssignToMe_OnClientClicking(sender, args) {
            if (!confirm("Are you sure you want to Assign AR Ref# " + document.getElementById("<%= hfTxnID.ClientID %>").value + " to you (" + ('<%= Session("Username") %>') + ")?")) {
                args.set_cancel(true);
                return false;
            }
            else {
                document.getElementById("<%= hfOwner.ClientID %>").value = ('<%= Session("Username") %>');
                return true;
            }
        }


        function imgAssign_OnClientClick(RowIndex) {

            var rgStuOpenARTxns = $find("<%= rgStuOpenARTxns.ClientID %>").get_masterTableView();

            rgStuOpenARTxns.clearSelectedItems();
            rgStuOpenARTxns.get_dataItems()[RowIndex].set_selected(true);

            if (!confirm("Are you sure you want to Assign AR Ref# " + rgStuOpenARTxns.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id") + " to you (" + ('<%= Session("Username") %>') + ")?"))
                return false;
            else
                return true;
        }

        ///////////////View AR Queue Start //////////////

        function imgVWbtnAttach_OnClientClick(sender) {
            var RowIndex = sender.getAttribute("RowIndex");
            var rgVWClaimDetail = $find("<%= ucViewARQueue.ClientID %>" + "_rwVWARQueueTxns" + "_C_rgVWClaimDetail").get_masterTableView();

            var ClmHdrId = rgVWClaimDetail.get_dataItems()[RowIndex].getDataKeyValue("claimNo");

            document.getElementById("<%= hfAMDclmhdrID.ClientID %>").value = rgVWClaimDetail.get_dataItems()[RowIndex].getDataKeyValue("claimNo");
            if (rgVWClaimDetail.get_dataItems()[RowIndex].getDataKeyValue("EdiClmCnt") == "1") {
                document.getElementById("<%= btnHCFA.ClientID %>").click();
                document.getElementById("<%= hfEDIHCFA.ClientID %>").value = "";
            }
            else {
                PageMethods.getEdiClam(ClmHdrId, getEdiClamSuccess, getEdiClamFailure);
                return false;
            }

            return false;
        }

        function imgVwARHistory_OnClientClick(sender) {
            var RowIndex = sender.getAttribute("RowIndex");
            var rgVWClaimDetail = $find("<%= ucViewARQueue.ClientID %>" + "_rwVWARQueueTxns" + "_C_rgVWClaimDetail").get_masterTableView();

            var ClmHdrId = rgVWClaimDetail.get_dataItems()[RowIndex].getDataKeyValue("claimNo");
            var pm_ar_queue_txn_id = rgVWClaimDetail.get_dataItems()[RowIndex].getDataKeyValue("pm_ar_queue_txn_id");
            var Dos = rgVWClaimDetail.get_dataItems()[RowIndex].getDataKeyValue("dos");
            document.getElementById("<%= hfAMDclmhdrID.ClientID %>").value = ClmHdrId;

            BindClaimHistory(pm_ar_queue_txn_id, ClmHdrId, Dos);
            return false;
        }

        function imgVwEDIHistory_OnClientClick(sender, args) {

            var RowIndex = sender.getAttribute("RowIndex");
            var rgVWClaimDetail = $find("<%= ucViewARQueue.ClientID %>" + "_rwVWARQueueTxns" + "_C_rgVWClaimDetail").get_masterTableView();
            var ClmHdrId = rgVWClaimDetail.get_dataItems()[RowIndex].getDataKeyValue("claimNo");
            var Dos = rgVWClaimDetail.get_dataItems()[RowIndex].getDataKeyValue("dos");
            document.getElementById("<%= hfAMDclmhdrID.ClientID %>").value = ClmHdrId;
            BindEDIClaimHistories(ClmHdrId, RowIndex, Dos);
            return false;
        }

        function imgVwReceiptHist_OnClientClick(sender) {
            var Index = sender.getAttribute("RowIndex");
            var rgVWClaimDetail = $find("<%= ucViewARQueue.ClientID %>" + "_rwVWARQueueTxns" + "_C_rgVWClaimDetail").get_masterTableView();
            var clm_hdr_id = rgVWClaimDetail.get_dataItems()[Index].getDataKeyValue("claimNo");
            var Dos = rgVWClaimDetail.get_dataItems()[Index].getDataKeyValue("dos");
            BindReceiptDetails(clm_hdr_id, Dos);
            return false;
        }

        function ImgVWAllocation_onclick(parentGrid, DetID, ClaimID, CPT, ItemIndex) {

            var ClaimLineGridTable = parentGrid.get_masterTableView();

            ClaimLineGridTable.clearSelectedItems();

            var rgVWClaimDetail = $find("<%= ucViewARQueue.ClientID %>" + "_rwVWARQueueTxns" + "_C_rgVWClaimDetail").get_masterTableView();
            var dataItems = rgVWClaimDetail.get_dataItems();
            for (var itemIndex = 0; itemIndex < dataItems.length; itemIndex++) {

                if (dataItems[itemIndex].getDataKeyValue("claimNo") == ClaimLineGridTable.get_dataItems()[ItemIndex].getDataKeyValue("amd_clm_hdr_id")) {
                    rgVWClaimDetail.clearSelectedItems();
                    dataItems[itemIndex].set_selected(true);

                    break;
                }
            }

            ClaimLineGridTable.get_dataItems()[ItemIndex].set_selected(true);

            BindAllocationDetails(DetID, ClaimID, CPT);

            return false;
        }


        function imgCorrsAttach_OnClientClick(Sender) {
            document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_AR_QUEUE_TXN_ID";
            document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfPmARQueueTxnId").value = Pm_Ar_Queue_Txn_Id_Val;
            document.getElementById("<%= ucVWAttachments.ClientID %>_hfShowHierarchy").value = "N";
            document.getElementById("<%= ucVWAttachments.ClientID %>_hfWindowTitle").value = "Attachment for AR Ref# " + Pm_Ar_Queue_Txn_Id_Val;
            ucVWAttachments();
            return false;
        }


        function imgWrkCorrsAttach_OnClientClick(Sender) {
            var MainARTxnId = document.getElementById("<%= hfTxnID.ClientID %>").value;
            document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_AR_QUEUE_TXN_ID";
            document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfPmARQueueTxnId").value = MainARTxnId;
            document.getElementById("<%= ucVWAttachments.ClientID %>_hfShowHierarchy").value = "N";

            ucVWAttachments();
            document.getElementById("<%= ucVWAttachments.ClientID %>_hfWindowTitle").value = "Attachment for AR Ref# " + MainARTxnId;
            return false;
        }


        // IVR Changes ///////////////////////////////////////////////////////////////////////////////////////////////////////

        function lnkIVR_OnClientClick(sender) {
            $find("<%= rwIVR.ClientID %>").show();
            return false;
        }

        function imgIVR_OnClientClick(sender, RowIndex) {

            var rgClaimDetail = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView();
            rgClaimDetail.clearSelectedItems();
            rgClaimDetail.get_dataItems()[RowIndex].set_selected(true);
            $find("<%= rwIVR.ClientID %>").show();

            return false;
        }

        function rwIVR_OnClientBeforeShow(sender, args) {

            var PolicyNum = document.getElementById("<%= lblPolicyDisp.ClientID %>").innerHTML;
            var NextPolicyNum = PolicyNum.substring(3);
            var FirstThreeChar = PolicyNum.substr(0, 3);
            var splitletterNum = FirstThreeChar.split('');
            var splitterPolicyNum = PolicyNum.split('');
            var lnkOrignalPolNum = document.getElementById("<%= lnkOrignalPolNum.ClientID %>");
            var lnkKeypadPolicyNum = document.getElementById("<%= lnkKeypadPolicyNum.ClientID %>");
            var lblSubNameDisp = document.getElementById("<%= lblSubNameDisp.ClientID %>").innerHTML;
            var lblStuDOBDisp = document.getElementById("<%= lblStuDOBDisp.ClientID %>").innerHTML;
            var lblIVRDOSDisp = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("dos");
            var DOB8DigitDisp = lblStuDOBDisp.split('-')[0] + lblStuDOBDisp.split('-')[1] + lblStuDOBDisp.split('-')[2];
            var DOB6DigitDisp = lblStuDOBDisp.split('-')[0] + lblStuDOBDisp.split('-')[1] + lblStuDOBDisp.split('-')[2].substring(2, 4);

            if (document.getElementById("<%= lblBCBSFlag.ClientID %>").innerHTML == "N") {
                document.getElementById("<%= cbBCBS.ClientID %>").checked = false;
                IsBCBS = "N";
            }
            else {
                document.getElementById("<%= cbBCBS.ClientID %>").checked = true;
                IsBCBS = "Y";
            }

            document.getElementById("<%= lnkSubLastDisp.ClientID %>").innerHTML = lblSubNameDisp.split(', ')[0];
            document.getElementById("<%= lnkSubFirstNameDisp.ClientID %>").innerHTML = lblSubNameDisp.split(', ')[1];


            var lnkDOB8DigitDisp = document.getElementById("<%= lnkDOB8DigitDisp.ClientID %>");
            var lnkIVRDOBDisp = document.getElementById("<%= lnkIVRDOBDisp.ClientID %>");


            for (var dob8Item = 0; dob8Item < DOB8DigitDisp.length; dob8Item++) {

                if (dob8Item == 0)
                    lnkDOB8DigitDisp.innerHTML = DOB8DigitDisp[dob8Item];
                else
                    lnkDOB8DigitDisp.innerHTML = lnkDOB8DigitDisp.innerHTML + " " + DOB8DigitDisp[dob8Item];
            }

            for (var dob6Item = 0; dob6Item < DOB6DigitDisp.length; dob6Item++) {

                if (dob6Item == 0)
                    lnkIVRDOBDisp.innerHTML = DOB6DigitDisp[dob6Item];
                else
                    lnkIVRDOBDisp.innerHTML = lnkIVRDOBDisp.innerHTML + " " + DOB6DigitDisp[dob6Item];
            }

            for (var policy = 0; policy < PolicyNum.length; policy++) {
                var label = document.createElement("LABEL");
                label.innerHTML = splitterPolicyNum[policy];
                document.getElementById("<%= divPolicyNum.ClientID %>").appendChild(label);


                if (policy == 0)
                    lnkOrignalPolNum.innerHTML = splitterPolicyNum[policy];
                else
                    lnkOrignalPolNum.innerHTML = lnkOrignalPolNum.innerHTML + " " + splitterPolicyNum[policy];
            }

            var letter_to_num = { A: 2, B: 2, C: 2, D: 3, E: 3, F: 3, G: 4, H: 4, I: 4, J: 5, K: 5, L: 5, M: 6, N: 6, O: 6, P: 7, Q: 7, R: 7, S: 7, T: 8, U: 8, V: 8, W: 9, X: 9, Y: 9, Z: 9 };


            var lnkIVRFirstThreeChar = document.getElementById("<%= lnkIVRFirstThreeChar.ClientID %>");

            for (var FirstChar = 0; FirstChar < FirstThreeChar.length; FirstChar++) {

                if (FirstChar == 0) {
                    lnkIVRFirstThreeChar.innerHTML = splitletterNum[FirstChar];
                }
                else {
                    lnkIVRFirstThreeChar.innerHTML = lnkIVRFirstThreeChar.innerHTML + " " + splitletterNum[FirstChar];
                }
            }



            var OriginalPolicy = lnkOrignalPolNum.innerHTML;
            for (var KeyPadChar = 0; KeyPadChar < OriginalPolicy.split(" ").length; KeyPadChar++) {

                if (KeyPadChar == 0) {
                    if (isNaN(OriginalPolicy.split(" ")[KeyPadChar])) {
                        lnkKeypadPolicyNum.innerHTML = letter_to_num[OriginalPolicy.split(" ")[KeyPadChar]];
                    }
                    else {
                        lnkKeypadPolicyNum.innerHTML = OriginalPolicy.split(" ")[KeyPadChar];
                    }
                }
                else {
                    if (isNaN(OriginalPolicy.split(" ")[KeyPadChar])) {
                        lnkKeypadPolicyNum.innerHTML = lnkKeypadPolicyNum.innerHTML + " " + letter_to_num[OriginalPolicy.split(" ")[KeyPadChar]];
                    }
                    else {
                        lnkKeypadPolicyNum.innerHTML = lnkKeypadPolicyNum.innerHTML + " " + OriginalPolicy.split(" ")[KeyPadChar];
                    }

                }
            }


            var lnkNPIDisp = document.getElementById("<%= lnkNPIDisp.ClientID %>");
            var hcnpi = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_npi");
            if (hcnpi != null) {
                for (var hcnpiItem = 0; hcnpiItem < hcnpi.length; hcnpiItem++) {
                    if (hcnpiItem == 0) {
                        lnkNPIDisp.innerHTML = hcnpi[hcnpiItem];
                    }
                    else {
                        lnkNPIDisp.innerHTML = lnkNPIDisp.innerHTML + " " + hcnpi[hcnpiItem];
                    }
                }
            }
            var lnkTINDisp = document.getElementById("<%= lnkTINDisp.ClientID %>");
            var hctin = $find("<%= rgClaimDetail.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_tin");
            if (hctin != null) {
                for (var hctinItem = 0; hctinItem < hctin.length; hctinItem++) {
                    if (hctinItem == 0) {
                        lnkTINDisp.innerHTML = hctin[hctinItem];
                    }
                    else {
                        if (hctinItem == 2) {
                            lnkTINDisp.innerHTML = lnkTINDisp.innerHTML + " " + "-" + " " + hctin[hctinItem];
                        }
                        else {
                            lnkTINDisp.innerHTML = lnkTINDisp.innerHTML + " " + hctin[hctinItem];
                        }
                    }
                }
            }

            var lblStuDOBDisp = document.getElementById("<%= lblStuDOBDisp.ClientID %>").innerHTML;
            var lblStuDOBDispFormat = new Date(lblStuDOBDisp).format("MMMM d, yyyy");
            document.getElementById("<%= lnkIVRDOBCharDisp.ClientID %>").innerHTML = lblStuDOBDispFormat;

            document.getElementById("<%= lblNextIVRPloicyNum.ClientID %>").innerHTML = NextPolicyNum;
            var rgIVRClaimInfo = $find("<%= rgIVRClaimInfo.ClientID %>");
            PageMethods.getIVRClmDetails(document.getElementById("<%= hfTxnID.ClientID %>").value, getIVRClmDetailsSuccess, getIVRClmDetailsFailure);

            function getIVRClmDetailsSuccess(IVRClmList) {

                if (IVRClmList.length > 0) {
                    if (IVRClmList[0].ErrMsg == "SUCCESS") {
                        rgIVRClaimInfo.get_masterTableView().set_virtualItemCount(IVRClmList[0].RowCount);
                        rgIVRClaimInfo.get_masterTableView().set_dataSource(IVRClmList);
                        rgIVRClaimInfo.get_masterTableView().dataBind();

                    }
                    else {
                        alert(IVRClmList[0].ErrMsg);
                    }
                }
                else {
                    rgIVRClaimInfo.get_masterTableView().set_dataSource(new Array());
                    rgIVRClaimInfo.get_masterTableView().dataBind();
                }
                rgIVRClaimInfo_OnGridCreated($find("<%= rgIVRClaimInfo.ClientID %>"), "");

                return false;
            }
            $addHandler(document, "click", onClickHandler);

            return false;
        }


        function getIVRClmDetailsFailure() {
            alert("Problem in getting IVR Claim Details. Please contact administrator.");
        }

        ///////////////////////////////////////Speak option ////////////////////////////////////////////////

        var IsSpeaking = "N";

        function lnkIVRFirstThreeChar_onclientclick(sender) {
            var policyChar = document.getElementById("<% =lnkIVRFirstThreeChar.ClientID %>").innerHTML;

            if (IsSpeaking == "N") {
                if (policyChar != "") {
                    var voiceChar = "";

                    for (var item = 0; item < policyChar.split(" ").length; item++) {
                        if (voiceChar != "") {
                            if (isNaN(policyChar.split(" ")[item]) && IsBCBS == "Y")
                                voiceChar = voiceChar + policyChar.split(" ")[item] + "; as in;" + $find("<%= rlbNatoChar.ClientID %>").findItemByValue(policyChar.split(" ")[item].toString().toUpperCase()).get_text() + ". ";

                            else
                                voiceChar = voiceChar + policyChar.split(" ")[item] + ".; ";
                        }
                        else {
                            if (isNaN(policyChar.split(" ")[item]) && IsBCBS == "Y")
                                voiceChar = policyChar.split(" ")[item] + "; as in;" + $find("<%= rlbNatoChar.ClientID %>").findItemByValue(policyChar.split(" ")[item].toString().toUpperCase()).get_text() + ". ";

                            else
                                voiceChar = policyChar.split(" ")[item] + ".; ";
                        }
                    }
                }
            }

            SpeakFunction(voiceChar);
            return false;
        }


        function lnkOrignalPolNum_onclientclick(sender) {
            var voiceChar = "";
            var policyChar = document.getElementById("<%= lnkOrignalPolNum.ClientID %>").innerHTML;

            for (var item = 0; item < policyChar.split(" ").length; item++) {
                if (voiceChar != "") {
                    if (isNaN(policyChar.split(" ")[item]) && IsBCBS == "Y")
                        voiceChar = voiceChar + policyChar.split(" ")[item] + "; as in;" + $find("<%= rlbNatoChar.ClientID %>").findItemByValue(policyChar.split(" ")[item].toString().toUpperCase()).get_text() + ". ";

                    else
                        voiceChar = voiceChar + policyChar.split(" ")[item] + ".; ";
                }
                else {
                    if (isNaN(policyChar.split(" ")[item]) && IsBCBS == "Y")
                        voiceChar = policyChar.split(" ")[item] + "; as in;" + $find("<%= rlbNatoChar.ClientID %>").findItemByValue(policyChar.split(" ")[item].toString().toUpperCase()).get_text() + ". ";

                    else
                        voiceChar = policyChar.split(" ")[item] + ".; ";
                }
            }

            SpeakFunction(voiceChar);
            return false;
        }

        function lnkIVRDOBCharDisp_onclientclick(sender) {
            SpeakFunction((document.getElementById("<%= lnkIVRDOBCharDisp.ClientID %>").innerHTML).replace(/","/g, ";"));
            return false;
        }

        function lnkDOB8DigitDisp_onclientclick(sender) {
            SpeakFunction((document.getElementById("<%= lnkDOB8DigitDisp.ClientID %>").innerHTML).replace(/ /g, ".; "));
            return false;
        }

        function lnkIVRDOBDisp_onclientclick(sender) {
            SpeakFunction((document.getElementById("<%= lnkIVRDOBDisp.ClientID %>").innerHTML).replace(/ /g, ".; "));
            return false;
        }

        function lnkKeypadPolicyNum_onclientclick(sender) {
            SpeakFunction((document.getElementById("<%= lnkKeypadPolicyNum.ClientID %>").innerHTML).replace(/ /g, ".; "));
            return false;
        }

        function lnkNPIDisp_onclientclick(sender) {
            SpeakFunction((document.getElementById("<%= lnkNPIDisp.ClientID %>").innerHTML).replace(/ /g, ".; "));
            return false;
        }


        function lnkSubLastDisp_onclientclick(sender) {
            SpeakFunction(document.getElementById("<%= lnkSubLastDisp.ClientID %>").innerHTML);
            return false;
        }

        function lnkSubFirstNameDisp_onclientclick(sender) {
            SpeakFunction(document.getElementById("<%= lnkSubFirstNameDisp.ClientID %>").innerHTML);
            return false;
        }

        function lnkTINDisp_onclientclick(sender) {
            var voicechar;

            var lnkTINDisp = document.getElementById("<%= lnkTINDisp.ClientID %>").innerHTML
            voicechar = lnkTINDisp.substr(0, 4) + lnkTINDisp.substring(6);
            SpeakFunction(voicechar.replace(/ /g, ".; "));
            return false;
        }

        function lnkIVRYes_onclientclick(sender) {
            SpeakFunction(document.getElementById("<%= lnkIVRYes.ClientID %>").innerHTML);
            return false;
        }

        function lnkIVRNo_onclientclick(sender) {
            SpeakFunction(document.getElementById("<%= lnkIVRNo.ClientID %>").innerHTML);
            return false;
        }

        function lnkIVRMedical_onclientclick(sender) {
            SpeakFunction(document.getElementById("<%= lnkIVRMedical.ClientID %>").innerHTML);
            return false;
        }

        function lnkIVRClaims_onclientclick(sender) {
            SpeakFunction(document.getElementById("<%= lnkIVRClaims.ClientID %>").innerHTML);
            return false;
        }

        function lnkIVRProvider_onclientclick(sender) {
            SpeakFunction(document.getElementById("<%= lnkIVRProvider.ClientID %>").innerHTML);
            return false;
        }

        function SpeakFunction(voiceChar) {
            if (IsSpeaking == "N") {
                if (voiceChar != "") {
                    if ((typeof SpeechSynthesisUtterance) != "undefined") {
                        var voices = window.speechSynthesis.getVoices();
                        //msg.voice = voices[10];
                        msg.voice = voices.filter(function (voice) { return voice.name == 'Google US English Male'; })[0];
                        msg.rate = $find("<%= rsRate.ClientID %>").get_value();
                        msg.lang = "en-US";
                        msg.volume = 1;
                        msg.text = voiceChar;
                        msg.onstart = function (event) { IsSpeaking = "Y"; }
                        window.speechSynthesis.speak(msg);
                        msg.onend = function (event) { IsSpeaking = "N"; }
                    }
                    else {
                        alert("Audio feature not supported by this Browser.");
                    }
                }
            }
            else { alert("Previous Audio not ended."); }
        }


        function imgStop_onclientclick(sender) {
            if ((typeof SpeechSynthesisUtterance) != "undefined") {
                window.speechSynthesis.cancel();
                IsSpeaking = "N";
            }
            return false;
        }


        function cbBCBS_clicked(sender) {
            if (document.getElementById("ucARQueue_rwIVR_C_cbBCBS").checked == true)
                IsBCBS = "Y";
            else
                IsBCBS = "N";
        }

        ////////////////// For Non Modal Window option /////////////////////////////////////////////////////////
        function rwIVR_OnClientClose(sender, args) {
            $addHandler(document, "click", function () { });
        }

        var lastOpenedWindow;
        function onClickHandler(e) {
            var targedNodeName = e.target;
            if ((targedNodeName.id.indexOf("lblPolicyDisp") > -1))
                return true;

            lastOpenedWindow = $find("<%=rwIVR.ClientID%>");
            if ($telerik.isMouseOverElementEx(lastOpenedWindow.get_popupElement(), e)) return;

            lastOpenedWindow.close();
            lastOpenedWindow = null;
            clickedButton = null;

        }

        function rgIVRClaimInfo_OnRowDataBound(sender, args) {
            var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "DateOfService").getElementsByTagName("a")[0].onclick = function () { DOS_OnClientClick(args.get_dataItem()['DateOfService'], args.get_item().get_itemIndexHierarchical()) };
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "amtCharge").getElementsByTagName("a")[0].onclick = function () { amtCharge_OnClientClick(args.get_dataItem()['amtCharge'], args.get_item().get_itemIndexHierarchical()) };
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "provName").getElementsByTagName("a")[0].onclick = function () { provName_OnClientClick(args.get_dataItem()['provName'], args.get_item().get_itemIndexHierarchical()) };
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "hc_npi").getElementsByTagName("a")[0].onclick = function () { hc_npi_OnClientClick(args.get_dataItem()['hc_npi'], args.get_item().get_itemIndexHierarchical()) };
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "hc_tin").getElementsByTagName("a")[0].onclick = function () { hc_tin_OnClientClick(args.get_dataItem()['hc_tin'], args.get_item().get_itemIndexHierarchical()) };
        }

        function DOS_OnClientClick(DateOfService, ItemIndex) {
            var rgIVRClaimInfo = $find("<%= rgIVRClaimInfo.ClientID %>").get_masterTableView();
            rgIVRClaimInfo.clearSelectedItems();
            rgIVRClaimInfo.get_dataItems()[ItemIndex].set_selected(true);
            SpeakFunction(DateOfService);
            return false;
        }

        function amtCharge_OnClientClick(amtCharge, ItemIndex) {
            var rgIVRClaimInfo = $find("<%= rgIVRClaimInfo.ClientID %>").get_masterTableView();
            rgIVRClaimInfo.clearSelectedItems();
            rgIVRClaimInfo.get_dataItems()[ItemIndex].set_selected(true);
            SpeakFunction("$" + amtCharge);
            return false;
        }

        function provName_OnClientClick(provName, ItemIndex) {
            var rgIVRClaimInfo = $find("<%= rgIVRClaimInfo.ClientID %>").get_masterTableView();
            rgIVRClaimInfo.clearSelectedItems();
            rgIVRClaimInfo.get_dataItems()[ItemIndex].set_selected(true);
            SpeakFunction(provName.replace(/ /g, ".; "));
            return false;
        }

        function hc_npi_OnClientClick(hc_npi, ItemIndex) {

            var rgIVRClaimInfo = $find("<%= rgIVRClaimInfo.ClientID %>").get_masterTableView();
            rgIVRClaimInfo.clearSelectedItems();
            rgIVRClaimInfo.get_dataItems()[ItemIndex].set_selected(true);
            var VoiceNPI = "";
            if (hc_npi != null) {
                for (var hc_npiItem = 0; hc_npiItem < hc_npi.length; hc_npiItem++) {
                    if (hc_npiItem == 0) {
                        VoiceNPI = hc_npi[hc_npiItem];
                    }

                    else {
                        VoiceNPI = VoiceNPI + " " + hc_npi[hc_npiItem];
                    }
                }
            }

            SpeakFunction(VoiceNPI.replace(/ /g, ".; "));
            return false;
        }

        function hc_tin_OnClientClick(hctin, ItemIndex) {

            var rgIVRClaimInfo = $find("<%= rgIVRClaimInfo.ClientID %>").get_masterTableView();
            rgIVRClaimInfo.clearSelectedItems();
            rgIVRClaimInfo.get_dataItems()[ItemIndex].set_selected(true);
            var Voicehctin = "";
            if (hctin != null) {
                for (var hctinItem = 0; hctinItem < hctin.length; hctinItem++) {
                    if (hctinItem == 0) {
                        Voicehctin = hctin[hctinItem];
                    }
                    else {
                        Voicehctin = Voicehctin + " " + hctin[hctinItem];
                    }
                }
            }

            SpeakFunction(Voicehctin.replace(/ /g, ".; "));
            return false;
        }

        function rgIVRClaimInfo_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (scrollArea != null) {
                if (185 > dataHeight) {
                    scrollArea.style.height = dataHeight + 1 + "px";
                    $find("<%= rgIVRClaimInfo.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgIVRClaimInfo.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = dataHeight + "px";
                    $find("<%= rgIVRClaimInfo.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgIVRClaimInfo.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }

            $find("<%= rwIVR.ClientID%>").set_height(document.getElementById("<%= tblIVRWindow.ClientID %>").clientHeight + 40);
        }

        // ---------------------------------- Added for State Appeal --------------------------------------------//
        //----------------------------------- Denial Reason Radwindow - start -----------------------------------//
        function rtbDenialReason_OnClick(sender) {
            $find("<%= rtbrwDenialReason.ClientID %>").set_value($find("<%= rtbDenialReason.ClientID %>").get_value());
            $find("<%= rwDenialReason.ClientID %>").show();
            $find("<%= rwDenialReason.ClientID %>").set_title("Denial Reason for Ref#" + document.getElementById("<%= hfTxnID.ClientID %>").value);
            $find("<%= rtbrwDenialReason.ClientID %>").focus();
        }

        function rbDenialClose_OnClick(sender, args) {
            $find("<%= rtbDenialReason.ClientID %>").set_value($find("<%= rtbrwDenialReason.ClientID %>").get_value());
            $find("<%= rwDenialReason.ClientID %>").close();
        }
        //----------------------------------- Denial Reason Radwindow - end -----------------------------------//

        function rgInBoundAttach_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var gridMaxHt = 280;
            var rwInBoundAttach = $find("<%=rwInBoundAttach.ClientID%>");

            if (sender.get_masterTableView() != null) {
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            }

            if (scrollArea != null && dataHeight != null) {
                if (gridMaxHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 10 + "px";
                }
                else {
                    scrollArea.style.height = gridMaxHt + "px";
                }
            }
            if (rwInBoundAttach != null) {
                rwInBoundAttach.set_height(document.getElementById("<%= tblInBoundAttach.ClientID %>").clientHeight + 70 + "px");
            }
        }

        function rbAttachClose_OnClick(sender, args) {
            $find("<%= rwInBoundAttach.ClientID %>").close();
        }

        function ibViewInboundAttachment_OnClientClick(sender, args) {
            var rgInBoundAttach = $find("<%= rgInBoundAttach.ClientID %>");
            var ItemIndex = sender.parentElement.parentElement.rowIndex - 1;
            rgInBoundAttach.get_masterTableView().clearSelectedItems();
            rgInBoundAttach.get_masterTableView().get_dataItems()[ItemIndex].set_selected(true);
            var att_id = rgInBoundAttach.get_masterTableView().get_dataItems()[ItemIndex].getDataKeyValue("att_id");
            document.getElementById("<%= hfViewAttahId.ClientID %>").value = att_id;
            document.getElementById("<%= btnViewAttach.ClientID %>").click();
            return false;
        }

        function EmptyAttachDetails() {
            var rgInBoundAttach = $find("<%= rgInBoundAttach.ClientID%>").get_masterTableView();
            rgInBoundAttach.clearSelectedItems();
            rgInBoundAttach.set_virtualItemCount(0);
            rgInBoundAttach.set_dataSource(new Array());
            rgInBoundAttach.dataBind();
            rgInBoundAttach_GridCreated($find("<%= rgInBoundAttach.ClientID %>"), "");
        }

        function rwInBoundAttach_OnClientShow(sender) {
            rgInBoundAttach_GridCreated($find("<%= rgInBoundAttach.ClientID%>"), '');
        }

        function rbAttach_OnClientClicked(sender, args) {
            PageMethods.GetInBoundAttachment(document.getElementById("<%= hfTxnID.ClientID %>").value, GetAttachSuccess, GetAttachFailure);
        }

        function GetAttachSuccess(InBoundAttachmentList) {
            var rgInBoundAttach = $find("<%= rgInBoundAttach.ClientID %>").get_masterTableView();
            if (InBoundAttachmentList.length > 0) {
                if (InBoundAttachmentList[0].ErrMsg == "SUCCESS") {
                    rgInBoundAttach.set_dataSource(InBoundAttachmentList);
                    rgInBoundAttach.dataBind();

                }
                else {
                    alert(InBoundAttachmentList[0].ErrMsg);
                }
            }
            else {
                EmptyAttachDetails();
            }
            $find("<%= rwInBoundAttach.ClientID %>").show();
        }

        function GetAttachFailure(result) {
            alert(result.get_message());
        }
        
    </script>
</telerik:RadScriptBlock>
<asp:HiddenField ID="hfRecipient" runat="server" />
<asp:HiddenField ID="hfTxnID" runat="server" />
<asp:HiddenField ID="hfRefreshClose" runat="server" />
<asp:HiddenField ID="hfStuSclCarr" runat="server" />
<asp:HiddenField ID="hfHistContext" runat="server" />
<asp:HiddenField ID="hfCorresContext" runat="server" />
<asp:HiddenField ID="hfAMDclmhdrID" runat="server" />
<asp:HiddenField ID="hfViewAttId" runat="server" />
<asp:HiddenField ID="hfERAFlagRecIdEraId" runat="server" />
<asp:HiddenField ID="hfClaimSource" runat="server" />
<asp:HiddenField ID="hfOwner" runat="server" />
<asp:HiddenField ID="hfStuinsInfoID" runat="server" />
<asp:HiddenField ID="hfStudid" runat="server" />
<asp:HiddenField ID="hfGrpId" runat="server" />
<asp:HiddenField ID="hfEDIHCFA" runat="server" />
<asp:Button ID="btnHCFA" runat="server" Style="display: none" />
<asp:Button ID="btnAttClose" runat="server" Style="display: none" />
<asp:Button ID="btnViewAtt" runat="server" Style="display: none" />
<asp:Button ID="btnViewDoc" runat="server" Style="display: none" />
<asp:Button ID="btnCloseRefresh" runat="server" Style="display: none" />
<asp:Button ID="btnCloseExist" runat="server" Style="display: none" />
<asp:RequiredFieldValidator ID="rfvValidate" runat="server" EnableClientScript="true"
    ControlToValidate="tbtext" ValidationGroup="Validate"></asp:RequiredFieldValidator>
<asp:TextBox ID="tbtext" runat="server" Style="display: none"></asp:TextBox>
<table id="tblARQueuTxns" runat="server">
    <tr>
        <td>
            <asp:Button ID="btnSaveMedReport" runat="server" Style="display: none;" />
            <telerik:RadWindow ID="rwARQueueTxns" runat="server" OnClientBeforeShow="rwARQueueTxns_OnClientBeforeShow"
                OnClientShow="rwARQueueTxns_OnClientBeforeShow" EnableShadow="true" Behaviors="Move"
                Modal="true" Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true"
                OnClientClose="rwARQueueTxns_OnClientClose">
                <ContentTemplate>
                    <table class="clsBorderTd" id="tblARQueue" runat="server">
                        <tr style="display: none">
                            <td>
                                <asp:Label ID="lblFaxMail" runat="server"></asp:Label>
                                <asp:Label ID="lblHCFACount" runat="server"></asp:Label>
                                <asp:Label ID="lblInsIDFront" runat="server"></asp:Label>
                                <asp:Label ID="lblInsIDBack" runat="server"></asp:Label>
                                <asp:Label ID="lblAROutCount" runat="server"></asp:Label>
                                <asp:Label ID="lblBCBSFlag" runat="server"></asp:Label>
                                <asp:Label ID="lblGrpID" runat="server" Style="display: none;"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <div id="divARResponse" runat="server">
                                    <table cellpadding="0" cellspacing="0">
                                        <tr>
                                            <td colspan="2">
                                                <table cellpadding="0" cellspacing="0">
                                                    <tr>
                                                        <td valign="top">
                                                            <table>
                                                                <tr>
                                                                    <td id="tdAttCorres" runat="server">
                                                                        <asp:ImageButton ID="imgAttCorres" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                                                            OnClientClick="return imgAttCorres_OnClientClick(this);" ToolTip="Corresspondance"
                                                                            Width="18px" Height="18px" />
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td valign="top" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgWebsite" runat="server" ImageUrl="~/Picture/website.jpg"
                                                                            OnClientClick="return imgWebsite_OnClientClick(this);" ToolTip="Carrier Website Address"
                                                                            Width="18px" Height="18px" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </td>
                                                        <td valign="top" style="border-right: 1px solid">
                                                            <table>
                                                                <tr>
                                                                    <td valign="top" style="white-space: nowrap;">
                                                                        <asp:Label ID="lblBenifit" Text="Benefit" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                                    </td>
                                                                    <td>
                                                                        <asp:ImageButton ID="imgPhone" runat="server" ImageUrl="~/Picture/telphone.png" Width="15px"
                                                                            ToolTip="Benefit Phone#" OnClientClick="javascript:return false;" Height="15px"
                                                                            Style="cursor: default" />
                                                                    </td>
                                                                    <td valign="top">
                                                                        <telerik:RadTextBox ID="rtbBenefitPh" runat="server" MaxLength="80" TabIndex="1"
                                                                            Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey" SkinID="clsPreAuthrtbFont">
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                    <td valign="top" style="white-space: nowrap;">
                                                                        <asp:Label ID="lblStatus" Text="Status" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                                    </td>
                                                                    <td>
                                                                        <asp:ImageButton ID="imgStatPh" runat="server" ImageUrl="~/Picture/telphone.png"
                                                                            Width="15px" ToolTip="Status Phone#" MaxLength="80" OnClientClick="javascript:return false;"
                                                                            Height="15px" Style="cursor: default" />
                                                                    </td>
                                                                    <td valign="top">
                                                                        <telerik:RadTextBox ID="rtbStatusPh" Width="100px" runat="server" MaxLength="80"
                                                                            TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey" SkinID="clsPreAuthrtbFont">
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td valign="top">
                                                                        <asp:Label ID="lblCarrier" runat="server" Text="Carrier:" SkinID="clsPreauthlblFont"></asp:Label>
                                                                    </td>
                                                                    <td valign="top" colspan="5" style="width: 330px">
                                                                        <asp:Label ID="lblCarrierDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </td>
                                                        <td valign="top" style="border-right: 1px solid">
                                                            <table>
                                                                <tr>
                                                                    <td valign="top">
                                                                        <asp:Label ID="lblStuName" runat="server" Text="Student:" SkinID="clsPreauthlblFont"></asp:Label>
                                                                    </td>
                                                                    <td valign="top" style="width: 180px">
                                                                        <asp:Label ID="lblStuNameDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                                    </td>
                                                                    <td valign="top">
                                                                        <asp:Label ID="lblStuDOB" runat="server" Text="DOB:" SkinID="clsPreauthlblFont"></asp:Label>
                                                                    </td>
                                                                    <td valign="top" style="width: 80px; white-space: nowrap">
                                                                        <asp:Label ID="lblStuDOBDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td valign="top">
                                                                        <asp:Label ID="lblSubName" runat="server" Text="Subscriber:" SkinID="clsPreauthlblFont"></asp:Label>
                                                                    </td>
                                                                    <td valign="top" style="width: 180px">
                                                                        <asp:Label ID="lblSubNameDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                                    </td>
                                                                    <td valign="top" style="width: 40px; white-space: nowrap">
                                                                        <asp:Label ID="lblPolicy" runat="server" Text="Policy #" SkinID="clsPreauthlblFont"></asp:Label>
                                                                    </td>
                                                                    <td valign="top" style="width: 80px">
                                                                        <asp:LinkButton ID="lblPolicyDisp" runat="server" SkinID="clsPreAuthrtbFont" OnClientClick="return lnkIVR_OnClientClick(this);"></asp:LinkButton>
                                                                        <%--<asp:Label ID="lblPolicyDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>--%>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </td>
                                                        <td valign="top">
                                                            <table>
                                                                <tr>
                                                                    <td valign="top" colspan="2">
                                                                        <table cellpadding="0" cellspacing="0">
                                                                            <tr>
                                                                                <td valign="top" style="width: 50px">
                                                                                    <asp:Label ID="lblSchName" runat="server" Text="School:" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                </td>
                                                                                <td valign="top">
                                                                                    <asp:Label ID="lblSclDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td colspan="4" valign="top">
                                                                        <table>
                                                                            <tr>
                                                                                <td>
                                                                                    <asp:ImageButton ID="imgInsurance" runat="server" ToolTip="Insurance" ImageUrl="~/Picture/InsuranceIcon.png"
                                                                                        Width="20px" Height="20px" OnClientClick="return imgInsurance_OnClientClick(this);" />
                                                                                    <%--<telerik:RadWindow ID="rwInsurance" runat="server" Modal="true" Height="750px" KeepInScreenBounds="true"
                                                                        Behaviors="Close, Move" Width="930px" VisibleStatusbar="false" OnClientShow="rwInsurance_OnClientShow"
                                                                        OnClientClose="rwInsurance_OnClientClose">
                                                                        <ContentTemplate>
                                                                            <div id="divInsurance" runat="server">
                                                                                <UC:ucInsuranceInfo ID="ucInsuranceInfo" runat="server" />
                                                                            </div>
                                                                        </ContentTemplate>
                                                                    </telerik:RadWindow>--%>
                                                                                </td>
                                                                                <td>
                                                                                    <asp:ImageButton ID="imgPreAuth" runat="server" ToolTip="PreAtuh Info" ImageUrl="~/Picture/PreAuthImg.png"
                                                                                        Width="20px" Height="20px" OnClientClick="return imgPreAuth_OnClientClick(this);" />
                                                                                </td>
                                                                                <td valign="top" style="width: 45px">
                                                                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group #" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                </td>
                                                                                <td valign="top" style="width: 75px">
                                                                                    <asp:Label ID="lblgrpNumDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                                                </td>
                                                                                <td style="white-space: nowrap; width: 70px" align="left">
                                                                                    <asp:LinkButton ID="lnkAttachDoc" runat="server" Text="Insurance ID Front" SkinID="NoBold"
                                                                                        ForeColor="Blue" Style="display: none;"></asp:LinkButton>
                                                                                </td>
                                                                                <td style="padding-left: 10px; white-space: nowrap; width: 70px" align="left">
                                                                                    <asp:LinkButton ID="lnkAttachDoc_2" runat="server" Text="Insurance ID Back" SkinID="NoBold"
                                                                                        ForeColor="Blue" Style="display: none;"></asp:LinkButton>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </td>
                                                                </tr>
                                                                <%--<tr>
                                                                    <td valign="top" colspan="2">
                                                                        <table cellpadding="0" cellspacing="0">
                                                                            <tr>
                                                                                <td valign="top" style="width: 30px">
                                                                                    <asp:Label ID="lblSclNPI" runat="server" Text="NPI:" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                </td>
                                                                                <td valign="top" style="width: 90px">
                                                                                    <asp:Label ID="lblSclNPIDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                                                </td>
                                                                                <td valign="top" style="width: 40px; white-space: nowrap">
                                                                                    <asp:Label ID="lblTaxID" runat="server" Text="Tax ID:" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                </td>
                                                                                <td valign="top" style="width: 90px">
                                                                                    <asp:Label ID="lblTaxIDDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </td>
                                                                </tr>--%>
                                                            </table>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                        <tr align="center">
                                            <td id="trResponse" runat="server">
                                                <table class="clsBorderTd" cellpadding="0" cellspacing="0">
                                                    <tr>
                                                        <td class="radHeadTxt">
                                                            <asp:Label ID="lblARResponse" runat="server" Text="AR Response: " SkinID="clsPreauthlblFont"></asp:Label>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td>
                                                            <table>
                                                                <tr>
                                                                    <td style="padding-left: 4px; width: 85px">
                                                                        <asp:Label ID="lblActionTaken" runat="server" Text="Contact Method:" SkinID="clsPreauthlblFont"></asp:Label>
                                                                    </td>
                                                                    <td>
                                                                        <asp:Label ID="lblResponse" runat="server" Text="Result/Response:" SkinID="clsPreauthlblFont"></asp:Label>
                                                                    </td>
                                                                    <td>
                                                                        <asp:Label ID="lblFollowUpdate" runat="server" Text="Followup Date:" SkinID="clsPreauthlblFont"></asp:Label>
                                                                    </td>
                                                                    <td align="left">
                                                                        <asp:Label ID="lblTitlenxtCat" Text="Next Category: " runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td style="width: 370px">
                                                                        <telerik:RadComboBox ID="rcbAction" runat="server" DataSourceID="sdsAction" DataTextField="description"
                                                                            EnableLoadOnDemand="true" DataValueField="ar_action_id" Width="340px" EmptyMessage="Select"
                                                                            SkinID="clsPreAuthrtbFont" OnClientItemsRequesting="rcbAction_OnClientItemsRequesting"
                                                                            OnClientDropDownOpening="rcbAction_OnClientDropDownOpening" TabIndex="4">
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblActionStar" runat="server" Text="*" SkinID="clsPreauthlblFont"
                                                                            ForeColor="Red"></asp:Label>
                                                                        <asp:SqlDataSource ID="sdsAction" runat="server" ProviderName="System.Data.OracleClient"
                                                                            SelectCommand="SELECT
     ara.ar_action_id
      , ara.description
FROM   
      ar_actions ara
      JOIN pm_ar_queue_txns paqt ON (paqt.pm_ar_cat_id = ara.pm_ar_cat_id)
WHERE 
      paqt.pm_ar_queue_txn_id = :P_TXN_ID
      AND ara.display_flag = 'Y'
ORDER BY
      ara.description ">
                                                                            <SelectParameters>
                                                                                <asp:Parameter Name="P_TXN_ID" />
                                                                            </SelectParameters>
                                                                        </asp:SqlDataSource>
                                                                    </td>
                                                                    <td style="width: 365px;">
                                                                        <telerik:RadComboBox ID="rcbResponse" runat="server" DataTextField="description"
                                                                            EmptyMessage=" " DataValueField="ar_resp_id" Width="335px" SkinID="clsPreAuthrtbFont"
                                                                            EnableLoadOnDemand="true" OnClientItemsRequesting="rcbResponse_OnClientItemsRequesting"
                                                                            OnClientSelectedIndexChanging="rcbResponse_OnClientSelectedIndexChanging" MarkFirstMatch="true"
                                                                            TabIndex="6" ChangeTextOnKeyBoardNavigation="true" OnClientSelectedIndexChanged="rcbResponse_OnClientSelectedIndexChanged">
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblResponseStar" runat="server" Text="*" SkinID="clsPreauthlblFont"
                                                                            ForeColor="Red"></asp:Label>
                                                                        <asp:SqlDataSource ID="sdsResponse" runat="server" ProviderName="System.Data.OracleClient"
                                                                            SelectCommand="SELECT
     arr.ar_resp_id
      , arr.description
      , arr.ar_resp_code
      , arr.need_outbound_action
      , arr.allowed_to_edit_days
      , arr.next_action_in_days
      , arr.recipient
      , pac.sys_defined_flag     sys_defined_flag
      , pac.Category_code        NextARCategory
      , pac.description          NextARDescription
FROM   
      ar_responses arr 
      JOIN pm_ar_queue_txns     paqt ON (paqt.pm_ar_cat_id = arr.pm_ar_cat_id)
      JOIN pm_ar_categories     pac  ON (pac.pm_ar_cat_id = arr.next_pm_ar_cat_id)
WHERE 
      paqt.pm_ar_queue_txn_id = :P_TXN_ID
      AND arr.display_flag = 'Y'
      AND 
      ( 
            (:P_APP_SOURCE = 'ADS' AND ATHLETIC_FLAG = 'Y')
        OR
            (:P_APP_SOURCE = 'PM' AND HEALTH_FLAG = 'Y')
        OR
            (:P_APP_SOURCE = 'COUNSEL' AND COUNSEL_FLAG = 'Y')
       )
ORDER BY
      arr.description ">
                                                                            <SelectParameters>
                                                                                <asp:Parameter Name="P_TXN_ID" />
                                                                                <asp:Parameter Name="P_APP_SOURCE" />
                                                                            </SelectParameters>
                                                                        </asp:SqlDataSource>
                                                                    </td>
                                                                    <td style="width: 120px;">
                                                                        <telerik:RadDatePicker ID="rdpfollowupDate" Width="100px" runat="server" Enabled="false"
                                                                            SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy">
                                                                            <DateInput ID="diFollowup" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                TabIndex="8" ValidationGroup="vgARQueue">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <asp:CustomValidator ID="cvrdpFollowupdate" runat="server" ClientValidationFunction="cvEditTermdate_ClientValidationFunction"
                                                                            ValidationGroup="vgARQueue" ControlToValidate="rdpfollowupDate"></asp:CustomValidator>
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        <telerik:RadTextBox ID="rtbNxtARCat" runat="server" Width="200px" ReadOnly="true"
                                                                            SkinID="clsPreAuthrtbFont" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td id="tdCorrectNotes" runat="server" align="left" colspan="4">
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" valign="top" style="width: 10px">
                                                                                    <asp:CheckBox ID="cbCorrected" runat="server" TabIndex="9" />
                                                                                </td>
                                                                                <td valign="top" align="left" style="width: 80px">
                                                                                    <asp:Label ID="lblCbCorrectd" runat="server" Text="Corrected?" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                </td>
                                                                                <td valign="top" style="width: 85px">
                                                                                    <asp:Label ID="lblcorrNotes" runat="server" Text="Corrected Notes: " SkinID="clsPreauthlblFont"></asp:Label>
                                                                                </td>
                                                                                <td align="left" valign="top">
                                                                                    <telerik:RadTextBox ID="rtbCorrectedNotes" runat="server" Width="600px" MaxLength="80"
                                                                                        TabIndex="10" TextMode="MultiLine" Height="20px" SkinID="clsPreAuthrtbFont">
                                                                                    </telerik:RadTextBox>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td id="tdReason" runat="server" align="left" colspan="4">
                                                                        <table>
                                                                            <tr>
                                                                                <tr>
                                                                                    <td valign="top" style="width: 50px">
                                                                                        <asp:Label ID="lblReasonHdr" Text="Reason: " runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                    </td>
                                                                                    <td valign="top">
                                                                                        <telerik:RadComboBox ID="rcbReason" runat="server" Width="450px" DropDownWidth="500px"
                                                                                            EmptyMessage="Select" TabIndex="11">
                                                                                            <Items>
                                                                                                <telerik:RadComboBoxItem Text="29 - TIME LIMIT" Value="29 - TIME LIMIT" />
                                                                                                <telerik:RadComboBoxItem Text="27 - EXP INCURRED AFT COV TERM" Value="27 - EXP INCURRED AFT COV TERM" />
                                                                                                <telerik:RadComboBoxItem Text="96 - NON-COVERED CHARGE(S)" Value="96 - NON-COVERED CHARGE(S)" />
                                                                                                <telerik:RadComboBoxItem Text="97 - ALREADY ADJUDICATED" Value="97 - ALREADY ADJUDICATED" />
                                                                                                <telerik:RadComboBoxItem Text="119 - REACHED MAXIMUM TIME PERIOD" Value="119 - REACHED MAXIMUM TIME PERIOD" />
                                                                                                <telerik:RadComboBoxItem Text="138 - APPEAL PROC/TIME LIMIT NOT MET" Value="138 - APPEAL PROC/TIME LIMIT NOT MET" />
                                                                                                <telerik:RadComboBoxItem Text="164 - ATTACHMENT NOT RECEIVED IN TIME" Value="164 - ATTACHMENT NOT RECEIVED IN TIME" />
                                                                                                <telerik:RadComboBoxItem Text="226 - BILL/RENDER PROVIDER NOT PROVIDED" Value="226 - BILL/RENDER PROVIDER NOT PROVIDED" />
                                                                                                <telerik:RadComboBoxItem Text="UNCOL - UNCOLLECTABLE" Value="UNCOL - UNCOLLECTABLE" />
                                                                                                <telerik:RadComboBoxItem Text="38 - SERVICES NOT PROVIDED OR AUTHORIZED BY DESIGNATED (NETWORK/PRIMARY CARE) PROVIDERS"
                                                                                                    Value="38 - SERVICES NOT PROVIDED OR AUTHORIZED" />
                                                                                            </Items>
                                                                                        </telerik:RadComboBox>
                                                                                        <asp:Label ID="lblReasonReq" runat="server" Text="*" ForeColor="Red" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </tr>
                                                                        </table>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td colspan="4" id="tdOutBound" runat="server">
                                                                        <table cellpadding="1" cellspacing="0">
                                                                            <tr>
                                                                                <td id="tdOutBoundInfo" runat="server" style="display: none">
                                                                                    <table>
                                                                                        <tr>
                                                                                            <td valign="top" style="width: 50px; white-space: nowrap;">
                                                                                                <asp:Label ID="lblRecipient" runat="server" Text="Recipient:" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                            </td>
                                                                                            <td valign="top">
                                                                                                <asp:Label ID="lblRecipientDisp" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                            </td>
                                                                                            <td id="tdProviderBasedState" runat="server" style="display: none" valign="top">
                                                                                                <asp:Label ID="lblProState" runat="server" Text="-" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                            </td>
                                                                                            <td id="tdProState" runat="server" style="display: none; width: 30px;" valign="top">
                                                                                                <asp:Label ID="lblProviderBasedState" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                            </td>
                                                                                            <td id="tdRecipientState" runat="server" style="display: none;">
                                                                                                <telerik:RadComboBox ID="rcbRecState" DataSourceID="sdsRecipientState" runat="server"
                                                                                                    Width="55px" SkinID="clsPreAuthrtbFont" DataTextField="state">
                                                                                                </telerik:RadComboBox>
                                                                                            </td>
                                                                                            <asp:SqlDataSource ID="sdsRecipientState" runat="server" ProviderName="System.Data.OracleClient"
                                                                                                SelectCommand="SELECT
                                                                                                                     MIN(addr.state)            state                                                                                                                  
                                                                                                               FROM
                                                                                                                     addresses 			        addr 
                                                                                                                     JOIN address_types		    addr_typ	ON ( addr_typ.add_type_id = addr.add_type_id and addr_typ.add_type_code = 'MAILTO')
                                                                                                                     JOIN reporting_locations	rl		    ON ( rl.rep_loc_id = addr.rep_loc_id )
                                                                                                                     JOIN pm_ar_queue_txns		paqt		ON ( paqt.grp_id = rl.grp_id )
                                                                                                               WHERE
                                                                                                                     paqt.pm_ar_queue_txn_id = :P_TXN_ID ">
                                                                                                <SelectParameters>
                                                                                                    <asp:ControlParameter ControlID="hfTxnID" Name="P_TXN_ID" PropertyName="Value" />
                                                                                                </SelectParameters>
                                                                                            </asp:SqlDataSource>
                                                                                            <td valign="top" align="right" width="120px" style="white-space: nowrap;">
                                                                                                <asp:Label ID="lblOutboundType" runat="server" Text="OutBound Type:" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                            </td>
                                                                                            <td id="tdrcbOutBoundType" runat="server" valign="top" style="width: 65px">
                                                                                                <telerik:RadComboBox ID="rcbOutBoundType" runat="server" EmptyMessage="Select" Width="55px"
                                                                                                    OnClientSelectedIndexChanged="rcbOutBoundType_OnClientSelectedIndexChanged" TabIndex="12"
                                                                                                    SkinID="clsPreAuthrtbFont">
                                                                                                    <Items>
                                                                                                        <telerik:RadComboBoxItem Text="Fax" Value="FAX" />
                                                                                                        <telerik:RadComboBoxItem Text="Mail" Value="MAIL" />
                                                                                                    </Items>
                                                                                                </telerik:RadComboBox>
                                                                                                <asp:Label ID="lblOutBoundStar" runat="server" Text="*" SkinID="clsPreauthlblFont"
                                                                                                    ForeColor="Red"></asp:Label>
                                                                                            </td>
                                                                                            <td id="tdOutBoundTypeMail" runat="server" valign="top" width="50px" style="display: none;">
                                                                                                <asp:Label ID="lblOutBoundTypeMail" runat="server" Text="Mail" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                            </td>
                                                                                            <td id="tdFax" runat="server">
                                                                                                <table>
                                                                                                    <tr>
                                                                                                        <td id="Td1" valign="top" runat="server" style="width: 35px; white-space: nowrap">
                                                                                                            <asp:Label ID="lblFaxAttention" runat="server" Text="Attention:" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                                        </td>
                                                                                                        <td id="Td2" valign="top" runat="server" style="width: 330px">
                                                                                                            <telerik:RadTextBox ID="rtbFaxAttention" runat="server" Width="320px" MaxLength="60"
                                                                                                                SkinID="clsPreAuthrtbFont" TabIndex="13" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                                            </telerik:RadTextBox>
                                                                                                        </td>
                                                                                                        <td valign="top" id="tdFaxlbl" runat="server" style="width: 25px; white-space: nowrap">
                                                                                                            <asp:Label ID="lblFax" runat="server" Text="Fax#" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                                        </td>
                                                                                                        <td valign="top" id="tdFaxText" runat="server" style="width: 190px">
                                                                                                            <telerik:RadMaskedTextBox ID="rtbFax" runat="server" Width="160px" Mask="(###)###-####"
                                                                                                                SkinID="clsPreAuthrtbFont" Height="20px" TabIndex="14" RoundNumericRanges="false"
                                                                                                                ZeroPadNumericRanges="true" ClientEvents-OnKeyPress="RestrictEnterKey" NumericRangeAlign="Left"
                                                                                                                AllowEmptyEnumerations="false">
                                                                                                            </telerik:RadMaskedTextBox>
                                                                                                            <asp:Label ID="lblFaxStar" runat="server" Text="*" ForeColor="Red" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                </table>
                                                                                            </td>
                                                                                            <td id="tdMail" runat="server">
                                                                                                <telerik:RadTextBox ID="rtbMailToAddress" Width="600px" ReadOnly="true" runat="server"
                                                                                                    TextMode="MultiLine" OnClick="Javascript:return rtbMailtoAddress_OnClick(this);"
                                                                                                    TabIndex="15" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                                    Height="20px">
                                                                                                </telerik:RadTextBox>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </td>
                                                                                <td valign="top">
                                                                                    <table>
                                                                                        <tr>
                                                                                            <td valign="top" style="width: 30px">
                                                                                                <asp:Label ID="lblRespNotes" Text="Notes:" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                            </td>
                                                                                            <td valign="top">
                                                                                                <telerik:RadTextBox ID="rtbNotes" runat="server" Width="100px" MaxLength="4000" TabIndex="16"
                                                                                                    SkinID="clsPreAuthrtbFont" TextMode="MultiLine" Height="20px" OnClick="Javascript:return rtbNotes_OnClick(this);">
                                                                                                </telerik:RadTextBox>
                                                                                                <asp:Label ID="lblNotesStar" runat="server" Text="*" ForeColor="Red" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </td>
                                                                            </tr>
                                                                            <tr>
                                                                                <td id="tdCoverSheetInfo" runat="server" colspan="2" style="display: none;">
                                                                                    <table class="clsBorderTd">
                                                                                        <tr>
                                                                                            <td id="tdCvrSheet" runat="server" colspan="3" align="left">
                                                                                                <table>
                                                                                                    <tr>
                                                                                                        <td id="tdCoverSheetlbl" runat="server">
                                                                                                            <asp:Label ID="lblCoverSheet" runat="server" Text="Cover Sheet: " SkinID="clsPreauthlblFont" ></asp:Label>
                                                                                                        </td>
                                                                                                        <td id="tdCoverSheetrcb" runat="server" align="left" valign="top">
                                                                                                            <telerik:RadComboBox ID="rcbCvrSheet" runat="server" Width="25px" DropDownWidth="300px"
                                                                                                                OnClientSelectedIndexChanged="rcbCvrSheet_OnClientSelectedIndexChanged" EmptyMessage="Select"
                                                                                                                SkinID="clsPreAuthrtbFont" TabIndex="17" OnClientDropDownClosed="rcbCvrSheet_OnClientDropDownClosed">
                                                                                                                <Items>
                                                                                                                    <telerik:RadComboBoxItem Text="Custom Template" Value="CUSTOM" />
                                                                                                                    <telerik:RadComboBoxItem Text="First Level Appeal - Out Of Network" Value="FIRST_APPEAL" />
                                                                                                                    <telerik:RadComboBoxItem Text="First Level Appeal - Medical Records" Value="FL_MED_REC" />
                                                                                                                    <telerik:RadComboBoxItem Text="First Level Appeal - Proof of Timely Submission" Value="TIME_SUB" />
                                                                                                                    <telerik:RadComboBoxItem Text="First Level Appeal - No Authorization" Value="NO_AUTH" />
                                                                                                                    <telerik:RadComboBoxItem Text="First Level Appeal - Maximum Benefit" Value="MAX_BENEFIT" />
                                                                                                                    <telerik:RadComboBoxItem Text="First Level Appeal - Non Covered" Value="NON_COVERED" />
                                                                                                                    <telerik:RadComboBoxItem Text="First Level Appeal - No Referral" Value="NO_REFERRAL" />
                                                                                                                    <telerik:RadComboBoxItem Text="No claim on file" Value="NO_CLAIM" />
                                                                                                                    <telerik:RadComboBoxItem Text="Second Level Appeal - Out Of Network" Value="SEC_APPEAL" />
                                                                                                                    <telerik:RadComboBoxItem Text="Second Level Appeal - Medical Records" Value="SL_MED_REC" />
                                                                                                                    <telerik:RadComboBoxItem Text="Second Level Appeal - Proof of Timely Submission"
                                                                                                                        Value="SEC_TIME_SUB" />
                                                                                                                    <telerik:RadComboBoxItem Text="Second Level Appeal - No Authorization" Value="SEC_NO_AUTH" />
                                                                                                                    <telerik:RadComboBoxItem Text="Second Level Appeal - Maximum Benefit" Value="SEC_MAX_BENEFIT" />
                                                                                                                    <telerik:RadComboBoxItem Text="Second Level Appeal - Non Covered" Value="SEC_NON_COVERED" />
                                                                                                                    <telerik:RadComboBoxItem Text="Second Level Appeal - No Referral" Value="SEC_NO_REFERRAL" />
                                                                                                                    <telerik:RadComboBoxItem Text="W9" Value="W9" />
                                                                                                                </Items>
                                                                                                            </telerik:RadComboBox>
                                                                                                            <asp:Label ID="lblReqCover" runat="server" Text="*" ForeColor="Red" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                                        </td>                                                                                                       
                                                                                                        <td id="tdNewComplaintAppeal" runat="server" align="left" valign="top" style="display: none;">
                                                                                                            <telerik:RadComboBox ID="rcbNewComplaintAppeal" runat="server" Width="25px" EmptyMessage="Select" DropDownWidth="150px"
                                                                                                                SkinID="clsPreAuthrtbFont" OnClientSelectedIndexChanged="rcbNewComplaintAppeal_OnClientSelectedIndexChanged">
                                                                                                                <Items>
                                                                                                                    <telerik:RadComboBoxItem Text="All Other - Denial" Value="ALL_DENIAL" />
                                                                                                                    <telerik:RadComboBoxItem Text="Out of Network - Denial" Value="OUTOF_DENIAL" />
                                                                                                                </Items>
                                                                                                            </telerik:RadComboBox>
                                                                                                            <asp:Label ID="Label4" runat="server" Text="*" ForeColor="Red" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                                        </td>
                                                                                                         <td>
                                                                                                            <telerik:RadTextBox ID="rtbCvrSheet" runat="server" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey" TextMode="MultiLine"
                                                                                                                TabIndex="18" Height="20px" EmptyMessage="Enter Title">
                                                                                                            </telerik:RadTextBox>
                                                                                                        </td>
                                                                                                        <td>
                                                                                                            <%--<telerik:RadEditor ID="rtbCoverSheetValue" runat="server" Width="650px" Height="150px" >
                                                                                            </telerik:RadEditor>--%>
                                                                                                            <%--<telerik:RadTextBox ID="rtbCoverSheetValue" runat="server" TextMode="MultiLine" Width="100px"
                                                                                                                Height="20px">
                                                                                                            </telerik:RadTextBox>--%>
                                                                                                            <telerik:RadTextBox ID="rtbCoverSheetValue" runat="server" TabIndex="19" TextMode="MultiLine" EmptyMessage="Enter Content"
                                                                                                                SkinID="clsPreAuthrtbFont" Height="20px" MaxLength="4000" Width="100px" OnClick="Javascript:return rtbCoverSheetValue_OnClick(this);">
                                                                                                            </telerik:RadTextBox>
                                                                                                            <telerik:RadTextBox ID="rtbCoverSheetValue2" runat="server" TabIndex="20" TextMode="MultiLine"
                                                                                                                SkinID="clsPreAuthrtbFont" Height="20px" MaxLength="4000" Width="100px" OnClick="Javascript:return rtbCoverSheetValue2_OnClick(this);">
                                                                                                            </telerik:RadTextBox>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                </table>
                                                                                            </td>
                                                                                            <td align="left">
                                                                                                <table>
                                                                                                    <tr>
                                                                                                        <td>
                                                                                                            <table>
                                                                                                                <tr>
                                                                                                                    <td id="tdMedRec" runat="server" align="left" style="display: none;">
                                                                                                                        <telerik:RadListBox ID="rlbMRecord" runat="server" CheckBoxes="true" BorderColor="White"
                                                                                                                            Style="text-align: left; font-weight: bold;" CssClass="horizontalListbox" OnClientItemChecked="rlbMRecord_OnClientItemChecked">
                                                                                                                            <Items>
                                                                                                                                <telerik:RadListBoxItem Text="Medical Record" Value="P_SHOW_STU_CHART" AName="Medical Record"
                                                                                                                                    TabIndex="21" Style="padding-right: 30px;" />
                                                                                                                                <%--<telerik:RadListBoxItem Text="Accident Document"  Value="ACC_DOC" AName="AccDoc" Style="padding-right: 30px"
                                                                                                        TabIndex="24"   />
                                                                                                                                <telerik:RadListBoxItem Text="Referral" Value="REFERRAL" AName="Ref" Style="padding-right: 20px"
                                                                                                                                    TabIndex="23" />--%>
                                                                                                                                <%--   <telerik:RadListBoxItem Text="Clinical Notes" Value="CLI_NOTES" AName="NOTES" Style="padding-right: 20px"
                                                                                                                                    TabIndex="25" />--%>
                                                                                                                                <telerik:RadListBoxItem Text="HCFA" Value="P_HCFA" AName="HCFA" TabIndex="26" Style="padding-right: 10px;" />
                                                                                                                            </Items>
                                                                                                                        </telerik:RadListBox>
                                                                                                                    </td>
                                                                                                                    <td id="tdHCFAValues" runat="server" align="left">
                                                                                                                        <table id="tblRb" runat="server" class="clsBorderTd">
                                                                                                                            <tr>
                                                                                                                                <td align="left">
                                                                                                                                    <asp:RadioButton ID="rdbCopyHCFA" runat="server" Text="Copy" Checked="true" GroupName="HCFA"
                                                                                                                                        AutoPostBack="false" TabIndex="27" />
                                                                                                                                    <asp:RadioButton ID="rdbOriginalHCFA" runat="server" Text="Original" GroupName="HCFA"
                                                                                                                                        TabIndex="28" />
                                                                                                                                </td>
                                                                                                                            </tr>
                                                                                                                        </table>
                                                                                                                    </td>
                                                                                                                    <td id="tdDenialReasonlabel" runat="server" style="display: none;">
                                                                                                                        <asp:Label ID="lblDenialReason" Text="Denial Reason:" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                                                                                    </td>
                                                                                                                    <td id="tdDenialReasontextbox" runat="server" style="display: none;">
                                                                                                                        <telerik:RadTextBox ID="rtbDenialReason" runat="server" Width="100px" MaxLength="4000"
                                                                                                                            SkinID="clsPreAuthrtbFont" TextMode="MultiLine" Height="20px" OnClick="Javascript:return rtbDenialReason_OnClick(this);">
                                                                                                                        </telerik:RadTextBox>
                                                                                                                        <asp:Label ID="lblMandDenialReasontextbox" runat="server" Text="*" SkinID="clsPreauthlblFont"
                                                                                                                            ForeColor="Red"></asp:Label>
                                                                                                                    </td>
                                                                                                                    <td align="left" valign="middle" id="tdPreview" runat="server" style="display: none">
                                                                                                                        <telerik:RadButton ID="rbPreviewMR" runat="server" Text="Preview" Width="80px" TabIndex="29"
                                                                                                                            OnClientClicking="rbPreviewMR_OnClientClicking" SkinID="clsPreAuthrtbFont">
                                                                                                                        </telerik:RadButton>
                                                                                                                        <asp:HiddenField ID="hfTypedValue1" runat="server" />
                                                                                                                        <asp:HiddenField ID="hfTypedValue2" runat="server" />
                                                                                                                    </td>
                                                                                                                    <td align="left" id="tdimgViewAllInbountAttment" runat="server" style="display: none;">
                                                                                                                        <telerik:RadButton ID="rbAttach" runat="server" Text="Attach Require Document" AutoPostBack="false"
                                                                                                                            OnClientClicked="rbAttach_OnClientClicked" SkinID="clsPreAuthrtbFont">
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
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                            <td style="padding-left: 5px">
                                                <table>
                                                    <tr>
                                                        <td>
                                                            <telerik:RadButton ID="rbSave" runat="server" ToolTip="Save" Text="Save" AutoPostBack="false"
                                                                Width="70px" ValidationGroup="vgARQueue" TabIndex="40" OnClientClicking="rbSaveAR_OnClientClicking">
                                                            </telerik:RadButton>
                                                            <asp:Button ID="btnSaveHidden" runat="server" Style="display: none;" />
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td>
                                                            <telerik:RadButton ID="rbClear" runat="server" ToolTip="Clear All" Text="Clear All"
                                                                Width="70px" AutoPostBack="false" TabIndex="41" OnClientClicking="rbClearAR_OnClientClicking">
                                                            </telerik:RadButton>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td>
                                                            <telerik:RadButton ID="rbClose" runat="server" ToolTip="Close" Text="Close" AutoPostBack="false"
                                                                Width="70px" TabIndex="42" OnClientClicking="rbCloseAR_OnClientClicking" OnClientClicked="rbCloseAR_OnClientClicked">
                                                            </telerik:RadButton>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td colspan="2">
                                                <table width="100%">
                                                    <tr align="center">
                                                        <td align="center" style="padding: 0px">
                                                            <telerik:RadButton ID="rbAssignToMe" runat="server" ToolTip="Assign to me" OnClientClicking="rbAssignToMe_OnClientClicking">
                                                            </telerik:RadButton>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                    </table>
                                </div>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table class="clsBorderTd">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblClaimHistoryHead" runat="server" SkinID="clsPreauthlblFont" ForeColor="BlueViolet"
                                                            Text="Claim List"></asp:Label>
                                                        &nbsp; &nbsp;&nbsp; &nbsp;&nbsp; &nbsp;&nbsp; &nbsp;&nbsp; &nbsp;&nbsp; &nbsp;
                                                        <asp:Button ID="rbSepClaims" runat="server" Text="Separate Claims" ForeColor="Blue"
                                                            Style="display: none" />
                                                        <asp:LinkButton ID="lnkSepClaims" runat="server" Text="Separate Claims" ForeColor="Blue"
                                                            OnClientClick="return lnkSepClaims_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" style="padding-top: 0px">
                                                        <table style="table-layout: fixed">
                                                            <tr>
                                                                <td>
                                                                    <telerik:RadGrid ID="rgClaimDetail" AllowSorting="false" runat="server" AutoGenerateColumns="false"
                                                                        Width="1170px" TabIndex="43">
                                                                        <ClientSettings EnablePostBackOnRowClick="false">
                                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="100px" />
                                                                            <Selecting AllowRowSelect="true" />
                                                                            <ClientEvents OnCommand="rgClaimDetail_OnCommand" OnGridCreated="rgClaimDetail_GridCreated"
                                                                                OnHierarchyExpanded="rgClaimDetail_OnHierarchyExpanded" OnHierarchyCollapsed="rgClaimDetail_OnHierarchyCollapsed" />
                                                                        </ClientSettings>
                                                                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HierarchyLoadMode="Client"
                                                                            AllowMultiColumnSorting="true" ItemStyle-VerticalAlign="Top" DataKeyNames="claimNo"
                                                                            ClientDataKeyNames="claimNo,pm_ar_queue_txn_id,dos, MinDOS, MaxDOS, EdiClmCnt,ClaimSource, hc_npi, hc_tin">
                                                                            <NoRecordsTemplate>
                                                                                <div style="text-align: center">
                                                                                    There are no records to display
                                                                                </div>
                                                                            </NoRecordsTemplate>
                                                                            <Columns>
                                                                                <telerik:GridTemplateColumn HeaderText="">
                                                                                    <ItemTemplate>
                                                                                        <asp:ImageButton ID="imgBtnAttach" runat="server" ImageUrl="~/Picture/ViewIcon.png"
                                                                                            ToolTip="Preview" />
                                                                                    </ItemTemplate>
                                                                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                                                    <HeaderStyle Width="30px" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn HeaderText="">
                                                                                    <ItemTemplate>
                                                                                        <asp:ImageButton ID="imgARHistory" runat="server" ImageUrl="~/Picture/History.jpg"
                                                                                            Width="20px" Height="20px" ToolTip="AR History" />
                                                                                    </ItemTemplate>
                                                                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                                                    <HeaderStyle Width="30px" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn HeaderText="">
                                                                                    <ItemTemplate>
                                                                                        <asp:ImageButton ID="imgEDIHistory" Width="20px" Height="20px" runat="server" ImageUrl="~/Picture/History_Icon.png"
                                                                                            ToolTip="EDI History" />
                                                                                    </ItemTemplate>
                                                                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                                                    <HeaderStyle Width="30px" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn HeaderText="">
                                                                                    <ItemTemplate>
                                                                                        <asp:ImageButton ID="imgReceiptHist" Width="20px" Height="20px" runat="server" ImageUrl="~/Picture/receipt.png"
                                                                                            ToolTip="Receipt History" />
                                                                                    </ItemTemplate>
                                                                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                                                    <HeaderStyle Width="30px" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn HeaderText="" Display="false" UniqueName="DxCPT">
                                                                                    <ItemTemplate>
                                                                                        <asp:ImageButton ID="imgDXCPT" runat="server" ImageUrl="~/Picture/Diagnosis.jpg"
                                                                                            Height="20px" Width="20px" ToolTip="DX and CPT Codes" />
                                                                                    </ItemTemplate>
                                                                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                                                    <HeaderStyle Width="30px" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridBoundColumn HeaderText="Claim #" UniqueName="claimNo" DataField="claimNo"
                                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="65px"
                                                                                    HeaderStyle-Font-Size="8pt" HeaderStyle-VerticalAlign="Middle" SortExpression="claimNo">
                                                                                    <ItemStyle HorizontalAlign="left" Font-Size="8pt" Width="65px" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridTemplateColumn DataField="PayerCtrlNumber" UniqueName="PayerCtrlNumber"
                                                                                    HeaderText="Payer Control #" SortExpression="PayerCtrlNumber">
                                                                                    <ItemTemplate>
                                                                                        <telerik:RadTextBox ID="rtbclmPayCtrlNo" runat="server" Width="97%" Font-Size="8pt"
                                                                                            MaxLength="38" Text='<%# Eval("PayerCtrlNumber") %>' TabIndex="44">
                                                                                        </telerik:RadTextBox>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="130px"
                                                                                        Font-Size="8pt" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Font-Size="8pt" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="ThisClaimNotes" UniqueName="ThisClaimNotes"
                                                                                    HeaderText="Notes">
                                                                                    <ItemTemplate>
                                                                                        <telerik:RadTextBox ID="rtbclmNotes" runat="server" TextMode="MultiLine" Width="95%"
                                                                                            MaxLength="4000" Height="19px" TabIndex="45" Font-Size="8pt" Text='<%# Eval("ThisClaimNotes") %>'>
                                                                                        </telerik:RadTextBox>
                                                                                        <telerik:RadWindow ID="rwClmNotes" runat="server" EnableShadow="true" Behaviors="Move"
                                                                                            Modal="true" Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true"
                                                                                            Width="550px" Height="250px">
                                                                                            <ContentTemplate>
                                                                                                <table>
                                                                                                    <tr>
                                                                                                        <td>
                                                                                                            <telerik:RadTextBox ID="rtbRwClmNotes" runat="server" MaxLength="4000" TextMode="MultiLine"
                                                                                                                Width="500px" Height="160px">
                                                                                                            </telerik:RadTextBox>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                    <tr>
                                                                                                        <td align="center">
                                                                                                            <telerik:RadButton ID="rbClmNotesClose" runat="server" AutoPostBack="false" Text="Close"
                                                                                                                OnClientClicked="rbClmNotesClose_OnClick">
                                                                                                            </telerik:RadButton>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                </table>
                                                                                            </ContentTemplate>
                                                                                        </telerik:RadWindow>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Font-Size="8pt"
                                                                                        Width="80px" Wrap="false" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Size="8pt" Width="80px" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridBoundColumn HeaderText="DOS" UniqueName="dos" DataField="dos" HeaderStyle-HorizontalAlign="Center"
                                                                                    HeaderStyle-Font-Bold="true" HeaderStyle-Width="65px" HeaderStyle-Font-Size="8pt"
                                                                                    HeaderStyle-VerticalAlign="Middle" SortExpression="dos">
                                                                                    <ItemStyle HorizontalAlign="Center" Font-Size="8pt" Width="65px" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="Billed Amount" UniqueName="amtCharge" DataField="amtCharge"
                                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="95px"
                                                                                    HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt" SortExpression="amtCharge">
                                                                                    <ItemStyle HorizontalAlign="right" Width="95px" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="Open Amount" UniqueName="clm_open_amt" DataField="clm_open_amt"
                                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="90px"
                                                                                    HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt" SortExpression="clm_open_amt">
                                                                                    <ItemStyle HorizontalAlign="right" Width="90px" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="AR Amount" UniqueName="AR_amt" DataField="AR_amt"
                                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                                                                    HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt" SortExpression="AR_amt">
                                                                                    <ItemStyle HorizontalAlign="right" Width="80px" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="Last Billed" UniqueName="Last_billed_date" DataField="Last_billed_date"
                                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="75px"
                                                                                    HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt" ItemStyle-Width="75px"
                                                                                    SortExpression="Last_billed_date" ItemStyle-Wrap="false">
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="Provider Name" UniqueName="provName" DataField="provName"
                                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="170px"
                                                                                    HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt" ItemStyle-Width="170px"
                                                                                    SortExpression="provName" ItemStyle-Wrap="false">
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="NPI" UniqueName="hc_npi" DataField="hc_npi"
                                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                                                                    HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt" SortExpression="hc_npi">
                                                                                    <ItemStyle HorizontalAlign="left" Width="85px" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="TIN" UniqueName="hc_tin" DataField="hc_tin"
                                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                                                                    HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt" SortExpression="hc_tin">
                                                                                    <ItemStyle HorizontalAlign="left" Width="85px" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridTemplateColumn Display="false">
                                                                                    <ItemTemplate>
                                                                                        <asp:HiddenField ID="hfMinDos" runat="server" />
                                                                                        <asp:HiddenField ID="hfMaxDos" runat="server" />
                                                                                    </ItemTemplate>
                                                                                </telerik:GridTemplateColumn>
                                                                            </Columns>
                                                                            <NestedViewSettings>
                                                                                <ParentTableRelation>
                                                                                    <telerik:GridRelationFields DetailKeyField="claimNo" MasterKeyField="claimNo" />
                                                                                </ParentTableRelation>
                                                                            </NestedViewSettings>
                                                                            <NestedViewTemplate>
                                                                                <table id="tblLineDetail" runat="server" cellpadding="0" cellspacing="0">
                                                                                    <tr>
                                                                                        <td style="padding-left: 30px; padding-top: 0px; padding-bottom: 0px">
                                                                                            <telerik:RadGrid ID="rgClaimLineDetails" runat="server" AllowFilteringByColumn="false"
                                                                                                AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center" SkinID="Custom"
                                                                                                Width="1050px">
                                                                                                <ItemStyle BackColor="#FFE4E1" />
                                                                                                <AlternatingItemStyle BackColor="#FFE4E1" />
                                                                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                                                                    <ClientEvents OnCommand="rgClaimLineDetails_OnCommand" OnGridCreated="rgClaimLineDetails_OnGridCreated"
                                                                                                        OnRowDataBound="rgClaimLineDetails_OnRowDataBound" />
                                                                                                    <DataBinding ShowEmptyRowsOnLoad="false">
                                                                                                    </DataBinding>
                                                                                                    <Selecting AllowRowSelect="true" />
                                                                                                </ClientSettings>
                                                                                                <MasterTableView AutoGenerateColumns="False" ItemStyle-VerticalAlign="Top" ClientDataKeyNames="claimdetno,procCode, amd_clm_hdr_id"
                                                                                                    DataKeyNames="claimdetno,procCode, amd_clm_hdr_id">
                                                                                                    <CommandItemSettings />
                                                                                                    <Columns>
                                                                                                        <telerik:GridBoundColumn HeaderText="claimdetno" DataField="claimdetno" SortExpression="claimdetno"
                                                                                                            UniqueName="claimdetno" Display="false">
                                                                                                        </telerik:GridBoundColumn>
                                                                                                        <telerik:GridBoundColumn HeaderText="CPT" DataField="procCode" SortExpression="procCode"
                                                                                                            UniqueName="procCode" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                                                            ItemStyle-Wrap="false" HeaderStyle-Width="55px" ItemStyle-Width="55px" ItemStyle-HorizontalAlign="Left"
                                                                                                            HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                                        </telerik:GridBoundColumn>
                                                                                                        <telerik:GridBoundColumn HeaderText="Dx Codes" DataField="DX_Code" SortExpression="DX_Code"
                                                                                                            UniqueName="DX_Code" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                                                            ItemStyle-Wrap="true" ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="false"
                                                                                                            HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                                        </telerik:GridBoundColumn>
                                                                                                        <telerik:GridBoundColumn HeaderText="Modifier" DataField="Modifier" SortExpression="Modifier"
                                                                                                            UniqueName="Modifier" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                                                            ItemStyle-Wrap="true" ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="false"
                                                                                                            HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                                        </telerik:GridBoundColumn>
                                                                                                        <telerik:GridBoundColumn HeaderText="Billed Amount" DataField="amtCharge" SortExpression="amtCharge"
                                                                                                            DataFormatString="{0:n}" UniqueName="amtCharge" HeaderStyle-Font-Bold="true"
                                                                                                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                                                                                            ItemStyle-Width="80px" ItemStyle-HorizontalAlign="Right" HeaderStyle-Wrap="false"
                                                                                                            HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                                        </telerik:GridBoundColumn>
                                                                                                        <telerik:GridBoundColumn HeaderText="Open Amount" DataField="clmDetOpenAmt" SortExpression="clmDetOpenAmt"
                                                                                                            DataFormatString="{0:n}" UniqueName="clmDetOpenAmt" HeaderStyle-Font-Bold="true"
                                                                                                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                                                                                            ItemStyle-Width="80px" ItemStyle-HorizontalAlign="Right" HeaderStyle-Wrap="false"
                                                                                                            HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                                        </telerik:GridBoundColumn>
                                                                                                        <telerik:GridBoundColumn HeaderText="AR Amount" UniqueName="AR_amt" DataField="AR_amt"
                                                                                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="90px"
                                                                                                            HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                                            <ItemStyle HorizontalAlign="right" Width="90px" Wrap="false" VerticalAlign="Top" />
                                                                                                        </telerik:GridBoundColumn>
                                                                                                        <telerik:GridBoundColumn HeaderText="Description" DataField="cpt_desc" SortExpression="cpt_desc"
                                                                                                            UniqueName="cpt_desc" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                                                            ItemStyle-Wrap="true" ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="false"
                                                                                                            HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                                        </telerik:GridBoundColumn>
                                                                                                        <telerik:GridTemplateColumn HeaderText="" UniqueName="Allocation">
                                                                                                            <ClientItemTemplate>
                                                                       <img id="claimdetno" src="../Picture/Allocation.png" width="17px" style="cursor: pointer"
                                                                        height="17px" title="View Allocation" />
                                                                                                            </ClientItemTemplate>
                                                                                                            <%--<ItemTemplate>
                                                                                                    <asp:LinkButton ID="lnkPosted" ForeColor="blue" runat="server" Text="Allocations"
                                                                                                        SkinID="lnktxt"></asp:LinkButton>
                                                                                                    <asp:HiddenField ID="hfClmDetID" runat="server" />
                                                                                                </ItemTemplate>--%>
                                                                                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="30px"
                                                                                                                Font-Size="8pt" />
                                                                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="30px"
                                                                                                                Font-Size="8pt" Wrap="false" />
                                                                                                        </telerik:GridTemplateColumn>
                                                                                                    </Columns>
                                                                                                </MasterTableView>
                                                                                            </telerik:RadGrid>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </NestedViewTemplate>
                                                                        </MasterTableView>
                                                                    </telerik:RadGrid>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <%--<tr>
                                        <td valign="top">
                                            <table>
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblHistoryHead" runat="server" SkinID="clsPreauthlblFont" ForeColor="BlueViolet"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblReceiptDetail" runat="server" SkinID="clsPreauthlblFont" ForeColor="BlueViolet"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>--%>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table class="clsBorderTd">
                                    <tr>
                                        <td>
                                            <asp:Label ID="Label1" runat="server" SkinID="clsPreauthlblFont" ForeColor="BlueViolet"
                                                Text="Related AR"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgStuOpenARTxns" runat="server" AllowFilteringByColumn="false"
                                                Width="1182px" AllowSorting="true">
                                                <ClientSettings Selecting-AllowRowSelect="true">
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="100px" />
                                                    <%--<ClientEvents oncommand="function(){}"/>--%>
                                                </ClientSettings>
                                                <GroupingSettings CaseSensitive="false" />
                                                <MasterTableView AutoGenerateColumns="false" PagerStyle-AlwaysVisible="false" Width="99%"
                                                    AllowMultiColumnSorting="true" DataKeyNames="stu_id, pm_ar_queue_txn_id, sys_defined_flag, stu_ins_info_id, schoolname, studentname, Owner, claimsource, grp_id, application_name, Followup_date, att_count"
                                                    AllowFilteringByColumn="false" ClientDataKeyNames="stu_id,pricarriername, att_count, application_name, Followup_date, schoolname, studentname, Owner, AR_Age, claimsource, Category, pm_ar_queue_txn_id, stu_ins_info_id,Category_code">
                                                    <Columns>
                                                        <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" UniqueName="imgAttmentColumn">
                                                            <ItemTemplate>
                                                                <asp:ImageButton ID="imgExistARAttment" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                                                    ToolTip="Correspondence" Width="18px" Height="18px" />
                                                            </ItemTemplate>
                                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="30px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="30px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="application_name" HeaderText="Application" SortExpression="application_name"
                                                            UniqueName="application_name" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                                Width="80px" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true"
                                                                Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="Category" HeaderText="Category" SortExpression="Category"
                                                            UniqueName="Category" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                            <ItemTemplate>
                                                                <asp:LinkButton ID="lnkVwCategory" runat="server" Text='<%# Eval("Category") %>'
                                                                    ForeColor="blue"></asp:LinkButton>
                                                            </ItemTemplate>
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="center" Wrap="true"
                                                                Width="150px" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="150px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="AR_Age" HeaderText="AR Age" SortExpression="AR_Age"
                                                            UniqueName="AR_Age" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="right" Wrap="true"
                                                                Width="60px" />
                                                            <HeaderStyle HorizontalAlign="Center" Wrap="true" Font-Bold="true" VerticalAlign="Top"
                                                                Width="60px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="AR_Balance" HeaderText="AR Balance" SortExpression="AR_Balance"
                                                            UniqueName="AR_Balance" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt"
                                                            DataFormatString="{0:n2}">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="right" Wrap="true"
                                                                Width="80px" />
                                                            <HeaderStyle HorizontalAlign="Center" Wrap="true" Font-Bold="true" VerticalAlign="Top"
                                                                Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Claim Count" DataField="ClaimCount" SortExpression="ClaimCount"
                                                            HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt" UniqueName="ClaimCount">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Right" Wrap="true"
                                                                Width="80px" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="pricarriername" HeaderText="Carrier Name" SortExpression="pricarriername"
                                                            UniqueName="pricarriername" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                                Width="180px" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true"
                                                                Width="180px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Followup_date" DataType="System.DateTime" HeaderText="Followup"
                                                            UniqueName="Followup_date" SortExpression="Followup_date" HeaderStyle-Font-Size="8pt"
                                                            ItemStyle-Font-Size="8pt">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                                Width="80px" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true"
                                                                Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Owner" DataField="Owner" SortExpression="Owner"
                                                            DataType="System.String" UniqueName="Owner" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                                Width="100px" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="User Completed?" DataField="usercompleteFlag"
                                                            SortExpression="usercompleteFlag" UniqueName="usercompleteFlag" HeaderStyle-Font-Size="8pt"
                                                            ItemStyle-Font-Size="8pt">
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbUserComplte" runat="server" Enabled="false" Checked='<%# IIF(Eval("usercompleteFlag")="Y","True","False") %>' />
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbUserComplte" runat="server" Enabled="false" Checked='<%# IIF(Eval("usercompleteFlag")="Y","True","False") %>' />
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbUserComplte" runat="server" />
                                                            </InsertItemTemplate>
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true"
                                                                Width="100px" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn HeaderText="AR Ref#" DataField="pm_ar_queue_txn_id" SortExpression="pm_ar_queue_txn_id"
                                                            UniqueName="pm_ar_queue_txn_id" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Right" Wrap="true"
                                                                Width="60px" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="60px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Recognized By Carrier" DataField="Recognized_By_Carrier"
                                                            SortExpression="Recognized_By_Carrier" UniqueName="Recognized_By_Carrier" HeaderStyle-Font-Size="8pt"
                                                            ItemStyle-Font-Size="8pt">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true"
                                                                Width="100px" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" UniqueName="imgAssignColumn">
                                                            <ItemTemplate>
                                                                <asp:ImageButton ID="imgAssign" runat="server" ImageUrl="~/Picture/Assign.png" ToolTip="Assign to me"
                                                                    Width="30px" Height="20px" CommandName="AssignARTxns" />
                                                            </ItemTemplate>
                                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="45px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="45px" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsStuOpenARTxns" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="  
SELECT
        ROUND(TRUNC(SYSDATE) - paqt.followup_date)                                      ar_age
      , paqt.ar_balance
      , paqt.open_claims                                                                ClaimCount
      , pty.name || ' ' || pty.suffix || ', ' || pty.first_name || ' ' || pty.middle_initial                                           studentname
      , sii.stu_id      
      , g.name                                                                          schoolname
      , NVL(pic.vivature_payer_desc, ic.carrier_name) 					                pricarriername
      , TO_CHAR(paqt.followup_date, 'MM-dd-yyyy')                                       Followup_date  
      , DECODE(paqt.application_name, 'PM', 'HEALTH','ADS', 'ATHLETIC', paqt.application_name )           application_name
      , pac.description                                                                 Category
      , pac.Category_code                                                               Category_code
      , paqt.stu_ins_info_id 
      , ou.username                                                                     Owner
      , stu.grp_id
      , paqt.org_usr_id
      , paqt.pm_ar_cat_id
      , paqt.application_name                                                           claimsource
      , (SELECT count(a.att_id) FROM attachments a where a.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id ) att_count
      , paqt.UTAB_completed_flag                                                        usercompleteFlag
      , pac.sys_defined_flag 
      , paqt.pm_ar_queue_txn_id 
      , DECODE(sii.recognized_by_carrier, 'I', 'Invalid', 'Y', 'Yes','N', 'No') recognized_by_carrier
FROM
      pm_ar_queue_txns                      paqt
      JOIN student_insurance_info           sii         ON      ( sii.stu_ins_info_id = paqt.stu_ins_info_id )  
      JOIN students                         stu         ON      ( stu.stu_id = sii.stu_id)
      JOIN pm_ar_categories                 pac         ON      ( pac.pm_ar_cat_id = paqt.pm_ar_cat_id)
      JOIN groups                           g           ON      ( stu.grp_id = g.grp_id )
      JOIN organization_users               ou          ON      ( paqt.org_usr_id = ou.org_usr_id )
      JOIN parties                          pty         ON      ( stu.pty_id = pty.pty_id )
      LEFT JOIN insurance_carriers	        ic 		    ON	    ( sii.ins_car_id = ic.ins_car_id )
      LEFT JOIN pm_insurance_carriers	    pic 	    ON	    ( sii.pm_ins_car_id = pic.pm_ins_car_id )
WHERE
      paqt.ar_resp_id IS NULL                                        
      AND paqt.system_closed_flag = 'N' 
      AND stu.stu_id = :P_STU_ID   
      AND paqt.pm_ar_queue_txn_id NOT IN (:P_CURR_PM_AR_Q_TXN_ID)           
ORDER BY 
        1 DESC, 2 DESC, 3 DESC, 4
        ">
                                                <SelectParameters>
                                                    <asp:ControlParameter Name="P_STU_ID" ControlID="hfStudid" DbType="Int32" />
                                                    <asp:ControlParameter Name="P_CURR_PM_AR_Q_TXN_ID" ControlID="hfTxnID" DbType="Int32" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Button ID="btnARInital" runat="server" Style="display: none;" />
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwARHistory" runat="server" Behaviors="Close, Move" KeepInScreenBounds="true"
                                    Title="AR History" Opacity="100" VisibleStatusbar="false" OnClientClose="rwARHistory_OnClientClose"
                                    Width="1150px" Modal="true" OnClientShow="rwARHistory_OnClientShow">
                                    <ContentTemplate>
                                        <table id="tblARHistory" runat="server" style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgClmDetailHist" runat="server" AllowFilteringByColumn="false"
                                                        AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center" Width="1100px">
                                                        <ClientSettings ClientEvents-OnCommand="function(){}">
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnRowDataBound="rgClmDetailHist_OnRowDataBound" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" ItemStyle-VerticalAlign="Top" DataKeyNames="att_count"
                                                            ClientDataKeyNames="pm_ar_queue_txn_id, att_count, last_updated_date, user_name, Category, sys_closed">
                                                            <CommandItemSettings />
                                                            <Columns>
                                                                <telerik:GridTemplateColumn HeaderText="" UniqueName="AttaColumn" DataField="AttaColumn">
                                                                    <ClientItemTemplate>
                                                                        <img id="AttacColumn" src="../Picture/paper_clip.png" title="View Attachments" width="20px" style="cursor: pointer" height="20px"  />
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="30px" />
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="30px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridBoundColumn HeaderText="Resolved On" DataField="last_updated_date" SortExpression="last_updated_date"
                                                                    DataFormatString="{0:MM-dd-yyyy}" UniqueName="last_updated_date" HeaderStyle-Font-Bold="true"
                                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="125px"
                                                                    ItemStyle-Width="125px" ItemStyle-HorizontalAlign="center" HeaderStyle-Wrap="false"
                                                                    HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Resolver" DataField="resolver" SortExpression="resolver"
                                                                    UniqueName="resolver" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px" ItemStyle-HorizontalAlign="Left"
                                                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Portal User" DataField="PortalUser" SortExpression="PortalUser"
                                                                    UniqueName="PortalUser" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Left"
                                                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Response" DataField="response" SortExpression="response"
                                                                    UniqueName="response" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Wrap="true" HeaderStyle-Width="130px" ItemStyle-Width="130px" ItemStyle-HorizontalAlign="Left"
                                                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Claim Notes" DataField="ThisClaimNotes" SortExpression="ThisClaimNotes"
                                                                    UniqueName="ThisClaimNotes" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Wrap="true" HeaderStyle-Width="150px" ItemStyle-Width="150px" ItemStyle-HorizontalAlign="Left"
                                                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Notes" DataField="notes" SortExpression="notes"
                                                                    UniqueName="notes" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Wrap="true" HeaderStyle-Width="180px" ItemStyle-Width="180px" ItemStyle-HorizontalAlign="Left"
                                                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Category" DataField="category" SortExpression="category"
                                                                    UniqueName="category" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Wrap="true" HeaderStyle-Width="120px" ItemStyle-Width="120px" ItemStyle-HorizontalAlign="Left"
                                                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Owner" DataField="user_name" SortExpression="user_name"
                                                                    UniqueName="user_name" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Left"
                                                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                </telerik:GridBoundColumn>
                                                                <%--<telerik:GridTemplateColumn HeaderText="System Closed?" DataField="sys_closed" SortExpression="sys_closed"
                                                                    UniqueName="sys_closed" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Wrap="false" HeaderStyle-Width="90px" ItemStyle-Width="90px" ItemStyle-HorizontalAlign="center"
                                                                    HeaderStyle-Wrap="true" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbsysclosed" runat="server" SkinID="NoBold" Onclick="javascript:return false;" />
                                                                    </ItemTemplate>
                                                                </telerik:GridTemplateColumn>--%>
                                                                <telerik:GridCheckBoxColumn DataField="sys_closed" UniqueName="sys_closed" HeaderText="System Closed?"
                                                                    DataType="System.Boolean">
                                                                    <HeaderStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" Font-Size="8pt"
                                                                        Font-Bold="true" />
                                                                    <ItemStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" Font-Size="8pt" />
                                                                </telerik:GridCheckBoxColumn>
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
                                <telerik:RadWindow ID="rwReceiptHistory" runat="server" Behaviors="Close, Move" KeepInScreenBounds="true"
                                    Title="Receipt History" Opacity="100" VisibleStatusbar="false" AutoSize="true"
                                    OnClientShow="rwReceiptHistory_OnClientShow" Width="400px" Modal="true" OnClientClose="rwReceiptHistory_OnClientClose">
                                    <ContentTemplate>
                                        <table id="tblReceiptHistory" runat="server" style="table-layout: fixed;">
                                            <tr>
                                                <td valign="top">
                                                    <telerik:RadGrid ID="rgReceiptDetail" runat="server" AutoGenerateColumns="false"
                                                        AllowSorting="false" Width="350px">
                                                        <ClientSettings>
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnCommand="function(){}" />
                                                        </ClientSettings>
                                                        <MasterTableView HeaderStyle-HorizontalAlign="Center" DataKeyNames="pm_rec_id, ReceiptDate, att_cnt, document_num, amount, era_flag, edi_era_id"
                                                            ClientDataKeyNames="pm_rec_id, ReceiptDate, att_cnt, document_num, amount, era_flag, edi_era_id">
                                                            <NoRecordsTemplate>
                                                                <div style="text-align: center">
                                                                    There are no records to display
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridTemplateColumn HeaderText="">
                                                                    <ItemTemplate>
                                                                        <asp:ImageButton ID="imgDocRec" runat="server" ImageUrl="~/Picture/ViewIcon.png"
                                                                            ToolTip="Preview" />
                                                                    </ItemTemplate>
                                                                    <ItemStyle HorizontalAlign="Center" Width="35px" VerticalAlign="Top" />
                                                                    <HeaderStyle Width="35px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridBoundColumn HeaderText="Doc Num" UniqueName="document_num" DataField="document_num"
                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="160px"
                                                                    ItemStyle-VerticalAlign="Top" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Date" UniqueName="ReceiptDate" DataField="ReceiptDate"
                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="70px"
                                                                    ItemStyle-VerticalAlign="Top" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt"
                                                                    ItemStyle-Wrap="false">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Amount" UniqueName="amount" DataField="amount"
                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                                                    ItemStyle-VerticalAlign="Top" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt"
                                                                    ItemStyle-HorizontalAlign="Right">
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </ContentTemplate>
                                </telerik:RadWindow>
                                <telerik:RadWindow ID="rwEdiClaimHistories" runat="server" AutoSize="true" Behaviors="Close, Move"
                                    Width="1150px" VisibleStatusbar="false" Modal="true" KeepInScreenBounds="true">
                                    <ContentTemplate>
                                        <table id="tblEdiClaimHistories" runat="server" style="table-layout: fixed;">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgEdiClaimHistories" runat="server" AutoGenerateColumns="false"
                                                        Font-Size="8pt" HeaderStyle-HorizontalAlign="Center" Width="1000px" HeaderStyle-Font-Bold="true"
                                                        AllowFilteringByColumn="false" AllowSorting="false">
                                                        <ClientSettings>
                                                            <ClientEvents OnCommand="rgEdiClaimHistories_OnCommand" OnRowDataBound="rgEdiClaimHistories_OnRowDataBound" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <MasterTableView Width="100%" ClientDataKeyNames="EDIClmBatID,EdiClmHdrID" Font-Size="8pt">
                                                            <NoRecordsTemplate>
                                                                <div style="text-align: center">
                                                                    There are no records to display
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridBoundColumn DataField="StatusDate" HeaderText="Date" UniqueName="StatusDate">
                                                                    <ItemStyle Width="73px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                                    <HeaderStyle Width="73px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ClaimPatAcctNum" HeaderText="Patient Acc #" UniqueName="ClaimPatAcctNum">
                                                                    <ItemStyle Width="90px" VerticalAlign="Top" HorizontalAlign="Right" />
                                                                    <HeaderStyle Width="90px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="PayerClmID" HeaderText="Payer Claim ID" UniqueName="PayerClmID">
                                                                    <ItemStyle Width="178px" VerticalAlign="Top" HorizontalAlign="Right" />
                                                                    <HeaderStyle Width="178px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="Source" HeaderText="Source" UniqueName="Source">
                                                                    <ItemStyle Width="95px" VerticalAlign="Top" Wrap="true" />
                                                                    <HeaderStyle Width="95px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="DocType" HeaderText="Doc Type" UniqueName="DocType">
                                                                    <ItemStyle Width="100px" VerticalAlign="Top" Wrap="true" />
                                                                    <HeaderStyle Width="100px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="Status" HeaderText="Status" UniqueName="Status">
                                                                    <ItemStyle Width="85px" VerticalAlign="Top" Wrap="true" />
                                                                    <HeaderStyle Width="85px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ClaimStatus" HeaderText="Claim Status" UniqueName="ClaimStatus">
                                                                    <ItemStyle Width="85px" VerticalAlign="Top" Wrap="true" />
                                                                    <HeaderStyle Width="85px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="Message" HeaderText="Message" UniqueName="Message">
                                                                    <ItemStyle Width="170px" VerticalAlign="Top" Wrap="true" />
                                                                    <HeaderStyle Width="170px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="EDIClmBatID" HeaderText="Batch #" UniqueName="EDIClmBatID">
                                                                    <ItemStyle Width="65px" VerticalAlign="Top" HorizontalAlign="Right" />
                                                                    <HeaderStyle Width="65px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridTemplateColumn HeaderText="" DataField="EdiClmHdrID">
                                                                    <ClientItemTemplate>
                                                                        <img id="EdiClmHdrID" src="../Picture/ViewIcon.png" title="View EDI" style="cursor: pointer"  onclick="javascript:return img_onclick(this, #=EdiClmHdrID#,#=EDIClmBatID# );" />
                                                                    </ClientItemTemplate>
                                                                    <%--<ItemTemplate>
                                                                        <asp:ImageButton ID="#=EdiClmHdrID#" runat="server" ImageUrl="~/Picture/ViewIcon.png"
                                                                            CommandName="Preview" ToolTip="Preview" />
                                                                        <asp:HiddenField ID="hfEdiClmBatHdrID" runat="server" />
                                                                    </ItemTemplate>--%>
                                                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                                    <HeaderStyle Width="30px" />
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
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadWindow ID="rwIVR" runat="server" Behaviors="Close, Move, resize" KeepInScreenBounds="true"
                Style="line-height: 10px;" Title="IVR" Opacity="100" VisibleStatusbar="false"
                DestroyOnClose="true" Width="937px" Height="350px" OnClientBeforeShow="rwIVR_OnClientBeforeShow"
                Modal="false" OnClientClose="rwIVR_OnClientClose">
                <ContentTemplate>
                    <table id="tblIVRWindow" runat="server" cellspacing="0" cellpadding="2" style="background-color: #F5E9F5;">
                        <tr style="display: none">
                            <td>
                                <asp:Label ID="Label2" runat="server" Text="Original Policy# " SkinID="custom" Font-Size="15px"
                                    FFont-Name="segoe ui" Font-Bold="true"></asp:Label>
                            </td>
                            <td>
                                <div id="divPolicyNum" runat="server">
                                </div>
                                <asp:Label ID="Label3" runat="server" SkinID="custom" Font-Size="15px" FFont-Name="segoe ui"
                                    Font-Bold="true" ForeColor="Blue"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="6">
                                <table>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblBCBS" runat="server" Text="BCBS?" SkinID="custom" Font-Size="14px"
                                                FFont-Name="segoe ui" Font-Bold="true"></asp:Label>
                                        </td>
                                        <td style="width: 75px">
                                            <asp:CheckBox ID="cbBCBS" runat="server" onclick="return cbBCBS_clicked(this)" />
                                        </td>
                                        <td>
                                            <asp:Label ID="lblRate" runat="server" Text="Rate: " SkinID="custom" Font-Size="14px"
                                                FFont-Name="segoe ui" Font-Bold="true"></asp:Label>
                                        </td>
                                        <td style="width: 560px">
                                            <telerik:RadSlider ID="rsRate" runat="server" MinimumValue="0.1" MaximumValue="2"
                                                ItemType="tick" Height="50px" Width="500px" SmallChange="0.1" LargeChange="0.1"
                                                Value="1">
                                            </telerik:RadSlider>
                                            <%--<telerik:RadSlider ID="rsRate" runat="server" ItemType="Item" Width="470px" Height="40px"
                                                SmallChange="0.1" LargeChange="0.1" Value="9">
                                                <Items>
                                                    <telerik:RadSliderItem Text="0.1" Value="0.1" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="0.2" Value="0.2" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="0.3" Value="0.3" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="0.4" Value="0.4" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="0.5" Value="0.5" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="0.6" Value="0.6" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="0.7" Value="0.7" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="0.8" Value="0.8" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="0.9" Value="0.9" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="1" Value="1" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="1.1" Value="1.1" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="1.2" Value="1.2" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="1.3" Value="1.3" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="1.4" Value="1.4" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="1.5" Value="1.5" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="1.6" Value="1.6" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="1.7" Value="1.7" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="1.8" Value="1.8" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="1.9" Value="1.9" runat="server"></telerik:RadSliderItem>
                                                    <telerik:RadSliderItem Text="2" Value="2" runat="server"></telerik:RadSliderItem>
                                                </Items>
                                            </telerik:RadSlider>--%>
                                        </td>
                                        <td>
                                            <asp:ImageButton ID="imgStop" runat="server" ImageUrl="~/Picture/IVRStop.png" Width="25px"
                                                Height="25px" ToolTip="Stop Audio" OnClientClick="return imgStop_onclientclick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 110px">
                                <asp:Label ID="lblIVR" runat="server" Text="Original Policy# " SkinID="custom" Font-Size="14px"
                                    FFont-Name="segoe ui" Font-Bold="true"></asp:Label>
                            </td>
                            <td style="width: 180px">
                                <asp:LinkButton ID="lnkOrignalPolNum" runat="server" SkinID="custom" Font-Size="14px"
                                    FFont-Name="segoe ui" Font-Bold="true" ForeColor="Blue" OnClientClick="return lnkOrignalPolNum_onclientclick(this);"></asp:LinkButton>
                            </td>
                            <td style="width: 160px">
                                <asp:Label ID="lblIVRDOBChar" runat="server" Text="Date Of Birth: " SkinID="custom"
                                    Font-Size="14px" FFont-Name="segoe ui" Font-Bold="true"></asp:Label>
                            </td>
                            <td style="width: 170px">
                                <asp:LinkButton ID="lnkIVRDOBCharDisp" runat="server" SkinID="custom" Font-Size="14px"
                                    FFont-Name="segoe ui" Font-Bold="true" ForeColor="Blue" OnClientClick="return lnkIVRDOBCharDisp_onclientclick(this);"></asp:LinkButton>
                            </td>
                            <td style="width: 110px">
                                <asp:Label ID="lblSubFirstName" runat="server" Text="Sub First Name: " SkinID="custom"
                                    Font-Size="14px" FFont-Name="segoe ui" Font-Bold="true"></asp:Label>
                            </td>
                            <td>
                                <asp:LinkButton ID="lnkSubFirstNameDisp" runat="server" SkinID="custom" Font-Size="14px"
                                    FFont-Name="segoe ui" Font-Bold="true" ForeColor="Blue" OnClientClick="return lnkSubFirstNameDisp_onclientclick(this);"></asp:LinkButton>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblIVRPolicyNum" runat="server" Text="Policy# Prefix: " SkinID="custom"
                                    Font-Size="14px" FFont-Name="segoe ui" Font-Bold="true"></asp:Label>
                            </td>
                            <td>
                                <asp:LinkButton ID="lnkIVRFirstThreeChar" runat="server" SkinID="custom" Font-Size="14px"
                                    FFont-Name="segoe ui" Font-Bold="true" ForeColor="Blue" OnClientClick="return lnkIVRFirstThreeChar_onclientclick(this);"></asp:LinkButton>
                                <asp:Label ID="lblNextIVRPloicyNum" runat="server" SkinID="custom" Font-Size="14px"
                                    Style="display: none" FFont-Name="segoe ui" Font-Bold="true" ForeColor="Blue"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblDOB8Dig" runat="server" Text="Date Of Birth (8 Digit): " SkinID="custom"
                                    Font-Size="14px" FFont-Name="segoe ui" Font-Bold="true"></asp:Label>
                            </td>
                            <td style="width: 150px">
                                <asp:LinkButton ID="lnkDOB8DigitDisp" runat="server" SkinID="custom" Font-Size="14px"
                                    FFont-Name="segoe ui" Font-Bold="true" ForeColor="Blue" OnClientClick="return lnkDOB8DigitDisp_onclientclick(this);"></asp:LinkButton>
                            </td>
                            <td>
                                <asp:Label ID="lblSubLast" runat="server" Text="Sub Last Name: " SkinID="custom"
                                    Font-Size="14px" FFont-Name="segoe ui" Font-Bold="true"></asp:Label>
                            </td>
                            <td>
                                <asp:LinkButton ID="lnkSubLastDisp" runat="server" SkinID="custom" Font-Size="14px"
                                    FFont-Name="segoe ui" Font-Bold="true" ForeColor="Blue" OnClientClick="return lnkSubLastDisp_onclientclick(this);"></asp:LinkButton>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblKeypadPolicy" runat="server" Text="Keypad Policy#" SkinID="custom"
                                    Font-Size="14px" FFont-Name="segoe ui" Font-Bold="true"></asp:Label>
                            </td>
                            <td>
                                <asp:LinkButton ID="lnkKeypadPolicyNum" runat="server" SkinID="custom" Font-Size="14px"
                                    FFont-Name="segoe ui" Font-Bold="true" ForeColor="Blue" OnClientClick="return lnkKeypadPolicyNum_onclientclick(this);"></asp:LinkButton>
                            </td>
                            <td>
                                <asp:Label ID="lblIVRDOB" runat="server" Text="Date Of Birth (6 Digit): " SkinID="custom"
                                    Font-Size="14px" FFont-Name="segoe ui" Font-Bold="true"></asp:Label>
                            </td>
                            <td>
                                <asp:LinkButton ID="lnkIVRDOBDisp" runat="server" SkinID="custom" Font-Size="14px"
                                    Font-Name="segoe ui" Font-Bold="true" ForeColor="Blue" OnClientClick="return lnkIVRDOBDisp_onclientclick(this);"></asp:LinkButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="6">
                                <table>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblNPI" runat="server" Text="NPI# " SkinID="custom" Font-Size="14px"
                                                            FFont-Name="segoe ui" Font-Bold="true"></asp:Label>
                                                    </td>
                                                    <td style="width: 150px">
                                                        <asp:LinkButton ID="lnkNPIDisp" runat="server" SkinID="custom" Font-Size="14px" FFont-Name="segoe ui"
                                                            Font-Bold="true" ForeColor="Blue" OnClientClick="return lnkNPIDisp_onclientclick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblTIN" runat="server" Text="TIN# " SkinID="custom" Font-Size="14px"
                                                            FFont-Name="segoe ui" Font-Bold="true"></asp:Label>
                                                    </td>
                                                    <td style="width: 150px">
                                                        <asp:LinkButton ID="lnkTINDisp" runat="server" SkinID="custom" Font-Size="14px" FFont-Name="segoe ui"
                                                            Font-Bold="true" ForeColor="Blue" OnClientClick="return lnkTINDisp_onclientclick(this);"></asp:LinkButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td>
                                            <table class="clsBorderTd">
                                                <tr>
                                                    <td style="width: 70px">
                                                        <asp:LinkButton ID="lnkIVRYes" runat="server" SkinID="custom" Font-Size="14px" FFont-Name="segoe ui"
                                                            Font-Bold="true" ForeColor="Blue" Text="YES" OnClientClick="return lnkIVRYes_onclientclick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 70px">
                                                        <asp:LinkButton ID="lnkIVRNo" runat="server" SkinID="custom" Font-Size="14px" FFont-Name="segoe ui"
                                                            Font-Bold="true" ForeColor="Blue" Text="NO" OnClientClick="return lnkIVRNo_onclientclick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 120px">
                                                        <asp:LinkButton ID="lnkIVRMedical" runat="server" SkinID="custom" Font-Size="14px"
                                                            FFont-Name="segoe ui" Font-Bold="true" ForeColor="Blue" Text="MEDICAL" OnClientClick="return lnkIVRMedical_onclientclick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 120px">
                                                        <asp:LinkButton ID="lnkIVRClaims" runat="server" SkinID="custom" Font-Size="14px"
                                                            FFont-Name="segoe ui" Font-Bold="true" ForeColor="Blue" Text="CLAIMS" OnClientClick="return lnkIVRClaims_onclientclick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 120px">
                                                        <asp:LinkButton ID="lnkIVRProvider" runat="server" SkinID="custom" Font-Size="14px"
                                                            FFont-Name="segoe ui" Font-Bold="true" ForeColor="Blue" Text="PROVIDER" OnClientClick="return lnkIVRProvider_onclientclick(this);"></asp:LinkButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td align="center" colspan="6">
                                <table>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgIVRClaimInfo" runat="server" AutoGenerateColumns="false" AllowSorting="false"
                                                Width="840px">
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnCommand="function(){}" OnRowDataBound="rgIVRClaimInfo_OnRowDataBound" />
                                                    <Selecting AllowRowSelect="true" />
                                                </ClientSettings>
                                                <MasterTableView HeaderStyle-HorizontalAlign="Center">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: center">
                                                            There are no records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn HeaderText="" UniqueName="seq_num" DataField="seq_num" HeaderStyle-HorizontalAlign="Center"
                                                            HeaderStyle-Font-Bold="true" HeaderStyle-Width="30px">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Claim #" UniqueName="claimNo" DataField="claimNo"
                                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="DateOfService" FilterControlWidth="70%" HeaderText="DOS"
                                                            UniqueName="DateOfService" HeaderStyle-Font-Bold="true">
                                                            <ClientItemTemplate>
                                                <a href="javascript:void(0);"  title="DOS" style="color: Blue;">#= DateOfService #</a>
                                                            </ClientItemTemplate>
                                                            <ItemStyle Width="100px" HorizontalAlign="Center" />
                                                            <HeaderStyle Width="100px" Font-Bold="true" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="amtCharge" FilterControlWidth="70%" HeaderText="Billed Amount"
                                                            UniqueName="amtCharge" HeaderStyle-Font-Bold="true">
                                                            <ClientItemTemplate>
                                                <a href="javascript:void(0);"  title="Billed Amount" style="color: Blue;">#= amtCharge #</a>
                                                            </ClientItemTemplate>
                                                            <ItemStyle Width="100px" HorizontalAlign="Center" />
                                                            <HeaderStyle Width="100px" Font-Bold="true" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="provName" FilterControlWidth="70%" HeaderText="Provider"
                                                            UniqueName="provName" HeaderStyle-Font-Bold="true">
                                                            <ClientItemTemplate>
                                                <a href="javascript:void(0);"  title="Provider" style="color: Blue;">#= provName #</a>
                                                            </ClientItemTemplate>
                                                            <ItemStyle Width="220px" HorizontalAlign="Center" />
                                                            <HeaderStyle Width="220px" Font-Bold="true" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="hc_npi" FilterControlWidth="70%" HeaderText="NPI"
                                                            UniqueName="hc_npi" HeaderStyle-Font-Bold="true">
                                                            <ClientItemTemplate>
                                                <a href="javascript:void(0);"  title="NPI" style="color: Blue;">#= hc_npi #</a>
                                                            </ClientItemTemplate>
                                                            <ItemStyle Width="130px" HorizontalAlign="Center" />
                                                            <HeaderStyle Width="130px" Font-Bold="true" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="hc_tin" FilterControlWidth="70%" HeaderText="TIN"
                                                            UniqueName="hc_tin" HeaderStyle-Font-Bold="true">
                                                            <ClientItemTemplate>
                                                <a href="javascript:void(0);"  title="TIN" style="color: Blue;">#= hc_tin #</a>
                                                            </ClientItemTemplate>
                                                            <ItemStyle Width="130px" HorizontalAlign="Center" />
                                                            <HeaderStyle Width="130px" Font-Bold="true" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadWindow ID="rwSepClaims" runat="server" Behaviors="Close, Move" KeepInScreenBounds="true"
                Title="Separate Claims" Opacity="100" VisibleStatusbar="false" DestroyOnClose="true"
                OnClientShow="rwSepClaims_OnClientShow" Width="750px" Modal="true">
                <ContentTemplate>
                    <table id="tblSepClaims" runat="server">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgCurTxnClms" runat="server" DataSourceID="sdsCurrTxnClaims"
                                    AutoGenerateColumns="false" AllowSorting="false" Width="702px" AllowMultiRowSelection="true">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="false" />
                                        <ClientEvents OnCommand="function(){}" />
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" DataKeyNames="claimNo">
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                There are no records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn>
                                                <ItemStyle Width="35px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <HeaderStyle Width="35px" HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn HeaderText="Claim #" UniqueName="claimNo" DataField="claimNo"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="55px"
                                                HeaderStyle-Font-Size="8pt" HeaderStyle-VerticalAlign="Middle">
                                                <ItemStyle HorizontalAlign="left" Font-Size="8pt" Width="55px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="DOS" UniqueName="dos" DataField="DateOfService"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="55px"
                                                HeaderStyle-Font-Size="8pt" HeaderStyle-VerticalAlign="Middle">
                                                <ItemStyle HorizontalAlign="Center" Font-Size="8pt" Width="55px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Billed Amount" UniqueName="amtCharge" DataField="amtCharge"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                                DataFormatString="{0:n}" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                <ItemStyle HorizontalAlign="right" Width="80px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Open Amount" UniqueName="clm_open_amt" DataField="clm_open_amt"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                                DataFormatString="{0:n}" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                <ItemStyle HorizontalAlign="right" Width="80px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="AR Amount" UniqueName="AR_amt" DataField="AR_amt"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="70px"
                                                DataFormatString="{0:n}" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                <ItemStyle HorizontalAlign="right" Width="70px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Provider Name" UniqueName="provName" DataField="provName"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="150px"
                                                HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt" ItemStyle-Width="150px"
                                                ItemStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsCurrTxnClaims" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand=" SELECT  
                                                             ach.amd_clm_hdr_id                                     claimNo  
                                                             , acr.billed                                           amtCharge  
                                                             , pm_inv_pkg.get_clm_open_amt( ach.amd_clm_hdr_id )	clm_open_amt  
                                                             , pm_pkg.get_resource_name( ach.orig_pm_res_id )	    provName  
                                                             , TO_CHAR(ach.dos, 'MM-dd-yyyy')                       DateOfService  
                                                             , aqc.pm_ar_queue_txn_id 
                                                             , aqc.ar_amount                                        AR_amt  
                                                    FROM  
                                                             pm_ar_queue_claims aqc  
                                                             JOIN amd_claim_hdrs ach ON (ach.amd_clm_hdr_id = aqc.amd_clm_hdr_id)  
                                                             JOIN amd_claim_recons acr ON ( acr.amd_clm_hdr_id = ach.amd_clm_hdr_id )  
                                                    WHERE  
                                                             aqc.pm_ar_queue_txn_id = :P_TXN_ID 
                                                             and aqc.resolved_org_usr_id IS NULL
                                                    ORDER BY  
                                                             DateOfService desc ">
                                    <SelectParameters>
                                        <asp:ControlParameter ControlID="hfTxnID" Name="P_TXN_ID" PropertyName="Value" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <%-- <td valign="top">
                                            <asp:Label ID="lblSepCat" runat="server" Text="Category:" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadComboBox ID="rcbCategory" runat="server" DataSourceID="sdsSepCategory"
                                                EmptyMessage="Select" DataTextField="description" DataValueField="pm_ar_cat_id"
                                                Width="230px">
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblSepCatStar" runat="server" Text="*" ForeColor="Red" SkinID="clsPreauthlblFont"></asp:Label>
                                            <asp:SqlDataSource ID="sdsSepCategory" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand=" SELECT  
                                                             pac.pm_ar_cat_id  
                                                             , pac.description
                                                    FROM  
                                                            pm_ar_categories pac  
                                                    WHERE 
                                                            pac.pm_ar_cat_id &lt;&gt; (SELECT paqt.pm_ar_cat_id FROM pm_ar_queue_txns paqt WHERE paqt.pm_ar_queue_txn_id = :P_TXN_ID)
                                                    ORDER BY  
                                                             pac.description ">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="hfTxnID" Name="P_TXN_ID" PropertyName="Value" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>--%>
                                        <td valign="top">
                                            <asp:Label ID="lblSepCatNotes" runat="server" Text="Notes:" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbSepCatNotes" runat="server" TextMode="MultiLine" Width="665px"
                                                Height="70px" SkinID="clsPreAuthrtbFont">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblSepCapNotesStar" runat="server" Text="*" ForeColor="Red" SkinID="clsPreauthlblFont"
                                                Style="vertical-align: top"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td align="center">
                                <telerik:RadButton ID="rbCreatAR" runat="server" Text="Create AR" OnClientClicking="rbCreatAR_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadWindow ID="rwPreviewDoc" runat="server" Modal="true" VisibleStatusbar="false"
                Behaviors="Move,Close" Title="Documents to be previewed" Width="650px" Height="250px"
                OnClientShow="rwPreviewDoc_OnClientShow" OnClientClose="rwPreviewDoc_OnClientClose">
                <ContentTemplate>
                    <table id="tblPreviewDoc" runat="server">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgPreviewDoc" runat="server" AutoGenerateColumns="false">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" />
                                    <ClientSettings>
                                        <ClientEvents />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    </ClientSettings>
                                    <MasterTableView DataKeyNames="Doc_type,edi_clm_hdr_id,edi_clm_bat_id,att_id">
                                        <Columns>
                                            <telerik:GridTemplateColumn HeaderText="List of documents">
                                                <ItemTemplate>
                                                    <asp:LinkButton ID="lnkPreviewDoc" runat="server" ForeColor="Blue" Text='<%# Eval("doc_name") %>'
                                                        CommandName="ViewDoc"></asp:LinkButton>
                                                </ItemTemplate>
                                                <ItemStyle Width="600px" />
                                                <HeaderStyle Width="600px" />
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
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="100px" />
                            <ClientEvents OnCommand="function(){}" OnGridCreated="rgEdiClm_GridCreated" OnRowDataBound="rgEdiClm_OnRowDataBound" />
                            <Selecting AllowRowSelect="true" />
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
                                            ToolTip="Preview" CommandName="Preview" />
                                        <asp:HiddenField ID="hfEdiClmBatHdrID" runat="server" />
                                    </ItemTemplate>
                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                    <HeaderStyle Width="30px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn HeaderText="Patient Acc No" UniqueName="edi_clm_hdr_id"
                                    DataField="edi_clm_hdr_id" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                    HeaderStyle-Width="100px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Submitted Date" UniqueName="date_submitted"
                                    DataFormatString="{0:MM-dd-yyy}" DataField="date_submitted" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px" ItemStyle-HorizontalAlign="Center">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid></ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
</table>
<telerik:RadWindow ID="rwPostedClaimDetails" runat="server" EnableShadow="true" Behaviors="Close,Move"
    Modal="true" Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true"
    Width="1150px">
    <ContentTemplate>
        <table id="tblPostedClaims" runat="server" style="table-layout: fixed">
            <tr>
                <td align="center">
                    <telerik:RadGrid ID="rgPostedClaimDetails" runat="server" AllowFilteringByColumn="false"
                        AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center" Width="1100px">
                        <ClientSettings>
                            <ClientEvents OnCommand="function(){}" OnRowDataBound="rgPostedClaimDetails_OnRowDataBound" />
                            <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False">
                            <CommandItemSettings />
                            <Columns>
                                <telerik:GridBoundColumn HeaderText="Allocation Code" DataField="allocation_code"
                                    SortExpression="allocation_code" UniqueName="allocation_code" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="100px"
                                    ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="true"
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
                                    ItemStyle-VerticalAlign="Top" HeaderStyle-Width="220px" ItemStyle-Width="220px"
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
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="90px"
                                    ItemStyle-VerticalAlign="Top" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt"
                                    ItemStyle-Wrap="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Allocation Type" DataField="allocation_type"
                                    SortExpression="allocation_type" UniqueName="allocation_type" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                    ItemStyle-Width="90px" ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="false"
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
<telerik:RadWindow ID="rwPreAuthInfo" runat="server" EnableShadow="true" Behaviors="Close,Move"
    Modal="true" Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true"
    Width="1150px">
    <ContentTemplate>
        <table id="tblPreAuth" runat="server" style="table-layout: fixed">
            <tr>
                <td align="center">
                    <telerik:RadGrid ID="rgPreAuthInfo" runat="server" AllowFilteringByColumn="false"
                        AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center" Width="1100px"
                        PagerStyle-AlwaysVisible="true">
                        <ClientSettings>
                            <ClientEvents OnCommand="rgPreAuthInfo_OnCommand" />
                            <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="stu_ins_info_id,inj_inc_id, injury_date"
                            DataKeyNames="stu_ins_info_id,inj_inc_id, injury_date">
                            <CommandItemSettings />
                            <Columns>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Edit" ImageUrl="~/Picture/Edit.gif"
                                    UniqueName="ImgEditButton" Text="Edit" Display="false">
                                    <HeaderStyle Width="30px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30px" />
                                </telerik:GridButtonColumn>
                                <telerik:GridBoundColumn HeaderText="Claim#" DataField="amd_clm_hdr_id" SortExpression="amd_clm_hdr_id"
                                    UniqueName="amd_clm_hdr_id" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Left"
                                    HeaderStyle-Wrap="true" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Payer Control#" DataField="PCN" SortExpression="PCN"
                                    UniqueName="PCN" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Left"
                                    HeaderStyle-Wrap="true" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Carrier Name" DataField="pricarriername" SortExpression="pricarriername"
                                    UniqueName="pricarriername" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="true" HeaderStyle-Width="150px" ItemStyle-Width="150px" ItemStyle-HorizontalAlign="Left"
                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="InjuryID" DataField="inj_inc_id" SortExpression="inj_inc_id"
                                    UniqueName="inj_inc_id" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Left"
                                    HeaderStyle-Wrap="true" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Injury Date" DataField="injury_date" SortExpression="injury_date"
                                    UniqueName="injury_date" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px" ItemStyle-HorizontalAlign="Center"
                                    HeaderStyle-Wrap="true" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Authorization #" DataField="Auth_Num" SortExpression="Auth_Num"
                                    UniqueName="Auth_Num" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Left"
                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Reference #" DataField="ref_num" SortExpression="ref_num"
                                    UniqueName="ref_num" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="90px" ItemStyle-Width="90px" ItemStyle-HorizontalAlign="Left"
                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="CPT" DataField="CPT" SortExpression="CPT" UniqueName="CPT"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                    HeaderStyle-Width="130px" ItemStyle-Width="130px" ItemStyle-HorizontalAlign="Left"
                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Dx Code" DataField="DXCode" SortExpression="DXCode"
                                    UniqueName="DXCode" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="true" HeaderStyle-Width="130px" ItemStyle-Width="130px" ItemStyle-HorizontalAlign="Left"
                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Eff Date" DataField="eff_date" SortExpression="eff_date"
                                    UniqueName="eff_date" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px" ItemStyle-HorizontalAlign="Center"
                                    HeaderStyle-Wrap="true" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Term Date" DataField="term_date" SortExpression="term_date"
                                    UniqueName="term_date" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px" ItemStyle-HorizontalAlign="Center"
                                    HeaderStyle-Wrap="true" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Visit Count" DataField="Vis_count" SortExpression="Vis_count"
                                    UniqueName="Vis_count" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Center"
                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Comments" DataField="Comments" SortExpression="Comments"
                                    UniqueName="Comments" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="true" HeaderStyle-Width="150px" ItemStyle-Width="150px" ItemStyle-HorizontalAlign="Left"
                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadWindow ID="rwWebSiteAddress" runat="server" Behaviors="Close, Move" KeepInScreenBounds="true"
    Title="Carrier Website Address" Opacity="100" VisibleStatusbar="false" DestroyOnClose="true"
    Width="600px" Height="200px" Modal="true" OnClientShow="rwWebSiteAddress_OnClientShow">
    <ContentTemplate>
        <telerik:RadGrid ID="rgUrlWebsite" runat="server" AutoGenerateColumns="false" AllowSorting="false"
            Width="580px">
            <ClientSettings>
                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="100px" />
                <ClientEvents OnCommand="function(){}" OnRowDataBound="rgUrlWebsite_OnRowDataBound"
                    OnGridCreated="rgUrlWebsite_GridCreated" />
            </ClientSettings>
            <MasterTableView HeaderStyle-HorizontalAlign="Center">
                <NoRecordsTemplate>
                    <div style="text-align: center">
                        There are no records to display
                    </div>
                </NoRecordsTemplate>
                <Columns>
                    <telerik:GridHyperLinkColumn UniqueName="urldescription" HeaderText="Carrier Website"
                        DataTextField="URL" DataNavigateUrlFields="URL" Target="_blank" ItemStyle-Font-Bold="false"
                        ItemStyle-ForeColor="Blue">
                        <HeaderStyle Font-Bold="true" />
                    </telerik:GridHyperLinkColumn>
                    <telerik:GridBoundColumn HeaderText="User ID" UniqueName="UserID" DataField="UserID"
                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px">
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn HeaderText="Password" UniqueName="Password" DataField="Password"
                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px">
                    </telerik:GridBoundColumn>
                </Columns>
            </MasterTableView>
        </telerik:RadGrid></ContentTemplate>
</telerik:RadWindow>
<telerik:RadWindow ID="rwMailTo" runat="server" Behaviors="Close, Move" KeepInScreenBounds="true"
    Title="Mail To Info" Opacity="100" VisibleStatusbar="false" DestroyOnClose="true"
    Width="760px" Height="150px" Modal="true" OnClientShow="rwWebSiteAddress_OnClientShow">
    <ContentTemplate>
        <table>
            <tr>
                <%--<td id="Td3" valign="top" runat="server" style="width: 35px; white-space: nowrap">
                    <asp:Label ID="lblMail" runat="server" Text="Mail To:" SkinID="clsPreauthlblFont"></asp:Label>
                </td>--%>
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
<telerik:RadWindow ID="rwCommonNotes" runat="server" EnableShadow="true" Behaviors="Move"
    Modal="true" Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true"
    Width="550px" Height="250px">
    <ContentTemplate>
        <table>
            <tr>
                <td>
                    <telerik:RadTextBox ID="rtbCommonNotes" runat="server" TextMode="MultiLine" Width="500px"
                        MaxLength="4000" Height="160px" SkinID="clsPreAuthrtbFont">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <telerik:RadButton ID="rbCommonNotesClose" runat="server" AutoPostBack="false" Text="Close"
                        OnClientClicked="rbCommonNotesClose_OnClick">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadWindow ID="rwCoverSheetNote" runat="server" EnableShadow="true" Behaviors="Move"
    Modal="true" Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true"
    Width="550px" Height="250px">
    <ContentTemplate>
        <table id="tblCoverSheetNote1" runat="server">
            <tr>
                <td>
                    <telerik:RadTextBox ID="rtbRwCoverSheetNotes" runat="server" TextMode="MultiLine"
                        Width="500px" MaxLength="4000" Height="160px" SkinID="clsPreAuthrtbFont">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <telerik:RadButton ID="rbCoversheetNoteClose" runat="server" AutoPostBack="false"
                        Text="Close" OnClientClicked="rbCoversheetNoteClose_OnClick">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <table id="tblCoverSheetNote2" runat="server">
            <tr>
                <td>
                    <telerik:RadTextBox ID="rtbRwCoverSheetNotes2" runat="server" TextMode="MultiLine"
                        Width="500px" MaxLength="4000" Height="160px" SkinID="clsPreAuthrtbFont">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <telerik:RadButton ID="rbCoversheetNoteClose2" runat="server" AutoPostBack="false"
                        Text="Close" OnClientClicked="rbCoversheetNoteClose2_OnClick">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadListBox ID="rlbNatoChar" runat="server" Style="display: none;">
    <Items>
        <telerik:RadListBoxItem Text="Alfa" Value="A" />
        <telerik:RadListBoxItem Text="Bravo" Value="B" />
        <telerik:RadListBoxItem Text="Charlie" Value="C" />
        <telerik:RadListBoxItem Text="Delta" Value="D" />
        <telerik:RadListBoxItem Text="Echo" Value="E" />
        <telerik:RadListBoxItem Text="Foxtrot" Value="F" />
        <telerik:RadListBoxItem Text="Golf" Value="G" />
        <telerik:RadListBoxItem Text="Hotel" Value="H" />
        <telerik:RadListBoxItem Text="India" Value="I" />
        <telerik:RadListBoxItem Text="Juliet" Value="J" />
        <telerik:RadListBoxItem Text="Kilo" Value="K" />
        <telerik:RadListBoxItem Text="Lima" Value="L" />
        <telerik:RadListBoxItem Text="Mike" Value="M" />
        <telerik:RadListBoxItem Text="November" Value="N" />
        <telerik:RadListBoxItem Text="Oscar" Value="O" />
        <telerik:RadListBoxItem Text="Papa" Value="P" />
        <telerik:RadListBoxItem Text="Quebec" Value="Q" />
        <telerik:RadListBoxItem Text="Romeo" Value="R" />
        <telerik:RadListBoxItem Text="Sierra" Value="S" />
        <telerik:RadListBoxItem Text="Tango" Value="T" />
        <telerik:RadListBoxItem Text="Uniform" Value="U" />
        <telerik:RadListBoxItem Text="Victor" Value="V" />
        <telerik:RadListBoxItem Text="Williams" Value="W" />
        <telerik:RadListBoxItem Text="X-ray" Value="X" />
        <telerik:RadListBoxItem Text="Yankee" Value="Y" />
        <telerik:RadListBoxItem Text="Zulu" Value="Z" />
    </Items>
</telerik:RadListBox>
<telerik:RadWindow ID="rwDenialReason" runat="server" EnableShadow="true" Behaviors="Move"
    Modal="true" Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true"
    Width="550px" Height="250px">
    <ContentTemplate>
        <table>
            <tr>
                <td>
                    <telerik:RadTextBox ID="rtbrwDenialReason" runat="server" TextMode="MultiLine" Width="500px"
                        MaxLength="4000" Height="160px" SkinID="clsPreAuthrtbFont">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <telerik:RadButton ID="rbDenialClose" runat="server" AutoPostBack="false" Text="Close"
                        OnClientClicked="rbDenialClose_OnClick">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadWindow ID="rwInBoundAttach" runat="server" Behaviors="Close, Move" KeepInScreenBounds="true"
    Title="InBound Attachments" Opacity="100" VisibleStatusbar="false" DestroyOnClose="true"
    Width="700px" Height="570px" Modal="true" OnClientShow="rwInBoundAttach_OnClientShow">
    <ContentTemplate>
        <table id="tblInBoundAttach" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgInBoundAttach" runat="server" AutoGenerateColumns="false"
                                    Width="650px" PageSize="200" AllowSorting="false" AllowMultiRowSelection="true">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnCommand="function(){}" />
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" DataKeyNames="amd_clm_hdr_id,att_id"
                                        ClientDataKeyNames="amd_clm_hdr_id,att_id">
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                There are no records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn>
                                                <ItemStyle Width="35px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <HeaderStyle Width="35px" HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn HeaderText="Claim #" UniqueName="amd_clm_hdr_id" DataField="amd_clm_hdr_id"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="55px"
                                                HeaderStyle-Font-Size="8pt" HeaderStyle-VerticalAlign="Middle">
                                                <ItemStyle HorizontalAlign="right" Font-Size="8pt" Width="55px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Doc Date" UniqueName="creation_date" DataField="creation_date"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="55px"
                                                DataFormatString="{0:MM-dd-yyy}" HeaderStyle-Font-Size="8pt" HeaderStyle-VerticalAlign="Middle">
                                                <ItemStyle HorizontalAlign="Center" Font-Size="8pt" Width="55px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Document" UniqueName="description" DataField="description"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                                HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                <ItemStyle HorizontalAlign="left" Width="80px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn UniqueName="ViewAttach" HeaderStyle-HorizontalAlign="Center"
                                                HeaderStyle-VerticalAlign="Top" HeaderStyle-Wrap="false" HeaderStyle-Font-Bold="true"
                                                AllowFiltering="false" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="center"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Width="30px" ItemStyle-Wrap="false">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="ibViewAttachment" runat="server" ToolTip="View" ImageUrl="~/Picture/ViewIcon.png"
                                                        Width="18px" Height="18px" OnClientClick="return ibViewInboundAttachment_OnClientClick(this);" />
                                                </ItemTemplate>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn HeaderText="Att ID" UniqueName="att_id" DataField="att_id"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="50px"
                                                HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                <ItemStyle HorizontalAlign="right" Width="50px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:Button ID="btnViewAttach" runat="server" Style="display: none" />
                                <asp:HiddenField ID="hfViewAttahId" runat="server"></asp:HiddenField>
                                <asp:HiddenField ID="hfBindAddress" runat="server"></asp:HiddenField>
                                <asp:HiddenField ID="hfAttID" runat="server" />
                                <asp:HiddenField ID="hfAttachCount" runat="server" />
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td align="center" width="650px">
                                <telerik:RadButton ID="rbAttachClose" runat="server" AutoPostBack="false" Text="Continue to Attach"
                                    OnClientClicked="rbAttachClose_OnClick">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<UC:ucVWAttachments ID="ucVWAttachments" runat="server" />
<div id="divVWARQueuTxns" runat="server">
    <UC:ucViewARQueue ID="ucViewARQueue" runat="server" />
</div>
