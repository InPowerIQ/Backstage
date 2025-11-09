<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucClientAttachments.ascx.vb"
    Inherits="Tools_ucClientAttachments" %>
<%@ Register Src="~/Tools/ucImageHistory.ascx" TagName="ucImageHistory" TagPrefix="uc" %>
<telerik:RadScriptBlock ID="rsbAttachment" runat="server">
    <script type="text/javascript">

        var AttachmentID;
        var AttachMode;
        var ediImageShow = "";
        function rwAttachment_OnClientShow(sender, args) {
        
            if ($telerik.findElement($find("<%= rgAttachment.ClientID %>").get_element(), "lnkAttachFltr").innerHTML == "Hide Filter")
                $telerik.findElement($find("<%= rgAttachment.ClientID %>").get_element(), "lnkAttachFltr").click();
            rgAttachment_GridCreated($find("<%= rgAttachment.ClientID %>"), '');
            ResizeAttachmentWindow()
            document.getElementById("<%=divAttachmt.ClientID %>").style.Width = browserWinWidth - 500 + "px";
            document.getElementById("<%=divAttachmt.ClientID %>").style.Height = browserWinHeight - 100 + "px";

            if (document.getElementById("<%= hfPreAuthViewAttach.ClientID %>").value == "PreAuthViewAttach") {
                $telerik.findElement($find("<%= rgAttachment.ClientID %>").get_element(), "AddNewRecordButton").style.display = "none";
                $telerik.findElement($find("<%= rgAttachment.ClientID %>").get_element(), "InitInsertButton").style.display = "none";
            }
        }

        function rcbAttType_OnClientSelectedIndexChanged(sender, args) {
            var rcbAttType = sender.get_id();
            if (sender.get_value() != "") {
                var lblAttTypeDescItem = sender.get_selectedItem().get_attributes().getAttribute("description")
                $find(rcbAttType.replace("rcbAttType", "rtbAttTypeDesc")).set_value(lblAttTypeDescItem.replace("<em>", "").replace("</em>", ""));
            }
            else {
                $find(rcbAttType.replace("rcbAttType", "rtbAttTypeDesc")).set_value("");
            }
        }

        function rcbAttType_OnClientTextChange(sender, args) {
            if (sender.get_value() == "") {
                $find(sender.get_id().replace("rcbAttType", "rtbAttTypeDesc")).set_value("");
            }
        }

        function rcbAttType_OnClientDropDownClosing(sender, args) {
            if (sender.get_value() == "") {
                $find("<%= rtbAttTypeDesc.ClientID %>").set_value("");
                $find("<%= rcbAttType.ClientID %>").set_value("");
                $find("<%= rcbAttType.ClientID %>").set_text("");
                $find("<%= rcbAttType.ClientID%>").clearItems();
                sender.set_value("");
            }
        }
        function rcbAttType_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function rwAttachment_OnClientBeforeClose(sender, args) {

            var rgAttachment = $find("<%= rgAttachment.ClientID %>").get_masterTableView();
            if ((rgAttachment.get_insertItem() != null) || (rgAttachment.get_editItems().length > 0)) {
                alert("Please save or cancel the changes");
                args.set_cancel(true);
            }
        }

        function rwAttachment_OnClientClose(sender, args) {
            ValidatorEnable(document.getElementById("<%= rfvAttType.ClientID %>"), false);
            ValidatorEnable(document.getElementById("<%= rfvAttDesc.ClientID %>"), false);
            var rgAttachment = $find("<%= rgAttachment.ClientID %>").get_masterTableView();
            document.getElementById("<%=hfCurrentContextAttchmtId.ClientID %>").value = "";
            document.getElementById("<%=hfGrpId.ClientID %>").value = "";
            document.getElementById("<%=hfPlnId.ClientID %>").value = "";
            document.getElementById("<%=hfOutCorId.ClientID %>").value = "";
            document.getElementById("<%=hfLetId.ClientID %>").value = "";
            document.getElementById("<%=hfClmHdrId.ClientID %>").value = "";
            document.getElementById("<%=hfReplocid.ClientID %>").value = "";
            document.getElementById("<%=hfTryId.ClientID %>").value = "";
            document.getElementById("<%=hfGrpASOTxnId.ClientID %>").value = "";
            document.getElementById("<%=hfComRecHdrId.ClientID %>").value = "";
            document.getElementById("<%=hfRefRecId.ClientID %>").value = "";
            document.getElementById("<%=hfPortOthrLnkId.ClientID %>").value = "";
            document.getElementById("<%=hfEmpPayInfoId.ClientID %>").value = "";
            document.getElementById("<%=hfClntPayInfoId.ClientID %>").value = "";
            document.getElementById("<%=hfCommgrpId.ClientID %>").value = "";
            document.getElementById("<%=hfGrpComDocId.ClientID %>").value = "";
            document.getElementById("<%=hfReleaseNotId.ClientID %>").value = "";
            document.getElementById("<%=hfPMRecId.ClientID %>").value = "";
            document.getElementById("<%=hfShowHierarchy.ClientID %>").value = "";
            document.getElementById("<%= hfBacMenId.ClientID %>").value = "";
            document.getElementById("<%= hfPmARQueueTxnId.ClientID %>").value = "";            
            document.getElementById("<%= hfPmAdsPreAuthCallRespId.ClientID %>").value = "";
            document.getElementById("<%= hfPreAuthViewAttach.ClientID %>").value = "";
            document.getElementById("<%= hfWfTaskTxnDtlId.ClientID %>").value = "";
            document.getElementById("<%= hfWfRespId.ClientID %>").value = "";
            document.getElementById("<%= hfACHAgrID.ClientID %>").value = "";
            ediImageShow = "";

            if (rgAttachment != null) {
                rgAttachment.set_dataSource(new Array());
                rgAttachment.get_filterExpressions().clear();
                rgAttachment.dataBind();
                if ($find("<%= ralpAttachment.ClientID %>") != null) {
                    $find("<%= ralpAttachment.ClientID %>").hide("<%= rgAttachment.ClientID %>");
                }
                $find("<%=rwAttachment.ClientID%>").Close();
            }

            // While closing the attachment
            if (typeof ucAttachmentClose == 'function')
                ucAttachmentClose();

            document.getElementById("<%= tblAttachmtDetails.ClientID %>").style.display = "none";
            document.getElementById("<%= tblAttachmtDtl.ClientID %>").style.display = "";
            rgAttachment_GridCreated($find("<%= rgAttachment.ClientID %>"), '');
        }

        function rgAttachment_GridCreated(sender, args) {
          
            if (document.getElementById("<%= hfBind.ClientID %>").value == "YES") {
                if ($telerik.findElement($find("<%= rgAttachment.ClientID %>").get_element(), "lnkAttachFltr").innerHTML == "Hide Filter")
                    $telerik.findElement($find("<%= rgAttachment.ClientID %>").get_element(), "lnkAttachFltr").click();
                document.getElementById("<%= hfBind.ClientID %>").value = "";
            }

            if ($find("<%=ralpAttachment.ClientID %>") != null) {
                $find("<%=ralpAttachment.ClientID %>").hide("<%= rgAttachment.ClientID %>");
            }

            var scrollArea = sender.GridDataDiv;
            var gridMaxHt = 280;
            var rwAttachment = $find("<%=rwAttachment.ClientID%>");
            if (sender.get_masterTableView() != null) {
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            }

            if (scrollArea != null && dataHeight != null) {
                if (gridMaxHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    sender.GridHeaderDiv.style.marginRight = "0px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = gridMaxHt + "px";
                    sender.GridHeaderDiv.style.marginRight = "17px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }
            if (rwAttachment != null) {
                rwAttachment.set_height(document.getElementById("<%=tblAttachments.ClientID %>").dataHeight + 70 + "px");
            }
        }

        function ResizeAttachmentWindow() {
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
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function rgAttachment_OnCommand(sender, args) {
            if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                GetBindAttachments();
                args.set_cancel(true);
            }

            if (args.get_commandName() == "Delete") {
                var att_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("att_id");
                var att_desc = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("att_desc");

                //Remove attachment //

                var ContextCol = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("context_column");
                var usr_mng_att = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("usr_mng_att");

                if (document.getElementById("<%= hfCurrentContextAttchmtId.ClientID %>").value != ContextCol || usr_mng_att == "N") {
                    alert("You cannot delete this record");
                    args.set_cancel(true);
                }
                else {
                    if (confirm("Are you sure you want to delete the Attachment - " + att_desc + "?")) {
                        wsBackStage.RemoveAttachment(att_id, RemoveAttachSuccess, RemoveAttachFailure)
                        args.set_cancel(true);
                    }
                    else {
                        args.set_cancel(true);
                    }
                }


                function RemoveAttachSuccess(result) {
                    if (result == "SUCCESS") {
                        GetBindAttachments();
                    }
                    else {
                        alert(result);
                    }
                }

                function RemoveAttachFailure(result) {
                    alert(result.get_message());
                }
                //Remove attachment //
            }

            if (args.get_commandName() == "Edit") {
                args.set_cancel(true);
                var ContextCol = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("context_column");
                var usr_mng_att = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("usr_mng_att");

                if (document.getElementById("<%= hfCurrentContextAttchmtId.ClientID %>").value != ContextCol || usr_mng_att == "N") {
                    alert("You cannot Edit this record");
                    args.set_cancel(true);
                }
                else {
                    AttachMode = "UPDATE";
                    var AttachIndex = args.get_commandArgument();
                    sender.get_masterTableView().clearSelectedItems();
                    sender.get_masterTableView().get_dataItems()[AttachIndex].set_selected(true);

                    var Att_desc = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("att_desc");
                    var attachment_type = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("attachment_type");
                    var att_typ_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("att_Typ_id");
                    var portal_view_flag = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("portal_view_flag");
                    var description = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("att_typ_desc");

                    var lblPortal = document.getElementById("<%= lblPortal.ClientID %>");
                    var chkEditPortalViewFlag = document.getElementById("<%= chkEditPortalViewFlag.ClientID %>")
                    var rtbAttDesc = $find("<%= rwAttachment.ClientID %>" + "_C_rtbAttDesc");
                    var rcbAttType = $find("<%= rwAttachment.ClientID %>" + "_C_rcbAttType");
                    var chkEditPortalViewFlag = document.getElementById("<%= rwAttachment.ClientID %>" + "_C_chkEditPortalViewFlag");
                    var trFileName = document.getElementById("<%= trFileName.ClientID %>");
                    var rtbAttTypeDesc = $find("<%= rwAttachment.ClientID %>" + "_C_rtbAttTypeDesc")

                    rtbAttDesc.set_value(Att_desc);
                    rcbAttType.set_text(attachment_type);
                    rcbAttType.set_value(att_typ_id);
                    rtbAttTypeDesc.set_value(description);

                    if (portal_view_flag == true) {
                        chkEditPortalViewFlag.checked = true;
                    }
                    else {
                        chkEditPortalViewFlag.checked = false;
                    }
                    document.getElementById("<%= tblAttachmtDetails.ClientID %>").style.display = "";
                    document.getElementById("<%= tblAttachmtDtl.ClientID %>").style.display = "none";
                    trFileName.style.display = "none";
                    document.getElementById("<%= trFileNameDummy.ClientID %>").style.display = "none";
                    lblPortal.style.display = ""
                    chkEditPortalViewFlag.style.display = ""
                    //to hide EDI Image while editing a record
                    $find("<%= rbEDIImage.ClientID %>").get_element().style.display = "none";
                    $find("<%= rwAttachment.ClientID %>").set_height("250px")

                    rcbAttType.get_inputDomElement().focus();
                    args.set_cancel(true);
                }
            }
        }


        function PerformInsert_OnClientClick(sender) {

            if (!Page_ClientValidate("ValidateAttchmt")) {
                Page_BlockSubmit = false;
                return false;
            }
            else {
                $find("<%= ralpAttachment.ClientID %>").show("<%= rgAttachment.ClientID %>");
                return true;
            }
        }

        function rbAttachCancel_OnClientClicked(sender) {
            $find("<%= rcbAttType.ClientID%>").clearItems();
            if (ediImageShow == "Y") {
                $find("<%= rbEDIImage.ClientID %>").get_element().style.display = "";
            }
            document.getElementById("<%= tblAttachmtDetails.ClientID %>").style.display = "none";
            document.getElementById("<%= tblAttachmtDtl.ClientID %>").style.display = "";
            rgAttachment_GridCreated($find("<%= rgAttachment.ClientID %>"), '');
        }

        //To validate the radupload
        function validateRadUpload(source, e) {
            e.IsValid = false;
            var ruAttachment = source.id.split("cvAttachment")[0] + "ruAttachment";
            var upload = $find(ruAttachment);
            e.IsValid = upload.getUploadedFiles().length != 0;
        }

        function ruAttachment_OnClientFileUploaded(sender, args) {
            document.getElementById("<%= trFileNameDummy.ClientID%>").style.display = "none";
        }

        function ruAttachment_OnClientFileUploadRemoved(sender,args) {
            document.getElementById("<%= trFileNameDummy.ClientID%>").style.display = "";
        }
        function ruAttachment_OnClientFileUploadFailed(sender, args) {
            alert("Problem while uploading. Please contact Administrator");
        }

        function rgAttachment_OnRowSelected(sender, args) {
            var AttHistryCnt = args.getDataKeyValue("AttachmentHistory");
            AttachmentID = args.getDataKeyValue("att_id");

            var rbAttachHstry = $find(sender.get_id().replace("rgAttachment", "rbAttachHstry"));
            if (AttHistryCnt > 0) {
                rbAttachHstry.get_element().style.display = '';
            }

            // Show EDI button //
            //            var EDIImgae = args.get_tableView().get_dataItems()[0].get_dataItem(0).EnableEDIButton;
            //            var EDIButton = $find(sender.get_id().replace("rgAttachment", "rbEDIImage"));

            //            if (EDIImgae == "Y") {
            //                EDIButton.get_element().style.display = '';
            //            }
            // Show EDI button //
        }

        function rbAttachHstry_OnClientClicked(sender, args) {
            var rgAttachment = $find("<%=rgAttachment.ClientID %>").get_masterTableView();
            if (AttachmentID != undefined) {
                ucLoadImageHistory(AttachmentID);
            }
        }

        function AddNewRecordButton_OnClientClick(sender) {
            AttachMode = "INSERT";
            var lblPortal = document.getElementById("<%= lblPortal.ClientID %>");
            var chkEditPortalViewFlag = document.getElementById("<%= chkEditPortalViewFlag.ClientID %>")
            var trFileName = document.getElementById("<%= trFileName.ClientID %>");
            var rtbAttDesc = $find("<%= rwAttachment.ClientID %>" + "_C_rtbAttDesc");
            var rcbAttType = $find("<%= rwAttachment.ClientID %>" + "_C_rcbAttType");
            var rtbAttTypeDesc = $find("<%= rwAttachment.ClientID %>" + "_C_rtbAttTypeDesc")
            var ruAttachment = $find("<%= ruAttachment.ClientID %>");
            ruAttachment.deleteFileInputAt(0);
            rtbAttDesc.set_value("");
            rtbAttTypeDesc.set_value("");
            rcbAttType.set_value("");
            rcbAttType.set_text("");
            document.getElementById("<%= tblAttachmtDetails.ClientID %>").style.display = "";
            document.getElementById("<%= tblAttachmtDtl.ClientID %>").style.display = "none";
            lblPortal.style.display = "none"
            $find("<%= rwAttachment.ClientID %>").set_height("295px")
            chkEditPortalViewFlag.style.display = "none";
            trFileName.style.display = "";
            document.getElementById("<%= trFileNameDummy.ClientID %>").style.display = "none";
            //to hide EDI Image while add a new record
            $find("<%= rbEDIImage.ClientID %>").get_element().style.display = "none";

            rcbAttType.get_inputDomElement().focus();
            ValidatorEnable(document.getElementById("<%= rfvAttType.ClientID %>"), false);
            ValidatorEnable(document.getElementById("<%= rfvAttDesc.ClientID %>"), false);
            return false;
        }

        function lnkAttachFilter_OnClientClick(sender) {
            if (sender.innerHTML == "Show Filter") {
                $find("<%= rgAttachment.ClientID %>").get_masterTableView().showFilterItem();
                sender.innerHTML = "Hide Filter";
                $telerik.findElement($find("<%= rgAttachment.ClientID %>").get_element(), "lnkAttachClearFilter").style.display = "";
                rgAttachment_GridCreated($find("<%= rgAttachment.ClientID %>"), '');
            }
            else {
                $find("<%= rgAttachment.ClientID %>").get_masterTableView().hideFilterItem();
                sender.innerHTML = "Show Filter";
                $telerik.findElement($find("<%= rgAttachment.ClientID %>").get_element(), "lnkAttachClearFilter").style.display = "none";
                rgAttachment_GridCreated($find("<%= rgAttachment.ClientID %>"), '');
                ClearAttachFilter();
            }
            return false;
        }

        function lnkAttachClearFilter_OnClientClick(sender) {
            ClearAttachFilter();
            return false;
        }

        //Created by siddharth.R   - (05-23-2016) - BEGIN
        function GetBindAttachments() {
            document.getElementById("<%= tblAttachmtDetails.ClientID %>").style.display = "none";
            document.getElementById("<%= tblAttachmtDtl.ClientID %>").style.display = "";
            $find("<%= ralpAttachment.ClientID %>").show("<%= rgAttachment.ClientID %>");
            var context = document.getElementById("<%= hfCurrentContextAttchmtId.ClientID %>").value;
            var ShowHierarchy = document.getElementById("<%= hfShowHierarchy.ClientID %>").value
            var grp_id = document.getElementById("<%= hfGrpId.ClientID %>").value;
            var pln_id = document.getElementById("<%= hfPlnId.ClientID %>").value;
            var pty_id = document.getElementById("<%= hfPtyId.ClientID %>").value;
            var OutCorID = document.getElementById("<%= hfOutCorId.ClientID %>").value;
            var LetID = document.getElementById("<%= hfLetId.ClientID %>").value;
            var clm_hdr_id = document.getElementById("<%= hfClmHdrId.ClientID %>").value;
            var RepLocId = document.getElementById("<%= hfReplocid.ClientID %>").value;
            var TryID = document.getElementById("<%= hfTryId.ClientID %>").value;
            var GrpASOId = document.getElementById("<%= hfGrpASOTxnId.ClientID %>").value;
            var ComRecHdrId = document.getElementById("<%= hfComRecHdrId.ClientID %>").value;
            var RefRecId = document.getElementById("<%= hfRefRecId.ClientID %>").value;
            var PortOthrLnkId = document.getElementById("<%= hfPortOthrLnkId.ClientID %>").value;
            var EmpPayInfoId = document.getElementById("<%= hfEmpPayInfoId.ClientID %>").value;
            var ClntPayInfoId = document.getElementById("<%= hfClntPayInfoId.ClientID %>").value;
            var CommgrpId = document.getElementById("<%= hfCommgrpId.ClientID %>").value;
            var GrpComDocId = document.getElementById("<%= hfGrpComDocId.ClientID %>").value;
            var ReleaseNotId = document.getElementById("<%= hfReleaseNotId.ClientID %>").value;
            var PMRecId = document.getElementById("<%= hfPMRecId.ClientID %>").value;
            var PmInvRecId = document.getElementById("<%= hfPmInvRecId.ClientID %>").value;
            var BacMenId = document.getElementById("<%= hfBacMenId.ClientID %>").value;
            var PmARQueueTxnId = document.getElementById("<%= hfPmARQueueTxnId.ClientID %>").value;            
            var PmAdsPreAuthCallRespId = document.getElementById("<%= hfPmAdsPreAuthCallRespId.ClientID %>").value;
            var WfTaskTxnDtlId = document.getElementById("<%= hfWfTaskTxnDtlId.ClientID %>").value;
            var wfRespId = document.getElementById("<%= hfWfRespId.ClientID %>").value;
            var PmAdhocInvHdrId = document.getElementById("<%= hfPmAdhocInvHdrId.ClientID %>").value;
            var PmReprRecpId = document.getElementById("<%= hfPmReprRecpId.ClientID %>").value;
            var PmAdhRecId = document.getElementById("<%= hfPmAdhRecId.ClientID %>").value;
            var ACHAgrId = document.getElementById("<%= hfACHAgrID.ClientID %>").value;
            var CurrentPageIndex = $find("<%= rgAttachment.ClientID %>").get_masterTableView().get_currentPageIndex();
            var pageSize = $find("<%= rgAttachment.ClientID %>").get_masterTableView().get_pageSize();
            var AttachsortExpressions = $find("<%= rgAttachment.ClientID %>").get_masterTableView().get_sortExpressions();
            filterExpressions = $find("<%= rgAttachment.ClientID %>").get_masterTableView().get_filterExpressions();
            sortExpressionsAsSQL = AttachsortExpressions.toString();
            filterExpressionsAsSQL = filterExpressions.toString();

            wsBackStage.GetAttachment(CurrentPageIndex, pageSize, context, ShowHierarchy, grp_id, pln_id, pty_id, OutCorID, LetID, clm_hdr_id, RepLocId, TryID, GrpASOId, ComRecHdrId, RefRecId, PortOthrLnkId, EmpPayInfoId, ClntPayInfoId, CommgrpId, GrpComDocId, ReleaseNotId, PMRecId, PmInvRecId, BacMenId, PmARQueueTxnId, WfTaskTxnDtlId, wfRespId, PmAdsPreAuthCallRespId, PmAdhocInvHdrId, PmReprRecpId, PmAdhRecId, ACHAgrId, sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetAttachSuccess, GeAttachFailure);


            function GetAttachSuccess(result) {
                var rwAttachment = $find("<%= rwAttachment.ClientID %>");
                var rgAttachment = $find("<%= rwAttachment.ClientID %>" + "_C_rgAttachment").get_masterTableView();
                var lblGrpName = document.getElementById("<%= rwAttachment.ClientID %>" + "_C_lblGrpName");
                var lblPlanName = document.getElementById("<%= rwAttachment.ClientID %>" + "_C_lblPlanName");
                var lblPtyName = document.getElementById("<%= rwAttachment.ClientID %>" + "_C_lblPtyName");
                var lblProviderName = document.getElementById("<%= rwAttachment.ClientID %>" + "_C_lblProviderName");
                var lblBankName = document.getElementById("<%= rwAttachment.ClientID %>" + "_C_lblBankName");
                var lblPlnAttachmt = document.getElementById("<%= rwAttachment.ClientID %>" + "_C_lblPlnAttachmt");
                var lblPtyAttachmt = document.getElementById("<%= rwAttachment.ClientID %>" + "_C_lblPtyAttachmt");
                var lblGrpAttachmt = document.getElementById("<%= rwAttachment.ClientID %>" + "_C_lblGrpAttachmt");
                var lblProvider = document.getElementById("<%= rwAttachment.ClientID %>" + "_C_lblProvider");
                var lblBank = document.getElementById("<%= rwAttachment.ClientID %>" + "_C_lblBank");
                var trPlnAttchmt = document.getElementById("<%= trPlnAttchmt.ClientID %>");
                var trPtyAttchmt = document.getElementById("<%= trPtyAttchmt.ClientID %>");
                var trGrpAttchmt = document.getElementById("<%= trGrpAttchmt.ClientID %>");
                var trProvider = document.getElementById("<%= trProvider.ClientID %>");
                var trBank = document.getElementById("<%= trBank.ClientID %>");
                var rbEDIImage = $find("<%= rbEDIImage.ClientID %>");

                rgAttachment.set_dataSource(new Array());
                rgAttachment.dataBind();

                if (result[0].ErrMsg == "SUCCESS") {
                    rgAttachment.set_virtualItemCount(result[0].RowCount);
                    rgAttachment.set_dataSource(result);
                    rgAttachment.dataBind();

                    var AttWndTitle = document.getElementById("<%= hfAttWndTitle.ClientID %>").value;

                    if (AttWndTitle != undefined && AttWndTitle != "")
                        rwAttachment.set_title(AttWndTitle);
                    else
                        rwAttachment.set_title(result[0].window_title);

                    //Added Vijayalakshmi-EDIImage button show or not-12-Dec-2016
                    ediImageShow = result[0].EnableEDIButton;

                    if (result[0].EnableEDIButton == "Y") {
                        rbEDIImage.get_element().style.display = '';
                    }
                    else {
                        rbEDIImage.get_element().style.display = "none";
                    }

                    if (result[0].GroupName != null) {
                        trGrpAttchmt.style.display = "";
                        lblGrpName.innerHTML = result[0].GroupName
                    }
                    else {
                        trGrpAttchmt.style.display = "none";
                    }

                    if (result[0].PlanName != null) {
                        trPlnAttchmt.style.display = "";
                        lblPlanName.innerHTML = result[0].PlanName;
                    }
                    else {
                        trPlnAttchmt.style.display = "none";
                    }

                    if (result[0].PartyName != null) {
                        trPtyAttchmt.style.display = "";
                        lblPtyName.innerHTML = result[0].PartyName;
                    }
                    else {
                        trPtyAttchmt.style.display = "none";
                    }

                    if (result[0].ProviderName != null) {
                        trProvider.style.display = "";
                        lblProviderName.innerHTML = result[0].ProviderName;
                    }
                    else {
                        trProvider.style.display = "none";
                    }

                    if (result[0].BankName != null) {
                        trBank.style.display = "";
                        lblBankName.innerHTML = result[0].BankName;
                    }
                    else {
                        trBank.style.display = "none";
                    }

                    rgAttachment_GridCreated($find("<%= rgAttachment.ClientID %>"), '');
                    $find("<%= ralpAttachment.ClientID %>").hide("<%= rgAttachment.ClientID %>");
                }
                else if (result[0].ErrMsg == "NO RECORD") {
                    var AttWndTitle = document.getElementById("<%= hfAttWndTitle.ClientID %>").value;

                    if (AttWndTitle != undefined && AttWndTitle != "")
                        rwAttachment.set_title(AttWndTitle);
                    else
                        rwAttachment.set_title(result[0].window_title);
                    rgAttachment.set_virtualItemCount(0);

                    //Added Vijayalakshmi on 12-Dec-2016-EDIImage button show or not
                    ediImageShow = result[0].EnableEDIButton;

                    if (result[0].EnableEDIButton == "Y") {
                        rbEDIImage.get_element().style.display = '';
                    }
                    else {
                        rbEDIImage.get_element().style.display = "none";
                    }

                    if (result[0].GroupName != null) {
                        trGrpAttchmt.style.display = "";
                        lblGrpName.innerHTML = result[0].GroupName
                    }
                    else {
                        trGrpAttchmt.style.display = "none";
                    }

                    if (result[0].PlanName != null) {
                        trPlnAttchmt.style.display = "";
                        lblPlanName.innerHTML = result[0].PlanName;
                    }
                    else {
                        trPlnAttchmt.style.display = "none";
                    }

                    if (result[0].PartyName != null) {
                        trPtyAttchmt.style.display = "";
                        lblPtyName.innerHTML = result[0].PartyName;
                    }
                    else {
                        trPtyAttchmt.style.display = "none";
                    }

                    if (result[0].ProviderName != null) {
                        trProvider.style.display = "";
                        lblProviderName.innerHTML = result[0].ProviderName;
                    }
                    else {
                        trProvider.style.display = "none";
                    }

                    if (result[0].BankName != null) {
                        trBank.style.display = "";
                        lblBankName.innerHTML = result[0].BankName;
                    }
                    else {
                        trBank.style.display = "none";
                    }

                    rgAttachment_GridCreated($find("<%= rgAttachment.ClientID %>"), '');
                    $find("<%= ralpAttachment.ClientID %>").hide("<%= rgAttachment.ClientID %>");
                }
                else {
                    alert(result[0].ErrMsg);
                }
            }

            function GeAttachFailure(result) {
                alert(result.get_message());
            }
        }

        function BindEmptyAttachment() {
            var rgAttachment = $find("<%= rgAttachment.ClientID %>").get_masterTableView();
            rgAttachment.set_virtualItemCount(0);
            rgAttachment.set_dataSource(new Array());
            rgAttachment.dataBind();

            var scrollArea = $find("<%= rgAttachment.ClientID %>").GridDataDiv;
            scrollArea.style.height = "30px"
        }

        function ClearAttachFilter() {
            var grid = $find("<%= rgAttachment.ClientID %>");
            var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
            var AttachmentType = $telerik.findElement(filterRow[0], "AttachmentType");
            var context_type = $telerik.findElement(filterRow[0], "context_type");
            var Date_Created = $telerik.findElement(filterRow[0], "creation_date");
            var att_desc = $telerik.findElement(filterRow[0], "att_desc");
            var portal_view_flag = $telerik.findControl(filterRow[0], "rcbPortalFlag");
            var CreatedBy = $telerik.findElement(filterRow[0], "CreatedBy");
            var PortalUser = $telerik.findElement(filterRow[0], "PortalUser");

            grid.get_masterTableView().get_filterExpressions().clear();

            if (AttachmentType.value != "" || context_type.value != "" || Date_Created.value != "" || att_desc.value != "" || portal_view_flag.get_value() != "All" || CreatedBy.value != "" || PortalUser.value != "") {
                GetBindAttachments();
            }

            AttachmentType.value = "";
            context_type.value = "";
            Date_Created.value = "";
            att_desc.value = "";
            portal_view_flag.clearSelection();
            if (portal_view_flag.get_value() != "All") {
                portal_view_flag.findItemByText("All").select();
            }
            CreatedBy.value = "";
            PortalUser.value = "";
        }

        function rgAttachment_OnRowDataBound(sender, args) {
            var Context = document.getElementById("<%= hfCurrentContextAttchmtId.ClientID %>").value;
            var dataItems = sender.get_masterTableView().get_dataItems();
            var ContextCol = args.get_dataItem()["context_column"];
            var usr_mng_att = args.get_dataItem()["usr_mng_att"];

            if (dataItems.length >= 1) {
                dataItems[0].set_selected(true);
            }

            // Enfore_record_security  //            

            if ((ContextCol != Context) || (usr_mng_att == "N")) {

                args.get_item().findElement("EditButton").style.visibility = "none";
                args.get_item().findElement("DeleteColumn").style.visibility = "none";
            }
            if ((ContextCol == Context) && (usr_mng_att == "Y")) {
                if (document.getElementById("<%= hfShowAccumulator.ClientID %>").value == "SHOW_ACCUM") {

                    args.get_item().findElement("EditButton").style.visibility = "hidden";
                    args.get_item().findElement("DeleteColumn").style.visibility = "hidden";
                }
                else {

                    args.get_item().findElement("EditButton").style.visibility = "";
                    args.get_item().findElement("DeleteColumn").style.visibility = "";
                }
            }

            if ((ContextCol == Context) && (usr_mng_att == "Y") && (window.location.search.split("?")[1].split("=")[1] == "View")) {
                sender.get_masterTableView().getColumnByUniqueName("EditAttachCommandColumn").Display = false;
                sender.get_masterTableView().getColumnByUniqueName("AttachmtDeleteColumn").Display = false;
            }
            if ((ContextCol == Context) && (usr_mng_att == "Y") && (window.location.search.split("?")[1].split("=")[1] == "View")) {
                if (document.getElementById("<%= hfShowAccumulator.ClientID %>").value == "SHOW_CUST") {
                    sender.get_masterTableView().getColumnByUniqueName("EditAttachCommandColumn").Display = true;
                    sender.get_masterTableView().getColumnByUniqueName("AttachmtDeleteColumn").Display = true;
                }
            }

            // Enfore_record_security  //
        }

        //====Added Vijayalakshmi.R.S- Loading panel for View Attachment-Begin===//
        function ibViewAttachment_OnClientClick(sender, args) {
            $find("<%= ralpAttachment.ClientID %>").show("<%= tblAttachments.ClientID %>");
            var rgAttachment = $find("<%= rgAttachment.ClientID %>");
            var ItemIndex = sender.parentElement.parentElement.rowIndex - 1;
            rgAttachment.get_masterTableView().clearSelectedItems();
            rgAttachment.get_masterTableView().get_dataItems()[ItemIndex].set_selected(true);
            wsBackStage.GetAttachmentImage(rgAttachment.get_masterTableView().get_dataItems()[ItemIndex].getDataKeyValue("att_id"), RunAttachmentViewSuccess, RunAttachmentViewFailure);
            //            document.getElementById("<%= hfViewAttId.ClientID %>").value = att_id;
            //            document.getElementById("<%= btnViewAttach.ClientID %>").click();
            return false;
        }

        function RunAttachmentViewSuccess(retval) {
            if (retval.split("|")[0] == "SUCCESS") {
                document.getElementById("<%= hfViewAttId.ClientID %>").value = retval.split("|")[1];
                document.getElementById("<%=btnViewAttach.ClientID %>").click();
            }
            else {
                alert(retval.split("|")[0]);
            }
            $find("<%= ralpAttachment.ClientID %>").hide("<%= tblAttachments.ClientID %>");
        }

        function RunAttachmentViewFailure(retval) {
            $find("<%= ralpAttachment.ClientID %>").hide("<%= tblAttachments.ClientID %>");
            alert(retval.get_message());
        }

        function rbEDIImage_OnClientClicking(sender, args) {
            //            document.getElementById("<%= btnEDI.ClientID %>").click();
            //            args.set_cancel(true);
            $find("<%= ralpAttachment.ClientID %>").show("<%= tblAttachments.ClientID %>");
            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                wsBackStage.GetAttachmentEDIImage(document.getElementById("<%= hfClmHdrId.ClientID %>").value,"trdx", GetAttachmentEDIImageSuccess, GetAttachmentEDIImageFailure);
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetAttachmentEDIImage(document.getElementById("<%= hfClmHdrId.ClientID %>").value,"rdf", GetAttachmentEDIImageSuccess, GetAttachmentEDIImageFailure);                             
                            }
                        }
                    }
            }
              //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                               wsBackStage.GetAttachmentEDIImage(document.getElementById("<%= hfClmHdrId.ClientID %>").value,"rdf", GetAttachmentEDIImageSuccess, GetAttachmentEDIImageFailure);
                            }
                            else {
                              wsBackStage.GetAttachmentEDIImage(document.getElementById("<%= hfClmHdrId.ClientID %>").value,"trdx", GetAttachmentEDIImageSuccess, GetAttachmentEDIImageFailure);
                            }
                        }
            return false;
        }

        function GetAttachmentEDIImageSuccess(retval) {
            if (retval.split("|")[0] == "SUCCESS") {
                document.getElementById("<%= hfFileName.ClientID %>").value = retval.split("|")[1];
                document.getElementById("<%=btnEDI.ClientID %>").click();
            }
            else {
                alert(retval.split("|")[0]);
            }
            $find("<%= ralpAttachment.ClientID %>").hide("<%= tblAttachments.ClientID %>");
        }

        function GetAttachmentEDIImageFailure(retval) {
            $find("<%= ralpAttachment.ClientID %>").hide("<%= tblAttachments.ClientID %>");
            alert(retval.get_message());
        }

        //====Added Vijayalakshmi.R.S- Loading panel for View Attachment-End===//

        function rcbAttType_OnClientItemsRequesting(sender, args) {
            args.get_context()["matchStr"] = sender.get_text();
        }

        function rcbAttType_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                    var item = sender.findItemByValue(sender.get_items().getItem(0).get_value());
                    if (item != null) {
                    }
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
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                            sender.get_items().clear();
                            sender.hideDropDown();
                            return false;
                        }
                    }
                }
            }
        }

        function rbAttachSave_OnClientClicking(sender, args) {
            ValidatorEnable(document.getElementById("<%= rfvatttype.ClientId %>"), true);
            ValidatorEnable(document.getElementById("<%= rfvattdesc.ClientId %>"), true);
            document.getElementById("<%= trFileNameDummy.ClientID %>").style.display = "";
            if (AttachMode == "INSERT") {

                if (!Page_ClientValidate("ValidateAttchmt")) {
                    args.set_cancel(true);
                    return false;
                }
            }
            else if (AttachMode == "UPDATE") {
                var rgAttachment = $find("<%= rgAttachment.ClientID %>").get_masterTableView();
                var Att_Id = rgAttachment.get_selectedItems()[0].getDataKeyValue("att_id");
                var Att_typ_Id = $find("<%= rwAttachment.ClientID %>" + "_C_rcbAttType").get_value();
                var portal_view_flag = document.getElementById("<%= rwAttachment.ClientID %>" + "_C_chkEditPortalViewFlag").checked;
                var description = $find("<%= rwAttachment.ClientID %>" + "_C_rtbAttDesc").get_value();
                document.getElementById("<%= trFileNameDummy.ClientID %>").style.display = "none";

                if (portal_view_flag == true) {
                    portal_view_flag = "Y"
                }
                else {
                    portal_view_flag = "N"
                }
                //Added Vijayalakshmi.R.S-while updating record restrict postback for save button
                if (Att_typ_Id != "" && description != "") {
                    wsBackStage.UpdateAttachment(Att_Id, Att_typ_Id, description.toUpperCase(), portal_view_flag, UpdateSuccess, UpdateFailure)
                }
                args.set_cancel(true);

                function UpdateSuccess(result) { 
                    if (result == "SUCCESS") {
                        document.getElementById("<%= tblAttachmtDetails.ClientID %>").style.display = "none";
                        document.getElementById("<%= tblAttachmtDtl.ClientID %>").style.display = "";
                        rgAttachment_GridCreated($find("<%= rgAttachment.ClientID %>"), '');
                        GetBindAttachments();
                        AttachMode = "";
                    }
                    else {
                        alert(result);
                        args.set_cancel(true);
                    }
                }

                function UpdateFailure(result) {
                    alert(result.get_message());
                    args.set_cancel(true);
                }
            }
        }
        //Created by siddharth.R   - (05-23-2016) - BEGIN


        //Added by Karthick
        function rbAttachSave_OnClientLoad(sender, args) {
            if (window.location.pathname.split("/")[3] == "Enrollment.aspx") {
                if (document.getElementById("<%= hfBind.ClientID %>").value == "YES") {
                    document.getElementById("<%= tblAttachmtDtl.ClientID %>").style.display = "";
                    if ($find("<%= rgAttachment.ClientID %>") != null) {
                        GetBindAttachments();
                    }

                }
            }
        }

        //Added by Vijayalakshmi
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
<div id="divAttachmt" runat="server" class="AttchmtrestrictionZone">
    <table id="tblAtt" runat="server" cellpadding="0" cellspacing="0" width="100%">
        <tr>
            <td>
                <table id="tblAttach" runat="server" cellpadding="0" cellspacing="0" width="100%">
                    <tr>
                        <td>
                            <asp:HiddenField ID="hfCurrentContextAttchmtId" runat="server" />
                            <asp:HiddenField ID="hfGrpId" runat="server" />
                            <asp:HiddenField ID="hfPlnId" runat="server" />
                            <asp:HiddenField ID="hfPtyId" runat="server" />
                            <asp:HiddenField ID="hfOutCorId" runat="server" />
                            <asp:HiddenField ID="hfLetId" runat="server" />
                            <asp:HiddenField ID="hfClmHdrId" runat="server" />
                            <asp:HiddenField ID="hfReplocid" runat="server" />
                            <asp:HiddenField ID="hfTryId" runat="server" />
                            <asp:HiddenField ID="hfGrpASOTxnId" runat="server" />
                            <asp:HiddenField ID="hfComRecHdrId" runat="server" />
                            <asp:HiddenField ID="hfRefRecId" runat="server" />
                            <asp:HiddenField ID="hfPortOthrLnkId" runat="server" />
                            <asp:HiddenField ID="hfEmpPayInfoId" runat="server" />
                            <asp:HiddenField ID="hfClntPayInfoId" runat="server" />
                            <asp:HiddenField ID="hfCommgrpId" runat="server" />
                            <asp:HiddenField ID="hfGrpComDocId" runat="server" />
                            <asp:HiddenField ID="hfReleaseNotId" runat="server" />
                            <asp:HiddenField ID="hfPMRecId" runat="server" />                           
                            <asp:HiddenField ID="hfPmInvRecId" runat="server" />
                            <asp:HiddenField ID="hfBacMenId" runat="server" />
                            <asp:HiddenField ID="hfShowHierarchy" runat="server" />
                            <asp:HiddenField ID="hfPmARQueueTxnId" runat="server" />
                            <asp:HiddenField ID="hfFileName" runat="server" />
                            <asp:HiddenField ID="hfWfTaskTxnDtlId" runat="server" />
                            <asp:HiddenField ID="hfWfRespId" runat="server" />                            
                            <asp:HiddenField ID="hfPmAdsPreAuthCallRespId" runat="server" />
                            <asp:HiddenField ID="hfPreAuthViewAttach" runat="server" />
                            <asp:HiddenField ID="hfPmAdhocInvHdrId" runat="server" />
                            <asp:HiddenField ID="hfPmReprRecpId" runat="server" />
                            <asp:HiddenField ID="hfPmAdhRecId" runat="server" />
                            <asp:HiddenField ID="hfACHAgrID" runat="server" />
                            <telerik:RadWindow ID="rwAttachment" EnableShadow="true" Behaviors="Close, Move"
                                OnClientBeforeClose="rwAttachment_OnClientBeforeClose" OnClientClose="rwAttachment_OnClientClose"
                                Title="Attachments" Modal="true" Opacity="100" VisibleStatusbar="false" EnableViewState="false"
                                DestroyOnClose="true" KeepInScreenBounds="true" Width="970px" runat="server"
                                OnClientShow="rwAttachment_OnClientShow">
                                <Shortcuts>
                                    <telerik:WindowShortcut CommandName="Close" Shortcut="Esc" />
                                </Shortcuts>
                                <ContentTemplate>
                                    <table id="tblAttachments" runat="server" cellpadding="0" cellspacing="0" width="100%"
                                        style="table-layout: fixed">
                                        <tr>
                                            <td>
                                                <table id="tblAttachmtHdr" runat="server" cellpadding="0" cellspacing="0" width="100%">
                                                    <tr id="trGrpAttchmt" runat="server">
                                                        <td style="padding-top: 5px; padding-left: 20px">
                                                            <asp:Label ID="lblGrpAttachmt" runat="server" Text="Group:"></asp:Label>&nbsp;
                                                            <asp:Label ID="lblGrpName" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                    <tr id="trPlnAttchmt" runat="server">
                                                        <td style="padding-top: 5px; padding-left: 30px">
                                                            <asp:Label ID="lblPlnAttachmt" runat="server" Text="Plan:"></asp:Label>
                                                            &nbsp;<asp:Label ID="lblPlanName" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                    <tr id="trPtyAttchmt" runat="server">
                                                        <td style="padding-top: 5px; padding-left: 23px">
                                                            <asp:Label ID="lblPtyAttachmt" runat="server" Text="Party:"></asp:Label>&nbsp;
                                                            <asp:Label ID="lblPtyName" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                     <tr id="trProvider" runat="server">
                                                        <td style="padding-top: 5px; padding-left: 23px">
                                                            <asp:Label ID="lblProvider" runat="server" Text="Provider:"></asp:Label>&nbsp;
                                                            <asp:Label ID="lblProviderName" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                    <tr id="trBank" runat="server">
                                                        <td style="padding-top: 5px; padding-left: 23px">
                                                            <asp:Label ID="lblBank" runat="server" Text="Bank:"></asp:Label>&nbsp;
                                                            <asp:Label ID="lblBankName" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table id="tblAttachmtDtl" runat="server" cellpadding="0" cellspacing="0" width="100%"
                                                    style="padding-top: 3px">
                                                    <tr>
                                                        <td style="padding-top: 5px; padding-left: 5px; padding-right: 5px">
                                                            <table id="tblAttachmt" runat="server" cellpadding="0" cellspacing="0" style="table-layout: fixed">
                                                                <tr>
                                                                    <td align="center">
                                                                        <telerik:RadGrid ID="rgAttachment" runat="server" Width="915px" AutoGenerateColumns="false"
                                                                            PagerStyle-Visible="true" PagerStyle-AlwaysVisible="true" AllowPaging="true" 
                                                                            AllowFilteringByColumn="true" GridLines="None" AllowSorting="true" PageSize="10">
                                                                            <ValidationSettings CommandsToValidate="PerformInsert,Update" ValidationGroup="ValidateAttchmt"
                                                                                EnableModelValidation="true" />
                                                                            <GroupingSettings CaseSensitive="false" />
                                                                            <ClientSettings>
                                                                                <Selecting AllowRowSelect="true" />
                                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                                <ClientEvents OnGridCreated="rgAttachment_GridCreated" OnCommand="rgAttachment_OnCommand"
                                                                                    OnRowDataBound="rgAttachment_OnRowDataBound" OnRowSelected="rgAttachment_OnRowSelected" />
                                                                            </ClientSettings>
                                                                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" EditMode="EditForms"
                                                                                AllowMultiColumnSorting="true" Width="100%" DataKeyNames="att_id,att_typ_id"
                                                                                ClientDataKeyNames="att_id,att_Typ_id,AttachmentHistory,att_desc,attachment_type,portal_view_flag,description,context_column,usr_mng_att,att_typ_desc">
                                                                                <CommandItemSettings ShowAddNewRecordButton="true" AddNewRecordText="Add Attachment" />
                                                                                <CommandItemTemplate>
                                                                                    <table id="tblAttachCmItmTmplte" runat="server" width="100%">
                                                                                        <tr>
                                                                                            <td style="width: 1%">
                                                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                                    ToolTip="Add Attachment" CommandName="InitInsert" OnClientClick="return AddNewRecordButton_OnClientClick(this); " />
                                                                                            </td>
                                                                                            <td style="white-space: nowrap; width: 5%;">
                                                                                                <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Attachment" ForeColor="White"
                                                                                                    CommandName="InitInsert" OnClientClick="return AddNewRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" width="80%">
                                                                                                <asp:LinkButton ID="lnkAttClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                                    OnClientClick="return lnkAttachFilter_OnClientClick(this);" Visible="false">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 80%;">
                                                                                                <asp:LinkButton ID="lnkAttachClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                                    OnClientClick="return lnkAttachClearFilter_OnClientClick(this);"> 
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="width: 80%; white-space: nowrap;">
                                                                                                <asp:LinkButton ID="lnkAttachFltr" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                                                    OnClientClick="return lnkAttachFilter_OnClientClick(this);"> 
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </CommandItemTemplate>
                                                                                <Columns>
                                                                                    <telerik:GridBoundColumn DataField="attachment_type" HeaderText="Type" ItemStyle-VerticalAlign="Top"
                                                                                        UniqueName="AttachmentType" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                                                        SortExpression="attachment_type" ItemStyle-Width="90px" HeaderStyle-Width="90px"
                                                                                        FilterControlAltText="Filter attachment_type column" HeaderStyle-Wrap="false"
                                                                                        ItemStyle-HorizontalAlign="Left" FilterControlWidth="50px" HeaderStyle-VerticalAlign="Top"
                                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true">
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="context_type" HeaderText="Context" ItemStyle-Wrap="false"
                                                                                        CurrentFilterFunction="StartsWith" SortExpression="context_type" HeaderStyle-Wrap="false"
                                                                                        HeaderStyle-VerticalAlign="Top" ItemStyle-Width="90px" HeaderStyle-Width="90px"
                                                                                        UniqueName="context_type" AutoPostBackOnFilter="true" FilterControlWidth="50px"
                                                                                        FilterControlAltText="Filter context_type column" ItemStyle-VerticalAlign="Top"
                                                                                        HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true">
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="creation_date" HeaderText="Date" ItemStyle-Wrap="true"
                                                                                        HeaderStyle-Wrap="false" SortExpression="creation_date" HeaderStyle-Width="100px"
                                                                                        FilterControlWidth="65px" AutoPostBackOnFilter="true" ItemStyle-Width="100px"
                                                                                        UniqueName="creation_date" ItemStyle-VerticalAlign="Top" CurrentFilterFunction="EqualTo"
                                                                                        HeaderStyle-Font-Bold="true" HeaderStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center"
                                                                                        ItemStyle-HorizontalAlign="Center">
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditAttachCommandColumn"
                                                                                        InsertText="Save" UpdateText="Update" HeaderStyle-Wrap="false" HeaderStyle-VerticalAlign="Top"
                                                                                        HeaderStyle-Width="20px">
                                                                                        <ItemStyle Wrap="false" VerticalAlign="Top" Width="20px" HorizontalAlign="Center" />
                                                                                    </telerik:GridEditCommandColumn>
                                                                                    <telerik:GridBoundColumn DataField="att_desc" HeaderText="Description" ItemStyle-Wrap="false"
                                                                                        FilterControlAltText="Filter att_desc column" HeaderStyle-Wrap="false" SortExpression="att_desc"
                                                                                        UniqueName="att_desc" ItemStyle-Width="190px" HeaderStyle-Width="190px" AllowFiltering="true"
                                                                                        FilterControlWidth="150px" ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top"
                                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderStyle-HorizontalAlign="Center"
                                                                                        ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true">
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridTemplateColumn UniqueName="ViewAttach" HeaderStyle-HorizontalAlign="Center"
                                                                                        HeaderStyle-VerticalAlign="Top" HeaderStyle-Wrap="false" HeaderStyle-Font-Bold="true"
                                                                                        AllowFiltering="false" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="center"
                                                                                        ItemStyle-VerticalAlign="Top" ItemStyle-Width="30px" ItemStyle-Wrap="false">
                                                                                        <ItemTemplate>
                                                                                            <asp:ImageButton ID="ibViewAttachment" runat="server" ToolTip="View" ImageUrl="~/Picture/ViewIcon.png"
                                                                                                Width="18px" Height="18px" OnClientClick="return ibViewAttachment_OnClientClick(this);" />
                                                                                        </ItemTemplate>
                                                                                    </telerik:GridTemplateColumn>
                                                                                    <telerik:GridCheckBoxColumn DataField="portal_view_flag" HeaderText="Portal?" SortExpression="portal_view_flag"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderStyle-Width="50px"
                                                                                        FilterControlWidth="40px" UniqueName="portal_view_flag">
                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                        <FilterTemplate>
                                                                                            <telerik:RadComboBox ID="rcbPortalFlag" runat="server" Width="40px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("portal_view_flag").CurrentFilterValue %>'
                                                                                                OnClientSelectedIndexChanged="rcbPortalFlag_OnClientSelectedIndexChanged">
                                                                                                <Items>
                                                                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                                                </Items>
                                                                                            </telerik:RadComboBox>
                                                                                            <telerik:RadScriptBlock ID="rsbGFFlag" runat="server">
                                                                                                <script type="text/javascript">

                                                                                                    function rcbPortalFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                                        if (args.get_item().get_value() == "All")
                                                                                                            tableView.filter("portal_view_flag", args.get_item().get_value(), "NoFilter");
                                                                                                        else
                                                                                                            tableView.filter("portal_view_flag", args.get_item().get_value(), "EqualTo");
                                                                                                    }

                                                                                                </script>
                                                                                            </telerik:RadScriptBlock>
                                                                                        </FilterTemplate>
                                                                                    </telerik:GridCheckBoxColumn>
                                                                                    <telerik:GridBoundColumn DataField="created_by" HeaderText="Created By" ItemStyle-Wrap="false"
                                                                                        SortExpression="created_by" ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top"
                                                                                        FilterControlWidth="55px" UniqueName="CreatedBy" AutoPostBackOnFilter="true"
                                                                                        CurrentFilterFunction="StartsWith" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left"
                                                                                        HeaderStyle-Font-Bold="true" ItemStyle-Width="90px" HeaderStyle-Width="90px">
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="portal_user" HeaderText="Portal User" ItemStyle-Wrap="false"
                                                                                        AutoPostBackOnFilter="true" SortExpression="portal_user" ItemStyle-VerticalAlign="Top"
                                                                                        FilterControlWidth="65px" UniqueName="PortalUser" HeaderStyle-VerticalAlign="Top"
                                                                                        CurrentFilterFunction="StartsWith" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left"
                                                                                        HeaderStyle-Font-Bold="true" ItemStyle-Width="90px" HeaderStyle-Width="90px">
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridButtonColumn Text="Delete" CommandName="Delete" ButtonType="ImageButton"
                                                                                        ConfirmTextFields="att_desc" HeaderStyle-Wrap="false" UniqueName="AttachmtDeleteColumn">
                                                                                        <HeaderStyle Width="20px"></HeaderStyle>
                                                                                        <ItemStyle Width="20px" HorizontalAlign="Center" VerticalAlign="Top"></ItemStyle>
                                                                                    </telerik:GridButtonColumn>
                                                                                </Columns>
                                                                            </MasterTableView>
                                                                        </telerik:RadGrid>
                                                                        <asp:HiddenField ID="hfAttWndTitle" runat="server" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td align="center" style="padding-top: 4px;">
                                                <telerik:RadButton ID="rbAttachHstry" runat="server" Text="History" OnClientClicked="rbAttachHstry_OnClientClicked"
                                                    AutoPostBack="false" Style="display: none">
                                                </telerik:RadButton>
                                                <telerik:RadButton ID="rbEDIImage" runat="server" Text="EDI Image" AutoPostBack="false"
                                                    OnClientClicking="rbEDIImage_OnClientClicking" Style="display: none">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td align="center">
                                                <asp:Label ID="lblErrMsg" runat="server" Text="" SkinID="clserror"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                    <table id="tblAttachmtDetails" runat="server" style="padding-top: 2px; width: 680px; display: none; vertical-align: top; font-family: Segoe UI; font-size: 9pt">
                                        <tr>
                                            <td valign="middle" style="padding-left: 0px;">
                                                <table width="680px" style="vertical-align: top; font-family: Segoe UI; font-size: 9pt">
                                                    <tr>
                                                        <td valign="middle" style="padding-top: 2px; padding-left: 3px;">
                                                            <asp:Label ID="lblAttType" runat="server" Text="Type"></asp:Label>
                                                        </td>
                                                        <td valign="middle" style="padding-top: 2px;">
                                                            <telerik:RadComboBox ID="rcbAttType" runat="server" Width="200px" HighlightTemplatedItems="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                AutoPostBack="false" ChangeTextOnKeyBoardNavigation="true" TabIndex="501" Filter="StartsWith"
                                                                MarkFirstMatch="true" EnableLoadOnDemand="true" OnClientTextChange="rcbAttType_OnClientTextChange" OnClientDropDownClosed="rcbAttType_OnClientDropDownClosing"
                                                                OnClientItemsRequested="rcbAttType_OnClientItemsRequested" OnClientItemsRequesting="rcbAttType_OnClientItemsRequesting"
                                                                OnClientSelectedIndexChanged="rcbAttType_OnClientSelectedIndexChanged" DropDownWidth="550px"
                                                                DataTextField="att_typ_code" DataValueField="att_typ_id" OnClientKeyPressing="rcbAttType_OnClientKeyPressing"
                                                                EmptyMessage="Select">
                                                                <HeaderTemplate>
                                                                    <table width="450px">
                                                                        <tr>
                                                                            <td align="left" style="width: 100px;">
                                                                                <asp:Label ID="lblAttTypeCodeHdr" runat="server" Text="Code"></asp:Label>
                                                                            </td>
                                                                            <td align="left" style="width: 350px;">
                                                                                <asp:Label ID="lblAttTypeDescHdr" runat="server" Text="Description">
                                                                                </asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ClientItemTemplate>
                                                                    <table width="425px">
                                                                        <tr>
                                                                            <td align="left" style="width: 100px;">
                                                                                #= Text #
                                                                            </td>
                                                                            <td align="left" style="width: 325px;">
                                                                               #= Attributes.description #
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ClientItemTemplate>
                                                                <WebServiceSettings Method="GetAttachmentType" Path="~/wsBackStage.asmx">
                                                                </WebServiceSettings>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblAttImpCode" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                            <telerik:RadTextBox ID="rtbAttTypeDesc" runat="server" Width="350px" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                TabIndex="502">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td valign="top"></td>
                                                        <td valign="top">
                                                            <asp:RequiredFieldValidator ID="rfvAttType" runat="server" ControlToValidate="rcbAttType"
                                                                ForeColor="Red" ValidationGroup="ValidateAttchmt" ErrorMessage="Please select Attachment Type"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td valign="middle" style="padding-left: 2px">
                                                            <asp:Label ID="lblDesc" runat="server" Text="Desc"></asp:Label>
                                                        </td>
                                                        <td> 
                                                            <telerik:RadTextBox ID="rtbAttDesc" runat="server" MaxLength="60" TabIndex="503" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                Width="420px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblAttImpDes" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td valign="top"></td>
                                                        <td valign="top">
                                                            <asp:RequiredFieldValidator ID="rfvAttDesc" runat="server" EnableClientScript="true"
                                                                ControlToValidate="rtbAttDesc" ForeColor="Red" ValidationGroup="ValidateAttchmt"
                                                                ErrorMessage="Please enter Description" Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </td>
                                                    </tr>
                                                    <tr id="trPortal">
                                                        <td valign="middle" style="padding-left: 2px">
                                                            <asp:Label ID="lblPortal" runat="server" Text="Portal" onkeydown="PreventBackSpaceTemp(this, event);"></asp:Label>
                                                        </td>
                                                        <td>
                                                            <asp:CheckBox ID="chkEditPortalViewFlag" runat="server" TabIndex="504" />
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td valign="top"></td>
                                                        <td valign="top"></td>
                                                    </tr>
                                                    <tr id="trFileName" runat="server">
                                                        <td valign="middle" style="padding-left: 3px">
                                                            <asp:Label ID="lblFileName" runat="server" Text="Filename"></asp:Label>
                                                        </td>
                                                        <td>
                                                            <telerik:RadAsyncUpload ID="ruAttachment" runat="server" OnClientFileUploadFailed="ruAttachment_OnClientFileUploadFailed" onkeydown="PreventBackSpaceTemp(this, event);" OnClientKeyPressing="rcbAttType_OnClientKeyPressing" 
                                                                OnClientFileUploaded="ruAttachment_OnClientFileUploaded" OnClientFileUploadRemoved="ruAttachment_OnClientFileUploadRemoved" TabIndex="505" MaxFileInputsCount="1">
                                                            </telerik:RadAsyncUpload>
                                                        </td>
                                                    </tr>
                                                    <tr id="trFileNameDummy" runat="server" style="display: none">
                                                        <td valign="top"></td>
                                                        <td valign="top">
                                                            <asp:CustomValidator ID="cvAttachment" runat="server" ClientValidationFunction="validateRadUpload"
                                                                Display="Dynamic" ErrorMessage="Please upload the Attachment" ValidateEmptyText="true"
                                                                ForeColor="Red" ValidationGroup="ValidateAttchmt">
                                                            </asp:CustomValidator>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td align="center" style="padding-top: 5px; padding-left: 0px" colspan="2">
                                                            <telerik:RadButton ID="rbAttachSave" runat="server" AutoPostBack="true" ValidationGroup="ValidateAttchmt"
                                                                TabIndex="506" Width="80px" Text="Save" OnClientClicking="rbAttachSave_OnClientClicking"
                                                                OnClientLoad="rbAttachSave_OnClientLoad">
                                                            </telerik:RadButton>
                                                            <telerik:RadButton ID="rbAttachCancel" runat="server" Width="80px" AutoPostBack="false"
                                                                TabIndex="507" Text="Cancel" OnClientClicked="rbAttachCancel_OnClientClicked">
                                                            </telerik:RadButton>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                                <asp:HiddenField ID="hfBind" runat="server" />
                                                <asp:HiddenField ID="hfShowAccumulator" runat="server" />
                                            </td>
                                        </tr>
                                    </table>
                                    <asp:Button ID="btnViewAttach" runat="server" Style="display: none" />
                                </ContentTemplate>
                            </telerik:RadWindow>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <uc:ucImageHistory ID="ucImageHistory" runat="server" />
            </td>
        </tr>
        <tr>
            <td>
                <asp:HiddenField ID="hfViewAttId" runat="server"></asp:HiddenField>
                <asp:Button ID="btnEDI" runat="server" Style="display: none" />
                 <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
            </td>
        </tr>
    </table>
</div>
<telerik:RadAjaxLoadingPanel ID="ralpAttachment" runat="server">
</telerik:RadAjaxLoadingPanel>
