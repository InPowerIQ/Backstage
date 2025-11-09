<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPreAuthCueCard.ascx.vb"
    Inherits="Tools_ucPreAuthCueCard" %>
<telerik:RadAjaxLoadingPanel ID="ralpCueCard" runat="server">
</telerik:RadAjaxLoadingPanel>
<%@ Register Src="~/Tools/ucResponse.ascx" TagName="ucResponse" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<style>
    .RadInput textarea.riTextBox {
        height: 10px;
    }
</style>
<script type="text/javascript">
    var prePreAuthFlag = "N";
    var clickEditMode = "";
    var alertFlag = "YES";
    var PreAuthcoverSheetFlag = "";
    var GrpLogoFilename = "";
    var AttachDocXML = "";
    function ucPreAuthCueCard(adspreautquetxnid, priinsid, injuryid, policynumber, pminscarid, stuid, adsPreAuthId, GrpID, status) {
        document.getElementById("<%= hfStatus.ClientID%>").value = status;
        document.getElementById("<%= hfPolicynumber.ClientID%>").value = policynumber;
        document.getElementById("<%= hfPmInsCarId.ClientID%>").value = pminscarid;
        document.getElementById("<%= hfStuId.ClientID%>").value = stuid;
        document.getElementById("<%= hfAdsPreAutQueTxnId.ClientID %>").value = adspreautquetxnid;
        document.getElementById("<%= hfInjuryId.ClientID %>").value = injuryid;
        document.getElementById("<%= hfAdsPreAuthId.ClientID %>").value = adsPreAuthId;
        document.getElementById("<%= hfGrpId.ClientID %>").value = GrpID;
        document.getElementById("<%= ucResponse.ClientID %>" + "_hfMedRecInjuryID").value = injuryid; 
        document.getElementById("<%= ucResponse.ClientID %>" + "_hfProviderGrp").value = GrpID; 
        document.getElementById("<%= ucResponse.ClientID %>" + "_hfStuId").value = stuid;
        document.getElementById("<%= ucResponse.ClientID %>" + "_hfStuInsInfoID").value = priinsid;

        $find("<%= ralpCueCard.ClientID %>").show("<%= tblPreAuthCue.ClientID %>");
        if (status == "New") {
            document.getElementById("<%= imgVwRespHist.ClientID%>").style.display = "none";
            document.getElementById("<%= tdrcbInjuryId.ClientID%>").style.display = "";
            $find("<%= rcbInjuryId.ClientID%>").requestItems();
            document.getElementById("<%= tdlblCarrier.ClientID %>").style.display = "none";
            document.getElementById("<%= tdComboCarrier.ClientID %>").style.display = "";
            document.getElementById("<%= tdSelectPreAuth.ClientID%>").style.display = "none";
            document.getElementById("<%= trResponseInfo.ClientID%>").style.display = "none";
            document.getElementById("<%= tdchkPreAuthInjury.ClientID%>").style.display = "none";
            document.getElementById("<%= tdchkPreAuthPayer.ClientID%>").style.display = "none";
            document.getElementById("<%= btnCopyDXandCPT.ClientID%>").style.display = "";
            document.getElementById("<%= rbSave.ClientID%>").style.display = "";
            document.getElementById("<%= rbClear.ClientID%>").style.display = "";
            document.getElementById("<%= rbDelete.ClientID%>").style.display = "none";
            document.getElementById("<%= tdDOIDisp.ClientID%>").style.paddingTop = "3px";
            document.getElementById("<%= tdDxDisp.ClientID%>").style.paddingTop = "3px";
            document.getElementById("<%= tdCPTDisp.ClientID%>").style.paddingTop = "3px";
            rbClear_OnClientClicked();
        }
        else if (status == "Queue") {
            document.getElementById("<%= lblInjID.ClientID%>").style.display = "none";
            document.getElementById("<%= tdrcbInjuryId.ClientID%>").style.display = "none";
            document.getElementById("<%= tdrcbInjuryId.ClientID%>").style.display = "none";
            document.getElementById("<%= tdComboCarrier.ClientID%>").style.display = "none";            
            document.getElementById("<%= lnkInjuryDetails.ClientID%>").style.display = "none";
            document.getElementById("<%= rbDelete.ClientID%>").style.display = "none";
            document.getElementById("<%= imgVwRespHist.ClientID%>").style.display = "none";
            wsPreAuthQueue.getInfo(adspreautquetxnid, stuid, getInfoSuccess, getInfoFailure);
        }

        if (status == "Edit") {
            document.getElementById("<%= imgVwRespHist.ClientID%>").style.display = "";
            document.getElementById("<%= rbDelete.ClientID%>").style.display = "";
            document.getElementById("<%= tdrcbInjuryId.ClientID%>").style.display = "";
             $find("<%= rcbInjuryId.ClientID%>").requestItems();
            document.getElementById("<%= tdlblCarrier.ClientID %>").style.display = "";
            document.getElementById("<%= tdComboCarrier.ClientID %>").style.display = "none";
            document.getElementById("<%= tdSelectPreAuth.ClientID%>").style.display = "none";

            $find("<%= rdpEffDate.ClientID %>")._dateInput._textBoxElement.readOnly = true;
            $find("<%= rdpEffDate.ClientID %>")._dateInput.Owner._popupButton.style.display = "none";

            document.getElementById("<%= trResponseInfo.ClientID%>").style.display = "none";
            document.getElementById("<%= tdchkPreAuthInjury.ClientID%>").style.display = "none";
            document.getElementById("<%= tdchkPreAuthPayer.ClientID%>").style.display = "none";   

            document.getElementById("<%= tdDOIDisp.ClientID%>").style.paddingTop = "3px";
            document.getElementById("<%= tdDxDisp.ClientID%>").style.paddingTop = "3px";
        document.getElementById("<%= tdCPTDisp.ClientID%>").style.paddingTop = "3px";
           }
        
         document.getElementById("<%= ucResponse.ClientID %>" + "_hfAdsPreAutQueTxnId").value = adspreautquetxnid;
        $find("<%= ucResponse.ClientID %>" + "_rbPreviewMR").set_visible(false);

        if (priinsid != "" || priinsid != null) {
            document.getElementById("<%= hfStuInsInfoId.ClientID %>").value = priinsid;
        }
        wsPreAuthQueue.GetAttachmentID(document.getElementById("<%= hfStuInsInfoId.ClientID %>").value, GetAttachmentIDSuccess, GetAttachmentIDFailure);        
        $find("<%= rwPreAuthCue.ClientID %>").show();
        $find("<%= rwPreAuthCue.ClientID %>").set_height(document.getElementById("<%= tblPreAuthCue.ClientID %>").clientHeight + 120 + "px");
    }
   
    // Manage Pre Authorization - Start
    function MngStuCarInfoDtlsSuccess(detailRecord) {
        if (detailRecord.length != 0) {
            if (detailRecord[0]._pre_auth_phone == null) {
                $find("<%= rtbPreAuthPh.ClientID %>").set_value("");
            }
            else {
                $find("<%= rtbPreAuthPh.ClientID %>").set_value(detailRecord[0]._pre_auth_phone);
            }

            if (detailRecord[0]._carrier_name == null) {
                document.getElementById("<%= lblCarNameDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblCarNameDisp.ClientID %>").innerHTML = detailRecord[0]._carrier_name;
            }

            if (detailRecord[0]._policyNum == null) {
                document.getElementById("<%= lblPolicyNumDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblPolicyNumDisp.ClientID %>").innerHTML = detailRecord[0]._policyNum;
            }

            if (detailRecord[0]._GNAME == null) {
                document.getElementById("<%= lblSclNameDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblSclNameDisp.ClientID %>").innerHTML = detailRecord[0]._GNAME;
            }

            if (detailRecord[0]._GNPI == null) {
                document.getElementById("<%= lblNPIdisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblNPIdisp.ClientID %>").innerHTML = detailRecord[0]._GNPI;
            }

            if (detailRecord[0]._provider_name_npi == null) {
                document.getElementById("<%= lblProvNameDisp.ClientID %>").innerHTML = "Super/Elig Default Provider Missing";
                document.getElementById("<%= lblProvNameDisp.ClientID %>").style.color = "red";
                document.getElementById("<%= lblProvNPIDisp.ClientID %>").innerHTML = "";
            }
            else {
                if (detailRecord[0]._provider_name_npi.split("|")[0] != null || detailRecord[0]._provider_name_npi.split("|")[0] != "") {
                    if (detailRecord[0]._provider_name_npi.split("|")[0] == "MULTIPLE_PROVIDER_FOUND") {
                        document.getElementById("<%= lblProvNameDisp.ClientID %>").innerHTML = " Multiple Elig Default Provider Exists.";
                        document.getElementById("<%= lblProvNameDisp.ClientID %>").style.color = "red";
                    }
                    else {
                        document.getElementById("<%= lblProvNameDisp.ClientID %>").style.color = "black";
                        document.getElementById("<%= lblProvNameDisp.ClientID %>").innerHTML = detailRecord[0]._provider_name_npi.split("|")[0];
                    }
                }
                else {
                    document.getElementById("<%= lblProvNameDisp.ClientID %>").innerHTML = "Super/Elig Default Provider Missing";
                    document.getElementById("<%= lblProvNameDisp.ClientID %>").style.color = "red";
                }

                if (detailRecord[0]._provider_name_npi.split("|")[1] == null || detailRecord[0]._provider_name_npi.split("|")[1] == "")
                    document.getElementById("<%= lblProvNPIDisp.ClientID %>").innerHTML = "";
                else
                    document.getElementById("<%= lblProvNPIDisp.ClientID %>").innerHTML = detailRecord[0]._provider_name_npi.split("|")[1];

                document.getElementById("<%= lblNetWorkDisp.ClientID %>").innerHTML = detailRecord[0]._provider_name_npi.split("|")[2];
            }

            if (detailRecord[0]._student_name == null) {
                document.getElementById("<%= lblStuNameDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblStuNameDisp.ClientID %>").innerHTML = detailRecord[0]._student_name;
            }

            if (detailRecord[0]._student_dob == null) {
                document.getElementById("<%= lblDOBDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblDOBDisp.ClientID %>").innerHTML = detailRecord[0]._student_dob;
            }

            if (detailRecord[0]._injury_date == null) {
                document.getElementById("<%= lblDOIDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblDOIDisp.ClientID %>").innerHTML = detailRecord[0]._injury_date;
            }

            if (detailRecord[0]._GRPNUM == null) {
                document.getElementById("<%= lblGrpNumDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblGrpNumDisp.ClientID %>").innerHTML = detailRecord[0]._GRPNUM;
            }

            if (detailRecord[0]._GRPTIN == null) {
                document.getElementById("<%= lblDispGrpTaxID.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblDispGrpTaxID.ClientID %>").innerHTML = detailRecord[0]._GRPTIN;
            }

            if (detailRecord[0]._SubscriberName == null) {
                document.getElementById("<%= lblSubsNameDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblSubsNameDisp.ClientID %>").innerHTML = detailRecord[0]._SubscriberName;
            }

            if (detailRecord[0]._dx_codes == null) {
                document.getElementById("<%= lblDxDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblDxDisp.ClientID %>").innerHTML = detailRecord[0]._dx_codes;
            }


            if (detailRecord[0]._cpt_codes == null) {
                document.getElementById("<%= lblCPTDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblCPTDisp.ClientID %>").innerHTML = detailRecord[0]._cpt_codes;
            }         
        }
    }

    function MngViewPreAuthInfoSuccess(PreAuthInfo) {
        if (PreAuthInfo.length != 0) {
            if (clickEditMode != "ClearAll") {
                if (PreAuthInfo[0]._pre_auth_phone == null) {
                    $find("<%= rtbPreAuthPh.ClientID %>").set_value("");
                }
                else {
                    $find("<%= rtbPreAuthPh.ClientID %>").set_value(PreAuthInfo[0]._pre_auth_phone);
                }

                if (PreAuthInfo[0]._carrier_name == null) {
                    document.getElementById("<%= lblCarNameDisp.ClientID %>").innerHTML = "";
                }
                else {
                    document.getElementById("<%= lblCarNameDisp.ClientID %>").innerHTML = PreAuthInfo[0]._carrier_name;
                }

                if (PreAuthInfo[0]._policyNum == null) {
                    document.getElementById("<%= lblPolicyNumDisp.ClientID %>").innerHTML = "";
                }
                else {
                    document.getElementById("<%= lblPolicyNumDisp.ClientID %>").innerHTML = PreAuthInfo[0]._policyNum;
                }

                if (PreAuthInfo[0]._GNAME == null) {
                    document.getElementById("<%= lblSclNameDisp.ClientID %>").innerHTML = "";
                }
                else {
                    document.getElementById("<%= lblSclNameDisp.ClientID %>").innerHTML = PreAuthInfo[0]._GNAME;
                }

                if (PreAuthInfo[0]._GNPI == null) {
                    document.getElementById("<%= lblNPIdisp.ClientID %>").innerHTML = "";
                }
                else {
                    document.getElementById("<%= lblNPIdisp.ClientID %>").innerHTML = PreAuthInfo[0]._GNPI;
                }

                if (PreAuthInfo[0]._provider_name_npi == null) {
                    document.getElementById("<%= lblProvNameDisp.ClientID %>").innerHTML = "Super/Elig Default Provider Missing";
                    document.getElementById("<%= lblProvNameDisp.ClientID %>").style.color = "red";
                    document.getElementById("<%= lblProvNPIDisp.ClientID %>").innerHTML = "";
                }
                else {
                    if (PreAuthInfo[0]._provider_name_npi.split("|")[0] != null || PreAuthInfo[0]._provider_name_npi.split("|")[0] != "") {
                        if (PreAuthInfo[0]._provider_name_npi.split("|")[0] == "MULTIPLE_PROVIDER_FOUND") {
                            document.getElementById("<%= lblProvNameDisp.ClientID %>").innerHTML = " Multiple Elig Default Provider Exists.";
                            document.getElementById("<%= lblProvNameDisp.ClientID %>").style.color = "red";
                        }
                        else {
                            document.getElementById("<%= lblProvNameDisp.ClientID %>").style.color = "black";
                            document.getElementById("<%= lblProvNameDisp.ClientID %>").innerHTML = PreAuthInfo[0]._provider_name_npi.split("|")[0];
                        }
                    }
                    else {
                        document.getElementById("<%= lblProvNameDisp.ClientID %>").innerHTML = "Super/Elig Default Provider Missing";
                        document.getElementById("<%= lblProvNameDisp.ClientID %>").style.color = "red";
                    }

                    if (PreAuthInfo[0]._provider_name_npi.split("|")[1] == null || PreAuthInfo[0]._provider_name_npi.split("|")[1] == "")
                        document.getElementById("<%= lblProvNPIDisp.ClientID %>").innerHTML = "";
                    else
                        document.getElementById("<%= lblProvNPIDisp.ClientID %>").innerHTML = PreAuthInfo[0]._provider_name_npi.split("|")[1];

                    document.getElementById("<%= lblNetWorkDisp.ClientID %>").innerHTML = PreAuthInfo[0]._provider_name_npi.split("|")[2];

                }

                if (PreAuthInfo[0]._student_name == null) {
                    document.getElementById("<%= lblStuNameDisp.ClientID %>").innerHTML = "";
                }
                else {
                    document.getElementById("<%= lblStuNameDisp.ClientID %>").innerHTML = PreAuthInfo[0]._student_name;
                }

                if (PreAuthInfo[0]._student_dob == null) {
                    document.getElementById("<%= lblDOBDisp.ClientID %>").innerHTML = "";
                }
                else {
                    document.getElementById("<%= lblDOBDisp.ClientID %>").innerHTML = PreAuthInfo[0]._student_dob;
                }

                if (PreAuthInfo[0]._injury_date == null) {
                    document.getElementById("<%= lblDOIDisp.ClientID %>").innerHTML = "";
                }
                else {
                    document.getElementById("<%= lblDOIDisp.ClientID %>").innerHTML = PreAuthInfo[0]._injury_date;
                }

                if (PreAuthInfo[0]._GRPNUM == null) {
                    document.getElementById("<%= lblGrpNumDisp.ClientID %>").innerHTML = "";
                }
                else {
                    document.getElementById("<%= lblGrpNumDisp.ClientID %>").innerHTML = PreAuthInfo[0]._GRPNUM;
                }

                if (PreAuthInfo[0]._GRPTIN == null) {
                    document.getElementById("<%= lblDispGrpTaxID.ClientID %>").innerHTML = "";
                }
                else {
                    document.getElementById("<%= lblDispGrpTaxID.ClientID %>").innerHTML = PreAuthInfo[0]._GRPTIN;
                }

                if (PreAuthInfo[0]._SubscriberName == null) {
                    document.getElementById("<%= lblSubsNameDisp.ClientID %>").innerHTML = "";
                }
                else {
                    document.getElementById("<%= lblSubsNameDisp.ClientID %>").innerHTML = PreAuthInfo[0]._SubscriberName;
                }

                if (PreAuthInfo[0]._dx_codes == null) {
                    document.getElementById("<%= lblDxDisp.ClientID %>").innerHTML = "";
                }
                else {
                    document.getElementById("<%= lblDxDisp.ClientID %>").innerHTML = PreAuthInfo[0]._dx_codes;
                }


                if (PreAuthInfo[0]._cpt_codes == null) {
                    document.getElementById("<%= lblCPTDisp.ClientID %>").innerHTML = "";
                }
                else {
                    document.getElementById("<%= lblCPTDisp.ClientID %>").innerHTML = PreAuthInfo[0]._cpt_codes;
                }

                if (PreAuthInfo[0]._authorizationNumber != null) {
                    $find("<%= rtbAuthNum.ClientID %>").set_value(PreAuthInfo[0]._authorizationNumber);
                }
                else {
                    $find("<%= rtbAuthNum.ClientID %>").set_value("");
                }

                if (PreAuthInfo[0]._visitCount != null) {
                    $find("<%= rtbVisitCount.ClientID %>").set_value(PreAuthInfo[0]._visitCount);
                }
                else {
                    $find("<%= rtbVisitCount.ClientID %>").set_value("");
                }

                if (PreAuthInfo[0]._effective_date != null) {
                    $find("<%= rdpEffDate.ClientID %>").set_selectedDate(new Date(PreAuthInfo[0]._effective_date));
                }
                else {
                    $find("<%= rdpEffDate.ClientID %>").set_selectedDate(null);
                }

                if (PreAuthInfo[0]._termination_date != null) {
                    $find("<%= rdpTermDate.ClientID %>").set_selectedDate(new Date(PreAuthInfo[0]._termination_date));
                }
                else {
                    $find("<%= rdpTermDate.ClientID %>").set_selectedDate(null);
                }

                if (PreAuthInfo[0]._comments != "") {
                    $find("<%= rtbAuthComments.ClientID %>").set_value(PreAuthInfo[0]._comments);
                }
                else {
                    $find("<%= rtbAuthComments.ClientID %>").set_value("");
                }


                var rtbDx = $find("<%= rtbDx1.ClientID %>").get_id().split("rtbDx")[0];
                var rtbCPT = $find("<%= rtbCPT1.ClientID %>").get_id().split("rtbCPT1")[0];

                if (PreAuthInfo[0]._dx_code != null) {
                    var dxCode = "";
                    dxCode = PreAuthInfo[0]._dx_code.split(",");
                    for (var dxcount = 0; dxcount < dxCode.length; dxcount++) {
                        if ($find(rtbDx + "rtbDx" + String(dxcount + 1)) != "undefined") {
                            $find(rtbDx + "rtbDx" + String(dxcount + 1)).set_value(dxCode[dxcount]);
                            $find(rtbDx + "rtbDx" + String(dxcount + 1))._textBoxElement.readOnly = true;
                        }
                    }
                }

                if (PreAuthInfo[0]._cpt_code != null) {
                    var cpt_code = "";
                    cpt_code = PreAuthInfo[0]._cpt_code.split(",");

                    for (var cptcount = 0; cptcount < cpt_code.length; cptcount++) {
                        if ($find(rtbCPT + "rtbCPT" + String(cptcount + 1)) != "undefined") {
                            $find(rtbCPT + "rtbCPT" + String(cptcount + 1)).set_value(cpt_code[cptcount]);
                            $find(rtbCPT + "rtbCPT" + String(cptcount + 1))._textBoxElement.readOnly = true;
                        }
                    }
                }
            }
            else {
                if (PreAuthInfo[0]._authorizationNumber != null) {
                    $find("<%= rtbAuthNum.ClientID %>").set_value(PreAuthInfo[0]._authorizationNumber);
                }
                else {
                    $find("<%= rtbAuthNum.ClientID %>").set_value("");
                }

                if (PreAuthInfo[0]._visitCount != null) {
                    $find("<%= rtbVisitCount.ClientID %>").set_value(PreAuthInfo[0]._visitCount);
                }
                else {
                    $find("<%= rtbVisitCount.ClientID %>").set_value("");
                }

                if (PreAuthInfo[0]._effective_date != null) {
                    $find("<%= rdpEffDate.ClientID %>").set_selectedDate(new Date(PreAuthInfo[0]._effective_date));
                }
                else {
                    $find("<%= rdpEffDate.ClientID %>").set_selectedDate(null);
                }

                if (PreAuthInfo[0]._termination_date != null) {
                    $find("<%= rdpTermDate.ClientID %>").set_selectedDate(new Date(PreAuthInfo[0]._termination_date));
                }
                else {
                    $find("<%= rdpTermDate.ClientID %>").set_selectedDate(null);
                }

                if (PreAuthInfo[0]._comments != "") {
                    $find("<%= rtbAuthComments.ClientID %>").set_value(PreAuthInfo[0]._comments);
                }
                else {
                    $find("<%= rtbAuthComments.ClientID %>").set_value("");
                }

                 var rtbDxClear = $find("<%= rtbDx1.ClientID %>").get_id().split("rtbDx")[0];
                var rtbCPTClear = $find("<%= rtbCPT1.ClientID %>").get_id().split("rtbCPT")[0];

                for (var dxcount = 1; dxcount < 16; dxcount++) {
                    var dxId = $find(rtbDxClear + "rtbDx" + String(dxcount));
                    dxId.set_value("");
                    dxId._textBoxElement.readOnly = false;
                    dxId.get_styles().EnabledStyle[0] += "background-color: white;";
                    dxId.updateCssClass();
                }

                for (var cptcount = 1; cptcount < 16; cptcount++) {
                    var CPTId = $find(rtbCPTClear + "rtbCPT" + String(cptcount));
                    CPTId.set_value("");
                    CPTId._textBoxElement.readOnly = false;
                    CPTId.get_styles().EnabledStyle[0] += "background-color: white;";
                    CPTId.updateCssClass();
                }

                var rtbDx = $find("<%= rtbDx1.ClientID %>").get_id().split("rtbDx")[0];
                var rtbCPT = $find("<%= rtbCPT1.ClientID %>").get_id().split("rtbCPT")[0];


                if (PreAuthInfo[0]._dx_code != null) {
                    var dxCode = "";
                    dxCode = PreAuthInfo[0]._dx_code.split(",");
                    for (var dxcount = 0; dxcount < dxCode.length; dxcount++) {
                        if ($find(rtbDx + "rtbDx" + String(dxcount + 1)) != "undefined") {
                            $find(rtbDx + "rtbDx" + String(dxcount + 1)).set_value(dxCode[dxcount]);
                            $find(rtbDx + "rtbDx" + String(dxcount + 1))._textBoxElement.readOnly = true;
                        }
                    }
                }

                if (PreAuthInfo[0]._cpt_code != null) {
                    var cpt_code = "";
                    cpt_code = PreAuthInfo[0]._cpt_code.split(",");

                    for (var cptcount = 0; cptcount < cpt_code.length; cptcount++) {
                        if ($find(rtbCPT + "rtbCPT" + String(cptcount + 1)) != "undefined") {
                            $find(rtbCPT + "rtbCPT" + String(cptcount + 1)).set_value(cpt_code[cptcount]);
                            $find(rtbCPT + "rtbCPT" + String(cptcount + 1))._textBoxElement.readOnly = true;
                        }
                    }
                }
                $find("<%= ralpCueCard.ClientID %>").hide("<%= tblPreAuthCue.ClientID %>");
            }
        }
    }
    
    // Manage Pre Authorization - End

    function getInfoSuccess(detailRecord) {       
        if (detailRecord.length != 0) {
            if (detailRecord[0]._pre_auth_phone == null) {
                $find("<%= rtbPreAuthPh.ClientID %>").set_value("");
            }
            else {
                $find("<%= rtbPreAuthPh.ClientID %>").set_value(detailRecord[0]._pre_auth_phone);
            }

            if (detailRecord[0]._carrier_name == null) {
                document.getElementById("<%= lblCarNameDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblCarNameDisp.ClientID %>").innerHTML = detailRecord[0]._carrier_name;
            }

            if (detailRecord[0]._policyNum == null) {
                document.getElementById("<%= lblPolicyNumDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblPolicyNumDisp.ClientID %>").innerHTML = detailRecord[0]._policyNum;
            }

            if (detailRecord[0]._GNAME == null) {
                document.getElementById("<%= lblSclNameDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblSclNameDisp.ClientID %>").innerHTML = detailRecord[0]._GNAME;
                document.getElementById("<%= hfSchoolName.ClientID%>").value = detailRecord[0]._GNAME;
            }

            if (detailRecord[0]._GNPI == null) {
                document.getElementById("<%= lblNPIdisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblNPIdisp.ClientID %>").innerHTML = detailRecord[0]._GNPI;
            }

            if (detailRecord[0]._provider_name_npi == null) {
                document.getElementById("<%= lblProvNameDisp.ClientID %>").innerHTML = "Super/Elig Default Provider Missing";
                document.getElementById("<%= lblProvNameDisp.ClientID %>").style.color = "red";
                document.getElementById("<%= lblProvNPIDisp.ClientID %>").innerHTML = "";
            }
            else {
                if (detailRecord[0]._provider_name_npi.split("|")[0] != null || detailRecord[0]._provider_name_npi.split("|")[0] != "") {
                    if (detailRecord[0]._provider_name_npi.split("|")[0] == "MULTIPLE_PROVIDER_FOUND") {
                        document.getElementById("<%= lblProvNameDisp.ClientID %>").innerHTML = " Multiple Elig Default Provider Exists.";
                        document.getElementById("<%= lblProvNameDisp.ClientID %>").style.color = "red";
                    }
                    else {
                        document.getElementById("<%= lblProvNameDisp.ClientID %>").style.color = "black";
                        document.getElementById("<%= lblProvNameDisp.ClientID %>").innerHTML = detailRecord[0]._provider_name_npi.split("|")[0];
                    }
                }
                else {
                    document.getElementById("<%= lblProvNameDisp.ClientID %>").innerHTML = "Super/Elig Default Provider Missing";
                    document.getElementById("<%= lblProvNameDisp.ClientID %>").style.color = "red";
                }

                if (detailRecord[0]._provider_name_npi.split("|")[1] == null || detailRecord[0]._provider_name_npi.split("|")[1] == "")
                    document.getElementById("<%= lblProvNPIDisp.ClientID %>").innerHTML = "";
                else
                    document.getElementById("<%= lblProvNPIDisp.ClientID %>").innerHTML = detailRecord[0]._provider_name_npi.split("|")[1];

                document.getElementById("<%= lblNetWorkDisp.ClientID %>").innerHTML = detailRecord[0]._provider_name_npi.split("|")[2];

            }

            if (detailRecord[0]._student_name == null) {
                document.getElementById("<%= lblStuNameDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblStuNameDisp.ClientID %>").innerHTML = detailRecord[0]._student_name;
                document.getElementById("<%= hfStudName.ClientID%>").value = detailRecord[0]._student_name;
            }

            if (detailRecord[0]._student_dob == null) {
                document.getElementById("<%= lblDOBDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblDOBDisp.ClientID %>").innerHTML = detailRecord[0]._student_dob;
            }

            if (detailRecord[0]._injury_date == null) {
                document.getElementById("<%= lblDOIDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblDOIDisp.ClientID %>").innerHTML = detailRecord[0]._injury_date;
                document.getElementById("<%= lblDOIDisp.ClientID %>").style = "padding-top: 10px";
            }

            if (detailRecord[0]._GRPNUM == null) {
                document.getElementById("<%= lblGrpNumDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblGrpNumDisp.ClientID %>").innerHTML = detailRecord[0]._GRPNUM;
            }

            if (detailRecord[0]._GRPTIN == null) {
                document.getElementById("<%= lblDispGrpTaxID.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblDispGrpTaxID.ClientID %>").innerHTML = detailRecord[0]._GRPTIN;
            }

            if (detailRecord[0]._SubscriberName == null) {
                document.getElementById("<%= lblSubsNameDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblSubsNameDisp.ClientID %>").innerHTML = detailRecord[0]._SubscriberName;
            }

            if (detailRecord[0]._dx_codes == null) {
                document.getElementById("<%= lblDxDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblDxDisp.ClientID %>").innerHTML = detailRecord[0]._dx_codes;
                document.getElementById("<%= lblDxDisp.ClientID %>").style.cssText = "padding-top: 10px";
            }


            if (detailRecord[0]._cpt_codes == null) {
                document.getElementById("<%= lblCPTDisp.ClientID %>").innerHTML = "";
            }
            else {
                document.getElementById("<%= lblCPTDisp.ClientID %>").innerHTML = detailRecord[0]._cpt_codes;
            }
            if (detailRecord[0]._adspreauthid == null) {
                document.getElementById("<%= hfAdsPreAuthId.ClientID %>").value = "";
            }
            else {
                document.getElementById("<%= hfAdsPreAuthId.ClientID %>").value = detailRecord[0]._adspreauthid;
            }

            if (detailRecord[0]._med_rec_fax == null) {
                $find("<%= ucResponse.ClientID %>" + "_rtbFax").set_value("");
            }
            else {
                $find("<%= ucResponse.ClientID %>" + "_rtbFax").set_value(detailRecord[0]._med_rec_fax);
            }

            if (detailRecord[0]._Address1 == null) {
                $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAddress1").set_value("");
            }
            else {
                $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAddress1").set_value(detailRecord[0]._Address1);
            }

            if (detailRecord[0]._Address2 == null) {
                $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAddr2").set_value("");
            }
            else {
                $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAddr2").set_value(detailRecord[0]._Address2);
            }

            if (detailRecord[0]._city == null) {
                $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCity").set_value("");
            }
            else {
                $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCity").set_value(detailRecord[0]._city);
            }

            if (detailRecord[0]._state == null) {
                $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbState").set_value("");
            }
            else {
                $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbState").set_value(detailRecord[0]._state);
            }

            if (detailRecord[0]._zip == null) {
                $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCarrZip").set_value("");
            }
            else {
                $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCarrZip").set_value(detailRecord[0]._zip);
            }

            if (detailRecord[0]._aob_count != 0) {
                document.getElementById("<%= hfAobCount.ClientID %>").value = "Y";
            }
            else {
                 document.getElementById("<%= lblAlertAob.ClientID %>").innerHTML = "There is no AOB found for this student";
            }

            document.getElementById("<%= hfProvCount.ClientID%>").value = detailRecord[0]._prov_count;
            if (document.getElementById("<%= hfProvCount.ClientID%>").value < 1) {
                document.getElementById("<%= lblAlertProv.ClientID %>").innerHTML = "There is no attestation provider found for this group";
                $find("<%= ucResponse.ClientID %>" + "_rbPreviewMR").set_enabled(false);
            }           
            else {
                $find("<%= ucResponse.ClientID %>" + "_rbPreviewMR").set_enabled(true);
            }

            document.getElementById("<%= lblFaxMail.ClientID %>").innerHTML = document.getElementById("<%= lblCarNameDisp.ClientID %>").innerHTML + "|" + detailRecord[0]._med_rec_fax + "|" + detailRecord[0]._Address1 + "|" + detailRecord[0]._Address2 + "|" + detailRecord[0]._city + "|" + detailRecord[0]._state + "|" + detailRecord[0]._zip
            var Faxmail = document.getElementById("<%= lblFaxMail.ClientID %>").innerHTML;
            document.getElementById("<%= ucResponse.ClientID %>" + "_hfFaxMailSplit").value = Faxmail;
            document.getElementById("<%= lblrtbAuthNum.ClientID %>").style.display = "none";
            document.getElementById("<%= ucResponse.ClientID %>" + "_lblFollowupDate").style.display = "none";
        }
    }

    function getInfoFailure(result) {
        alert(result.get_message());
    }

    function OnClientBlur(sender, args) {
        if (document.getElementById("<%= hfPrevPreAuthID.ClientID %>").value != "") {
            if (sender.get_value() != "") {
                sender.get_styles().EnabledStyle[0] += "background-color: yellow;";
                sender.updateCssClass();
            }
        }
    }

    function GetAttachmentIDSuccess(att_id) {
        document.getElementById("<%=hfFrontAttID.ClientID %>").value = att_id.split("|")[0];
        document.getElementById("<%=hfBackAttID.ClientID %>").value = att_id.split("|")[1];
        if (document.getElementById("<%=hfFrontAttID.ClientID %>").value == "" || document.getElementById("<%=hfFrontAttID.ClientID %>").value == "undefined") {
            document.getElementById("<%=lnkAttachDoc.ClientID %>").style.display = "none";
        }
        else {
            document.getElementById("<%=lnkAttachDoc.ClientID %>").style.display = "";
        }

        if (document.getElementById("<%=hfBackAttID.ClientID %>").value == "" || document.getElementById("<%=hfBackAttID.ClientID %>").value == "undefined") {
            document.getElementById("<%=lnkAttachDoc_2.ClientID %>").style.display = "none";
        }
        else {
            document.getElementById("<%=lnkAttachDoc_2.ClientID %>").style.display = "";
        }
    }

    function GetAttachmentIDFailure(result) {
        alert("Problem in getting attachment. Please contact Administrator");
    }

    function clearRecords() {

        $find("<%= rtbAuthNum.ClientID %>").set_value("");
        $find("<%= rtbVisitCount.ClientID %>").set_value("");
        $find("<%= ucResponse.ClientID %>" + "_rtbReferenceNum").set_value("");

        var rtbDx = $find("<%= rtbDx1.ClientID %>").get_id().split("rtbDx")[0];
        var rtbCPT = $find("<%= rtbCPT1.ClientID %>").get_id().split("rtbCPT")[0];

        $find("<%= rtbAuthNum.ClientID %>")._textBoxElement.readOnly = false;
        $find("<%= rdpEffDate.ClientID %>")._dateInput._textBoxElement.readOnly = false;
        $find("<%= rdpEffDate.ClientID %>")._dateInput.Owner._popupButton.style.display = "";
        $find("<%= rdpTermDate.ClientID %>")._dateInput._textBoxElement.readOnly = false;
        $find("<%= rdpTermDate.ClientID %>")._dateInput.Owner._popupButton.style.display = "";


        for (var dxcount = 1; dxcount < 16; dxcount++) {
            var dxId = $find(rtbDx + "rtbDx" + String(dxcount));
            dxId.set_value("");
            dxId._textBoxElement.readOnly = false;
            dxId.get_styles().EnabledStyle[0] += "background-color: white;";
            dxId.updateCssClass();
        }

        for (var cptcount = 1; cptcount < 16; cptcount++) {
            var CPTId = $find(rtbCPT + "rtbCPT" + String(cptcount));
            CPTId.set_value("");
            CPTId._textBoxElement.readOnly = false;
            CPTId.get_styles().EnabledStyle[0] += "background-color: white;";
            CPTId.updateCssClass();
        }

        $find("<%= rdpEffDate.ClientID %>").set_selectedDate(null);
        $find("<%= rdpTermDate.ClientID %>").set_selectedDate(null);

        $find("<%= rtbAuthComments.ClientID %>").set_value("");
        //Response controls
        $find("<%= ucResponse.ClientID %>" + "_rcbRespStatus").findItemByText("Select").select();
        $find("<%= ucResponse.ClientID %>" + "_rdpFollowupDate").set_selectedDate(null);

        $find("<%= ucResponse.ClientID %>" + "_rtbRespComments").set_value("");
        document.getElementById("<%= ucResponse.ClientID %>" + "_tdFax").style.display = "none";
        document.getElementById("<%= ucResponse.ClientID %>" + "_tdMail").style.display = "none";
        document.getElementById("<%= ucResponse.ClientID %>" + "_tdrcbOutBoundTypes").style.width = "900px";

        $find("<%= ucResponse.ClientID %>" + "_rcbOutBoundType").findItemByText("Select").select();
        $find("<%= ucResponse.ClientID %>" + "_rcbProviders").clearSelection();
        $find("<%= ucResponse.ClientID %>" + "_rcbProviders").clearItems();
        $find("<%= ucResponse.ClientID %>" + "_rtbFax").set_value("");
        $find("<%= ucResponse.ClientID %>" + "_rtbFaxAttention").set_value("");
        $find("<%= ucResponse.ClientID %>" + "_rtbMailToAddress").set_value("");        

        $find("<%= ucResponse.ClientID %>" + "_rtbContactName").set_value("");
        $find("<%= ucResponse.ClientID %>" + "_rdpStartDateofAuthorization").set_selectedDate(null);
        $find("<%= ucResponse.ClientID %>" + "_rtbPendAuthNum").set_value("");
        $find("<%= ucResponse.ClientID %>" + "_rntbRequestedVisitCount").set_value("");

        $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCarName").set_value("");
        $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAddress1").set_value("");
        $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAddr2").set_value("");
        $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAttention").set_value("");
        $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCity").set_value("");
        $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbState").set_value("");
        $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCarrZip").set_value("");

        $find("<%= rcbInjuryId.ClientID %>").clearSelection();
        $find("<%= rcbInjuryId.ClientID %>").clearItems();
        $find("<%= rcbCarrierName.ClientID %>").clearSelection();
        $find("<%= rcbCarrierName.ClientID %>").clearItems();
        ClearInsDtlsRecord();
        document.getElementById("<%= chkPreAuthPayer.ClientID %>").checked = false;
        document.getElementById("<%= chkPreAuthInjury.ClientID %>").checked = false;
        document.getElementById("<%= hfPrevPreAuthID.ClientID %>").value = "";
        document.getElementById("<%= hfPolicynumber.ClientID %>").value = "";
        document.getElementById("<%= hfStudName.ClientID %>").value = "";
        document.getElementById("<%= hfSchoolName.ClientID %>").value = "";
        document.getElementById("<%= hfProvCount.ClientID %>").value = "";
        document.getElementById("<%= hfAobCount.ClientID %>").value = "";
        document.getElementById("<%= lblAlertProv.ClientID %>").innerHTML = "";
        document.getElementById("<%= lblAlertAob.ClientID %>").innerHTML = "";
        clickEditMode = "";
        AttachDocXML = "";
        var rgAttachDocument = $find("<%= ucResponse.ClientID%>_rwRespAttachments_C_rgAttachDocument");
        if (rgAttachDocument.get_batchEditingManager().hasChanges(rgAttachDocument.get_masterTableView())) {
            document.getElementById("<%= ucResponse.ClientID%>_hfFilename").value = "";
            ClearBatchEditingChanges($find("<%= ucResponse.ClientID%>_rwRespAttachments_C_rgAttachDocument"));
            BindEmptyAttachDocument();
        }
    }

    function ClearInsDtlsRecord() {
        document.getElementById("<%= lblCarNameDisp.ClientID %>").innerHTML = "";
        document.getElementById("<%= lblPolicyNumDisp.ClientID %>").innerHTML = "";
        document.getElementById("<%= lblSclNameDisp.ClientID %>").innerHTML = "";
        document.getElementById("<%= lblNPIdisp.ClientID %>").innerHTML = "";
        document.getElementById("<%= lblProvNameDisp.ClientID %>").innerHTML = "";
        document.getElementById("<%= lblProvNPIDisp.ClientID %>").innerHTML = "";
        document.getElementById("<%= lblStuNameDisp.ClientID %>").innerHTML = "";
        document.getElementById("<%= lblDOBDisp.ClientID %>").innerHTML = "";
        document.getElementById("<%= lblDOIDisp.ClientID %>").innerHTML = "";
        document.getElementById("<%= lblGrpNumDisp.ClientID %>").innerHTML = "";
        document.getElementById("<%= lblDispGrpTaxID.ClientID %>").innerHTML = ""
        document.getElementById("<%= lblSubsNameDisp.ClientID %>").innerHTML = "";
        document.getElementById("<%= lblDxDisp.ClientID %>").innerHTML = "";
        document.getElementById("<%= lblCPTDisp.ClientID %>").innerHTML = "";
    }
    function rbClose_OnClientClicked(sender, args) {
        clearRecords();
        $find("<%= rwPreAuthCue.ClientID %>").close();
    }

    function rbDelete_OnClientClicked(sender, args) {
        if ($find("<%=rcbInjuryId.ClientID%>").get_items().get_count() == 1) {
            if (confirm("Are you sure you want to delete this Pre Auth?") == false)
                return false;
        }
        else {
            if (document.getElementById("<%= hfInjuryId.ClientID%>").value == "") {
                alert("Please select an Injury.");
                return false;
            }
            else {
                if (confirm("Pre Auth will be disassociated from this Injury - " + document.getElementById("<%= hfInjuryId.ClientID%>").value + "\n Are you sure you want to Delete ?") == false)
                    return false;
            }
        }
        wsPreAuthQueue.SavePreAuthResp("DELETE", "", "", "", document.getElementById("<%= hfAdsPreAutQueTxnId.ClientID %>").value, "", "", "", "", "", "", "", "", "", "", "", "", "", "",
            document.getElementById("<%= hfAdsPreAuthId.ClientID %>").value, "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", getPreAuthSuccess, getPreAuthFailure);
    }

    function rbClear_OnClientClicked(sender, args) {

        if (document.getElementById("<%= hfStatus.ClientID%>").value != "Edit") {
            $find("<%= rtbAuthNum.ClientID %>").set_value("");
            $find("<%= rtbVisitCount.ClientID %>").set_value("");

            var rtbDx = $find("<%= rtbDx1.ClientID %>").get_id().split("rtbDx")[0];
            var rtbCPT = $find("<%= rtbCPT1.ClientID %>").get_id().split("rtbCPT")[0];

            for (var dxcount = 1; dxcount < 16; dxcount++) {
                var dxId = $find(rtbDx + "rtbDx" + String(dxcount));
                dxId.set_value("");
                dxId._textBoxElement.readOnly = false;
                dxId.get_styles().EnabledStyle[0] += "background-color: white;";
                dxId.updateCssClass();
            }

            for (var cptcount = 1; cptcount < 16; cptcount++) {
                var CPTId = $find(rtbCPT + "rtbCPT" + String(cptcount));
                CPTId.set_value("");
                CPTId._textBoxElement.readOnly = false;
                CPTId.get_styles().EnabledStyle[0] += "background-color: white;";
                CPTId.updateCssClass();
            }           
            $find("<%= rdpEffDate.ClientID %>").set_selectedDate(null);
            $find("<%= rdpTermDate.ClientID %>").set_selectedDate(null);

            $find("<%= rtbAuthComments.ClientID %>").set_value("");
            //Response controls
            $find("<%= ucResponse.ClientID %>" + "_rcbRespStatus").findItemByText("Select").select();
            $find("<%= ucResponse.ClientID %>" + "_rdpFollowupDate").set_selectedDate(null);

            $find("<%= ucResponse.ClientID %>" + "_rtbRespComments").set_value("");
            $find("<%= ucResponse.ClientID %>" + "_rtbReferenceNum").set_value("");


            $find("<%= ucResponse.ClientID %>" + "_rtbContactName").set_value("");
            $find("<%= ucResponse.ClientID %>" + "_rdpStartDateofAuthorization").set_selectedDate(null);
             $find("<%= ucResponse.ClientID %>" + "_rtbPendAuthNum").set_value("");
            $find("<%= ucResponse.ClientID %>" + "_rntbRequestedVisitCount").set_value("");
           


            $find("<%= ucResponse.ClientID %>" + "_rcbOutBoundType").findItemByText("Select").select();
            $find("<%= ucResponse.ClientID %>" + "_rtbFax").set_value("");
            $find("<%= ucResponse.ClientID %>" + "_rtbFaxAttention").set_value("");
            $find("<%= ucResponse.ClientID %>" + "_rtbMailToAddress").set_value("");

            $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCarName").set_value("");
            $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAddress1").set_value("");
            $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAddr2").set_value("");
            $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAttention").set_value("");
            $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCity").set_value("");
            $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbState").set_value("");
            $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCarrZip").set_value("");
            $find("<%= ucResponse.ClientID %>" + "_rcbProviders").clearSelection();
            $find("<%= ucResponse.ClientID %>" + "_rcbProviders").clearItems();

            document.getElementById("<%= ucResponse.ClientID %>" + "_tdMail").style.display = "none";
            document.getElementById("<%= ucResponse.ClientID %>" + "_tdFax").style.display = "none";


            document.getElementById("<%= chkPreAuthPayer.ClientID %>").checked = false;
            document.getElementById("<%= chkPreAuthInjury.ClientID %>").checked = false;
            document.getElementById("<%= hfPrevPreAuthID.ClientID %>").value = "";
            document.getElementById("<%= hfPrevPolicynumber.ClientID %>").value = "";

            $find("<%= rtbAuthNum.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rdpEffDate.ClientID %>")._dateInput._textBoxElement.readOnly = false;
            $find("<%= rdpEffDate.ClientID %>")._dateInput.Owner._popupButton.style.display = "";
            $find("<%= rdpTermDate.ClientID %>")._dateInput._textBoxElement.readOnly = false;
            $find("<%= rdpTermDate.ClientID %>")._dateInput.Owner._popupButton.style.display = "";
        }
        else {
            if (document.getElementById("<%= hfInjuryId.ClientID%>").value == "") {
                alert("Please select an Injury.");
                return false;
            }
            clickEditMode = "ClearAll";
            $find("<%= ralpCueCard.ClientID %>").show("<%= tblPreAuthCue.ClientID %>");
            wsPreAuthQueue.MngViewPreAuthInfo(document.getElementById("<%= hfAdsPreAutQueTxnId.ClientID %>").value, MngViewPreAuthInfoSuccess, getInfoFailure);
        }
    }

    function btnCopyDXandCPT_OnClientClicked(sender, args) {

        ///*******************************//
        //Dx Code
        var alreadyExist = "N";
        if (document.getElementById("<%= lblDxDisp.ClientID %>").innerHTML != "") {
            var DispDxCodes = document.getElementById("<%= lblDxDisp.ClientID %>").innerHTML.split(",");
            for (var dispDxCount = 0; dispDxCount < DispDxCodes.length; dispDxCount++) {
                for (var txtBoxCount = 1; txtBoxCount <= 15; txtBoxCount++) {
                    var TemprtbDx = $find("<%= rtbDx1.ClientID %>").get_id().split("rtbDx")[0];
                    var rtbDx = $find(TemprtbDx + "rtbDx" + String(txtBoxCount));
                    if (rtbDx.get_value().trim() != "") {
                        if (DispDxCodes[dispDxCount].trim() == rtbDx.get_value().trim()) {
                            alreadyExist = "Y";
                            break;
                        }
                    }
                }
                if (alreadyExist == "N") {
                    for (var txtCount = 1; txtCount <= 15; txtCount++) {
                        var SetTemprtbDx = $find("<%= rtbDx1.ClientID %>").get_id().split("rtbDx")[0];
                        var SetrtbDx = $find(SetTemprtbDx + "rtbDx" + String(txtCount));
                        if (SetrtbDx.get_value().trim() == "") {
                            SetrtbDx.set_value(DispDxCodes[dispDxCount].trim());
                            if (document.getElementById("<%= hfPrevPreAuthID.ClientID %>").value != "") {
                                SetrtbDx.get_styles().EnabledStyle[0] += "background-color: yellow;";
                                SetrtbDx.updateCssClass();
                            }
                            break;
                        }
                    }
                } else {
                    alreadyExist = "N";
                }
            }
        }
        //DX Code
        // CPT Code 
        var CPTalreadyExist = "N";
        if (document.getElementById("<%= lblCPTDisp.ClientID %>").innerHTML != "") {
            var DispCPTCodes = document.getElementById("<%= lblCPTDisp.ClientID %>").innerHTML.split(",");
            for (var dispCPTCount = 0; dispCPTCount < DispCPTCodes.length; dispCPTCount++) {
                for (var CPTtxtBoxCount = 1; CPTtxtBoxCount <= 15; CPTtxtBoxCount++) {
                    var TemprtbCPT = $find("<%= rtbCPT1.ClientID %>").get_id().split("rtbCPT")[0];
                    var rtbCPT = $find(TemprtbCPT + "rtbCPT" + String(CPTtxtBoxCount));
                    if (rtbCPT.get_value().trim() != "") {
                        if (DispCPTCodes[dispCPTCount].trim() == rtbCPT.get_value().trim()) {
                            CPTalreadyExist = "Y";
                            break;
                        }
                    }
                }
                if (CPTalreadyExist == "N") {
                    for (var CPTtxtCount = 1; CPTtxtCount <= 15; CPTtxtCount++) {
                        var SetTemprtbCPT = $find("<%= rtbCPT1.ClientID %>").get_id().split("rtbCPT")[0];
                        var SetrtbCPT = $find(SetTemprtbCPT + "rtbCPT" + String(CPTtxtCount));
                        if (SetrtbCPT.get_value().trim() == "") {
                            SetrtbCPT.set_value(DispCPTCodes[dispCPTCount].trim());
                            if (document.getElementById("<%= hfPrevPreAuthID.ClientID %>").value != "") {
                                SetrtbCPT.get_styles().EnabledStyle[0] += "background-color: yellow;";
                                SetrtbCPT.updateCssClass();
                            }
                            break;
                        }
                    }
                } else {
                    CPTalreadyExist = "N";
                }
            }
        }
    }
        //CPT Code
    //*******************************//
    function rbSave_OnClientClicked(sender, args) {
       var responseStatus = $find("<%= ucResponse.ClientID %>" + "_rcbRespStatus").get_text();
        if (document.getElementById("<%= hfStatus.ClientID%>").value == "New" || document.getElementById("<%= hfStatus.ClientID%>").value == "Edit") {
            savePreAuth();
        }
        else {
            if (responseStatus == "Sent Medical Records") {
                GetPreauthAttachment();
            }
            else {
                savePreAuth();
            }
        } 
    }

   
    function GetPreauthAttachment(sender, args) {
        wsPreAuthQueue.GetPreauthAttachmentType(document.getElementById("<%= hfStuId.ClientID %>").value, GetPreauthAttachmentSuccess, GetPreauthAttachmentFailure);
    }

    function GetPreauthAttachmentSuccess(result) {
        if (result.split("|")[0] == "SUCCESS") {
            wsPreAuthQueue.ExportPreauthAttachment(result.split("|")[1], ExportPreauthAttachmentSaveSuccess, GetPreauthAttachmentFailure);
        }
        else {
            alert(result.split("|")[1]);
        }
        return false;
    }

    function GetPreauthAttachmentFailure(result) {
        $find("<%= ralpCueCard.ClientID %>").hide("<%= tblPreAuthCue.ClientID %>");
        alert(result.get_message());
        return false;
    }

    function ExportPreauthAttachmentSaveSuccess(result) {
        GrpLogoFilename = '<%= Session("blob_dir") %>' + result;
        savePreAuth();    
    }

    function savePreAuth(sender, args) {
        var mode = "UPDATE";
        var preAuthID = "";
        var rtbPreAuthPh = $find("<%= rtbPreAuthPh.ClientID %>").get_value();
        var rtbAuthNum = $find("<%= rtbAuthNum.ClientID %>").get_value();
        var rtbVisitCount = $find("<%= rtbVisitCount.ClientID %>").get_value();
        var rdpEffDate = "";
        var rdpTermDate = "";
        var rtbAuthComments = $find("<%= rtbAuthComments.ClientID %>").get_value();
        var rtbDx = $find("<%= rtbDx1.ClientID %>").get_id().split("rtbDx")[0];
        var rtbCPT = $find("<%= rtbCPT1.ClientID %>").get_id().split("rtbCPT")[0];
        var dxCodes = ""; 
        var responseStatus = $find("<%= ucResponse.ClientID %>" + "_rcbRespStatus").get_text();
        if ($find("<%= rdpEffDate.ClientID %>").get_selectedDate() != null)
            rdpEffDate = $find("<%= rdpEffDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");

        if ($find("<%= rdpTermDate.ClientID %>").get_selectedDate() != null)
            rdpTermDate = $find("<%= rdpTermDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");

        for (var dxcount = 1; dxcount < 16; dxcount++) {
            var dxcodeValue = $find(rtbDx + "rtbDx" + String(dxcount)).get_value();
            if (dxcodeValue != "") {
                if (dxCodes == "") {
                    dxCodes = dxcodeValue.trim();
                }
                else {
                    dxCodes = dxCodes + "," + dxcodeValue.trim();
                }
            }
        }

        var CPTCodes = "";

        for (var CPTcount = 1; CPTcount < 16; CPTcount++) {
            var CPTcodeValue = $find(rtbCPT + "rtbCPT" + String(CPTcount)).get_value();
            if (CPTcodeValue != "") {
                if (CPTCodes == "") {
                    CPTCodes = CPTcodeValue.trim();
                }
                else {
                    CPTCodes = CPTCodes + "," + CPTcodeValue.trim();
                }
            }
        }
        var PayerPreAuthcb = document.getElementById("<%= chkPreAuthPayer.ClientID %>");
        var PayerFlag;
        if (PayerPreAuthcb.checked) {
            PayerFlag = "Y";
        }
        else {
            PayerFlag = "N";
        }

        var PayerPreAuthcb = document.getElementById("<%= chkPreAuthInjury.ClientID %>");
        var InjuryFlag;
        if (PayerPreAuthcb.checked) {
            InjuryFlag = "Y";
        }
        else {
            InjuryFlag = "N";
        }

        var dxCodeSep = dxCodes.split(",");
        dxCodeSep.length;
        var resStatus = $find("<%= ucResponse.ClientID %>" + "_rcbRespStatus").get_value();
         var rtbReferenceNum = "";
        var rescomments = "";
        var policyNumber = "";
        var FollowUpDate = "";
        var StartDateofAuth = "";
        var ContactName = "";
        var PendAuthNum = "";
        var requestedVisitcount = "";
       
        if (document.getElementById("<%= hfPrevPolicynumber.ClientID %>").value != "") {
            policyNumber = document.getElementById("<%= hfPrevPolicynumber.ClientID %>").value;
        }
        else {
            policyNumber = document.getElementById("<%= hfPolicynumber.ClientID %>").value;
        }

        if ($find("<%= ucResponse.ClientID %>" + "_rdpFollowupDate").get_selectedDate() != null)
            FollowUpDate = $find("<%= ucResponse.ClientID %>" + "_rdpFollowupDate").get_selectedDate().format("dd-MMM-yyyy");
       
         rescomments = $find("<%= ucResponse.ClientID %>" + "_rtbRespComments").get_value();

        if ($find("<%= ucResponse.ClientID %>" + "_rtbReferenceNum") != null)
             rtbReferenceNum = $find("<%= ucResponse.ClientID %>" + "_rtbReferenceNum").get_value();

        if ($find("<%= ucResponse.ClientID %>" + "_rtbContactName") != null)
             ContactName = $find("<%= ucResponse.ClientID%>" + "_rtbContactName").get_value();

        if ($find("<%= ucResponse.ClientID %>" + "_rdpStartDateofAuthorization").get_selectedDate() != null)
            StartDateofAuth = $find("<%= ucResponse.ClientID %>" + "_rdpStartDateofAuthorization").get_selectedDate().format("dd-MMM-yyyy");

          if ($find("<%= ucResponse.ClientID %>" + "_rtbPendAuthNum") != null)
             PendAuthNum = $find("<%= ucResponse.ClientID%>" + "_rtbPendAuthNum").get_value();

        if ($find("<%= ucResponse.ClientID %>" + "_rntbRequestedVisitCount") != null)
            requestedVisitcount = $find("<%= ucResponse.ClientID %>" + "_rntbRequestedVisitCount").get_value();
      
        //For Fax And Mail
        var AttentionTo = "";
        var OutboundStatus = "";
        var OutboundType = "";
        var PreAuthOutBchId = "";
        var FaxNumber = "";
        var CarrierName = "";
        var Address1 = "";
        var Address2 = "";
        var City = "";
        var State = "";
        var Zip = "";
        var AobFlag = "N";
        var PMResId = "";
        var attachmentsXML = "";


        if ($find("<%= ucResponse.ClientID %>" + "_rcbOutBoundType").get_value() == "FAX") {
            if ($find("<%= ucResponse.ClientID %>" + "_rtbFaxAttention") != null) {
                AttentionTo = $find("<%= ucResponse.ClientID %>" + "_rtbFaxAttention").get_value();
            }

            if ($find("<%= ucResponse.ClientID %>" + "_rtbFax") != null)
                FaxNumber = $find("<%= ucResponse.ClientID %>" + "_rtbFax").get_value();

            if ($find("<%= ucResponse.ClientID %>" + "_rcbOutBoundType") != null)
                OutboundType = $find("<%= ucResponse.ClientID %>" + "_rcbOutBoundType").get_value();

            if (document.getElementById("<%= hfAobCount.ClientID %>").value != "") {
                AobFlag = document.getElementById("<%= hfAobCount.ClientID %>").value;
            }

            if ($find("<%= ucResponse.ClientID %>" + "_rcbProviders") != null)
                PMResId = $find("<%= ucResponse.ClientID %>" + "_rcbProviders").get_value();

            OutboundStatus = "READY";
        }

        if ($find("<%= ucResponse.ClientID %>" + "_rcbOutBoundType").get_value() == "MAIL") {
            if ($find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCarName") != null)
                CarrierName = $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCarName").get_value();

            if ($find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAddress1") != null)
                Address1 = $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAddress1").get_value();

            if ($find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAddr2") != null)
                Address2 = $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAddr2").get_value();

            if ($find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCity") != null)
                City = $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCity").get_value();

            if ($find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbState") != null)
                State = $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbState").get_value();

            if ($find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCarrZip") != null)
                Zip = $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCarrZip").get_value();

            if ($find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAttention") != null)
                AttentionTo = $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAttention").get_value();

            if ($find("<%= ucResponse.ClientID %>" + "_rcbOutBoundType") != null)
                OutboundType = $find("<%= ucResponse.ClientID %>" + "_rcbOutBoundType").get_value();

            if (document.getElementById("<%= hfAobCount.ClientID %>").value != "") {
                AobFlag = document.getElementById("<%= hfAobCount.ClientID %>").value;
            }

            if ($find("<%= ucResponse.ClientID %>" + "_rcbProviders") != null)
                PMResId = $find("<%= ucResponse.ClientID %>" + "_rcbProviders").get_value();

            OutboundStatus = "READY";
        }

        var EntrySource = "";
        var PolicyOverWriteFlag = "N";

        if (document.getElementById("<%= hfStatus.ClientID%>").value == "New") {
            mode = "INSERT";
            policyNumber = document.getElementById("<%= lblPolicyNumDisp.ClientID %>").innerHTML;
            EntrySource = "MANUAL";
        }
        else if (document.getElementById("<%= hfStatus.ClientID%>").value == "Edit") {
            mode = "UPDATE";
            policyNumber = document.getElementById("<%= lblPolicyNumDisp.ClientID %>").innerHTML;
            preAuthID = document.getElementById("<%= hfAdsPreAuthId.ClientID %>").value;
            EntrySource = "MANUAL";
        }
        else {
            if (document.getElementById("<%= hfPrevPreAuthID.ClientID %>").value != "") {
                preAuthID = document.getElementById("<%= hfPrevPreAuthID.ClientID %>").value;
                PolicyOverWriteFlag = "Y";
            }
            EntrySource = "QUEUE";
        }        
        if (responseStatus == "Sent Medical Records") {
            PreAuthcoverSheetFlag = "Y";
            var rgAttachDocument = $find("<%= ucResponse.ClientID%>_rwRespAttachments_C_rgAttachDocument");
            if (rgAttachDocument.get_batchEditingManager().hasChanges(rgAttachDocument.get_masterTableView())) {
                FormAttachDocumentXML();
                attachmentsXML = "<Txn_Att_Dtls>" + AttachDocXML + "</Txn_Att_Dtls>";
            }            
        }
        if (PreAuthcoverSheetFlag == "") {
            PreAuthcoverSheetFlag = "N";
        } 
        wsPreAuthQueue.SavePreAuthResp(mode, EntrySource, document.getElementById("<%= hfStuInsInfoId.ClientID %>").value, document.getElementById("<%= hfInjuryId.ClientID %>").value,
            document.getElementById("<%= hfAdsPreAutQueTxnId.ClientID %>").value, rtbPreAuthPh, rtbAuthNum, rtbReferenceNum, rtbVisitCount, rdpEffDate, rdpTermDate, rtbAuthComments,
            dxCodes, CPTCodes, PayerFlag, InjuryFlag, resStatus, FollowUpDate, rescomments, preAuthID, document.getElementById("<%= hfStuId.ClientID%>").value, policyNumber, PolicyOverWriteFlag,
            CarrierName, Address1, Address2, City, State, Zip, OutboundType, AttentionTo, OutboundStatus, FaxNumber, PreAuthOutBchId, AobFlag, PMResId, ContactName, StartDateofAuth, PendAuthNum,
            requestedVisitcount, PreAuthcoverSheetFlag, GrpLogoFilename, attachmentsXML, getPreAuthSuccess, getPreAuthFailure);
    }

    function getPreAuthSuccess(result) {
       GrpLogoFilename = "";
        if (result == 'SUCCESS') {
            clearRecords();
            $find("<%= rwPreAuthCue.ClientID %>").close();
            ucPreAuthReturn();
        } else {
            alert(result);
            return false;
        }
    }

    function getPreAuthFailure(result) {
        alert(result.get_message());
        return false;
    }

    function FormAttachDocumentXML() {
        AttachDocXML = "";        
        // Insert Items
        var masterTableView = $find("<%= ucResponse.ClientID%>_rwRespAttachments_C_rgAttachDocument").get_masterTableView();
        var rgAttachDocument = $find("<%= ucResponse.ClientID%>_rwRespAttachments_C_rgAttachDocument");
        var dataItemCount = masterTableView.get_dataItems().length;
        for (var ItemIndex = 0; ItemIndex < dataItemCount; ItemIndex++) {
            var dataItem = masterTableView.get_dataItems()[ItemIndex];
            if (dataItem.get_itemIndexHierarchical() < 0) {
                var attachDocDesc, attachDocFilename;
                var attachDocDesc_cell, attachDocFilename_cell;
                attachDocDesc_cell = dataItem.get_cell("att_description");
                attachDocDesc = rgAttachDocument.get_batchEditingManager().getCellValue(attachDocDesc_cell).replace(",", '');
                attachDocFilename_cell = dataItem.get_cell("att_filename");
                attachDocFilename = rgAttachDocument.get_batchEditingManager().getCellValue(attachDocFilename_cell).replace(",", '');
                AppendAttachDocumentXML(attachDocDesc, attachDocFilename);
            }
            else
                break;
        }
    }

    function AppendAttachDocumentXML(attachDocDesc, attachDocFilename) {        
        AttachDocXML = AttachDocXML + "<Att_Dtl><Att_Desc>" + attachDocDesc + "</Att_Desc>";
        AttachDocXML = AttachDocXML + "<Att_Filename>" + attachDocFilename + "</Att_Filename></Att_Dtl>";
    }

    function rbSave_OnClientClicking(sender, args) {
        var resStatus = $find("<%= ucResponse.ClientID %>" + "_rcbRespStatus").get_value();
        var responseStatus = $find("<%= ucResponse.ClientID %>" + "_rcbRespStatus").get_text();
        var FollowUpDate = $find("<%= ucResponse.ClientID %>" + "_rdpFollowupDate").get_selectedDate();
        if (FollowUpDate != null) {
            FollowUpDate = $find("<%= ucResponse.ClientID %>" + "_rdpFollowupDate").get_selectedDate().format("dd-MMM-yyyy");
        }
        var rescomments = $find("<%= ucResponse.ClientID %>" + "_rtbRespComments").get_value();
        var OutBoundType = $find("<%= ucResponse.ClientID %>" + "_rcbOutBoundType").get_value();
        var FaxNumber = $find("<%= ucResponse.ClientID %>" + "_rtbFax").get_value();
        var CarrName = $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCarName").get_value();
        var Add1 = $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbAddress1").get_value();
        var MailCity = $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCity").get_value();
        var MailState = $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbState").get_value();
        var MailZip = $find("<%= ucResponse.ClientID %>" + "_rwMailTo_C_rtbCarrZip").get_value();
        var rtbPreAuthNum = $find("<%= rtbAuthNum.ClientID %>").get_value();
        var Providers = $find("<%= ucResponse.ClientID %>" + "_rcbProviders").get_value();

        var contactName = $find("<%= ucResponse.ClientID %>" + "_rtbContactName").get_value();
        var startDateofAuth = $find("<%= ucResponse.ClientID %>" + "_rdpStartDateofAuthorization").get_selectedDate();
        if (startDateofAuth != null) {
            startDateofAuth = $find("<%= ucResponse.ClientID %>" + "_rdpStartDateofAuthorization").get_selectedDate().format("MM-dd-yyyy");
        }
         var PendAuthNum = $find("<%= ucResponse.ClientID %>" + "_rtbPendAuthNum").get_value();
        var requestedVisitcount = $find("<%= ucResponse.ClientID %>" + "_rntbRequestedVisitCount").get_value();
        
        if ((responseStatus == "Sent Medical Records") && (document.getElementById("<%= hfProvCount.ClientID%>").value < 1)) {
            alert("There is no attestation provider found for this group");
            args.set_cancel(true);
            return false;
        }

        if ((responseStatus == "Approved") && (rtbPreAuthNum == "")) {
            alert("Please Enter Authorization Number");
            args.set_cancel(true);
            return false;
        }

        if (document.getElementById("<%= hfStatus.ClientID%>").value != "Queue") {
            if ($find("<%= rcbInjuryId.ClientID%>").get_value() == "") {
                alert("Please select an Injury");
                args.set_cancel(true);
                return false;
            }
            if (document.getElementById("<%= hfStatus.ClientID%>").value == "New") {
                if ($find("<%= rcbCarrierName.ClientID%>").get_value() == "") {
                    alert("Please select Carrier");
                    args.set_cancel(true);
                    return false;
                }
            }
            if ($find("<%= rtbAuthNum.ClientID  %>").get_value() == "") {
                alert("Please enter Authorization Number");
                args.set_cancel(true);
                return false;
            }
        }

        if ($find("<%= rtbAuthNum.ClientID  %>").get_value() != "") {
            if ($find("<%= rdpEffDate.ClientID  %>").get_selectedDate() == null) {
                alert("Please enter Auth Eff Date");
                args.set_cancel(true);
                return false;
            }

            if ($find("<%= rdpTermDate.ClientID  %>").get_selectedDate() == null) {
                alert("Please enter Auth Term Date");
                args.set_cancel(true);
                return false;
            }
        }

        if (!Page_ClientValidate("vgTermDate")) {
            args.set_cancel(true);
        }

        if (document.getElementById("<%= hfStatus.ClientID%>").value == "Queue") {
            if (resStatus == "") {
                alert("Please select Response Type");
                args.set_cancel(true);
                return false;
            }       

            if ((responseStatus == "Followup" || responseStatus == "Sent Medical Records") && (FollowUpDate == null)) {
                alert("Please select FollowUp Date");
                args.set_cancel(true);
                return false;
            }             

            if ((responseStatus == "Sent Medical Records") && (FollowUpDate != null)) {
                if (contactName == "") {
                    alert("Please enter Contact Name");
                    args.set_cancel(true);
                    return false;
                }
                if (startDateofAuth == null) {
                    alert("Please select Start Date of Authorization");
                    args.set_cancel(true);
                    return false;
                }
                if (requestedVisitcount == "") {
                    alert("Please enter Requested Visit Count");
                    args.set_cancel(true);
                    return false;
                }
            }

            if ((responseStatus == "Sent Medical Records") && (FollowUpDate != null)) {
                if (OutBoundType == "Select" || OutBoundType == "") {
                    alert("Please select OutBound Type");
                    args.set_cancel(true);
                    return false;
                }
            }

            if ((responseStatus == "Sent Medical Records") && (OutBoundType != null)) {
                if (Providers == "") {
                    alert("Please select Provider");
                    args.set_cancel(true);
                    return false;
                }
            }


            if (OutBoundType == "FAX") {
                if (FaxNumber == "") {
                    alert("Please enter Fax");
                    args.set_cancel(true);
                    return false;
                }

                if (FaxNumber.length < 10) {
                    alert("Please enter valid Fax#");
                    args.set_cancel(true);
                    return false;
                }
            }

            if (OutBoundType == "MAIL") {
                if (CarrName == "") {
                    alert("Please enter Recipient Name");
                    args.set_cancel(true);
                    return false;
                }

                if (Add1 == "") {
                    alert("Please enter Recipient Address 1");
                    args.set_cancel(true);
                    return false;
                }

                if (MailCity == "") {
                    alert("Please enter Recipient City");
                    args.set_cancel(true);
                    return false;
                }

                if (MailState == "") {
                    alert("Please enter Recipient State");
                    args.set_cancel(true);
                    return false;
                }
                if (MailZip == "") {
                    alert("Please enter Recipient Zip");
                    args.set_cancel(true);
                    return false;
                }
            }            
          
            if (rescomments == "") {
                alert("Please enter Caller Notes");
                args.set_cancel(true);
                return false;
            }
        }
    }

    function RestrictEnterKey(sender, args) {
        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
            args.set_cancel(true);
        }
    }

    function onclientClick_chkPreAuthPayer(sender) {
        if (document.getElementById("<%= chkPreAuthPayer.ClientID %>").checked == true || document.getElementById("<%= chkPreAuthInjury.ClientID %>").checked == true) {
            $find("<%= rtbAuthNum.ClientID %>").set_value("");
            $find("<%= rtbVisitCount.ClientID %>").set_value("");
            $find("<%= rdpEffDate.ClientID %>").set_selectedDate(null);
            $find("<%= rdpTermDate.ClientID %>").set_selectedDate(null);
            $find("<%= rtbAuthComments.ClientID %>").set_value("");

            var rtbDx = $find("<%= rtbDx1.ClientID %>").get_id().split("rtbDx")[0];
            var rtbCPT = $find("<%= rtbCPT1.ClientID %>").get_id().split("rtbCPT")[0];

            for (var dxcount = 1; dxcount < 16; dxcount++) {
                var dxId = $find(rtbDx + "rtbDx" + String(dxcount));
                dxId.set_value("");
                dxId._textBoxElement.readOnly = false;
                dxId.get_styles().EnabledStyle[0] += "background-color: white;";
                dxId.updateCssClass();
            }

            for (var cptcount = 1; cptcount < 16; cptcount++) {
                var CPTId = $find(rtbCPT + "rtbCPT" + String(cptcount));
                CPTId.set_value("");
                CPTId._textBoxElement.readOnly = false;
                CPTId.get_styles().EnabledStyle[0] += "background-color: white;";
                CPTId.updateCssClass();
            }

            document.getElementById("<%= hfPrevPreAuthID.ClientID %>").value = "";

            $find("<%= rtbAuthNum.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rdpEffDate.ClientID %>")._dateInput._textBoxElement.readOnly = true;
            $find("<%= rdpEffDate.ClientID %>")._dateInput.Owner._popupButton.style.display = "none";
            $find("<%= rdpTermDate.ClientID %>")._dateInput._textBoxElement.readOnly = true;
            $find("<%= rdpTermDate.ClientID %>")._dateInput.Owner._popupButton.style.display = "none";
            document.getElementById("<%= lblrtbAuthNum.ClientID %>").style.display = "none";
            document.getElementById("<%= ucResponse.ClientID %>" + "_lblFollowupDate").style.display = "none";
        }
        else {
            $find("<%= rtbAuthNum.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rdpEffDate.ClientID %>")._dateInput._textBoxElement.readOnly = false;
            $find("<%= rdpEffDate.ClientID %>")._dateInput.Owner._popupButton.style.display = "";
            $find("<%= rdpTermDate.ClientID %>")._dateInput._textBoxElement.readOnly = false;
            $find("<%= rdpTermDate.ClientID %>")._dateInput.Owner._popupButton.style.display = "";
            document.getElementById("<%= lblrtbAuthNum.ClientID %>").style.display = "";
            document.getElementById("<%= ucResponse.ClientID %>" + "_lblFollowupDate").style.display = "";
        }
    }

    function imgWebsite_OnClientClick(sender) {
        BindUrl();
        return false;
    }

    function BindUrl() {
        var rgUrlWebsite = $find("<%= rgUrlWebsite.ClientID %>").get_masterTableView();
        wsPreAuthQueue.GetCarrierWebsite(document.getElementById("<%= hfStuInsInfoId.ClientID %>").value, GetCarrierWebsiteSuccess, GetCarrierWebsiteFailure);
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
            }
            else {
                scrollArea.style.height = dataHeight + "px";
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

    //Added by Rajaganapathy P  for InjPreAuthMedRecord.trdx report calling.
    function lnkInjuryInfo_OnClientClick(sender) {          
        if (document.getElementById("<%= hfStatus.ClientID%>").value != "Queue") {
            if ($find("<%= rcbInjuryId.ClientID%>").get_value() == "") {
                alert("Please select an Injury");
                return false;
            }
        }
        $find("<%= ralpCueCard.ClientID %>").show("<%= tblPreAuthCue.ClientID %>");
        var paramlist = "+P_INJ_INC_ID=" + document.getElementById("<%= hfInjuryId.ClientID %>").value + "+P_SHOW_PROV_ATT_FLAG=N" + "+P_ADD_PATH=Y";
        wsPreAuthQueue.RunCoverSheetReport(paramlist, "InjPreAuthMedRecord", InjuryInfoSuccess, InjuryInfoFailure);
        return false;
    }

    function InjuryInfoSuccess(retval) {
        if (retval.split("|")[0] == "SUCCESS") {
            document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
            $find("<%=rbFile.ClientID%>").click();
        }
        else {
            alert(retval.split("|")[1]);
        }
        $find("<%= ralpCueCard.ClientID %>").hide("<%= tblPreAuthCue.ClientID %>");
        return false;
    }

    function InjuryInfoFailure(result) {
        $find("<%= ralpCueCard.ClientID %>").hide("<%= tblPreAuthCue.ClientID %>");
        alert(result.get_message());
    }
    //Report Calling Code ends.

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

    //Added To Select pre-Auth 

    function BindEmptyrgSelectPreAuthGrid() {
        $find("<%=rgSelectPreAuth.ClientID %>").get_masterTableView().set_dataSource(new Array());
        $find("<%=rgSelectPreAuth.ClientID %>").get_masterTableView().dataBind();
        $find("<%= rwSelectPreAuth.ClientID  %>").show();
        return false;
    }

    function rgSelectPreAuth_OnGridCreated(sender, args) {
        var scrollArea = sender.GridDataDiv;
        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

        if (scrollArea != null) {
            if (250 > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
                sender.GridHeaderDiv.style.marginRight = "0px";
                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
            else {
                scrollArea.style.height = (250 * 0.67) + "px";
                sender.GridHeaderDiv.style.marginRight = "17px";
                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
        }
    }

    function rwSelectPreAuth_OnClientShow(sender, args) {
        rgSelectPreAuth_OnGridCreated($find("<%= rgSelectPreAuth.ClientID %>"), '');
    }

    function rwSelectPreAuth_OnClientClose(sender, args) {
        $telerik.findElement(document, "cbShowAll").checked = false;
        return false;
    }

    function lnkSelectPreAuth_OnClientClick(sender) {
        BindrgSelectPreAuth();
        return false;
    }

    function BindrgSelectPreAuth() {
        $find("<%= ralpCueCard.ClientID %>").show("<%= tblSelectPreAuth.ClientID %>");
        var rgSelectPreAuth = $find("<%= rgSelectPreAuth.ClientID %>").get_masterTableView();
        var cbShowAll;
        if ($telerik.findElement(document, "cbShowAll").checked == true)
            cbShowAll = "Y";
        else
            cbShowAll = "N";
        wsPreAuthQueue.SelectPreAuth(document.getElementById("<%= hfStuId.ClientID%>").value, document.getElementById("<%= hfPolicynumber.ClientID%>").value, document.getElementById("<%= hfPmInsCarId.ClientID%>").value, cbShowAll, GetSelectPreAuthSuccess, GetSelectPreAuthFailure);
    }

    function GetSelectPreAuthSuccess(list) {
        var rgSelectPreAuth = $find("<%= rgSelectPreAuth.ClientID %>").get_masterTableView();
        if (list.length > 0) {
            if (list[0]._ErrMsg == "SUCCESS") {
                rgSelectPreAuth.clearSelectedItems();
                rgSelectPreAuth.set_virtualItemCount(list[0].RowCount);
                rgSelectPreAuth.set_dataSource(list);
                rgSelectPreAuth.dataBind();
                $find("<%= rwSelectPreAuth.ClientID%>").show();
            }
            else {
                alert(list[0]._ErrMsg);
            }
        }
        else {
            BindEmptyrgSelectPreAuthGrid();
        }
        $find("<%= rwSelectPreAuth.ClientID %>").set_height(document.getElementById("<%= tblSelectPreAuth.ClientID %>").clientHeight + 50);
        $find("<%= ralpCueCard.ClientID %>").hide("<%= tblSelectPreAuth.ClientID %>");
        return false;
    }

    function GetSelectPreAuthFailure(list) {
        $find("<%= ralpCueCard.ClientID %>").hide("<%= tblSelectPreAuth.ClientID %>");
        alert(list.get_message());
        return false;
    }

    function rbSelectPreAuth_OnClientClicked(sender, args) {
        $find("<%= rtbAuthNum.ClientID %>").set_value("");
        $find("<%= rdpEffDate.ClientID %>").set_selectedDate(null);
        $find("<%= rdpTermDate.ClientID %>").set_selectedDate(null);

        var rtbDx = $find("<%= rtbDx1.ClientID %>").get_id().split("rtbDx")[0];
        var rtbCPT = $find("<%= rtbCPT1.ClientID %>").get_id().split("rtbCPT")[0];

        for (var dxcount = 1; dxcount < 16; dxcount++) {
            var dxId = $find(rtbDx + "rtbDx" + String(dxcount));
            dxId.set_value("");
            dxId._textBoxElement.readOnly = false;
            dxId.get_styles().EnabledStyle[0] += "background-color: white;";
            dxId.updateCssClass();
        }

        for (var cptcount = 1; cptcount < 16; cptcount++) {
            var CPTId = $find(rtbCPT + "rtbCPT" + String(cptcount));
            CPTId.set_value("");
            CPTId._textBoxElement.readOnly = false;
            CPTId.get_styles().EnabledStyle[0] += "background-color: white;";
            CPTId.updateCssClass();
        }

        var selectedItem = $find("<%= rgSelectPreAuth.ClientID %>").get_masterTableView().get_selectedItems()[0];
        if (selectedItem != undefined) {
            $find("<%= rtbAuthNum.ClientID%>").set_value(selectedItem.getDataKeyValue("_authorizationNumber"));
            $find("<%= rtbVisitCount.ClientID%>").set_value(selectedItem.getDataKeyValue("_visit_count"));
            if (selectedItem.getDataKeyValue("_effective_date") != null)
                $find("<%= rdpEffDate.ClientID %>").set_selectedDate(new Date(selectedItem.getDataKeyValue("_effective_date")));
            else
                $find("<%= rdpEffDate.ClientID %>").set_selectedDate(null);
            if (selectedItem.getDataKeyValue("_termination_date") != null)
                $find("<%= rdpTermDate.ClientID %>").set_selectedDate(new Date(selectedItem.getDataKeyValue("_termination_date")));
            else
                $find("<%= rdpTermDate.ClientID %>").set_selectedDate(null);

            if (selectedItem.getDataKeyValue("_dx_code") != null) {
                var dxCodes = "";
                dxCodes = selectedItem.getDataKeyValue("_dx_code").split(",");
                for (var dxcount = 0; dxcount < dxCodes.length; dxcount++) {
                    if ($find(rtbDx + "rtbDx" + String(dxcount + 1)) != "undefined") {
                        $find(rtbDx + "rtbDx" + String(dxcount + 1)).set_value(dxCodes[dxcount].trim());
                        $find(rtbDx + "rtbDx" + String(dxcount + 1))._textBoxElement.readOnly = true;
                    }
                }
            }

            if (selectedItem.getDataKeyValue("_cpt_code") != null) {
                var cpt_code = "";
                cpt_code = selectedItem.getDataKeyValue("_cpt_code").split(",");

                for (var cptcount = 0; cptcount < cpt_code.length; cptcount++) {
                    if ($find(rtbCPT + "rtbCPT" + String(cptcount + 1)) != "undefined") {
                        $find(rtbCPT + "rtbCPT" + String(cptcount + 1)).set_value(cpt_code[cptcount]);
                        $find(rtbCPT + "rtbCPT" + String(cptcount + 1))._textBoxElement.readOnly = true;
                    }
                }
            }

            document.getElementById("<%= hfPrevPreAuthID.ClientID %>").value = selectedItem.getDataKeyValue("_ads_pre_auth_id");

            if (document.getElementById("<%= lblPolicyNumDisp.ClientID %>").innerHTML != selectedItem.getDataKeyValue("_policy_number")) {
                var rgSelectPreAuth = $find("<%= rgSelectPreAuth.ClientID %>").get_masterTableView();
                var result = confirm("Are you sure you want to overwrite the Policy Number?");
                if (result == true) {
                    document.getElementById("<%= hfPrevPolicynumber.ClientID %>").value = selectedItem.getDataKeyValue("_policy_number");
                }
                else {
                    rgSelectPreAuth.clearSelectedItems();
                    $find("<%= rtbAuthNum.ClientID%>").set_value("");
                    $find("<%= rdpEffDate.ClientID %>").set_selectedDate(null);
                    $find("<%= rdpTermDate.ClientID %>").set_selectedDate(null);
                    for (var dxcount = 1; dxcount < 16; dxcount++) {
                        var dxId = $find(rtbDx + "rtbDx" + String(dxcount));
                        dxId.set_value("");
                        dxId._textBoxElement.readOnly = false;
                        dxId.get_styles().EnabledStyle[0] += "background-color: white;";
                        dxId.updateCssClass();
                    }
                    for (var cptcount = 1; cptcount < 16; cptcount++) {
                        var CPTId = $find(rtbCPT + "rtbCPT" + String(cptcount));
                        CPTId.set_value("");
                        CPTId._textBoxElement.readOnly = false;
                        CPTId.get_styles().EnabledStyle[0] += "background-color: white;";
                        CPTId.updateCssClass();
                    }
                    $find("<%= rtbAuthNum.ClientID %>")._textBoxElement.readOnly = false;
                    $find("<%= rdpEffDate.ClientID %>")._dateInput._textBoxElement.readOnly = false;
                    $find("<%= rdpEffDate.ClientID %>")._dateInput.Owner._popupButton.style.display = "";
                    return false;
                }
            }
            $find("<%= rtbAuthNum.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rdpEffDate.ClientID %>")._dateInput._textBoxElement.readOnly = true;
            $find("<%= rdpEffDate.ClientID %>")._dateInput.Owner._popupButton.style.display = "none";
            $find("<%= rwSelectPreAuth.ClientID%>").close();
            return false;
        }
        else {
            alert("Please select a record");
        }
    }

    function cbShowAll_onclick(sender) {
        BindrgSelectPreAuth();
    }

    function rcbCarrierName_OnClientItemRequesting(sender, args) {
        args.get_context()["matchStr"] = sender.get_text();
        args.get_context()["StuID"] = document.getElementById("<%= hfStuId.ClientID%>").value;
    }

    function rcbCarrierName_OnClientItemsRequested(sender, args) {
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
                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                        sender.get_items().clear();
                        return false;
                    }
                }
            }
        }
    }

    function rcbCarrierName_OnClientDropDownClosed(sender, args) {
        if (sender.get_value() == "") {
            sender.clearSelection();
            sender.clearItems();
            ClearInsDtlsRecord();
        }
        else
            document.getElementById("<%= hfStuInsInfoId.ClientID %>").value = $find("<%= rcbCarrierName.ClientID%>").get_value();
        wsPreAuthQueue.MngStuCarInfoDtls(document.getElementById("<%= hfInjuryId.ClientID %>").value, $find("<%= rcbCarrierName.ClientID%>").get_value(), MngStuCarInfoDtlsSuccess, getInfoFailure);
    }

    function rcbCarrierName_OnClientKeyPressing(sender, args) {
        if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
            sender.showDropDown();
        }
        if (sender.get_highlightedItem() != null) {
            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                sender.set_value(sender.get_highlightedItem().get_value());
            }
        }
    }

    function rcbInjuryId_OnClientItemRequesting(sender, args) {
        args.get_context()["matchStr"] = sender.get_text();

        if (document.getElementById("<%= hfStuId.ClientID%>").value != "") {
            args.get_context()["StuID"] = document.getElementById("<%= hfStuId.ClientID%>").value;
        }
        else {
            args.get_context()["StuID"] = "NULL";
        }

        if (document.getElementById("<%= hfAdsPreAuthId.ClientID%>").value != "") {
            args.get_context()["AdsPreAuthID"] = document.getElementById("<%= hfAdsPreAuthId.ClientID%>").value;
        }
        else {
            args.get_context()["AdsPreAuthID"] = "NULL";
        }

        if (document.getElementById("<%= hfGrpId.ClientID%>").value != "") {
            args.get_context()["GrpID"] = document.getElementById("<%= hfGrpId.ClientID%>").value;
        }
        else {
            args.get_context()["GrpID"] = "NULL";
        }

        if (document.getElementById("<%= hfInjuryId.ClientID %>").value != "")
            args.get_context()["InjIncID"] = document.getElementById("<%= hfInjuryId.ClientID %>").value;
        else
            args.get_context()["InjIncID"] = "NULL";
    }

    function rcbInjuryId_OnClientItemsRequested(sender, args) {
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
                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                        sender.get_items().clear();
                        return false;
                    }
                }
            }
            if (sender.get_items().get_count() == 1) {
                sender.findItemByValue(sender.get_items().getItem(0).select());
                sender.hideDropDown();
            }
        }
    }

    function rcbInjuryId_OnClientSelectedIndexChanged(sender, args) {
        if (sender.get_value() != "") {
            document.getElementById("<%= hfInjuryId.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("inj_inc_id");
            if (sender.get_selectedItem().get_attributes().getAttribute("txn_id") != undefined) {
                document.getElementById("<%= hfAdsPreAutQueTxnId.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("txn_id");
                wsPreAuthQueue.MngViewPreAuthInfo(document.getElementById("<%= hfAdsPreAutQueTxnId.ClientID %>").value, MngViewPreAuthInfoSuccess, getInfoFailure);
            }
            else {
                document.getElementById("<%= hfAdsPreAutQueTxnId.ClientID %>").value = "";
            }
        }
    }

    function lnkInjuryDetails_OnClientClick(sender, args) {
        if ($find("<%= rcbInjuryId.ClientID%>").get_value() == "") {
            alert("Please select an Injury.");
            return false;
        }
        var inj_inc_id = "";
        if ($find("<%= rcbInjuryId.ClientID%>").get_value() != "") {
            inj_inc_id = $find("<%= rcbInjuryId.ClientID%>").get_selectedItem().get_attributes().getAttribute("inj_inc_id");
        }

        $find("<%= rwMngInjDetails.ClientID %>").show();
        if (document.getElementById("<%= hfStatus.ClientID %>").value == "Edit") {
            $find("<%= rwMngInjDetails.ClientID %>").set_title("Inj ID: " + inj_inc_id + ", Date: " + document.getElementById("<%= lblDOIDisp.ClientID %>").innerHTML + ", Name: " + document.getElementById("<%= lblStuNameDisp.ClientID %>").innerHTML);
        }
        $find('<%= ralpCueCard.ClientID %>').show('<%= tblMngInjDetails.ClientID %>');
        wsPreAuthQueue.GetInjDet(inj_inc_id, GetInjDetSuccess, GetInjDetFailure);
        return false;
    }

    function GetInjDetSuccess(InjDetList) {
        var InjDate = "";
        var rgMngInjDetails = $find('<%= rgMngInjDetails.ClientID %>').get_masterTableView();
        if (InjDetList.length > 0) {
            if (InjDetList[0].ErrMsg == "SUCCESS") {
                rgMngInjDetails.set_dataSource(InjDetList);
                rgMngInjDetails.dataBind();
                document.getElementById("<%= lblSportVal.ClientID %>").innerHTML = InjDetList[0].Sport;
                document.getElementById("<%= lblBodyAreaVal.ClientID %>").innerHTML = InjDetList[0].BodyArea;
                document.getElementById("<%= lblBodyPartVal.ClientID %>").innerHTML = InjDetList[0].BodyPart;
                document.getElementById("<%= lblSideVal.ClientID %>").innerHTML = InjDetList[0].InjurySide;
                document.getElementById("<%= lblPlayStatVal.ClientID %>").innerHTML = InjDetList[0].PlayStatus;
                InjDate = InjDetList[0].InjuryDate;
            }
            else {
                $find('<%= ralpCueCard.ClientID %>').hide('<%= tblMngInjDetails.ClientID %>');
                alert(InjDetList[0].ErrMsg);
            }
        }
        else {
            $find('<%= rgMngInjDetails.ClientID %>').get_masterTableView().set_dataSource(new Array());
            $find('<%= rgMngInjDetails.ClientID %>').get_masterTableView().dataBind();
        }
        var inj_inc_id = "";
        if ($find("<%= rcbInjuryId.ClientID%>").get_value() != "") {
            inj_inc_id = $find("<%= rcbInjuryId.ClientID%>").get_selectedItem().get_attributes().getAttribute("inj_inc_id");
        }
        if (document.getElementById("<%= hfStatus.ClientID %>").value == "New") {
            $find("<%= rwMngInjDetails.ClientID %>").set_title("Inj ID: " + inj_inc_id + ", Date: " + InjDate + ", Name: " + document.getElementById("<%= hfStudName.ClientID %>").value);
        }
        wsPreAuthQueue.GetTrmtDet(inj_inc_id, GetTrmtDetSuccess, GetTrmtDetFailure);
        rgMngInjDetails_OnGridCreated($find('<%= rgMngInjDetails.ClientID %>'), '');
        $find("<%= rwMngInjDetails.ClientID %>").set_height(document.getElementById("<%= tblMngInjDetails.ClientID %>").clientHeight + 50);
    }

    function GetInjDetFailure() {
        alert("Problem in Loading Injury Details. Please contact Administrator.");
        $find('<%= ralpCueCard.ClientID %>').hide('<%= tblMngInjDetails.ClientID %>');
    }

    function GetTrmtDetSuccess(TrmtDetList) {
        var rgMngTrmtDet = $find('<%= rgMngTrmtDet.ClientID %>').get_masterTableView();
        if (TrmtDetList.length > 0) {
            if (TrmtDetList[0].ErrMsg == "SUCCESS") {
                rgMngTrmtDet.set_dataSource(TrmtDetList);
                rgMngTrmtDet.dataBind();
            }
            else {
                alert(TrmtDetList[0].ErrMsg);
            }
        }
        else {
            $find('<%= rgMngTrmtDet.ClientID %>').get_masterTableView().set_dataSource(new Array());
            $find('<%= rgMngTrmtDet.ClientID %>').get_masterTableView().dataBind();
        }
        rgMngInjDetails_OnGridCreated($find('<%= rgMngTrmtDet.ClientID %>'), '');
        $find("<%= rwMngInjDetails.ClientID %>").set_height(document.getElementById("<%= tblMngInjDetails.ClientID %>").clientHeight + 50);
        $find('<%= ralpCueCard.ClientID %>').hide('<%= tblMngInjDetails.ClientID %>');
    }

    function GetTrmtDetFailure() {
        alert("Problem in Loading Treatment Details. Please contact Administrator.");
        $find('<%= ralpCueCard.ClientID %>').hide('<%= tblMngInjDetails.ClientID %>');
    }

    function rgMngInjDetails_OnGridCreated(sender, args) {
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
        var decideHeight = 130;
        if (decideHeight > dataHeight) {
            scrollArea.style.height = dataHeight + 17 + "px";
        }
        else {
            scrollArea.style.height = decideHeight + "px";
        }
    }

    //View Response History
    function imgVwRespHist_OnClientClick(sender) {
        if ($find("<%= rcbInjuryId.ClientID%>").get_value() == "") {
            alert("Please select an Injury");
            return false;
        }
        BindRespHist();
        return false;
    }
    function rgRespHist_OnCommand(sender, args) {
        args.set_cancel(true);
        if (args.get_commandName() == "Sort") {
            BindRespHist();
        }
    }

    function rgRespHist_GridCreated(sender, args) {
        var scrollArea = sender.GridDataDiv;
        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

        if (scrollArea != null) {
            if (150 > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = dataHeight + "px";
            }
        }
    }

    function rwRespHist_OnClientShow(sender, args) {
        rgRespHist_GridCreated($find("<%= rgRespHist.ClientID %>"), '');
        return false;
    }

    function BindEmpRespHist() {
        $find("<%=rgRespHist.ClientID %>").get_masterTableView().set_dataSource(new Array());
        $find("<%=rgRespHist.ClientID %>").get_masterTableView().dataBind();
        $find("<%= rwRespHist.ClientID  %>").show();
        return false;
    }

    function BindRespHist() {
        $find("<%= ralpCueCard.ClientID %>").show("<%= rgRespHist.ClientID %>");
        wsPreAuthQueue.GetResponseType(document.getElementById("<%= hfAdsPreAutQueTxnId.ClientID %>").value, $find("<%= rgRespHist.ClientID %>").get_masterTableView().get_sortExpressions().toString(), GetRespHistSuccess, GetRespHistFailure);
        return false;
    }
    function GetRespHistSuccess(ResponseList) {
        var rgRespHist = $find("<%= rgRespHist.ClientID %>").get_masterTableView();
        if (ResponseList.length > 0) {
            if (ResponseList[0].ErrMsg == "SUCCESS") {
                rgRespHist.set_virtualItemCount(ResponseList[0].RowCount);
                rgRespHist.set_dataSource(ResponseList);
                rgRespHist.dataBind();
                $find("<%= rwRespHist.ClientID  %>").show();
            }
            else {
                alert(ResponseList[0].ErrMsg);
            }
        }
        else {
            BindEmpRespHist();
        }
        $find("<%= ralpCueCard.ClientID %>").hide("<%= rgRespHist.ClientID %>");
        return false;
    }

    function GetRespHistFailure() {
        $find("<%= ralpCueCard.ClientID %>").hide("<%= rgRespHist.ClientID %>");
        alert("Problem in getting History. Please contact Administrator.");
    }    

    function imgViewAttachments(AdsPreAuthCallRespId) {
        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPreAuthViewAttach").value = "PreAuthViewAttach";
        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "ADS_PRE_AUTH_CALL_RESP_ID";
        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPmAdsPreAuthCallRespId").value = AdsPreAuthCallRespId;
        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfShowAccumulator").value = "SHOW_ACCUM";
        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachments for PreAuth -" + " / Student: " + document.getElementById("<%= hfStudName.ClientID %>").value + " / School: " + document.getElementById("<%= hfSchoolName.ClientID %>").value + " / Injury ID - " + document.getElementById("<%= hfInjuryId.ClientID %>").value;
        $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
        GetBindAttachments();
        return false;
    }

    function lblrtbAuthNumber() {
        var responseStatus = $find("<%= ucResponse.ClientID %>" + "_rcbRespStatus").get_text();
        if (responseStatus == "Approved") {
            document.getElementById("<%= lblrtbAuthNum.ClientID%>").style.display = "";
        }
        else {
            document.getElementById("<%= lblrtbAuthNum.ClientID%>").style.display = "none";
        }
    }

</script>
<asp:HiddenField ID="hfStudName" runat="server" />
<telerik:RadWindow EnableShadow="true" Skin="Web20" Behaviors="Move" KeepInScreenBounds="true"
    ID="rwPreAuthCue" Title="Pre-Auth Cue Card" Opacity="100" VisibleStatusbar="false"
    DestroyOnClose="true" Width="1100px"  runat="server" Modal="true">
    <ContentTemplate>
        <asp:HiddenField ID="hfAdsPreAutQueTxnId" runat="server" />
        <asp:HiddenField ID="hfInjuryId" runat="server" />
        <asp:HiddenField ID="hfAdsPreAuthId" runat="server" />
        <asp:HiddenField ID="hfPrevPreAuthID" runat="server" />
        <asp:HiddenField ID="hfStuInsInfoId" runat="server" />
        <asp:HiddenField ID="hfFrontAttID" runat="server" />
        <asp:HiddenField ID="hfBackAttID" runat="server" />
        <asp:HiddenField ID="hfparam" runat="server" />
        <asp:HiddenField ID="hfStatus" runat="server" />
        <asp:HiddenField ID="hfPolicynumber" runat="server" />
        <asp:HiddenField ID="hfPrevPolicynumber" runat="server" />
        <asp:HiddenField ID="hfPmInsCarId" runat="server" />
        <asp:HiddenField ID="hfStuId" runat="server" />
        <asp:HiddenField ID="hfGrpId" runat="server" />
        <asp:HiddenField ID="hfSchoolName" runat="server" />
        <asp:HiddenField ID="hfProvCount" runat="server" />
        <asp:HiddenField ID="hfAobCount" runat="server" />

        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
        <table id="tblPreAuthCue" runat="server" width="98%">
            <tr>
                <td style="padding-top: 0px; padding-bottom: 0px;">
                    <table width="100%" style="padding-top: 3px; padding-bottom: 3px; border-bottom-style: solid; border-bottom-width: 1px; border-bottom-color: #808080;">
                        <tr>
                            <td valign="top" style="width: 24%;">
                                <table cellpadding="1" cellspacing="1">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="width: 61px">

                                                        <asp:Label ID="lblInjID" runat="server" Text="Injury ID"></asp:Label>
                                                    </td>
                                                    <td id="tdrcbInjuryId" runat="server">
                                                        <telerik:RadComboBox ID="rcbInjuryId" runat="server" AppendDataBoundItems="true" DropDownWidth="470px"
                                                            EmptyMessage="Select" Width="160px" EnableLoadOnDemand="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                            EnableTextSelection="true" HighlightTemplatedItems="true" AutoPostBack="false"
                                                            OnClientItemsRequesting="rcbInjuryId_OnClientItemRequesting" OnClientItemsRequested="rcbInjuryId_OnClientItemsRequested"
                                                            OnClientKeyPressing="rcbCarrierName_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbInjuryId_OnClientSelectedIndexChanged">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 110px">
                                                                            <asp:Label ID="lblInjuryId" runat="server" Text="Injury Id"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 140px">
                                                                            <asp:Label ID="lblInjDate" runat="server" Text="Injury Date"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 140px">
                                                                            <asp:Label ID="lblBodyArea" runat="server" Text="Body Area"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 135px">
                                                                            <asp:Label ID="lblBodyPart" runat="server" Text="Body Part"></asp:Label>
                                                                        </td>
                                                                        <td id="tdTxnId" runat="server" align="left" style="width: 100px">
                                                                            <asp:Label ID="lblTxnId" runat="server" Text="Txn Id"></asp:Label>
                                                                        </td>
                                                                        <td id="tdRenewFlag" runat="server" align="left" style="width: 100px">
                                                                            <asp:Label ID="lblRenewFlag" runat="server" Text="Renew ?"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 90px;">
                                                                #= Text #
                                                                </td>
                                                                <td align="left" style="width: 115px;" >
                                                                #= Attributes.injury_date #     
                                                                </td>
                                                                <td align="left" style="width: 115px;">
                                                                #= Attributes.body_area  #     
                                                                </td>
                                                                <td align="left" style="width: 120px;">
                                                                #= Attributes.body_part  #     
                                                                </td>
                                                                 <td id="ItemTxnID" runat="server" align="left" style="width: 90px;">
                                                                #= Attributes.txn_id  #     
                                                                </td>
                                                                <td align="left" style="width: 90px;">
                                                                #= Attributes.renew_flag  #     
                                                                </td>  
                                                            </tr>
                                                            </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetInjuryList">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table cellpadding="1" cellspacing="1">
                                                <tr>
                                                    <td style="white-space: nowrap;" colspan="2">
                                                        <asp:Label ID="lblPreAuthNo" Text="Pre-Auth" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:ImageButton ID="imgPhone" runat="server" ImageUrl="~/Picture/telphone.png" Width="15px"
                                                            OnClientClick="javascript:return false;" Height="15px" Style="cursor: default" />
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbPreAuthPh" runat="server" MaxLength="80" TabIndex="1"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td>
                                                        <asp:ImageButton ID="imgWebsite" runat="server" ImageUrl="~/Picture/website.jpg"
                                                            OnClientClick="return imgWebsite_OnClientClick(this);" ToolTip="Carrier Website Address"
                                                            Width="18px" Height="18px" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <table cellpadding="1" cellspacing="1">
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblCarrierName" Text="Carrier: " runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                    </td>
                                                    <td style="white-space: normal" id="tdlblCarrier" runat="server">
                                                        <asp:Label ID="lblCarNameDisp" runat="server" SkinID="clsPreAuthrtbFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                    <td id="tdComboCarrier" runat="server">
                                                        <telerik:RadComboBox ID="rcbCarrierName" runat="server" AppendDataBoundItems="true" DropDownWidth="450px"
                                                            EmptyMessage="" Width="230px" EnableLoadOnDemand="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                            EnableTextSelection="true" HighlightTemplatedItems="true" Filter="StartsWith" AutoPostBack="false"
                                                            OnClientItemsRequesting="rcbCarrierName_OnClientItemRequesting" OnClientItemsRequested="rcbCarrierName_OnClientItemsRequested"
                                                            OnClientKeyPressing="rcbCarrierName_OnClientKeyPressing" OnClientDropDownClosed="rcbCarrierName_OnClientDropDownClosed">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 190px">
                                                                            <asp:Label ID="lblCarrier" runat="server" Text="Carrier"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 170px">
                                                                            <asp:Label ID="lblAddress" runat="server" Text="Address"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 90px">
                                                                            <asp:Label ID="lblCity" runat="server" Text="City"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 80px">
                                                                            <asp:Label ID="lblState" runat="server" Text="State"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 90px">
                                                                            <asp:Label ID="lblZip" runat="server" Text="Zip"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 190px;">
                                                                #= Text #
                                                                </td>
                                                                <td align="left" style="width: 170px;" >
                                                                #= Attributes.car_address_1 #     
                                                                </td>
                                                                <td align="left" style="width: 90px;">
                                                                #= Attributes.car_city #     
                                                                </td>
                                                                <td align="left" style="width: 80px;">
                                                                #= Attributes.car_state #     
                                                                </td>
                                                                <td align="left" style="width: 90px;" >
                                                                #= Attributes.car_zip #     
                                                                </td>
                                                            </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                       <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetCarrierName">
                                                       </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td valign="top" style="width: 24%">
                                <table cellpadding="1" cellspacing="1">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblSclName" Text="School:" runat="server" SkinID="clsPreauthlblFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblSclNameDisp" runat="server" SkinID="clsPreAuthrtbFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblNPI" Text="NPI:" runat="server" SkinID="clsPreauthlblFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblNPIdisp" runat="server" SkinID="clsPreAuthrtbFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblGrpTaxID" Text="Tax ID:" runat="server" SkinID="clsPreauthlblFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblDispGrpTaxID" runat="server" SkinID="clsPreAuthrtbFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td valign="top" style="width: 24%">
                                <table cellpadding="0" cellspacing="0">
                                    <tr>
                                        <td>
                                            <table cellpadding="1" cellspacing="1">
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblProvName" Text="Provider:" runat="server" SkinID="clsPreauthlblFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblProvNameDisp" runat="server" SkinID="clsPreAuthrtbFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table cellpadding="1" cellspacing="1">
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblProvNPI" Text="NPI:" runat="server" SkinID="clsPreauthlblFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblProvNPIDisp" runat="server" SkinID="clsPreAuthrtbFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table cellpadding="1" cellspacing="1">
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblGrpNum" Text="Group #:" runat="server" SkinID="clsPreauthlblFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblGrpNumDisp" runat="server" SkinID="clsPreAuthrtbFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table cellpadding="1" cellspacing="1">
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblNetWork" Text="Network: " runat="server" SkinID="clsPreauthlblFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblNetWorkDisp" runat="server" SkinID="clsPreAuthrtbFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td style="width: 24%">
                                <table cellpadding="0" cellspacing="0">
                                    <tr>
                                        <td>
                                            <table cellpadding="1" cellspacing="1">
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblStuName" Text="Student:" runat="server" SkinID="clsPreauthlblFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblStuNameDisp" runat="server" SkinID="clsPreAuthrtbFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table cellpadding="1" cellspacing="1">
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblDOB" Text="DOB:" runat="server" SkinID="clsPreauthlblFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblDOBDisp" runat="server" SkinID="clsPreAuthrtbFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table cellpadding="1" cellspacing="1">
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblPolicyNum" Text="Policy #: " runat="server" SkinID="clsPreauthlblFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblPolicyNumDisp" runat="server" SkinID="clsPreAuthrtbFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table cellpadding="1" cellspacing="1">
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblSubName" Text="Subscriber: " runat="server" SkinID="clsPreauthlblFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblSubsNameDisp" runat="server" SkinID="clsPreAuthrtbFont" Style="vertical-align: middle;"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" colspan="4" style="padding-bottom: 0px">
                                <table>
                                    <tr>
                                        <td valign="top" style="white-space: nowrap">
                                            <asp:Label ID="lblDOI" runat="server" Text="Date of Injury:" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td id="tdDOIDisp" runat="server" valign="top" style="white-space: nowrap; padding-top: 0px;">
                                            <asp:Label ID="lblDOIDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                        </td>
                                        <td valign="top" style="white-space: nowrap; padding-left: 10px">
                                            <asp:Label ID="lblInjDxCodes" runat="server" Text="Dx Codes:" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td id="tdDxDisp" runat="server" valign="top" style="padding-top: 0px;">
                                            <asp:Label ID="lblDxDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                        </td>
                                        <td valign="top" style="white-space: nowrap; padding-left: 10px">
                                            <asp:Label ID="lblCPt" runat="server" Text="CPT Codes:" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td id="tdCPTDisp" runat="server" valign="top" style="white-space: nowrap; padding-top: 0px;">
                                            <asp:Label ID="lblCPTDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td align="right">
                                <telerik:RadButton ID="btnCopyDXandCPT" runat="server" Text="Copy DX and CPT Codes"
                                    AutoPostBack="false" OnClientClicked="btnCopyDXandCPT_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                            <td>
                                <asp:ImageButton ID="imgVwRespHist" Width="20px" Height="20px" runat="server" ImageUrl="~/Picture/History.jpg"
                                    OnClientClick="return imgVwRespHist_OnClientClick(this);"
                                    ToolTip="View Response History" />
                            </td>
                            <td style="padding-left: 350px; white-space: nowrap;" align="right">
                                <asp:LinkButton ID="lnkAttachDoc" runat="server" Text="Insurance ID Front" SkinID="NoBold"
                                    ForeColor="Blue" Style="display: none;"></asp:LinkButton>
                            </td>
                            <td style="padding-left: 50px; white-space: nowrap" align="right">
                                <asp:LinkButton ID="lnkAttachDoc_2" runat="server" Text="Insurance ID Back" SkinID="NoBold"
                                    ForeColor="Blue" Style="display: none;"></asp:LinkButton>
                            </td>
                            <td id="tdSelectPreAuth" runat="server" style="padding-left: 50px; white-space: nowrap" align="right">
                                <asp:LinkButton ID="lnkSelectPreAuth" runat="server" Text="Select Pre-Auth" SkinID="NoBold"
                                    ForeColor="Blue" OnClientClick="return lnkSelectPreAuth_OnClientClick(this)"></asp:LinkButton>
                            </td>
                            <td style="padding-left: 25px; white-space: nowrap" align="right">
                                <asp:LinkButton ID="lnkInjuryInfo" runat="server" Text="Injury Info" SkinID="NoBold"
                                    ForeColor="Blue" OnClientClick="return lnkInjuryInfo_OnClientClick(this)"></asp:LinkButton>
                            </td>
                            <td style="padding-left: 25px; white-space: nowrap" align="right">
                                <asp:LinkButton ID="lnkInjuryDetails" runat="server" Text="Injury Details" SkinID="NoBold"
                                    ForeColor="Blue" OnClientClick="return lnkInjuryDetails_OnClientClick(this)"></asp:LinkButton>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblError" runat="server"></asp:Label>
                            </td>
                        </tr>
                    </table>
                    <fieldset style="padding-bottom: 0px; padding-top: 0px">
                        <legend>
                            <table>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblPreAuthInfo" runat="server" Text="Pre-Auth Info: "></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </legend>
                        <table width="100%" runat="server" cellpadding="0" cellspacing="0">
                            <tr>
                                <td style="width: 100px;vertical-align:top">
                                    <asp:Label ID="lblAuthNum" runat="server" Text="Authorization Number:" SkinID="clsPreauthlblFont"></asp:Label>
                                </td>
                                <td style="width: 160px;vertical-align:top">
                                    <telerik:RadTextBox ID="rtbAuthNum" runat="server" MaxLength="20" TabIndex="2" SkinID="clsPreAuthrtbFont" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="140px">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblrtbAuthNum" runat="server" Text="*" ForeColor="Red" Style="display: none;"></asp:Label>
                                </td>
                                <td  style="width: 80px; padding-left: 1px;vertical-align:top">
                                    <asp:Label ID="lblEffDate" runat="server" Text="Auth Eff Date:" SkinID="clsPreauthlblFont"></asp:Label>
                                </td>
                                <td style="width: 120px;vertical-align:top; white-space: nowrap" >
                                    <telerik:RadDatePicker ID="rdpEffDate" SkinID="clsPreAuthrtbFont" runat="server" DateInput-DateFormat="MM-dd-yyyy" Width="100px">
                                        <DateInput ID="dirdpEffDate" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3" onkeydown="PreventBackSpaceTemp(this, event);" runat="server">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                                <td style="width: 92px; padding-left: 1px;vertical-align:top">
                                    <asp:Label ID="lblTermDate" runat="server" Text="Auth Term Date:" SkinID="clsPreauthlblFont"></asp:Label>
                                </td>
                                <td style="width: 120px;vertical-align:top">
                                    <telerik:RadDatePicker ID="rdpTermDate" runat="server" SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy" Width="100px">
                                        <DateInput ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4" onkeydown="PreventBackSpaceTemp(this, event);" runat="server">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:CompareValidator ID="cvTermDate" runat="server" ControlToCompare="rdpEffDate"
                                        Style="color: Red;" Display="Dynamic" Type="Date" ControlToValidate="rdpTermDate" ValidationGroup="vgTermDate"
                                        ErrorMessage="<br>Term date should be greater than Effective date" Operator="GreaterThanEqual"></asp:CompareValidator>
                                </td>
                                <td  style="width: 70px;vertical-align:top">
                                    <asp:Label ID="lblVisitCount" runat="server" Text="Authorized Visit Count:" SkinID="clsPreauthlblFont"></asp:Label>
                                </td>
                                <td style="vertical-align:top">
                                    <telerik:RadNumericTextBox ID="rtbVisitCount" runat="server" MaxLength="20" TabIndex="5" onkeydown="PreventBackSpaceTemp(this, event);"
                                        SkinID="clsPreAuthrtbFont" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        NumberFormat-DecimalDigits="0">
                                    </telerik:RadNumericTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:Label ID="lblDxCodes" runat="server" Text="Dx Codes:" SkinID="clsPreauthlblFont"></asp:Label>
                                </td>
                                <td colspan="7" style="padding-top: 3px">
                                    <telerik:RadTextBox ID="rtbDx1" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="8" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbDx2" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="9" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbDx3" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="10" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbDx4" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="11" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbDx5" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="12" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbDx6" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="13" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbDx7" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="14" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbDx8" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="15" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbDx9" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="16" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbDx10" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="17" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbDx11" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="18" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbDx12" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="19" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbDx13" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="20" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbDx14" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="21" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbDx15" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="22" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:Label ID="lblCptCodes" runat="server" Text="CPT Codes:" SkinID="clsPreauthlblFont"></asp:Label>
                                </td>
                                <td colspan="7" style="padding-top: 3px">
                                    <telerik:RadTextBox ID="rtbCPT1" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="25" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbCPT2" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="26" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbCPT3" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="27" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbCPT4" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="29" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbCPT5" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="30" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbCPT6" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="31" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbCPT7" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="32" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbCPT8" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="33" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbCPT9" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="34" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbCPT10" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="35" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbCPT11" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="36" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbCPT12" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="37" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbCPT13" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="38" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbCPT14" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="39" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                    <telerik:RadTextBox ID="rtbCPT15" runat="server" SkinID="clsPreAuthrtbFont" Width="45px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="40" ClientEvents-OnBlur="OnClientBlur">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top" style="padding-top: 3px">
                                    <asp:Label ID="lblAuthComments" runat="server" Text="Authorization Comments:" SkinID="clsPreauthlblFont"></asp:Label>
                                </td>
                                <td valign="top" colspan="7" style="padding-bottom:3px; padding-top:3px">
                                    <telerik:RadTextBox ID="rtbAuthComments" runat="server" SkinID="clsPreAuthrtbFont" onkeydown="PreventBackSpaceTemp(this, event);"
                                        Width="97%" Height="30px" TextMode="MultiLine" TabIndex="41" MaxLength="4000">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                    </fieldset>
                    <table width="100%">
                        <tr id="trResponseInfo" runat="server">
                            <td>
                                <UC:ucResponse ID="ucResponse" runat="server"></UC:ucResponse>                                
                            </td>
                        </tr>
                    </table>
                    <table width="100%" cellpadding="0" cellspacing="0">
                        <tr>
                            <td align="right" style="padding: 0px">
                                <table>
                                    <tr id="trChkPreAuth" runat="server">
                                        <td id="tdchkPreAuthPayer" runat="server">
                                            <asp:CheckBox ID="chkPreAuthPayer" TabIndex="55" runat="server" Text="Pre-Auth Not Required By Payer"
                                                OnClick="return onclientClick_chkPreAuthPayer(this);" />
                                        </td>
                                        <td id="tdchkPreAuthInjury" runat="server">
                                            <asp:CheckBox ID="chkPreAuthInjury" TabIndex="56" runat="server" Text="Pre-Auth Not Required for this Injury"
                                                OnClick="return onclientClick_chkPreAuthPayer(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr style="padding-bottom: 10px">
                            <td align="center" style="padding: 0px">
                                <telerik:RadButton ID="rbSave" runat="server" ToolTip="Save" Text="Save" OnClientClicked="rbSave_OnClientClicked"
                                    OnClientClicking="rbSave_OnClientClicking" AutoPostBack="false" TabIndex="60" ValidationGroup="vgTermDate">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbClear" runat="server" ToolTip="Clear all" Text="Clear all"
                                    OnClientClicked="rbClear_OnClientClicked" AutoPostBack="false" TabIndex="61">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbClose" runat="server" ToolTip="Close" Text="Close" AutoPostBack="false"
                                    OnClientClicked="rbClose_OnClientClicked" TabIndex="62">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbDelete" runat="server" ToolTip="Delete" Text="Delete" AutoPostBack="false"
                                    OnClientClicked="rbDelete_OnClientClicked" TabIndex="63">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr align="center" style="padding-top: 5px; height: 20px">
                            <td>
                                <asp:Label ID="lblAlertProv" ForeColor="Red" runat="server"></asp:Label>
                            </td>
                        </tr>
                        <tr align="center" style="padding-top: 5px; height: 20px">
                            <td>
                                <asp:Label ID="lblAlertAob" ForeColor="Red" runat="server"></asp:Label>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwWebSiteAddress" runat="server" Behaviors="Close, Move" KeepInScreenBounds="true"
                        Title="Carrier Website Address" Opacity="100" VisibleStatusbar="false" DestroyOnClose="true"
                        Width="600px" Height="200px" Modal="true" OnClientShow="rwWebSiteAddress_OnClientShow">
                        <ContentTemplate>
                            <telerik:RadGrid ID="rgUrlWebsite" runat="server" AutoGenerateColumns="false" AllowSorting="false"
                                Width="580px">
                                <ClientSettings>
                                    <Scrolling AllowScroll="true" />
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
                                        <telerik:GridHyperLinkColumn UniqueName="urldescription" HeaderText="Carrier Webiste"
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
                            </telerik:RadGrid>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwSelectPreAuth" Title="Select Pre-Auth" runat="server"
                        Width="1000px" Behaviors="Close, Move" Modal="true" VisibleStatusbar="false"
                        KeepInScreenBounds="true" OnClientShow="rwSelectPreAuth_OnClientShow" OnClientClose="rwSelectPreAuth_OnClientClose">
                        <ContentTemplate>
                            <table id="tblSelectPreAuth" runat="server" width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgSelectPreAuth" runat="server" AutoGenerateColumns="false"
                                            Width="100%">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnCommand="function(){}" OnGridCreated="rgSelectPreAuth_OnGridCreated" />
                                            </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" CommandItemDisplay="Top" ClientDataKeyNames="_authorizationNumber,_policy_number,_dx_code,_cpt_code,_visit_count, _effective_date,_termination_date,_visit_count,_ads_pre_auth_id">
                                        <CommandItemTemplate>
                                            <table width="100%" runat="server">
                                                <tr>
                                                    <td></td>
                                                    <td align="right" style="width: 20px;">
                                                        <asp:CheckBox ID="cbShowAll" runat="server" AutoPostBack="false" onclick="return cbShowAll_onclick(this);" />
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 10px">
                                                        <asp:Label ID="lblShowAll" runat="server" Text="Show All?" SkinID="NoBold"></asp:Label>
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
                                                    <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-VerticalAlign="Top">
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn HeaderText="Policy Number" UniqueName="_policy_number" DataField="_policy_number" ItemStyle-VerticalAlign="Top"
                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="130px" ItemStyle-Width="130px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Insurance <br /> Eff Date" UniqueName="_insurance_eff_date" DataField="_insurance_eff_date" ItemStyle-VerticalAlign="Top"
                                                        HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="90px" ItemStyle-Width="90px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Insurance <br /> Term Date" UniqueName="_insurance_expiration_date" DataField="_insurance_expiration_date" ItemStyle-VerticalAlign="Top"
                                                        HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="90px" ItemStyle-Width="90px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Authorization Number" UniqueName="_authorizationNumber" DataField="_authorizationNumber" ItemStyle-VerticalAlign="Top"
                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px" ItemStyle-Width="120px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Auth <br /> Eff Date" UniqueName="_effective_date" DataField="_effective_date" ItemStyle-VerticalAlign="Top"
                                                        HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="90px" ItemStyle-Width="90px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Auth <br /> Term Date" UniqueName="_termination_date" DataField="_termination_date" ItemStyle-VerticalAlign="Top"
                                                        HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="90px" ItemStyle-Width="90px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Dx Codes" UniqueName="_dx_code" DataField="_dx_code" ItemStyle-Wrap="true" ItemStyle-VerticalAlign="Top"
                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="150px" ItemStyle-Width="150px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="CPT Codes" UniqueName="_cpt_code" DataField="_cpt_code" ItemStyle-Wrap="true" ItemStyle-VerticalAlign="Top"
                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="150px" ItemStyle-Width="150px">
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="Center">
                                        <telerik:RadButton ID="rbSelectPreAuth" runat="server" Text="Select"
                                            AutoPostBack="false" OnClientClicked="rbSelectPreAuth_OnClientClicked">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>

                </td>
            </tr>
            <tr style="display: none">
                <td>
                    <asp:Label ID="lblFaxMail" runat="server"></asp:Label>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadWindow ID="rwMngInjDetails" runat="server" Behaviors="Close,Move" EnableShadow="true"
                Modal="true" VisibleStatusbar="false" Opacity="100" Width="740px">
                <ContentTemplate>
                    <table id="tblMngInjDetails" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td style="width: 40px;">
                                <asp:Label ID="lblSport" runat="server" Text="Sport:"></asp:Label>
                            </td>
                            <td style="width: 150px;">
                                <asp:Label ID="lblSportVal" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                            <td style="width: 70px;">
                                <asp:Label ID="lblBodyArea" runat="server" Text="Body Area:"></asp:Label>
                            </td>
                            <td style="width: 130px;">
                                <asp:Label ID="lblBodyAreaVal" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                            <td style="width: 60px;">
                                <asp:Label ID="lblBodyPart" runat="server" Text="Body Part:"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblBodyPartVal" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblSide" runat="server" Text="Side:"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblSideVal" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblPlayStat" runat="server" Text="Play Status:"></asp:Label>
                            </td>
                            <td colspan="3">
                                <asp:Label ID="lblPlayStatVal" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="6">
                                <asp:Label ID="lblInjDet" runat="server" Text="Injury Details"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="6">
                                <telerik:RadGrid ID="rgMngInjDetails" runat="server" AutoGenerateColumns="false" Width="100%"
                                    AllowSorting="false">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="rgMngInjDetails_OnGridCreated" OnCommand="function(){}" />
                                    </ClientSettings>
                                    <MasterTableView Width="100%">
                                        <NoRecordsTemplate>
                                            No records to display.
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="Injury" HeaderText="Injury" UniqueName="Injury">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="245px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="245px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Site" HeaderText="Site" UniqueName="Site">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="245px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="245px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Severity" HeaderText="Severity" UniqueName="Severity">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="6">
                                <asp:Label ID="lblTrmtDet" runat="server" Text="Treatment Details"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="6">
                                <telerik:RadGrid ID="rgMngTrmtDet" runat="server" AutoGenerateColumns="false" Width="100%"
                                    AllowSorting="false">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                                        <ClientEvents OnGridCreated="rgMngInjDetails_OnGridCreated" OnCommand="function(){}" />
                                    </ClientSettings>
                                    <MasterTableView Width="100%">
                                        <NoRecordsTemplate>
                                            No records to display.
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="TrmtDate" HeaderText="Date" UniqueName="TrmtDate">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Treatment" HeaderText="Treatment" UniqueName="Treatment">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="TrmtType" HeaderText="Type" UniqueName="TrmtType">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ProcCode" HeaderText="CPT Code" UniqueName="ProcCode">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Units" HeaderText="Units" UniqueName="Units">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
<telerik:RadWindow ID="rwRespHist" Title="View Response History" runat="server" AutoSize="true"
                Width="320px" Height="350px" Behaviors="Close, Move" Modal="true" VisibleStatusbar="false"
                DestroyOnClose="true" KeepInScreenBounds="true" OnClientShow="rwRespHist_OnClientShow">
                <ContentTemplate>
                    <table id="tblRespHist" runat="server" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgRespHist" runat="server" AutoGenerateColumns="false" AllowSorting="true"
                                    Width="750px">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" />
                                        <ClientEvents OnCommand="rgRespHist_OnCommand" OnGridCreated="rgRespHist_GridCreated" />
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center">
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
                                            <telerik:GridBoundColumn HeaderText="Followup Date" UniqueName="FollowDate" DataField="followup_date" SortExpression="followup_date"
                                                DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                HeaderStyle-Width="120px">
                                                <ItemStyle HorizontalAlign="Center" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Comments" UniqueName="comments" DataField="comments" SortExpression="comments"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="200px" ItemStyle-Wrap="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Called Date" UniqueName="Called_Date" DataField="Called_Date" SortExpression="Called_Date"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px">
                                                <ItemStyle HorizontalAlign="Center" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Call Reference #" UniqueName="reference_number" DataField="reference_number" 
                                                SortExpression="reference_number" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px">
                                                <ItemStyle HorizontalAlign="Center" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
<div id="divAttach" runat="server">
        <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
    </div>