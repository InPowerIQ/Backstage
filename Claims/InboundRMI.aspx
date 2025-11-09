<%@ Page Language="VB" AutoEventWireup="false" CodeFile="InboundRMI.aspx.vb" Inherits="Claims_InboundRMI" %>

<%--<%@ Register Src="~/Tools/ucAttachment.ascx" TagName="ucAttachment" TagPrefix="uc" %>--%>
<%@ Register Src ="~/Tools/ucClientAttachments.ascx" TagName ="ucClientAttachments" TagPrefix ="uc" %>
<%@ Register Src="~/Tools/ucPartyTypeSearch.ascx" TagName="ucPartyTypeSearch" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
     <%--<style type="text/css">
        div.RadGrid .rgSelectedRow
        {
            background-color: rgb(151, 184, 232) !important;
        }
    </style>--%>
    <telerik:RadScriptBlock ID="rsbAccumulatorAudjust" runat="server">
        <script type="text/javascript">

            var clm_hdr_id, frm_typ_code, frm_typ_id, frmDesc, org_usr_id, prv_examiner, clm_paid_amt, alertFlag;
            var arr = new Array();

            var browserWinHeight = "";

            function pageLoad() {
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

            function ClaimsEntrybrowserWinHeight() {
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
            }

            function rgInboundRMI_OnCommand(sender, args) {
                if (args.get_commandName() == "Update") {
                    var rgInboundRMI_EditMode = $find("<%= rgInboundRMI.ClientID %>").get_masterTableView().get_editItems();
                    var l_child = $find("<%= rgInboundRMI.ClientID %>").get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild;
                    if (rgInboundRMI_EditMode != null) {
                        if (l_child != undefined) {
                            var rtbReceiverComments = l_child.id.replace("UpdateButton", "rtbReceiverComments");
                            document.getElementById("<%= hfReceiverComments.ClientID %>").value = $find(rtbReceiverComments).get_value();
                        }
                    }
                }
            }

            function rgInboundRMI_OnGridCreated(sender, args) {
                ClaimsEntrybrowserWinHeight();
                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.22;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
                if ($find(sender.get_id()).get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find(sender.get_id()).get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }



            function rgRMIDetails_OnGridCreated(sender, args) {
                ClaimsEntrybrowserWinHeight();
                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.22;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
                if ($find(sender.get_id()).get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find(sender.get_id()).get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }


            function rbtnClaim_OnClientClicked(sender, args) {
                clm_hdr_id = document.getElementById("<%= hfClmHdrID.ClientID %>").value;
                if (clm_hdr_id != "") {
                    wsClaims.GetClaimHdrDetails(clm_hdr_id, GetClaimHdrDtSuccess, GetClaimHdrDtFailure);
                }
                else {
                    alert("Please select an RMI");
                }
            }

            function GetClaimHdrDtSuccess(returnvalue) {
                if (returnvalue.length > 0) {
                    if (returnvalue[0].ErrMsg == "SUCCESS") {
                        frm_typ_id = returnvalue[0].frm_typ_id;
                        org_usr_id = returnvalue[0].org_usr_id;
                        frm_typ_code = returnvalue[0].frm_typ_code;
                        frmDesc = returnvalue[0].frmDesc;
                        if (returnvalue[0].prv_examiner != null) {
                            prv_examiner = returnvalue[0].prv_examiner;
                        }
                        else {
                            prv_examiner = "";
                        }

                        clm_paid_amt = returnvalue[0].clm_paid_amt;
                        clm_hdr_id = document.getElementById("<%= hfClmHdrID.ClientID %>").value;

                        GetRadWindowRMI().BrowserWindow.pageLoad();
                        var page = GetRadWindowRMI().BrowserWindow.CheckWindowOpen("Claims/ClaimsEntry.aspx?Formvalue=" + frm_typ_code);
                        if (page != "already_exist") {
                            GetRadWindowRMI().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + clm_hdr_id + "," + frm_typ_code + "," + frm_typ_id + "," + org_usr_id + ",EDIT,ClaimQuery,|", frmDesc, null);
                        }
                    }
                }
            }

            function GetRadWindowRMI() {
                var oWindow = null;
                if (window.radWindow) oWindow = window.radWindow; //Will work in Moz in all cases, including clasic dialog
                else if (window.frameElement.radWindow) oWindow = window.frameElement.radWindow; //IE (and Moz az well) 
                return oWindow;
            }

            function GetClaimHdrDtFailure(result) {
                alert(result.get_message());
            }


            function rcbPartySearch_OnClientSelectedIndexChanging(sender, args) {
                args.get_item().set_text(args.get_item().get_attributes().getAttribute("fid_ssn"));
                document.getElementById("<%= hfPatientPtyId.ClientID %>").value = sender.get_value();
                $find("<%= rcbPartyName.ClientID %>").set_text(args.get_item().get_attributes().getAttribute("pty_info"));
                $find("<%= rtbMemberID.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("member_id"));
                $find("<%= rbtnGetRMIs.ClientID %>").focus();
            }


            function rcbPartySearch_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%=rcbPartyName.ClientID %>").set_text("");
                    document.getElementById("<%= hfPatientPtyId.ClientID %>").value = "";
                    document.getElementById("<%= hfRmiHdrID.ClientID %>").value = "";
                    $find("<%= rtbRMINumber.ClientID %>").set_value("");
                    $find("<%= rtbMemberID.ClientID %>").set_value("");
                }
            }

            function rcbPartySearch_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value != null) {
                    document.getElementById("<%= hfPatientPtyId.ClientID %>").value = sender.get_selectedItem().get_value();
                }
                else {
                    document.getElementById("<%= hfPatientPtyId.ClientID %>").value = "";
                }
            }


            function rcbPartySearch_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["partyTypes"] = "'INS'"
            }

            function InboundRMI_OnClientItemsRequested(sender, args) {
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


            function rcbStatus_OnClientSelectedIndexChanging(sender, args) {               
                var rgInboundRMI_EditMode = $find("<%= rgInboundRMI.ClientID %>").get_masterTableView().get_editItems();
                var l_child = $find("<%= rgInboundRMI.ClientID %>").get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild;
                if (document.getElementById("<%= hfRmiHdrID.ClientID %>").value != "") {
                    var l_db_status = $find("rgInboundRMI").get_masterTableView().get_selectedItems()[0].getDataKeyValue("STATUS");
                    p_status = args.get_item().get_text();
                    if (l_db_status == 'NEW' && p_status != "VOID") {
                        alert("You can only Void an RMI in NEW Status");
                        args.set_cancel(true);
                    }
                    else if (l_db_status == "PRINTED") {
                        if (p_status != "RECEIVED" && p_status != "VOID") {
                            alert("You can only RECEIVE or VOID this RMI");
                            args.set_cancel(true);
                        }
                        else {
                            if (rgInboundRMI_EditMode != null) {
                                if (l_child != undefined) {
                                    var lblVoidDate = l_child.id.replace("UpdateButton", "lblVoidDate");
                                    document.getElementById(lblVoidDate).innerHTML = "";
                                    var lblReceivedDate = l_child.id.replace("UpdateButton", "lblReceivedDate");
                                    document.getElementById(lblReceivedDate).innerHTML = "";
                                    document.getElementById("<%= hfRMIStatus.ClientID %>").value = "";
                                }
                            }

                            if (p_status == "RECEIVED") {
                                document.getElementById("<%= hfRMIReceivedDate.ClientID %>").value = document.getElementById("<%= hfCurrentDate.ClientID %>").value;
                                document.getElementById("<%= hfRMIVoidDate.ClientID %>").value = "";
                                document.getElementById("<%= hfRMIStatus.ClientID %>").value = args.get_item().get_text();
                                if (rgInboundRMI_EditMode != null) {
                                    if (l_child != undefined) {
                                        var lblReceivedDate = l_child.id.replace("UpdateButton", "lblReceivedDate");
                                        document.getElementById(lblReceivedDate).innerHTML = document.getElementById("<%= hfCurrentDate.ClientID %>").value;
                                    }
                                }
                            }

                            else if (p_status == "VOID") {
                                document.getElementById("<%= hfRMIVoidDate.ClientID %>").value = document.getElementById("<%= hfCurrentDate.ClientID %>").value; ;
                                document.getElementById("<%= hfRMIReceivedDate.ClientID %>").value = "";
                                document.getElementById("<%= hfRMIStatus.ClientID %>").value = args.get_item().get_text();
                                if (rgInboundRMI_EditMode != null) {
                                    if (l_child != undefined) {
                                        var lblVoidDate = l_child.id.replace("UpdateButton", "lblVoidDate");
                                        document.getElementById(lblVoidDate).innerHTML = document.getElementById("<%= hfCurrentDate.ClientID %>").value;
                                    }
                                }
                            }
                        }

                    }
                    else {
                        alert("Status Change Not allowed");
                        args.set_cancel(true);
                    }
                }
                else {
                    alert("Please select an RMI");
                    args.set_cancel(true);
                }
            }



            function InboundRMI_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rbtnAdjust_OnClientClicking(sender, args) {
                if (document.getElementById("<%= hfRmiHdrID.ClientID %>").value != "") {
                    var clm_hdr_id = $find("<%= rgInboundRMI.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("CLM_HDR_ID");
                    wsClaims.ClmIsAdjustable(clm_hdr_id, document.getElementById("<%= hfCancelStaID.ClientID %>").value, GetClmIsAdjustableSuccess, GetClmIsAdjustableFailure);
                }
                else {
                    alert("Please select an RMI");
                    args.se_cancel(true);
                }
            }

            function GetClmIsAdjustableSuccess(returnvalue) {
                var ErrMsg = "";
                var rtnvalue = "";
                var l_count = "";

                arr = returnvalue.split("|");
                ErrMsg = arr[0];
                rtnvalue = arr[1];
                l_count = arr[2];


                if (ErrMsg == "SUCCESS") {
                    if (rtnvalue == "FALSE") {
                        alert("This claim can not be adjusted.  Please contact system admin");
                    }
                    else if (rtnvalue == "TRUE") {
                        if (l_count > "0") {
                            alert("This claim can not be adjusted.  Please contact system admin");
                        }
                        else if (l_count == "0") {
                            var claim_ref = $find("<%= rgInboundRMI.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("CLAIM_REF");
                            if (confirm("Are you sure you want to create Adjustment Claim for Claim# " + claim_ref)) {
                                document.getElementById("<%= btnAdjust.ClientID %>").click();
                            }
                        }
                    }
                }
            }



            function GetClmIsAdjustableFailure(returnvalue) {
                alert(returnvalue.get_message());
            }

            function rbtnRetrieve_OnClientClicking(sender, args) {
                if (document.getElementById("<%= hfRmiHdrID.ClientID %>").value != "") {
                    var clm_sta_id = $find("<%= rgInboundRMI.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("CLM_STA_ID");
                    var complete_flag = $find("<%= rgInboundRMI.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("COMPLETE_FLAG");
                    var claim_ref = $find("<%= rgInboundRMI.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("CLAIM_REF");
                    if (document.getElementById("<%= hfAdjudicateStaID.ClientID %>").value != clm_sta_id || complete_flag == "N") {
                        alert("This claim can not be retrieved.  Please contact system admin");
                        args.set_cancel(true);
                    }
                    else if (!confirm("Are you sure you want to retrieve Claim# " + claim_ref)) {
                        args.set_cancel(true);
                    }
                }
                else {
                    alert("Please select an RMI");
                    args.set_cancel(true);
                }
            }

            function rbtnReprocess_OnClientClicking(sender, args) {
                if (document.getElementById("<%= hfRmiHdrID.ClientID %>").value != "") {
                    wsClaims.ClmIsAdjustableNew(document.getElementById("<%= hfClmHdrID.ClientID %>").value, document.getElementById("<%= hfCancelStaID.ClientID %>").value, GetReprocessSuccess, GetReprocessFailure);
                }
                else {
                    alert("Please select an RMI");
                    args.set_cancel(true);
                }
            }

            function GetReprocessSuccess(returnvalue) {
                var ErrMsg = "";
                var rtnvalue = "";
                var l_count = "";

                arr = returnvalue.split("|");
                ErrMsg = arr[0];
                rtnvalue = arr[1];
                l_count = arr[2];


                if (ErrMsg == "SUCCESS") {
                    if (rtnvalue == "FALSE") {
                        alert("This claim can not be Reprocessed.  Please contact system admin");
                    }
                    else if (rtnvalue == "TRUE") {
                        if (l_count > "0") {
                            alert("This claim can not be Reprocessed.  Please contact system admin");
                        }
                        else if (l_count == "0") {
                            var claim_ref = $find("<%= rgInboundRMI.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("CLAIM_REF");
                            if (confirm("Are you sure you want to create Reprocess Claim for Claim# " + claim_ref)) {
                                wsClaims.ClmReprocess(document.getElementById("<%= hfClmHdrID.ClientID %>").value, GetClmReprocessSuccess, GetClmReprocessFailure);
                            }
                        }
                    }

                }
                else {
                    alert(returnvalue);
                }
            }

            function GetReprocessFailure(returnvalue) {
                alert(returnvalue.get_message());
            }



            function GetClmReprocessSuccess(returnvalue) {
                if (returnvalue == "SUCCESS") {
                    document.getElementById("<%= btnRefresh.ClientID %>").click();
                    alert("The Reprocess Claim has been created and routed");
                }
                else {
                    alert(returnvalue);
                }
            }

            function GetClmReprocessFailure(returnvalue) {
                alert(returnvalue.get_message());
            }


            function imgAttachment_OnClientClick(item_index, CLM_HDR_ID, PATIENT_PTY_ID) {
                if (CLM_HDR_ID != "") {
                    var rgInboundRMI = $find("<%= rgInboundRMI.ClientID %>").get_masterTableView();
                    rgInboundRMI.clearSelectedItems();
                    rgInboundRMI.get_dataItems()[item_index].set_selected(true);
//                    document.getElementById("<=ucAttachment.ClientID %>_hfCurrentContextAttchmtId").value = "CLM_HDR_ID";
//                    document.getElementById("<=ucAttachment.ClientID %>_hfPtyId").value = PATIENT_PTY_ID;
//                    document.getElementById("<=ucAttachment.ClientID %>_hfClmHdrId").value = CLM_HDR_ID;
//                    document.getElementById("<=ucAttachment.ClientID %>_hfShowHierarchy").value = "N";
//                    document.getElementById("<=btnAttach.ClientID %>").click();

                    // Added M.Ushanandhini on 14-Dec-2016 - ucAttachment changed to ucClientAttachment
                    document.getElementById("<%=ucClientAttachments.ClientID %>_hfCurrentContextAttchmtId").value = "CLM_HDR_ID";
                    document.getElementById("<%=ucClientAttachments.ClientID %>_hfPtyId").value = PATIENT_PTY_ID;
                    document.getElementById("<%=ucClientAttachments.ClientID %>_hfClmHdrId").value = CLM_HDR_ID;
                    document.getElementById("<%=ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();
                    return false;
                } else {
                    alert("Please select an RMI");
                    return false;
                }
            }

            function imgAttachment_Parties_OnClientClick(sender) {
                if (document.getElementById("<%= hfPatientPtyId.ClientID %>").value != "") {
                    var patient_pty_id = document.getElementById("<%= hfPatientPtyId.ClientID %>").value;
//                    document.getElementById("<=ucAttachment.ClientID %>_hfClmHdrId").value = "";
//                    document.getElementById("<=ucAttachment.ClientID %>_hfCurrentContextAttchmtId").value = "PTY_ID";
//                    document.getElementById("<=ucAttachment.ClientID %>_hfPtyId").value = patient_pty_id;
//                    document.getElementById("<=ucAttachment.ClientID %>_hfShowHierarchy").value = "N";
//                    document.getElementById("<=btnAttach.ClientID %>").click();

                    // Added M.Ushanandhini on 13-Dec-2016 - ucAttachment changed to ucClientAttachment
                    document.getElementById("<%=ucClientAttachments.ClientID %>_hfClmHdrId").value = "";
                    document.getElementById("<%=ucClientAttachments.ClientID %>_hfCurrentContextAttchmtId").value = "PTY_ID";
                    document.getElementById("<%=ucClientAttachments.ClientID %>_hfPtyId").value = patient_pty_id;
                    document.getElementById("<%=ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();
                    return false;
                } else {
                    alert("Please select a Patient");
                    return false;
                }
            }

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

            function rtbRMINumber_OnBlur(sender, args) {
                if (sender.get_value() != "") {
                    wsClaims.GetRMIParty(sender.get_value(), GetRMIPartySuccess, GetRMIPartyFailure);
                }
            }


            function GetRMIPartySuccess(returnvalue) {
                var RMIPartyArray = new Array();
                RMIPartyArray = returnvalue.split("|");
                if (RMIPartyArray[0] == "SUCCESS") {
                    document.getElementById("<%= hfPatientPtyId.ClientID %>").value = RMIPartyArray[1];
                    $find("<%= rcbPartySearch.ClientID %>").set_text(RMIPartyArray[2]);
                    $find("<%= rcbPartyName.ClientID %>").set_text(RMIPartyArray[3]);
                    $find("<%= rtbMemberID.ClientID%>").set_value(RMIPartyArray[4]);
                }
            }

            function GetRMIPartyFailure(returnvalue) {
                alert(returnvalue.get_message());
            }

            function rcbPartyName_OnClientSelectedIndexChanging(sender, args) {
                args.get_item().set_text(args.get_item().get_attributes().getAttribute("pty_info"));
                document.getElementById("<%= hfPatientPtyId.ClientID %>").value = sender.get_value();
                $find("<%= rcbPartySearch.ClientID %>").set_text(args.get_item().get_attributes().getAttribute("fid_ssn"));
                $find("<%= rtbMemberID.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("member_id"));
                $find("<%= rbtnGetRMIs.ClientID %>").focus();
            }


            function rcbPartyName_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rcbPartySearch.ClientID %>").set_text("");
                    document.getElementById("<%= hfPatientPtyId.ClientID %>").value = "";
                    document.getElementById("<%= hfRmiHdrID.ClientID %>").value = "";
                    $find("<%= rtbRMINumber.ClientID %>").set_value("");
                    $find("<%= rtbMemberID.ClientID %>").set_value("");
                }
            }

            function rcbPartyName_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value != null) {
                    document.getElementById("<%= hfPatientPtyId.ClientID %>").value = sender.get_selectedItem().get_value();
                }
                else {
                    document.getElementById("<%= hfPatientPtyId.ClientID %>").value = "";
                }
            }


            function rcbPartyName_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["partyTypes"] = "'INS'"
            }


            function rbtnGetRMIs_OnClientClicking(sender, args) {
                if (!document.getElementById("<%= hfPatientPtyId.ClientID %>").value == "" || $find("<%= rtbRMINumber.ClientID %>").get_value() != "" || $find("<%= rtbclaimnumber.ClientID %>").get_value() != "") {
                }
                else {
                    alert("Please Select Either a Patient or RMI Number or Claim Number");
                    args.set_cancel(true);
                }
            }

            function ReturnSelectedParty(selPtyID, fid_ssn, member_id, lastName, firstName, MiddleInitial, birth_date, gender, marital_status, ptyname, pty_info) {
                $find("<%= rcbPartySearch.ClientID %>").set_text(fid_ssn);
                document.getElementById("<%= hfPatientPtyId.ClientID %>").value = selPtyID;
                $find("<%= rcbPartyName.ClientID %>").set_text(pty_info);
                $find("<%= rtbMemberID.ClientID %>").set_value(member_id);
            }

            function imgPartysearch_OnClientClicked(sender) {
                $find("<%= ucPartyTypeSearch.clientID %>" + "_rwProviderSearch").set_title('Patients');
                ucPartyTypeSearch("InboundRMI");
                return false;
            }

            // Added by Reshma on 07-Oct-2016 Start---

            function rbtnRMI_OnClientClicking(sender, args) {
                if (document.getElementById("<%= hfRmiHdrID.ClientID %>").value == "") {
                    alert("Please select an RMI");
                    args.set_cancel(true);
                }
                else {                    
                    $find("<%=ralpInboundRMI.ClientID %>").show("<%=tblInboundRMI.ClientID %>");
                    var hfRmiHdrID = document.getElementById("hfRmiHdrID").value;
                    var paramlist = "+P_RMI_HDR_ID=" + hfRmiHdrID;
                    var trdxparamlist = "+P_RMI_HDR_ID=" + hfRmiHdrID + "+P_VIEW_ONLY=Y";
                    var trdxReportName = "RmiLetter";
                    //Report Conversion
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(GetRadWindowRMI()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(GetRadWindowRMI()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(GetRadWindowRMI()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(GetRadWindowRMI()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunInboundRMIReport(trdxReportName, trdxparamlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(GetRadWindowRMI()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                   wsBackStage.GetReportFileName("rmi_letter", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }

                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("rmi_letter", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunInboundRMIReport(trdxReportName, trdxparamlist, RunReportSuccess, RunReportFailure);
                        }
                    }
                }
            }

            function rbtnEOB_OnClientClicking(sender, args) {               
                if (document.getElementById("<%= hfRmiHdrID.ClientID %>").value == "") {
                    alert("Please select an RMI");
                    args.set_cancel(true);
                }
                else {

                    if (document.getElementById("<%= hfClaimStatus.ClientID %>").value == "PAID") {
                        $find("<%=ralpInboundRMI.ClientID %>").show("<%=tblInboundRMI.ClientID %>");
                        var hfClmHdrID = document.getElementById("hfClmHdrID").value;
                        var paramlist = "+P_CLM_HDR_ID=" + hfClmHdrID;                        
                        var trdxReportName = "EobMed";
                        if ($telerik.getElementByClassName(GetRadWindowRMI()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(GetRadWindowRMI()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(GetRadWindowRMI()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(GetRadWindowRMI()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunInboundRMIReport(trdxReportName, paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(GetRadWindowRMI()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("eob_med", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }

                            }

                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("eob_med", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunInboundRMIReport(trdxReportName, paramlist, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    else {
                        alert("EOB can be viewed only for Claims with PAID status");
                        args.set_cancel(true);
                    }
                }
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find('<%=rbfile.ClientID %>').click();
                }
                else {
                    alert(retval.split("|")[1]);
                }
                $find("<%= ralpInboundRMI.ClientID%>").hide("<%= tblInboundRMI.ClientID%>");
            }

            function RunReportFailure(retval) {
                $find("<%= ralpInboundRMI.ClientID%>").hide("<%= tblInboundRMI.ClientID%>");
                alert(retval.get_message());
            }
             
            /// ---- End

        </script>
    </telerik:RadScriptBlock>
</head>
<body>
    <form id="frmInboundRMI" runat="server">
    <telerik:RadScriptManager ID="rsmInboundRMI" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpInboundRMI" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramInboundRMI" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblInboundRMI">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblInboundRMI" LoadingPanelID="ralpInboundRMI" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <%--<AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="btnAttach">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblInboundRMI" LoadingPanelID="ralpInboundRMI" />
                    <telerik:AjaxUpdatedControl ControlID="divAttach" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>--%>
       <%-- <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachments">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachments" LoadingPanelID="ralpInboundRMI" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>--%>
          <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpInboundRMI" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <table id="tblInboundRMI" width="100%" style="table-layout: fixed" runat="server">
        <tr>
            <td>
                <table>
                    <tr>
                        <td>
                            <asp:Label ID="lblPatientSSN" runat="server" Text="Patient SSN"></asp:Label>
                        </td>
                        <td style="white-space: nowrap">
                            <telerik:RadComboBox ID="rcbPartySearch" runat="server" AppendDataBoundItems="true"
                                TabIndex="1" MarkFirstMatch="true" EmptyMessage="" Width="120px"
                                DropDownWidth="490px" OnClientItemsRequested="InboundRMI_OnClientItemsRequested"
                                OnClientKeyPressing="InboundRMI_OnClientKeyPressing" OnClientSelectedIndexChanging="rcbPartySearch_OnClientSelectedIndexChanging"
                                OnClientSelectedIndexChanged="rcbPartySearch_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbPartySearch_OnClientDropDownClosed"
                                OnClientItemsRequesting="rcbPartySearch_OnClientItemsRequesting" HighlightTemplatedItems="true"
                                AutoPostBack="false" EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true">
                                <HeaderTemplate>
                                    <table width="100%" style="table-layout: fixed;">
                                        <tr>
                                            <td align="left" style="width: 20%;">
                                                <asp:Label ID="lblfidssn" runat="server" Text="SSN"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 20%;">
                                                <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 60%;">
                                                <asp:Label ID="lblName" runat="server" Text="Name">
                                                </asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                                                                      <table  width="100%" style="table-layout: fixed;" >
                                                                                      <tr>
                                                                                      <td align="left" style="width: 20%;">
                                                                                        #= Text #
                                                                                       </td>
                                                                                          <td align="left" style="width: 20%;">
                                                                                            #= Attributes.member_id #     
                                                                                        </td>
                                                                                        <td align="left" style="width: 60%;">
                                                                                            #= Attributes.pty_info #     
                                                                                        </td>
                                                                                         
                                                                                      </tr>
                                                                                      </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="../wsClaims.asmx" Method="GetParties">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                        <td valign="middle">
                            <asp:ImageButton ID="ibPartysearch" runat="server" text="Find" autopostback="true"
                                Height="18px" ToolTip="Find" ImageUrl="~/Picture/FindImage.jpg" Width="18px"
                                OnClientClick="return imgPartysearch_OnClientClicked(this)" />
                        </td>
                        <td>
                            <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadComboBox ID="rcbPartyName" runat="server" AppendDataBoundItems="true"
                                TabIndex="2" MarkFirstMatch="true" Filter="StartsWith" EmptyMessage="" Width="300px"
                                DropDownWidth="490px" OnClientItemsRequested="InboundRMI_OnClientItemsRequested"
                                OnClientKeyPressing="InboundRMI_OnClientKeyPressing" OnClientSelectedIndexChanging="rcbPartyName_OnClientSelectedIndexChanging"
                                OnClientSelectedIndexChanged="rcbPartyName_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbPartyName_OnClientDropDownClosed"
                                OnClientItemsRequesting="rcbPartyName_OnClientItemsRequesting" HighlightTemplatedItems="true"
                                AutoPostBack="false" EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true">
                                <HeaderTemplate>
                                    <table width="100%" style="table-layout: fixed;">
                                        <tr>
                                            <td align="left" style="width: 60%;">
                                                <asp:Label ID="lblName" runat="server" Text="Name">
                                                </asp:Label>
                                            </td>
                                            <td align="left" style="width: 20%;">
                                                <asp:Label ID="lblfidssn" runat="server" Text="SSN"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 20%;">
                                                <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                                                                      <table  width="100%" style="table-layout: fixed;" >
                                                                                      <tr>
                                                                                       <td align="left" style="width: 60%;">
                                                                                              #= Text #
                                                                                        </td>
                                                                                      <td align="left" style="width: 20%;">
                                                                                       
                                                                                         #= Attributes.fid_ssn #   
                                                                                       </td>
                                                                                       <td align="left" style="width: 20%;">
                                                                                            #= Attributes.member_id # 
                                                                                       </td>
                                                                                      </tr>
                                                                                      </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="../wsClaims.asmx" Method="GetPartiesName">
                                </WebServiceSettings>
                            </telerik:RadComboBox>                            
                        </td> 
                        <td valign="top">
                            <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
                            <telerik:RadTextBox ID="rtbMemberID" Width="120px" runat="server" ReadOnly="true" 
                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"></telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <asp:Label ID="lblRMINumber" runat="server" Text="RMI Number"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbRMINumber" Width="120px" runat="server" ClientEvents-OnBlur="rtbRMINumber_OnBlur"
                                TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                            </telerik:RadTextBox>
                        </td>
                        <td></td>
                        <td>
                            <asp:Label ID="lblclaimnumber" runat="server" Text="Claim Num"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbclaimnumber" Width="120px" runat="server" TabIndex="4"
                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                MaxLength="20">
                            </telerik:RadTextBox>
                             <asp:CheckBox ID="cbShowResolvedRMIs" Text="Show Resolved RMIs" TabIndex="5" runat="server" />
                            <asp:ImageButton ID="imgAttachment_Parties" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                TabIndex="6" OnClientClick="return imgAttachment_Parties_OnClientClick(this);"
                                Width="18px" Height="18px" />                            
                        </td>                      
                        <td valign="top">
                            <telerik:RadButton runat="server" ID="rbtnGetRMIs" TabIndex="7" OnClientClicking="rbtnGetRMIs_OnClientClicking"
                                Text="Get RMIs" Width="80px">
                            </telerik:RadButton>
                             <telerik:RadButton runat="server" ID="rbtnClear" TabIndex="8" 
                                Text="Clear" Width="80px">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label runat="server" ID="RMICorres" Text="RMI/ Correspondence"></asp:Label>
                <table width="100%" style="table-layout: fixed">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgInboundRMI" runat="server" CellSpacing="-1" AllowSorting="true"
                                Width="100%" GridLines="None" GroupPanelPosition="Top">
                                <ClientSettings EnablePostBackOnRowClick="true" Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true">
                                    <ClientEvents OnCommand="rgInboundRMI_OnCommand" OnGridCreated="rgInboundRMI_OnGridCreated" />
                                    <Selecting AllowRowSelect="True" />
                                    <Scrolling FrozenColumnsCount="6" />
                                </ClientSettings>
                                <GroupingSettings CaseSensitive="false" />
                                <ValidationSettings ValidationGroup="valInboundRMI" />
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="RMI_HDR_ID,CLM_HDR_ID,PATIENT_PTY_ID,CLAIM_STATUS,STATUS,CLM_STA_ID,COMPLETE_FLAG,CLAIM_REF"
                                    ClientDataKeyNames="RMI_HDR_ID,CLM_HDR_ID,PATIENT_PTY_ID,CLAIM_STATUS,STATUS,CLM_STA_ID,COMPLETE_FLAG,CLAIM_REF"
                                    EditMode="InPlace" AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px">
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text=""></asp:LinkButton>
                                                </td>
                                                <td align="right" width="70px">
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="width: 63px">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" UniqueName="EditCommandColumn">
                                            <HeaderStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn ItemStyle-VerticalAlign="Top" UniqueName="Attachment"
                                            AllowFiltering="false">
                                            <ItemTemplate>
                                                <asp:ImageButton ID="imgAttachment" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                                    Width="18px" Height="18px" />
                                            </ItemTemplate>
                                            <HeaderStyle VerticalAlign="Top" Wrap="false" Width="50px"></HeaderStyle>
                                            <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="CLAIM_REF" FilterControlAltText="Filter CLAIM_REF column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Claim Ref"
                                            DataType="System.String" FilterControlWidth="70%" SortExpression="CLAIM_REF"
                                            UniqueName="CLAIM_REF">
                                            <ItemTemplate>
                                                <asp:Label ID="lblClaimRef" SkinID="NoBold" runat="server" Text='<%# Eval("CLAIM_REF") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="CLAIM_STATUS" FilterControlAltText="Filter CLAIM_STATUS column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Claim Status"
                                            DataType="System.String" FilterControlWidth="60%" SortExpression="CLAIM_STATUS"
                                            UniqueName="CLAIM_STATUS">
                                            <ItemTemplate>
                                                <asp:Label ID="lblClmStatus" SkinID="NoBold" runat="server" Text='<%# Eval("CLAIM_STATUS") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="COMPLETE_FLAG" FilterControlAltText="Filter COMPLETE_FLAG column"
                                            HeaderText="Comp?" SortExpression="COMPLETE_FLAG" UniqueName="COMPLETE_FLAG"
                                            FilterControlWidth="60%" DataType="System.String" AutoPostBackOnFilter="true"
                                            CurrentFilterFunction="StartsWith">
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbComp" runat="server" Checked='<%# IIF(Eval("COMPLETE_FLAG")="Y","TRUE","FALSE") %>'
                                                    Enabled="False" />
                                            </ItemTemplate>
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbCompleteFlag" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="InboundRMI_OnClientKeyPressing"
                                                    SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("COMPLETE_FLAG").CurrentFilterValue %>'
                                                    OnClientSelectedIndexChanged="rcbCompleteFlag_OnClientSelectedIndexChanged" Width="50px">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbCompleteFlag" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbCompleteFlag_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("COMPLETE_FLAG", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("COMPLETE_FLAG", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" Wrap="False" />
                                            <ItemStyle Wrap="False" HorizontalAlign="Center" Width="60px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="RMI_HDR_ID" FilterControlAltText="Filter RMI_HDR_IDF column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="RMI Number"
                                            DataType="System.String" FilterControlWidth="60%" SortExpression="RMI_HDR_ID"
                                            UniqueName="RMI_HDR_ID">
                                            <ItemTemplate>
                                                <asp:Label ID="lblRMINumber" SkinID="NoBold" runat="server" Text='<%# Eval("RMI_HDR_ID") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Right" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="EXAMINER_COMMENTS" FilterControlAltText="Filter EXAMINER_COMMENTS column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Examiner Comment"
                                            DataType="System.String" FilterControlWidth="70%" SortExpression="EXAMINER_COMMENTS"
                                            UniqueName="EXAMINER_COMMENTS">
                                            <ItemTemplate>
                                                <asp:Label ID="lblExaminerComment" SkinID="NoBold" runat="server" Text='<%# Eval("EXAMINER_COMMENTS") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="true" Width="150px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="RECIPIENT_TYPE" FilterControlAltText="Filter RECIPIENT_TYPE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Recipient"
                                            DataType="System.String" FilterControlWidth="70%" SortExpression="RECIPIENT_TYPE"
                                            UniqueName="RECIPIENT_TYPE">
                                            <ItemTemplate>
                                                <asp:Label ID="lblRepType" SkinID="NoBold" runat="server" Text='<%# Eval("RECIPIENT_TYPE") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Status"
                                            DataType="System.String" FilterControlWidth="70%" SortExpression="STATUS" UniqueName="STATUS">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbStatusFilter" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="InboundRMI_OnClientKeyPressing"
                                                    SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("STATUS").CurrentFilterValue %>'
                                                    OnClientSelectedIndexChanged="rcbStatusFilter_OnClientSelectedIndexChanged" Width="100px">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="NEW" Value="NEW" />
                                                        <telerik:RadComboBoxItem Text="PRINTED" Value="PRINTED" />
                                                        <telerik:RadComboBoxItem Text="RECEIVED" Value="RECEIVED" />
                                                        <telerik:RadComboBoxItem Text="DENIED" Value="DENIED" />
                                                        <telerik:RadComboBoxItem Text="VOID" Value="VOID" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbrcbStatusFilter" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbStatusFilter_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("STATUS", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("STATUS", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <EditItemTemplate>
                                                <telerik:RadComboBox Filter="StartsWith" ID="rcbStatus" runat="server" AppendDataBoundItems="true"
                                                    SelectedValue='<%# Eval("STATUS") %>' AutoPostBack="false" TabIndex="21" Width="100px"
                                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="InboundRMI_OnClientKeyPressing"
                                                    OnClientSelectedIndexChanging="rcbStatus_OnClientSelectedIndexChanging" MarkFirstMatch="true"
                                                    HighlightTemplatedItems="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="NEW" Value="NEW" />
                                                        <telerik:RadComboBoxItem Text="PRINTED" Value="PRINTED" />
                                                        <telerik:RadComboBoxItem Text="RECEIVED" Value="RECEIVED" />
                                                        <telerik:RadComboBoxItem Text="DENIED" Value="DENIED" />
                                                        <telerik:RadComboBoxItem Text="VOID" Value="VOID" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblrfvStatus" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvInboundRMI" runat="server" ControlToValidate="rcbStatus"
                                                    ErrorMessage="Please select status" ForeColor="Red" ValidationGroup="valInboundRMI"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblStatus" SkinID="NoBold" runat="server" Text='<%# Eval("STATUS") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="RECEIVER_COMMENTS" FilterControlAltText="Filter RECEIVER_COMMENTS column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Receiver Comments"
                                            DataType="System.String" FilterControlWidth="70%" SortExpression="RECEIVER_COMMENTS"
                                            UniqueName="RECEIVER_COMMENTS">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbReceiverComments" TextMode="MultiLine" runat="server"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="255" Style="text-transform: uppercase"
                                                    TabIndex="22" Text='<%# Eval("RECEIVER_COMMENTS") %>' Width="240px">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblReceiverComments" SkinID="NoBold" runat="server" Text='<%# Eval("RECEIVER_COMMENTS") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="250px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="true" Width="250px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="RMI_RECEIVED_DATE" FilterControlAltText="Filter RMI_RECEIVED_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Received Date"
                                            DataType="System.DateTime" FilterControlWidth="70%" SortExpression="RMI_RECEIVED_DATE"
                                            UniqueName="RMI_RECEIVED_DATE">
                                            <ItemTemplate>
                                                <asp:Label ID="lblReceivedDate" SkinID="NoBold" runat="server" Text='<%# Eval("RMI_RECEIVED_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="ASSIGNEDTO" FilterControlAltText="Filter ASSIGNEDTO column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Assigned to"
                                            DataType="System.String" FilterControlWidth="60%" SortExpression="ASSIGNEDTO"
                                            UniqueName="ASSIGNEDTO">
                                            <ItemTemplate>
                                                <asp:Label ID="lblUsername11" SkinID="NoBold" runat="server" Text='<%# Eval("ASSIGNEDTO") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="RMI_AUTO_DENIED_DATE" FilterControlAltText="Filter RMI_AUTO_DENIED_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Denied Date"
                                            DataType="System.DateTime" FilterControlWidth="70%" SortExpression="RMI_AUTO_DENIED_DATE"
                                            UniqueName="RMI_AUTO_DENIED_DATE">
                                            <ItemTemplate>
                                                <asp:Label ID="lblDeniedDate" SkinID="NoBold" runat="server" Text='<%# Eval("RMI_AUTO_DENIED_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="RECEIVER" FilterControlAltText="Filter RECEIVER column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Receiver"
                                            DataType="System.String" FilterControlWidth="70%" SortExpression="RECEIVER" UniqueName="RECEIVER">
                                            <ItemTemplate>
                                                <asp:Label ID="lblUsername" SkinID="NoBold" runat="server" Text='<%# Eval("RECEIVER") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="RMI_VOID_DATE" FilterControlAltText="Filter RMI_VOID_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Void Date"
                                            DataType="System.DateTime" FilterControlWidth="70%" SortExpression="RMI_VOID_DATE"
                                            UniqueName="RMI_VOID_DATE">
                                            <ItemTemplate>
                                                <asp:Label ID="lblVoidDate" SkinID="NoBold" runat="server" Text='<%# Eval("RMI_VOID_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="REQUESTER" FilterControlAltText="Filter REQUESTER column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Requester"
                                            DataType="System.String" FilterControlWidth="60%" SortExpression="REQUESTER"
                                            UniqueName="REQUESTER">
                                            <ItemTemplate>
                                                <asp:Label ID="lblUsername1" SkinID="NoBold" runat="server" Text='<%# Eval("REQUESTER") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="CREATION_DATE" FilterControlAltText="Filter CREATION_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="RMI Date"
                                            DataType="System.DateTime" FilterControlWidth="70%" SortExpression="CREATION_DATE"
                                            UniqueName="CREATION_DATE">
                                            <ItemTemplate>
                                                <asp:Label ID="lblRMIDate" SkinID="NoBold" runat="server" Text='<%# Eval("CREATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="FID_SSN" FilterControlAltText="Filter FID_SSN column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Other Prov SSN"
                                            DataType="System.String" FilterControlWidth="60%" SortExpression="FID_SSN" UniqueName="FID_SSN">
                                            <ItemTemplate>
                                                <asp:Label ID="lblProvSSN" SkinID="NoBold" runat="server" Text='<%# Eval("FID_SSN") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>                                        
                                        <telerik:GridTemplateColumn DataField="RMI_PRINTED_DATE" FilterControlAltText="Filter RMI_PRINTED_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Printed Date"
                                            DataType="System.DateTime" FilterControlWidth="70%" SortExpression="RMI_PRINTED_DATE"
                                            UniqueName="RMI_PRINTED_DATE">
                                            <ItemTemplate>
                                                <asp:Label ID="lblPrintedDate" SkinID="NoBold" runat="server" Text='<%# Eval("RMI_PRINTED_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="RMI_AUTO_DENIAL_DATE" FilterControlAltText="Filter RMI_AUTO_DENIAL_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Denial Date"
                                            DataType="System.DateTime" FilterControlWidth="70%" SortExpression="RMI_AUTO_DENIAL_DATE"
                                            UniqueName="RMI_AUTO_DENIAL_DATE">
                                            <ItemTemplate>
                                                <asp:Label ID="lblDenialDate" SkinID="NoBold" runat="server" Text='<%# Eval("RMI_AUTO_DENIAL_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsInboundRMI" runat="server" ProviderName="System.Data.OracleClient">
                            </asp:SqlDataSource>
                            <asp:SqlDataSource ID="sdsEmpty" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT 
                                                rmi_hdr_id                                                               
                                        FROM
                                              request_more_info_hdrs
                                        WHERE 
                                            patient_pty_id = :P_PATIENT_PTY_ID">
                                <SelectParameters>
                                    <asp:Parameter Name="P_PATIENT_PTY_ID" DbType="Int32" DefaultValue="0" />
                                </SelectParameters>
                            </asp:SqlDataSource>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap">
                            <telerik:RadButton ID="rbtnRMI" Text="RMI" Width="80px" runat="server" AutoPostBack="false"
                                OnClientClicking="rbtnRMI_OnClientClicking">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbtnClaim" Text="Claim" runat="server" Width="80px" OnClientClicked="rbtnClaim_OnClientClicked"
                                AutoPostBack="false">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbtnEOB" Text="EOB" runat="server" Width="80px" OnClientClicking="rbtnEOB_OnClientClicking"
                                AutoPostBack="false">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbtnRetrieve" Text="Retrieve" runat="server" Width="80px"
                                OnClientClicking="rbtnRetrieve_OnClientClicking">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbtnAdjust" Text="Adjust" runat="server" Width="80px" AutoPostBack="false"
                                OnClientClicking="rbtnAdjust_OnClientClicking">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbtnReprocess" Text="Reprocess" runat="server" AutoPostBack="false"
                                OnClientClicking="rbtnReprocess_OnClientClicking">
                                </telerik:RadButton>       
      
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label runat="server" ID="lblDetails" Text="Details"></asp:Label>
                <table runat="server" width="100%" style="table-layout: fixed">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgRMIDetails" runat="server" CellSpacing="-1" DataSourceID="sdsRMIDetails"
                                AllowSorting="true" Width="100%" GridLines="None" GroupPanelPosition="Top">
                                <ValidationSettings ValidationGroup="valRMIDetails" />
                                <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true">
                                    <ClientEvents OnGridCreated="rgRMIDetails_OnGridCreated" />
                                    <Selecting AllowRowSelect="True" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                </ClientSettings>
                                <GroupingSettings CaseSensitive="false" />
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="RMI_DTL_ID" DataSourceID="sdsRMIDetails"
                                    EditMode="InPlace" AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px">
                                                </td>
                                                <td style="white-space: nowrap;">
                                                </td>
                                                <td align="right" width="70px">
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="width: 63px">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridBoundColumn DataField="RMI_SEQUENCE" HeaderText="Seq" UniqueName="RMI_SEQUENCE"
                                            DataType="System.Int32" FilterControlWidth="60%" HeaderStyle-Width="70px" HeaderStyle-HorizontalAlign="Center"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderStyle-VerticalAlign="Top"
                                            HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Right">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="RMI_CODE" HeaderText="RMI Code" UniqueName="RMI_CODE"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%"
                                            HeaderStyle-Width="100px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                            HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Left">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="EXAMINER_COMMENT" HeaderText="Additional RMI Info(Prints on the RMI)"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%"
                                            UniqueName="EXAMINER_COMMENT" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                            HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Left">
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsRMIDetails" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT
	                                                                  rmid.rmi_hdr_id
	                                                                , rmid.rmi_sequence
                                                                    , rmid.examiner_comment 
                                                                    , rmic.rmi_code 
                                                                    , rmid.rmi_dtl_id               
                                                    FROM
 	                                                          request_more_info_details     rmid 
                                                              JOIN request_more_info_codes  rmic   ON (rmic.rmi_id = rmid.rmi_id)
                                                    WHERE     rmid.rmi_hdr_id = :P_RMI_HDR_ID">
                                <SelectParameters>
                                    <asp:ControlParameter ControlID="rgInboundRMI" Name="P_RMI_HDR_ID" PropertyName="SelectedValue"
                                        DefaultValue="0" DbType="Int32" />
                                </SelectParameters>
                            </asp:SqlDataSource>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                
                <asp:HiddenField ID="hfParam" runat="server" />
                <asp:HiddenField ID="hfPatientPtyId" runat="server" />
                <asp:HiddenField ID="hfClmHdrID" runat="server" />
                <asp:HiddenField ID="hfRmiHdrID" runat="server" />
                <asp:HiddenField ID="hfClaimStatus" runat="server" />
                <asp:HiddenField ID="hfInboundRMIFilter" runat="server" />
                <asp:HiddenField ID="hfRMIStatus" runat="server" />
                <asp:HiddenField ID="hfRMIReceivedDate" runat="server" />
                <asp:HiddenField ID="hfReceiverOrgUsrID" runat="server" />
                <asp:HiddenField ID="hfRMIVoidDate" runat="server" />
                <asp:HiddenField ID="hfReceiverComments" runat="server" />
                <asp:HiddenField ID="hfCurrentDate" runat="server" />
                <asp:HiddenField ID="hfAdjudicateStaID" runat="server" />
                <asp:HiddenField ID="hfCancelStaID" runat="server" />
                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                <uc:ucPartyTypeSearch ID="ucPartyTypeSearch" runat="server"></uc:ucPartyTypeSearch>
                <asp:Button runat="server" ID="btnRefresh" Style="display: none" />
                <asp:Button runat="server" ID="btnAdjust" Style="display: none" />                               
                <%--<asp:Button runat="server" ID="btnAttach" Style="display: none" />--%>                        
            </td>
        </tr>
    </table>
    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    <asp:Button runat="server" ID="btnRMIView" Style="display: none" />
    <asp:Button runat="server" ID="btnEOB" Style="display: none" />
    <div id="divAttach" runat="server">
        <%-- <uc:ucAttachment ID="ucAttachment" runat="server"></uc:ucAttachment>--%>
       <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
    </div>
    </form>
</body>
</html>
