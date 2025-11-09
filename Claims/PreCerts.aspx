<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PreCerts.aspx.vb" Inherits="Claims_PreCerts" %>

<%@ Register Src="~/Tools/ucPrecert.ascx" TagName="ucPrecert" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucPartySearch.ascx" TagName="ucPartySearch" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchEmployee.ascx" TagName="ucSearchEmployee" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPreCerts" runat="server">
    <telerik:RadScriptManager ID="rsmPreCerts" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPreCerts" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramPreCerts" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblPreCerts">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblPreCerts" LoadingPanelID="ralpPreCerts" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbPreCerts" runat="server">
        <script type="text/javascript">

            var alertFlag = "YES";
            var Mode = "";
            var CompFlag = "N";
            var Code = "";
            var Pat_SSN = "";
            var Pat_Member_id = "";
            var Pat_Name = "";
            var Precert_Date = null;
            var Precert_desc = "";
            var No_Auth = "";
            var Late_Auth = "";
            var SameDay_Auth = "";
            var RefPhy_SSN = "";
            var RefPhy_Name = "";
            var SSOProv_SSN = "";
            var SSOProv_Name = "";
            var Review_Date = null;
            var Reviwed_by = "";
            var SSO_Req = "";
            var Hosp_SSN = "";
            var Hosp_Name = "";
            var Prov_SSN = "";
            var Prov_Name = "";
            var Contact_id = "";
            var Contact_Date = null;
            var Contact_By = "";
            var BenCode_id = "";
            var Adm_id = "";
            var Schd_Auth_date = null;
            var Surg_Date = null;
            var Reqfor_id = "";
            var AcuteCode_id = "";
            var Reasoncode_id = "";
            var Denialcode_id = "";
            var Symp_Start_Date = null;
            var Rc_Team = "";
            var HHC_Days = "";
            var Initial_req_Days = "";
            var Tot_Req_Days = "";
            var Total_gra_Days = "";
            var Estimated_Cost = "";
            var Discharge_info = "";

            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

            function pageLoad() {
                if ($telerik.findElement($find("<%= rgDiagnosis.ClientID%>").get_element(), "lnkDiagShowFilter").innerHTML == "Hide Filter") {
                    $telerik.findElement($find("<%= rgDiagnosis.ClientID%>").get_element(), "lnkDiagShowFilter").click();
                    BindEmptyDiagDtl();

                }
                if ($telerik.findElement($find("<%= rgProcedure.ClientID%>").get_element(), "lnkProcCodeShowFilter").innerHTML == "Hide Filter") {
                    $telerik.findElement($find("<%= rgProcedure.ClientID%>").get_element(), "lnkProcCodeShowFilter").click();
                    BindEmptyProcCodeDtl();
                }

                if (document.getElementById("<%=hfPrecertID.ClientID %>").value == "") {
                    $telerik.findControl(document, "rtbEstimatedCost").set_value("0.00");
                    $telerik.findElement(document, "imgNew").style.display = 'none';
                    $telerik.findElement(document, "rbUpdate").style.display = 'none';
                    $telerik.findElement(document, "rbCancel").style.display = 'none';
                    $telerik.findElement(document, "rbDelete").style.display = 'none';
                    $telerik.findElement(document, "imgPrevRec").style.display = 'none';
                    $telerik.findElement(document, "imgNextRec").style.display = 'none';
                    wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                        $telerik.findControl(document, "rdpPrecertDate").set_selectedDate(retDate);
                        Precert_Date = retDate;

                    }, function GetServerCurrentDateFailure(retVal) {
                        alert(retVal.get_message());
                    });                
                    document.getElementById("imgPatient").disabled = false;
                }
                else {
                    $telerik.findElement(document, "rbUpdate").style.display = '';
                    $telerik.findElement(document, "rbCancel").style.display = '';
                    $telerik.findElement(document, "rbDelete").style.display = '';
                    $telerik.findElement(document, "rbPrecertCancel").style.display = 'none';
                    $telerik.findElement(document, "rbPrecertInsert").style.display = 'none';
                }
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

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function Precert_OnClientItemsRequested(sender, args) {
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

            //------------------- Precerts - Begin ------------------------------//

            function imgNew_OnClientClick(sender) {
                CompareValues();
                if (CompFlag == "Y") {
                    CompFlag = "N";
                    return false;
                }
                document.getElementById("<%= hfPrecertID.ClientID %>").value = "";
                document.getElementById("<%= hfPatientPtyID.ClientID %>").value = "";
                document.getElementById("<%= hfProviderPtyID.ClientID %>").value = "";
                document.getElementById("<%= hfRefPhysicianPtyID.ClientID %>").value = "";
                document.getElementById("<%= hfSSOProviderPtyID.ClientID %>").value = "";
                document.getElementById("<%= hfPreConTypID.ClientID %>").value = "";
                document.getElementById("<%= hfBenID.ClientID %>").value = "";
                document.getElementById("<%= hfPreAdmID.ClientID %>").value = "";
                document.getElementById("<%= hfPreAcuID.ClientID %>").value = "";
                document.getElementById("<%= hfPreReaID.ClientID %>").value = "";
                document.getElementById("<%= hfHospitalPtyID.ClientID %>").value = "";
                document.getElementById("<%= hfIneID.ClientID %>").value = "";
                document.getElementById("<%= hfIRevID.ClientID %>").value = "";
                document.getElementById("<%=imgPatient.ClientID %>").disabled = false;
                $telerik.findControl(document, "rtbMemberId").set_value("");
                wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                    $telerik.findControl(document, "rdpPrecertDate").set_selectedDate(retDate);
                    Precert_Date = retDate;
                }, function GetServerCurrentDateFailure(retVal) {
                    alert(retVal.get_message());
                });
                BindEmptyPrecert();
                BindEmptyDiagDtl();
                BindEmptyProcCodeDtl();
                return false;

            }

            function BindEmptyPrecert() {
                $telerik.findElement(document, "imgPrevRec").style.display = "none";
                $telerik.findElement(document, "imgNextRec").style.display = "none";
                $telerik.findControl(document, "txbCode").set_value("");
                $telerik.findControl(document, "rtbPreDescription").set_value("");
                wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                    $telerik.findControl(document, "rdpPrecertDate").set_selectedDate(retDate);
                    //Precert_Date = retDate;
                }, function GetServerCurrentDateFailure(retVal) {
                    alert(retVal.get_message());
                });
                $telerik.findControl(document, "rdpContDate").set_selectedDate(null);
                $telerik.findControl(document, "rtbContDateDesc").set_value("");
                $telerik.findControl(document, "rdpSchdAuthDate").set_selectedDate(null);
                $telerik.findControl(document, "rdpSurgDate").set_selectedDate(null);
                $telerik.findControl(document, "rdpReviewDate").set_selectedDate(null);
                $telerik.findControl(document, "rtbReviewDate").set_value("");
                document.getElementById("<%= cbSSORequired.ClientID %>").checked = false;
                $telerik.findControl(document, "rdpSymptomDate").set_selectedDate(null);
                $telerik.findControl(document, "rtbRCTeam").set_value("");
                $telerik.findControl(document, "rtbHHCDays").set_value("");
                $telerik.findControl(document, "rtbInitialReqDays").set_value("");
                $telerik.findControl(document, "rtbTotalReqDays").set_value("");
                $telerik.findControl(document, "rtbTotalGrantedDays").set_value("");
                $telerik.findControl(document, "rtbEstimatedCost").set_value("0.00");
                $telerik.findControl(document, "rtbDisChargeInfo").set_value("");
                document.getElementById("<%= cbNoAuthorization.ClientID %>").checked = false;
                document.getElementById("<%= cbLateAuthorization.ClientID %>").checked = false;
                document.getElementById("<%= cbSameDayAdmission.ClientID %>").checked = false;

                $telerik.findControl(document, "rcbBeneCodeEdit").set_text("");
                $telerik.findControl(document, "rtbBeneCodeDescEdit").set_value("");
                $telerik.findControl(document, "rcbAdmission").set_text("");
                $telerik.findControl(document, "rtbAdmissionDescEdit").set_value("");
                $telerik.findControl(document, "rcbActueCode").set_text("");
                $telerik.findControl(document, "rtbActueCodeEdit").set_value("");
                $telerik.findControl(document, "rcbContactEdit").set_text("");
                $telerik.findControl(document, "rtbContactNameEdit").set_value("");
                $telerik.findControl(document, "rcbReasonCode").set_text("");
                $telerik.findControl(document, "rtbReasonCodeEdit").set_value("");
                $telerik.findControl(document, "rcbDenialCode").set_text("");
                $telerik.findControl(document, "rtbDenialCodeEdit").set_value("");
                $telerik.findControl(document, "rcbDenialCode").set_value("");
                $telerik.findControl(document, "rcbReasonCode").set_value("");
                $telerik.findControl(document, "rcbAdmission").set_value("");
                $telerik.findControl(document, "rcbActueCode").set_value("");
                $telerik.findControl(document, "rcbContactEdit").set_value("");
                $telerik.findControl(document, "rtbReqForEdit").set_value("");
                $telerik.findControl(document, "rcbReqFor").set_text("");
                $telerik.findControl(document, "rcbReqFor").set_value("");
                $telerik.findControl(document, "rtbPatientSSN").set_value("");
                $telerik.findControl(document, "rtbMemberId").set_value("");
                $telerik.findControl(document, "rtbProviderSSN").set_value("");
                $telerik.findControl(document, "rtbHospitalSSN").set_value("");
                $telerik.findControl(document, "rtbRefPhySSN").set_value("");
                $telerik.findControl(document, "rtbSSOProvSSN").set_value("");
                $telerik.findControl(document, "rtbPatientName").set_value("");
                $telerik.findControl(document, "rtbHospitalName").set_value("");
                $telerik.findControl(document, "rtbRefPhysicianName").set_value("");
                $telerik.findControl(document, "rtbSSOProviderName").set_value("");
                $telerik.findControl(document, "rtbProviderName").set_value("");
                $telerik.findControl(document, "rcbBeneCodeEdit").set_value("");             
                $telerik.findElement(document, "imgNew").style.display = '';
                $telerik.findElement(document, "rbPrecertInsert").style.display = '';
                $telerik.findElement(document, "rbPrecertCancel").style.display = '';
                $telerik.findElement(document, "imgNew").style.display = 'none';
                $telerik.findElement(document, "rbUpdate").style.display = 'none';
                $telerik.findElement(document, "rbCancel").style.display = 'none';
                $telerik.findElement(document, "rbDelete").style.display = 'none';

                Code = "";
                Pat_SSN = "";
                Pat_Member_id = "";
                Pat_Name = "";
                wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                    $telerik.findControl(document, "rdpPrecertDate").set_selectedDate(retDate);
                    Precert_Date = retDate;
                }, function GetServerCurrentDateFailure(retVal) {
                    alert(retVal.get_message());
                });
                // Precert_Date = null;
                Precert_desc = "";
                No_Auth = "";
                Late_Auth = "";
                SameDay_Auth = "";
                RefPhy_SSN = "";
                RefPhy_Name = "";
                SSOProv_SSN = "";
                SSOProv_Name = "";
                Review_Date = null;
                Reviwed_by = "";
                SSO_Req = "";
                Hosp_SSN = "";
                Hosp_Name = "";
                Prov_SSN = "";
                Prov_Name = "";
                Contact_id = "";
                Contact_Date = null;
                Contact_By = "";
                BenCode_id = "";
                Adm_id = "";
                Schd_Auth_date = null;
                Surg_Date = null;
                Reqfor_id = "";
                AcuteCode_id = "";
                Reasoncode_id = "";
                Denialcode_id = "";
                Symp_Start_Date = null;
                Rc_Team = "";
                HHC_Days = "";
                Initial_req_Days = "";
                Tot_Req_Days = "";
                Total_gra_Days = "";
                Estimated_Cost = "";
                Discharge_info = "";
            }


            function ucPrecertSearchReturn(pre_cert_id, Patient_pty_id) {
                if (pre_cert_id != null) {
                    document.getElementById("<%= hfPrecertID.ClientID %>").value = pre_cert_id;
                }
                if (Patient_pty_id != null) {
                    document.getElementById("<%= hfPatientPtyID.ClientID %>").value = Patient_pty_id;
                }
                PageMethods.GetNextPrevPrecert("SELECT", Patient_pty_id, pre_cert_id, "", GetNextPrevPrecertSuccess, FailureEvent);

            }

            function GetNextPrevPrecertSuccess(result) {
                $find("<%=ralpPreCerts .ClientID %>").show("<%= tblPreCerts.ClientID %>");
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%=hfPrecertID.ClientID %>").value = result.split("|")[1];
                    document.getElementById("<%=hfSortOrder.ClientID %>").value = result.split("|")[2];
                    $telerik.findElement(document, "imgPrevRec").style.display = "";
                    $telerik.findElement(document, "imgNextRec").style.display = "";
                }
                else if (result.split("|")[0] == "SINGLE_RECORD") {
                    document.getElementById("<%=hfPrecertID.ClientID %>").value = result.split("|")[1];
                    $telerik.findElement(document, "imgPrevRec").style.display = "none";
                    $telerik.findElement(document, "imgNextRec").style.display = "none";
                }
                else if (result.split("|")[0] == "LAST_RECORD") {
                    document.getElementById("<%=hfPrecertID.ClientID %>").value = result.split("|")[1];
                    document.getElementById("<%=hfSortOrder.ClientID %>").value = result.split("|")[2];
                    $telerik.findElement(document, "imgPrevRec").style.display = "";
                    $telerik.findElement(document, "imgNextRec").style.display = "none";
                }
                else if (result.split("|")[0] == "FIRST_RECORD") {
                    document.getElementById("<%=hfPrecertID.ClientID %>").value = result.split("|")[1];
                    document.getElementById("<%=hfSortOrder.ClientID %>").value = result.split("|")[2];
                    $telerik.findElement(document, "imgPrevRec").style.display = "none";
                    $telerik.findElement(document, "imgNextRec").style.display = "";
                }
                else if (result.split("|")[0] == "ERROR") {
                    alert(result.split("|")[1]);
                    return false;
                }
                Bindrgrecord();
                $find("<%=ralpPreCerts .ClientID %>").hide("<%= tblPreCerts.ClientID %>");
            }

            function CompareValues() {
                if (($telerik.findControl(document, "txbCode").get_value() != Code) || ($telerik.findControl(document, "rtbPreDescription").get_value() != Precert_desc) ||
                (new Date($telerik.findControl(document, "rdpPrecertDate").get_selectedDate()).format("dd-MMM-yy")) != new Date(Precert_Date).format("dd-MMM-yy") ||
                (new Date($telerik.findControl(document, "rdpContDate").get_selectedDate()).format("dd-MMM-yy")) != new Date(Contact_Date).format("dd-MMM-yy") ||
                ($telerik.findControl(document, "rtbContDateDesc").get_value() != Contact_By) ||
                (new Date($telerik.findControl(document, "rdpSchdAuthDate").get_selectedDate()).format("dd-MMM-yy")) != new Date(Schd_Auth_date).format("dd-MMM-yy") ||
                (new Date($telerik.findControl(document, "rdpSurgDate").get_selectedDate()).format("dd-MMM-yy")) != new Date(Surg_Date).format("dd-MMM-yy") ||
                (new Date($telerik.findControl(document, "rdpReviewDate").get_selectedDate()).format("dd-MMM-yy")) != new Date(Review_Date).format("dd-MMM-yy") ||
                ($telerik.findControl(document, "rtbReviewDate").get_value() != Reviwed_by) ||
                (new Date($telerik.findControl(document, "rdpSymptomDate").get_selectedDate()).format("dd-MMM-yy")) != new Date(Symp_Start_Date).format("dd-MMM-yy") ||
                ($telerik.findControl(document, "rtbRCTeam").get_value() != Rc_Team) || ($telerik.findControl(document, "rtbHHCDays").get_value() != HHC_Days) ||
                ($telerik.findControl(document, "rtbInitialReqDays").get_value() != Initial_req_Days) || ($telerik.findControl(document, "rtbTotalReqDays").get_value() != Tot_Req_Days) ||
                ($telerik.findControl(document, "rtbTotalGrantedDays").get_value() != Total_gra_Days) || ($telerik.findControl(document, "rtbEstimatedCost").get_value() != Estimated_Cost) ||
                ($telerik.findControl(document, "rtbDisChargeInfo").get_value() != Discharge_info) || ($telerik.findControl(document, "rcbBeneCodeEdit").get_value() != BenCode_id) ||
                ($telerik.findControl(document, "rcbAdmission").get_value() != Adm_id) || ($telerik.findControl(document, "rcbActueCode").get_value() != AcuteCode_id) ||
                ($telerik.findControl(document, "rcbContactEdit").get_value() != Contact_id) || ($telerik.findControl(document, "rcbReasonCode").get_value() != Reasoncode_id) ||
                ($telerik.findControl(document, "rcbDenialCode").get_value() != Denialcode_id) || ($telerik.findControl(document, "rtbPatientSSN").get_value() != Pat_SSN) ||
                ($telerik.findControl(document, "rtbMemberId").get_value() != Pat_Member_id) ||($telerik.findControl(document, "rtbProviderSSN").get_value() != Prov_SSN) || ($telerik.findControl(document, "rtbHospitalSSN").get_value() != Hosp_SSN) ||
                ($telerik.findControl(document, "rtbRefPhySSN").get_value() != RefPhy_SSN) || ($telerik.findControl(document, "rtbSSOProvSSN").get_value() != SSOProv_SSN) ||
                ($telerik.findControl(document, "rtbPatientName").get_value() != Pat_Name) || ($telerik.findControl(document, "rtbHospitalName").get_value() != Hosp_Name) ||
                ($telerik.findControl(document, "rtbRefPhysicianName").get_value() != RefPhy_Name) || ($telerik.findControl(document, "rtbSSOProviderName").get_value() != SSOProv_Name) ||
                ($telerik.findControl(document, "rtbProviderName").get_value() != Prov_Name) || (document.getElementById("<%=cbSSORequired.ClientID %>").checked != SSO_Req) ||
                (document.getElementById("<%=cbNoAuthorization.ClientID %>").checked != No_Auth) || (document.getElementById("<%=cbLateAuthorization.ClientID %>").checked != Late_Auth) ||
                (document.getElementById("<%=cbSameDayAdmission.ClientID %>").checked != SameDay_Auth)) {
                    alert("Please save or cancel the changes");
                    CompFlag = "Y";
                    return false;
                }
            }


            function imgPrevNextRec_OnClientClick(sender, SearchField) {
                if (document.getElementById("<%= hfPrecertID.ClientID %>").value == "") {
                    alert("Please select the Pre-cert");
                    return false;
                }
                else {
                    CompareValues();
                    if (CompFlag == "Y") {
                        CompFlag = "N";
                        return false;
                    }
                    else {
                        PageMethods.GetNextPrevPrecert(SearchField, document.getElementById("<%= hfPatientPtyID.ClientID %>").value, document.getElementById("<%=hfPrecertID.ClientID %>").value, document.getElementById("<%=hfSortOrder.ClientID %>").value, GetNextPrevPrecertSuccess, FailureEvent);
                    }
                }
                return false;
            }

            // ----------------------Precerts - End ---------------------------------//

            //----------------------Diagnosis -Begin---------------------------------//

            function rgDiagnosis_OnGridCreated(sender, args) {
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

                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.3;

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


            function rgDiagnosis_OnCommand(sender, args) {
                args.set_cancel(true);
                CompareValues();
                if (CompFlag == "Y") {
                    CompFlag = "N";
                    return false;
                }
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                    if (document.getElementById("<%=hfPrecertID.ClientID %>").value == "") {
                        alert("Please select/create a Precert");
                        return false;
                    }
                    Bindrgrecord();
                }
                if (args.get_commandName() == "Edit") {
                    var DiagDxID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("dx_id");
                    var DxCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("dx_code");
                    $telerik.findControl(document, "rcbDxCode").clearItems();

                    $find("<%= rcbIcdType.ClientID%>").findItemByValue(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("icd_type")).select();
                    document.getElementById("<%=hfPreDxID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pre_dx_id");
                    $telerik.findControl(document, "rcbDxCode").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("dx_code"));
                    $telerik.findControl(document, "rcbDxCode").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("dx_id"));
                    document.getElementById("<%=hfDxID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("dx_id");
                    $telerik.findControl(document, "rtbDiagDescrp").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description"));
                    Page_ClientValidate("vgDiagnosis");
                    $find("<%= rwDiagCode.ClientID%>").set_title("Edit Diagnosis Code : " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("dx_code"));
                    $find("<%=rwDiagCode.ClientID%>").show();
                    $find("<%= rcbIcdType.ClientID%>").get_inputDomElement().focus();
                }

                if (args.get_commandName() == "Delete") {
                    if (confirm("Are you sure you want to delete this Diagnosis Code  Detail - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("dx_code") + "?")) {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfPreDxID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pre_dx_id");
                        $find("<%=ralpPreCerts .ClientID %>").show("<%= tblPreCerts.ClientID %>");
                        Mode = "DELETE"
                        PageMethods.ManageDiagnosis("", document.getElementById("<%= hfPreDxID.ClientID%>").value, "", Mode, ManageDiagnosisSuccess, FailureEvent);
                        return false;
                    }
                }
            }

            function rgDiagnosis_OnRowDataBound(sender, args) {
                if (document.getElementById("<%=hfPreDxID.ClientID %>").value == args.get_dataItem()["pre_dx_id"]) {
                    sender.get_masterTableView().selectItem(args.get_item().get_element());
                }
            }

            function BindEmptyDiagDtl() {
                var rgDiagnosis = $find("<%= rgDiagnosis.ClientID %>").get_masterTableView();
                rgDiagnosis.clearSelectedItems();
                rgDiagnosis.set_virtualItemCount(0);
                rgDiagnosis.set_dataSource(new Array());
                rgDiagnosis.dataBind();
                rgDiagnosis_OnGridCreated($find("<%= rgDiagnosis.ClientID %>"), '');
            }

            function DiagnosisInsert_Click(sender) {
                if (document.getElementById("<%= hfPrecertID.ClientID %>").value == "") {
                    alert("Please select/create a Precert");
                    return false;
                }
                CompareValues();
                if (CompFlag == "Y") {
                    CompFlag = "N";
                    return false;
                }
                document.getElementById("<%=hfPreDxID.ClientID %>").value = "";
                $telerik.findControl(document, "rcbDxCode").set_text("");
                $telerik.findControl(document, "rcbDxCode").set_value("");
                $telerik.findControl(document, "rcbDxCode").clearItems();
                $telerik.findControl(document, "rtbDiagDescrp").set_value("");
                $find("<%= rcbIcdType.ClientID%>").findItemByValue("ICD09").select();
                $find("<%= rwDiagCode.ClientID%>").set_title("Add Diagnosis Code");
                $find("<%=rwDiagCode.ClientID%>").show();
                $find("<%=rcbIcdType.ClientID%>").get_inputDomElement().focus();
                return false;
            }

            function rbDiagSave_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgDiagnosis")) {
                    return false;
                }
                else {
                    if (document.getElementById("<%=hfPreDxID.ClientID %>").value == "") {
                        Mode = "INSERT";
                    }
                    else
                        Mode = "UPDATE";
                    var dx_id = document.getElementById("<%=hfDxID.ClientID %>").value;
                    var PreDxID = document.getElementById("<%=hfPreDxID.ClientID %>").value
                    var pre_cert_id = document.getElementById("<%= hfPrecertID.ClientID %>").value;

                    PageMethods.ManageDiagnosis(pre_cert_id, PreDxID, dx_id, Mode, ManageDiagnosisSuccess, FailureEvent);
                }
            }

            function rbDiagCancel_OnClientClicking(sender, args) {
                $find("<%=rwDiagCode.ClientID%>").close();
            }


            function rcbDxCode_OnClientItemsRequested(sender, args) {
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

            function rcbDxCode_OnClientItemRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["match"] = sender.get_text();
                args.get_context()["IcdType"] = $find(sender.get_id().replace("rcbDxCode", "rcbIcdType")).get_value();

            }

            function rcbDxCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    $find(sender.get_id().replace("rcbDxCode", "rtbDiagDescrp")).set_value("");
                    document.getElementById("<%= hfDxID.clientID%>").value = "";
                }
            }

            function rcbDxCode_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find(sender.get_id().replace("rcbDxCode", "rtbDiagDescrp")).set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    document.getElementById("<%= hfDxID.clientID%>").value = args.get_item().get_attributes().getAttribute("dx_id");
                }
                else {
                    $find(sender.get_id().replace("rcbDxCode", "rtbDiagDescrp")).set_value("");
                }
            }

            function rcbIcdType_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find(sender.get_id().replace("rcbIcdType", "rcbDxCode")).clearSelection();
                    $find(sender.get_id().replace("rcbIcdType", "rcbDxCode")).clearItems();
                    $find(sender.get_id().replace("rcbIcdType", "rtbDiagDescrp")).set_value("");
                }
            }
            function rcbIcdType_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find(sender.get_id().replace("rcbIcdType", "rcbDxCode")).clearSelection();
                    $find(sender.get_id().replace("rcbIcdType", "rcbDxCode")).clearItems();
                    $find(sender.get_id().replace("rcbIcdType", "rtbDiagDescrp")).set_value("");
                }
            }

            function cvDiagnosis_ClientValidationFunction(sender, args) {
                var rcbDiagCode = $find(sender.id.replace("cvDiagnosis", "rcbDxCode"));
                if (rcbDiagCode.get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }


            function lnkDiagShowFilter_OnClientClick(sender, args) {
                if (sender.innerHTML == "Show Filter") {
                    if (document.getElementById("<%=hfPrecertID.ClientID %>").value == "") {
                        alert("Please select/create a Precert");
                        return false;
                    }

                    CompareValues();
                    if (CompFlag == "Y") {
                        CompFlag = "N";
                        return false;
                    }

                    $find("<%= rgDiagnosis.ClientID%>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgDiagnosis.ClientID%>").get_element(), "lnkDiagClearFilter").style.display = "";
                    rgDiagnosis_OnGridCreated($find("<%= rgDiagnosis.ClientID%>"), '');
                }
                else {
                    $find("<%= rgDiagnosis.ClientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgDiagnosis.ClientID%>").get_element(), "lnkDiagClearFilter").style.display = "none";
                    ClearFilterDiagnosis();
                }
                return false;
            }

            function ClearFilterDiagnosis(sender, args) {
                var rgDiagnosis = $find("<%= rgDiagnosis.ClientID%>");
                var filterRow = $telerik.$(rgDiagnosis.get_element()).find(".rgFilterRow");
                var icd_type = $telerik.findElement(filterRow[0], "icd_type");
                var dx_code = $telerik.findElement(filterRow[0], "dx_code");
                var description = $telerik.findElement(filterRow[0], "description");

                rgDiagnosis.get_masterTableView().get_filterExpressions().clear();

                if (icd_type.value != "" || dx_code.value != "" || description.value != "") {
                    var rgDiagnosis = $find("<%= rgDiagnosis.ClientID%>").get_masterTableView();
                    if (rgDiagnosis.get_selectedItems().length == 0) {
                        BindEmptyDiagDtl();
                    }
                    else {
                        Bindrgrecord();
                    }
                }
                icd_type.value = "";
                dx_code.value = "";
                description.value = "";
            }


            function lnkDiagClearFilter_OnClientClick(sender, args) {
                ClearFilterDiagnosis();
                return false;
            }


            //-------------------Diagnosis-End-------------------------------------//

            //--------------------Procedure Code -Begin----------------------------//

            function rgProcedure_OnGridCreated(sender, args) {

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

                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.3;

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

            function rgProcedure_OnCommand(sender, args) {
                args.set_cancel(true);
                CompareValues();
                if (CompFlag == "Y") {
                    CompFlag = "N";
                    return false;
                }
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                    Bindrgrecord();
                }

                if (args.get_commandName() == "Delete") {
                    if (confirm("Are you sure you want to delete this Procedure Code  Detail - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("prc_code") + "?")) {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        var id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pre_prc_id");
                        $find("<%=ralpPreCerts .ClientID %>").show("<%= tblPreCerts.ClientID %>");
                        Mode = "DELETE";
                        PageMethods.ManageProcedureCodes(id, "", "", Mode, ManageProcedureCodesSuccess, FailureEvent);
                        return false;
                    }
                }

                if (args.get_commandName() == "Edit") {
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    var prc_code = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("prc_code");
                    var prc_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("prc_id");
                    $telerik.findControl(document, "rcbPrcCode").clearItems();
                    document.getElementById("<%=hfPrePrcID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pre_prc_id");
                    document.getElementById("<%=hfPrcCode.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("prc_code");
                    document.getElementById("<%=hfPrcId.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("prc_id");
                    $telerik.findControl(document, "rcbPrcCode").set_text(document.getElementById("<%=hfPrcCode.ClientID %>").value);
                    $telerik.findControl(document, "rcbPrcCode").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("prc_id"));
                    $telerik.findControl(document, "rtbProccodeDescrip").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description"));
                    Page_ClientValidate("cvProcedure");
                    $find("<%= rwProcCode.ClientID%>").set_title("Edit Procedure Code : " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("prc_code"));
                    $find("<%=rwProcCode.ClientID%>").show();
                    $find("<%= rcbPrcCode.ClientID%>").get_inputDomElement().focus();
                }
            }

            function rgProcedure_OnRowDataBound(sender, args) {
                if (document.getElementById("<%=hfPrePrcID.ClientID %>").value == args.get_dataItem()["pre_prc_id"]) {
                    sender.get_masterTableView().selectItem(args.get_item().get_element());
                }
            }

            function rcbPrcCode_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find(sender.get_id().replace("rcbPrcCode", "rtbProccodeDescrip")).set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    document.getElementById("<%= hfPrcID.clientID%>").value = args.get_item().get_attributes().getAttribute("prc_id");
                }
            }

            function rcbPrcCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    $find(sender.get_id().replace("rcbPrcCode", "rtbProccodeDescrip")).set_value("");
                    document.getElementById("<%= hfPrcID.clientID%>").value = "";
                }
            }

            function rcbPrcCode_OnClientItemRequesting(sender, args) {
                args.get_context()["match"] = sender.get_text();
            }


            function cvProcedure_ClientValidationFunction(sender, args) {
                var rcbPrcCode = $find(sender.id.replace("cvProcedure", "rcbPrcCode"));
                if (rcbPrcCode.get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }

            }

            function BindEmptyProcCodeDtl() {
                var rgProcedure = $find("<%= rgProcedure.ClientID %>").get_masterTableView();
                rgProcedure.clearSelectedItems();
                rgProcedure.set_virtualItemCount(0);
                rgProcedure.set_dataSource(new Array());
                rgProcedure.dataBind();
                rgProcedure_OnGridCreated($find("<%= rgProcedure.ClientID %>"), '');

            }

            function lnkProcCodeShowFilter_OnClientClick(sender, args) {
                if (sender.innerHTML == "Show Filter") {
                    if (document.getElementById("<%= hfPrecertID.ClientID%>").value == "") {
                        alert("Please select /create a Precert");
                        return false;
                    }
                    CompareValues();
                    if (CompFlag == "Y") {
                        CompFlag = "N";
                        return false;
                    }
                    $find("<%= rgProcedure.ClientID%>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgProcedure.ClientID%>").get_element(), "lnkProcCodeClearFilter").style.display = "";
                    rgProcedure_OnGridCreated($find("<%= rgDiagnosis.ClientID%>"), '');
                }
                else {
                    $find("<%= rgProcedure.ClientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgProcedure.ClientID%>").get_element(), "lnkProcCodeClearFilter").style.display = "none";
                    ClearFilterDiagnosis();
                }
                return false;
            }


            function ClearFilterProccodes() {
                var rgProcedure = $find("<%= rgProcedure.ClientID%>");
                var filterRow = $telerik.$(rgProcedure.get_element()).find(".rgFilterRow");
                var prc_code = $telerik.findElement(filterRow[0], "prc_code");
                var description = $telerik.findElement(filterRow[0], "description");

                rgProcedure.get_masterTableView().get_filterExpressions().clear();

                if (prc_code.value != "" || description.value != "") {
                    var rgProcedure = $find("<%= rgDiagnosis.ClientID%>").get_masterTableView();
                    if (rgProcedure.get_selectedItems().length == 0) {
                        BindEmptyProcCodeDtl();
                    }
                    else {
                        Bindrgrecord();
                    }
                }
                prc_code.value = "";
                description.value = "";
            }

            function lnkProcCodeClearFilter_OnClientClick(sender, args) {
                ClearFilterProccodes();
                return false;

            }

            function ProcCodesInsert_Click(sender) {
                if (document.getElementById("<%= hfPrecertID.ClientID %>").value == "") {
                    alert("Please select/create a Precert");
                    return false;
                }
                CompareValues();
                if (CompFlag == "Y") {
                    CompFlag = "N";
                    return false;
                }
                document.getElementById("<%=hfPrePrcID.ClientID %>").value = "";
                document.getElementById("<%= hfPrcID.clientID%>").value = "";
                $telerik.findControl(document, "rcbPrcCode").set_text("");
                $telerik.findControl(document, "rcbPrcCode").set_value("");
                $telerik.findControl(document, "rcbPrcCode").clearItems();
                $telerik.findControl(document, "rtbProccodeDescrip").set_value("");
                $find("<%= rwProcCode.ClientID%>").set_title("Add Procedure Code");
                $find("<%=rwProcCode.ClientID%>").show();
                $find("<%=rcbPrcCode.ClientID%>").get_inputDomElement().focus();
                return false;

            }

            function rbProccodeSave_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgProcedureCodes")) {
                    return false;
                }
                else {
                    if (document.getElementById("<%=hfPrePrcID.ClientID %>").value == "") {
                        Mode = "INSERT";
                    }
                    else
                        Mode = "UPDATE";

                    PageMethods.ManageProcedureCodes(document.getElementById("<%=hfPrePrcID.ClientID %>").value, document.getElementById("<%=hfPrcId.ClientID %>").value, document.getElementById("<%= hfPrecertID.ClientID %>").value, Mode, ManageProcedureCodesSuccess, FailureEvent);
                }
            }

            function rbProccodeCancel_OnClientClicking(sender, args) {
                $find("<%=rwProcCode.ClientID%>").close();
            }


            //--------------------Procedure Code - End -------------------------//

            function ManageProcedureCodesSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    $find("<%=ralpPreCerts .ClientID %>").hide("<%= tblPreCerts.ClientID %>");
                    $find("<%= rwProcCode.ClientID%>").close();
                    Bindrgrecord();
                    return false;
                }
                else {
                    $find("<%=ralpPreCerts .ClientID %>").hide("<%= tblPreCerts.ClientID %>");
                    alert(result.split("|")[1]);
                }
            }

            function imgRefresh_OnClientClick(sender) {
                if (document.getElementById("<%= hfPrecertID.ClientID %>").value == "") {
                    alert("Please select the Pre-cert");
                }
                if (document.getElementById("<%= hfPrecertID.ClientID %>").value != "") {
                    CompareValues();
                    if (CompFlag == "Y") {
                        CompFlag = "N";
                        return false;
                    }
                    else {
                        Bindrgrecord();
                    }
                }

                return false;
            }

            function ManageDiagnosisSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%=hfPreDxID.ClientID %>").value = result.split("|")[1];
                    $find("<%=ralpPreCerts .ClientID %>").hide("<%= tblPreCerts.ClientID %>");
                    $find("<%= rwDiagCode.ClientID%>").close();
                    Bindrgrecord();
                    return false;
                }
                else {
                    $find("<%=ralpPreCerts .ClientID %>").hide("<%= tblPreCerts.ClientID %>");
                    alert(result.split("|")[1]);
                }
            }


            function imgPrecert_OnClientClick(sender) {
                CompareValues();
                if (CompFlag == "Y") {
                    CompFlag = "N";
                }
                else {
                    ucPrecertSearch();
                }
                return false;
            }

            function imgPatient_OnClientClick(sender) {
                ucPartySearch();
                return false;
            }

            function ucPartySearchReturn(Patient_pty_id) {
                document.getElementById("<%= hfPatientPtyID.ClientID %>").value = Patient_pty_id;
                wsBackStage.GetPartyInfo(Patient_pty_id, GetPartyInfoSuccess, GetParytFailure);
            }

            function GetPartyInfoSuccess(partyInfo) {
                $telerik.findControl(document, "rtbPatientSSN").set_value(partyInfo.split("|")[0]);
                $telerik.findControl(document, "rtbPatientName").set_value(partyInfo.split("|")[3] + ", " + partyInfo.split("|")[1] + " " + partyInfo.split("|")[2]);
                $telerik.findControl(document, "rtbMemberId").set_value(partyInfo.split("|")[8]);
            }

            function GetParytFailure(result) {
                alert(result.get_message());
            }

            function Bindrgrecord(sender, args) {
                    if (document.getElementById("<%= hfPrecertID.ClientID %>").value != "") {
                    $find("<%=ralpPreCerts .ClientID %>").show("<%= tblPreCerts.ClientID %>");
                    PageMethods.BindPrecerts(document.getElementById("<%= hfPrecertID.ClientID %>").value, BindPrecertsSuccess, FailureEvent);
                }
                return false;
            }

            function BindPrecertsSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    $telerik.findControl(document, "txbCode").set_value(result.split("|")[1]);
                    Code = result.split("|")[1];

                    if (result.split("|")[2] != "")
                        $telerik.findControl(document, "rtbPreDescription").set_value(result.split("|")[2]);
                    else
                        $telerik.findControl(document, "rtbPreDescription").set_value("");
                    Precert_desc = result.split("|")[2];

                    if (result.split("|")[3] != "") {
                        $telerik.findControl(document, "rdpPrecertDate").set_selectedDate(new Date(result.split("|")[3]));
                        Precert_Date = new Date(result.split("|")[3]);
                    }
                    else {
                        Precert_Date = null;
                        $telerik.findControl(document, "rdpPrecertDate").set_selectedDate(null);
                    }

                    if (result.split("|")[4] != "") {
                        $telerik.findControl(document, "rdpContDate").set_selectedDate(new Date(result.split("|")[4]));
                        Contact_Date = new Date(result.split("|")[4]);
                    }
                    else {
                        $telerik.findControl(document, "rdpContDate").set_selectedDate(null);
                        Contact_Date = null;
                    }

                    $telerik.findControl(document, "rtbContDateDesc").set_value(result.split("|")[5]);
                    Contact_By = result.split("|")[5];

                    if (result.split("|")[6] != "") {
                        $telerik.findControl(document, "rdpSchdAuthDate").set_selectedDate(new Date(result.split("|")[6]));
                        Schd_Auth_date = new Date(result.split("|")[6]);
                    }
                    else {
                        $telerik.findControl(document, "rdpSchdAuthDate").set_selectedDate(null);
                        Schd_Auth_date = null;
                    }

                    if (result.split("|")[7] != "") {
                        $telerik.findControl(document, "rdpSurgDate").set_selectedDate(new Date(result.split("|")[7]));
                        Surg_Date = new Date(result.split("|")[7]);
                    }
                    else {
                        $telerik.findControl(document, "rdpSurgDate").set_selectedDate(null);
                        Surg_Date = null;
                    }

                    if (result.split("|")[8] != "") {
                        $telerik.findControl(document, "rdpReviewDate").set_selectedDate(new Date(result.split("|")[8]));
                        Review_Date = new Date(result.split("|")[8]);
                    }
                    else {
                        $telerik.findControl(document, "rdpReviewDate").set_selectedDate(null);
                        Review_Date = null;
                    }

                    $telerik.findControl(document, "rtbReviewDate").set_value(result.split("|")[9]);
                    Reviwed_by = result.split("|")[9];
                    if (result.split("|")[10] == "Y") {
                        document.getElementById("<%= cbSSORequired.ClientID %>").checked = true;
                        SSO_Req = true;
                    }
                    else {
                        document.getElementById("<%= cbSSORequired.ClientID %>").checked = false;
                        SSO_Req = false;
                    }
                    if (result.split("|")[11] != "") {
                        $telerik.findControl(document, "rdpSymptomDate").set_selectedDate(new Date(result.split("|")[11]));
                        Symp_Start_Date = new Date(result.split("|")[11]);
                    }
                    else {
                        $telerik.findControl(document, "rdpSymptomDate").set_selectedDate(null);
                        Symp_Start_Date = null;
                    }
                    $telerik.findControl(document, "rtbRCTeam").set_value(result.split("|")[12]);
                    Rc_Team = result.split("|")[12];
                    $telerik.findControl(document, "rtbHHCDays").set_value(result.split("|")[13]);
                    HHC_Days = result.split("|")[13];
                    $telerik.findControl(document, "rtbInitialReqDays").set_value(result.split("|")[14]);
                    Initial_req_Days = result.split("|")[14];
                    $telerik.findControl(document, "rtbTotalReqDays").set_value(result.split("|")[15]);
                    Tot_Req_Days = result.split("|")[15];
                    $telerik.findControl(document, "rtbTotalGrantedDays").set_value(result.split("|")[16]);
                    Total_gra_Days = result.split("|")[16];
                    $telerik.findControl(document, "rtbEstimatedCost").set_value(result.split("|")[17]);
                    Estimated_Cost = result.split("|")[17];
                    $telerik.findControl(document, "rtbDisChargeInfo").set_value(result.split("|")[18]);
                    Discharge_info = result.split("|")[18];
                    if (result.split("|")[19] == "N") {
                        document.getElementById("<%= cbNoAuthorization.ClientID %>").checked = false;
                        No_Auth = false;
                    }
                    else {
                        document.getElementById("<%= cbNoAuthorization.ClientID %>").checked = true;
                        No_Auth = true;
                    }
                    if (result.split("|")[20] == "N") {
                        document.getElementById("<%= cbLateAuthorization.ClientID %>").checked = false;
                        Late_Auth = false;
                    }
                    else {
                        document.getElementById("<%= cbLateAuthorization.ClientID %>").checked = true;
                        Late_Auth = true;
                    }
                    if (result.split("|")[21] == "N") {
                        document.getElementById("<%= cbSameDayAdmission.ClientID %>").checked = false;
                        SameDay_Auth = false;
                    }
                    else {
                        document.getElementById("<%= cbSameDayAdmission.ClientID %>").checked = true;
                        SameDay_Auth = true;
                    }
                    $telerik.findControl(document, "rcbBeneCodeEdit").set_text(result.split("|")[22]);
                    $telerik.findControl(document, "rcbBeneCodeEdit").set_value(result.split("|")[52]);
                    $telerik.findControl(document, "rtbBeneCodeDescEdit").set_value(result.split("|")[23]);
                    BenCode_id = result.split("|")[52];

                    $telerik.findControl(document, "rcbAdmission").set_text(result.split("|")[24]);
                    $telerik.findControl(document, "rcbAdmission").set_value(result.split("|")[36]);
                    $telerik.findControl(document, "rtbAdmissionDescEdit").set_value(result.split("|")[25]);
                    Adm_id = result.split("|")[36];

                    $telerik.findControl(document, "rcbActueCode").set_text(result.split("|")[26]);
                    $telerik.findControl(document, "rcbActueCode").set_value(result.split("|")[37]);
                    $telerik.findControl(document, "rtbActueCodeEdit").set_value(result.split("|")[27]);
                    AcuteCode_id = result.split("|")[37];

                    $telerik.findControl(document, "rcbContactEdit").set_text(result.split("|")[28]);
                    $telerik.findControl(document, "rcbContactEdit").set_value(result.split("|")[38]);
                    $telerik.findControl(document, "rtbContactNameEdit").set_value(result.split("|")[29]);
                    Contact_id = result.split("|")[38];

                    $telerik.findControl(document, "rcbReasonCode").set_text(result.split("|")[30]);
                    $telerik.findControl(document, "rcbReasonCode").set_value(result.split("|")[35]);
                    $telerik.findControl(document, "rtbReasonCodeEdit").set_value(result.split("|")[31]);
                    Reasoncode_id = result.split("|")[35];

                    $telerik.findControl(document, "rcbDenialCode").set_text(result.split("|")[32]);
                    $telerik.findControl(document, "rcbDenialCode").set_value(result.split("|")[34]);
                    $telerik.findControl(document, "rtbDenialCodeEdit").set_value(result.split("|")[33]);
                    Denialcode_id = result.split("|")[34];

                    $telerik.findControl(document, "rtbReqForEdit").set_value(result.split("|")[39]);
                    $telerik.findControl(document, "rcbReqFor").set_text(result.split("|")[40]);
                    $telerik.findControl(document, "rcbReqFor").set_value(result.split("|")[41]);
                    Reqfor_id = result.split("|")[41];

                    $telerik.findControl(document, "rtbPatientSSN").set_value(result.split("|")[42]);
                    Pat_SSN = result.split("|")[42];
                    $telerik.findControl(document, "rtbMemberId").set_value(result.split("|")[58]);
                    Pat_Member_id = result.split("|")[58];
                    $telerik.findControl(document, "rtbProviderSSN").set_value(result.split("|")[43]);
                    Prov_SSN = result.split("|")[43];
                    $telerik.findControl(document, "rtbHospitalSSN").set_value(result.split("|")[44]);
                    Hosp_SSN = result.split("|")[44];
                    $telerik.findControl(document, "rtbRefPhySSN").set_value(result.split("|")[45]);
                    RefPhy_SSN = result.split("|")[45];
                    $telerik.findControl(document, "rtbSSOProvSSN").set_value(result.split("|")[46]);
                    SSOProv_SSN = result.split("|")[46];
                    $telerik.findControl(document, "rtbPatientName").set_value(result.split("|")[47]);
                    Pat_Name = result.split("|")[47];
                    $telerik.findControl(document, "rtbHospitalName").set_value(result.split("|")[48]);
                    Hosp_Name = result.split("|")[48];
                    $telerik.findControl(document, "rtbRefPhysicianName").set_value(result.split("|")[49]);
                    RefPhy_Name = result.split("|")[49];
                    $telerik.findControl(document, "rtbSSOProviderName").set_value(result.split("|")[50]);
                    SSOProv_Name = result.split("|")[50];
                    $telerik.findControl(document, "rtbProviderName").set_value(result.split("|")[51]);
                    Prov_Name = result.split("|")[51];

                    document.getElementById("<%= hfPatientPtyID.ClientID %>").value = result.split("|")[53];
                    document.getElementById("<%= hfProviderPtyID.ClientID %>").value = result.split("|")[54];
                    document.getElementById("<%= hfRefPhysicianPtyID.ClientID %>").value = result.split("|")[55];
                    document.getElementById("<%= hfSSOProviderPtyID.ClientID %>").value = result.split("|")[56];
                    document.getElementById("<%= hfPreConTypID.ClientID %>").value = result.split("|")[38];
                    document.getElementById("<%= hfBenID.ClientID %>").value = result.split("|")[52];
                    document.getElementById("<%= hfPreAdmID.ClientID %>").value = result.split("|")[36];
                    document.getElementById("<%= hfPreAcuID.ClientID %>").value = result.split("|")[37];
                    document.getElementById("<%= hfPreReaID.ClientID %>").value = result.split("|")[35];
                    document.getElementById("<%= hfHospitalPtyID.ClientID %>").value = result.split("|")[57];
                    document.getElementById("<%= hfIneID.ClientID %>").value = result.split("|")[34];
                    document.getElementById("<%= hfIRevID.ClientID %>").value = result.split("|")[41];

                    $telerik.findElement(document, "imgNew").style.display = '';
                    $telerik.findElement(document, "rbPrecertInsert").style.display = 'none';
                    $telerik.findElement(document, "rbPrecertCancel").style.display = 'none';
                    $telerik.findElement(document, "rbUpdate").style.display = '';
                    $telerik.findElement(document, "rbCancel").style.display = '';
                    $telerik.findElement(document, "rbDelete").style.display = '';               
                    document.getElementById("imgPatient").disabled = true;
                    PageMethods.BindDiagnosis(document.getElementById("<%= hfPrecertID.ClientID %>").value,
                                                  $find("<%= rgDiagnosis.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                                                  $find("<%= rgDiagnosis.ClientID%>").get_masterTableView().get_filterExpressions().toList()
                                                  , BindDiagnosisSuccess, FailureEvent)
                }
                else {
                    alert(result.split("|")[1]);
                    $find("<%=ralpPreCerts .ClientID %>").hide("<%= tblPreCerts.ClientID %>");
                    return false;
                }
                return false;
            }


            function BindDiagnosisSuccess(DiagDetailsList) {
                var rgDiagnosis = $find("<%= rgDiagnosis .ClientID%>").get_masterTableView();
                if (DiagDetailsList.length > 0) {
                    if (DiagDetailsList[0].ErrMsg == "SUCCESS") {
                        rgDiagnosis.set_virtualItemCount(DiagDetailsList[0].rows_count);
                        rgDiagnosis.set_dataSource(DiagDetailsList);
                        rgDiagnosis.dataBind();
                        rgDiagnosis_OnGridCreated($find("<%= rgDiagnosis.ClientID %>"), '');
                        if (rgDiagnosis.get_selectedItems().length == 0 || Mode == "DELETE")
                            rgDiagnosis.selectItem(rgDiagnosis.get_dataItems()[0].get_element());

                    }
                    else {
                        alert(DiagDetailsList[0].ErrMsg);

                    }
                }
                else {
                    BindEmptyDiagDtl();
                }
                PageMethods.BindProcCodes(document.getElementById("<%= hfPrecertID.ClientID %>").value,
                                          $find("<%= rgProcedure.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                          $find("<%=rgProcedure.ClientID%>").get_masterTableView().get_filterExpressions().toList(),
                                          BindProcCodesSuccess, FailureEvent);
            }

            function BindProcCodesSuccess(PercertProcCodeList) {
                var rgProcedure = $find("<%= rgProcedure.ClientID%>").get_masterTableView();
                if (PercertProcCodeList.length > 0) {
                    if (PercertProcCodeList[0].ErrMsg == "SUCCESS") {
                        rgProcedure.set_virtualItemCount(PercertProcCodeList[0].rows_count);
                        rgProcedure.set_dataSource(PercertProcCodeList);
                        rgProcedure.dataBind();
                        rgProcedure_OnGridCreated($find("<%= rgProcedure.ClientID %>"), '');
                        if (rgProcedure.get_selectedItems().length == 0 || Mode == "DELETE")
                            rgProcedure.selectItem(rgProcedure.get_dataItems()[0].get_element());
                        $find("<%=ralpPreCerts .ClientID %>").hide("<%= tblPreCerts.ClientID %>");
                    }
                    else {
                        alert(PercertProcCodeList[0].ErrMsg);

                    }
                }
                else {
                    $find("<%=ralpPreCerts .ClientID %>").hide("<%= tblPreCerts.ClientID %>");
                    BindEmptyProcCodeDtl();
                }
            }

            function FailureEvent(result) {
                $find("<%=ralpPreCerts .ClientID %>").hide("<%= tblPreCerts.ClientID %>");
                alert(result.get_message());
            }

            function ucPatientSearchReturn(pty_id, lastName, firstName, MiddleInitial, SSN) {
                document.getElementById("<%= hfPatientPtyID.ClientID %>").value = pty_id;
                if (MiddleInitial != null) {
                    $find("<%= hfPtyName.ClientID %>").set_value(lastName + ", " + firstName + " " + MiddleInitial);
                }
                else {
                    $find("<%= hfPtyName.ClientID %>").set_value(lastName + ", " + firstName);
                }
            }


            //=======Contact LOV==========//

            function rcbContact_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfPreConTypID.ClientID %>").value = sender.get_value();
                    $telerik.findControl(document, "rtbContactNameEdit").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                }
            }

            function rcbContactEdit_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    document.getElementById("<%= hfPreConTypID.ClientID %>").value = "";
                    $telerik.findControl(document, "rtbContactNameEdit").set_value("");
                }
            }

            //========BENEFIT CODE===============//

            function rcbBeneCode_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfBenID.ClientID %>").value = sender.get_value();
                    $telerik.findControl(document, "rtbBeneCodeDescEdit").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                }
            }

            function rcbBeneCodeEdit_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    document.getElementById("<%= hfBenID.ClientID %>").value = "";
                    $telerik.findControl(document, "rtbBeneCodeDescEdit").set_value("");
                }
            }

            //=====ADMISSION-LOV==========//

            function rcbAdmission_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfPreAdmID.ClientID %>").value = sender.get_value();
                    $telerik.findControl(document, "rtbAdmissionDescEdit").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                }
            }

            function rcbAdmission_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    document.getElementById("<%= hfPreAdmID.ClientID %>").value = "";
                    $telerik.findControl(document, "rtbAdmissionDescEdit").set_value("");
                }
            }

            //=======ACUTECOD-LOV==================//

            function rcbActueCode_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfPreAcuID.ClientID %>").value = sender.get_value();
                    $telerik.findControl(document, "rtbActueCodeEdit").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                }
            }

            function rcbActueCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    document.getElementById("<%= hfPreAcuID.ClientID %>").value = "";
                    $telerik.findControl(document, "rtbActueCodeEdit").set_value("");
                }
            }

            //====Reason Code-Begin========//
            function rcbReasonCode_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfPreReaID.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("pre_rea_id");
                    $telerik.findControl(document, "rtbReasonCodeEdit").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                }
            }

            function rcbReasonCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    document.getElementById("<%= hfPreReaID.ClientID %>").value = "";
                    $telerik.findControl(document, "rtbReasonCodeEdit").set_value("");
                }
            }

            //====Reason Code-End=============//

            //========DenialCode-Begin============//
            function rcbDenialCode_OnClientItemsRequesting(sender, args) {
                args.get_context()["match"] = sender.get_text();
            }

            function rcbDenialCode_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfIneID.ClientID %>").value = sender.get_value();
                    $telerik.findControl(document, "rtbDenialCodeEdit").set_value(sender.get_selectedItem().get_attributes().getAttribute("ine_comment"));
                }
            }
            function rcbDenialCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    document.getElementById("<%= hfIneID.ClientID %>").value = "";
                    $telerik.findControl(document, "rtbDenialCodeEdit").set_value("");
                }
            }



            //==========REQUEST FOR-LOV===============//
            function rcbReqFor_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfIRevID.ClientID %>").value = sender.get_value();
                    $telerik.findControl(document, "rtbReqForEdit").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                }
            }

            function rcbReqFor_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    document.getElementById("<%= hfIRevID.ClientID %>").value = "";
                    $telerik.findControl(document, "rtbReqForEdit").set_value("");
                }
            }

            function rbUpdate_OnClientClicking(sender, args) {
                var pre_cert_id;
                if (document.getElementById("<%=hfPrecertID.ClientID %>").value != "") {
                    Mode = "UPDATE";

                    pre_cert_id = document.getElementById("<%=hfPrecertID.ClientID %>").value;
                }
                ReturnValues(pre_cert_id, Mode);
                return false;

            }

            function rbPrecertSave_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("valPreCerts")) {
                    args.set_cancel(true);
                }
                else {
                    var pre_cert_id;
                    if (document.getElementById("<%=hfPrecertID.ClientID %>").value == "") {
                        Mode = "INSERT";
                        pre_cert_id = "";
                    }
                    ReturnValues(pre_cert_id, Mode);
                    $telerik.findElement(document, "rbUpdate").style.display = '';
                    $telerik.findElement(document, "rbCancel").style.display = '';
                    $telerik.findElement(document, "rbDelete").style.display = '';
                    $telerik.findElement(document, "rbPrecertCancel").style.display = 'none';
                    $telerik.findElement(document, "rbPrecertInsert").style.display = 'none';

                    return false;
                }
            }

            function ReturnValues(pre_cert_id, Mode) {
                var contact_date, schd_auth_date, surg_date, review_date, symptom_start_date;
                var pre_description = $telerik.findControl(document, "rtbPreDescription").get_value();

                var pre_date = new Date($telerik.findControl(document, "rdpPrecertDate").get_selectedDate()).format("dd-MMM-yy");
                if ($find("rdpContDate").get_selectedDate() == null)
                    contact_date = "";
                else
                    var contact_date = new Date($telerik.findControl(document, "rdpContDate").get_selectedDate()).format("dd-MMM-yy");
                var contact_by = $telerik.findControl(document, "rtbContDateDesc").get_value();
                if ($find("rdpSchdAuthDate").get_selectedDate() == null)
                    schd_auth_date = ""
                else
                    schd_auth_date = new Date($telerik.findControl(document, "rdpSchdAuthDate").get_selectedDate()).format("dd-MMM-yy");
                if ($find("rdpSurgDate").get_selectedDate() == null)
                    surg_date = "";

                else
                    surg_date = new Date($telerik.findControl(document, "rdpSurgDate").get_selectedDate()).format("dd-MMM-yy");
                if ($find("rdpReviewDate").get_selectedDate() == null)
                    review_date = "";
                else
                    review_date = new Date($telerik.findControl(document, "rdpReviewDate").get_selectedDate()).format("dd-MMM-yy");
                var reviewed_by = $telerik.findControl(document, "rtbReviewDate").get_value();
                var sso_req = ((document.getElementById("<%= cbSSORequired.ClientID %>").checked == true) ? "Y" : "N");
                if ($find("rdpSymptomDate").get_selectedDate() == null)
                    symptom_start_date = "";
                else
                    symptom_start_date = new Date($telerik.findControl(document, "rdpSymptomDate").get_selectedDate()).format("dd-MMM-yy");
                var rc_team = $telerik.findControl(document, "rtbRCTeam").get_value();
                var hhc_days = $telerik.findControl(document, "rtbHHCDays").get_value();
                var initial_req_days = $telerik.findControl(document, "rtbInitialReqDays").get_value();
                var total_req_days = $telerik.findControl(document, "rtbTotalReqDays").get_value();
                var total_granted_days = $telerik.findControl(document, "rtbTotalGrantedDays").get_value();
                var estimated_cost = $telerik.findControl(document, "rtbEstimatedCost").get_value();
                if (estimated_cost == "") {
                    estimated_cost = 0.00;
                }
                var discharge_info = $telerik.findControl(document, "rtbDisChargeInfo").get_value();
                var auth_flag = ((document.getElementById("<%= cbNoAuthorization.ClientID %>").checked == true) ? "Y" : "N");
                var late_auth_flag = ((document.getElementById("<%= cbLateAuthorization.ClientID %>").checked == true) ? "Y" : "N");
                var sameday_auth_flag = ((document.getElementById("<%= cbSameDayAdmission.ClientID %>").checked == true) ? "Y" : "N");
                var bene_id = document.getElementById("<%= hfBenID.ClientID %>").value;
                var req_for_id = document.getElementById("<%= hfIRevID.ClientID %>").value
                var reason_code_id = document.getElementById("<%= hfPreReaID.ClientID %>").value
                var contact_id = document.getElementById("<%=hfPreConTypID.ClientID %>").value;
                var admision_id = document.getElementById("<%= hfPreAdmID.ClientID %>").value
                var acute_id = document.getElementById("<%= hfPreAcuID.ClientID %>").value
                var denial_code_id = document.getElementById("<%= hfIneID.ClientID %>").value
                var pat_pty_id = document.getElementById("<%= hfPatientPtyID.clientID%>").value
                var ref_phy_pty_id = document.getElementById("<%= hfRefPhysicianPtyID.clientID%>").value;
                var sso_prov_pty_id = document.getElementById("<%= hfSSOProviderPtyID.clientID%>").value;
                var hospital_pty_id = document.getElementById("<%= hfHospitalPtyID.clientID%>").value;
                var prov_pty_id = document.getElementById("<%= hfProviderPtyID.clientID%>").value;
                $find("<%=ralpPreCerts .ClientID %>").show("<%= tblPreCerts.ClientID %>");
                PageMethods.ManagePrecerts(pre_cert_id, Mode, pre_description, pre_date, contact_date, contact_by, schd_auth_date, surg_date, review_date,
                    reviewed_by, sso_req, symptom_start_date, rc_team, hhc_days, initial_req_days, total_req_days, total_granted_days, estimated_cost,
                    discharge_info, auth_flag, late_auth_flag, sameday_auth_flag, bene_id, req_for_id, reason_code_id, contact_id, admision_id, acute_id, denial_code_id,
                    pat_pty_id, ref_phy_pty_id, sso_prov_pty_id, hospital_pty_id, prov_pty_id, ManagePrecertsSuccess, FailureEvent);
                return false;
            }

            function ManagePrecertsSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    $find("<%=ralpPreCerts .ClientID %>").show("<%= tblPreCerts.ClientID %>");
                    document.getElementById("<%=hfPrecertID.ClientID %>").value = result.split("|")[1];
                    $telerik.findControl(document, "txbCode").set_value(result.split("|")[1]);
                    Bindrgrecord();
                    $find("<%=ralpPreCerts .ClientID %>").hide("<%= tblPreCerts.ClientID %>");
                }
                else if (result.split("|")[0] == "ERROR") {
                    $find("<%=ralpPreCerts .ClientID %>").hide("<%= tblPreCerts.ClientID %>");
                    alert(result.split("|")[1]);
                }
                $find("<%=ralpPreCerts .ClientID %>").hide("<%= tblPreCerts.ClientID %>");
                return false;
            }

            function rbPrecertCancel_OnClientClicking(sender, args) {
                BindEmptyPrecert();
            }

            function rbCancel_OnClientClicking(sender, args) {
                Bindrgrecord();
                return false;
            }

            function rbDelete_OnClientClicking(sender, args) {
                if (confirm("Are you sure you want to delete this Precert?") == true) {
                    Mode = "DELETE";
                    var pre_cert_id = document.getElementById("<%=hfPrecertID.ClientID %>").value;
                    $find("<%=ralpPreCerts .ClientID %>").show("<%= tblPreCerts.ClientID %>");
                    PageMethods.ManagePrecerts(pre_cert_id, Mode, "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "",
                                                  "", "", "", "", "", ManagePrecertsSuccess, FailureEvent);

                }
                else {
                    args.set_cancel(true);
                }
            }

            function btnPrecertSearch_OnClientClicked(sender) {
                document.getElementById("<%=hfSearchField.clientID %>").value = "PATIENT";
                if (document.getElementById("<%= hfPrecertID.ClientID %>").value == "") {
                    document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfPagevalidator").value = "Accum_Adjust";
                    document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfUcName").value = "Search Patient for Precerts";
                    ucSearchEmployee();
                }
                else {
                    PageMethods.GetClaimCount(document.getElementById("<%=hfPrecertID.clientID %>").value, GetClaimCountSuccess, GetClaimCountFailure);
                    return false;
                }              
            }

            function GetClaimCountSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    if (result.split("|")[1] > 0) {
                        alert("Pre-Cert is already associated with a claim");
                        return false;
                    }
                    else {
                        document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfPagevalidator").value = "Accum_Adjust";
                        document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfUcName").value = "Search Patient for Precerts";
                        ucSearchEmployee();
                    }
                }
                else {
                    alert(result.split("|")[1]);
                    return false;
                }
            }

            function GetClaimCountFailure(result) {
                alert(result.get_message());
            }

            function btnHospitalSearch_OnClientClicked(sender, args) {
                document.getElementById("<%=hfSearchField.clientID %>").value = "HOSPITAL";
                document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfPagevalidator").value = "Accum_Adjust";
                document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfUcName").value = "Search Provider for Precerts";
                ucSearchEmployee();
            }

            function rbtnProvider_OnClientClicked(sender, args) {
                document.getElementById("<%=hfSearchField.clientID %>").value = "PROVIDER";
                document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfPagevalidator").value = "Accum_Adjust";
                document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfUcName").value = "Search Provider for Precerts";
                ucSearchEmployee();
            }

            function rbtnRefPhysician_OnClientClicked(sender, args) {
                document.getElementById("<%=hfSearchField.clientID %>").value = "REF_PHYSICIAN"
                document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfPagevalidator").value = "Accum_Adjust";
                document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfUcName").value = "Search Provider for Precerts";
                ucSearchEmployee();
            }

            function rbtnSSOProvider_OnClientClicked(sender, args) {
                document.getElementById("<%=hfSearchField.clientID %>").value = "SSO_PROVIDER";
                document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfPagevalidator").value = "Accum_Adjust";
                document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfUcName").value = "Search Provider for Precerts";
                ucSearchEmployee();
            }

            function ReturnSearchEmployee(pty_id, DtlFirstName, Name, Gender, DtlSSN,member_id, MarialStatus, DtlDOB, DtlMI) {
                var searchField = document.getElementById("<%=hfSearchField.clientID %>").value;
                var l_name = Name + " , " + DtlFirstName + " " + DtlMI;

                //Patient 
                if (searchField == "PATIENT") {
                    document.getElementById("<%= hfPatientPtyID.clientID%>").value = pty_id;
                    $telerik.findControl(document, "rtbPatientSSN").set_value(DtlSSN);
                    $telerik.findControl(document, "rtbPatientName").set_value(l_name);
                    $telerik.findControl(document, "rtbMemberId").set_value(member_id);
                    $find("<%= rwPatientSSN.ClientID %>").close();
                }
                //Hospital
                if (searchField == "HOSPITAL") {
                    document.getElementById("<%= hfHospitalPtyID.clientID%>").value = pty_id;
                    $telerik.findControl(document, "rtbHospitalSSN").set_value(DtlSSN);
                    $telerik.findControl(document, "rtbHospitalName").set_value(l_name);
                    $find("<%= rwPatientSSN.ClientID %>").close();
                }
                //Provider
                if (searchField == "PROVIDER") {
                    document.getElementById("<%= hfProviderPtyID.clientID%>").value = pty_id;
                    $telerik.findControl(document, "rtbProviderSSN").set_value(DtlSSN);
                    $telerik.findControl(document, "rtbProviderName").set_value(l_name);
                    $find("<%= rwPatientSSN.ClientID %>").close();
                }
                //Ref Physician
                if (searchField == "REF_PHYSICIAN") {
                    document.getElementById("<%= hfRefPhysicianPtyID.clientID%>").value = pty_id;
                    $telerik.findControl(document, "rtbRefPhySSN").set_value(DtlSSN);
                    $telerik.findControl(document, "rtbRefPhysicianName").set_value(l_name);
                    $find("<%= rwPatientSSN.ClientID %>").close();
                }
                //SSO Provider
                if (searchField == "SSO_PROVIDER") {
                    document.getElementById("<%= hfSSOProviderPtyID.clientID%>").value = pty_id;
                    $telerik.findControl(document, "rtbSSOProvSSN").set_value(DtlSSN);
                    $telerik.findControl(document, "rtbSSOProviderName").set_value(l_name);
                    $find("<%= rwPatientSSN.ClientID %>").close();
                }
            }

            function rgSSN_OnGridCreated(sender, args) {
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
                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.67;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";

            }

            function imgSSN_OnClientClick(sender, Title) {
                $find("<%= rtbrwSSN.ClientID%>").set_value("");
                $find("<%= rtbrwPtyName.ClientID%>").set_value("");
                $find("<%= rdpEffDate.ClientID%>").set_selectedDate(null);
                $find("<%=rwSSN.ClientID %>").set_title(Title);
                $find("<%=rwSSN.ClientID %>").show();
                $find("<%= rgSSN.ClientID%>").clearSelectedItems();
                EmptyGrid();
                return false;
            }

            function imgDel_OnClientClick(sender, Title) {
                if (Title == "Provider") {
                    document.getElementById("<%= hfProviderPtyID.ClientID %>").value = "";
                    $telerik.findControl(document, "rtbProviderSSN").set_value("");
                    $telerik.findControl(document, "rtbProviderName").set_value("");
                }
                else if (Title == "Ref Physician") {
                    document.getElementById("<%= hfRefPhysicianPtyID.ClientID  %>").value = "";
                    $telerik.findControl(document, "rtbRefPhySSN").set_value("");
                    $telerik.findControl(document, "rtbRefPhysicianName").set_value("");
                }
                else if (Title == "SSO Provider") {
                    document.getElementById("<%= hfSSOProviderPtyID.ClientID  %>").value = "";
                    $telerik.findControl(document, "rtbSSOProvSSN").set_value("");
                    $telerik.findControl(document, "rtbSSOProviderName").set_value("");
                }
                return false;
            }

            function EmptyGrid() {
                $find("<%= rgSSN.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%=rgSSN.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%=rgSSN.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwSSN.ClientID %>").set_height(230);
                $find("<%= rgSSN.ClientID %>").GridDataDiv.style.height = "50px"
                $find("<%= rtbrwSSN.ClientID%>").focus();
                return false;
            }

            function BindGrid() {
                var filterCond = "";
                var masterTableView = $find("<%= rgSSN.ClientID%>").get_masterTableView();
                if ($find("<%= rtbrwSSN.ClientID%>").get_value() != "") {
                    if ($find("<%= rtbrwSSN.ClientID%>").get_value().length < 3) {
                        alert("Please enter more than two Numbers");
                        EmptyGrid();
                        return false;
                    }
                }
                if ($find("<%= rtbrwSSN.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND pav.fid_ssn like '" + $find("<%= rtbrwSSN.ClientID %>").get_value() + "%'";
                }
                if ($find("<%= rtbrwPtyName.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND pav.pty_name like '" + $find("<%= rtbrwPtyName.ClientID %>").get_value() + "%'";
                }
                if ($find("<%= rdpEffDate.ClientID%>").get_selectedDate() != null) {
                    filterCond = filterCond + " AND pav.effective_date  = '" + $find("<%= rdpEffDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + "' ";
                }
                if (filterCond != "") {
                    $find("<%=ralpPreCerts.ClientID %>").show("<%=rgSSN.ClientID %>");
                    PageMethods.GetSSN(masterTableView.get_sortExpressions().toString(), filterCond, GetSSNSuccess, GetSSNFailure);
                }
                else {
                    alert("Please enter search condition");
                    return false;
                }
            }

            function GetSSNSuccess(SSNList) {
                var rgSSN = $find("<%= rgSSN.ClientID %>").get_masterTableView();
                if (SSNList.length > 0) {
                    if (SSNList[0].ErrMsg == "SUCCESS") {
                        rgSSN.set_dataSource(SSNList)
                        rgSSN.dataBind();
                    }
                    else {
                        alert(SSNList[0].ErrMsg);
                    }
                }
                else {
                    EmptyGrid();
                }

                rgSSN_OnGridCreated($find("<%= rgSSN.ClientID %>"), '');
                $find("<%= ralpPreCerts.ClientID %>").hide("<%= rgSSN.ClientID %>");
                $find("<%=rwSSN.ClientID %>").show();
            }

            function GetSSNFailure(result) {
                $find("<%= ralpPreCerts.ClientID %>").hide("<%= rgSSN.ClientID %>");
                alert(result.get_message());
            }

            function rgSSN_OnCommand(sender, args) {
                BindGrid();
                args.set_cancel(true);
            }

            function rbFind_OnClientClicked(sender, args) {
                BindGrid();
            }

            function rgSSN_OnRowSelected(sender, args) {
                var MasterTable = sender.get_masterTableView();
                var Title = $find("<%=rwSSN.ClientID %>").get_title();
                if (Title == "Hospital") {
                    document.getElementById("<%= hfHospitalPtyID.ClientID  %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("pty_id");
                    $telerik.findControl(document, "rtbHospitalSSN").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("fid_ssn"));
                    $telerik.findControl(document, "rtbHospitalName").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("pty_name"));
                }
                else if (Title == "Provider") {
                    document.getElementById("<%= hfProviderPtyID.ClientID  %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("pty_id");
                    $telerik.findControl(document, "rtbProviderSSN").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("fid_ssn"));
                    $telerik.findControl(document, "rtbProviderName").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("pty_name"));
                }
                else if (Title == "Ref Physician") {
                    document.getElementById("<%= hfRefPhysicianPtyID.ClientID  %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("pty_id");
                    $telerik.findControl(document, "rtbRefPhySSN").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("fid_ssn"));
                    $telerik.findControl(document, "rtbRefPhysicianName").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("pty_name"));
                }
                else if (Title == "SSO Provider") {
                    document.getElementById("<%= hfSSOProviderPtyID.ClientID  %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("pty_id");
                    $telerik.findControl(document, "rtbSSOProvSSN").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("fid_ssn"));
                    $telerik.findControl(document, "rtbSSOProviderName").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("pty_name"));
                }
                $find("<%=rwSSN.ClientID %>").close();
                return false;
            }


        </script>
    </telerik:RadScriptBlock>
    <telerik:RadWindow ID="rwPatientSSN" EnableShadow="true" Behaviors="Move,Close,Resize"
        Width="850px" Height="400px" Top="20" Title="Search Provider for Precerts" Modal="true"
        Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true" runat="server">
        <ContentTemplate>
            <UC:ucSearchEmployee ID="ucSearchEmployee" runat="server" />
        </ContentTemplate>
    </telerik:RadWindow>
    <table id="tblPreCerts" runat="server" width="100%" style="table-layout: fixed;">
        <tr>
            <td>
                <UC:ucPartySearch ID="ucPartySearch" runat="server" />
                <UC:ucPrecert ID="ucPrecert" runat="server" />
                <asp:HiddenField ID="hfPatientPtyID" runat="server" />
                <asp:HiddenField ID="hfHospitalPtyID" runat="server" />
                <asp:HiddenField ID="hfProviderPtyID" runat="server" />
                <asp:HiddenField ID="hfPtyName" runat="server" />
                <asp:HiddenField ID="hfPrecertID" runat="server" />
                <asp:HiddenField ID="hfRefPhysicianPtyID" runat="server" />
                <asp:HiddenField ID="hfSSOProviderPtyID" runat="server" />
                <asp:HiddenField ID="hfPreConTypID" runat="server" />
                <asp:HiddenField ID="hfBenID" runat="server" />
                <asp:HiddenField ID="hfPreAdmID" runat="server" />
                <asp:HiddenField ID="hfPreAcuID" runat="server" />
                <asp:HiddenField ID="hfPreReaID" runat="server" />
                <asp:HiddenField ID="hfIneID" runat="server" />
                <asp:HiddenField ID="hfIRevID" runat="server" />
                <asp:HiddenField ID="hfDxID" runat="server" />
                <asp:HiddenField ID="hfPrcID" runat="server" />
                <asp:HiddenField ID="hfSearchField" runat="server" />
                <asp:HiddenField ID="hfPreDxID" runat="server" />
                <asp:HiddenField ID="hfSortOrder" runat="server" />
                <asp:HiddenField ID="hfPrcCode" runat="server" />
                <asp:HiddenField ID="hfPrePrcID" runat="server" />
            </td>
        </tr>
        <tr>
            <td>
                <table width="100%">
                    <tr>
                        <td valign="top">
                            <fieldset>
                                <legend>
                                    <asp:Label ID="lblprecerts" runat="server" Text="Pre-Cert"></asp:Label>
                                    <asp:ImageButton ID="imgPrevRec" runat="server" ImageUrl="~/Picture/PreviousRecord.png"
                                        Style="vertical-align: middle;" Width="15px" Height="15px" ToolTip="Previous Record"
                                        OnClientClick="return imgPrevNextRec_OnClientClick(this,'PREV')" />
                                    <asp:ImageButton ID="imgNextRec" runat="server" ImageUrl="~/Picture/NextRecord.png"
                                        Style="vertical-align: middle;" Width="15px" Height="15px" ToolTip="Next Record"
                                        OnClientClick="return imgPrevNextRec_OnClientClick(this,'NEXT')" />
                                </legend>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 5%; white-space: nowrap" valign="top">
                                            <asp:ImageButton ID="imgNew" runat="server" Height="18px" Width="18px" ToolTip="Add New Precert"
                                                ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return imgNew_OnClientClick(this)" />
                                            <asp:ImageButton ID="imgPrecert" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Precert" Width="18px" Height="18px" OnClientClick="return imgPrecert_OnClientClick(this)" />
                                        </td>
                                        <td style="width: 10%" valign="top">
                                            <asp:Label ID="lblPatient" runat="server" Text="Patient"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadTextBox ID="rtbPatientSSN" Width="89%" runat="server" ReadOnly="true"
                                                TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvPatient" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvPatientSSN" runat="server" ControlToValidate="rtbPatientSSN"
                                                Font-Size="Smaller" ErrorMessage="Please select Patient" ForeColor="Red" ValidationGroup="valPreCerts"
                                                Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                            <asp:ImageButton ID="imgPatient" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Patient" TabIndex="2" Width="18px" Height="18px" OnClientClick=" return imgPatient_OnClientClick(this);" />
                                        </td>
                                        <td style="width: 45%" valign="top">
                                            <telerik:RadTextBox ID="rtbPatientName" ReadOnly="true" Width="100%" runat="server"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 5%" align="left" valign="top">
                                            <telerik:RadButton ID="btnPrecertSearch" Width="100%" TabIndex="3"
                                                ToolTip="Search Patient" OnClientClicked="btnPrecertSearch_OnClientClicked" AutoPostBack="false"
                                                runat="server" Text="Search">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 5%" valign="top">
                                        </td>
                                         <td style="width: 10%" valign="top">
                                            <asp:Label ID="lblMemberId" runat="server" Width="100%" Text="Member ID"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadTextBox ID="rtbMemberId" ReadOnly="true" Width="89%" runat="server" TabIndex="4"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                            <asp:Label ID="lblCode" runat="server" Width="50%" Text="Code"></asp:Label>
                                        </td>
                                        <td style="width: 10%" valign="top">
                                            <telerik:RadTextBox ID="txbCode" ReadOnly="true" Width="50%" runat="server" TabIndex="4"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        <telerik:RadDatePicker ID="rdpPrecertDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                                TabIndex="6" onkeydown="PreventBackSpaceTemp(this, event);" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                MaxDate="01-01-3000" MinDate="01-01-1800" Width="100px" Calendar-CellAlign="Center">
                                                <DateInput TabIndex="5" ID="diPrecertDate" runat="server">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblPrecertDate" runat="server" Font-Bold="false" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvPrecertDate" runat="server" ControlToValidate="rdpPrecertDate"
                                                Font-Size="Smaller" ErrorMessage="Please select Date" ForeColor="Red" ValidationGroup="valPreCerts"
                                                Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="2" style="width: 15%" valign="top">
                                            <asp:Label ID="lblDesc" runat="server" Width="100%" Text="Description"></asp:Label>
                                        </td>
                                        <td colspan="3" style="width: 80%" valign="top">
                                            <telerik:RadTextBox ID="rtbPreDescription" Style="text-transform: uppercase" Width="95%"
                                                SkinID="NoBold" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                TabIndex="7" MaxLength="255" runat="server">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblDes" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbPreDescription"
                                                Font-Size="Smaller" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valPreCerts"
                                                Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                </table>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 15%" valign="top">
                                        </td>
                                        <td style="width: 2%" valign="top">
                                            <asp:CheckBox ID="cbNoAuthorization" Width="100%" TabIndex="8" runat="server" />
                                        </td>
                                        <td style="width: 24%" valign="top">
                                            <asp:Label ID="lblNoAutorization" Width="100%" runat="server" Text="No Authorization?"></asp:Label>
                                        </td>
                                        <td style="width: 2%" valign="top">
                                            <asp:CheckBox ID="cbLateAuthorization" Width="100%" runat="server" TabIndex="9" />
                                        </td>
                                        <td style="width: 24%" valign="top">
                                            <asp:Label ID="lblLateAuthorization" Width="100%" runat="server" Text="Late Authorization?"></asp:Label>
                                        </td>
                                        <td style="width: 2%" valign="top">
                                            <asp:CheckBox ID="cbSameDayAdmission" Width="100%" runat="server" TabIndex="10" />
                                        </td>
                                        <td style="width: 26%" valign="top">
                                            <asp:Label ID="lblSameDayAdmission" Width="100%" runat="server" Text="Same Day Admission?"></asp:Label>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                        <td valign="baseline">
                            <fieldset>
                                <legend>
                                    <asp:Label ID="lblReviewAndSSO" runat="server" Text="Review and SSO"></asp:Label>
                                </legend>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblRefPhysician" Width="100%" runat="server" Text="Ref Physician"></asp:Label>
                                        </td>
                                        <td style="width: 40%" valign="top">
                                            <asp:ImageButton ID="imgRefSSN" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Ref Physician" Width="18px" TabIndex="11" Height="18px" OnClientClick="return imgSSN_OnClientClick(this,'Ref Physician');"
                                                Style="vertical-align: middle;" />
                                            <telerik:RadTextBox ID="rtbRefPhySSN" ReadOnly="true" Width="68%" runat="server"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                            <asp:ImageButton ID="imgRefPhyDel" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                TabIndex="12" Width="18px" Height="18px" OnClientClick="return imgDel_OnClientClick(this,'Ref Physician');"
                                                Style="vertical-align: middle;" />
                                        </td>
                                        <td style="width: 40%" colspan="2" valign="top">
                                            <telerik:RadTextBox ID="rtbRefPhysicianName" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" Width="100%" runat="server">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                            <telerik:RadButton ID="rbtnRefPhysician" Width="100%" Text="Search" OnClientClicked="rbtnRefPhysician_OnClientClicked"
                                                TabIndex="13" AutoPostBack="false" ToolTip="Search Ref Physician" runat="server">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 15%" valign="top">
                                            <asp:Label ID="lblSSOProvider" runat="server" Width="100%" Text="SSO Provider"></asp:Label>
                                        </td>
                                        <td style="width: 40%" valign="top">
                                            <asp:ImageButton ID="imgSSOProvSSN" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search SSO Provider" Width="18px" TabIndex="14" Height="18px" OnClientClick="return imgSSN_OnClientClick(this,'SSO Provider');"
                                                Style="vertical-align: middle;" />
                                            <telerik:RadTextBox ID="rtbSSOProvSSN" Width="68%" runat="server" ReadOnly="true"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                            <asp:ImageButton ID="imgSSOProvDel" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                TabIndex="15" Width="18px" Height="18px" OnClientClick="return imgDel_OnClientClick(this,'SSO Provider');"
                                                Style="vertical-align: middle;" />
                                        </td>
                                        <td style="width: 40%" colspan="2" valign="top">
                                            <telerik:RadTextBox ID="rtbSSOProviderName" ReadOnly="true" Width="100%" runat="server"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                            <telerik:RadButton ID="rbtnSSOProvider" Width="100%" Text="Search" OnClientClicked="rbtnSSOProvider_OnClientClicked"
                                                ToolTip="Search SSO Provider" TabIndex="16" AutoPostBack="false" runat="server">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 15%" valign="top">
                                            <asp:Label ID="lblReviewDate" Width="100%" runat="server" Text="Review Date"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadDatePicker ID="rdpReviewDate" DateInput-DateFormat="MM-dd-yyyy" runat="server"
                                                MaxDate="01-01-3000" MinDate="01-01-1800" TabIndex="18" Width="100px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                DateInput-ClientEvents-OnKeyPress="RestrictEnterKey">
                                                <DateInput ID="diReviewDate" runat="server" TabIndex="17">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                            <asp:Label ID="lblreviewBy" Width="100%" runat="server" Text="By"></asp:Label>
                                        </td>
                                        <td style="width: 50%" valign="top">
                                            <telerik:RadTextBox ID="rtbReviewDate" Style="text-transform: uppercase" Width="100%"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                MaxLength="30" TabIndex="19" runat="server">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 15%" valign="top">
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <asp:CheckBox ID="cbSSORequired" runat="server" TabIndex="20" Text="SSO Required?" />
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top">
                            <fieldset>
                                <legend>
                                    <asp:Label ID="lblProvider" runat="server" Text="Provider"></asp:Label>
                                </legend>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblHospital" Width="100%" runat="server" Text="Hospital"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <asp:ImageButton ID="imgSSN" runat="server" ImageUrl="~/Picture/FindImage.jpg" Width="18px"
                                                ToolTip="Search Hospital" TabIndex="21" Height="18px" OnClientClick="return imgSSN_OnClientClick(this,'Hospital');"
                                                Style="vertical-align: middle;" />
                                            <telerik:RadTextBox ID="rtbHospitalSSN" Width="65%" runat="server" ReadOnly="true"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfHospital" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvHospital" runat="server" ControlToValidate="rtbHospitalSSN"
                                                Font-Size="Smaller" ErrorMessage="Please select Hospital" ForeColor="Red" ValidationGroup="valPreCerts"
                                                Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td colspan="2" style="width: 45%" valign="top">
                                            <telerik:RadTextBox ID="rtbHospitalName" ReadOnly="true" Width="100%" runat="server"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                            <telerik:RadButton ID="btnHospitalSearch" Width="100%" Text="Search" AutoPostBack="false"
                                                ToolTip="Search Hospital" OnClientClicked="btnHospitalSearch_OnClientClicked"
                                                TabIndex="22" runat="server">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblProvidr" Width="100%" runat="server" Text="Provider"></asp:Label>
                                        </td>
                                        <td style="width: 40%" valign="top">
                                            <asp:ImageButton ID="imgProvSSN" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Provider" Width="18px" TabIndex="23" Height="18px" OnClientClick="return imgSSN_OnClientClick(this,'Provider');"
                                                Style="vertical-align: middle;" />
                                            <telerik:RadTextBox ID="rtbProviderSSN" ReadOnly="true" Width="65%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" runat="server">
                                            </telerik:RadTextBox>
                                            <asp:ImageButton ID="imgProvDel" runat="server" ImageUrl="~/Picture/Cancel.gif" Width="18px"
                                                TabIndex="24" Height="18px" OnClientClick="return imgDel_OnClientClick(this,'Provider');"
                                                Style="vertical-align: middle;" />
                                        </td>
                                        <td style="width: 35%" colspan="2" valign="top">
                                            <telerik:RadTextBox ID="rtbProviderName" ReadOnly="true" Width="100%" runat="server"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                            <telerik:RadButton ID="rbtnProvider" Text="Search" Width="100%" AutoPostBack="false"
                                                ToolTip="Search Provider" OnClientClicked="rbtnProvider_OnClientClicked" TabIndex="25"
                                                runat="server">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblContact" runat="server" Width="100%" Text="Contact"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadComboBox Filter="StartsWith" ID="rcbContactEdit" Width="100%" runat="server"
                                                TabIndex="26" EnableLoadOnDemand="true" OnClientItemsRequested="Precert_OnClientItemsRequested"
                                                OnClientSelectedIndexChanged="rcbContact_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbContactEdit_OnClientDropDownClosed"
                                                AppendDataBoundItems="true" DropDownWidth="250px" HighlightTemplatedItems="true"
                                                AutoPostBack="false" MarkFirstMatch="true" DataTextField="PRE_CON_TYP_CODE" DataValueField="PRE_CON_TYP_ID"
                                                Height="100" EmptyMessage="Select" ResolvedRenderMode="Classic" OnClientKeyPressing="OnClientKeyPressing"
                                                ChangeTextOnKeyBoardNavigation="true">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 90px;" align="left">
                                                                <asp:Label ID="lblHeaderCode" runat="server" Text="Contact"></asp:Label>
                                                            </td>
                                                            <td style="width: 120px;" align="left">
                                                                <asp:Label ID="lblHeaderDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                        <table>
                                                                <tr>
                                                                    <td align="left" style="width: 90px; vertical-align:top">
                                                                    #= Text #
                                                                    </td>
                                                                <td align="left" style="width: 120px; vertical-align:top">
                                                                    #= Attributes.description #     
                                                                    </td>
                                                                    </tr>
                                                                    </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsClaims.asmx" Method="GetContactTypes">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td style="width: 45%" colspan="2" valign="top">
                                            <telerik:RadTextBox ID="rtbContactNameEdit" ReadOnly="true" Width="100%" runat="server"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblContactDate" runat="server" Width="100%" Text="Contact Date"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadDatePicker ID="rdpContDate" DateInput-DateFormat="MM-dd-yyyy" runat="server"
                                                onkeydown="PreventBackSpaceTemp(this, event);" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                MaxDate="01-01-3000" MinDate="01-01-1800" TabIndex="28" DateInput-ReadOnlyStyle-HorizontalAlign="Center"
                                                Width="100px">
                                                <DateInput ID="diContDate" runat="server" TabIndex="27">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td style="width: 10%" align="right" valign="top">
                                            <asp:Label ID="lblBy" runat="server" Width="100%" Text="By"></asp:Label>
                                        </td>
                                        <td style="width: 30%" colspan="1" valign="top">
                                            <telerik:RadTextBox ID="rtbContDateDesc" Style="text-transform: uppercase" Width="100%"
                                                MaxLength="60" TabIndex="29" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblBeneCode" runat="server" Width="100%" Text="Bene Code"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadComboBox Filter="StartsWith" ID="rcbBeneCodeEdit" Width="100%" runat="server"
                                                EnableLoadOnDemand="true" TabIndex="30" OnClientItemsRequested="Precert_OnClientItemsRequested"
                                                OnClientSelectedIndexChanged="rcbBeneCode_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbBeneCodeEdit_OnClientDropDownClosed"
                                                AppendDataBoundItems="true" DropDownWidth="360px" HighlightTemplatedItems="true"
                                                AutoPostBack="false" MarkFirstMatch="true" DataTextField="BEN_CODE" DataValueField="BEN_ID"
                                                Height="150px" EmptyMessage="Select" ResolvedRenderMode="Classic" ChangeTextOnKeyBoardNavigation="true"
                                                OnClientKeyPressing="OnClientKeyPressing">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 90px;" align="left">
                                                                <asp:Label ID="lblHeaderCode" runat="server" Text="Benefit Code"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblHeaderDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 90px; vertical-align:top">
                                                                #= Text #
                                                                </td>
                                                                <td align="left" style=" vertical-align:top">
                                                                #= Attributes.description #     
                                                                </td>
                                                            </tr>
                                                           </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsClaims.asmx" Method="GetPrecertBenefitCode">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td style="width: 45%" colspan="2" valign="top">
                                            <telerik:RadTextBox ID="rtbBeneCodeDescEdit" ReadOnly="true" Width="100%" runat="server"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblAdmission" runat="server" Width="100%" Text="Admission"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadComboBox Filter="StartsWith" ID="rcbAdmission" Width="100%" runat="server"
                                                EnableLoadOnDemand="true" TabIndex="31" OnClientItemsRequested="Precert_OnClientItemsRequested"
                                                OnClientSelectedIndexChanged="rcbAdmission_OnClientSelectedIndexChanged" AppendDataBoundItems="true"
                                                DropDownWidth="280px" HighlightTemplatedItems="true" AutoPostBack="false" MarkFirstMatch="true"
                                                DataTextField="PRE_ADM_CODE" DataValueField="PRE_ADM_ID" Height="150px" EmptyMessage="Select"
                                                ResolvedRenderMode="Classic" OnClientKeyPressing="OnClientKeyPressing" OnClientDropDownClosed="rcbAdmission_OnClientDropDownClosed"
                                                ChangeTextOnKeyBoardNavigation="true">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 120px;" align="left">
                                                                <asp:Label ID="lblHeaderCode" runat="server" Text="Admission Type"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblHeaderDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                        <table>
                                                                <tr>
                                                                    <td align="left" style="width: 120px; vertical-align:top">
                                                                    #= Text #
                                                                    </td>
                                                                <td align="left" style=" vertical-align:top">
                                                                    #= Attributes.description #     
                                                                    </td>
                                                                    </tr>
                                                                    </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsClaims.asmx" Method="GetAdmissionTypes">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td style="width: 45%" colspan="2" valign="top">
                                            <telerik:RadTextBox ID="rtbAdmissionDescEdit" ReadOnly="true" Width="100%" runat="server"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblSchdAuthDate" Width="100%" runat="server" Text="Schd Auth Date"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadDatePicker ID="rdpSchdAuthDate" DateInput-DateFormat="MM-dd-yyyy" runat="server"
                                                DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                TabIndex="33" Width="100px" onkeydown="PreventBackSpaceTemp(this, event);">
                                                <DateInput ID="diSchAuthDate" runat="server" TabIndex="32">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td align="right" style="width: 15%" valign="top">
                                            <asp:Label ID="lblSurgDate" runat="server" Width="100%" Text="Surg Date"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadDatePicker ID="rdpSurgDate" DateInput-DateFormat="MM-dd-yyyy" onkeydown="PreventBackSpaceTemp(this, event);"
                                                MaxDate="01-01-3000" MinDate="01-01-1800" TabIndex="34" Width="100px" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                runat="server">
                                                <DateInput ID="diSurgDate" runat="server" TabIndex="33">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblReqFor" runat="server" Width="100%" Text="Requested For"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadComboBox Filter="StartsWith" ID="rcbReqFor" Width="100%" runat="server"
                                                EnableLoadOnDemand="true" TabIndex="35" OnClientItemsRequested="Precert_OnClientItemsRequested"
                                                OnClientSelectedIndexChanged="rcbReqFor_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbReqFor_OnClientDropDownClosed"
                                                AppendDataBoundItems="true" DropDownWidth="400px" HighlightTemplatedItems="true"
                                                AutoPostBack="false" MarkFirstMatch="true" DataTextField="REV_CODE" DataValueField="REV_COD_ID"
                                                Height="150px" EmptyMessage="Select" ResolvedRenderMode="Classic" OnClientKeyPressing="OnClientKeyPressing"
                                                ChangeTextOnKeyBoardNavigation="true">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 80px;" align="left">
                                                                <asp:Label ID="lblHeaderCode" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblHeaderDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                        <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px; vertical-align:top">
                                                                    #= Text #
                                                                    </td>
                                                                <td align="left" style=" vertical-align:top">
                                                                    #= Attributes.description #     
                                                                    </td>
                                                                    </tr>
                                                             </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsClaims.asmx" Method="GetRevenueCodes">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td style="width: 45%" colspan="2" valign="top">
                                            <telerik:RadTextBox ID="rtbReqForEdit" ReadOnly="true" Width="100%" runat="server"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblActueCode" Width="100%" runat="server" Text="Acute Code"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadComboBox Filter="StartsWith" ID="rcbActueCode" Width="100%" runat="server"
                                                EnableLoadOnDemand="true" TabIndex="36" OnClientSelectedIndexChanged="rcbActueCode_OnClientSelectedIndexChanged"
                                                OnClientDropDownClosed="rcbActueCode_OnClientDropDownClosed" AppendDataBoundItems="true"
                                                DropDownWidth="330px" HighlightTemplatedItems="true" OnClientItemsRequested="Precert_OnClientItemsRequested"
                                                AutoPostBack="false" MarkFirstMatch="true" DataTextField="PRE_ACU_CODE" DataValueField="PRE_ACU_ID"
                                                Height="150px" EmptyMessage="Select" ResolvedRenderMode="Classic" ChangeTextOnKeyBoardNavigation="true"
                                                OnClientKeyPressing="OnClientKeyPressing">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 80px;" align="left">
                                                                <asp:Label ID="lblHeaderCode" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblHeaderDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                        <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px; vertical-align:top">
                                                                    #= Text #
                                                                    </td>
                                                                <td align="left" style=" vertical-align:top">
                                                                    #= Attributes.description #     
                                                                    </td>
                                                                    </tr>
                                                             </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsClaims.asmx" Method="GetAcuteCodes">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td style="width: 45%" colspan="2" valign="top">
                                            <telerik:RadTextBox ID="rtbActueCodeEdit" Width="100%" ReadOnly="true" runat="server"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                        <td valign="top">
                            <fieldset>
                                <legend>
                                    <asp:Label ID="lblMoreInfo" runat="server" Text="More Info"></asp:Label>
                                </legend>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20%; white-space: nowrap;" valign="top">
                                            <asp:Label ID="lblReasonCode" Width="100%" runat="server" Text="Reason Code"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadComboBox Filter="StartsWith" ID="rcbReasonCode" Width="100%" runat="server"
                                                TabIndex="37" EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbReasonCode_OnClientSelectedIndexChanged"
                                                AppendDataBoundItems="true" OnClientDropDownClosed="rcbReasonCode_OnClientDropDownClosed"
                                                OnClientItemsRequested="Precert_OnClientItemsRequested" DropDownWidth="280px"
                                                HighlightTemplatedItems="true" AutoPostBack="false" MarkFirstMatch="true" DataTextField="PRE_REA_CODE"
                                                DataValueField="PRE_REA_ID" Height="150px" EmptyMessage="Select" ResolvedRenderMode="Classic"
                                                ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblHeaderCode" runat="server" Text="Reason Code"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblHeaderDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 100px; vertical-align:top">
                                                                #= Text #
                                                                </td>
                                                            <td align="left" style=" vertical-align:top">
                                                                #= Attributes.description #     
                                                                </td>
                                                                </tr>
                                                           </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsClaims.asmx" Method="GetReasonCode">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td style="width: 45%" colspan="2" valign="top">
                                            <telerik:RadTextBox ID="rtbReasonCodeEdit" ReadOnly="true" Width="100%" runat="server"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblDenialCode" Width="100%" runat="server" Text="Denial Code"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadComboBox Filter="StartsWith" ID="rcbDenialCode" Width="100%" runat="server"
                                                EnableLoadOnDemand="true" TabIndex="38" OnClientItemsRequesting="rcbDenialCode_OnClientItemsRequesting"
                                                OnClientSelectedIndexChanged="rcbDenialCode_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbDenialCode_OnClientDropDownClosed"
                                                AppendDataBoundItems="true" DropDownWidth="330px" HighlightTemplatedItems="true"
                                                OnClientItemsRequested="Precert_OnClientItemsRequested" AutoPostBack="false"
                                                MarkFirstMatch="true" DataTextField="INE_CODE" DataValueField="INE_ID" Height="150px"
                                                EmptyMessage="Select" ResolvedRenderMode="Classic">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblHeaderCode" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblHeaderDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 100px; vertical-align:top">
                                                                                #= Text #
                                                                        </td>
                                                                            <td align="left" style=" vertical-align:top">
                                                                                #= Attributes.ine_comment #
                                                                        </td>
                                                                    </tr>
                                                                    </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsClaims.asmx" Method="GetInelCode">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td style="width: 45%" colspan="2" valign="top">
                                            <telerik:RadTextBox ID="rtbDenialCodeEdit" Width="100%" ReadOnly="true" runat="server"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 5%" valign="top">
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20%; white-space: nowrap;" valign="top">
                                            <asp:Label ID="lblSymptomDate" runat="server" Width="100%" Text="Symptom Start Date"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadDatePicker ID="rdpSymptomDate" Width="100px" DateInput-DateFormat="MM-dd-yyyy"
                                                onkeydown="PreventBackSpaceTemp(this, event);" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="40" runat="server">
                                                <DateInput ID="diSymptomDate" runat="server" TabIndex="39">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblRCTeam" runat="server" Width="100%" Text="RC Team"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadTextBox ID="rtbRCTeam" Style="text-transform: uppercase" Width="100%"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                MaxLength="240" TabIndex="41" runat="server">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblHHCDays" Width="100%" runat="server" Text="HHC Days"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadNumericTextBox NumberFormat-DecimalDigits="0" ID="rtbHHCDays" Width="100%"
                                                EnabledStyle-HorizontalAlign="Right" TabIndex="42" runat="server" MaxLength="3"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadNumericTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblInitialReqDays" Width="100%" runat="server" Text="Initial Req Days"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadNumericTextBox ID="rtbInitialReqDays" NumberFormat-DecimalDigits="0"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" EnabledStyle-HorizontalAlign="Right"
                                                TabIndex="43" MaxLength="3" Width="100%" runat="server">
                                            </telerik:RadNumericTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblTotalReqDays" Width="100%" runat="server" Text="Total Req Days"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadNumericTextBox ID="rtbTotalReqDays" NumberFormat-DecimalDigits="0" MaxLength="3"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" EnabledStyle-HorizontalAlign="Right"
                                                TabIndex="44" Width="100%" runat="server">
                                            </telerik:RadNumericTextBox>
                                        </td>
                                        <td align="right" style="width: 20%;" valign="top">
                                            <asp:Label ID="lblTotalGrantedDays" Width="100%" runat="server" Text="Total Granted Days"></asp:Label>
                                        </td>
                                        <td style="width: 25%" valign="top">
                                            <table>
                                                <tr>
                                                    <td>
                                                        <telerik:RadNumericTextBox ID="rtbTotalGrantedDays" NumberFormat-DecimalDigits="0"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" EnabledStyle-HorizontalAlign="Right"
                                                            TabIndex="45" MaxLength="3" Width="100%" runat="server">
                                                        </telerik:RadNumericTextBox>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lbltotalGrdDays" runat="server" Font-Bold="false" ForeColor="Red"
                                                            Text="*"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblEstimatedCost" Width="100%" runat="server" Text="Estimated Cost"></asp:Label>
                                        </td>
                                        <td style="width: 30%" valign="top">
                                            <telerik:RadNumericTextBox Width="100%" MaxLength="7" NumberFormat-DecimalDigits="2"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" EnabledStyle-HorizontalAlign="Right"
                                                ID="rtbEstimatedCost" TabIndex="46" runat="server">
                                            </telerik:RadNumericTextBox>
                                        </td>
                                        <td colspan="2" align="right" valign="top">
                                            <asp:RequiredFieldValidator ID="rfvTotalGrantedDays" runat="server" ControlToValidate="rtbTotalGrantedDays"
                                                Font-Size="Smaller" ErrorMessage="Please enter Total Granted Days" ForeColor="Red"
                                                ValidationGroup="valPreCerts" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20%" valign="top">
                                            <asp:Label ID="lblDisChargeInfo" Width="100%" runat="server" Text="Discharge Info"></asp:Label>
                                        </td>
                                        <td colspan="3" style="width: 75%" valign="top">
                                            <telerik:RadTextBox ID="rtbDisChargeInfo" Style="text-transform: uppercase" Width="100%"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                MaxLength="60" TabIndex="47" runat="server">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                    </tr>
                    <tr>
                        <td width="100%" style="height: 20px" align="center" colspan="2">
                            <telerik:RadButton ID="rbPrecertInsert" runat="server" Text="Save" CommandName="PerformInsert"
                                AutoPostBack="false" ToolTip="Save" ValidationGroup="valPreCerts" OnClientClicking="rbPrecertSave_OnClientClicking"
                                TabIndex="48">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbPrecertCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                AutoPostBack="false" OnClientClicking="rbPrecertCancel_OnClientClicking" ToolTip="Cancel"
                                TabIndex="49">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbUpdate" runat="server" Text="Update" CommandName="Update"
                                AutoPostBack="false" OnClientClicking="rbUpdate_OnClientClicking" TabIndex="50"
                                ToolTip="Update" ValidationGroup="valPreCerts">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                AutoPostBack="false" OnClientClicking="rbCancel_OnClientClicking" ToolTip="Cancel"
                                TabIndex="51">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" CommandName="Delete"
                                AutoPostBack="false" TabIndex="52" ToolTip="Delete" OnClientClicking="rbDelete_OnClientClicking">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td style="width: 100%" valign="top">
                <table style="width: 100%">
                    <tr>
                        <td style="width: 53%" valign="top">
                            <telerik:RadGrid ID="rgDiagnosis" runat="server" Font-Size="8pt" Width="100%" HeaderStyle-Font-Bold="true"
                                ItemStyle-VerticalAlign="Top" GroupPanelPosition="Top" AllowSorting="True" AllowFilteringByColumn="true">
                                <ValidationSettings ValidationGroup="vgDiagnosis" />
                                <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" Selecting-AllowRowSelect="true">
                                    <ClientEvents OnGridCreated="rgDiagnosis_OnGridCreated" OnCommand="rgDiagnosis_OnCommand"
                                        OnRowDataBound="rgDiagnosis_OnRowDataBound" />
                                    <Selecting AllowRowSelect="True" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="dx_id,dx_code,description,pre_dx_id,icd_type"
                                    CommandItemDisplay="Top" Width="100%" AllowMultiColumnSorting="True">
                                    <CommandItemSettings AddNewRecordText="Add Diagnosis Code" />
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px;">
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        ToolTip="Add Diagnosis Code" CommandName="InitInsert" OnClientClick="return DiagnosisInsert_Click(this);" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Diagnosis Code"
                                                        OnClientClick="return DiagnosisInsert_Click(this);"></asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                    <asp:LinkButton ID="lnkDiagClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                        OnClientClick="return lnkDiagClearFilter_OnClientClick(this);" Visible="true">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                    <asp:LinkButton ID="lnkDiagShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                        OnClientClick="return lnkDiagShowFilter_OnClientClick(this);" Visible="true">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="30px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        OnClientClick="return imgRefresh_OnClientClick(this);" Width="18px" Height="18px"
                                                        ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                            UniqueName="DiagnosisEdit">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10px" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridBoundColumn DataField="icd_type" FilterControlAltText="Filter icd_type column"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="50%" HeaderText="Icd Type"
                                            SortExpression="icd_type" UniqueName="icd_type" AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top"
                                            ItemStyle-Width="20px">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="20px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="dx_code" FilterControlAltText="Filter dx_code column"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="50%" HeaderText="Code"
                                            SortExpression="dx_code" UniqueName="dx_code" AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top"
                                            ItemStyle-Width="20px">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="20px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="80%" HeaderText="Description"
                                            SortExpression="description" UniqueName="description" AutoPostBackOnFilter="true"
                                            ItemStyle-VerticalAlign="Top" ItemStyle-Width="70px">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                            UniqueName="DiagnosisDeleteColumn">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Wrap="False" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Wrap="False" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Left"></HeaderStyle>
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left"></ItemStyle>
                            </telerik:RadGrid>
                        </td>
                        <td style="width: 47%" valign="top">
                            <telerik:RadGrid ID="rgProcedure" runat="server" Font-Size="8pt" Width="100%" HeaderStyle-Font-Bold="true"
                                ItemStyle-VerticalAlign="Top" AllowSorting="True" AllowFilteringByColumn="true"
                                GroupPanelPosition="Top" resolvedrendermode="Classic">
                                <ValidationSettings ValidationGroup="vgProcedureCodes" />
                                <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" EnablePostBackOnRowClick="false">
                                    <ClientEvents OnCommand="rgProcedure_OnCommand" OnGridCreated="rgProcedure_OnGridCreated"
                                        OnRowDataBound="rgProcedure_OnRowDataBound" />
                                    <Selecting AllowRowSelect="True" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="True"
                                    ClientDataKeyNames="prc_code,prc_id,pre_prc_id,description,pre_cert_id">
                                    <CommandItemSettings AddNewRecordText="Add Procedure Code" />
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px;">
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        ToolTip="Add Procedure Code" CommandName="InitInsert" OnClientClick="return ProcCodesInsert_Click(this);" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Procedure Code"
                                                        OnClientClick="return ProcCodesInsert_Click(this);"></asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                    <asp:LinkButton ID="lnkProcCodeClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                        Visible="true" OnClientClick="return lnkProcCodeClearFilter_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                    <asp:LinkButton ID="lnkProcCodeShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                        Visible="true" OnClientClick="return lnkProcCodeShowFilter_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="30px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        OnClientClick="return imgRefresh_OnClientClick(this);" Width="18px" Height="18px"
                                                        ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                            UniqueName="ProcCodeEdit">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10px" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridBoundColumn DataField="prc_code" FilterControlAltText="Filter prc_code column"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="50%" HeaderText="Code"
                                            SortExpression="prc_code" UniqueName="prc_code" AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top"
                                            ItemStyle-Width="20px">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="20px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                            FilterControlWidth="80%" HeaderText="Description" SortExpression="description"
                                            CurrentFilterFunction="StartsWith" UniqueName="description" AutoPostBackOnFilter="true"
                                            ItemStyle-VerticalAlign="Top" ItemStyle-Width="70px">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                            UniqueName="ProcCodeDeleteColumn">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Wrap="False" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Wrap="False" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    <telerik:RadWindow runat="server" ID="rwSSN" Title="" VisibleStatusbar="false" AutoSize="true"
        Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close, Resize"
        KeepInScreenBounds="true">
        <ContentTemplate>
            <table id="Table1" runat="server" width="100%">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td>
                                    <asp:Label ID="lblrwSSN" runat="server" Text="SSN"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbrwSSN" runat="server" Width="120px" TabIndex="1">
                                    </telerik:RadTextBox>
                                </td>
                                <td>
                                    <asp:Label ID="lblrwPtyName" runat="server" Text="Pty Name"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbrwPtyName" runat="server" Width="170px" TabIndex="2" Style="text-transform: uppercase">
                                    </telerik:RadTextBox>
                                </td>
                                <td>
                                    <asp:Label ID="lblrwEffDate" runat="server" Text="Eff Date"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadDatePicker ID="rdpEffDate" runat="server" Width="110px">
                                        <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3" MinDate="1/1/1800">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td align="center">
                                    <telerik:RadButton ID="rbFind" runat="server" AutoPostBack="false" Text="Find" TabIndex="4"
                                        ToolTip="Find" OnClientClicked="rbFind_OnClientClicked">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgSSN" runat="server" Width="850px" AllowSorting="true">
                                        <ClientSettings Selecting-AllowRowSelect="true">
                                            <ClientEvents OnGridCreated="rgSSN_OnGridCreated" OnCommand="rgSSN_OnCommand" OnRowSelected="rgSSN_OnRowSelected" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="pty_id,fid_ssn,pty_name"
                                            AllowMultiColumnSorting="true">
                                            <Columns>
                                                <telerik:GridClientSelectColumn>
                                                    <HeaderStyle HorizontalAlign="center" Width="30px" />
                                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                </telerik:GridClientSelectColumn>
                                                <telerik:GridBoundColumn DataField="fid_ssn" FilterControlAltText="Filter fid_ssn column"
                                                    HeaderText="TIN" SortExpression="fid_ssn" UniqueName="fid_ssn">
                                                    <HeaderStyle Width="110px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="110px" HorizontalAlign="Left" VerticalAlign="top" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="pty_name" FilterControlAltText="Filter pty_name column"
                                                    HeaderText="Pty Name" SortExpression="pty_name" UniqueName="pty_name">
                                                    <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="address" FilterControlAltText="Filter address column"
                                                    HeaderText="Address" SortExpression="address" UniqueName="address">
                                                    <HeaderStyle Width="250px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="top" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="effective_date" FilterControlAltText="Filter  effective_date column"
                                                    HeaderText="Eff Date" SortExpression="effective_date" UniqueName="effective_date"
                                                    DataFormatString="{0:MM-dd-yyyy}">
                                                    <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="80px" HorizontalAlign="center" VerticalAlign="top" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="termination_date" FilterControlAltText="Filter  termination_date column"
                                                    HeaderText="Termination Date" SortExpression="termination_date" UniqueName="termination_date"
                                                    DataFormatString="{0:MM-dd-yyyy}">
                                                    <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="80px" HorizontalAlign="center" VerticalAlign="top" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="address_type" FilterControlAltText="Filter address_type column"
                                                    HeaderText="Address Type" SortExpression="address_type" UniqueName="address_type">
                                                    <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" />
                                                </telerik:GridBoundColumn>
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
    <telerik:RadWindow ID="rwDiagCode" runat="server" Modal="true" VisibleStatusbar="false"
        CenterIfModal="true" Behaviors="Resize,move,Close" Width="600px" Height="170px"
        KeepInScreenBounds="true">
        <ContentTemplate>
            <table width="580px" style="table-layout: fixed">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top" width="80px">
                                    <asp:Label ID="lblIcdType" runat="server" Text="Icd Type"></asp:Label>
                                </td>
                                <td valign="top" width="150px">
                                    <telerik:RadComboBox ID="rcbIcdType" runat="server" Width="100px" AutoPostBack="false"
                                        MarkFirstMatch="true" Filter="StartsWith" HighlightTemplatedItems="true" TabIndex="1"
                                        OnClientSelectedIndexChanged="rcbIcdType_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbIcdType_OnClientDropDownClosed"
                                        OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true">
                                        <Items>
                                            <telerik:RadComboBoxItem runat="server" Text="ICD09" Value="ICD09" />
                                            <telerik:RadComboBoxItem runat="server" Text="ICD10" Value="ICD10" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                                <td valign="top" width="50px">
                                    <asp:Label ID="lblCodes" runat="server" Text="Code"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox Filter="StartsWith" ID="rcbDxCode" runat="server" EnableLoadOnDemand="true"
                                        AutoPostBack="false" MarkFirstMatch="true" DropDownWidth="380px" HighlightTemplatedItems="true"
                                        AppendDataBoundItems="true" OnClientItemsRequesting="rcbDxCode_OnClientItemRequesting"
                                        OnClientDropDownClosed="rcbDxCode_OnClientDropDownClosed" OnClientItemsRequested="rcbDxCode_OnClientItemsRequested"
                                        OnClientSelectedIndexChanged="rcbDxCode_OnClientSelectedIndexChanged" TabIndex="2"
                                        Width="120px" MaxLength="10" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 80px;">
                                                        <asp:Label ID="lblCode" runat="server" Text="Code">
                                                        </asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 300px;">
                                                        <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 80px; vertical-align:top">
                                                        #= Text #
                                                    </td>
                                                    <td align="left" style="width: 300px; vertical-align:top" >
                                                        #= Attributes.description #     
                                                    </td>
                                                </tr>
                                            </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetDiagnosisForPrecerts">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblrfvDignosiscode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                    <asp:CustomValidator ID="cvDiagnosis" runat="server" ControlToValidate="rcbDxCode"
                                        Font-Names="Verdana" ValidationGroup="vgDiagnosis" Display="Dynamic" ValidateEmptyText="true"
                                        ErrorMessage="Please select Code" Font-Size="8pt" ForeColor="Red" Font-Bold="false"
                                        ClientValidationFunction="cvDiagnosis_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                            </tr>
                            <table>
                                <tr>
                                    <td valign="top" width="80px">
                                        <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                    </td>
                                    <td valign="top" width="150px">
                                        <telerik:RadTextBox ID="rtbDiagDescrp" runat="server" ReadOnly="true" MaxLength="255"
                                            Width="400px">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                        </table>
                        <table width="100%">
                            <tr align="center">
                                <td valign="top">
                                    <telerik:RadButton ID="rbDiagSave" runat="server" Text="Save" AutoPostBack="false"
                                        TabIndex="3" OnClientClicking="rbDiagSave_OnClientClicking" UseSubmitBehavior="false"
                                        ValidationGroup="vgDiagnosis" Width="90px">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbDiagCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                        TabIndex="4" OnClientClicking="rbDiagCancel_OnClientClicking" UseSubmitBehavior="false"
                                        Width="90px">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
    <telerik:RadWindow ID="rwProcCode" runat="server" Modal="true" VisibleStatusbar="false"
        CenterIfModal="true" Behaviors="Resize,move,Close" Width="630px" Height="150px"
        KeepInScreenBounds="true">
        <ContentTemplate>
            <table width="580px" style="table-layout: fixed">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top" width="60px">
                                    <asp:Label ID="lblprocode" runat="server" Text="Code"></asp:Label>
                                </td>
                                <td valign="top" width="150px">
                                    <telerik:RadComboBox ID="rcbPrcCode" Filter="StartsWith" runat="server" Width="100px"
                                        AutoPostBack="false" TabIndex="1" AppendDataBoundItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                        OnClientSelectedIndexChanged="rcbPrcCode_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbPrcCode_OnClientItemRequesting"
                                        OnClientItemsRequested="rcbDxCode_OnClientItemsRequested" OnClientDropDownClosed="rcbPrcCode_OnClientDropDownClosed"
                                        HighlightTemplatedItems="true" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                        DropDownWidth="380px" ChangeTextOnKeyBoardNavigation="true">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 80px;">
                                                        <asp:Label ID="lblPrcCodeHdr" runat="server" Text="Code">
                                                        </asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 300px;">
                                                        <asp:Label ID="lblPrcDescHdr" runat="server" Text="Description">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                                                    <table>
                                                                                           <tr>
                                                                                             <td align="left" style="width: 80px; vertical-align:top">
                                                                                               #= Text #
                                                                                               </td>
                                                                                            <td align="left" style="width: 300px; vertical-align:top">
                                                                                                #= Attributes.description #     
                                                                                             </td>
                                                                                             </tr>
                                                                    </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetProccodesForPrecerts">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblProc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:CustomValidator ID="cvProcedure" runat="server" ControlToValidate="rcbPrcCode"
                                        Display="Dynamic" ValidateEmptyText="true" ValidationGroup="vgProcedureCodes"
                                        ErrorMessage="Please select Procedure Code" Font-Size="11px" ForeColor="Red"
                                        ClientValidationFunction="cvProcedure_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                                <td valign="top" width="90px">
                                    <asp:Label ID="lblProccodeDescrp" runat="server" Text="Description"></asp:Label>
                                </td>
                                <td valign="top" align="right" width="30px">
                                    <telerik:RadTextBox ID="rtbProccodeDescrip" runat="server" ReadOnly="true" MaxLength="60"
                                        Width="290px">
                                    </telerik:RadTextBox>
                                </td>
                        </table>
                        <table width="100%">
                            <tr>
                                <br />
                            </tr>
                            <tr>
                                <td width="220px">
                                </td>
                                <td>
                                    <telerik:RadButton ID="rbProccodeSave" runat="server" Text="Save" AutoPostBack="false"
                                        TabIndex="2" OnClientClicking="rbProccodeSave_OnClientClicking" UseSubmitBehavior="false"
                                        Style="text-align: center" ValidationGroup="vgProcedureCodes" Width="90px">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbProccodeCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                        TabIndex="3" OnClientClicking="rbProccodeCancel_OnClientClicking" UseSubmitBehavior="false"
                                        Style="text-align: center" Width="90px">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
    </form>
</body>
</html>
