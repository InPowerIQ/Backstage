<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucInsuranceInfoClient.ascx.vb"
    Inherits="Tools_ucInsuranceInfoClient" %>
<%@ Register Src="~/Tools/ucSearchInsuranceCarrier.ascx" TagName="InsuranceCarrier"
    TagPrefix="UC" %>
<asp:HiddenField ID="hfStudentid" runat="server" Value="" />
<asp:HiddenField ID="hfSelectedGrpID" runat="server" />
<asp:HiddenField ID="hfInsCarID" runat="server" />
<asp:HiddenField ID="hfBillThroughAMD" runat="server" />
<asp:HiddenField ID="hfPMInsCarID" runat="server" />
<asp:HiddenField ID="hfAmdExtLookupID" runat="server" />
<asp:HiddenField ID="hfAddInsurance" runat="server" />
<asp:HiddenField ID="hfUploadCount" runat="server" Value="N" />
<asp:HiddenField ID="hfClaimSource" runat="server" />
<asp:HiddenField ID="hfVWAttID" runat="server" />
<asp:HiddenField ID="hfStudentName" runat="server" />
<asp:HiddenField ID="hfStuInsInfoID" runat="server" />
<asp:HiddenField ID="hfFrontFileName" runat="server" />
<asp:HiddenField ID="hfFrontAttID" runat="server" />
<asp:HiddenField ID="hfFrontFileBase64" runat="server" />
<asp:HiddenField ID="hfBackFileName" runat="server" />
<asp:HiddenField ID="hfBackAttID" runat="server" />
<asp:HiddenField ID="hfBackFileBase64" runat="server" />
<asp:HiddenField ID="hfIFrontFileName" runat="server" />
<asp:HiddenField ID="hfIFrontAttID" runat="server" />
<asp:HiddenField ID="hfIBackFileName" runat="server" />
<asp:HiddenField ID="hfIBackAttID" runat="server" />
<asp:HiddenField ID="hfStudentInfo" runat="server" />
<asp:HiddenField ID="hfFoundStudentInfo" runat="server" />
<asp:HiddenField ID="hfNextDocID" runat="server" />
<telerik:RadAjaxLoadingPanel ID="ralpInsuranceClient" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadAjaxManagerProxy ID="ramInsuranceInfoClient" runat="server">
    <AjaxSettings>
        <telerik:AjaxSetting AjaxControlID="btnEditUpload">
            <UpdatedControls>
                <telerik:AjaxUpdatedControl ControlID="tblEditUpload" />
            </UpdatedControls>
        </telerik:AjaxSetting>
    </AjaxSettings>
    <AjaxSettings>
        <telerik:AjaxSetting AjaxControlID="btnInsUpload">
            <UpdatedControls>
                <telerik:AjaxUpdatedControl ControlID="tblInsUpload" />
            </UpdatedControls>
        </telerik:AjaxSetting>
    </AjaxSettings>
</telerik:RadAjaxManagerProxy>
<style id="styleStu" type="text/css" runat="server">
    .ruFakeInput
    {
        display: none;
    }
    
    .ruBrowse
    {
        width: 90px !important;
        text-decoration: underline !important;
        background: none !important;
        color: #0000ff !important;
    }
    .lnkCarrierButton
    {
       vertical-align:7px;
    }
</style>
<div id="divInsInfoClient">
    <telerik:RadScriptBlock ID="rsbInsInfoClient" runat="server">
        <script type="text/javascript" language="javascript">
            var xmlDoc;
            var currInsSelIndex = 0;
            var insCmdName = "";
            var modeType = ""

            // Client Load function
            // This needs to be called explicitly while calling this User Control
            function ucInsuranceInfoClient_ClientLoad() {                   
                modeType = "";
                currInsSelIndex = 0;
                ClearInsuranceInfo();
                if (navigator.userAgent.indexOf("MSIE 9.0") > -1) {
                    $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                }
                $find("<%= ralpInsuranceClient.ClientID %>").show("<%= tblInsuranceClient.ClientID %>");
                if ((document.getElementById("<%= hfClaimSource.ClientID %>").value == "EXTERNAL") || (document.getElementById("<%= hfClaimSource.ClientID %>").value == "PM") || (document.getElementById("<%= hfClaimSource.ClientID %>").value == "EMR")) {
                    document.getElementById("<%= tdAthletic.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdPM.ClientID %>").style.display = "";
                    document.getElementById("<%= tdCoun.ClientID %>").style.display = "none";
                }
                else if (document.getElementById("<%= hfClaimSource.ClientID %>").value == "ADS") {
                    document.getElementById("<%= tdAthletic.ClientID %>").style.display = "";
                    document.getElementById("<%= tdPM.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdCoun.ClientID %>").style.display = "none";
                }
                else if (document.getElementById("<%= hfClaimSource.ClientID %>").value == "COUNSEL") {
                    document.getElementById("<%= tdAthletic.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdPM.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdCoun.ClientID %>").style.display = "";
                }

                else {
                    document.getElementById("<%= tdAthletic.ClientID %>").style.display = "";
                    document.getElementById("<%= tdPM.ClientID %>").style.display = "";
                    document.getElementById("<%= tdCoun.ClientID %>").style.display = "";
                }
                 //Added by Sruthi V on 12-Jul-2019
                if (document.getElementById("<%= hfAddInsurance.ClientID %>").value != "Yes") {
                    document.getElementById("<%= imgRespHist.ClientID %>").style.display = "";
                    document.getElementById("<%= tdFrontAsync.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdBackAsync.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdDelFront.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdDelBack.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdChkComplete.ClientID %>").style.display = "none";
                    $find("<%= rcbBillADS.ClientID %>").disable();
                    $find("<%= rcbADSSelfPayReason.ClientID %>").disable();
                    $find("<%= rcbBillPM.ClientID %>").disable();
                    $find("<%= rcbPMSelfPayReason.ClientID %>").disable();
                    $find("<%= rcbBillCOUNSEL.ClientID %>").disable();
                    $find("<%= rcbCounselSelfPayRea.ClientID %>").disable();
                    $find("<%= rtbEmployer.ClientID %>").disable();
                    $find("<%= rtbGroup.ClientID %>").disable();
                    $find("<%= rcbInsCategory.ClientID %>").disable();
                    $find("<%= rtbPolicy.ClientID %>").disable();
                    $find("<%= rdpEffDate.ClientID %>").set_enabled(false);
                    $find("<%= rdpExpiration.ClientID %>").set_enabled(false);
                    document.getElementById("<%= chkAuth.ClientID %>").disabled = true;
                    document.getElementById("<%= chkReff.ClientID %>").disabled = true;
                    document.getElementById("<%= chkEditCounsCarrier.ClientID %>").disabled = true;
                    $find("<%= rtbCarrPhone.ClientID %>").disable();
                    $find("<%= rtbStatusPhone.ClientID %>").disable();
                    $find("<%= rtbAuthorization.ClientID %>").disable();
                    $find("<%= rcbEditRel.ClientID %>").disable();
                    $find("<%= rtbEditInsFirstName.ClientID %>").disable();
                    $find("<%= rtbEditLastName.ClientID %>").disable();
                    $find("<%= rtbEditssn.ClientID %>").disable();
                    $find("<%= rcbEditGender.ClientID %>").disable();
                    $find("<%= rdpEditPrimaryDOB.ClientID %>").set_enabled(false);
                    $find("<%= rtbEditAdd1.ClientID %>").disable();
                    $find("<%= rtbEditAdd2.ClientID %>").disable();
                    $find("<%= rtbEditPrimCity.ClientID %>").disable();                   
                    $find("<%= rcbEditPrimState.ClientID %>").disable();
                    $find("<%= rtbEditZip.ClientID %>").disable();
                    $find("<%= rcbDelete.ClientID %>").disable();
                    $find("<%= rtbNotes.ClientID %>").disable();
                    ValidatorEnable(document.getElementById("<%= rfvInsCategory.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvEditPolicy.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvEditEffDate.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= cmpEditExp.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvEditStuRelIns.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvSubsFirstName.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvSubsLastName.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvEditGender.ClientID %>"), false);                   
                }
                else {
                    document.getElementById("<%= imgRespHist.ClientID %>").style.display = "";
                    document.getElementById("<%= tdFrontAsync.ClientID %>").style.display = "";
                    document.getElementById("<%= tdBackAsync.ClientID %>").style.display = "";
                    document.getElementById("<%= tdDelFront.ClientID %>").style.display = "";
                    document.getElementById("<%= tdDelBack.ClientID %>").style.display = "";
                    document.getElementById("<%= tdChkComplete.ClientID %>").style.display = "";
                    $find("<%= rcbBillADS.ClientID %>").enable();
                    $find("<%= rcbADSSelfPayReason.ClientID %>").enable();
                    $find("<%= rcbBillPM.ClientID %>").enable();
                    $find("<%= rcbPMSelfPayReason.ClientID %>").enable();
                    $find("<%= rcbBillCOUNSEL.ClientID %>").enable();
                    $find("<%= rcbCounselSelfPayRea.ClientID %>").enable();
                    $find("<%= rtbEmployer.ClientID %>").enable();
                    $find("<%= rtbGroup.ClientID %>").enable();
                    $find("<%= rcbInsCategory.ClientID %>").enable();
                    $find("<%= rtbPolicy.ClientID %>").enable();
                    $find("<%= rdpEffDate.ClientID %>").set_enabled(true);
                    $find("<%= rdpExpiration.ClientID %>").set_enabled(true);
                    document.getElementById("<%= chkAuth.ClientID %>").disabled = false;
                    document.getElementById("<%= chkReff.ClientID %>").disabled = false;
                    document.getElementById("<%= chkEditCounsCarrier.ClientID %>").disabled = false;
                    $find("<%= rtbCarrPhone.ClientID %>").enable();
                    $find("<%= rtbStatusPhone.ClientID %>").enable();
                    $find("<%= rtbAuthorization.ClientID %>").enable();
                    $find("<%= rcbEditRel.ClientID %>").enable();
                    $find("<%= rtbEditInsFirstName.ClientID %>").enable();
                    $find("<%= rtbEditLastName.ClientID %>").enable();
                    $find("<%= rtbEditssn.ClientID %>").enable();
                    $find("<%= rcbEditGender.ClientID %>").enable();
                    $find("<%= rdpEditPrimaryDOB.ClientID %>").set_enabled(true);
                    $find("<%= rtbEditAdd1.ClientID %>").enable();
                    $find("<%= rtbEditAdd2.ClientID %>").enable();
                    $find("<%= rtbEditPrimCity.ClientID %>").enable();                   
                    $find("<%= rcbEditPrimState.ClientID %>").enable();
                    $find("<%= rtbEditZip.ClientID %>").enable();
                    $find("<%= rcbDelete.ClientID %>").enable();
                    $find("<%= rtbNotes.ClientID %>").enable();
                    ValidatorEnable(document.getElementById("<%= rfvInsCategory.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvEditPolicy.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvEditEffDate.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= cmpEditExp.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvEditStuRelIns.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvSubsFirstName.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvSubsLastName.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvEditGender.ClientID %>"), true);                    
                }
                    
                 //   To find bill_through_amd_flag
                if (document.getElementById("<%= hfSelectedGrpID.ClientID %>").value != "0" && document.getElementById("<%= hfSelectedGrpID.ClientID %>").value != "") {
                    wsBackStage.getBillThroughAmd(document.getElementById("<%= hfSelectedGrpID.ClientID %>").value,
                function getBillThroughAmdSuccess(BillThroughAmd) {
                    if (BillThroughAmd != null) {
                        if (BillThroughAmd.split("|")[0] != "ERROR") {

                            if (BillThroughAmd == "Y") {
                                document.getElementById("<%= ucInsuranceCarrier.ClientID %>" + "_hfBillThroughAMD").value = "Y";
                            }
                            else {
                                document.getElementById("<%= ucInsuranceCarrier.ClientID %>" + "_hfBillThroughAMD").value = "N";
                            }
                        }
                        else {
                            alert(BillThroughAmd.split("|")[1]);
                        }
                    }
                    else {
                        alert("Problem in getting Bill Through Amd. Please contact Adminstrator");
                    }


                }, function getBillThroughAmdFailure(result) {
                    alert(result.get_message());

                });
                }
                wsBackStage.GetEnabledAMDBilling(document.getElementById("<%= hfSelectedGrpID.ClientID %>").value,
                function getEnabledAMDBillingSuccess(BillingMethod) {
                    if (BillingMethod.split("|")[0] != "ERROR") {

                        if (BillingMethod == "FALSE") {

                            if (document.getElementById("<%= hfAddInsurance.ClientID %>").value == "Yes") {

                                document.getElementById("<%= imgSearchRecord.ClientID %>").visible = "false";
                                $find("<%= rtbInsInsuranceInsert.ClientID %>").enable();
                                $find("<%= rtbInsAddress1Insert.ClientID %>").enable();
                                $find("<%= rtbInsAddress2Insert.ClientID %>").enable();
                                $find("<%= rtbInsCityInsert.ClientID %>").enable();                              
                                $find("<%= rcbInsStateInsert.ClientID %>").enable();
                                $find("<%= rtbInsZipInsert.ClientID %>").enable();

                                document.getElementById("<%= lblEditCarAddress1.ClientID %>").innerHTML = "*";
                                document.getElementById("<%= lblReqInsCity.ClientID %>").innerHTML = "*";
                                document.getElementById("<%= lblInsCarState.ClientID %>").innerHTML = "*";
                                document.getElementById("<%= lblReqInsZip.ClientID %>").innerHTML = "*";

                                ValidatorEnable($telerik.findElement(document, "rfvInsCity"), true);
                                ValidatorEnable($telerik.findElement(document, "rfvInsState"), true);
                                ValidatorEnable($telerik.findElement(document, "rfvInsZip"), true);
                                ValidatorEnable($telerik.findElement(document, "rfvEditCarAddress1"), true);
                            }
                        }
                    }
                    else {
                        alert(BillingMethod.split("|")[1]);
                    }

                }, function getEnabledAMDBillingFailure(result) {
                    alert(result.get_message());

                });
                var stu_info = document.getElementById("<%= hfStudentInfo.ClientID %>").value;
                stu_info = stu_info.replace(" #$ ", "<br/>").replace(" #$ ", "<br/>").replace(" #$ ", "<br/>");
                stu_info = stu_info.replace(" ** ", "<b>").replace(" ** ", "<b>");
                stu_info = stu_info.replace(" *$ ", "</b>").replace(" *$ ", "</b>");
                var found_stu_info = document.getElementById("<%= hfFoundStudentInfo.ClientID %>").value;
                found_stu_info = found_stu_info.replace(" #$ ", "<br/>").replace(" #$ ", "<br/>").replace(" #$ ", "<br/>").replace(" #$ ", "<br/>");
                found_stu_info = found_stu_info.replace(" ** ", "<b>").replace(" ** ", "<b>").replace(" ** ", "<b>");
                found_stu_info = found_stu_info.replace(" *$ ", "</b>").replace(" *$ ", "</b>").replace(" *$ ", "</b>");
                document.getElementById("<%= lblStudentInfo.ClientID %>").innerHTML = stu_info;
                document.getElementById("<%= lblFundStuInfo.ClientID %>").innerHTML = found_stu_info;
                bindStuBillPayOption();
                bindStuInsInfo();
            }

            //========================== To bind Student Bill Pay Options======================================
            function bindStuBillPayOption() {
                wsBackStage.getStuBillPayOption($telerik.findElement(document, "hfStudentid").value, getStuBillPayOptionSuccess, getStuBillPayOptionFailure);
            }


            function getStuBillPayOptionSuccess(returnValue) {
                if (returnValue.split("|")[0] != "ERROR") {
                    //----------ADS - Begin ------------//
                    if (returnValue.split("|")[0] == "INSURANCE") {
                        $find("<%= rcbBillADS.ClientID %>").set_text("Bill Insurance");

                        document.getElementById("<%= tdAthleteReason.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdAthSelfpayReason.ClientID %>").style.display = "none";
                    }
                    else {
                        $find("<%= rcbBillADS.ClientID %>").set_text("Always Self Pay");
                        $find("<%= rcbADSSelfPayReason.ClientID %>").set_text(returnValue.split("|")[9]);

                        document.getElementById("<%= tdAthleteReason.ClientID %>").style.display = "";
                        document.getElementById("<%= tdAthSelfpayReason.ClientID %>").style.display = "";
                    }
                    $find("<%= rcbBillADS.ClientID %>").set_value(returnValue.split("|")[0]);
                    $find("<%= rcbADSSelfPayReason.ClientID %>").set_value(returnValue.split("|")[6]);
                    Page_ClientValidate('vgADSSelfPayReason');
                    //----------ADS - End ------------//

                    //----------PM - Begin ------------//

                    if (returnValue.split("|")[1] == "INSURANCE") {
                        $find("<%= rcbBillPM.ClientID %>").set_text("Bill Insurance");

                        document.getElementById("<%= tdPMReason.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdPMSelfPayReason.ClientID %>").style.display = "none";
                    }
                    else {
                        $find("<%= rcbBillPM.ClientID %>").set_text("Always Self Pay");
                        $find("<%= rcbPMSelfPayReason.ClientID %>").set_text(returnValue.split("|")[7]);

                        document.getElementById("<%= tdPMReason.ClientID %>").style.display = "";
                        document.getElementById("<%= tdPMSelfPayReason.ClientID %>").style.display = "";
                    }

                    $find("<%= rcbBillPM.ClientID %>").set_value(returnValue.split("|")[1]);
                    $find("<%= rcbPMSelfPayReason.ClientID %>").set_value(returnValue.split("|")[4]);
                    Page_ClientValidate('vgPMSelfPayReason');
                    //----------PM - End ------------//

                    //----------COUNSEL - Begin ------------//                    
                    if (returnValue.split("|")[2] == "INSURANCE") {
                        $find("<%= rcbBillCOUNSEL.ClientID %>").set_text("Bill Insurance");

                        document.getElementById("<%= tdCounselReason.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdCounselSelfPayReason.ClientID %>").style.display = "none";
                    }
                    else {
                        $find("<%= rcbBillCOUNSEL.ClientID %>").set_text("Always Self Pay");
                        $find("<%= rcbCounselSelfPayRea.ClientID %>").set_text(returnValue.split("|")[8]);

                        document.getElementById("<%= tdCounselReason.ClientID %>").style.display = "";
                        document.getElementById("<%= tdCounselSelfPayReason.ClientID %>").style.display = "";
                    }
                    $find("<%= rcbBillCOUNSEL.ClientID %>").set_value(returnValue.split("|")[2]);
                    $find("<%= rcbCounselSelfPayRea.ClientID %>").set_value(returnValue.split("|")[5]);
                    Page_ClientValidate('vgCounselSelfPayRea');
                    //----------COUNSEL - End ------------//

                    document.getElementById("<%= hfStudentName.ClientID %>").value = returnValue.split("|")[3];
                }
                else { alert(returnValue.split("|")[1]); }
            }

            function getStuBillPayOptionFailure(returnValue) { alert(returnValue.get_message()); }

            function rcbBillADS_OnClientSelectedIndexChanging(sender, args) {
                var msg = "";
                if (args.get_item().get_value() == "SELFPAY") {
                    msg = "Do you want to change Billing Option for Athletic to 'Always Self Pay'?";
                    if (confirm(msg)) {
                        Page_ClientValidate('vgADSSelfPayReason');
                        args.set_cancel(false);
                    }
                    else {
                        args.set_cancel(true);
                    }
                }
                else {
                    msg = "Do you want to change Billing Option for Athletic to 'Bill Insurance'?";

                    if (confirm(msg)) {
                        args.set_cancel(false);
                    }
                    else {
                        args.set_cancel(true);
                    }
                }
            }

            function rgInsurance_OnCommand(sender, args) { }

            function rcbBillPM_OnClientSelectedIndexChanging(sender, args) {
                var msg = "";
                if (args.get_item().get_value() == "SELFPAY") {
                    msg = "Do you want to change Billing Option for Health to 'Always Self Pay'?";

                    if (confirm(msg)) {
                        Page_ClientValidate('vgPMSelfPayReason');
                        args.set_cancel(false);
                    }
                    else {
                        args.set_cancel(true);
                    }
                }
                else {
                    msg = "Do you want to change Billing Option for Health to 'Bill Insurance'?";

                    if (confirm(msg)) {
                        args.set_cancel(false);
                    }
                    else {
                        args.set_cancel(true);
                    }
                }
            }

            function rcbBillCOUNSEL_OnClientSelectedIndexChanging(sender, args) {
                var msg = "";
                if (args.get_item().get_value() == "SELFPAY") {
                    msg = "Do you want to change Billing Option for Counseling to 'Always Self Pay'?";

                    if (confirm(msg)) {
                        Page_ClientValidate('vgCounselSelfPayRea');
                        args.set_cancel(false);
                    }
                    else {
                        args.set_cancel(true);
                    }
                }
                else {
                    msg = "Do you want to change Billing Option for Counseling to 'Bill Insurance'?";

                    if (confirm(msg)) {
                        args.set_cancel(false);
                    }
                    else {
                        args.set_cancel(true);
                    }
                }

            }

            //================================================ To update ADS Bill pay option==========================================

            function rcbBillADS_OnClientSelectedIndexChanged(sender, args) {                
                if (sender.get_value() == "INSURANCE") {
                    document.getElementById("<%= tdAthleteReason.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdAthSelfpayReason.ClientID %>").style.display = "none";

                    wsBackStage.updStuBillPayOption(document.getElementById("<%= hfStudentid.ClientID %>").value, "ADS", sender.get_value(), "", updStuBillPayOptionSuccess, updStuBillPayOptionFailure);

                } else {
                    $find("<%= rcbADSSelfPayReason.ClientID %>").set_text("");
                    $find("<%= rcbADSSelfPayReason.ClientID %>").set_value("");

                    document.getElementById("<%= tdAthleteReason.ClientID %>").style.display = "";
                    document.getElementById("<%= tdAthSelfpayReason.ClientID %>").style.display = "";

                }
            }

            //================================================== To update PM Bill pay option=========================================
            function rcbBillPM_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() == "INSURANCE") {
                    document.getElementById("<%= tdPMReason.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdPMSelfPayReason.ClientID %>").style.display = "none";

                    wsBackStage.updStuBillPayOption(document.getElementById("<%= hfStudentid.ClientID %>").value, "PM", sender.get_value(), "", updStuBillPayOptionSuccess, updStuBillPayOptionFailure);
                } else {
                    $find("<%= rcbPMSelfPayReason.ClientID %>").set_text("");
                    $find("<%= rcbPMSelfPayReason.ClientID %>").set_value("");

                    document.getElementById("<%= tdPMReason.ClientID %>").style.display = "";
                    document.getElementById("<%= tdPMSelfPayReason.ClientID %>").style.display = "";

                }
            }

            //================================================== To update Counsel Bill pay option==================================
            function rcbBillCOUNSEL_OnClientSelectedIndexChanged(sender, args) {

                if (sender.get_value() == "INSURANCE") {
                    document.getElementById("<%= tdCounselReason.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdCounselSelfPayReason.ClientID %>").style.display = "none";

                    wsBackStage.updStuBillPayOption(document.getElementById("<%= hfStudentid.ClientID %>").value, "COUNSEL", sender.get_value(), "", updStuBillPayOptionSuccess, updStuBillPayOptionFailure);
                } else {
                    $find("<%= rcbCounselSelfPayRea.ClientID %>").set_text("");
                    $find("<%= rcbCounselSelfPayRea.ClientID %>").set_value("");

                    document.getElementById("<%= tdCounselReason.ClientID %>").style.display = "";
                    document.getElementById("<%= tdCounselSelfPayReason.ClientID %>").style.display = "";

                }
            }

            function updStuBillPayOptionSuccess(returnValue) {
                if (returnValue.split("|")[0] != "ERROR") {
                    bindStuBillPayOption();
                }
                else { alert(returnValue.split("|")[1]); }
            }

            function updStuBillPayOptionFailure(returnValue) { alert(returnValue.get_message()); }

            //==========================================To bind Insurance Grid begin============================================================

            function bindStuInsInfo() {           
                wsBackStage.getStuInsuranceInfo(document.getElementById("<%= hfStudentid.ClientID %>").value, getStuInsuranceInfoSuccess, getStuInsuranceInfoFailure);
            }

            function getStuInsuranceInfoSuccess(returnValue) {            
                var rgInsurance = $find("<%= rgInsurance.ClientID %>").get_masterTableView();

                if (returnValue.length > 0) {
                    if (returnValue[0].err_msg == "SUCCESS") {
                        rgInsurance.set_dataSource(returnValue);
                        rgInsurance.dataBind();

                        if (document.getElementById("<%= hfAddInsurance.ClientID %>").value == "Yes") {
                            $find("<%= rgInsurance.ClientID %>").get_masterTableView().getColumnByUniqueName("payer_id").get_element().style.width = "0px";
                        }
                        rgInsurance.clearSelectedItems();
                        if (insCmdName != "Insert") {

                            $find("<%= rcbDelete.ClientID %>").set_text("No");
                            $find("<%= rcbDelete.ClientID %>").set_value("N");

                            rgInsurance.get_dataItems()[currInsSelIndex].set_selected(true);
                        }
                        else {
                            var InsItems = $find("<%= rgInsurance.ClientID %>").get_masterTableView().get_dataItems();
                            for (var itemIndex = 0; itemIndex < InsItems.length; itemIndex++) {
                                if (InsItems[itemIndex].getDataKeyValue("stu_ins_info_id") == document.getElementById("<%= hfStuInsInfoID.ClientID %>").value) {
                                    InsItems[itemIndex].set_selected(true);
                                    break;
                                }
                            }
                        }
                        insCmdName = "";

                        document.getElementById("<%= tblInsInsert.ClientID %>").style.display = "none";
                        document.getElementById("<%= tblInsEdit.ClientID %>").style.display = "";

                        if ((document.getElementById("<%= hfFrontFileBase64.ClientID %>").value != "") && (document.getElementById("<%= hfBackFileBase64.ClientID %>").value != "")) {
                            document.getElementById("<%= tblDocScanUpload.ClientID %>").style.display = "";
                            document.getElementById("<%= tblEditUpload.ClientID %>").style.display = "none";
                            document.getElementById("<%= rbiFrontImage.ClientID %>").src = document.getElementById("<%= hfFrontFileBase64.ClientID %>").value;
                            document.getElementById("<%= rbiBackImage.ClientID %>").src = document.getElementById("<%= hfBackFileBase64.ClientID %>").value;
                            // document.getElementById( rbiFrontImageTooltip.ClientID %>").src = document.getElementById(" hfFrontFileBase64.ClientID %>").value;
                            // document.getElementById( rbiBackImageTooltip.ClientID %>").src = document.getElementById(" hfBackFileBase64.ClientID %>").value;
                        }
                        else {
                            document.getElementById("<%= tblDocScanUpload.ClientID %>").style.display = "none";
                            document.getElementById("<%= tblEditUpload.ClientID %>").style.display = "";
                        }                      
                    }
                    else {
                        $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                        alert(returnValue[0].err_msg);
                        ClearInsuranceInfo();
                    }
                }
                else {
                    rgInsurance.set_dataSource(new Array());
                    rgInsurance.dataBind();
                    StudentInsAddNewRecordButton_OnClientClick('');
                    $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                }
                // GridCreated event to be called after data is bound through Client
                rgInsuranceInfo_OnGridCreated($find("<%= rgInsurance.ClientID %>"), '');
                $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
            }

            function getStuInsuranceInfoFailure(returnValue) {
                $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                alert(returnValue.get_message());

            }

            //=============================================To bind Insurance Grid End ==============================


            function rgInsuranceInfo_OnGridCreated(sender, args) {

                var browserWinHeight;
                var InsUploadValid = true;
                if (typeof (window.innerWidth) == 'number') {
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
                var decideHt = (browserWinHeight * 0.40) - 130;

                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    sender.GridHeaderDiv.style.marginRight = "0px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = decideHt + "px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            function StateRestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || ((args.get_keyCode() < 65) || (args.get_keyCode() > 90 && args.get_keyCode() < 97) || (args.get_keyCode() > 122))) {
                    args.set_cancel(true);
                }
            }

            function ZipRestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || !((args.get_keyCode() >= 48 && args.get_keyCode() <= 57))) {
                    args.set_cancel(true);
                }
            }

            //=============================== Insurance Info Row Selected Begin================================================

            function rgInsurance_OnRowSelected(sender, args) {                        
                currInsSelIndex = args.get_item().get_itemIndex();
                ClearInsuranceInfo();
                document.getElementById("<%= hfStuInsInfoID.ClientID %>").value = args.get_item().getDataKeyValue("stu_ins_info_id");               
                $find("<%= rtbInsurance.ClientID %>").set_value(args.get_item().getDataKeyValue("carrier_name"));
                $find("<%= rtbAddress1.ClientID %>").set_value(args.get_item().getDataKeyValue("address_1"));
                $find("<%= rtbAddress2.ClientID %>").set_value(args.get_item().getDataKeyValue("address_2"));
                $find("<%= rtbEmptyCity.ClientID %>").set_value(args.get_item().getDataKeyValue("city"));             
                if (args.get_item().getDataKeyValue("state") !=null) {
                    $find("<%= rcbState.ClientID %>").set_text(args.get_item().getDataKeyValue("state"));                
                }                
                $find("<%= rtbZip.ClientID %>").set_value(args.get_item().getDataKeyValue("zip"));

                $find("<%= rtbPayerID.ClientID %>").set_value(args.get_item().getDataKeyValue("payer_id"));
                $find("<%= rtbExtCarID.ClientID %>").set_value(args.get_item().getDataKeyValue("amd_ext_car_look_id"));

                $find("<%= rtbEmployer.ClientID %>").set_value(args.get_item().getDataKeyValue("primary_employer"));
                $find("<%= rcbInsCategory.ClientID %>").set_text(args.get_item().getDataKeyValue("insurance_category"));
                $find("<%= rtbPolicy.ClientID %>").set_value(args.get_item().getDataKeyValue("policy_number"));
                $find("<%= rtbGroup.ClientID %>").set_value(args.get_item().getDataKeyValue("group_number"));

                document.getElementById("<%= chkEditCounsCarrier.ClientID %>").checked = args.get_item().getDataKeyValue("counseling_carrier_flag");
                $find("<%= rdpEffDate.ClientID %>").get_dateInput().set_value(args.get_item().getDataKeyValue("effective_date"));
                $find("<%= rdpExpiration.ClientID %>").get_dateInput().set_value(args.get_item().getDataKeyValue("expiration_date"));
                document.getElementById("<%= chkAuth.ClientID %>").checked = args.get_item().getDataKeyValue("pre_auth_req_flag");
                document.getElementById("<%= chkReff.ClientID %>").checked = args.get_item().getDataKeyValue("referral_req_flag");
                $find("<%= rtbCarrPhone.ClientID %>").set_value(args.get_item().getDataKeyValue("carrier_phone"));
                $find("<%= rtbStatusPhone.ClientID %>").set_value(args.get_item().getDataKeyValue("status_phone"));
                $find("<%= rtbAuthorization.ClientID %>").set_value(args.get_item().getDataKeyValue("pre_auth_phone"));
                //$find("<%= rcbEditRel.ClientID %>").set_text(args.get_item().getDataKeyValue("stu_relationship_to_insured"));
                if (args.get_item().getDataKeyValue("stu_relationship_to_insured") != null) {
                    $find("<%= rcbEditRel.ClientID %>").set_text(args.get_item().getDataKeyValue("stu_relationship_to_insured"));
                }
                $find("<%= rtbNotes.ClientID %>").set_value(args.get_item().getDataKeyValue("notes"));
                document.getElementById("<%= lblRecognizedEditFlag.ClientID %>").innerHTML = args.get_item().getDataKeyValue("recognized_by_carrier");

                if (args.get_item().getDataKeyValue("delete_flag") == "Yes") {
                    $find("<%= rcbDelete.ClientID %>").findItemByText("Yes").select();
                    $find("<%= rcbDelete.ClientID %>").disable();
                }
                else {

                    $find("<%= rcbDelete.ClientID %>").findItemByText("No").select();
                    $find("<%= rcbDelete.ClientID %>").set_value("N")
                    $find("<%= rcbDelete.ClientID %>").enable();
                }

                if ($find("<%= rauInsFrontImage.ClientID %>").getUploadedFiles().length > 0) {
                    $find("<%= rauInsFrontImage.ClientID %>").deleteFileInputAt(0);
                }

                if ($find("<%= rauInsBackImage.ClientID %>").getUploadedFiles().length > 0) {
                    $find("<%= rauInsBackImage.ClientID %>").deleteFileInputAt(0);
                }

                document.getElementById("<%= chkSelFrontImage.ClientID %>").checked = false;
                document.getElementById("<%= chkSelBackImage.ClientID %>").checked = false;

                if (args.get_item().getDataKeyValue("FrontAttID") != null) {
                    document.getElementById("<%= tdDelFront.ClientID %>").style.display = "";
                    var ipCtrls = $find("<%= rauInsFrontImage.ClientID %>").get_element().getElementsByTagName("input");
                    for (var item = 0; item < ipCtrls.length; item++) {
                        if (ipCtrls[item].type == "button")
                            ipCtrls[item].value = "Change Image";
                    }
                    document.getElementById("<%= chkSelFrontImage.ClientID %>").nextSibling.innerHTML = "Change Front Image";
                }
                else {
                    document.getElementById("<%= tdDelFront.ClientID %>").style.display = "none";
                    var ipCtrls = $find("<%= rauInsFrontImage.ClientID %>").get_element().getElementsByTagName("input");
                    for (var item = 0; item < ipCtrls.length; item++) {
                        if (ipCtrls[item].type == "button")
                            ipCtrls[item].value = "Add Image";
                    }
                    document.getElementById("<%= chkSelFrontImage.ClientID %>").nextSibling.innerHTML = "Add Front Image";
                }

                if (args.get_item().getDataKeyValue("BackAttID") != null) {
                    document.getElementById("<%= tdDelBack.ClientID %>").style.display = "";
                    var ipCtrls = $find("<%= rauInsBackImage.ClientID %>").get_element().getElementsByTagName("input");
                    for (var item = 0; item < ipCtrls.length; item++) {
                        if (ipCtrls[item].type == "button")
                            ipCtrls[item].value = "Change Image";
                    }
                    document.getElementById("<%= chkSelBackImage.ClientID %>").nextSibling.innerHTML = "Change Back Image";
                }
                else {
                    document.getElementById("<%= tdDelBack.ClientID %>").style.display = "none";
                    var ipCtrls = $find("<%= rauInsBackImage.ClientID %>").get_element().getElementsByTagName("input");
                    for (var item = 0; item < ipCtrls.length; item++) {
                        if (ipCtrls[item].type == "button")
                            ipCtrls[item].value = "Add Image";
                    }
                    document.getElementById("<%= chkSelBackImage.ClientID %>").nextSibling.innerHTML = "Add Back Image";
                }

                if (document.getElementById("<%= hfAddInsurance.ClientID %>").value != "Yes") {                   
                    document.getElementById("<%= tblInsInsert.ClientID %>").style.display = "none";
                    document.getElementById("<%= tblInsEdit.ClientID %>").style.display = "";

                    $telerik.findElement(document, "AddNewRecordButton").style.display = "none";
                    $telerik.findElement(document, "lnkAddNew").innerHTML = "Insurance Details";

                    $telerik.findElement(document, "AddNewRecordButton").style.cursor = "default";
                    $telerik.findElement(document, "lnkAddNew").style.cursor = "default";

                    $find("<%= rtbPayerID.ClientID %>").get_element().style.display = "none";
                    document.getElementById("<%= lblEditPayerID.ClientID %>").innerHTML = "";
                    document.getElementById("<%= tdSaveCancel.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdUpdateCancel.ClientID %>").style.display = "none";
                    document.getElementById("<%= lnkDeleteFront.ClientID %>").style.display = "none";
                    document.getElementById("<%= lnkDeleteBack.ClientID %>").style.display = "none";
                    //Added by Sruthi V on 12-Jul-2019 
                    document.getElementById("<%= imgRespHist.ClientID %>").style.display = "";
                    document.getElementById("<%= tdFrontAsync.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdBackAsync.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdDelFront.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdDelBack.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdChkComplete.ClientID %>").style.display = "none";
                    $find("<%= rcbBillADS.ClientID %>").disable();
                    $find("<%= rcbADSSelfPayReason.ClientID %>").disable();
                    $find("<%= rcbBillPM.ClientID %>").disable();
                    $find("<%= rcbPMSelfPayReason.ClientID %>").disable();
                    $find("<%= rcbBillCOUNSEL.ClientID %>").disable();
                    $find("<%= rcbCounselSelfPayRea.ClientID %>").disable();
                    $find("<%= rtbEmployer.ClientID %>").disable();
                    $find("<%= rtbGroup.ClientID %>").disable();
                    $find("<%= rcbInsCategory.ClientID %>").disable();
                    $find("<%= rtbPolicy.ClientID %>").disable();
                    $find("<%= rdpEffDate.ClientID %>").set_enabled(false);
                    $find("<%= rdpExpiration.ClientID %>").set_enabled(false);
                    document.getElementById("<%= chkAuth.ClientID %>").disabled = true;
                    document.getElementById("<%= chkReff.ClientID %>").disabled = true;
                    document.getElementById("<%= chkEditCounsCarrier.ClientID %>").disabled = true;
                    $find("<%= rtbCarrPhone.ClientID %>").disable();
                    $find("<%= rtbStatusPhone.ClientID %>").disable();
                    $find("<%= rtbAuthorization.ClientID %>").disable();
                    $find("<%= rcbEditRel.ClientID %>").disable();
                    $find("<%= rcbDelete.ClientID %>").disable();
                    $find("<%= rtbNotes.ClientID %>").disable();
                    ValidatorEnable(document.getElementById("<%= rfvInsCategory.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvEditPolicy.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvEditEffDate.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= cmpEditExp.ClientID %>"), false);                    
                    sender.get_masterTableView().hideColumn(sender.get_masterTableView().getColumnByUniqueName("DeleteColumn").get_element().cellIndex);
                    if (args.get_item().getDataKeyValue("FrontAttID") == null) {
                        document.getElementById("<%= tdlblAttachInsFrontImage.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdLookupImage.ClientID %>").style.display = "none";
                    }
                    else {
                        document.getElementById("<%= tdlblAttachInsFrontImage.ClientID %>").style.display = "";
                        document.getElementById("<%= tdLookupImage.ClientID %>").style.display = "";
                    }
                    if (args.get_item().getDataKeyValue("BackAttID") == null) {
                        document.getElementById("<%= tdlblInsBackImage.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdLookupBack.ClientID %>").style.display = "none";
                    }
                    else {
                        document.getElementById("<%= tdlblInsBackImage.ClientID %>").style.display = "";
                        document.getElementById("<%= tdLookupBack.ClientID %>").style.display = "";
                    }
                }

                else {
                    $find("<%= rtbPayerID.ClientID %>").get_element().style.display = "none";
                    document.getElementById("<%= lblEditPayerID.ClientID %>").innerHTML = "";

                    $telerik.findElement(document, "AddNewRecordButton").style.display = "";
                    $telerik.findElement(document, "lnkAddNew").innerHTML = "Add Insurance Details";

                    $telerik.findElement(document, "AddNewRecordButton").style.cursor = "pointer";
                    $telerik.findElement(document, "lnkAddNew").style.cursor = "pointer";
                    //Added by Sruthi V on 12-Jul-2019 
                    ValidatorEnable(document.getElementById("<%= rfvInsCategory.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvEditPolicy.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvEditEffDate.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= cmpEditExp.ClientID %>"), true);

                }              

                if ($find("<%= rcbEditRel.ClientID %>").get_text() == "SELF") {
                    wsPMSystem.GetSubscriberDetails(document.getElementById("<%= hfStudentid.ClientID %>").value, getEditSuccess, getEditFailure);
                }
                //Added by Sruthi V on 12-Jul-2019 
                else if (document.getElementById("<%= hfAddInsurance.ClientID %>").value == "No") {
                    $find("<%= rcbEditRel.ClientID %>").disable();
                    $find("<%= rtbEditInsFirstName.ClientID %>").disable();
                    $find("<%= rtbEditLastName.ClientID %>").disable();
                    $find("<%= rtbEditssn.ClientID %>").disable();
                    $find("<%= rcbEditGender.ClientID %>").disable();
                    $find("<%= rdpEditPrimaryDOB.ClientID %>").set_enabled(false);
                    $find("<%= rtbEditAdd1.ClientID %>").disable();
                    $find("<%= rtbEditAdd2.ClientID %>").disable();
                    $find("<%= rtbEditPrimCity.ClientID %>").disable();                  
                    $find("<%= rcbEditPrimState.ClientID %>").disable();
                    $find("<%= rtbEditZip.ClientID %>").disable();
                    ValidatorEnable(document.getElementById("<%= rfvEditStuRelIns.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvSubsFirstName.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvSubsLastName.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvEditGender.ClientID %>"), false);
                }
                else {
                    $find("<%= rtbEditInsFirstName.ClientID %>").set_value("");
                    $find("<%= rtbEditLastName.ClientID %>").set_value("");
                    $find("<%= rdpEditPrimaryDOB.ClientID %>").get_dateInput().set_value("");
                    $find("<%= rtbEditssn.ClientID %>").set_value("");
                    $find("<%= rcbEditGender.ClientID %>").set_text("");
                    $find("<%= rcbEditGender.ClientID %>").set_value("");
                    $find("<%= rtbEditAdd1.ClientID %>").set_value("");
                    $find("<%= rtbEditAdd2.ClientID %>").set_value("");
                    $find("<%= rtbEditPrimCity.ClientID %>").set_value("");                   
                    $find("<%= rcbEditPrimState.ClientID %>").set_text("");
                    $find("<%= rtbEditZip.ClientID %>").set_value("");
                    $find("<%= rtbEditInsFirstName.ClientID %>").enable();
                    $find("<%= rtbEditLastName.ClientID %>").enable();
                    $find("<%= rtbEditssn.ClientID %>").enable();
                    $find("<%= rcbEditGender.ClientID %>").enable();
                    $find("<%= rtbEditAdd1.ClientID %>").enable();
                    $find("<%= rtbEditAdd2.ClientID %>").enable();
                    $find("<%= rtbEditPrimCity.ClientID %>").enable();                  
                    $find("<%= rcbEditPrimState.ClientID %>").enable();
                    $find("<%= rtbEditZip.ClientID %>").enable();
                    $find("<%= rdpEditPrimaryDOB.ClientID %>").set_enabled(true);

                    $find("<%= rtbEditInsFirstName.ClientID %>").set_value(args.get_item().getDataKeyValue("primary_insured_first_name"));
                    $find("<%= rtbEditLastName.ClientID %>").set_value(args.get_item().getDataKeyValue("primary_insured_name"));
                    $find("<%= rtbEditssn.ClientID %>").set_value(args.get_item().getDataKeyValue("primary_ssn_id"));
                    //Added by Sruthi V on 12-Jul-2019 
                    ValidatorEnable(document.getElementById("<%= rfvEditStuRelIns.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvSubsFirstName.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvSubsLastName.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvEditGender.ClientID %>"), true);

                    if (args.get_item().getDataKeyValue("primary_gender") == "Male") {
                        $find("<%= rcbEditGender.ClientID %>").set_text("Male")
                        $find("<%= rcbEditGender.ClientID %>").set_value("M");

                    }
                    else if (args.get_item().getDataKeyValue("primary_gender") == "Female") {
                        $find("<%= rcbEditGender.ClientID %>").set_text("Female")
                        $find("<%= rcbEditGender.ClientID %>").set_value("F");

                    }
                    else {
                        $find("<%= rcbEditGender.ClientID %>").set_text("");
                        $find("<%= rcbEditGender.ClientID %>").set_value("");
                    }

                    $find("<%= rtbEditAdd1.ClientID %>").set_value(args.get_item().getDataKeyValue("primary_address_1"));
                    $find("<%= rtbEditAdd2.ClientID %>").set_value(args.get_item().getDataKeyValue("primary_address_2"));
                    $find("<%= rdpEditPrimaryDOB.ClientID %>").get_dateInput().set_value(args.get_item().getDataKeyValue("primary_birth_date"));
                    $find("<%= rtbEditPrimCity.ClientID %>").set_value(args.get_item().getDataKeyValue("primary_city"));                
                    if (args.get_item().getDataKeyValue("primary_state") != null) {
                        $find("<%= rcbEditPrimState.ClientID %>").set_text(args.get_item().getDataKeyValue("primary_state"));
                    }                    
                    $find("<%= rtbEditZip.ClientID %>").set_value(args.get_item().getDataKeyValue("primary_zip"));
                    $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                }

                $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
            }

            //To Clear all text box in edit mode
            function ClearInsuranceInfo() {

                $find("<%= rtbInsurance.ClientID %>").set_value("");
                $find("<%= rtbAddress1.ClientID %>").set_value("");
                $find("<%= rtbAddress2.ClientID %>").set_value("");
                $find("<%= rtbEmptyCity.ClientID %>").set_value("");              
                $find("<%= rcbState.ClientID %>").set_text("");              
                $find("<%= rtbZip.ClientID %>").set_value("");
                $find("<%= rtbExtCarID.ClientID %>").set_value("");

                $find("<%= rtbEmployer.ClientID %>").set_value("");
                $find("<%= rcbInsCategory.ClientID %>").set_text("");
                $find("<%= rtbPolicy.ClientID %>").set_value("");
                $find("<%= rtbGroup.ClientID %>").set_value("");
                document.getElementById("<%= chkEditCounsCarrier.ClientID %>").checked = false;
                document.getElementById("<%= chkComplete.ClientID %>").checked = false;
                $find("<%= rdpEffDate.ClientID %>").get_dateInput().set_value("");
                $find("<%= rdpExpiration.ClientID %>").get_dateInput().set_value("");
                document.getElementById("<%= chkAuth.ClientID %>").checked = false;
                document.getElementById("<%= chkReff.ClientID %>").checked = false;
                $find("<%= rtbCarrPhone.ClientID %>").set_value("");
                $find("<%= rtbStatusPhone.ClientID %>").set_value("");
                $find("<%= rtbAuthorization.ClientID %>").set_value("");
                document.getElementById("<%= lblRecognizedEditFlag.ClientID %>").innerHTML = "";

                $find("<%= rcbEditRel.ClientID %>").set_text("");
                $find("<%= rtbEditInsFirstName.ClientID %>").set_value("");
                $find("<%= rtbEditLastName.ClientID %>").set_value("");
                $find("<%= rtbEditssn.ClientID %>").set_value("");
                $find("<%= rcbEditGender.ClientID %>").set_value("");
                $find("<%= rcbEditGender.ClientID %>").set_text("");
                $find("<%= rtbEditAdd1.ClientID %>").set_value("");
                $find("<%= rtbEditAdd2.ClientID %>").set_value("");
                $find("<%= rdpEditPrimaryDOB.ClientID %>").get_dateInput().set_value("");
                $find("<%= rtbEditPrimCity.ClientID %>").set_value("");              
                 $find("<%= rcbEditPrimState.ClientID %>").set_text("");
                $find("<%= rtbEditZip.ClientID %>").set_value("");
            }
            //=============================== Insurance Info Row Selected End================================================

            //=============================== Carrier Info Displayed to Client Begin================================================

            function ClearInsuranceCarrier() {
                $find("<%= rtbBOInsInsuranceCli.ClientID %>").set_value("");
                $find("<%= rtbBOInsAddress1Cli.ClientID %>").set_value("");
                $find("<%= rtbBOInsAddress2Cli.ClientID %>").set_value("");
                $find("<%= rtbBOInsCityCli.ClientID %>").set_value("");
                $find("<%= rtbBOInsStateCli.ClientID %>").set_value("");
                $find("<%= rtbBOInsZipCli.ClientID %>").set_value("");

                $find("<%= rtbSMCInsCli.ClientID %>").set_value("");
                $find("<%= rtbSMCInsAddressCli.ClientID %>").set_value("");
                $find("<%= rtbSMCInsAddress2Cli.ClientID %>").set_value("");
                $find("<%= rtbSMCInsCityCli.ClientID %>").set_value("");
                $find("<%= rtbSMCInsStateCli.ClientID %>").set_value("");
                $find("<%= rtbSMCInsZipCli.ClientID %>").set_value("");

                $find("<%= rtbLocalInsCarCli.ClientID %>").set_value("");
                $find("<%= rtbLocInsCarAdd1Cli.ClientID %>").set_value("");
                $find("<%= rtbLocCarInsAdd2Cli.ClientID %>").set_value("");
                $find("<%= rtbLocCarInsCityCli.ClientID %>").set_value("");
                $find("<%= rtbLocCarInsStateCli.ClientID %>").set_value("");
                $find("<%= rtbLocCarInsZipCli.ClientID %>").set_value("");
            }

            function lnkICarrierName_OnClientClick(Sender) {                
                ClearInsuranceCarrier()
                if ($find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                    wsPMSystem.GetCarrierInsuranceInfo($find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("stu_ins_info_id"), GetCliCarrierInfoSuccess, GetCliCarrierInfoFailure);
                }
                return false;
            }

            function GetCliCarrierInfoSuccess(result) {

                if (result["OutPut"] == "SUCCESS") {
                    $find("<%= rtbBOInsInsuranceCli.ClientID %>").set_value(result["InsCarrier"]);
                    $find("<%= rtbBOInsAddress1Cli.ClientID %>").set_value(result["Address1"]);
                    $find("<%= rtbBOInsAddress2Cli.ClientID %>").set_value(result["Address2"]);
                    $find("<%= rtbBOInsCityCli.ClientID %>").set_value(result["City"]);
                    $find("<%= rtbBOInsStateCli.ClientID %>").set_value(result["State"]);
                    $find("<%= rtbBOInsZipCli.ClientID %>").set_value(result["Zip"]);

                    $find("<%= rtbSMCInsCli.ClientID %>").set_value(result["SoftcareCarrier"]);
                    $find("<%= rtbSMCInsAddressCli.ClientID %>").set_value(result["SoftcareAddress1"]);
                    $find("<%= rtbSMCInsAddress2Cli.ClientID %>").set_value(result["SoftcareAddress2"]);
                    $find("<%= rtbSMCInsCityCli.ClientID %>").set_value(result["SoftcareCity"]);
                    $find("<%= rtbSMCInsStateCli.ClientID %>").set_value(result["SoftcareState"]);
                    $find("<%= rtbSMCInsZipCli.ClientID %>").set_value(result["SoftcareZip"]);
                    if (result["SoftcareCarrier"] == "")
                        document.getElementById("<%= lblNoSMCInsMapCli.ClientID %>").innerHTML = "NO INSURANCE MAPPING";
                    else
                        document.getElementById("<%= lblNoSMCInsMapCli.ClientID %>").innerHTML = "";

                    $find("<%= rtbLocalInsCarCli.ClientID %>").set_value(result["LocalCarrier"]);
                    $find("<%= rtbLocInsCarAdd1Cli.ClientID %>").set_value(result["LocalAddress1"]);
                    $find("<%= rtbLocCarInsAdd2Cli.ClientID %>").set_value(result["LocalAddress2"]);
                    $find("<%= rtbLocCarInsCityCli.ClientID %>").set_value(result["LocalCity"]);
                    $find("<%= rtbLocCarInsStateCli.ClientID %>").set_value(result["LocalState"]);
                    $find("<%= rtbLocCarInsZipCli.ClientID %>").set_value(result["LocalZip"]);

                    $find("<%= rwCarrierName.ClientID %>").set_title("Carrier Info - " + result["PrimaryInsLastName"] + " , " + result["PrimartyInsFirstName"]);
                    $find("<%= rwCarrierName.ClientID %>").show();
                } else {
                    alert(result["OutPut"]);
                }
            }

            function GetCliCarrierInfoFailure(result) {
                alert(result.get_message());
            }


            //=============================== Carrier Info Displayed to Client End================================================

            //=============================== Images RadWindow Begin==============================================================

            function rwImageDetails_OnClientShow(sender, args) {
                rgRwImgDetails_OnGridCreated($find("<%= rgRwImgDetails.ClientID %>"), "");
            }

            function rgRwImgDetails_OnGridCreated(sender, args) {
                var browserWinHeight;
                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }

                var decidedHt = browserWinHeight - 200;
                var scrollArea = $find("<%= rgRwImgDetails.ClientID %>").GridDataDiv;
                var dataHeight = $find("<%= rgRwImgDetails.ClientID %>").get_masterTableView().get_element().clientHeight;

                if (decidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgRwImgDetails.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgRwImgDetails.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = decidedHt + "px";
                    $find("<%= rgRwImgDetails.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    if ((navigator.appName.indexOf("Internet Explorer") != -1) && (navigator.userAgent.indexOf("MSIE 9") != -1)) {
                        $find("<%= rgRwImgDetails.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "98.5%";
                    }
                    else {
                        $find("<%= rgRwImgDetails.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }

                $find("<%= rwImageDetails.ClientID %>").set_height(document.getElementById("<%= tblImageDetails.ClientID %>").clientHeight + 50);
                sender.MasterTableView.get_element().style.fontSize = "8pt";

            }
            function rbImages_OnClientClicked(sender, args) {               
                if (document.getElementById("<%= hfStudentid.ClientID %>").value == "") {
                    alert("Please select Student");
                    return false;
                }

                if (document.getElementById("<%= hfSelectedGrpID.ClientID %>").value == "") {
                    alert("Please select Group");
                    return false;
                }
                wsBackStage.GetImageDetails(document.getElementById("<%= hfStudentid.ClientID %>").value, document.getElementById("<%= hfSelectedGrpID.ClientID %>").value,
                function GetImageDetailsSuccess(result) {
                    $find("<%= ralpInsuranceClient.ClientID %>").show("<%= tblInsuranceClient.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            $find("<%= rgRwImgDetails.ClientID %>").get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            $find("<%= rgRwImgDetails.ClientID %>").get_masterTableView().set_dataSource(result);
                            $find("<%= rgRwImgDetails.ClientID %>").get_masterTableView().dataBind();
                            $find("<%= rwImageDetails.ClientID %>").set_title("Images - " + document.getElementById("<%= hfStudentName.ClientID %>").value);
                            $find("<%= rwImageDetails.ClientID %>").show();
                            $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                        }
                        else {
                            $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        $find("<%= rgRwImgDetails.ClientID %>").get_masterTableView().set_dataSource(new Array());
                        $find("<%= rgRwImgDetails.ClientID %>").get_masterTableView().dataBind();
                        $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                        if ($find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems().length != 0) { 
                            $find("<%= rwImageDetails.ClientID %>").set_title("Images - " + $find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("primary_insured_name") + " , " + $find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("primary_insured_first_name"));
                        }
                        $find("<%= rwImageDetails.ClientID %>").show();

                    }

                    $find("<%= rwImageDetails.ClientID %>").set_height(document.getElementById("<%= tblImageDetails.ClientID %>").clientHeight + 50);
                    $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                    rgRwImgDetails_OnGridCreated($find("<%=rgRwImgDetails.ClientID %>"), "");

                }, function GetImageDetailsFailure(result) {
                    $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                    alert(result[0].ErrMsg);
                });

            }
            //=============================== Images RadWindow End================================================

            //=============================== Update Begin================================================

            function Update_Click(sender) {
                           
                if (!Page_ClientValidate("vgUpdatePayerid")) {
                    return false;
                }
                if (document.getElementById(sender.id.replace("rtbUpdate", "chkComplete")).checked) {
                    if (!confirm("Are you sure you want to complete Insurance Detail?")) {
                        return false;
                    }
                }

                if (document.getElementById("<%= chkSelFrontImage.ClientID %>").checked) {
                    insFrntFilename = document.getElementById("<%= hfFrontFileName.ClientID %>").value;
                    insFrntFileBase = document.getElementById("<%= hfFrontFileBase64.ClientID %>").value;
                }

                if (document.getElementById("<%= chkSelBackImage.ClientID %>").checked) {
                    insBackFilename = document.getElementById("<%= hfBackFileName.ClientID %>").value;
                    insBackFileBase = document.getElementById("<%= hfBackFileBase64.ClientID %>").value;
                }
                var expDate = ($find("<%= rdpExpiration.ClientID %>").get_selectedDate() == null) ? "" : $find("<%= rdpExpiration.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                var subDOB = ($find("<%= rdpEditPrimaryDOB.ClientID %>").get_selectedDate() == null) ? "" : $find("<%= rdpEditPrimaryDOB.ClientID %>").get_selectedDate().format("MM-dd-yyyy");

                $find("<%= ralpInsuranceClient.ClientID %>").show("<%= tblInsuranceClient.ClientID %>");
                var empName = document.getElementById("<%= hfStudentName.ClientID %>").value;
                if ((document.getElementById("<%= hfFrontAttID.ClientID %>").value != "") || (document.getElementById("<%= hfBackAttID.ClientID %>").value != "")) {
                    wsBackStage.UpdateInsuranceInfo($find("<%= rtbEmployer.ClientID %>").get_value(), $find("<%= rcbInsCategory.ClientID %>").get_text(), $find("<%= rtbPolicy.ClientID %>").get_value()
                , $find("<%= rtbGroup.ClientID %>").get_value(), $find("<%= rdpEffDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy"), expDate, (document.getElementById(sender.id.replace("rtbUpdate", "chkAuth")).checked) ? "Y" : "N"
                , (document.getElementById(sender.id.replace("rtbUpdate", "chkReff")).checked) ? "Y" : "N", $find("<%= rtbCarrPhone.ClientID %>").get_value(), $find("<%= rtbStatusPhone.ClientID %>").get_value(), $find("<%= rtbAuthorization.ClientID %>").get_value()
                , $find("<%= rcbEditRel.ClientID %>").get_text(), $find("<%= rtbEditInsFirstName.ClientID %>").get_value(), $find("<%= rtbEditLastName.ClientID %>").get_value(), $find("<%= rtbEditssn.ClientID %>").get_value(), $find("<%= rtbEditAdd1.ClientID %>").get_value()
                , $find("<%= rtbEditAdd2.ClientID %>").get_value(), subDOB, $find("<%= rtbEditPrimCity.ClientID %>").get_value(), $find("<%= rcbEditPrimState.ClientID %>").get_text(), $find("<%= rtbEditZip.ClientID %>").get_value()
                , $find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("stu_ins_info_id"), (document.getElementById(sender.id.replace("rtbUpdate", "chkEditCounsCarrier")).checked) ? "Y" : "N"
                , document.getElementById("<%= hfFrontFileName.ClientID %>").value, insFrntFileBase, document.getElementById("<%= hfBackFileName.ClientID %>").value, insBackFileBase, empName, document.getElementById("<%= hfFrontAttID.ClientID %>").value, document.getElementById("<%= hfBackAttID.ClientID %>").value, $find("<%= rcbDelete.ClientID %>").get_value()
                , $find("<%= rtbPayerID.ClientID %>").get_value(), $find("<%= rcbEditGender.ClientID %>").get_value(), (document.getElementById(sender.id.replace("rtbUpdate", "chkComplete")).checked) ? "Y" : "N", document.getElementById("<%= hfNextDocID.ClientID %>").value, $find("<%= rtbNotes.ClientID %>").get_value(), UpdateInsuranceInfoSuccess, UpdateInsuranceInfoFailure);
                }
                else {
                    wsBackStage.UpdateInsuranceInfo($find("<%= rtbEmployer.ClientID %>").get_value(), $find("<%= rcbInsCategory.ClientID %>").get_text(), $find("<%= rtbPolicy.ClientID %>").get_value()
                , $find("<%= rtbGroup.ClientID %>").get_value(), $find("<%= rdpEffDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy"), expDate, (document.getElementById(sender.id.replace("rtbUpdate", "chkAuth")).checked) ? "Y" : "N"
                , (document.getElementById(sender.id.replace("rtbUpdate", "chkReff")).checked) ? "Y" : "N", $find("<%= rtbCarrPhone.ClientID %>").get_value(), $find("<%= rtbStatusPhone.ClientID %>").get_value(), $find("<%= rtbAuthorization.ClientID %>").get_value()
                , $find("<%= rcbEditRel.ClientID %>").get_text(), $find("<%= rtbEditInsFirstName.ClientID %>").get_value(), $find("<%= rtbEditLastName.ClientID %>").get_value(), $find("<%= rtbEditssn.ClientID %>").get_value(), $find("<%= rtbEditAdd1.ClientID %>").get_value()
                , $find("<%= rtbEditAdd2.ClientID %>").get_value(), subDOB, $find("<%= rtbEditPrimCity.ClientID %>").get_value(), $find("<%= rcbEditPrimState.ClientID %>").get_text(), $find("<%= rtbEditZip.ClientID %>").get_value()
                , $find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("stu_ins_info_id"), (document.getElementById(sender.id.replace("rtbUpdate", "chkEditCounsCarrier")).checked) ? "Y" : "N"
                , insFrntFilename, insFrntFileBase, insBackFilename, insBackFileBase, empName, document.getElementById("<%= hfFrontAttID.ClientID %>").value, document.getElementById("<%= hfBackAttID.ClientID %>").value, $find("<%= rcbDelete.ClientID %>").get_value()
                , $find("<%= rtbPayerID.ClientID %>").get_value(), $find("<%= rcbEditGender.ClientID %>").get_value(), (document.getElementById(sender.id.replace("rtbUpdate", "chkComplete")).checked) ? "Y" : "N", document.getElementById("<%= hfNextDocID.ClientID %>").value, $find("<%= rtbNotes.ClientID %>").get_value(), UpdateInsuranceInfoSuccess, UpdateInsuranceInfoFailure);

                }
                return false;
            }

            function UpdateInsuranceInfoSuccess(UpdateList) {
                modeType = "";
                if (UpdateList.split("|")[0] == "SUCCESS") {
                    if (navigator.userAgent.indexOf("MSIE 9.0") > -1) {

                        if (($find("<%= rauInsFrontImage.ClientID %>").getUploadedFiles().length > 0) || ($find("<%= rauInsBackImage.ClientID %>").getUploadedFiles().length > 0)) {
                            document.getElementById("<%= hfUploadCount.ClientID %>").value = "Y";
                            document.getElementById("<%= btnEditUpload.ClientID %>").click();
                            // bindStuInsInfo();
                            document.getElementById("<%= hfUploadCount.ClientID %>").value = "N";
                        }
                        else {
                            bindStuInsInfo();
                        }
                    }
                    else {
                        bindStuInsInfo();
                    }


                    if (typeof ucInsuranceClientClose == 'function') {
                        $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                        ucInsuranceClientClose();
                    }
                    return false;
                }
                else {
                    $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                    alert(UpdateList.split("|")[1]);
                    return false;
                }
            }

            function UpdateInsuranceInfoFailure(UpdateList) {
                modeType = "";
                $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                alert(UpdateList.get_message());
            }

            function imgBtnEditCancel_OnClientClick(sender) {
                modeType = "";
                $find("<%= ralpInsuranceClient.ClientID %>").show("<%= tblInsuranceClient.ClientID %>");
                bindStuInsInfo();
                return false;
            }

            //=============================== Update End================================================

            //=============================== Insert Begin================================================
            function Insert_Click(sender) {               
                
                if (!Page_ClientValidate("vgInsert")) {
                    return false;
                }

                if (document.getElementById(sender.id.replace("rtbInsert", "chkInsComplete")).checked) {
                    if (!confirm("Are you sure you want to complete Insurance Detail?")) {
                        return false;
                    }
                }

                if (document.getElementById("<%= chkSelFrontImage.ClientID %>").checked) {
                    insIFrntFileBase = document.getElementById("<%= hfFrontFileBase64.ClientID %>").value;
                    insIFrntFilename = document.getElementById("<%= hfFrontFileName.ClientID %>").value;
                }

                if (document.getElementById("<%= chkSelBackImage.ClientID %>").checked) {
                    insIBackFileBase = document.getElementById("<%= hfBackFileBase64.ClientID %>").value;
                    insIBackFilename = document.getElementById("<%= hfBackFileName.ClientID %>").value;
                }


                var expDate = ($find("<%= rdpInsExpDate.ClientID %>").get_selectedDate() == null) ? "" : $find("<%= rdpInsExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                var subDOB = ($find("<%= rdpInsertPrimaryDOB.ClientID %>").get_selectedDate() == null) ? "" : $find("<%= rdpInsertPrimaryDOB.ClientID %>").get_selectedDate().format("MM-dd-yyyy");

                $find("<%= ralpInsuranceClient.ClientID %>").show("<%= tblInsuranceClient.ClientID %>");
                var empName = document.getElementById("<%= hfStudentName.ClientID %>").value;                 
                if ((document.getElementById("<%= hfIFrontAttID.ClientID %>").value != "") || (document.getElementById("<%= hfIBackAttID.ClientID %>").value != "")) {
                    wsBackStage.InsertInsuranceInfo($find("<%= rtbInsInsuranceInsert.ClientID %>").get_value(), $find("<%= rtbInsAddress1Insert.ClientID %>").get_value(), $find("<%= rtbInsAddress2Insert.ClientID %>").get_value()
                , $find("<%= rtbInsCityInsert.ClientID %>").get_value(), $find("<%= rcbInsStateInsert.ClientID %>").get_text(), $find("<%= rtbInsZipInsert.ClientID %>").get_value()
                , $find("<%= rtbInsExtCarID.ClientID %>").get_value(), $find("<%= rtbInsEmployer.ClientID %>").get_value(), $find("<%= rcbInsInsCategory.ClientID %>").get_text()
                , $find("<%= rtbInsPolicy.ClientID %>").get_value(), $find("<%= rtbInsGroup.ClientID %>").get_value(), $find("<%= rdpInsertEffDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy")
                , expDate, (document.getElementById(sender.id.replace("rtbInsert", "chkInsCounsCarrier")).checked) ? "Y" : "N"
                , (document.getElementById(sender.id.replace("rtbInsert", "chkInsAuth")).checked) ? "Y" : "N", (document.getElementById(sender.id.replace("rtbInsert", "chkInsReff")).checked) ? "Y" : "N"
                , $find("<%= rtbInsCarrPhone.ClientID %>").get_value(), $find("<%= rtbInsStatusPhone.ClientID %>").get_value(), $find("<%= rtbInsAuthorization.ClientID %>").get_value()
                , $find("<%= rcbInsRel.ClientID %>").get_text(), $find("<%= rtbInsInsFirstName.ClientID %>").get_value(), $find("<%= rtbInsLastName.ClientID %>").get_value(), $find("<%= rtbInsssn.ClientID %>").get_value()
                , $find("<%= rtbInsAdd1.ClientID %>").get_value(), $find("<%= rtbInsAdd2.ClientID %>").get_value(), subDOB, $find("<%= rtbInsPrimCity.ClientID %>").get_value()
                , $find("<%= rcbInsPrimState.ClientID %>").get_text(), $find("<%= rtbInsZipIns.ClientID %>").get_value(), document.getElementById("<%= hfInsCarID.ClientID %>").value, document.getElementById("<%= hfAmdExtLookupID.ClientID %>").value
                , document.getElementById("<%= hfPMInsCarID.ClientID %>").value, document.getElementById("<%= hfSelectedGrpID.ClientID %>").value, document.getElementById("<%= hfUploadCount.ClientID %>").value, document.getElementById("<%= hfStudentid.ClientID %>").value
                , document.getElementById("<%= hfIFrontFileName.ClientID %>").value, insIFrntFileBase, document.getElementById("<%= hfIBackFileName.ClientID %>").value, insIBackFileBase, empName, document.getElementById("<%= hfIFrontAttID.ClientID %>").value, document.getElementById("<%= hfIBackAttID.ClientID %>").value
                , $find("<%= rcbInsGender.ClientID %>").get_value(), (document.getElementById(sender.id.replace("rtbInsert", "chkInsComplete")).checked) ? "Y" : "N", document.getElementById("<%= hfNextDocID.ClientID %>").value, $find("<%= rtbEmptyNotes.ClientID %>").get_value(), InsertInsuranceInfoSuccess, InsertInsuranceInfoFailure)

                }
                else {
                    wsBackStage.InsertInsuranceInfo($find("<%= rtbInsInsuranceInsert.ClientID %>").get_value(), $find("<%= rtbInsAddress1Insert.ClientID %>").get_value(), $find("<%= rtbInsAddress2Insert.ClientID %>").get_value()
                , $find("<%= rtbInsCityInsert.ClientID %>").get_value(), $find("<%= rcbInsStateInsert.ClientID %>").get_text(), $find("<%= rtbInsZipInsert.ClientID %>").get_value()
                , $find("<%= rtbInsExtCarID.ClientID %>").get_value(), $find("<%= rtbInsEmployer.ClientID %>").get_value(), $find("<%= rcbInsInsCategory.ClientID %>").get_text()
                , $find("<%= rtbInsPolicy.ClientID %>").get_value(), $find("<%= rtbInsGroup.ClientID %>").get_value(), $find("<%= rdpInsertEffDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy")
                , expDate, (document.getElementById(sender.id.replace("rtbInsert", "chkInsCounsCarrier")).checked) ? "Y" : "N"
                , (document.getElementById(sender.id.replace("rtbInsert", "chkInsAuth")).checked) ? "Y" : "N", (document.getElementById(sender.id.replace("rtbInsert", "chkInsReff")).checked) ? "Y" : "N"
                , $find("<%= rtbInsCarrPhone.ClientID %>").get_value(), $find("<%= rtbInsStatusPhone.ClientID %>").get_value(), $find("<%= rtbInsAuthorization.ClientID %>").get_value()
                , $find("<%= rcbInsRel.ClientID %>").get_text(), $find("<%= rtbInsInsFirstName.ClientID %>").get_value(), $find("<%= rtbInsLastName.ClientID %>").get_value(), $find("<%= rtbInsssn.ClientID %>").get_value()
                , $find("<%= rtbInsAdd1.ClientID %>").get_value(), $find("<%= rtbInsAdd2.ClientID %>").get_value(), subDOB, $find("<%= rtbInsPrimCity.ClientID %>").get_value()
                , $find("<%= rcbInsPrimState.ClientID %>").get_text(), $find("<%= rtbInsZipIns.ClientID %>").get_value(), document.getElementById("<%= hfInsCarID.ClientID %>").value, document.getElementById("<%= hfAmdExtLookupID.ClientID %>").value
                , document.getElementById("<%= hfPMInsCarID.ClientID %>").value, document.getElementById("<%= hfSelectedGrpID.ClientID %>").value, document.getElementById("<%= hfUploadCount.ClientID %>").value, document.getElementById("<%= hfStudentid.ClientID %>").value
                , insIFrntFilename, insIFrntFileBase, insIBackFilename, insIBackFileBase, empName, document.getElementById("<%= hfIFrontAttID.ClientID %>").value, document.getElementById("<%= hfIBackAttID.ClientID %>").value
               , $find("<%= rcbInsGender.ClientID %>").get_value(), (document.getElementById(sender.id.replace("rtbInsert", "chkInsComplete")).checked) ? "Y" : "N", document.getElementById("<%= hfNextDocID.ClientID %>").value, $find("<%= rtbEmptyNotes.ClientID %>").get_value(), InsertInsuranceInfoSuccess, InsertInsuranceInfoFailure)
                }

                return false;
            }

            function InsertInsuranceInfoSuccess(InsertList) {
                modeType = "";
                if (InsertList.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfStuInsInfoID.ClientID %>").value = InsertList.split("|")[1];

                    if (navigator.userAgent.indexOf("MSIE 9.0") > -1) {
                        if (($find("<%= rauIInsFrontImage.ClientID %>").getUploadedFiles().length > 0) || ($find("<%= rauIInsBackImage.ClientID %>").getUploadedFiles().length > 0)) {

                            document.getElementById("<%= hfUploadCount.ClientID %>").value = "Y";
                            document.getElementById("<%= btnEditUpload.ClientID %>").click();
                            //bindStuInsInfo();
                            document.getElementById("<%= hfUploadCount.ClientID %>").value = "N";
                        }
                        else {
                            bindStuInsInfo();
                        }
                    }
                    else {
                        insCmdName = "Insert";
                        bindStuInsInfo();
                    }

                    if (typeof ucInsuranceClientClose == 'function') {
                        $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                        ucInsuranceClientClose();
                    }
                    return false;
                }
                else {
                    $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                    alert(InsertList.split("|")[1]);
                    return false;
                }
            }

            function InsertInsuranceInfoFailure(InsertList) {
                modeType = "";
                $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                alert(InsertList.get_message());
            }

            function imgbtnInsertCancel_OnClientClick(sender) {
                modeType = "";
                $find("<%= ralpInsuranceClient.ClientID %>").show("<%= tblInsuranceClient.ClientID %>");
                bindStuInsInfo();
                return false;
            }

            //=============================== Insert End================================================
            var btnLookupClick;

            function btnLookUpFront_OnClientClick(sender) {
                btnLookupClick = sender.id;


                if (document.getElementById("<%= hfStudentid.ClientID %>").value == "") {
                    alert("Please select Student");
                    return false;
                }

                if (document.getElementById("<%= hfSelectedGrpID.ClientID %>").value == "") {
                    alert("Please select Group");
                    return false;
                }

                var stu_id = document.getElementById("<%= hfStudentid.ClientID %>").value;
                var Grp_id = document.getElementById("<%= hfSelectedGrpID.ClientID %>").value;

                wsBackStage.GetImageDetails(stu_id, Grp_id,
                function GetDownloadDetailsSuccess(result) {
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            $find("<%= ralpInsuranceClient.ClientID %>").show("<%= tblInsuranceClient.ClientID %>");
                            $find("<%= rgDownload.ClientID %>").get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            $find("<%= rgDownload.ClientID %>").get_masterTableView().set_dataSource(result);
                            $find("<%= rgDownload.ClientID %>").get_masterTableView().dataBind();
                            $find("<%= rwDownload.ClientID %>").show();
                            $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                        }
                        else {
                            $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        $find("<%= rgDownload.ClientID %>").get_masterTableView().set_dataSource(new Array());
                        $find("<%= rgDownload.ClientID %>").get_masterTableView().dataBind();
                        $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                        $find("<%= rwDownload.ClientID %>").show();
                    }
                    $find("<%= rwDownload.ClientID %>").show();
                    $find("<%= rwDownload.ClientID %>").set_height(document.getElementById("<%= tblDownload.ClientID %>").clientHeight + 50);
                    rgDownload_OnGridCreated($find("<%=rgDownload.ClientID %>"), "");

                }, function GetDownloadDetailsFailure(result) {
                    $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                    alert(result[0].ErrMsg);
                });
                return false;
            }

            function btnLookUpBack_OnClientClick(sender) {
                btnLookupClick = sender.id;

                if (document.getElementById("<%= hfStudentid.ClientID %>").value == "") {
                    alert("Please select Student");
                    return false;
                }

                if (document.getElementById("<%= hfSelectedGrpID.ClientID %>").value == "") {
                    alert("Please select Group");
                    return false;
                }

                var stu_id = document.getElementById("<%= hfStudentid.ClientID %>").value;
                var Grp_id = document.getElementById("<%= hfSelectedGrpID.ClientID %>").value;

                wsBackStage.GetImageDetails(stu_id, Grp_id,
                function GetDownloadDetailsSuccess(result) {
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            $find("<%= rgDownload.ClientID %>").get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            $find("<%= rgDownload.ClientID %>").get_masterTableView().set_dataSource(result);
                            $find("<%= rgDownload.ClientID %>").get_masterTableView().dataBind();
                            $find("<%= rwDownload.ClientID %>").show();
                            $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                        }
                        else {
                            $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        $find("<%= rgDownload.ClientID %>").get_masterTableView().set_dataSource(new Array());
                        $find("<%= rgDownload.ClientID %>").get_masterTableView().dataBind();
                        $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                        $find("<%= rwDownload.ClientID %>").show();
                    }
                    $find("<%= rwDownload.ClientID %>").show();
                    $find("<%= rwDownload.ClientID %>").set_height(document.getElementById("<%= tblDownload.ClientID %>").clientHeight + 50);
                    rgDownload_OnGridCreated($find("<%=rgDownload.ClientID %>"), "");

                }, function GetDownloadDetailsFailure(result) {
                    $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                    alert(result[0].ErrMsg);
                });
                return false;

            }

            function rwDownload_OnClientClose(sender, args) {
                document.getElementById("<%= hfImgFrontControlID.ClientID %>").value = "";
                document.getElementById("<%= hfImgBackControlID.ClientID %>").value = "";
            }


            function rwDownload_OnClientShow(sender, args) {
                rgDownload_OnGridCreated($find("<%= rgDownload.ClientID %>"), "");
            }


            function rgDownload_OnGridCreated(sender, args) {
                var browserWinHeight;
                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }

                var decidedHt = browserWinHeight - 200;
                var scrollArea = $find("<%= rgDownload.ClientID %>").GridDataDiv;
                var dataHeight = $find("<%= rgDownload.ClientID %>").get_masterTableView().get_element().clientHeight;

                if (decidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgDownload.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgDownload.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = decidedHt + "px";
                    $find("<%= rgDownload.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    if ((navigator.appName.indexOf("Internet Explorer") != -1) && (navigator.userAgent.indexOf("MSIE 9") != -1)) {
                        $find("<%= rgDownload.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "98.5%";
                    }
                    else {
                        $find("<%= rgDownload.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }

                $find("<%= rwDownload.ClientID %>").set_height(document.getElementById("<%= tblDownload.ClientID %>").clientHeight + 50);
                sender.MasterTableView.get_element().style.fontSize = "8pt";

            }
            //Added by Sruthi V on 12-Jul-2019
            function rgDownload_OnRowSelecting(sender, args) {                
                if (document.getElementById("<%= hfAddInsurance.ClientID %>").value == "No") {
                    args.set_cancel(true);                   
                }
            }

            function rgDownload_OnRowSelected(sender, args) {                
                var grid = sender;
                var MasterTable = grid.get_masterTableView();                
                if (document.getElementById("<%= tblInsEdit.ClientID %>").style.display == "") {
                    //Edit Mode
                    if (btnLookupClick.indexOf("btnLookUpFront") > -1) {
                        document.getElementById("<%= tdFrontAsync.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdImgFront.ClientID %>").style.display = "";
                        $find("<%= rtbInsFrontDesc.ClientID %>").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("description"));

                        document.getElementById("<%= hfFrontFileName.ClientID %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("file_name");
                        document.getElementById("<%= hfFrontAttID.ClientID %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("att_id");
                    }
                    else if (btnLookupClick.indexOf("btnLookUpBack") > -1) {
                        document.getElementById("<%= tdBackAsync.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdImgBack.ClientID %>").style.display = "";

                        $find("<%= rtbInsBackDesc.ClientID %>").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("description"));

                        document.getElementById("<%= hfBackFileName.ClientID %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("file_name");
                        document.getElementById("<%= hfBackAttID.ClientID %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("att_id");
                    }
                }
                else {
                    //Insert Mode
                    if (btnLookupClick.indexOf("btnILookUpFront") > -1) {
                        document.getElementById("<%= tdIFrontAsync.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdIImgFront.ClientID %>").style.display = "";
                        $find("<%= rtbIInsFrontDesc.ClientID %>").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("description"));

                        document.getElementById("<%= hfIFrontFileName.ClientID %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("file_name");
                        document.getElementById("<%= hfIFrontAttID.ClientID %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("att_id");
                    }
                    else if (btnLookupClick.indexOf("btnILookUpBack") > -1) {
                        document.getElementById("<%= tdIBackAsync.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdIImgBack.ClientID %>").style.display = "";

                        $find("<%= rtbIInsBackDesc.ClientID %>").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("description"));

                        document.getElementById("<%= hfIBackFileName.ClientID %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("file_name");
                        document.getElementById("<%= hfIBackAttID.ClientID %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("att_id");
                    }

                }
                $find("<%= rgDownload.ClientID %>").clearSelectedItems();
                $find("<%= rwDownload.ClientID %>").close();
                InsUploadValid = true;
            }

            function lnkViewImage_OnClientClick(selIndex) {                
                $find("<%= rgRwImgDetails.ClientID %>").clearSelectedItems();
                $find("<%= rgRwImgDetails.ClientID %>").get_masterTableView().get_dataItems()[selIndex].set_selected(true);
                document.getElementById("<%= hfVWAttID.ClientID %>").value = "";
                document.getElementById("<%= hfVWAttID.ClientID %>").value = $find("<%= rgRwImgDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("att_id");
                document.getElementById("<%= btnViewAtt.ClientID %>").click();
                return false;
            }

            function lbViewImage_OnClientClick(attID) {          
                document.getElementById("<%= hfVWAttID.ClientID %>").value = attID;
                document.getElementById("<%= btnViewAtt.ClientID %>").click();
                return false;
            }

            function rgDownload_OnRowDataBound(sender, args) {
                var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                var cells = Row.get_element().cells
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "lbView").getElementsByTagName("a")[0].onclick = function () { lbViewImage_OnClientClick(args.get_item().getDataKeyValue("att_id")) };
            }

            function rgRwImgDetails_OnRowDataBound(sender, args) {               
                var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                var cells = Row.get_element().cells
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "lnkViewImage").getElementsByTagName("a")[0].onclick = function () { lnkViewImage_OnClientClick(args.get_item().get_itemIndexHierarchical()) };
            }

            //===================================While hfAddInsurance is false hide Payer ID=================================

            function rgInsurance_OnRowDataBound(sender, args) {              
                var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                var cells = Row.get_element().cells

                sender.get_masterTableView().getCellByColumnUniqueName(Row, "DeleteColumn").onclick = function () { DeleteColumn_OnClientClick(args.get_item().get_itemIndexHierarchical()); };

                sender.get_masterTableView().getCellByColumnUniqueName(Row, "stu_ins_info_id").style.textAlign = "left";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "primary_insured_name").style.textAlign = "left";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "primary_insured_first_name").style.textAlign = "left";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "stu_relationship_to_insured").style.textAlign = "left";

                sender.get_masterTableView().getCellByColumnUniqueName(Row, "carrier_name").style.textAlign = "left";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "IDFront").style.textAlign = "center";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "IDBack").style.textAlign = "center";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "payer_id").style.textAlign = "left";

                if (document.getElementById("<%= hfAddInsurance.ClientID %>").value == "Yes") {
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "payer_id").style.width = "0px";
                }

                sender.get_masterTableView().getCellByColumnUniqueName(Row, "address_1").style.textAlign = "left";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "address_2").style.textAlign = "left";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "city").style.textAlign = "left";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "state").style.textAlign = "left";

                sender.get_masterTableView().getCellByColumnUniqueName(Row, "zip").style.textAlign = "left";

                sender.get_masterTableView().getCellByColumnUniqueName(Row, "amd_ext_car_look_id").style.textAlign = "right";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "insurance_category").style.textAlign = "left";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "policy_number").style.textAlign = "left";

                sender.get_masterTableView().getCellByColumnUniqueName(Row, "primary_employer").style.textAlign = "left";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "group_number").style.textAlign = "left";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "effective_date").style.textAlign = "center";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "expiration_date").style.textAlign = "center";

                sender.get_masterTableView().getCellByColumnUniqueName(Row, "counseling_carrier_flag").style.textAlign = "center";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "pre_auth_req_flag").style.textAlign = "center";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "referral_req_flag").style.textAlign = "center";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "carrier_phone").style.textAlign = "right";

                sender.get_masterTableView().getCellByColumnUniqueName(Row, "status_phone").style.textAlign = "right";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "pre_auth_phone").style.textAlign = "right";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "primary_birth_date").style.textAlign = "right";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "primary_address_1").style.textAlign = "left";

                sender.get_masterTableView().getCellByColumnUniqueName(Row, "primary_address_2").style.textAlign = "left";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "primary_city").style.textAlign = "left";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "primary_state").style.textAlign = "left";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "primary_zip").style.textAlign = "left";

                sender.get_masterTableView().getCellByColumnUniqueName(Row, "primary_ssn_id").style.textAlign = "right";
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "delete_flag").style.textAlign = "left";

                sender.get_masterTableView().getCellByColumnUniqueName(Row, "recognized_by_carrier").style.textAlign = "left";

                if (args.get_item().getDataKeyValue("FrontAttID") != null) {                   
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "IDFront").getElementsByTagName("a")[0].onclick = function () {
                        ViewInsAttachment(args.get_item().get_itemIndexHierarchical(), args.get_item().getDataKeyValue("FrontAttID"));
                    };
                }
                else {
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "IDFront").innerHTML = "";
                }

                if (args.get_item().getDataKeyValue("BackAttID") != null) {
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "IDBack").getElementsByTagName("a")[0].onclick = function () {
                        ViewInsAttachment(args.get_item().get_itemIndexHierarchical(), args.get_item().getDataKeyValue("BackAttID"));
                    }
                }
                else {
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "IDBack").innerHTML = "";
                }
            }
            function ViewInsAttachment(selIndex, AttID) {            
                if ($find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() != selIndex) {
                    $find("<%= rgInsurance.ClientID %>").clearSelectedItems();
                    $find("<%= rgInsurance.ClientID %>").get_masterTableView().get_dataItems()[selIndex].set_selected(true);
                }
                document.getElementById("<%= hfVWAttID.ClientID %>").value = AttID;
                document.getElementById("<%= btnViewAtt.ClientID %>").click();
            }
            function DeleteColumn_OnClientClick(selIndex) {
                modeType = "Delete";
                $find("<%= rgInsurance.ClientID %>").clearSelectedItems();
                $find("<%= rgInsurance.ClientID %>").get_masterTableView().get_dataItems()[selIndex].set_selected(true);

                if (confirm("Are you sure you want to delete this Insurance Detail -" + $find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("carrier_name") + "?") == false) {
                    return false;
                }
                $find("<%= ralpInsuranceClient.ClientID %>").show("<%= tblInsuranceClient.ClientID %>");
                wsBackStage.DeleteInsurance("DELETE", "", "", "", "", "", "", "", "", "", "", "", "", $find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("stu_ins_info_id"), "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "",
                function DeleteInsuranceSuccess(result) {

                    if (result.split("|")[0] != "ERROR") {
                        currInsSelIndex = 0;
                        bindStuInsInfo();
                    }
                    else {
                        $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                        if (result.split("|")[1] == "CLAIM_EXISTS") {
                            alert("A claim is filed using this Insurance Information. Can not be deleted");
                        }
                        else {
                            alert(result.split("|")[1]);
                        }
                    }
                }, function DeleteInsuranceFailure(result) {
                    $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                    alert(result.get_message());
                });

                return false;
            }

            function StudentInsAddNewRecordButton_OnClientClick(sender) {                    
                modeType = "Insert";
                $find("<%= rgInsurance.ClientID %>").get_masterTableView().clearSelectedItems();
                document.getElementById("<%= tblInsInsert.ClientID %>").style.display = "";
                document.getElementById("<%= tblInsEdit.ClientID %>").style.display = "none";

                document.getElementById("<%= chkSelFrontImage.ClientID %>").nextSibling.innerHTML = "Add Front Image";
                document.getElementById("<%= chkSelBackImage.ClientID %>").nextSibling.innerHTML = "Add Back Image";

                if ((document.getElementById("<%= hfFrontFileBase64.ClientID %>").value != "") && (document.getElementById("<%= hfBackFileBase64.ClientID %>").value != "")) {
                    //                    document.getElementById("<%= tblIDocScanUpload.ClientID %>").style.display = "";

                    document.getElementById("<%= tblInsUpload.ClientID %>").style.display = "none";
                    document.getElementById("<%= rbiFrontImage.ClientID %>").src = document.getElementById("<%= hfFrontFileBase64.ClientID %>").value;
                    document.getElementById("<%= rbiBackImage.ClientID %>").src = document.getElementById("<%= hfBackFileBase64.ClientID %>").value;
                    // document.getElementById(" rbiIFrontImageTooltip.ClientID %>").src = document.getElementById(" hfFrontFileBase64.ClientID %>").value;
                    //document.getElementById(" rbiIBackImageTooltip.ClientID %>").src = document.getElementById(" hfBackFileBase64.ClientID %>").value;

                    document.getElementById("<%= chkSelIFrontImage.ClientID %>").checked = false;
                    document.getElementById("<%= chkSelIBackImage.ClientID %>").checked = false;
                }
                else {
                    document.getElementById("<%= tblIDocScanUpload.ClientID %>").style.display = "none";
                    document.getElementById("<%= tblInsUpload.ClientID %>").style.display = "";
                }
                $telerik.findElement(document, "AddNewRecordButton").style.display = "none";
                $telerik.findElement(document, "lnkAddNew").innerHTML = "Add Insurance Details";

                $telerik.findElement(document, "AddNewRecordButton").style.cursor = "default";
                $telerik.findElement(document, "lnkAddNew").style.cursor = "default";

                if (document.getElementById("<%= hfAddInsurance.ClientID %>").value == "Yes") {

                    $find("<%= rtbPayerID.ClientID %>").get_element().style.display = "none";
                    document.getElementById("<%= lblEditPayerID.ClientID %>").innerHTML = "";

                    if (document.getElementById("<%= hfBillThroughAMD.ClientID %>").value == "Y") {
                        ValidatorEnable($telerik.findElement(document, "rfvInsCity"), true);
                        ValidatorEnable($telerik.findElement(document, "rfvInsState"), true);
                        ValidatorEnable($telerik.findElement(document, "rfvInsZip"), true);
                        ValidatorEnable($telerik.findElement(document, "rfvEditCarAddress1"), true);

                        $telerik.findElement(document, "lblEditCarAddress1").innerHTML = "*";
                        $telerik.findElement(document, "lblReqInsCity").innerHTML = "*";
                        $telerik.findElement(document, "lblInsCarState").innerHTML = "*";
                        $telerik.findElement(document, "lblReqInsZip").innerHTML = "*";
                    }
                    else {
                        ValidatorEnable($telerik.findElement(document, "rfvInsCity"), false);
                        ValidatorEnable($telerik.findElement(document, "rfvInsState"), false);
                        ValidatorEnable($telerik.findElement(document, "rfvInsZip"), false);
                        ValidatorEnable($telerik.findElement(document, "rfvEditCarAddress1"), false);

                        $telerik.findElement(document, "lblEditCarAddress1").innerHTML = "";
                        $telerik.findElement(document, "lblReqInsCity").innerHTML = "";
                        $telerik.findElement(document, "lblInsCarState").innerHTML = "";
                        $telerik.findElement(document, "lblReqInsZip").innerHTML = "";
                    }
                }
                else {
                    $telerik.findElement(document, "lnkAddNew").innerHTML = "Insurance Details";
                    $telerik.findElement(document, "AddNewRecordButton").style.cursor = "default";
                    $telerik.findElement(document, "AddNewRecordButton").style.display = "none";
                    $telerik.findElement(document, "lnkAddNew").style.cursor = "default";
                    document.getElementById("<%= tblInsInsert.ClientID %>").style.display = "none";
                    document.getElementById("<%= tblInsEdit.ClientID %>").style.display = "";
                    $find("<%= rtbPayerID.ClientID %>").get_element().style.display = "none";
                    document.getElementById("<%= lblEditPayerID.ClientID %>").innerHTML = "";
                    document.getElementById("<%= tdSaveCancel.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdUpdateCancel.ClientID %>").style.display = "none";
                    document.getElementById("<%= lnkDeleteFront.ClientID %>").style.display = "none";
                    document.getElementById("<%= lnkDeleteBack.ClientID %>").style.display = "none";
                    $find("<%= rgInsurance.ClientID %>").get_masterTableView().hideColumn($find("<%= rgInsurance.ClientID %>").get_masterTableView().getColumnByUniqueName("DeleteColumn").get_element().cellIndex);
                    if ((document.getElementById("<%= hfFrontFileBase64.ClientID %>").value == "") && (document.getElementById("<%= hfBackFileBase64.ClientID %>").value == "")) {
                        document.getElementById("<%= tblDocScanUpload.ClientID %>").style.display = "none";
                    }
                }
                clearInsertControls();
                return false;

            }

            function clearInsertControls() {

                $find("<%= rtbInsInsuranceInsert.ClientID %>").set_value("");
                $find("<%= rtbInsAddress1Insert.ClientID %>").set_value("");
                $find("<%= rtbInsAddress2Insert.ClientID %>").set_value("");
                $find("<%= rtbInsCityInsert.ClientID %>").set_value("");               
                $find("<%= rcbInsStateInsert.ClientID %>").set_text("");
                $find("<%= rtbInsZipInsert.ClientID %>").set_value("");
                $find("<%= rtbInsExtCarID.ClientID %>").set_value("");
                $find("<%= rtbInsEmployer.ClientID %>").set_value("");
                $find("<%= rcbInsInsCategory.ClientID %>").set_text("");
                $find("<%= rtbInsPolicy.ClientID %>").set_value("");
                $find("<%= rtbInsGroup.ClientID %>").set_value("");
                document.getElementById("<%= chkComplete.ClientID %>").checked = false;
                document.getElementById("<%= chkInsCounsCarrier.ClientID %>").checked = false;
                $find("<%= rdpInsertEffDate.ClientID %>").get_dateInput().set_value("");
                $find("<%= rdpInsExpDate.ClientID %>").get_dateInput().set_value("");
                document.getElementById("<%= chkInsAuth.ClientID %>").checked = true;
                document.getElementById("<%= chkInsReff.ClientID %>").checked = false;
                $find("<%= rtbInsCarrPhone.ClientID %>").set_value("");
                $find("<%= rtbInsStatusPhone.ClientID %>").set_value("");
                $find("<%= rtbInsAuthorization.ClientID %>").set_value("");
                $find("<%= rcbInsRel.ClientID %>").set_text("");
                $find("<%= rtbInsInsFirstName.ClientID %>").set_value("");
                $find("<%= rtbInsLastName.ClientID %>").set_value("");
                $find("<%= rtbInsssn.ClientID %>").set_value("");
                $find("<%= rcbInsGender.ClientID %>").set_value("");
                $find("<%= rcbInsGender.ClientID %>").set_text("");
                $find("<%= rtbInsAdd1.ClientID %>").set_value("");
                $find("<%= rtbInsAdd2.ClientID %>").set_value("");
                $find("<%= rdpInsertPrimaryDOB.ClientID %>").get_dateInput().set_value("");
                $find("<%= rtbInsPrimCity.ClientID %>").set_value("");
                $find("<%= rcbInsPrimState.ClientID %>").set_text("");
                $find("<%= rtbInsZipIns.ClientID %>").set_value("");
                $find("<%= rtbEmptyNotes.ClientID %>").set_value("");
                if ($find("<%= rauIInsFrontImage.ClientID %>").getUploadedFiles().length > 0) {
                    $find("<%= rauIInsFrontImage.ClientID %>").deleteFileInputAt(0);
                }

                if ($find("<%= rauIInsBackImage.ClientID %>").getUploadedFiles().length > 0) {
                    $find("<%= rauIInsBackImage.ClientID %>").deleteFileInputAt(0);
                }

            }

            //===============================When Search Insurance Info Begin====================================================

            function imgSearchInsurance_OnClientClick(sender) {
                document.getElementById("<%= ucInsuranceCarrier.ClientID %>" + "_hfStuGrpID").value = document.getElementById("<%= hfSelectedGrpID.ClientID %>").value;
                modeType = "Insert";
                ucSelectCarrier();
                $find("<%= ucInsuranceCarrier.ClientID %>" + "_rwSearchInsuranceResult").set_height(200 + "px");
                $find("<%= ucInsuranceCarrier.ClientID %>" + "_rwSearchInsuranceResult").set_width(800 + "px");
                return false;
            }

            function ucSelectedCarrInfoDetails(carrierName, carrierAddress1, carrierAddress2, carrierCity, careerState, carrierZip, ins_car_id, pm_ins_car_id, amd_ext_car_look_id, AMDFlag) {

                $telerik.findElement(document, "hfInsCarID").value = ins_car_id;
                $telerik.findElement(document, "hfPMInsCarID").value = pm_ins_car_id;
                $telerik.findElement(document, "hfAmdExtLookupID").value = amd_ext_car_look_id;
                $telerik.findControl(document, "rtbInsInsuranceInsert").set_value(carrierName);
                $telerik.findControl(document, "rtbInsExtCarID").set_value(amd_ext_car_look_id);

                if (carrierAddress1 == "&nbsp;") {
                    $telerik.findControl(document, "rtbInsAddress1Insert").set_value("");
                }
                else {
                    $telerik.findControl(document, "rtbInsAddress1Insert").set_value(carrierAddress1);
                }


                if (carrierCity == "&nbsp;") {
                    $telerik.findControl(document, "rtbInsCityInsert").set_value("");
                }
                else {
                    $telerik.findControl(document, "rtbInsCityInsert").set_value(carrierCity);
                }


                if (carrierZip == "&nbsp;") {
                    $telerik.findControl(document, "rtbInsZipInsert").set_value("");
                }
                else {
                    $telerik.findControl(document, "rtbInsZipInsert").set_value(carrierZip);
                }



                if (carrierAddress2 == "&nbsp;") {
                    $telerik.findControl(document, "rtbInsAddress2Insert").set_value("");
                }
                else {
                    $telerik.findControl(document, "rtbInsAddress2Insert").set_value(carrierAddress2);
                }


                if (careerState.trim() == "" || careerState == "&nbsp;") {                  
                    $telerik.findControl(document, "rcbInsStateInsert").set_text("");

                }
                else {                  
                    $telerik.findControl(document, "rcbInsStateInsert").set_text(careerState);
                }

                $telerik.findControl(document, "rtbInsInsuranceInsert").disable();

                if (pm_ins_car_id != null) {

                    ValidatorEnable($telerik.findElement(document, "rfvInsCity"), false);
                    ValidatorEnable($telerik.findElement(document, "rfvInsState"), false);
                    ValidatorEnable($telerik.findElement(document, "rfvInsZip"), false);
                    ValidatorEnable($telerik.findElement(document, "rfvEditCarAddress1"), false);

                    $telerik.findElement(document, "lblReqInsCity").innerHTML = "";
                    $telerik.findElement(document, "lblInsCarState").innerHTML = "";
                    $telerik.findElement(document, "lblReqInsZip").innerHTML = "";
                    $telerik.findElement(document, "lblEditCarAddress1").innerHTML = "";
                    $telerik.findControl(document, "rtbInsAddress1Insert").disable();
                    $telerik.findControl(document, "rtbInsAddress2Insert").disable();
                    $telerik.findControl(document, "rtbInsCityInsert").disable();
                    $telerik.findControl(document, "rtbInsZipInsert").disable();                  
                    $telerik.findControl(document, "rcbInsStateInsert").disable();
                    $telerik.findControl(document, "rtbInsExtCarID").disable();

                }

                else if (ins_car_id != null || amd_ext_car_look_id != null) {
                    ValidatorEnable($telerik.findElement(document, "rfvInsCity"), true);
                    ValidatorEnable($telerik.findElement(document, "rfvInsState"), true);
                    ValidatorEnable($telerik.findElement(document, "rfvInsZip"), true);
                    ValidatorEnable($telerik.findElement(document, "rfvEditCarAddress1"), true);
                    ValidatorEnable($telerik.findElement(document, "rfvInsurancecarrier"), true);

                    $telerik.findElement(document, "lblEditCarAddress1").innerHTML = "*";
                    $telerik.findElement(document, "lblReqInsCity").innerHTML = "*";
                    $telerik.findElement(document, "lblInsCarState").innerHTML = "*";
                    $telerik.findElement(document, "lblReqInsZip").innerHTML = "*";

                    $telerik.findControl(document, "rtbInsAddress1Insert").disable();
                    $telerik.findControl(document, "rtbInsAddress2Insert").disable();
                    $telerik.findControl(document, "rtbInsCityInsert").disable();                  
                    $telerik.findControl(document, "rcbInsStateInsert").disable();
                    $telerik.findControl(document, "rtbInsZipInsert").disable();
                    $telerik.findControl(document, "rtbInsExtCarID").disable();
                }
            }

            function ucNotFindCarrier() {

                $telerik.findElement(document, "hfInsCarID").value = "";
                $telerik.findElement(document, "hfAmdExtLookupID").value = "";
                $telerik.findElement(document, "hfPMInsCarID").value = "";

                $find("<%= rtbInsExtCarID.ClientID %>").set_value("");
                $find("<%= rtbInsInsuranceInsert.ClientID %>").set_value("");
                $find("<%= rtbInsAddress1Insert.ClientID %>").set_value("");
                $find("<%= rtbInsAddress2Insert.ClientID %>").set_value("");
                $find("<%= rtbInsCityInsert.ClientID %>").set_value("");            
                $find("<%= rcbInsStateInsert.ClientID %>").set_text("");
                $find("<%= rtbInsZipInsert.ClientID %>").set_value("");

                var rfvInsCity = $telerik.findElement(document, "rfvInsCity");
                ValidatorEnable(rfvInsCity, true);
                var rfvInsState = $telerik.findElement(document, "rfvInsState");
                ValidatorEnable(rfvInsState, true);
                var rfvInsZip = $telerik.findElement(document, "rfvInsZip");
                ValidatorEnable(rfvInsZip, true);

                var rfvInsurancecarrier = $telerik.findElement(document, "rfvInsurancecarrier");
                ValidatorEnable(rfvInsurancecarrier, true);

                var rfvAddress1 = $telerik.findElement(document, "rfvEditCarAddress1");
                ValidatorEnable(rfvAddress1, true);

                $telerik.findElement(document, "lblEditCarAddress1").innerHTML = "*";
                $telerik.findElement(document, "lblReqInsCity").innerHTML = "*";
                $telerik.findElement(document, "lblInsCarState").innerHTML = "*";
                $telerik.findElement(document, "lblReqInsZip").innerHTML = "*";


                $find("<%= rtbInsInsuranceInsert.ClientID %>").enable();
                $find("<%= rtbInsAddress1Insert.ClientID %>").enable();
                $find("<%= rtbInsAddress2Insert.ClientID %>").enable();
                $find("<%= rtbInsCityInsert.ClientID %>").enable();         
                $find("<%= rcbInsStateInsert.ClientID %>").enable();
                $find("<%= rtbInsZipInsert.ClientID %>").enable();
                return false;
            }
            //===============================When Search Insurance Info End===========================


            //===============================Stu rel to Ins to get details for Self while Insert Begin===========================

            function rcbInsRel_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() == "SELF") {
                    wsPMSystem.GetSubscriberDetails(document.getElementById("<%= hfStudentid.ClientID %>").value, getInsertStuRelSuccess, getInsertStuRelFailure);
                }
                else {

                    $find("<%= rtbInsInsFirstName.ClientID %>").set_value("");
                    $find("<%= rtbInsLastName.ClientID %>").set_value("");
                    $find("<%= rtbInsssn.ClientID %>").set_value("");
                    $find("<%= rcbInsGender.ClientID %>").set_value("");
                    $find("<%= rcbInsGender.ClientID %>").set_text("");
                    $find("<%= rtbInsAdd1.ClientID %>").set_value("");
                    $find("<%= rtbInsAdd2.ClientID %>").set_value("");
                    $find("<%= rtbInsPrimCity.ClientID %>").set_value("");
                    $find("<%= rcbInsPrimState.ClientID %>").set_text("");
                    $find("<%= rtbInsZipIns.ClientID %>").set_value("");
                    $find("<%= rdpInsertPrimaryDOB.ClientID %>").get_dateInput().set_value("");
                    $find("<%= rtbInsInsFirstName.ClientID %>").enable();
                    $find("<%= rtbInsLastName.ClientID %>").enable();
                    $find("<%= rtbInsAdd1.ClientID %>").enable();
                    $find("<%= rtbInsssn.ClientID %>").enable();
                    $find("<%= rcbInsGender.ClientID %>").enable();
                    $find("<%= rtbInsAdd2.ClientID %>").enable();
                    $find("<%= rtbInsPrimCity.ClientID %>").enable();
                    $find("<%= rcbInsPrimState.ClientID %>").enable();
                    $find("<%= rtbInsZipIns.ClientID %>").enable();
                    $find("<%= rdpInsertPrimaryDOB.ClientID %>").set_enabled(true);
                    $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                }

            }

            function getInsertStuRelSuccess(dataValues) {
                SubscriberDetails = dataValues;
                if (SubscriberDetails[0].ErrMsg == "SUCCESS") {

                    $find("<%= rtbInsInsFirstName.ClientID %>").set_value(SubscriberDetails[0].first_name);
                    $find("<%= rtbInsLastName.ClientID %>").set_value(SubscriberDetails[0].last_name);
                    $find("<%= rdpInsertPrimaryDOB.ClientID %>").get_dateInput().set_value(SubscriberDetails[0].birth_date);
                    $find("<%= rtbInsssn.ClientID %>").set_value(SubscriberDetails[0].fid_ssn);

                    if (SubscriberDetails[0].gender == "M") {
                        $find("<%= rcbInsGender.ClientID %>").set_text("Male");
                        $find("<%= rcbInsGender.ClientID %>").set_value("M");

                    }
                    else if (SubscriberDetails[0].gender == "F") {
                        $find("<%= rcbInsGender.ClientID %>").set_text("Female");
                        $find("<%= rcbInsGender.ClientID %>").set_value("F");

                    }
                    else {
                        $find("<%= rcbInsGender.ClientID %>").set_text("");
                        $find("<%= rcbInsGender.ClientID %>").set_value("");
                    }


                    $find("<%= rtbInsAdd1.ClientID %>").set_value(SubscriberDetails[0].address_1);
                    $find("<%= rtbInsAdd2.ClientID %>").set_value(SubscriberDetails[0].address_2);
                    $find("<%= rtbInsPrimCity.ClientID %>").set_value(SubscriberDetails[0].city);
                    $find("<%= rcbInsPrimState.ClientID %>").set_text(SubscriberDetails[0].state);
                    $find("<%= rtbInsZipIns.ClientID %>").set_value(SubscriberDetails[0].zip);
                    $find("<%= rtbInsLastName.ClientID %>").disable();
                    $find("<%= rtbInsInsFirstName.ClientID %>").disable();
                    $find("<%= rtbInsAdd1.ClientID %>").disable();
                    $find("<%= rtbInsssn.ClientID %>").disable();
                    if (SubscriberDetails[0].gender != undefined) {
                        $find("<%= rcbInsGender.ClientID %>").disable();
                    }
                    $find("<%= rtbInsAdd1.ClientID %>").disable();
                    $find("<%= rtbInsAdd2.ClientID %>").disable();
                    $find("<%= rtbInsPrimCity.ClientID %>").disable();
                    $find("<%= rcbInsPrimState.ClientID %>").disable();
                    $find("<%= rtbInsZipIns.ClientID %>").disable();
                    $find("<%= rdpInsertPrimaryDOB.ClientID %>").set_enabled(false);
                }
            }


            function getInsertStuRelFailure(dataValues) {
                alert(dataValues);
            }
            //===============================Stu rel to Ins to get details for Self while Insert End===========================

            //===============================Stu rel to Ins to get details for Self while Update Begin===========================

            function rcbEditRel_OnClientSelectedIndexChanged(sender, args) {               
                if (sender.get_value() == "SELF") {
                    wsPMSystem.GetSubscriberDetails(document.getElementById("<%= hfStudentid.ClientID %>").value, getEditSuccess, getEditFailure);
                }
                //Added by Sruthi V on 12-Jul-2019 
                else if (document.getElementById("<%= hfAddInsurance.ClientID %>").value == "No") {
                    $find("<%= rcbEditRel.ClientID %>").disable();
                    $find("<%= rtbEditInsFirstName.ClientID %>").disable();
                    $find("<%= rtbEditLastName.ClientID %>").disable();
                    $find("<%= rtbEditssn.ClientID %>").disable();
                    $find("<%= rcbEditGender.ClientID %>").disable();
                    $find("<%= rdpEditPrimaryDOB.ClientID %>").set_enabled(false);
                    $find("<%= rtbEditAdd1.ClientID %>").disable();
                    $find("<%= rtbEditAdd2.ClientID %>").disable();
                    $find("<%= rtbEditPrimCity.ClientID %>").disable();                  
                    $find("<%= rcbEditPrimState.ClientID %>").disable();
                    $find("<%= rtbEditZip.ClientID %>").disable();
                }
                else {

                    $find("<%= rtbEditInsFirstName.ClientID %>").set_value("");
                    $find("<%= rtbEditLastName.ClientID %>").set_value("");
                    $find("<%= rdpEditPrimaryDOB.ClientID %>").get_dateInput().set_value("");
                    $find("<%= rcbEditGender.ClientID %>").set_text("");
                    $find("<%= rcbEditGender.ClientID %>").set_value("");
                    $find("<%= rtbEditssn.ClientID %>").set_value("");
                    $find("<%= rtbEditAdd1.ClientID %>").set_value("");
                    $find("<%= rtbEditAdd2.ClientID %>").set_value("");
                    $find("<%= rtbEditPrimCity.ClientID %>").set_value("");                   
                    $find("<%= rcbEditPrimState.ClientID %>").set_text("");
                    $find("<%= rtbEditZip.ClientID %>").set_value("");
                    $find("<%= rtbEditInsFirstName.ClientID %>").enable();
                    $find("<%= rtbEditLastName.ClientID %>").enable();
                    $find("<%= rtbEditssn.ClientID %>").enable();
                    $find("<%= rcbEditGender.ClientID %>").enable();
                    $find("<%= rtbEditAdd1.ClientID %>").enable();
                    $find("<%= rtbEditAdd2.ClientID %>").enable();
                    $find("<%= rtbEditPrimCity.ClientID %>").enable();                   
                    $find("<%= rcbEditPrimState.ClientID %>").enable();
                    $find("<%= rtbEditZip.ClientID %>").enable();
                    $find("<%= rdpEditPrimaryDOB.ClientID %>").set_enabled(true);
                }               
            }

            function getEditSuccess(dataValues) {
                EditSubscriber = dataValues;

                if (EditSubscriber[0].ErrMsg == "SUCCESS") {
                    $find("<%= rtbEditInsFirstName.ClientID %>").set_value(EditSubscriber[0].first_name);
                    $find("<%= rtbEditLastName.ClientID %>").set_value(EditSubscriber[0].last_name);
                    $find("<%= rdpEditPrimaryDOB.ClientID %>").get_dateInput().set_value(EditSubscriber[0].birth_date);
                    $find("<%= rtbEditssn.ClientID %>").set_value(EditSubscriber[0].fid_ssn);

                    if (EditSubscriber[0].gender == "M") {
                        $find("<%= rcbEditGender.ClientID %>").set_text("Male");
                        $find("<%= rcbEditGender.ClientID %>").set_value(EditSubscriber[0].gender);

                    }
                    else if (EditSubscriber[0].gender == "F") {
                        $find("<%= rcbEditGender.ClientID %>").set_text("Female");
                        $find("<%= rcbEditGender.ClientID %>").set_value(EditSubscriber[0].gender);

                    }
                    else {
                        $find("<%= rcbEditGender.ClientID %>").set_text("");
                        $find("<%= rcbEditGender.ClientID %>").set_value("");

                    }
                    $find("<%= rtbEditAdd1.ClientID %>").set_value(EditSubscriber[0].address_1);
                    $find("<%= rtbEditAdd2.ClientID %>").set_value(EditSubscriber[0].address_2);
                    $find("<%= rtbEditPrimCity.ClientID %>").set_value(EditSubscriber[0].city);                    
                    $find("<%= rcbEditPrimState.ClientID %>").set_text(EditSubscriber[0].state);
                    $find("<%= rtbEditZip.ClientID %>").set_value(EditSubscriber[0].zip);
                    $find("<%= rtbEditInsFirstName.ClientID %>").disable();
                    $find("<%= rtbEditLastName.ClientID %>").disable();
                    if (EditSubscriber[0].gender != undefined) {
                        $find("<%= rcbEditGender.ClientID %>").disable();
                    }
                    $find("<%= rtbEditssn.ClientID %>").disable();
                    $find("<%= rtbEditAdd1.ClientID %>").disable();
                    $find("<%= rtbEditAdd2.ClientID %>").disable();
                    $find("<%= rtbEditPrimCity.ClientID %>").disable();                   
                    $find("<%= rcbEditPrimState.ClientID %>").disable();
                    $find("<%= rtbEditZip.ClientID %>").disable();
                    $find("<%= rdpEditPrimaryDOB.ClientID %>").set_enabled(false);
                    $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                }
                else {
                    $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                    alert(EditSubscriber[0].ErrMsg);
                }                
            }

            function getEditFailure(dataValues) {
                $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                alert(dataValues);
            }
            //===============================Stu rel to Ins to get details for Self while Update Begin===========================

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

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                    args.set_cancel(true);
                }
            }

            //----------------------------------- Insurance Upload -----------------------------------
            var insFrntFileBase = "";
            var insFrntFilename = "";
            var insBackFileBase = "";
            var insBackFilename = "";
            var insIFrntFileBase = "";
            var insIFrntFilename = "";
            var insIBackFileBase = "";
            var insIBackFilename = "";

            function ChkKeyStroke(e) {

                e = e || window.event; // to work in all browsers
                //  Assigning the keycode.
                var keycode = e.keyCode;

                //  When press the enter key or Backspace key 
                if (keycode == 13 || keycode == 8) {

                    // Check for the chrome browser
                    if (navigator.userAgent.indexOf("Chrome") != -1) {
                        window.event.preventDefault();
                    } else {
                        // other browsers                                     
                        return false;
                    }
                }
            }

            //---------------------------------------------- Edit Mode Start------------------------------------------
            function imgbtnFrontCancel_OnClientClick(sender) {
                document.getElementById(sender.id.replace("imgbtnFrontCancel", "tdFrontAsync")).style.display = "";
                document.getElementById(sender.id.replace("imgbtnFrontCancel", "tdImgFront")).style.display = "none";
                $find(sender.id.replace("imgbtnFrontCancel", "rtbInsFrontDesc")).set_value("");
                document.getElementById(sender.id.replace("imgbtnFrontCancel", "hfFrontFileName")).value = "";
                document.getElementById(sender.id.replace("imgbtnFrontCancel", "hfFrontAttID")).value = "";
                return false;
            }

            function imgbtnBackCancel_OnClientClick(sender) {

                document.getElementById(sender.id.replace("imgbtnBackCancel", "tdBackAsync")).style.display = "";
                document.getElementById(sender.id.replace("imgbtnBackCancel", "tdImgBack")).style.display = "none";
                $find(sender.id.replace("imgbtnBackCancel", "rtbInsBackDesc")).set_value("");
                document.getElementById(sender.id.replace("imgbtnBackCancel", "hfBackFileName")).value = "";
                document.getElementById(sender.id.replace("imgbtnBackCancel", "hfBackAttID")).value = "";
                return false;
            }

            function InsFrontValidationFailed(sender, args) {
                alert("Unknown File format or File size > 4MB");
            }

            function InsFrontFileUploaded(sender, args) {

                if (navigator.userAgent.indexOf("MSIE 9.0") < 0) {
                    var FR = new FileReader();
                    FR.onload = function (e) {
                        insFrntFileBase = e.target.result;
                        insFrntFilename = $find("<%= rauInsFrontImage.ClientID %>")._uploadedFiles[0].fileInfo.FileName;
                    };
                    FR.readAsDataURL(args.get_row().getElementsByTagName("input")[0].files[0]);
                }
            }

            function rauInsFrontImage_OnClientFileUploadRemoved(sender, args) {               
                insFrntFileBase = "";
                insFrntFilename = "";
            }

            function InsBackValidationFailed(sender, args) {
                alert("Unknown File format or File size > 4MB");
            }

            function InsBackFileUploaded(sender, args) {

                if (navigator.userAgent.indexOf("MSIE 9.0") < 0) {
                    var FR = new FileReader();
                    FR.onload = function (e) {
                        insBackFileBase = e.target.result;
                        insBackFilename = $find("<%= rauInsBackImage.ClientID %>")._uploadedFiles[0].fileInfo.FileName;
                    };
                    FR.readAsDataURL(args.get_row().getElementsByTagName("input")[0].files[0]);
                }
            }

            function rauInsBackImage_OnClientFileUploadRemoved(sender, args) {
                insBackFileBase = "";
                insBackFilename = "";
            }

            function lnkDeleteFront_OnClientClick(sender) {

                if (confirm("Are you sure you want to delete ID Front?")) {
                    DeleteInsAttachment("INS_FRONT");
                }
                return false;
            }

            function lnkDeleteBack_OnClientClick(sender) {

                if (confirm("Are you sure you want to delete ID Back?")) {
                    DeleteInsAttachment("INS_BACK");
                }
                return false;
            }

            function DeleteInsAttachment(attType) {

                $find("<%= ralpInsuranceClient.ClientID %>").show("<%= tblInsuranceClient.ClientID %>");
                wsBackStage.DeleteInsuranceAttachment($find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("stu_ins_info_id"), attType,
                function DeleteAttachmentSuccess(result) {
                    if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    else {
                        bindStuInsInfo();
                    }
                }, function DeleteAttachmentFailure(result) {
                    alert(result.get_message());
                });
            }

            //---------------------------------------------- Edit Mode End------------------------------------------
            //---------------------------------------------- Insert Mode Start------------------------------------------
            function imgbtnIFrontCancel_OnClientClick(sender) {         
                document.getElementById(sender.id.replace("imgbtnIFrontCancel", "tdIFrontAsync")).style.display = "";
                document.getElementById(sender.id.replace("imgbtnIFrontCancel", "tdIImgFront")).style.display = "none";
                $find(sender.id.replace("imgbtnIFrontCancel", "rtbIInsFrontDesc")).set_value("");
                document.getElementById(sender.id.replace("imgbtnIFrontCancel", "hfIFrontFileName")).value = "";
                document.getElementById(sender.id.replace("imgbtnIFrontCancel", "hfIFrontAttID")).value = "";
                return false;
            }

            function imgbtnIBackCancel_OnClientClick(sender) {               
                document.getElementById(sender.id.replace("imgbtnIBackCancel", "tdIBackAsync")).style.display = "";
                document.getElementById(sender.id.replace("imgbtnIBackCancel", "tdIImgBack")).style.display = "none";
                $find(sender.id.replace("imgbtnIBackCancel", "rtbIInsBackDesc")).set_value("");
                document.getElementById(sender.id.replace("imgbtnIBackCancel", "hfIBackFileName")).value = "";
                document.getElementById(sender.id.replace("imgbtnIBackCancel", "hfIBackAttID")).value = "";
                return false;
            }

            function InsIFrontValidationFailed(sender, args) {
                alert("Unknown File format or File size > 4MB");
            }

            function InsIFrontFileUploaded(sender, args) {

                if (navigator.userAgent.indexOf("MSIE 9.0") < 0) {
                    var FR = new FileReader();
                    FR.onload = function (e) {
                        insIFrntFileBase = e.target.result;
                        insIFrntFilename = $find("<%= rauIInsFrontImage.ClientID %>")._uploadedFiles[0].fileInfo.FileName;
                    };
                    FR.readAsDataURL(args.get_row().getElementsByTagName("input")[0].files[0]);
                }
            }

            function rauIInsFrontImage_OnClientFileUploadRemoved(sender, args) {

                insIFrntFileBase = "";
                insIFrntFilename = "";
            }

            function InsIBackValidationFailed(sender, args) {

                alert("Unknown File format or File size > 4MB");
            }


            function InsIBackFileUploaded(sender, args) {

                if (navigator.userAgent.indexOf("MSIE 9.0") < 0) {
                    var FR = new FileReader();
                    FR.onload = function (e) {
                        insIBackFileBase = e.target.result;
                        insIBackFilename = $find("<%= rauIInsBackImage.ClientID %>")._uploadedFiles[0].fileInfo.FileName;
                    };
                    FR.readAsDataURL(args.get_row().getElementsByTagName("input")[0].files[0]);
                }
            }

            function rauIInsBackImage_OnClientFileUploadRemoved(sender, args) {

                insIBackFileBase = "";
                insIBackFilename = "";
            }
            //---------------------------------------------- Insert Mode End------------------------------------------
            //----------------------------------------------- Doc Scan Process-----------------------------------------
            function ShowFrontImage_OnClientClick() {
                showImage('Front');
                return false;
            }

            function ShowBackImage_OnClientClick() {
                showImage('Back');
                return false;
            }

            function showImage(ImgType) {

                HTMLstring = '<HTML>\n';
                HTMLstring += '<HEAD>\n';
                HTMLstring += '<TITLE>New Document</TITLE>\n';
                HTMLstring += "<SCRIPT type='text/javascript' src='../Styles/Zoom.js'>\n";
                HTMLstring += "<\/SCRIPT>\n";
                HTMLstring += '</HEAD>\n';
                HTMLstring += '<BODY>\n';
                HTMLstring += '<TABLE>';
                HTMLstring += '<TR>';
                HTMLstring += '<TD >';
                HTMLstring += '<LABEL >Zoom In</LABEL>';
                HTMLstring += '</TD>';
                HTMLstring += '<TD >';
                HTMLstring += "<img ID='ZoomIn', src='../Picture/zoomInUp.png', onclick='ZoomImages(this)',width='100px',height='100px'/>\n";
                HTMLstring += '</TD>';
                HTMLstring += '<TD >';
                HTMLstring += '</TD>';
                HTMLstring += '<TD >';
                HTMLstring += '<LABEL>Zoom Out</LABEL>';
                HTMLstring += '</TD>';
                HTMLstring += '<TD >';
                HTMLstring += "<img ID='ZoomOut', src='../Picture/zoomOutUp.png', onclick='ZoomOutImages(this)',width='100px',height='100px'/>\n";
                HTMLstring += '</TD>';
                HTMLstring += '</TR>';
                HTMLstring += '</TABLE>';
                HTMLstring += '<STYLE>img { width:100%; height:90%; overflow:auto; zoom:normal;} </STYLE>';
                if (ImgType == "Front") {
                    HTMLstring += "<img ID='imgOriginal', src='" + document.getElementById("<%= hfFrontFileBase64.ClientID %>").value + "'/>\n";
                }
                else {
                    HTMLstring += "<img  ID='imgOriginal', src='" + document.getElementById("<%= hfBackFileBase64.ClientID %>").value + "'/>\n";
                }
                HTMLstring += '</BODY>\n';
                HTMLstring += '</HTML>';
                newwindow = window.open("", "", "width=600,height=400,resizable=yes,scrollbars=yes");
                newdocument = newwindow.document;
                newdocument.write(HTMLstring);
                newdocument.close();
            }

            function CheckBox_OnKeyDown(sender, args) {
                return !((args.keyCode == 10) || (args.keyCode == 13) || (args.keyCode == 8));
            }

            function rgInsurance_OnRowSelecting(sender, args) {
                if (modeType == "Insert") {
                    args.set_cancel(true);
                    return false;
                }

            }
            function ibFlipIcon_Click(sender) {
                if (confirm("Are you sure you want to flip the Images ?")) {
                    $find("<%= ralpInsuranceClient.ClientID %>").show("<%= tblInsuranceClient.ClientID %>");

                    wsBackStage.updateFlippedImages(document.getElementById("<%= hfNextDocID.ClientID %>").value,
                    function updateFlippedImagesSuccess(result) {

                        if (result.split("|")[0] == "SUCCESS") {
                            var FrontImg = document.getElementById("<%= hfFrontFileBase64.ClientID %>").value;
                            var BackImg = document.getElementById("<%= hfBackFileBase64.ClientID %>").value
                            document.getElementById("<%= hfFrontFileBase64.ClientID %>").value = BackImg;
                            document.getElementById("<%= hfBackFileBase64.ClientID %>").value = FrontImg;

                            document.getElementById("<%= rbiFrontImage.ClientID %>").src = document.getElementById("<%= hfFrontFileBase64.ClientID %>").value;
                            document.getElementById("<%= rbiBackImage.ClientID %>").src = document.getElementById("<%= hfBackFileBase64.ClientID %>").value;
                            $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                            return false;
                        }
                        else {
                            alert(result.split("|")[1]);
                            $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                            return false;
                        }
                    },
                    function updateFlippedImagesFailure(result) {
                        alert(result.get_message());
                        $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                        return false;
                    });
                }
                $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsuranceClient.ClientID %>");
                return false;
            }


            //----------------------------Added By Balkis on 04-20-2018 - Begin ----------------------------------------//
            function rcbADSSelfPayReason_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.get_highlightedItem().select();
                    }
                }
            }

            function rcbADSSelfPayReason_OnClientItemsRequested(sender, args) {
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
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                            }
                            sender.get_items().clear();
                            sender.hideDropDown();
                        }
                    }
                }
            }

            function cvADSSelfPayReason_ClientValidationFunction(sender, args) {
                if ($find("<%= rcbADSSelfPayReason.ClientID %>").get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

            function rcbADSSelfPayReason_OnClientSelectedIndexChanging(sender, args) {              
                if (args.get_item() != null) {
                    if (confirm("Do you want to change the self pay reason for Athletic to '" + args.get_item().get_text() + "'?")) {
                        args.set_cancel(false);
                    }
                    else {
                        args.set_cancel(true);
                    }
                }
            }
            function rcbADSSelfPayReason_OnClientSelectedIndexChanged(sender, args) {  
                if (Page_ClientValidate('vgADSSelfPayReason'))
                    wsBackStage.updStuBillPayOption(document.getElementById("<%= hfStudentid.ClientID %>").value, "ADS", "SELFPAY", sender.get_value(), updStuBillPayOptionSuccess, updStuBillPayOptionFailure);
            }

            function rcbADSSelfPayReason_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "")
                    Page_ClientValidate('vgADSSelfPayReason')
            }

            function cvPMSelfPayReason_ClientValidationFunction(sender, args) {                
                if ($find("<%= rcbPMSelfPayReason.ClientID %>").get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

            function rcbPMSelfPayReason_OnClientSelectedIndexChanging(sender, args) {                
                if (args.get_item() != null) {
                    if (confirm("Do you want to change the self pay reason for Health to '" + args.get_item().get_text() + "'?")) {
                        args.set_cancel(false);
                    }
                    else {
                        args.set_cancel(true);
                    }
                }
            }

            function rcbPMSelfPayReason_OnClientSelectedIndexChanged(sender, args) {                
                if (Page_ClientValidate('vgPMSelfPayReason'))
                    wsBackStage.updStuBillPayOption(document.getElementById("<%= hfStudentid.ClientID %>").value, "PM", "SELFPAY", sender.get_value(), updStuBillPayOptionSuccess, updStuBillPayOptionFailure);
            }

            function rcbPMSelfPayReason_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "")
                    Page_ClientValidate('vgPMSelfPayReason')
            }

            function cvCounselSelfPayRea_ClientValidationFunction(sender, args) {
                if ($find("<%= rcbCounselSelfPayRea.ClientID %>").get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

            function rcbCounselSelfPayRea_OnClientSelectedIndexChanging(sender, args) {
                if (args.get_item() != null) {
                    if (confirm("Do you want to change the self pay reason for Counseling to '" + args.get_item().get_text() + "'?")) {
                        args.set_cancel(false);
                    }
                    else {
                        args.set_cancel(true);
                    }
                }
            }

            function rcbCounselSelfPayRea_OnClientSelectedIndexChanged(sender, args) {
                if (Page_ClientValidate('vgCounselSelfPayRea'))
                    wsBackStage.updStuBillPayOption(document.getElementById("<%= hfStudentid.ClientID %>").value, "COUNSEL", "SELFPAY", sender.get_value(), updStuBillPayOptionSuccess, updStuBillPayOptionFailure);
            }

            function rcbCounselSelfPayRea_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "")
                    Page_ClientValidate('vgCounselSelfPayRea')
            }
             //----------------------------Added By Balkis on 04-20-2018 - End ----------------------------------------//
            //Added By Sruthi on 12-Jul-2019 - Begin 
            function imgInsInfoRespHist_OnClientClick(sender) {               
                if ($find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems().length == 0)
                    return false;
                BindInsInfoVOIHistory();
                return false;
            }
            function BindInsInfoVOIHistory() {           
                var rgInsInfoVOIHistory = $find("<%= rgInsInfoVOIHistory.ClientID %>").get_masterTableView();
                $find("<%= ralpInsuranceClient.ClientID %>").show("<%= tblInsInfoVOIHistory.ClientID %>");
                wsPMSystem.GetVOIHistory($find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("stu_ins_info_id"), rgInsInfoVOIHistory.get_currentPageIndex(), GetInsInfoVOIHistorySuccess, GetInsInfoVOIHistoryFailure);
            }
            function GetInsInfoVOIHistorySuccess(InsInfoVOIHistoryList) {              
                var rgInsInfoVOIHistory = $find("<%= rgInsInfoVOIHistory.ClientID %>").get_masterTableView();
                if (InsInfoVOIHistoryList.length > 0) {
                    if (InsInfoVOIHistoryList[0].ErrMsg == "SUCCESS") {
                        rgInsInfoVOIHistory.set_virtualItemCount(InsInfoVOIHistoryList[0].RowCount);
                        rgInsInfoVOIHistory.set_dataSource(InsInfoVOIHistoryList);
                        rgInsInfoVOIHistory.dataBind();
                        rgInsInfoVOIHistory.selectItem(rgInsInfoVOIHistory.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(InsInfoVOIHistoryList[0].ErrMsg.split("|")[1]);
                    }
                }
                else {
                    EmptyInsInfoVOIHistoryGrid();
                    EmptyInsInfoEDIRejReaHistoryGrid();
                }
                $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsInfoVOIHistory.ClientID %>");
            }

            function GetInsInfoVOIHistoryFailure(result) {                
                $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsInfoVOIHistory.ClientID %>");
                alert(result.get_message());
            }
            function EmptyInsInfoVOIHistoryGrid() {
                $find("<%=rgInsInfoVOIHistory.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%=rgInsInfoVOIHistory.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%=rgInsInfoVOIHistory.ClientID %>").get_masterTableView().dataBind();
                return false;
            }

            function rgInsInfoVOIHistory_OnRowDataBound(sender, args) {
                var imgInsInfoEDIReport = args.get_item().findElement("imgInsInfoEDIReport");
                imgInsInfoEDIReport.setAttribute("rgInsInfoVOIHistoryRowIndex", args.get_item().get_itemIndexHierarchical());

                if (args.get_item().get_dataItem().requestType == "EDI" || args.get_item().get_dataItem().requestType == "EDI_REALTIME")
                    imgInsInfoEDIReport.style.display = "";
                else
                    imgInsInfoEDIReport.style.display = "none";
            }
            function rgInsInfoVOIHistory_OnCommand(sender, args) {
                BindInsInfoVOIHistory();
                args.set_cancel(true);
            }
            function rgInsInfoVOIHistory_OnRowSelected(sender, args) {
                $find("<%= ralpInsuranceClient.ClientID %>").show("<%= tblInsInfoVOIHistory.ClientID %>");
                wsPMSystem.BindEDIRejReasons(args.getDataKeyValue("EDIVOIWorkQueID"), args.getDataKeyValue("EDI270OutDetID"), BindInsInfoEDIRejReaHistorySuccess, BindInsInfoEDIRejReasonsFailure);
                return false;
            }
            function BindInsInfoEDIRejReaHistorySuccess(InsInfoEDIRejReaHistoryList) {
                var rgInsInfoEDIRejReaHistory = $find("<%= rgInsInfoEDIRejReaHistory.ClientID %>").get_masterTableView();
                if (InsInfoEDIRejReaHistoryList.length > 0) {
                    if (InsInfoEDIRejReaHistoryList[0].ErrMsg == "SUCCESS") {
                        rgInsInfoEDIRejReaHistory.set_dataSource(InsInfoEDIRejReaHistoryList);
                        rgInsInfoEDIRejReaHistory.dataBind();
                        $find("<%= rwInsInfoVOIHistory.ClientID  %>").show();
                    }
                    else {
                        alert(InsInfoEDIRejReaHistoryList[0].ErrMsg);
                    }
                }
                else {
                    EmptyInsInfoEDIRejReaHistoryGrid();
                }
                $find("<%= ralpInsuranceClient.ClientID %>").hide("<%= tblInsInfoVOIHistory.ClientID %>");
            }
            function BindInsInfoEDIRejReasonsFailure(result) {
                alert(result.get_message());
            }
            function EmptyInsInfoEDIRejReaHistoryGrid() {
                $find("<%=rgInsInfoEDIRejReaHistory.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%=rgInsInfoEDIRejReaHistory.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwInsInfoVOIHistory.ClientID  %>").show();
                return false;
            }
            function rgInsInfoVOIHistory_GridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (scrollArea != null) {
                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = 150 + "px";
                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }
            function rgInsInfoEDIRejReasons_GridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (scrollArea != null) {
                    if (250 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = 250 + "px";
                    }
                }
            }
             function imgInsInfoEDIReport_OnClientClick(sender) {
                var rgInsInfoVOIHistory = $find("<%= rgInsInfoVOIHistory.ClientID %>");
                rgInsInfoVOIHistory.get_masterTableView().clearSelectedItems();
                var rgInsInfoVOIHistoryRowIndex = sender.getAttribute("rgInsInfoVOIHistoryRowIndex");
                rgInsInfoVOIHistory.get_masterTableView().get_dataItems()[rgInsInfoVOIHistoryRowIndex].set_selected(true);
                document.getElementById("<%= hfInsInfoHisEDIWorkQueID.ClientID %>").value = rgInsInfoVOIHistory.get_masterTableView().get_dataItems()[rgInsInfoVOIHistoryRowIndex].getDataKeyValue("EDIVOIWorkQueID");
            }

            function rwInsInfoVOIHistory_OnClientShow(sender, args) {
                rgInsInfoVOIHistory_GridCreated($find("<%= rgInsInfoVOIHistory.ClientID %>"), '');
                rgInsInfoEDIRejReasons_GridCreated($find("<%= rgInsInfoEDIRejReaHistory.ClientID %>"), '');
            }
            //Added By Sruthi on 12-Jul-2019 - End 

            function rcbEditPrimState_OnClientDropDownClosed(sender, args) {                
                if (sender.get_value() == "") {
                    sender.clearSelection();
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <table id="tblInsuranceClient" runat="server" width="100%">
        <tr>
            <td>
                <table id="tblDocScanUpload" runat="server" width="98%">
                    <tr>
                        <td>
                            <fieldset>
                                <legend>
                                    <asp:Label ID="lblHdrDocScanUpload" Text="[ Newly Downloaded Image ]" runat="server"></asp:Label>
                                </legend>
                                <table width="100%">
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblStudentInfoHdr" runat="server" Text="Student Info"></asp:Label><br />
                                            <asp:Label ID="lblStudentInfo" runat="server" Text="Student Info" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblFundStuInfoHdr" runat="server" Text="Found Student Info"></asp:Label><br />
                                            <asp:Label ID="lblFundStuInfo" runat="server" Text="Found Student Info" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td align="center" style="width: 135px">
                                            <asp:LinkButton ID="lnkShowFrontImage" runat="server" Text="Front" OnClientClick="return ShowFrontImage_OnClientClick(this);"></asp:LinkButton>
                                            <telerik:RadBinaryImage runat="server" ID="rbiFrontImage" AutoAdjustImageControlSize="false"
                                                Height="80px" Width="120px"></telerik:RadBinaryImage>
                                        </td>
                                        <td align="center" style="height: 35px; width: 25px">
                                            <asp:ImageButton ID="ibFlipIcon" ToolTip="Flip Image" ImageUrl="~/Picture/Flip.png"
                                                Height="20px" Width="20px" OnClientClick="return ibFlipIcon_Click(this)" runat="server" />
                                        </td>
                                        <td align="center" style="width: 135px">
                                            <asp:LinkButton ID="lnkShowBackImage" runat="server" Text="Back" OnClientClick="return ShowBackImage_OnClientClick(this);"></asp:LinkButton>
                                            <telerik:RadBinaryImage runat="server" ID="rbiBackImage" AutoAdjustImageControlSize="false"
                                                Height="80px" Width="120px"></telerik:RadBinaryImage>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="center">
                                        </td>
                                        <td>
                                        </td>
                                        <td align="center">
                                            <asp:CheckBox ID="chkSelFrontImage" runat="server" Text="Add Front Image" TextAlign="Right"
                                                onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                        </td>
                                        <td>
                                        </td>
                                        <td align="center">
                                            <asp:CheckBox ID="chkSelBackImage" runat="server" Text="Add Back Image" TextAlign="Right"
                                                onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                    </tr>
                </table>
                <table id="tblBillOption" runat="server">
                    <tr>
                        <td id="tdAthletic" runat="server">
                            <fieldset runat="server" style="white-space: nowrap;">
                                <legend>
                                    <asp:Label ID="lblADSLegend" runat="server" Text="Athletic - Billing Options"></asp:Label>
                                </legend>
                                <table>
                                    <tr>
                                        <td id="tdADS" runat="server" style="vertical-align: top;">
                                            <asp:Label ID="lblBillAthletic" runat="server" Text="Billing: "></asp:Label>
                                        </td>
                                        <td id="tdAthleticOption" runat="server" style="vertical-align: top;">
                                            <telerik:RadComboBox ID="rcbBillADS" runat="server" Width="110px" MarkFirstMatch="true"
                                                OnClientSelectedIndexChanging="rcbBillADS_OnClientSelectedIndexChanging" OnClientSelectedIndexChanged="rcbBillADS_OnClientSelectedIndexChanged"
                                                AutoPostBack="False">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="Bill Insurance" Value="INSURANCE" />
                                                    <telerik:RadComboBoxItem Text="Always Self Pay" Value="SELFPAY" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td id="tdAthleteReason" runat="server" style="vertical-align: top;">
                                            <asp:Label ID="lblAthReason" runat="server" Text="Reason:"></asp:Label>
                                        </td>
                                        <td id="tdAthSelfpayReason" runat="server" style="vertical-align: top;">
                                            <telerik:RadComboBox ID="rcbADSSelfPayReason" runat="server" AppendDataBoundItems="true"
                                                EmptyMessage=" " Width="120px" DropDownWidth="350px" EnableLoadOnDemand="true"
                                                TabIndex="1" MarkFirstMatch="true" DataTextField="reason" DataValueField="selfpay_rea_id"
                                                OnClientSelectedIndexChanged="rcbADSSelfPayReason_OnClientSelectedIndexChanged"
                                                OnClientSelectedIndexChanging="rcbADSSelfPayReason_OnClientSelectedIndexChanging"
                                                OnClientItemsRequested="rcbADSSelfPayReason_OnClientItemsRequested" ChangeTextOnKeyBoardNavigation="true"
                                                OnClientKeyPressing="rcbADSSelfPayReason_OnClientKeyPressing" OnClientDropDownClosed="rcbADSSelfPayReason_OnClientDropDownClosed"
                                                AutoPostBack="false" HighlightTemplatedItems="true">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 150px;">
                                                                <asp:Label ID="lblReaCode" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 150px;">
                                                                <asp:Label ID="lblReasonDesc" runat="server" Text="Reason"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate> 
                                                                                        <table>
                                                                                           <tr>
                                                                                             <td align="left" style="width: 150px;">
                                                                                                  #= Attributes.code #  
                                                                                               </td>
                                                                                             <td align="left" >
                                                                                              #= Text #   
                                                                                             </td>
                                                                                            </tr>
                                                                                        </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsBackStage.asmx" Method="GetSelfPayReasons">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblMandADSSelfPayReason" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:CustomValidator ID="cvADSSelfPayReason" runat="server" ControlToValidate="rcbADSSelfPayReason"
                                                ClientValidationFunction="cvADSSelfPayReason_ClientValidationFunction" ValidateEmptyText="true"
                                                ValidationGroup="vgADSSelfPayReason" Display="Dynamic" ErrorMessage="Please select reason"
                                                ForeColor="Red" />
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                        <td id="tdPM" runat="server">
                            <fieldset id="fsPM" runat="server" style="white-space: nowrap;">
                                <legend>
                                    <asp:Label ID="lblPMLegend" runat="server" Text="Health - Billing Options"></asp:Label>
                                </legend>
                                <table>
                                    <tr>
                                        <td id="tdBillPM" runat="server" style="vertical-align: top;">
                                            <asp:Label ID="lblBillPM" runat="server" Text="Health Center"></asp:Label>
                                        </td>
                                        <td id="tdBillPMRcb" runat="server" style="vertical-align: top;">
                                            <telerik:RadComboBox ID="rcbBillPM" runat="server" Width="110px" MarkFirstMatch="true"
                                                OnClientSelectedIndexChanging="rcbBillPM_OnClientSelectedIndexChanging" OnClientSelectedIndexChanged="rcbBillPM_OnClientSelectedIndexChanged"
                                                AutoPostBack="False">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="Bill Insurance" Value="INSURANCE" />
                                                    <telerik:RadComboBoxItem Text="Always Self Pay" Value="SELFPAY" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td id="tdPMReason" runat="server" style="vertical-align: top;">
                                            <asp:Label ID="lblPMReason" runat="server" Text="Reason:"></asp:Label>
                                        </td>
                                        <td id="tdPMSelfPayReason" runat="server" style="vertical-align: top;">
                                            <telerik:RadComboBox ID="rcbPMSelfPayReason" runat="server" AppendDataBoundItems="true"
                                                EmptyMessage=" " Width="120px" DropDownWidth="350px" EnableLoadOnDemand="true"
                                                TabIndex="1" MarkFirstMatch="true" DataTextField="reason" DataValueField="selfpay_rea_id"
                                                OnClientSelectedIndexChanging="rcbPMSelfPayReason_OnClientSelectedIndexChanging"
                                                OnClientSelectedIndexChanged="rcbPMSelfPayReason_OnClientSelectedIndexChanged"
                                                OnClientItemsRequested="rcbADSSelfPayReason_OnClientItemsRequested" OnClientDropDownClosed="rcbPMSelfPayReason_OnClientDropDownClosed"
                                                ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbADSSelfPayReason_OnClientKeyPressing"
                                                AutoPostBack="false" HighlightTemplatedItems="true">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 150px;">
                                                                <asp:Label ID="lblReaCode" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 150px;">
                                                                <asp:Label ID="lblReasonDesc" runat="server" Text="Reason"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate> 
                                                                                        <table>
                                                                                           <tr>
                                                                                             <td align="left" style="width: 150px;">
                                                                                                  #= Attributes.code #  
                                                                                               </td>
                                                                                             <td align="left" >
                                                                                              #= Text #   
                                                                                             </td>
                                                                                            </tr>
                                                                                        </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsBackStage.asmx" Method="GetSelfPayReasons">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblMandPMSelfPayReason" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:CustomValidator ID="cvPMSelfPayReason" runat="server" ControlToValidate="rcbPMSelfPayReason"
                                                ClientValidationFunction="cvPMSelfPayReason_ClientValidationFunction" ValidateEmptyText="true"
                                                ValidationGroup="vgPMSelfPayReason" Display="Dynamic" ErrorMessage="Please select reason"
                                                ForeColor="Red" />
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                        <td id="tdCoun" runat="server">
                            <fieldset id="fsCounsel" runat="server" style="white-space: nowrap;">
                                <legend>
                                    <asp:Label ID="lblCounselLegend" runat="server" Text="Counseling - Billing Options"></asp:Label>
                                </legend>
                                <table>
                                    <tr>
                                        <td id="tdBillCoun" runat="server" style="vertical-align: top;">
                                            <asp:Label ID="lblBillCOUN" runat="server" Text="Counseling"></asp:Label>
                                        </td>
                                        <td id="tdBillCounRcb" runat="server" style="vertical-align: top;">
                                            <telerik:RadComboBox ID="rcbBillCOUNSEL" runat="server" Width="110px" MarkFirstMatch="true"
                                                OnClientSelectedIndexChanged="rcbBillCOUNSEL_OnClientSelectedIndexChanged" AutoPostBack="False"
                                                OnClientSelectedIndexChanging="rcbBillCOUNSEL_OnClientSelectedIndexChanging">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="Bill Insurance" Value="INSURANCE" />
                                                    <telerik:RadComboBoxItem Text="Always Self Pay" Value="SELFPAY" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td id="tdCounselReason" runat="server" style="vertical-align: top;">
                                            <asp:Label ID="lblCounselReason" runat="server" Text="Reason:"></asp:Label>
                                        </td>
                                        <td id="tdCounselSelfPayReason" runat="server" style="vertical-align: top;">
                                            <telerik:RadComboBox ID="rcbCounselSelfPayRea" runat="server" AppendDataBoundItems="true"
                                                EmptyMessage=" " Width="120px" DropDownWidth="350px" EnableLoadOnDemand="true"
                                                TabIndex="1" MarkFirstMatch="true" DataTextField="reason" DataValueField="selfpay_rea_id"
                                                OnClientSelectedIndexChanging="rcbCounselSelfPayRea_OnClientSelectedIndexChanging"
                                                OnClientSelectedIndexChanged="rcbCounselSelfPayRea_OnClientSelectedIndexChanged"
                                                OnClientItemsRequested="rcbADSSelfPayReason_OnClientItemsRequested" ChangeTextOnKeyBoardNavigation="true"
                                                OnClientKeyPressing="rcbADSSelfPayReason_OnClientKeyPressing" OnClientDropDownClosed="rcbCounselSelfPayRea_OnClientDropDownClosed"
                                                AutoPostBack="false" HighlightTemplatedItems="true">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 150px;">
                                                                <asp:Label ID="lblReaCode" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 150px;">
                                                                <asp:Label ID="lblReasonDesc" runat="server" Text="Reason"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate> 
                                                                                        <table>
                                                                                           <tr>
                                                                                             <td align="left" style="width: 150px;">
                                                                                                  #= Attributes.code #  
                                                                                               </td>
                                                                                             <td align="left" >
                                                                                              #= Text #   
                                                                                             </td>
                                                                                            </tr>
                                                                                        </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsBackStage.asmx" Method="GetSelfPayReasons">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblMandCounselSelfPayRea" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:CustomValidator ID="cvCounselSelfPayRea" runat="server" ControlToValidate="rcbCounselSelfPayRea"
                                                ClientValidationFunction="cvCounselSelfPayRea_ClientValidationFunction" ValidateEmptyText="true"
                                                ValidationGroup="vgCounselSelfPayRea" Display="Dynamic" ErrorMessage="Please select reason"
                                                ForeColor="Red" />
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                    </tr>
                </table>
                <table id="tblInsurance" runat="server" width="100%" style="table-layout: fixed;">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgInsurance" runat="server" CellSpacing="0" AutoGenerateColumns="False"
                                AllowSorting="false">
                                <ClientSettings EnablePostBackOnRowClick="false">
                                    <Selecting AllowRowSelect="True" />
                                    <ClientEvents OnCommand="rgInsurance_OnCommand" OnRowSelected="rgInsurance_OnRowSelected"
                                        OnRowSelecting="rgInsurance_OnRowSelecting" OnRowDataBound="rgInsurance_OnRowDataBound" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="stu_ins_info_id,primary_insured_name,primary_insured_first_name"
                                    AllowMultiColumnSorting="true" EditMode="InPlace" CommandItemDisplay="Top" Width="100%"
                                    ClientDataKeyNames="stu_ins_info_id,primary_insured_name,primary_insured_first_name,stu_relationship_to_insured,insurance_carrier,payer_id,address_1,stu_id,si_address_1,si_address_2,si_city,si_state,si_zip,
                                    address_2,city,state,zip,amd_ext_car_look_id,insurance_category,policy_number,primary_employer,group_number,effective_date,expiration_date,counseling_carrier_flag,
                                    pre_auth_req_flag,referral_req_flag,carrier_phone,status_phone,pre_auth_phone,primary_birth_date,primary_address_1,primary_address_2,primary_city,primary_state,primary_zip,
                                    primary_ssn_id,delete_flag,payer_id, FrontAttID, BackAttID, carrier_name,primary_gender,recognized_by_carrier,notes">
                                    <CommandItemSettings RefreshText="" />
                                    <CommandItemTemplate>
                                        <table width="100%">
                                            <tr>
                                                <td style="width: 20px;">
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        OnClientClick="return StudentInsAddNewRecordButton_OnClientClick(this)" CommandName="InitInsert" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddNew" runat="server" Text="Add Insurance Details" OnClientClick="return StudentInsAddNewRecordButton_OnClientClick(this)"
                                                        CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <RowIndicatorColumn Visible="False">
                                    </RowIndicatorColumn>
                                    <ExpandCollapseColumn Created="True">
                                    </ExpandCollapseColumn>
                                    <Columns>
                                        <telerik:GridBoundColumn>
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="stu_ins_info_id" FilterControlAltText="Filter stu_ins_info_id column"
                                            HeaderText="Stu Ins ID" SortExpression="stu_ins_info_id" UniqueName="stu_ins_info_id">
                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="True" Width="0px" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="0px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="primary_insured_name" FilterControlAltText="Filter primary_insured_name column"
                                            HeaderText="Primary Ins Name" SortExpression="primary_insured_name" UniqueName="primary_insured_name">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="primary_insured_first_name" FilterControlAltText="Filter primary_insured_first_name column"
                                            HeaderText="Primary Ins First Name" SortExpression="primary_insured_first_name"
                                            UniqueName="primary_insured_first_name">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="stu_relationship_to_insured" FilterControlAltText="Filter stu_relationship_to_insured column"
                                            HeaderText="Student Rel To Ins" SortExpression="stu_relationship_to_insured"
                                            UniqueName="stu_relationship_to_insured">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="carrier_name" FilterControlAltText="Filter carrier_name column"
                                            HeaderText="Insurance Carrier" SortExpression="carrier_name" UniqueName="carrier_name">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="180px" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="180px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridTemplateColumn HeaderText="ID Front" UniqueName="IDFront">
                                            <ClientItemTemplate>
                                               <a id="aInsFrontView" runat="server" style="color: Blue; cursor: pointer; text-decoration: underline;">View</a>
                                            </ClientItemTemplate>
                                            <HeaderStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                Wrap="True" />
                                            <ItemStyle Width="80px" VerticalAlign="Top" HorizontalAlign="Center" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn HeaderText="ID Back" UniqueName="IDBack">
                                            <ClientItemTemplate>
                                               <a id="aInsBackView" runat="server" style="color: Blue; cursor: pointer; text-decoration: underline;">View</a>
                                            </ClientItemTemplate>
                                            <HeaderStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                Wrap="True" />
                                            <ItemStyle Width="80px" VerticalAlign="Top" HorizontalAlign="Center" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridBoundColumn DataField="payer_id" FilterControlAltText="Filter payer_id column"
                                            HeaderText="Payer ID" SortExpression="payer_id" UniqueName="payer_id">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="address_1" FilterControlAltText="Filter address_1 column"
                                            HeaderText="Address 1" SortExpression="address_1" UniqueName="address_1">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="200px" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="200px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="address_2" FilterControlAltText="Filter address_2 column"
                                            HeaderText="Address 2" SortExpression="address_2" UniqueName="address_2">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="200px" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="200px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="city" FilterControlAltText="Filter city column"
                                            HeaderText="City" SortExpression="city" UniqueName="city">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="state" FilterControlAltText="Filter state column"
                                            HeaderText="State" SortExpression="state" UniqueName="state">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="zip" FilterControlAltText="Filter zip column"
                                            HeaderText="Zip" SortExpression="zip" UniqueName="zip">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="amd_ext_car_look_id" FilterControlAltText="Filter amd_ext_car_look_id  column"
                                            HeaderText="External Car ID" SortExpression="amd_ext_car_look_id" UniqueName="amd_ext_car_look_id">
                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="120px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="insurance_category" FilterControlAltText="Filter insurance_category column"
                                            HeaderText="Priority" SortExpression="insurance_category" UniqueName="insurance_category">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="policy_number" FilterControlAltText="Filter policy_number column"
                                            HeaderText="Policy Number" SortExpression="policy_number" UniqueName="policy_number">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="primary_employer" FilterControlAltText="Filter primary_employer column"
                                            HeaderText="Employer" SortExpression="primary_employer" UniqueName="primary_employer">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="group_number" FilterControlAltText="Filter group_number column"
                                            HeaderText="Group Num" SortExpression="group_number" UniqueName="group_number">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="effective_date" DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}"
                                            FilterControlAltText="Filter effective_date column" HeaderText="Effective Date"
                                            SortExpression="effective_date" UniqueName="effective_date">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                            <ItemStyle Wrap="false" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="expiration_date" DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}"
                                            FilterControlAltText="Filter expiration_date column" HeaderText="Expiration Date"
                                            SortExpression="expiration_date" UniqueName="expiration_date">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                            <ItemStyle Wrap="false" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridCheckBoxColumn DataField="counseling_carrier_flag" FilterControlAltText="Filter counseling_carrier_flag column"
                                            HeaderText="Counseling Carrier?" SortExpression="counseling_carrier_flag" UniqueName="counseling_carrier_flag"
                                            DataType="System.Boolean">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                        </telerik:GridCheckBoxColumn>
                                        <telerik:GridCheckBoxColumn DataField="pre_auth_req_flag" FilterControlAltText="Filter pre_auth_req_flag column"
                                            HeaderText="Pre Auth Required?" SortExpression="pre_auth_req_flag" UniqueName="pre_auth_req_flag"
                                            DataType="System.Boolean">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                        </telerik:GridCheckBoxColumn>
                                        <telerik:GridCheckBoxColumn DataField="referral_req_flag" FilterControlAltText="Filter referral_req_flag column"
                                            HeaderText="Referal Required?" SortExpression="referral_req_flag" UniqueName="referral_req_flag"
                                            DataType="System.Boolean">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                        </telerik:GridCheckBoxColumn>
                                        <telerik:GridBoundColumn DataField="carrier_phone" FilterControlAltText="Filter carrier_phone column"
                                            HeaderText="Benefit Phone Number" SortExpression="carrier_phone" UniqueName="carrier_phone">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="status_phone" FilterControlAltText="Filter status_phone column"
                                            HeaderText="Status Phone Number" SortExpression="status_phone" UniqueName="status_phone">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="pre_auth_phone" FilterControlAltText="Filter pre_auth_phone column"
                                            HeaderText="Pre Auth Phone Number" SortExpression="pre_auth_phone" UniqueName="pre_auth_phone">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="primary_gender" FilterControlAltText="Filter primary_gender column"
                                            HeaderText="Primary Gender" SortExpression="primary_gender" UniqueName="primary_gender">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="200px" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="primary_birth_date" DataType="System.DateTime"
                                            DataFormatString="{0:MM-dd-yyyy}" FilterControlAltText="Filter primary_birth_date column"
                                            HeaderText="Primary DOB" SortExpression="primary_birth_date" UniqueName="primary_birth_date">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                            <ItemStyle Wrap="false" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="primary_address_1" FilterControlAltText="Filter primary_address_1 column"
                                            HeaderText="Primary Address 1" SortExpression="primary_address_1" UniqueName="primary_address_1">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="200px" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="200px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="primary_address_2" FilterControlAltText="Filter primary_address_2 column"
                                            HeaderText="Primary Address 2" SortExpression="primary_address_2" UniqueName="primary_address_2">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="200px" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="200px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="primary_city" FilterControlAltText="Filter primary_city column"
                                            HeaderText="Primary City" SortExpression="primary_city" UniqueName="primary_city">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="primary_state" FilterControlAltText="Filter primary_state column"
                                            HeaderText="Primary State" SortExpression="primary_state" UniqueName="primary_state">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="primary_zip" FilterControlAltText="Filter primary_zip column"
                                            HeaderText="Primary Zip" SortExpression="primary_zip" UniqueName="primary_zip">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="primary_ssn_id" FilterControlAltText="Filter primary_ssn_id column"
                                            HeaderText="Primary SSN Id" SortExpression="primary_ssn_id" UniqueName="primary_ssn_id">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="delete_flag" FilterControlAltText="Filter delete_flag column"
                                            HeaderText="Deleted?" SortExpression="delete_flag" UniqueName="delete_flag" DataType="System.Boolean">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="70px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="recognized_by_carrier" FilterControlAltText="Filter recognized_by_carrier column"
                                            HeaderText="Recognized By Carrier" SortExpression="recognized_by_carrier" UniqueName="recognized_by_carrier"
                                            DataType="System.Boolean">
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridTemplateColumn HeaderText="" UniqueName="DeleteColumn">
                                            <ClientItemTemplate>
                                                    <img id="imgInsDelete" src="../Picture/delete.ico" width="20px" style="cursor: pointer"
                                                                        height="20px" title="Delete Insurance"></img>
                                            </ClientItemTemplate>
                                            <%--<ItemTemplate>
                                                    <img id="imgInsDelete" src="../Picture/delete.ico" width="20px" style="cursor: pointer"
                                                                        height="20px" title="Delete Insurance"></img>
                                            </ItemTemplate>--%>
                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="50px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" />
                                        </telerik:GridTemplateColumn>
                                        <%-- <telerik:GridButtonColumn ButtonType="ImageButton" Text="Delete" ConfirmTextFields="INSURANCE_CARRIER"
                                            ConfirmTextFormatString="Are you sure you want to delete this Insurance Details  - {0}? "
                                            UniqueName="DeleteColumn">
                                            <ItemStyle Width="50px" HorizontalAlign="Center" CssClass="MyImageButton" VerticalAlign="Top"
                                                Wrap="false" />
                                            <HeaderStyle Width="50px" Wrap="false" />
                                        </telerik:GridButtonColumn>--%>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>                  
                    <tr>                           
                         <td align="right">
                            <asp:LinkButton ID="lnkCarrierInfo" runat="server" CssClass="lnkCarrierButton" OnClientClick="return lnkICarrierName_OnClientClick(this)"
                                Font-Bold="true" Text="Carrier Info Displayed to Client"></asp:LinkButton>            
                            <asp:ImageButton ID="imgRespHist" Width="30px" Height="25px" runat="server" TabIndex="16"
                                ImageUrl="~/Picture/History.jpg" OnClientClick="return imgInsInfoRespHist_OnClientClick(this);"
                                ToolTip="VOI History" />
                            <telerik:RadButton ID="rbImages" Width="120px" runat="server" ToolTip="Images" Text="Images"
                                OnClientClicked="rbImages_OnClientClicked" AutoPostBack="false" Style="text-align: center;">
                            </telerik:RadButton>
                        </td>                        
                    </tr>
                </table>
                <table id="tblInsEdit" runat="server">
                    <tr>
                        <td>
                            <table width="100%">
                                <tr>
                                    <td>
                                        <fieldset>
                                            <legend>
                                                <asp:Label ID="lblCarrierInfo" Text="[ Carrier Info ]" runat="server"></asp:Label>
                                            </legend>
                                            <table>
                                                <tr>
                                                    <td style="width: 100px">
                                                        <asp:Label ID="lblEditCarrier" runat="server" Text="Carrier"></asp:Label>
                                                    </td>
                                                    <td style="width: 250px">
                                                        <telerik:RadTextBox ID="rtbInsurance" AutoPostBack="false" ReadOnly="true" MaxLength="60"
                                                            TabIndex="100" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            SkinID="NoBold" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            Enabled="false" Width="225px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 100px">
                                                        <asp:Label ID="lblEditAddress1" runat="server" Text="Address1"></asp:Label>
                                                    </td>
                                                    <td style="width: 200px">
                                                        <telerik:RadTextBox ID="rtbAddress1" AutoPostBack="false" ReadOnly="true" onKeyDown="PreventBackSpaceTemp(this, event);"
                                                            SkinID="NoBold" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server"
                                                            Enabled="false" TabIndex="101" Style="text-transform: uppercase;">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 100px">
                                                        <asp:Label ID="lblEditAddress2" runat="server" Text="Address2"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbAddress2" ReadOnly="true" SkinID="NoBold" onKeyDown="PreventBackSpaceTemp(this, event);"
                                                            Style="text-transform: uppercase;" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            Enabled="false" TabIndex="102" runat="server">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblEditCity" runat="server" Text="City"> </asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbEmptyCity" ReadOnly="true" SkinID="NoBold" onKeyDown="PreventBackSpaceTemp(this, event);"
                                                            Style="text-transform: uppercase;" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            Enabled="false" TabIndex="103" runat="server">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblEditState" runat="server" Text="State"> </asp:Label>
                                                    </td>
                                                    <td>                                                       
                                                       <telerik:RadComboBox ID="rcbState" runat="server" DataSourceID="sdsInsState"
                                                                                DataValueField="payroll_state_id" OnClientKeyPressing="OnClientKeyPressing" AppendDataBoundItems="true"
                                                                                DataTextField="primary_state" Enabled="false" MarkFirstMatch="true" 
                                                                                DropDownWidth="300px" Width="50px" TabIndex="104" EmptyMessage=" ">
                                                                                <HeaderTemplate>
                                                                                    <table>
                                                                                        <tr>
                                                                                            <td align="left" valign="top" style="width: 100px">
                                                                                                <asp:Label ID="lbleditInsuranceStateCode" runat="server" Text="Code"></asp:Label>
                                                                                            </td>
                                                                                            <td align="left" valign="top" style="width: 300px">
                                                                                                <asp:Label ID="lblEditInsuranceStateName" runat="server" Text="Name"></asp:Label>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </HeaderTemplate>
                                                                                <ItemTemplate>
                                                                                    <table>
                                                                                        <tr>
                                                                                            <td align="left" valign="top" style="width: 100px">
                                                                                                <asp:Label ID="lblEditInsuranceStateCode" runat="server" SkinID="NoBold" Text='<%#Eval("primary_state")%>'></asp:Label>
                                                                                            </td>
                                                                                            <td align="left" valign="top" style="width: 300px">
                                                                                                <asp:Label ID="lblEditInsuranceStateName" runat="server" SkinID="NoBold" Text='<%#Eval("state_name")%>'></asp:Label>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </ItemTemplate>
                                                                            </telerik:RadComboBox>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblEditZip" runat="server" Text="Zip"> </asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbZip" ReadOnly="true" onKeyDown="PreventBackSpaceTemp(this, event);"
                                                            Enabled="false" TabIndex="105" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            MaxLength="10" runat="server" SkinID="NoBold">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr id="trEditPayerid" runat="server">
                                                    <td width="110px">
                                                        <asp:Label ID="lblExtCarID" runat="server" Text="External Car ID"> </asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbExtCarID" runat="server" Style="text-transform: uppercase;"
                                                            Enabled="false" ReadOnly="true" onKeyDown="PreventBackSpaceTemp(this, event);"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="106" MaxLength="20">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td id="tdEditPayer" runat="server">
                                                        <asp:Label ID="lblEditPayerID" runat="server" Text="Payer Id"> </asp:Label>
                                                    </td>
                                                    <td id="tdEditpayerid" runat="server">
                                                        <telerik:RadTextBox ID="rtbPayerID" runat="server" Style="text-transform: uppercase;"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="107" MaxLength="20">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </fieldset>
                                    </td>
                                </tr>
                            </table>
                            <table width="100%">
                                <tr>
                                    <td>
                                        <fieldset>
                                            <legend>
                                                <asp:Label ID="lblPolicyInfo" Text="[ Policy Info ]" runat="server"></asp:Label>
                                            </legend>
                                            <table>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblEmployer" runat="server" Text="Employer"> </asp:Label>
                                                    </td>
                                                    <td style="width: 250px" valign="top">
                                                        <telerik:RadTextBox ID="rtbEmployer" runat="server" Style="text-transform: uppercase;"
                                                            TabIndex="108" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" Width="200px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 110px" valign="top">
                                                        <asp:Label ID="lblPriority" runat="server" Text="Priority"></asp:Label>
                                                    </td>
                                                    <td style="width: 200px" valign="top">
                                                        <telerik:RadComboBox ID="rcbInsCategory" MaxLength="10" TabIndex="109" runat="server"
                                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                            ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="" Value="" />
                                                                <telerik:RadComboBoxItem Text="PRIMARY" Value="PRIMARY" />
                                                                <telerik:RadComboBoxItem Text="SECONDARY" Value="SECONDARY" />
                                                                <telerik:RadComboBoxItem Text="TERTIARY" Value="TERTIARY" />
                                                                <telerik:RadComboBoxItem Text="QUARTENARY" Value="QUARTENARY" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblReqIns" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvInsCategory" runat="server" ControlToValidate="rcbInsCategory"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Priority" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 100px" valign="top">
                                                        <asp:Label ID="lblPolicy" runat="server" Text="Policy"></asp:Label>
                                                    </td>
                                                    <td style="width: 200px" valign="top">
                                                        <telerik:RadTextBox ID="rtbPolicy" Style="text-transform: uppercase;" runat="server"
                                                            TabIndex="110" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="30">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblReqPolicy" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvEditPolicy" runat="server" ControlToValidate="rtbPolicy"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Policy Number" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 100px" valign="top">
                                                        <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbGroup" Style="text-transform: uppercase;" runat="server"
                                                            TabIndex="111" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="30">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:CheckBox ID="chkEditCounsCarrier" Text="Counseling Carrier?" runat="server"
                                                            onkeydown="return CheckBox_OnKeyDown(this, event);" TabIndex="112" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"> </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpEffDate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                            Width="110px" MaxDate="3000-01-01">
                                                            <DateInput ID="dieffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="113" ClientEvents-OnKeyPress="RestrictEnterKey" LabelWidth="40%">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblReqEditEffdate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvEditEffDate" runat="server" ControlToValidate="rdpEffDate"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Effective Date"
                                                            ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblExpiration" runat="server" Text="Exp Date"> </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpExpiration" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                            Width="110px" MaxDate="3000-01-01">
                                                            <DateInput ID="DIExpiration" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="114" ClientEvents-OnKeyPress="RestrictEnterKey" LabelWidth="40%">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        </br>
                                                        <asp:CompareValidator ID="cmpEditExp" runat="server" ControlToValidate="rdpExpiration"
                                                            ForeColor="Red" ControlToCompare="rdpEffDate" ValidationGroup="vgUpdatePayerid"
                                                            Display="Dynamic" ErrorMessage="Exp date should be greater than Eff date" Operator="GreaterThanEqual"></asp:CompareValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:CheckBox ID="chkAuth" Text="Pre Auth Required?" runat="server" TabIndex="115"
                                                            onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                                    </td>
                                                    <td colspan="2" style="padding: left=2px" valign="top">
                                                        <asp:CheckBox ID="chkReff" Text="Referal Required?" runat="server" TabIndex="116"
                                                            onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </fieldset>
                                    </td>
                                </tr>
                            </table>
                            <table width="100%">
                                <tr>
                                    <td>
                                        <fieldset>
                                            <legend>
                                                <asp:Label ID="lblPhone" Text="[ Phone Number ]" runat="server"></asp:Label>
                                            </legend>
                                            <table>
                                                <tr>
                                                    <td width="110px" valign="top">
                                                        <asp:Label ID="lblCarrPhone" runat="server" Text="Benefit">
                                                        </asp:Label>
                                                    </td>
                                                    <td width="250px" valign="top">
                                                        <telerik:RadTextBox ID="rtbCarrPhone" Width="160px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="117" runat="server">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td width="100px" valign="top">
                                                        <asp:Label ID="lblStatusPhone" runat="server" Text="Status">
                                                        </asp:Label>
                                                    </td>
                                                    <td width="200px" valign="top">
                                                        <telerik:RadTextBox ID="rtbStatusPhone" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="118" Width="160px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td width="100px" valign="top">
                                                        <asp:Label ID="lblAuthNo" runat="server" Text="Pre Auth">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbAuthorization" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="119" Width="160px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </fieldset>
                                    </td>
                                </tr>
                            </table>
                            <table width="100%">
                                <tr>
                                    <td>
                                        <fieldset>
                                            <legend>
                                                <asp:Label ID="lblSubscriber" Text="[ Subscriber Info ]" runat="server"></asp:Label>
                                            </legend>
                                            <table>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblStuRel" runat="server" Text="Stu rel to Ins"> </asp:Label>
                                                    </td>
                                                    <td style="width: 250px" valign="top">
                                                        <telerik:RadComboBox ID="rcbEditRel" runat="server" SkinID="NoBold" TabIndex="120"
                                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                            ChangeTextOnKeyBoardNavigation="true" OnClientSelectedIndexChanged="rcbEditRel_OnClientSelectedIndexChanged">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="" Value="" />
                                                                <telerik:RadComboBoxItem Text="SELF" Value="SELF" />
                                                                <telerik:RadComboBoxItem Text="SPOUSE" Value="SPOUSE" />
                                                                <telerik:RadComboBoxItem Text="CHILD" Value="CHILD" />
                                                                <telerik:RadComboBoxItem Text="OTHER" Value="OTHER" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblReqStuRel" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvEditStuRelIns" runat="server" ControlToValidate="rcbEditRel"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Stu rel to Ins"
                                                            ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 100px" valign="top">
                                                        <asp:Label ID="lblFirstName" runat="server" Text="FirstName"></asp:Label>
                                                    </td>
                                                    <td style="width: 200px" valign="top">
                                                        <telerik:RadTextBox ID="rtbEditInsFirstName" Style="text-transform: uppercase;" MaxLength="60"
                                                            TabIndex="121" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" SkinID="NoBold">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblReqFrst" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvSubsFirstName" runat="server" ControlToValidate="rtbEditInsFirstName"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter First Name" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 100px" valign="top">
                                                        <asp:Label ID="lblLastName" runat="server" Text="LastName"></asp:Label>
                                                    </td>
                                                    <td style="width: 200px" valign="top">
                                                        <telerik:RadTextBox ID="rtbEditLastName" Style="text-transform: uppercase;" MaxLength="60"
                                                            TabIndex="122" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" SkinID="NoBold">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblRequlast" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvSubsLastName" runat="server" ControlToValidate="rtbEditLastName"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Last Name" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 110px" valign="top">
                                                        <asp:Label ID="lblID" runat="server" Text="SSN"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbEditssn" runat="server" Style="text-transform: uppercase;"
                                                            TabIndex="123" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" Width="160px"
                                                            SkinID="NoBold">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblEditGender" runat="server" Text="Gender"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbEditGender" runat="server" Width="90px" TabIndex="124"
                                                            HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select"
                                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="Male" Value="M" />
                                                                <telerik:RadComboBoxItem Text="Female" Value="F" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblEditGenderStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvEditGender" runat="server" ControlToValidate="rcbEditGender"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Gender" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDOB" runat="server" Text="DOB"> </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpEditPrimaryDOB" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                            Width="110px" MaxDate="3000-01-01">
                                                            <DateInput ID="DateInput1" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="125" ClientEvents-OnKeyPress="RestrictEnterKey" LabelWidth="40%">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblSubAdd1" runat="server" Text="Address 1"> </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbEditAdd1" Style="text-transform: uppercase;" SkinID="NoBold"
                                                            TabIndex="126" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" runat="server">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblSubAdd2" runat="server" Text="Address 2"> </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbEditAdd2" Style="text-transform: uppercase;" Width="170px"
                                                            TabIndex="127" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" MaxLength="60"
                                                            SkinID="NoBold">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblSubCity" runat="server" Text="City"> </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbEditPrimCity" Style="text-transform: uppercase;" runat="server"
                                                            TabIndex="128" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="40" SkinID="NoBold">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblSubState" runat="server" Text="State"> </asp:Label>
                                                    </td>
                                                    <td colspan="3" valign="top">                                                       
                                                        <telerik:RadComboBox ID="rcbEditPrimState" runat="server" DataSourceID="sdsInsState" 
                                                                DataValueField="payroll_state_id" OnClientKeyPressing="OnClientKeyPressing" AppendDataBoundItems="true"
                                                                DataTextField="primary_state" MarkFirstMatch="true" TabIndex="129" EmptyMessage=" "
                                                                DropDownWidth="300px" Width="50px" OnClientDropDownClosed="rcbEditPrimState_OnClientDropDownClosed">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td align="left" valign="top" style="width: 100px">
                                                                                <asp:Label ID="lblEditSubStateCode" runat="server" Text="State Code"></asp:Label>
                                                                            </td>
                                                                            <td align="left" valign="top" style="width: 300px" >
                                                                                <asp:Label ID="lblEditSubStateName" runat="server" Text="State Name"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td align="left" valign="top" style="width: 100px">
                                                                                <asp:Label ID="lblEditSubStateCode" runat="server" SkinID="NoBold" Text='<%#Eval("primary_state")%>'></asp:Label>
                                                                            </td>
                                                                            <td align="left" valign="top" style="width: 300px">
                                                                                <asp:Label ID="lblEditSubStateName" runat="server" SkinID="NoBold" Text='<%#Eval("state_name")%>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                        <asp:Label ID="lblEditZIPcode" runat="server" Text="Zip"> </asp:Label>
                                                        <telerik:RadTextBox ID="rtbEditZip" Style="text-transform: uppercase;" runat="server"
                                                            TabIndex="130" ClientEvents-OnKeyPress="ZipRestrictEnterKey" MaxLength="10" Width="86px"
                                                            SkinID="NoBold">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table width="100%">
                                                <tr>
                                                    <td width="81px" valign="top">
                                                        <asp:Label ID="lblDeleted" runat="server" Text="Deleted?"></asp:Label>
                                                    </td>
                                                    <td valign="top" width="70px">
                                                        <telerik:RadComboBox ID="rcbDelete" runat="server" Width="50px" TabIndex="137">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td width="150px">
                                                        <asp:Label ID="lblRecognizedFlag" runat="server" Text="Recognized By Carrier?"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblRecognizedEditFlag" runat="server" SkinID="NoBold"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </fieldset>
                                    </td>
                                </tr>
                            </table>
                            <table id="tblEditUpload" runat="server">
                                <tr>
                                    <td id="tdlblAttachInsFrontImage" runat="server">
                                        <asp:Label ID="lblAttachInsFrontImage" runat="server" Text="ID Front"></asp:Label>
                                    </td>
                                    <td id="tdImgFront" valign="top" runat="server" style="display: none;">
                                        <telerik:RadTextBox ID="rtbInsFrontDesc" runat="server" MaxLength="60" Width="170px">
                                        </telerik:RadTextBox>
                                        <asp:ImageButton ID="imgbtnFrontCancel" ImageUrl="~/Picture/cancel.GIF" ToolTip="Cancel"
                                            Style="vertical-align: middle" runat="server" OnClientClick="return imgbtnFrontCancel_OnClientClick(this);" />
                                    </td>
                                    <td id="tdFrontAsync" runat="server">
                                        <div align="left" id="divUpload">
                                            <span id="spanUpload" style="white-space: nowrap;">
                                                <telerik:RadAsyncUpload ID="rauInsFrontImage" runat="server" MaxFileSize="4096000"
                                                    DisablePlugins="true" MaxFileInputsCount="1" OnClientValidationFailed="InsFrontValidationFailed"
                                                    TabIndex="131" Width="150px" Localization-Remove="" OnClientFileUploaded="InsFrontFileUploaded"
                                                    OnClientFileUploadRemoved="rauInsFrontImage_OnClientFileUploadRemoved" Localization-Select="Add Image"
                                                    Style="background: none;" EnableFileInputSkinning="false" onkeydown="return ChkKeyStroke(event)">
                                                </telerik:RadAsyncUpload>
                                                <asp:ImageButton ID="imgBtn" runat="server" ImageUrl="~/Picture/Update.gif" OnClientClick="return imgBtn_OnClientClick()"
                                                    Style="display: none;" ImageAlign="Middle" ToolTip="Save" />
                                            </span>
                                        </div>
                                    </td>
                                    <td id="tdDelFront" runat="server" valign="middle" width="100px" style="display: none;">
                                        <asp:LinkButton ID="lnkDeleteFront" runat="server" Text="Delete Image" TabIndex="132"
                                            OnClientClick="return lnkDeleteFront_OnClientClick(this);"></asp:LinkButton>
                                    </td>
                                    <td id="tdLookupImage" width="130px">
                                        <asp:LinkButton ID="btnLookUpFront" runat="server" Text="Lookup Image" SkinID="lnktxt"
                                            TabIndex="133" OnClientClick="return btnLookUpFront_OnClientClick(this);"></asp:LinkButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td id ="tdlblInsBackImage" runat="server">
                                        <asp:Label ID="lblInsBackImage" runat="server" Text="ID Back"></asp:Label>
                                    </td>
                                    <td id="tdImgBack" valign="top" runat="server" style="display: none">
                                        <telerik:RadTextBox ID="rtbInsBackDesc" runat="server" MaxLength="60" Width="170px">
                                        </telerik:RadTextBox>
                                        <asp:ImageButton ID="imgbtnBackCancel" ImageUrl="~/Picture/cancel.GIF" ToolTip="Cancel"
                                            Style="vertical-align: middle" runat="server" OnClientClick="return imgbtnBackCancel_OnClientClick(this);" />
                                    </td>
                                    <td id="tdBackAsync" runat="server">
                                        <div align="left" id="div1">
                                            <span id="span1" style="white-space: nowrap;">
                                                <telerik:RadAsyncUpload ID="rauInsBackImage" runat="server" MaxFileSize="4096000"
                                                    DisablePlugins="true" TabIndex="134" MaxFileInputsCount="1" OnClientValidationFailed="InsBackValidationFailed"
                                                    Width="150px" Localization-Remove="" OnClientFileUploaded="InsBackFileUploaded"
                                                    OnClientFileUploadRemoved="rauInsBackImage_OnClientFileUploadRemoved" Localization-Select="Add Image"
                                                    Style="background: none;" EnableFileInputSkinning="false" onkeydown="return ChkKeyStroke(event)">
                                                </telerik:RadAsyncUpload>
                                                <asp:ImageButton ID="ImageButton1" runat="server" ImageUrl="~/Picture/Update.gif"
                                                    OnClientClick="return imgBtn_OnClientClick()" Style="display: none;" ImageAlign="Middle"
                                                    ToolTip="Save" />
                                            </span>
                                        </div>
                                    </td>
                                    <td id="tdDelBack" runat="server" width="100px" style="display: none;">
                                        <asp:LinkButton ID="lnkDeleteBack" runat="server" Text="Delete Image" OnClientClick="return lnkDeleteBack_OnClientClick(this);"
                                            TabIndex="135" SkinID="lnktxt"></asp:LinkButton>
                                    </td>
                                    <td id="tdLookupBack" runat="server">
                                        <asp:LinkButton ID="btnLookUpBack" runat="server" Text="Lookup Image" SkinID="lnktxt"
                                            TabIndex="136" OnClientClick="return btnLookUpBack_OnClientClick(this);"></asp:LinkButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Button ID="btnEditUpload" runat="server" Text="Upload Image" Style="display: none;" />
                                    </td>
                                </tr>
                            </table>
                             <table width="100%">
                                        <tr>
                                            <td style="width: 40px">
                                                <asp:Label ID="lbleditNotes" runat="server" Text="Notes"> </asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbNotes" runat="server"
                                                    TextMode="MultiLine" Height="50px" Width="1135px" TabIndex="137" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    MaxLength="2000"  onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                            <table>
                                <tr>
                                    <td style="width: 300px">
                                    </td>
                                    <td id="tdChkComplete" runat="server" valign="top" style="width: 100px">
                                        <asp:CheckBox ID="chkComplete" runat="server" Text="  Complete  " TextAlign="Right"
                                            onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                    </td>
                                    <td id="tdUpdateCancel" runat="server">
                                        <asp:ImageButton ID="rtbUpdate" CommandName="Update" runat="server" Text="Update"
                                            TabIndex="138" ToolTip="Update" ImageUrl="~/Picture/Update.gif" OnClientClick="return Update_Click(this)"
                                            ValidationGroup="vgUpdatePayerid"></asp:ImageButton>
                                        <asp:ImageButton ID="imgBtnEditCancel" CommandName="Cancel" runat="server" Text="Cancel"
                                            TabIndex="139" ToolTip="Cancel" ImageUrl="~/Picture/Cancel.gif" OnClientClick="return imgBtnEditCancel_OnClientClick(this);">
                                        </asp:ImageButton>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
                <table id="tblInsInsert" runat="server">
                    <tr>
                        <td>
                            <table width="100%">
                                <tr>
                                    <td>
                                        <fieldset>
                                            <legend>
                                                <asp:Label ID="lblCarrierInfoInsert" Text="[ Carrier Info ]" runat="server"></asp:Label>
                                            </legend>
                                            <table>
                                                <tr>
                                                    <td style="width: 50px" valign="top">
                                                        <asp:Label ID="lblInsCarrierInsert" runat="server" Text="Carrier"></asp:Label>
                                                    </td>
                                                    <td style="width: 250px" valign="top">
                                                        <telerik:RadTextBox ID="rtbInsInsuranceInsert" Style="text-transform: uppercase;"
                                                            TabIndex="200" MaxLength="60" Width="180px" runat="server" Enabled="false" onkeydown="PreventBackSpaceTemp(this, event);">
                                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblInsImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <asp:ImageButton ID="imgSearchRecord" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            ToolTip="Search Carrier Info" OnClientClick="return imgSearchInsurance_OnClientClick(this)"
                                                            Width="18px" Height="18px" />
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvInsurancecarrier" runat="server" ControlToValidate="rtbInsInsuranceInsert"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Carrier" ValidationGroup="vgInsert"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 100px" valign="top">
                                                        <asp:Label ID="lblInstAddress1" runat="server" Text="Address1"></asp:Label>
                                                    </td>
                                                    <td style="width: 200px" valign="top">
                                                        <telerik:RadTextBox ID="rtbInsAddress1Insert" Style="text-transform: uppercase;"
                                                            MaxLength="60" TabIndex="201" ClientEvents-OnKeyPress="RestrictEnterKey" Enabled="false"
                                                            runat="server">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblEditCarAddress1" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvEditCarAddress1" runat="server" ControlToValidate="rtbInsAddress1Insert"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Address1" ValidationGroup="vgInsert"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 100px" valign="top">
                                                        <asp:Label ID="lblInsAddress2" onKeyDown="preventBackspace();" runat="server" Text="Address2"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbInsAddress2Insert" Style="text-transform: uppercase;"
                                                            MaxLength="40" Enabled="false" TabIndex="202" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            runat="server">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblInsCityInsert" onKeyDown="preventBackspace();" runat="server" Text="City"> </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbInsCityInsert" Style="text-transform: uppercase;" runat="server"
                                                            TabIndex="203" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" Enabled="false"
                                                            Width="150px">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblReqInsCity" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvInsCity" runat="server" ControlToValidate="rtbInsCityInsert"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter City" ValidationGroup="vgInsert"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblInsStateInsert" runat="server" Text="State"> </asp:Label>
                                                    </td>
                                                    <td valign="top">                                                     
                                                        <telerik:RadComboBox ID="rcbInsStateInsert" runat="server" DataSourceID="sdsInsState"
                                                                                DataValueField="payroll_state_id" OnClientKeyPressing="OnClientKeyPressing" AppendDataBoundItems="true"
                                                                                DataTextField="primary_state" MarkFirstMatch="true" TabIndex="204" DropDownWidth="300px"
                                                                                Width="50px" Enabled="false" OnClientDropDownClosed="rcbEditPrimState_OnClientDropDownClosed" EmptyMessage=" ">
                                                                                <HeaderTemplate>
                                                                                    <table>
                                                                                        <tr>
                                                                                            <td align="left" valign="top" style="width: 100px">
                                                                                                <asp:Label ID="lblInsStateCode" runat="server" Text="Code"></asp:Label>
                                                                                            </td>
                                                                                            <td align="left" valign="top" style="width: 300px">
                                                                                                <asp:Label ID="lblInsStateName" runat="server" Text="Name"></asp:Label>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </HeaderTemplate>
                                                                                <ItemTemplate>
                                                                                    <table>
                                                                                        <tr>
                                                                                            <td align="left" valign="top" style="width: 100px">
                                                                                                <asp:Label ID="lblInsStateCode" runat="server" SkinID="NoBold" Text='<%#Eval("primary_state")%>'></asp:Label>
                                                                                            </td>
                                                                                            <td align="left" valign="top" style="width: 300px">
                                                                                                <asp:Label ID="lblInsStateName" runat="server" SkinID="NoBold" Text='<%#Eval("state_name")%>'></asp:Label>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </ItemTemplate>
                                                                            </telerik:RadComboBox>
                                                        <asp:Label ID="lblInsCarState" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvInsState" runat="server" ControlToValidate="rcbInsStateInsert"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter State" ValidationGroup="vgInsert"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblInsZip" runat="server" Text="Zip"> </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbInsZipInsert" Style="text-transform: uppercase;" MaxLength="10"
                                                            ClientEvents-OnKeyPress="ZipRestrictEnterKey" Width="150px" TabIndex="205" runat="server"
                                                            Enabled="false">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblReqInsZip" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvInsZip" runat="server" ControlToValidate="rtbInsZipInsert"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Zip" ValidationGroup="vgInsert"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                                <tr id="trInsPayerID" runat="server">
                                                    <td width="110px" valign="top">
                                                        <asp:Label ID="lblInsExtCarID" runat="server" Text="External Car ID"> </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbInsExtCarID" runat="server" Style="text-transform: uppercase;"
                                                            Width="150px" ReadOnly="true" onKeyDown="PreventBackSpaceTemp(this, event);"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="206" MaxLength="20">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </fieldset>
                                    </td>
                                </tr>
                            </table>
                            <table width="100%">
                                <tr>
                                    <td>
                                        <fieldset>
                                            <legend>
                                                <asp:Label ID="lblInsPolicyInfo" Text="[ Policy Info ]" runat="server"></asp:Label>
                                            </legend>
                                            <table>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblInsEmployer" runat="server" Text="Employer"> </asp:Label>
                                                    </td>
                                                    <td style="width: 250px" valign="top">
                                                        <telerik:RadTextBox ID="rtbInsEmployer" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            ReadOnly="false" TabIndex="208" Style="text-transform: uppercase;" MaxLength="60"
                                                            runat="server" Width="200px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 110px" valign="top">
                                                        <asp:Label ID="lblInsPriority" runat="server" Text="Priority"></asp:Label>
                                                    </td>
                                                    <td style="width: 200px" valign="top">
                                                        <telerik:RadComboBox ID="rcbInsInsCategory" TabIndex="209" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="" Value="" />
                                                                <telerik:RadComboBoxItem Text="PRIMARY" Value="PRIMARY" />
                                                                <telerik:RadComboBoxItem Text="SECONDARY" Value="SECONDARY" />
                                                                <telerik:RadComboBoxItem Text="TERTIARY" Value="TERTIARY" />
                                                                <telerik:RadComboBoxItem Text="QUARTENARY" Value="QUARTENARY" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblInsReqIns" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvInsPriority" runat="server" Display="Dynamic"
                                                            ControlToValidate="rcbInsInsCategory" ForeColor="Red" ErrorMessage="Please select Priority"
                                                            ValidationGroup="vgInsert"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 100px" valign="top">
                                                        <asp:Label ID="lblInsPolicy" runat="server" Text="Policy"></asp:Label>
                                                    </td>
                                                    <td style="width: 200px" valign="top">
                                                        <telerik:RadTextBox ID="rtbInsPolicy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="210" Style="text-transform: uppercase;" MaxLength="30" runat="server">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblReqInsPolicy" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvInsPolicy" runat="server" ControlToValidate="rtbInsPolicy"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Policy" ValidationGroup="vgInsert"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 100px" valign="top">
                                                        <asp:Label ID="lblInsGroup" runat="server" Text="Group"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbInsGroup" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="30"
                                                            TabIndex="211" Style="text-transform: uppercase;" runat="server">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:CheckBox ID="chkInsCounsCarrier" Text="Counseling Carrier?" runat="server" TabIndex="212"
                                                            onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblInsEffDate" runat="server" Text="Eff Date"> </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpInsertEffDate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                            Width="110px" MaxDate="3000-01-01">
                                                            <DateInput ID="effDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="213" LabelWidth="40%">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblReqInsEffdate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvInsEffdate" runat="server" ControlToValidate="rdpInsertEffDate"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Eff Date " ValidationGroup="vgInsert"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblInsExpiration" runat="server" Text="Exp Date"> </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpInsExpDate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                            Width="110px" MaxDate="3000-01-01">
                                                            <DateInput ID="DateInput2" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="214" LabelWidth="40%">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        </br>
                                                        <asp:CompareValidator ID="cmpExp" runat="server" ControlToValidate="rdpInsExpDate"
                                                            Display="Dynamic" ForeColor="Red" ControlToCompare="rdpInsertEffDate" ValidationGroup="vgInsert"
                                                            ErrorMessage="Exp date should be greater than Eff date" Operator="GreaterThanEqual"></asp:CompareValidator>
                                                    </td>
                                                    <tr>
                                                        <td>
                                                        </td>
                                                        <td valign="top">
                                                            <asp:CheckBox ID="chkInsAuth" Text="Pre Auth Required?" runat="server" TabIndex="215"
                                                                onkeydown="return CheckBox_OnKeyDown(this, event);" Checked="true" />
                                                        </td>
                                                        <td colspan="2" valign="top">
                                                            <asp:CheckBox ID="chkInsReff" Text="Referal Required?" runat="server" TabIndex="216"
                                                                onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                                        </td>
                                                    </tr>
                                                </tr>
                                            </table>
                                        </fieldset>
                                    </td>
                                </tr>
                            </table>
                            <table width="100%">
                                <tr>
                                    <td>
                                        <fieldset>
                                            <legend>
                                                <asp:Label ID="lblInsertPhone" Text="[ Phone Number ]" runat="server"></asp:Label>
                                            </legend>
                                            <table>
                                                <tr>
                                                    <td width="110px" valign="top">
                                                        <asp:Label ID="lblInsertCarrPhone" runat="server" Text="Benefit">
                                                        </asp:Label>
                                                    </td>
                                                    <td width="250px" valign="top">
                                                        <telerik:RadTextBox ID="rtbInsCarrPhone" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            Width="160px" TabIndex="217">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td width="100px" valign="top">
                                                        <asp:Label ID="lblInsertStatusPhone" runat="server" Text="Status">
                                                        </asp:Label>
                                                    </td>
                                                    <td width="200px" valign="top">
                                                        <telerik:RadTextBox ID="rtbInsStatusPhone" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            Width="160px" TabIndex="218">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td width="100px" valign="top">
                                                        <asp:Label ID="lblInsAuthNo" runat="server" Text="Pre Auth">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbInsAuthorization" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            Width="160px" TabIndex="219">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </fieldset>
                                    </td>
                                </tr>
                            </table>
                            <table width="100%">
                                <tr>
                                    <td>
                                        <fieldset>
                                            <legend>
                                                <asp:Label ID="lblInsSubscriber" Text="[ Subscriber Info ]" runat="server"></asp:Label>
                                            </legend>
                                            <table>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblstu" runat="server" Text="Stu rel to Ins"> </asp:Label>
                                                    </td>
                                                    <td style="width: 250px" valign="top">
                                                        <telerik:RadComboBox ID="rcbInsRel" runat="server" SkinID="NoBold" TabIndex="220"
                                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" OnClientSelectedIndexChanged="rcbInsRel_OnClientSelectedIndexChanged"
                                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="" Value="" />
                                                                <telerik:RadComboBoxItem Text="SELF" Value="SELF" />
                                                                <telerik:RadComboBoxItem Text="SPOUSE" Value="SPOUSE" />
                                                                <telerik:RadComboBoxItem Text="CHILD" Value="CHILD" />
                                                                <telerik:RadComboBoxItem Text="OTHER" Value="OTHER" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblReqInsReltoIns" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvInsReltoIns" runat="server" ControlToValidate="rcbInsRel"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Stu rel to Ins"
                                                            ValidationGroup="vgInsert"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 100px" valign="top">
                                                        <asp:Label ID="lblInsFirstName" runat="server" Text="FirstName"></asp:Label>
                                                    </td>
                                                    <td style="width: 200px" valign="top">
                                                        <telerik:RadTextBox ID="rtbInsInsFirstName" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="221" Style="text-transform: uppercase;" MaxLength="60" runat="server"
                                                            SkinID="NoBold">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblReqSubFrst" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvInsSubFrst" runat="server" ControlToValidate="rtbInsInsFirstName"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter First Name" ValidationGroup="vgInsert"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 100px" valign="top">
                                                        <asp:Label ID="lblInsLastName" runat="server" Text="LastName"></asp:Label>
                                                    </td>
                                                    <td style="width: 200px" valign="top">
                                                        <telerik:RadTextBox ID="rtbInsLastName" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="222" Style="text-transform: uppercase;" MaxLength="60" runat="server"
                                                            SkinID="NoBold">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblReqSubLast" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvSubLast" runat="server" ControlToValidate="rtbInsLastName"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Last Name" ValidationGroup="vgInsert"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 130px" valign="top">
                                                        <asp:Label ID="lblInsID" runat="server" Text="SSN"></asp:Label>
                                                    </td>
                                                    <td style="width: 250px" valign="top">
                                                        <telerik:RadTextBox ID="rtbInsssn" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20"
                                                            TabIndex="223" Style="text-transform: uppercase;" runat="server" SkinID="NoBold">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblInsGender" runat="server" Text="Gender"> </asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbInsGender" runat="server" Width="80px" TabIndex="224"
                                                            HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select"
                                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="Male" Value="M" />
                                                                <telerik:RadComboBoxItem Text="Female" Value="F" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblInsGenderStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </br>
                                                        <asp:RequiredFieldValidator ID="rfvInsGender" runat="server" ControlToValidate="rcbInsGender"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Gender" ValidationGroup="vgInsert"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblInsDOB" runat="server" Text="DOB"> </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpInsertPrimaryDOB" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                            Width="110px" MaxDate="3000-01-01">
                                                            <DateInput ID="diDOB" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" LabelWidth="40%" TabIndex="225">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblInsSubAdd1" runat="server" Text="Address 1"> </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbInsAdd1" ClientEvents-OnKeyPress="RestrictEnterKey" SkinID="NoBold"
                                                            TabIndex="226" Style="text-transform: uppercase;" runat="server" MaxLength="60">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblInsSubAdd2" runat="server" Text="Address 2"> </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbInsAdd2" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server"
                                                            TabIndex="227" Style="text-transform: uppercase;" MaxLength="60" SkinID="NoBold">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblInsSubCity" runat="server" Text="City"> </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbInsPrimCity" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="228" Style="text-transform: uppercase;" MaxLength="40" SkinID="NoBold">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblInsSubState" runat="server" Text="State"> </asp:Label>
                                                    </td>
                                                    <td colspan="3" valign="top">                                                       
                                                        <telerik:RadComboBox ID="rcbInsPrimState" runat="server" DataSourceID="sdsInsState"
                                                                    DataValueField="payroll_state_id" OnClientKeyPressing="OnClientKeyPressing" AppendDataBoundItems="true"
                                                                    DataTextField="primary_state" MarkFirstMatch="true" 
                                                                    TabIndex="229" DropDownWidth="300px" EmptyMessage=" "
                                                                    Width="50px" OnClientDropDownClosed="rcbEditPrimState_OnClientDropDownClosed">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" valign="top" style="width: 100px">
                                                                                    <asp:Label ID="lblInsSubStateCode" runat="server" Text="Code"></asp:Label>
                                                                                </td>
                                                                                <td align="left" valign="top" style="width: 300px">
                                                                                    <asp:Label ID="lblInsSubStateName" runat="server" Text="Name"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" valign="top" style="width: 100px">
                                                                                    <asp:Label ID="lblInsSubStateCode" runat="server" SkinID="NoBold" Text='<%#Eval("primary_state")%>'></asp:Label>
                                                                                </td>
                                                                                <td align="left" valign="top" style="width: 300px">
                                                                                    <asp:Label ID="lblInsSubStateName" runat="server" SkinID="NoBold" Text='<%#Eval("state_name")%>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                        <asp:Label ID="lblZip" runat="server" Text="Zip"> </asp:Label>
                                                        <telerik:RadTextBox ID="rtbInsZipIns" runat="server" ClientEvents-OnKeyPress="ZipRestrictEnterKey"
                                                            Width="86px" TabIndex="230" Style="text-transform: uppercase;" SkinID="NoBold"
                                                            MaxLength="10">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </fieldset>
                                    </td>
                                </tr>
                            </table>
                            <table id="tblInsUpload" runat="server">
                                <tr>
                                    <td>
                                        <asp:Label ID="lblIAttachInsFrontImage" runat="server" Text="ID Front"></asp:Label>
                                    </td>
                                    <td id="tdIImgFront" valign="top" runat="server" style="display: none;">
                                        <telerik:RadTextBox ID="rtbIInsFrontDesc" runat="server" MaxLength="60" Width="170px">
                                        </telerik:RadTextBox>
                                        <asp:ImageButton ID="imgbtnIFrontCancel" ImageUrl="~/Picture/cancel.GIF" ToolTip="Cancel"
                                            Style="vertical-align: middle" runat="server" OnClientClick="return imgbtnIFrontCancel_OnClientClick(this);" />
                                    </td>
                                    <td id="tdIFrontAsync" runat="server">
                                        <div align="left" id="divIUpload">
                                            <span id="spanIUpload" style="white-space: nowrap;">
                                                <telerik:RadAsyncUpload ID="rauIInsFrontImage" runat="server" MaxFileSize="4096000"
                                                    DisablePlugins="true" MaxFileInputsCount="1" OnClientValidationFailed="InsIFrontValidationFailed"
                                                    TabIndex="231" Width="150px" Localization-Remove="" OnClientFileUploaded="InsIFrontFileUploaded"
                                                    OnClientFileUploadRemoved="rauIInsFrontImage_OnClientFileUploadRemoved" Localization-Select="Add Image"
                                                    Style="background: none;" EnableFileInputSkinning="false" onkeydown="return ChkKeyStroke(event)">
                                                </telerik:RadAsyncUpload>
                                            </span>
                                        </div>
                                    </td>
                                    <td width="130px">
                                        <asp:LinkButton ID="btnILookUpFront" runat="server" Text="Lookup Image" SkinID="lnktxt"
                                            TabIndex="232" OnClientClick="return btnLookUpFront_OnClientClick(this);"></asp:LinkButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblIInsBackImage" runat="server" Text="ID Back"></asp:Label>
                                    </td>
                                    <td id="tdIImgBack" valign="top" runat="server" style="display: none">
                                        <telerik:RadTextBox ID="rtbIInsBackDesc" runat="server" MaxLength="60" Width="170px">
                                        </telerik:RadTextBox>
                                        <asp:ImageButton ID="imgbtnIBackCancel" ImageUrl="~/Picture/cancel.GIF" ToolTip="Cancel"
                                            Style="vertical-align: middle" runat="server" OnClientClick="return imgbtnIBackCancel_OnClientClick(this);" />
                                    </td>
                                    <td id="tdIBackAsync" runat="server">
                                        <div align="left">
                                            <span style="white-space: nowrap;">
                                                <telerik:RadAsyncUpload ID="rauIInsBackImage" runat="server" MaxFileSize="4096000"
                                                    DisablePlugins="true" TabIndex="233" MaxFileInputsCount="1" OnClientValidationFailed="InsIBackValidationFailed"
                                                    Width="150px" Localization-Remove="" OnClientFileUploaded="InsIBackFileUploaded"
                                                    OnClientFileUploadRemoved="rauIInsBackImage_OnClientFileUploadRemoved" Localization-Select="Add Image"
                                                    Style="background: none;" EnableFileInputSkinning="false" onkeydown="return ChkKeyStroke(event)">
                                                </telerik:RadAsyncUpload>
                                            </span>
                                        </div>
                                    </td>
                                    <td>
                                        <asp:LinkButton ID="btnILookUpBack" runat="server" Text="Lookup Image" SkinID="lnktxt"
                                            TabIndex="234" OnClientClick="return btnLookUpBack_OnClientClick(this);"></asp:LinkButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Button ID="btnInsUpload" runat="server" Text="Upload Image" Style="display: none;" />
                                    </td>
                                </tr>
                            </table>
                            <table id="tblIDocScanUpload" runat="server" style="display: none">
                                <tr>
                                    <td style="width: 122px">
                                        <telerik:RadBinaryImage runat="server" ID="rbiIFrontImage" AutoAdjustImageControlSize="false"
                                            Height="80px" Width="120px"></telerik:RadBinaryImage>
                                        <%--<telerik:RadToolTip runat="server" ID="rttIFront" TargetControlID="rbiIFrontImage"
                                            HideEvent="ManualClose" Position="Center">
                                            <telerik:RadBinaryImage runat="server" ID="rbiIFrontImageTooltip" />
                                        </telerik:RadToolTip>--%>
                                    </td>
                                    <td>
                                        <asp:LinkButton ID="lnkIShowFrontImage" runat="server" Text="Show Front Image" OnClientClick="return ShowFrontImage_OnClientClick(this);"></asp:LinkButton>
                                    </td>
                                    <td style="padding-left: 12px; width: 122px">
                                        <telerik:RadBinaryImage runat="server" ID="rbiIBackImage" AutoAdjustImageControlSize="false"
                                            Height="80px" Width="120px"></telerik:RadBinaryImage>
                                        <%--<telerik:RadToolTip runat="server" ID="rttIBack" TargetControlID="rbiIBackImage"
                                            HideEvent="ManualClose" Position="Center">
                                            <telerik:RadBinaryImage runat="server" ID="rbiIBackImageTooltip" />
                                        </telerik:RadToolTip>--%>
                                    </td>
                                    <td>
                                        <asp:LinkButton ID="lnkIShowBackImage" runat="server" Text="Show Back Image" OnClientClick="return ShowBackImage_OnClientClick(this);"></asp:LinkButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="left" colspan="2">
                                        <asp:CheckBox ID="chkSelIFrontImage" runat="server" Text="Add Front Image" TextAlign="Right"
                                            onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                    </td>
                                    <td style="padding-left: 12px" align="left" colspan="2">
                                        <asp:CheckBox ID="chkSelIBackImage" runat="server" Text="Add Back Image" TextAlign="Right"
                                            onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                    </td>
                                </tr>
                            </table>
                            <table>
                                        <tr>
                                            <td style="width: 40px">
                                                <asp:Label ID="lblEmptyNotes" runat="server" Text="Notes"> </asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbEmptyNotes" runat="server" 
                                                    TextMode="MultiLine" Height="50px" TabIndex="138" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    MaxLength="2000" Width="1045px">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                            <table>
                                <tr id="tdCheckComplete" runat="server">
                                    <td style="width: 300px">
                                    </td>                                   
                                    <td valign="top" style="width: 100px">
                                        <asp:CheckBox ID="chkInsComplete" runat="server" Text="Complete" TextAlign="Right"
                                            onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                    </td>                                          
                                    <td align="center" valign="top" id="tdSaveCancel" runat="server">
                                        <asp:ImageButton ID="rtbInsert" CommandName="PerformInsert" ToolTip="Insert" ImageUrl="~/Picture/Update.gif"
                                            OnClientClick="return Insert_Click(this)" TabIndex="235" runat="server" ValidationGroup="vgInsert" />
                                        <asp:ImageButton ID="imgbtnInsertCancel" CommandName="Cancel" ToolTip="Cancel" ImageUrl="~/Picture/Cancel.gif"
                                            TabIndex="236" runat="server" OnClientClick="return imgbtnInsertCancel_OnClientClick(this);" />
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblError" runat="server"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
                <telerik:RadWindow ID="rwCarrierName" runat="server" KeepInScreenBounds="true" Width="950px"
                    Title="Carrier Info" Modal="true" Height="335px" Behaviors="Close, Move" VisibleStatusbar="false"
                    DestroyOnClose="true">
                    <ContentTemplate>
                        <table width="100%">
                            <tr>
                                <td>
                                    <fieldset>
                                        <legend>
                                            <asp:Label ID="lblCarrierInfoCli" Text="[ Carrier Info - BlueOcean ]" runat="server"></asp:Label>
                                        </legend>
                                        <table>
                                            <tr>
                                                <td style="width: 100px">
                                                    <asp:Label ID="lblBOInsCarrierCli" runat="server" Text="Carrier"></asp:Label>
                                                </td>
                                                <td colspan="5" style="width: 250px">
                                                    <telerik:RadTextBox ID="rtbBOInsInsuranceCli" Style="text-transform: uppercase;"
                                                        TabIndex="600" MaxLength="60" Width="530px" runat="server" ReadOnly="true" Enabled="true"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 100px">
                                                    <asp:Label ID="lblBOInstAddress1Cli" runat="server" Text="Address1"></asp:Label>
                                                </td>
                                                <td style="width: 200px">
                                                    <telerik:RadTextBox ID="rtbBOInsAddress1Cli" Style="text-transform: uppercase;" MaxLength="60"
                                                        Width="200px" ReadOnly="true" TabIndex="601" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Enabled="true" runat="server">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 100px">
                                                    <asp:Label ID="lblBOInsAddress2Cli" onKeyDown="preventBackspace();" runat="server"
                                                        Text="Address2"></asp:Label>
                                                </td>
                                                <td style="width: 205px">
                                                    <telerik:RadTextBox ID="rtbBOInsAddress2Cli" Style="text-transform: uppercase;" MaxLength="40"
                                                        Width="195px" Enabled="true" TabIndex="602" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        runat="server" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblBOInsCityCli" onKeyDown="preventBackspace();" runat="server" Text="City"> </asp:Label>
                                                </td>
                                                <td style="width: 200px">
                                                    <telerik:RadTextBox ID="rtbBOInsCityCli" Style="text-transform: uppercase;" runat="server"
                                                        TabIndex="603" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true"
                                                        Width="190px">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblBOInsStateCli" runat="server" Text="State"> </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbBOInsStateCli" Style="text-transform: uppercase;" MaxLength="2"
                                                        TabIndex="604" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" ReadOnly="true"
                                                        Width="60px" Text="">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblBOInsZipCli" runat="server" Text="Zip"> </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbBOInsZipCli" Style="text-transform: uppercase;" MaxLength="10"
                                                        ReadOnly="true" Width="200px" TabIndex="605" runat="server" Text="">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </fieldset>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <fieldset>
                                        <legend>
                                            <asp:Label ID="lblSMCInsHeadCli" Text="[ Softcare Mapped Carrier ]" runat="server"></asp:Label>
                                        </legend>
                                        <table>
                                            <tr>
                                                <td style="width: 100px">
                                                    <asp:Label ID="lblSMCInsCli" runat="server" Text="Carrier"></asp:Label>
                                                </td>
                                                <td colspan="5" style="width: 250px">
                                                    <telerik:RadTextBox ID="rtbSMCInsCli" Style="text-transform: uppercase;" TabIndex="600"
                                                        MaxLength="60" Width="530px" runat="server" ReadOnly="true" Enabled="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 100px">
                                                    <asp:Label ID="lblSMCInsAddressCli" runat="server" Text="Address1"></asp:Label>
                                                </td>
                                                <td style="width: 200px">
                                                    <telerik:RadTextBox ID="rtbSMCInsAddressCli" Style="text-transform: uppercase;" MaxLength="60"
                                                        Width="200px" ReadOnly="true" TabIndex="601" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Enabled="true" runat="server">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 100px">
                                                    <asp:Label ID="lblSMCInsAddress2Cli" onKeyDown="preventBackspace();" runat="server"
                                                        Text="Address2"></asp:Label>
                                                </td>
                                                <td style="width: 205px">
                                                    <telerik:RadTextBox ID="rtbSMCInsAddress2Cli" Style="text-transform: uppercase;"
                                                        MaxLength="40" Enabled="true" TabIndex="602" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        runat="server" Width="195px" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblSMCInsCityCli" onKeyDown="preventBackspace();" runat="server" Text="City"> </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbSMCInsCityCli" Style="text-transform: uppercase;" runat="server"
                                                        TabIndex="603" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true"
                                                        Width="190px">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblSMCInsStateCli" runat="server" Text="State"> </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbSMCInsStateCli" Style="text-transform: uppercase;" MaxLength="2"
                                                        TabIndex="604" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" ReadOnly="true"
                                                        Width="60px" Text="">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblSMCInsZipCli" runat="server" Text="Zip"> </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbSMCInsZipCli" Style="text-transform: uppercase;" MaxLength="10"
                                                        ReadOnly="true" Width="200px" TabIndex="605" runat="server" Text="">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td colspan="6" align="center">
                                                    <asp:Label ID="lblNoSMCInsMapCli" runat="server" ForeColor="Red"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </fieldset>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <fieldset>
                                        <legend>
                                            <asp:Label ID="lblLocalInsCarHeadCli" Text="[ Local Carrier ]" runat="server"></asp:Label>
                                        </legend>
                                        <table>
                                            <tr>
                                                <td style="width: 100px">
                                                    <asp:Label ID="lblLocalInsCarCli" runat="server" Text="Carrier"></asp:Label>
                                                </td>
                                                <td colspan="5" style="width: 250px">
                                                    <telerik:RadTextBox ID="rtbLocalInsCarCli" Style="text-transform: uppercase;" TabIndex="600"
                                                        MaxLength="60" Width="530px" runat="server" ReadOnly="true" Enabled="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 100px">
                                                    <asp:Label ID="lblLocalInsCarAdd1Cli" runat="server" Text="Address1"></asp:Label>
                                                </td>
                                                <td style="width: 200px">
                                                    <telerik:RadTextBox ID="rtbLocInsCarAdd1Cli" Style="text-transform: uppercase;" MaxLength="60"
                                                        Width="200px" ReadOnly="true" TabIndex="601" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Enabled="true" runat="server">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 100px">
                                                    <asp:Label ID="lblLocInsCarAdd2Cli" onKeyDown="preventBackspace();" runat="server"
                                                        Text="Address2"></asp:Label>
                                                </td>
                                                <td style="width: 205px">
                                                    <telerik:RadTextBox ID="rtbLocCarInsAdd2Cli" Style="text-transform: uppercase;" MaxLength="40"
                                                        Width="195px" Enabled="true" TabIndex="602" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        runat="server" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblLocInsCarCity" onKeyDown="preventBackspace();" runat="server" Text="City"> </asp:Label>
                                                </td>
                                                <td style="width: 200px">
                                                    <telerik:RadTextBox ID="rtbLocCarInsCityCli" Style="text-transform: uppercase;" runat="server"
                                                        TabIndex="603" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true"
                                                        Width="190px">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblLocCarInsStateCli" runat="server" Text="State"> </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbLocCarInsStateCli" Style="text-transform: uppercase;"
                                                        MaxLength="2" TabIndex="604" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server"
                                                        ReadOnly="true" Width="60px" Text="">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblLocInsCarZipCli" runat="server" Text="Zip"> </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbLocCarInsZipCli" Style="text-transform: uppercase;" MaxLength="10"
                                                        ReadOnly="true" Width="200px" TabIndex="605" runat="server" Text="">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </fieldset>
                                </td>
                            </tr>
                        </table>
                    </ContentTemplate>
                </telerik:RadWindow>
                <telerik:RadWindow KeepInScreenBounds="true" ID="rwImageDetails" Behaviors="Close, Move"
                    OnClientShow="rwImageDetails_OnClientShow" VisibleStatusbar="false" DestroyOnClose="true"
                    runat="server" Modal="true" Width="740px" CenterIfModal="true">
                    <ContentTemplate>
                        <table id="tblImageDetails" runat="server" width="100%">
                            <tr>
                                <td width="100%">
                                    <telerik:RadGrid ID="rgRwImgDetails" runat="server" AutoGenerateColumns="false" Width="100%"
                                        HeaderStyle-HorizontalAlign="Center" PageSize="100" AllowSorting="false">
                                        <ClientSettings ClientEvents-OnCommand="function(){}" ClientEvents-OnRowDataBound="rgRwImgDetails_OnRowDataBound">
                                            <Selecting AllowRowSelect="True" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        </ClientSettings>
                                        <MasterTableView Width="100%" ClientDataKeyNames="att_id" DataKeyNames="att_id">
                                            <Columns>
                                                <telerik:GridTemplateColumn HeaderText="" UniqueName="lnkViewImage">
                                                    <ClientItemTemplate>
                                                    <a id="aViewDown" runat="server" style="color: Blue; cursor: pointer;">View</a>
                                                    </ClientItemTemplate>
                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="20%" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="20%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn HeaderText="Download Date" DataField="DownloadDate" UniqueName="DownloadDate">
                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="20%" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="20%" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="File Name" DataField="file_name" UniqueName="FileName">
                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="50%" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="left" Font-Bold="false" Width="50%" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="att_id" DataField="att_id" UniqueName="att_id"
                                                    Display="false">
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                    </ContentTemplate>
                </telerik:RadWindow>
                <telerik:RadWindow KeepInScreenBounds="true" ID="rwDownload" Title="Downloaded Image"
                    OnClientShow="rwDownload_OnClientShow" Opacity="100" VisibleStatusbar="false"
                    DestroyOnClose="true" runat="server" Modal="true" Width="740px" EnableShadow="true"
                    OnClientClose="rwDownload_OnClientClose">
                    <ContentTemplate>
                        <table id="tblDownload" runat="server" width="100%">
                            <tr>
                                <td width="100%">
                                    <telerik:RadGrid ID="rgDownload" runat="server" AutoGenerateColumns="false" AllowSorting="false"
                                        PageSize="100" Width="100%">
                                        <ClientSettings ClientEvents-OnRowSelected="rgDownload_OnRowSelected" ClientEvents-OnCommand="function(){}"
                                            ClientEvents-OnRowDataBound="rgDownload_OnRowDataBound" ClientEvents-OnRowSelecting="rgDownload_OnRowSelecting">
                                            <Selecting AllowRowSelect="true"/>
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        </ClientSettings>
                                        <MasterTableView Width="100%" ClientDataKeyNames="edi_ext_img_id,att_id,file_name,description">
                                            <Columns>
                                                <telerik:GridClientSelectColumn Text="Sel?" UniqueName="selectRow">
                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="5%" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="5%" />
                                                </telerik:GridClientSelectColumn>
                                                <telerik:GridBoundColumn HeaderText="Received Date" DataField="DownloadDate">
                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="20%" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="20%" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Description" DataField="description">
                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="64%" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="left" Font-Bold="false" Width="64%" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn HeaderText="" UniqueName="lbView">
                                                    <ClientItemTemplate>
                                                    <a id="aViewDown" runat="server" style="color: Blue; cursor: pointer;">View</a>
                                                    </ClientItemTemplate>
                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="10%" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="10%" />
                                                </telerik:GridTemplateColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                    </ContentTemplate>
                </telerik:RadWindow>
               <telerik:RadWindow ID="rwInsInfoVOIHistory" Title="View History" runat="server" Width="1000px"
                    Height="400px" Behaviors="Close, Move, Resize" Modal="true" VisibleStatusbar="false"
                    EnableShadow="true" Opacity="100" KeepInScreenBounds="true" OnClientShow="rwInsInfoVOIHistory_OnClientShow">
                    <ContentTemplate>
                        <table id="tblInsInfoVOIHistory" runat="server">
                            <tr>
                                <td>
                                    <asp:HiddenField ID="hfInsInfoHisEDIWorkQueID" runat="server" />
                                    <telerik:RadGrid ID="rgInsInfoVOIHistory" runat="server" AutoGenerateColumns="false"
                                        AllowSorting="false" Width="100%" PageSize="10" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                        PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="10">
                                        <ClientSettings>
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <ClientEvents OnCommand="rgInsInfoVOIHistory_OnCommand" OnRowDataBound="rgInsInfoVOIHistory_OnRowDataBound"
                                                OnGridCreated="rgInsInfoVOIHistory_GridCreated" OnRowSelected="rgInsInfoVOIHistory_OnRowSelected" />
                                            <Selecting AllowRowSelect="true" />
                                        </ClientSettings>
                                        <MasterTableView HeaderStyle-HorizontalAlign="Center" Width="100%" ClientDataKeyNames="EDIVOIWorkQueID,EDI270OutDetID">
                                            <NoRecordsTemplate>
                                                <div style="text-align: center">
                                                    There are no records to display
                                                </div>
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridBoundColumn HeaderText="User" UniqueName="userName" DataField="userName"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px"
                                                    HeaderStyle-VerticalAlign="Top">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Req Type" UniqueName="requestType" DataField="requestType"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px"
                                                    HeaderStyle-VerticalAlign="Top">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Req Date" UniqueName="requestDate" DataField="requestDate"
                                                    DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                    HeaderStyle-Width="80px" HeaderStyle-VerticalAlign="Top">
                                                    <ItemStyle HorizontalAlign="Center" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Req For Date" UniqueName="requestForDate" DataField="requestForDate"
                                                    DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                    HeaderStyle-Width="100px" HeaderStyle-VerticalAlign="Top">
                                                    <ItemStyle HorizontalAlign="Center" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Payer ID" UniqueName="BCBSEligPayerID" DataField="BCBSEligPayerID"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="60px"
                                                    HeaderStyle-VerticalAlign="Top">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Status" UniqueName="status" DataField="status"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                                    HeaderStyle-VerticalAlign="Top">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn UniqueName="EDIReport" DataField="EDIReport" HeaderStyle-HorizontalAlign="Center"
                                                    HeaderStyle-Font-Bold="true" HeaderStyle-Width="30px" HeaderStyle-VerticalAlign="Top"
                                                    ItemStyle-HorizontalAlign="Center">
                                                    <ItemTemplate>
                                                        <asp:ImageButton ID="imgInsInfoEDIReport" runat="server" Width="18px" Height="18px"
                                                            OnClientClick="return imgInsInfoEDIReport_OnClientClick(this)" OnClick="imgInsInfoEDIReport_Click"
                                                            ImageUrl="~/Picture/ViewIcon.png" ToolTip="EDI Report" />
                                                    </ItemTemplate>
                                                    <ClientItemTemplate>
                                                    </ClientItemTemplate>
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn HeaderText="Response Date" UniqueName="responseDate" DataField="responseDate"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                                    HeaderStyle-VerticalAlign="Top">
                                                    <ItemStyle HorizontalAlign="Center" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Caller Notes" UniqueName="memo" DataField="memo"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="200px"
                                                    HeaderStyle-VerticalAlign="Top">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridCheckBoxColumn DataField="completeFlag" DataType="System.Boolean" HeaderText="Complete?"
                                                    UniqueName="completeFlag">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="false" />
                                                </telerik:GridCheckBoxColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:Label ID="lblInsInfoEDIReaHistory" runat="server" Text="EDI Rejected Reasons:"></asp:Label>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgInsInfoEDIRejReaHistory" runat="server" AutoGenerateColumns="false"
                                        AllowSorting="false" Width="100%">
                                        <ClientSettings EnablePostBackOnRowClick="false">
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <ClientEvents OnCommand="function(){}" OnGridCreated="rgInsInfoEDIRejReasons_GridCreated" />
                                        </ClientSettings>
                                        <MasterTableView Width="100%">
                                            <NoRecordsTemplate>
                                                <div style="text-align: center">
                                                    There are no records to display
                                                </div>
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridBoundColumn HeaderText="Segment" UniqueName="rejectFrom" DataField="rejectFrom"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="150px"
                                                    ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Reject Reason Desc" UniqueName="rejectReasonDesc"
                                                    DataField="rejectReasonDesc" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                    HeaderStyle-Width="200px" ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Followup Action Desc" UniqueName="followupActionDesc"
                                                    DataField="followupActionDesc" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                    HeaderStyle-Width="200px" ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top">
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                    </ContentTemplate>
                </telerik:RadWindow>
            </td>
            <td>
                <asp:Button ID="btnViewAtt" runat="server" Style="display: none" />
                <UC:InsuranceCarrier ID="ucInsuranceCarrier" runat="server" />
                <asp:HiddenField ID="hfImgFrontControlID" runat="server" />
                <asp:HiddenField ID="hfImgBackControlID" runat="server" />                
                 <asp:SqlDataSource ID="sdsInsState" runat="server" ProviderName="System.Data.OracleClient"
        SelectCommand="SELECT
	ps.payroll_state_id
	, ps.state_code primary_state
	, ps.state_name 
FROM
	payroll_states ps
ORDER BY
	state_name"></asp:SqlDataSource>
            </td>
        </tr>      
    </table>
</div>
