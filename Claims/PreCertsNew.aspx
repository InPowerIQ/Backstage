<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PreCertsNew.aspx.vb" Inherits="Claims_PreCertsNew" %>

<%@ Register Src="~/Tools/ucPrecert.ascx" TagName="ucPrecert" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucPartySearch.ascx" TagName="ucPartySearch" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchEmployee.ascx" TagName="ucSearchEmployee" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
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
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgDiagnosis">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgDiagnosis" LoadingPanelID="ralpPreCerts" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgProcedure">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgProcedure" LoadingPanelID="ralpPreCerts" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbPreCerts" runat="server">
        <script type="text/javascript">

            alertFlag = ""
            var gridCmdName = "";

            function pageload() {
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
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
            }

            function Precert_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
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


            //==========Diagnosis-Begin======================//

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
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.60;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function DiagnosisInsert_Click(sender, args) {
                if (document.getElementById("<%= hfPrecertID.ClientID %>").value == "") {
                    alert("Please Select/Create a Precert");
                    return false;
                }
                document.getElementById("<%=hfDxID.ClientID %>").value = "";

            }

            function rgDiagnosis_OnCommand(sender, args) {
                gridCmdName = args.get_commandName();
                var rdfPreCerts = $find("<%= rdfPreCerts.ClientID %>");
                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("vgDiagnosis")) {
                        args.set_cancel(true);
                    }
                }
                if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                    Page_BlockSubmit = false;
                }
                if (args.get_commandName() == "Edit") {
                    DiagDxID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("DX_ID");
                    DxCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("DIAGNOSIS_CODES.DX_CODE");
                    document.getElementById("<%=hfDxID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("DX_ID");
                }

            }

            function rcbDxCode_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {

                        var item = sender.findItemByValue(sender.get_value());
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
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Problem in getting Diagnosis Code. Please contact administrator");
                                return false;
                            }
                        }
                    }
                }
            }

            function rcbDxCode_OnClientItemRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["match"] = sender.get_text();
                if (gridCmdName == "Edit") {
                    args.get_context()["IcdType"] = document.getElementById(sender.get_id().replace("rcbDxCode", "lbIcdType")).innerHTML;
                }
                else {
                    args.get_context()["IcdType"] = $find(sender.get_id().replace("rcbDxCode", "rcbIcdType")).get_value();
                }
            }

            function rcbDxCode_OnClientLoad(sender, args) {
                if (gridCmdName == "Edit") {
                    sender.set_text(DxCode);
                    sender.set_value(DiagDxID);
                }
            }

            function rcbDxCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    document.getElementById(sender.get_id().replace("rcbDxCode", "lblEditDescription")).innerHTML = "";
                    document.getElementById("<%= hfDxID.clientID%>").value = "";
                }
            }

            function rcbDxCode_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById(sender.get_id().replace("rcbDxCode", "lblEditDescription")).innerHTML = args.get_item().get_attributes().getAttribute("description");
                    document.getElementById("<%= hfDxID.clientID%>").value = args.get_item().get_attributes().getAttribute("dx_id");
                }
            }

            var icdTypeFlag = "N";

            function rcbIcdType_OnClientSelectedIndexChanged(sender, args) {
                if (icdTypeFlag == "Y") {
                    if (sender.get_selectedItem() != null) {
                        $find(sender.get_id().replace("rcbIcdType", "rcbDxCode")).clearSelection();
                        $find(sender.get_id().replace("rcbIcdType", "rcbDxCode")).clearItems();
                        document.getElementById(sender.get_id().replace("rcbIcdType", "lblEditDescription")).innerHTML = "";
                    }
                }
            }

            function rcbIcdType_OnClientDropDownClosed(sender, args) {
                icdTypeFlag = "N";
            }
            function rcbIcdType_OnClientDropDownOpening(sender, args) {
                icdTypeFlag = "Y";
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

            //==========Diagnosis-End======================//


            //===============Procedure-Begin==================//

            function ProcCodesInsert_Click(sender, args) {
                if (document.getElementById("<%= hfPrecertID.ClientID %>").value == "") {
                    alert("Please Select/Create a Precert");
                    return false;
                }
                document.getElementById("<%= hfPrcID.clientID%>").value = "";
            }

            function rgProcedure_OnCommand(sender, args) {
                gridCmdName = args.get_commandName();
                if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                    if (!Page_ClientValidate("vgProcedureCodes")) {
                        args.set_cancel(true);
                    }
                }
                if (args.get_commandName() == "CancelUpdate" || args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
                if (args.get_commandName() == "Edit") {
                    ProcID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PRC_ID");
                    procCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PROCEDURE_CODES.PRC_CODE");
                    document.getElementById("<%= hfPrcID.clientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PRC_ID");
                }
            }

            function rcbPrcCode_OnClientLoad(sender, args) {
                if (gridCmdName == "Edit") {
                    sender.set_text(procCode);
                    sender.set_value(ProcID);
                }
            }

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

                var otherCtrlHt = 250;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.60;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function rcbPrcCode_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById(sender.get_id().replace("rcbPrcCode", "lblProcedureDesc")).innerHTML = args.get_item().get_attributes().getAttribute("description");
                    document.getElementById("<%= hfPrcID.clientID%>").value = args.get_item().get_attributes().getAttribute("prc_id");
                }
            }

            function rcbPrcCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    document.getElementById(sender.get_id().replace("rcbPrcCode", "lblProcedureDesc")).innerHTML = "";
                    document.getElementById("<%= hfPrcID.clientID%>").value = "";
                }
            }
            function rcbPrcCode_OnClientItemRequesting(sender, args) {
                args.get_context()["match"] = sender.get_text();
            }


            function cvProcedure_ClientValidationFunction(sender, args) {

                var rcbProcedure = $find(sender.id.replace("cvProcedure", "rcbPrcCode"));
                if (rcbProcedure.get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }


            //===============Procedure-End==================//

            //===========Dataform-Precerts-Begin=============//


            function rdfPreCerts_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                    if (!Page_ClientValidate("valPreCerts")) {
                        args.set_cancel(true);
                    }
                }
            }

            function imgNew_OnClientClick(sender) {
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
            }


            function imgPrecert_OnClientClick(Sender) {
                ucPrecertSearch();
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
                $telerik.findControl(document, "rcbPatientSSN").set_text(partyInfo.split("|")[0]);
                $telerik.findControl(document, "rtbPatientName").set_value(partyInfo.split("|")[3] + ", " + partyInfo.split("|")[1] + " " + partyInfo.split("|")[2]);
            }

            function GetParytFailure(result) {
                alert(result.get_message());
            }

            function ucPrecertSearchReturn(pre_cert_id, Patient_pty_id, fid_ssn, facility_pty_id, provider_pty_id, ptyName, ref_provider_pty_id, sso_provider_pty_id, pre_con_typ_id, ben_id, pre_adm_id, pre_acu_id, pre_rea_id, ine_id, rev_code_id) {
                if (pre_cert_id != null) {
                    document.getElementById("<%= hfPrecertID.ClientID %>").value = pre_cert_id;
                }
                if (Patient_pty_id != null) {
                    document.getElementById("<%= hfPatientPtyID.ClientID %>").value = Patient_pty_id;
                }
                if (provider_pty_id != null) {
                    document.getElementById("<%= hfProviderPtyID.ClientID %>").value = provider_pty_id;
                }
                if (ref_provider_pty_id != null) {
                    document.getElementById("<%= hfRefPhysicianPtyID.ClientID %>").value = ref_provider_pty_id;
                }
                if (sso_provider_pty_id != null) {
                    document.getElementById("<%= hfSSOProviderPtyID.ClientID %>").value = sso_provider_pty_id;
                }
                if (pre_con_typ_id != null) {
                    document.getElementById("<%= hfPreConTypID.ClientID %>").value = pre_con_typ_id;
                }
                if (ben_id != null) {
                    document.getElementById("<%= hfBenID.ClientID %>").value = ben_id;
                }
                if (pre_adm_id != null) {
                    document.getElementById("<%= hfPreAdmID.ClientID %>").value = pre_adm_id;
                }
                if (pre_acu_id != null) {
                    document.getElementById("<%= hfPreAcuID.ClientID %>").value = pre_acu_id;
                }
                if (pre_rea_id != null) {
                    document.getElementById("<%= hfPreReaID.ClientID %>").value = pre_rea_id;
                }
                if (facility_pty_id != null) {
                    document.getElementById("<%= hfHospitalPtyID.ClientID %>").value = facility_pty_id;
                }
                if (ine_id != null) {
                    document.getElementById("<%= hfIneID.ClientID %>").value = ine_id;
                }
                if (rev_code_id != null) {
                    document.getElementById("<%= hfIRevID.ClientID %>").value = rev_code_id;
                }
                $find("<%= btnSelPerCert.ClientID %>").click();
            }

            function ucPatientSearchReturn(pty_id, lastName, firstName, MiddleInitial, SSN) {
                document.getElementById("<%= hfPatientPtyID.ClientID %>").value = pty_id;
                document.getElementById("<%= hfSSN.ClientID %>").value = SSN;
                if (MiddleInitial != null) {
                    $find("<%= hfPtyName.ClientID %>").set_value(lastName + ", " + firstName + " " + MiddleInitial);
                }
                else {
                    $find("<%= hfPtyName.ClientID %>").set_value(lastName + ", " + firstName);
                }
            }

            //===========Dataform-Precerts-End=============//


            //===========Patient-SSN ==============//
            function rcbPatientSSN_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbPatientSSN_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find(sender.get_id().replace("rcbPatientSSN", "rtbPatientName")).set_value(sender.get_selectedItem().get_attributes().getAttribute("PtyName"));
                    document.getElementById("<%= hfPatientPtyID.ClientID %>").value = args.get_item().get_attributes().getAttribute("pty_id");
                }
            }

            function rcbPatientSSN_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    document.getElementById("<%= hfPatientPtyID.ClientID %>").value = "";
                    $find(sender.get_id().replace("rcbPatientSSN", "rtbPatientName")).set_value("");
                }
            }


            //=========Hospital-Combobox,PROV_LOV-Begin==================//

            function rcbHospital_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbHospital_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    var pty_id = sender.get_selectedItem().get_attributes().getAttribute("pty_id");
                    var fid_ssn = args.get_item().get_attributes().getAttribute("fid_ssn");
                    document.getElementById("<%= hfHospitalPtyID.ClientID %>").value = pty_id;
                    $telerik.findControl(document, "rtbHospitalName").set_value(sender.get_selectedItem().get_attributes().getAttribute("ptyName"));
                    sender.set_value(pty_id);
                }
            }

            function rcbHospital_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    $telerik.findControl(document, "rtbHospitalName").set_value("");
                    document.getElementById("<%= hfHospitalPtyID.ClientID %>").value = "";
                }
            }

            //=========Hospital-Combobox,PROV_LOV-Begin==================//


            //==============Provider-PROV-LOV-End================//
            function rcbProvider_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbProvider_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    var ptyID = sender.get_selectedItem().get_attributes().getAttribute("pty_id");
                    document.getElementById("<%= hfProviderPtyID.ClientID %>").value = ptyID;
                    $telerik.findControl(document, "rtbProviderName").set_value(sender.get_selectedItem().get_attributes().getAttribute("ptyName"));
                    sender.set_value(ptyID);
                }
            }

            function rcbProvider_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    document.getElementById("<%= hfProviderPtyID.ClientID %>").value = "";
                    $telerik.findControl(document, "rtbProviderName").set_value("");
                }
            }

            //==============Provider-PROV-LOV-End================//

            //===============REF PHYSICIAN-LOV==================//
            function rcbRefPhysician_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbRefPhysician_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    var refPhyID = sender.get_selectedItem().get_attributes().getAttribute("pty_id");
                    document.getElementById("<%= hfRefPhysicianPtyID.ClientID %>").value = refPhyID;
                    $telerik.findControl(document, "rtbRefPhysicianName").set_value(sender.get_selectedItem().get_attributes().getAttribute("ptyName"));
                    sender.set_value(refPhyID);
                }
            }

            function rcbRefPhysician_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    document.getElementById("<%= hfRefPhysicianPtyID.ClientID %>").value = "";
                    $telerik.findControl(document, "rtbRefPhysicianName").set_value("");
                }
            }

            //===============REF PHYSICIAN-LOV-End==================//

            //=================sso provider-begin=============//

            function rcbSSOProvider_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbSSOProvider_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfSSOProviderPtyID.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("pty_id");
                    $telerik.findControl(document, "rcbSSOProvider").set_text(args.get_item().get_attributes().getAttribute("fid_ssn"));
                    $telerik.findControl(document, "rtbSSOProviderName").set_value(sender.get_selectedItem().get_attributes().getAttribute("ptyName"));
                }
            }

            function rcbSSOProvider_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    document.getElementById("<%= hfSSOProviderPtyID.ClientID %>").value = "";
                    $telerik.findControl(document, "rtbSSOProviderName").set_value("");
                }
            }

            //=================sso provider-begin=============//


            //=======Contact LOV==========//
            function rcbContact_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    var pre_con_typ_id = sender.get_value();
                    document.getElementById("<%= hfPreConTypID.ClientID %>").value = pre_con_typ_id;
                    $telerik.findControl(document, "rtbContactNameEdit").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    sender.set_value(pre_con_typ_id);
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
                    var benID = sender.get_value();
                    document.getElementById("<%= hfBenID.ClientID %>").value = benID;
                    $telerik.findControl(document, "rtbBeneCodeDescEdit").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    sender.set_value(benID);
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
                    var pre_adm_id = sender.get_value();
                    document.getElementById("<%= hfPreAdmID.ClientID %>").value = pre_adm_id;
                    $telerik.findControl(document, "rtbAdmissionDescEdit").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    sender.set_value(pre_adm_id);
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
                    var pre_acu_id = sender.get_value();
                    document.getElementById("<%= hfPreAcuID.ClientID %>").value = pre_acu_id;
                    $telerik.findControl(document, "rtbActueCodeEdit").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    sender.set_value(pre_acu_id);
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
                    var preReaID = sender.get_selectedItem().get_attributes().getAttribute("pre_rea_id");
                    document.getElementById("<%= hfPreReaID.ClientID %>").value = preReaID;
                    $telerik.findControl(document, "rtbReasonCodeEdit").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    sender.set_value(preReaID);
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
                    var ineID = sender.get_value();
                    document.getElementById("<%= hfIneID.ClientID %>").value = ineID;
                    $telerik.findControl(document, "rtbDenialCodeEdit").set_value(sender.get_selectedItem().get_attributes().getAttribute("ine_comment"));
                    sender.set_value(ineID);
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
                    var reqForID = sender.get_value();
                    document.getElementById("<%= hfIRevID.ClientID %>").value = reqForID;
                    $telerik.findControl(document, "rtbReqForEdit").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    sender.set_value(reqForID);
                }
            }

            function rcbReqFor_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    document.getElementById("<%= hfIRevID.ClientID %>").value = "";
                    $telerik.findControl(document, "rtbReqForEdit").set_value("");
                }
            }


            function imgSave_OnClientClick(sender, args) {
                if (!Page_ClientValidate("valPreCerts")) {
                    args.set_cancel(true);
                }
            }

            function rbETDel_OnClientClicking(sender, args) {
                if (confirm("Are you sure you want to delete this Precert?") == true) {

                }
                else {
                    args.set_cancel(true);
                }
            }

            function btnPrecertSearch_OnClientClicked(sender) {
                document.getElementById("<%=hfSearchField.clientID %>").value = "PATIENT";
                document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfPagevalidator").value = "Accum_Adjust";
                document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfUcName").value = "Search Patient for Precerts";
                ucSearchEmployee();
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

            function ReturnSearchEmployee(pty_id, DtlFirstName, Name, Gender, DtlSSN, MarialStatus, DtlDOB, DtlMI) {
                var searchField = document.getElementById("<%=hfSearchField.clientID %>").value;
                var l_name = Name + " , " + DtlFirstName + " " + DtlMI;

                //Patient 
                if (searchField == "PATIENT") {
                    document.getElementById("<%= hfPatientPtyID.clientID%>").value = pty_id;
                    $telerik.findControl(document, "rcbPatientSSN").set_text(DtlSSN);
                    $telerik.findControl(document, "rtbPatientName").set_value(l_name);
                    $find("<%= rwPatientSSN.ClientID %>").close();
                }
                //Hospital
                if (searchField == "HOSPITAL") {
                    document.getElementById("<%= hfHospitalPtyID.clientID%>").value = pty_id;
                    $telerik.findControl(document, "rcbHospital").set_text(DtlSSN);
                    $telerik.findControl(document, "rtbHospitalName").set_value(l_name);
                    $find("<%= rwPatientSSN.ClientID %>").close();
                }
                //Provider
                if (searchField == "PROVIDER") {
                    document.getElementById("<%= hfProviderPtyID.clientID%>").value = pty_id;
                    $telerik.findControl(document, "rcbProvider").set_text(DtlSSN);
                    $telerik.findControl(document, "rtbProviderName").set_value(l_name);
                    $find("<%= rwPatientSSN.ClientID %>").close();
                }
                //Ref Physician
                if (searchField == "REF_PHYSICIAN") {
                    document.getElementById("<%= hfRefPhysicianPtyID.clientID%>").value = pty_id;
                    $telerik.findControl(document, "rcbRefPhysician").set_text(DtlSSN);
                    $telerik.findControl(document, "rtbRefPhysicianName").set_value(l_name);
                    $find("<%= rwPatientSSN.ClientID %>").close();
                }
                //SSO Provider
                if (searchField == "SSO_PROVIDER") {
                    document.getElementById("<%= hfSSOProviderPtyID.clientID%>").value = pty_id;
                    $telerik.findControl(document, "rcbSSOProvider").set_text(DtlSSN);
                    $telerik.findControl(document, "rtbSSOProviderName").set_value(l_name);
                    $find("<%= rwPatientSSN.ClientID %>").close();
                }
            }

            function diPrecertDate_OnBlur(sender, args) {
                var radInput = $telerik.findControl(document, "rtbDescription");
                radInput.focus();
            }

            function imgSSN_OnClientClick(sender) {
                $find("<%= rtbrwSSN.ClientID%>").set_value("");
                $find("<%=rwSSN.ClientID %>").show();
                $find("<%= rgSSN.ClientID%>").clearSelectedItems();
                EmptyGrid();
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
                if ($find("<%= rtbrwSSN.ClientID%>").get_value().length > 2) {
                    if ($find("<%= rtbrwSSN.ClientID%>").get_value() != "") {
                        filterCond = filterCond + " pav.fid_ssn like '" + $find("<%= rtbrwSSN.ClientID %>").get_value() + "%'";
                    }
                    $find("<%=ralpPreCerts.ClientID %>").show("<%=rgSSN.ClientID %>");
                    PageMethods.GetSSN(masterTableView.get_sortExpressions().toString(), filterCond, GetSSNSuccess, GetSSNFailure);
                }
                else {
                    EmptyGrid();
                }
            }

            function GetSSNSuccess(SSNList) {
                var rgSSN = $find("<%= rgSSN.ClientID %>").get_masterTableView();

                if (SSNList.length > 0) {
                    if (SSNList[0].ErrMsg == "SUCCESS") {
                        rgSSN.set_dataSource(SSNList)
                        rgSSN.dataBind();
                        $find("<%= ralpPreCerts.ClientID %>").hide("<%= rgSSN.ClientID %>");
                    }
                    else {
                        alert(SSNList[0].ErrMsg);
                    }
                }
                else {
                    EmptyGrid();
                    $find("<%= ralpPreCerts.ClientID %>").hide("<%= rgSSN.ClientID %>");
                }

                rgSSN_OnGridCreated($find("<%= rgSSN.ClientID %>"), '');
                $find("<%= ralpPreCerts.ClientID %>").hide("<%= rgSSN.ClientID %>");
                $find("<%=rwSSN.ClientID %>").show();
            }

            function GetSSNFailure(result) {
                alert(result.get_message());
            }

            function rgSSN_OnCommand(sender, args) {
                BindGrid();
                args.set_cancel(true);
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

            function rbFind_OnClientClicked(sender, args) {
                if ($find("<%= rtbrwSSN.ClientID%>").get_value().length > 2) {
                    $find("<%= ralpPreCerts.ClientID %>").show("<%= rgSSN.ClientID %>");
                    BindGrid();
                }
                else {
                    alert("Please enter more than two Numbers");
                    EmptyGrid();
                }
            }

            function rgSSN_OnRowSelected(sender, args) {
                var MasterTable = sender.get_masterTableView();
                document.getElementById("<%= hfHospitalPtyID.ClientID  %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("pty_id");
                $telerik.findControl(document, "rcbHospital").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("pty_id"));
                $telerik.findControl(document, "rcbHospital").set_text(MasterTable.get_selectedItems()[0].getDataKeyValue("fid_ssn"));
                $telerik.findControl(document, "rtbHospitalName").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("pty_name"));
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
                <asp:HiddenField ID="hfSSN" runat="server" />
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
                <telerik:RadButton ID="btnSelPerCert" runat="server" Style="display: none;">
                </telerik:RadButton>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadDataForm ID="rdfPreCerts" runat="server" DataKeyNames="PRE_CERT_ID" ValidationSettings-ValidationGroup="valrdfPreCerts"
                    DataSourceID="edsPreCerts">
                    <ItemTemplate>
                    </ItemTemplate>
                    <InsertItemTemplate>
                        <table width="100%">
                            <tr>
                                <td valign="top">
                                    <fieldset>
                                        <legend>
                                            <asp:Label ID="lblprecerts" runat="server" Text="Pre-Cert"></asp:Label>
                                        </legend>
                                        <table>
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 5%; white-space: nowrap" valign="top">
                                                        <asp:ImageButton ID="imgPrecert" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            Width="18px" Height="18px" OnClientClick="return imgPrecert_OnClientClick(this)" />
                                                    </td>
                                                    <td style="width: 10%" valign="top">
                                                        <asp:Label ID="lblPatient" runat="server" Text="Patient"></asp:Label>
                                                    </td>
                                                    <td style="width: 30%" valign="top">
                                                        <telerik:RadComboBox Filter="StartsWith" ID="rcbPatientSSN" runat="server" AppendDataBoundItems="true"
                                                            ValidationGroup="valrdfPreCerts" TabIndex="11" Width="89%" EmptyMessage="Select"
                                                            MarkFirstMatch="true" DropDownWidth="410px" DataTextField="fid_ssn" HighlightTemplatedItems="true"
                                                            AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPatientSSN_OnClientItemsRequesting"
                                                            OnClientItemsRequested="Precert_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbPatientSSN_OnClientSelectedIndexChanged"
                                                            OnClientKeyPressing="Precert_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="false"
                                                            OnClientDropDownClosed="rcbPatientSSN_OnClientDropDownClosed">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 80px;">
                                                                            <asp:Label ID="lblSSN" runat="server" Text="SSN">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 170px;">
                                                                            <asp:Label ID="lblName" runat="server" Text="Name">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 120px;">
                                                                            <asp:Label ID="lblDOB" runat="server" Text="DOB">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 40px;">
                                                                            <asp:Label ID="lblGender" runat="server" Text="Gender">
                                                                            </asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                                     <table>
                                                                           <tr>
                                                                       <td align="left" style="width: 80px;vertical-align:top">
                                                                               #= Text #
                                                                         </td>
                                                                             <td align="left" style="width: 170px; vertical-align:top">
                                                                                   #= Attributes.PtyName #     
                                                                                  </td>
                                                                                  <td align="left" style="width: 120px;vertical-align:top">
                                                                                    #= Attributes.birth_date #     
                                                                                  </td>
                                                                                   <td align="left" style="width: 40px; vertical-align:top">
                                                                                   #= Attributes.gender #     
                                                                                   <td>
                                                                              </tr>
                                                                                        </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbPatientSSNForPrecerts">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblrfvPatient" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvPatientSSN" runat="server" ControlToValidate="rcbPatientSSN"
                                                            Font-Size="Smaller" ErrorMessage="Please select Patient" ForeColor="Red" ValidationGroup="valPreCerts"
                                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 5%" valign="top">
                                                        <asp:ImageButton ID="imgPatient" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            OnClientClick="return imgPatient_OnClientClick(this)" TabIndex="12" Width="18px"
                                                            Height="18px" />
                                                    </td>
                                                    <td style="width: 45%" valign="top">
                                                        <telerik:RadTextBox ID="rtbPatientName" ReadOnly="true" Width="100%" runat="server"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 5%" align="left" valign="top">
                                                        <telerik:RadButton ID="btnPrecertSearch" Width="100%" OnClientClicked="btnPrecertSearch_OnClientClicked"
                                                            TabIndex="13" AutoPostBack="false" runat="server" Text="Search">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 5%" valign="top">
                                                    </td>
                                                    <td style="width: 10%" valign="top">
                                                        <asp:Label ID="lblCode" runat="server" Width="100%" Text="Code"></asp:Label>
                                                    </td>
                                                    <td style="width: 30%" valign="top">
                                                        <telerik:RadTextBox ID="txbCode" ReadOnly="true" Width="94%" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 5%" valign="top">
                                                        <asp:Label ID="lbldate" runat="server" Width="100%" Text="Date"></asp:Label>
                                                    </td>
                                                    <td colspan="1" style="width: 40%" valign="top">
                                                        <telerik:RadDatePicker ID="rdpPrecertDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            MaxDate="01-01-3000" MinDate="01-01-1800" OnLoad="rdpPrecertDate_OnLoad" DateInput-TabIndex="14"
                                                            Width="100px" DbSelectedDate='<%# Bind("PRE_CERT_DATE") %>' Calendar-CellAlign="Center">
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
                                                        <telerik:RadTextBox ID="rtbDescription" Style="text-transform: uppercase" Width="95%"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            TabIndex="15" Text='<%# Bind("DESCRIPTION") %>' MaxLength="255" runat="server">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblDes" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDescription"
                                                            Font-Size="Smaller" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valPreCerts"
                                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 15%">
                                                    </td>
                                                    <td style="width: 2%" valign="top">
                                                        <asp:CheckBox ID="cbNoAuthorization" TabIndex="16" Width="100%" runat="server" Checked='<%# IIF(Eval("NO_AUTH_FLAG")="Y","True","False") %>' />
                                                    </td>
                                                    <td style="width: 24%" valign="top">
                                                        <asp:Label ID="lblNoAutorization" Width="100%" runat="server" Text="No Authorization?"></asp:Label>
                                                    </td>
                                                    <td style="width: 2%" valign="top">
                                                        <asp:CheckBox ID="cbLateAuthorization" TabIndex="17" Width="100%" runat="server"
                                                            Checked='<%# IIF(Eval("LATE_AUTH_FLAG")="Y","True","False") %>' />
                                                    </td>
                                                    <td style="width: 24%" valign="top">
                                                        <asp:Label ID="lblLateAuthorization" Width="100%" runat="server" Text="Late Authorization?"></asp:Label>
                                                    </td>
                                                    <td style="width: 2%" valign="top">
                                                        <asp:CheckBox ID="cbSameDayAdmission" TabIndex="18" Width="100%" runat="server" Checked='<%# IIF(Eval("SAME_DAY_ADMISSION_FLAG")="Y","True","False") %>' />
                                                    </td>
                                                    <td style="width: 26%" valign="top">
                                                        <asp:Label ID="lblSameDayAdmission" Width="100%" runat="server" Text="Same Day Admission?"></asp:Label>
                                                    </td>
                                                    <td style="width: 5%">
                                                    </td>
                                                </tr>
                                            </table>
                                        </table>
                                    </fieldset>
                                </td>
                                <td valign="top">
                                    <fieldset>
                                        <legend>
                                            <asp:Label ID="lblReviewAndSSO" runat="server" Text="Review and SSO"></asp:Label>
                                        </legend>
                                        <table width="100%">
                                            <tr>
                                                <td style="width: 15%" valign="top">
                                                    <asp:Label ID="lblRefPhysician" Width="100%" runat="server" Text="Ref Physician"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadComboBox Filter="StartsWith" ID="rcbRefPhysician" runat="server" AppendDataBoundItems="true"
                                                        Width="100%" EmptyMessage="Select" MarkFirstMatch="true" DropDownWidth="700px"
                                                        DataTextField="fid_ssn" HighlightTemplatedItems="true" TabIndex="32" AutoPostBack="false"
                                                        EnableLoadOnDemand="true" OnClientItemsRequesting="rcbRefPhysician_OnClientItemsRequesting"
                                                        OnClientItemsRequested="Precert_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbRefPhysician_OnClientSelectedIndexChanged"
                                                        OnClientKeyPressing="Precert_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="false"
                                                        OnClientDropDownClosed="rcbRefPhysician_OnClientDropDownClosed" ItemRequestTimeout="1000">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                        <asp:Label ID="lblTIN" runat="server" Text="TIN">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 160px;">
                                                                        <asp:Label ID="lblPtyName" runat="server" Text="Pty Name">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 200px;">
                                                                        <asp:Label ID="lblAddress" runat="server" Text="Address">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lbltermDate" runat="server" Text="Termination Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblAddressType" runat="server" Text="Address Type">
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
                                                                             <td align="left" style="width: 160px; vertical-align:top" >
                                                                                   #= Attributes.pty_name #     
                                                                                  </td>
                                                                                  <td align="left" style="width: 200px;vertical-align:top" >
                                                                                    #= Attributes.address #     
                                                                                  </td>
                                                                                   <td align="left" style="width: 100px;vertical-align:top" >
                                                                                   #= Attributes.effective_date #     
                                                                                   <td>
                                                                                    <td align="left" style="width: 100px;vertical-align:top" >
                                                                                   #= Attributes.termination_date #     
                                                                                   <td>
                                                                                    <td align="left" style="width: 100px;vertical-align:top" >
                                                                                   #= Attributes.address_type #     
                                                                                   <td>
                                                                              </tr>
                                                                                        </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbHospitialSSN">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td style="width: 50%" colspan="2" valign="top">
                                                    <telerik:RadTextBox ID="rtbRefPhysicianName" ReadOnly="true" Width="100%" runat="server"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 5%" valign="top">
                                                    <telerik:RadButton ID="rbtnRefPhysician" Width="100%" Text="Search" OnClientClicked="rbtnRefPhysician_OnClientClicked"
                                                        TabIndex="33" AutoPostBack="false" runat="server">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 15%" valign="top">
                                                    <asp:Label ID="lblSSOProvider" runat="server" Width="100%" Text="SSO Provider"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadComboBox Filter="StartsWith" ID="rcbSSOProvider" runat="server" AppendDataBoundItems="true"
                                                        Width="100%" EmptyMessage="Select" MarkFirstMatch="true" DropDownWidth="740px"
                                                        DataTextField="fid_ssn" HighlightTemplatedItems="true" TabIndex="34" AutoPostBack="false"
                                                        EnableLoadOnDemand="true" OnClientItemsRequesting="rcbSSOProvider_OnClientItemsRequesting"
                                                        OnClientItemsRequested="Precert_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbSSOProvider_OnClientSelectedIndexChanged"
                                                        OnClientKeyPressing="Precert_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="false"
                                                        OnClientDropDownClosed="rcbSSOProvider_OnClientDropDownClosed">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                        <asp:Label ID="lblTIN" runat="server" Text="TIN">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 160px;">
                                                                        <asp:Label ID="lblPtyName" runat="server" Text="Pty Name">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 200px;">
                                                                        <asp:Label ID="lblAddress" runat="server" Text="Address">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lbltermDate" runat="server" Text="Termination Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblAddressType" runat="server" Text="Address Type">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td align="left" style="width: 80px;vertical-align:top">
                                                                               #= Text #
                                                                         </td>
                                                                             <td align="left" style="width: 160px;vertical-align:top" >
                                                                                   #= Attributes.pty_name #     
                                                                                  </td>
                                                                                  <td align="left" style="width: 200px;vertical-align:top" >
                                                                                    #= Attributes.address #     
                                                                                  </td>
                                                                                   <td align="left" style="width: 100px;vertical-align:top" >
                                                                                   #= Attributes.effective_date #     
                                                                                   <td>
                                                                                    <td align="left" style="width: 100px;vertical-align:top" >
                                                                                   #= Attributes.termination_date #     
                                                                                   <td>
                                                                                    <td align="left" style="width: 100px;vertical-align:top" >
                                                                                   #= Attributes.address_type #     
                                                                                   <td>
                                                                              </tr>
                                                                                        </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbHospitialSSN">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td style="width: 50%" colspan="2" valign="top">
                                                    <telerik:RadTextBox ID="rtbSSOProviderName" Width="100%" runat="server" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 5%" valign="top">
                                                    <telerik:RadButton ID="rbtnSSOProvider" Width="100%" Text="Search" TabIndex="35"
                                                        OnClientClicked="rbtnSSOProvider_OnClientClicked" AutoPostBack="false" runat="server">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 15%" valign="top">
                                                    <asp:Label ID="lblReviewDate" Width="100%" runat="server" Text="Review Date"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadDatePicker ID="rdpReviewDate" DateInput-DateFormat="MM-dd-yyyy" runat="server"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        MaxDate="01-01-3000" MinDate="01-01-1800" DateInput-TabIndex="36" Width="100px"
                                                        DbSelectedDate='<%# Bind("REVIEW_DATE") %>'>
                                                    </telerik:RadDatePicker>
                                                </td>
                                                <td style="width: 5%" valign="top">
                                                    <asp:Label ID="lblreviewBy" Width="100%" runat="server" Text="By"></asp:Label>
                                                </td>
                                                <td style="width: 50%" valign="top">
                                                    <telerik:RadTextBox ID="rtbReviewDate" Style="text-transform: uppercase" Width="100%"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="30" runat="server" TabIndex="37" Text='<%# Bind("REVIEWED_BY") %>'>
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 15%" valign="top">
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <asp:CheckBox ID="cbSSORequired" runat="server" TabIndex="38" Text="SSO Required?"
                                                        Checked='<%# IIF(Eval("SSO_REQUIRED_FLAG")="Y","True","False") %>' />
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
                                                    <asp:Label ID="lblHospital" runat="server" Text="Hospital"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <asp:ImageButton ID="imgSSN" runat="server" ImageUrl="~/Picture/FindImage.jpg" Width="18px"
                                                        Height="18px" OnClientClick="return imgSSN_OnClientClick(this);" Style="vertical-align: middle;" />
                                                    <telerik:RadComboBox Filter="StartsWith" ID="rcbHospital" runat="server" AppendDataBoundItems="true"
                                                        AutoPostBack="false" Width="81%" EmptyMessage="Select" MarkFirstMatch="true"
                                                        Enabled="false" DropDownWidth="740px" DataTextField="fid_ssn" HighlightTemplatedItems="true"
                                                        TabIndex="19" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbHospital_OnClientItemsRequesting"
                                                        OnClientItemsRequested="Precert_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbHospital_OnClientSelectedIndexChanged"
                                                        OnClientKeyPressing="Precert_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                        OnClientDropDownClosed="rcbHospital_OnClientDropDownClosed" ItemRequestTimeout="1000">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                        <asp:Label ID="lblTIN" runat="server" Text="TIN">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 160px;">
                                                                        <asp:Label ID="lblPtyName" runat="server" Text="Pty Name">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 200px;">
                                                                        <asp:Label ID="lblAddress" runat="server" Text="Address">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lbltermDate" runat="server" Text="Termination Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblAddressType" runat="server" Text="Address Type">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                                     <table>
                                                                           <tr>
                                                                       <td align="left" style="width: 80px;vertical-align:top">
                                                                               #= Text #
                                                                         </td>
                                                                             <td align="left" style="width: 160px;vertical-align:top" >
                                                                                   #= Attributes.pty_name #     
                                                                                  </td>
                                                                                  <td align="left" style="width: 200px;vertical-align:top" >
                                                                                    #= Attributes.address #     
                                                                                  </td>
                                                                                   <td align="left" style="width: 100px;vertical-align:top" >
                                                                                   #= Attributes.effective_date #     
                                                                                   <td>
                                                                                    <td align="left" style="width: 100px;vertical-align:top" >
                                                                                   #= Attributes.termination_date #     
                                                                                   <td>
                                                                                    <td align="left" style="width: 100px;vertical-align:top">
                                                                                   #= Attributes.address_type #     
                                                                                   <td>
                                                                              </tr>
                                                                                        </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbHospitialSSN">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblReqHospital" runat="server" Font-Bold="false" ForeColor="Red" Text="*"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvHospital" runat="server" ControlToValidate="rcbHospital"
                                                        Font-Size="Smaller" ErrorMessage="Please select Hospital" ForeColor="Red" ValidationGroup="valPreCerts"
                                                        Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                </td>
                                                <td colspan="2" style="width: 45%" valign="top">
                                                    <telerik:RadTextBox ID="rtbHospitalName" Width="100%" runat="server" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 5%" valign="top">
                                                    <telerik:RadButton ID="btnHospitalSearch" Width="100%" Text="Search" AutoPostBack="false"
                                                        TabIndex="20" OnClientClicked="btnHospitalSearch_OnClientClicked" runat="server">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 20%" valign="top">
                                                    <asp:Label ID="lblProvidr" Width="100%" runat="server" Text="Provider"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadComboBox Filter="StartsWith" ID="rcbProvider" runat="server" AppendDataBoundItems="true"
                                                        Width="100%" EmptyMessage="Select" MarkFirstMatch="true" DropDownWidth="740px"
                                                        DataTextField="fid_ssn" HighlightTemplatedItems="true" TabIndex="21" AutoPostBack="false"
                                                        EnableLoadOnDemand="true" OnClientItemsRequesting="rcbProvider_OnClientItemsRequesting"
                                                        OnClientItemsRequested="Precert_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbProvider_OnClientSelectedIndexChanged"
                                                        OnClientKeyPressing="Precert_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                        OnClientDropDownClosed="rcbProvider_OnClientDropDownClosed" ItemRequestTimeout="1000">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                        <asp:Label ID="lblTIN" runat="server" Text="TIN">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 160px;">
                                                                        <asp:Label ID="lblPtyName" runat="server" Text="Pty Name">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 200px;">
                                                                        <asp:Label ID="lblAddress" runat="server" Text="Address">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lbltermDate" runat="server" Text="Termination Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblAddressType" runat="server" Text="Address Type">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td align="left" style="width: 80px;vertical-align:top">
                                                                               #= Text #
                                                                         </td>
                                                                             <td align="left" style="width: 160px;vertical-align:top">
                                                                                   #= Attributes.pty_name #     
                                                                                  </td>
                                                                                  <td align="left" style="width: 200px;vertical-align:top">
                                                                                    #= Attributes.address #     
                                                                                  </td>
                                                                                   <td align="left" style="width: 100px;vertical-align:top">
                                                                                   #= Attributes.effective_date #     
                                                                                   <td>
                                                                                    <td align="left" style="width: 100px;vertical-align:top">
                                                                                   #= Attributes.termination_date #     
                                                                                   <td>
                                                                                    <td align="left" style="width: 100px;vertical-align:top">
                                                                                   #= Attributes.address_type #     
                                                                                   <td>
                                                                              </tr>
                                                                                        </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbHospitialSSN">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td style="width: 45%" colspan="2" valign="top">
                                                    <telerik:RadTextBox ID="rtbProviderName" ReadOnly="true" Width="100%" runat="server"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 5%" valign="top">
                                                    <telerik:RadButton ID="rbtnProvider" Text="Search" Width="100%" AutoPostBack="false"
                                                        TabIndex="22" OnClientClicked="rbtnProvider_OnClientClicked" runat="server">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                            <tr>
                                                <%-- insert item template--%>
                                                <td style="width: 20%" valign="top">
                                                    <asp:Label ID="lblContact" runat="server" Width="100%" Text="Contact"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadComboBox Filter="StartsWith" ID="rcbContactEdit" Width="100%" runat="server"
                                                        TabIndex="23" EnableLoadOnDemand="true" OnClientItemsRequested="Precert_OnClientItemsRequested"
                                                        OnClientSelectedIndexChanged="rcbContact_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbContactEdit_OnClientDropDownClosed"
                                                        AppendDataBoundItems="true" DropDownWidth="250px" HighlightTemplatedItems="true"
                                                        AutoPostBack="false" MarkFirstMatch="true" DataTextField="PRE_CON_TYP_CODE" DataValueField="PRE_CON_TYP_ID"
                                                        Height="100" EmptyMessage="Select" ResolvedRenderMode="Classic" OnClientKeyPressing="Precert_OnClientKeyPressing"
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
                                                                <td align="left" style=" vertical-align:top">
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
                                                    <telerik:RadTextBox ID="rtbContactNameEdit" ReadOnly="true" Text='<%# Eval("PRE_CERT_CONTACT_TYPES.DESCRIPTION") %>'
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        Width="100%" runat="server">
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
                                                        MaxDate="01-01-3000" MinDate="01-01-1800" DateInput-TabIndex="24" Width="100px"
                                                        DbSelectedDate='<%# Bind("CONTACT_DATE") %>'>
                                                    </telerik:RadDatePicker>
                                                </td>
                                                <td style="width: 10%" align="right" valign="top">
                                                    <asp:Label ID="lblBy" runat="server" Width="100%" Text="By"></asp:Label>
                                                </td>
                                                <td style="width: 30%" colspan="1" valign="top">
                                                    <telerik:RadTextBox ID="rtbContDateDesc" Style="text-transform: uppercase" Width="100%"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="60" TabIndex="25" runat="server" Text='<%# Bind("CONTACTED_BY") %>'>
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
                                                        EnableLoadOnDemand="true" TabIndex="26" OnClientItemsRequested="Precert_OnClientItemsRequested"
                                                        OnClientSelectedIndexChanged="rcbBeneCode_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbBeneCodeEdit_OnClientDropDownClosed"
                                                        AppendDataBoundItems="true" DropDownWidth="360px" HighlightTemplatedItems="true"
                                                        AutoPostBack="false" MarkFirstMatch="true" DataTextField="BEN_CODE" DataValueField="BEN_ID"
                                                        Height="150px" EmptyMessage="Select" ResolvedRenderMode="Classic" ChangeTextOnKeyBoardNavigation="true"
                                                        OnClientKeyPressing="Precert_OnClientKeyPressing">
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
                                                                <td align="left" style="width: 250px; vertical-align:top">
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
                                                    <telerik:RadTextBox ID="rtbBeneCodeDescEdit" Text='<%# Eval("BENEFIT_CODES.DESCRIPTION") %>'
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ReadOnly="true" Width="100%" runat="server">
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
                                                        EnableLoadOnDemand="true" TabIndex="27" OnClientItemsRequested="Precert_OnClientItemsRequested"
                                                        OnClientSelectedIndexChanged="rcbAdmission_OnClientSelectedIndexChanged" AppendDataBoundItems="true"
                                                        DropDownWidth="280px" HighlightTemplatedItems="true" AutoPostBack="false" MarkFirstMatch="true"
                                                        DataTextField="PRE_ADM_CODE" DataValueField="PRE_ADM_ID" Height="150px" EmptyMessage="Select"
                                                        ResolvedRenderMode="Classic" OnClientKeyPressing="Precert_OnClientKeyPressing"
                                                        OnClientDropDownClosed="rcbAdmission_OnClientDropDownClosed" ChangeTextOnKeyBoardNavigation="true">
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
                                                                <td align="left" style="vertical-align:top">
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
                                                    <telerik:RadTextBox ID="rtbAdmissionDescEdit" Text='<%# Eval("PRE_ADMISSION_TYPES.DESCRIPTION") %>'
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ReadOnly="true" Width="100%" runat="server">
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
                                                        onkeydown="PreventBackSpaceTemp(this, event);" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        MaxDate="01-01-3000" MinDate="01-01-1800" DateInput-TabIndex="28" Width="100px"
                                                        DbSelectedDate='<%# Bind("SCH_AUTH_DATE") %>'>
                                                    </telerik:RadDatePicker>
                                                </td>
                                                <td align="right" style="width: 15%" valign="top">
                                                    <asp:Label ID="lblSurgDate" runat="server" Width="100%" Text="Surg Date"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadDatePicker ID="rdpSurgDate" DateInput-DateFormat="MM-dd-yyyy" runat="server"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        MaxDate="01-01-3000" MinDate="01-01-1800" DateInput-TabIndex="29" Width="100px"
                                                        DbSelectedDate='<%# Bind("SCH_SURGERY_DATE") %>'>
                                                    </telerik:RadDatePicker>
                                                </td>
                                                <td style="width: 5%" valign="top">
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 20%" valign="top">
                                                    <asp:Label ID="lblReqFor" runat="server" Width="100%" Text="Requested for"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadComboBox Filter="StartsWith" ID="rcbReqFor" Width="100%" runat="server"
                                                        EnableLoadOnDemand="true" TabIndex="30" OnClientItemsRequested="Precert_OnClientItemsRequested"
                                                        OnClientSelectedIndexChanged="rcbReqFor_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbReqFor_OnClientDropDownClosed"
                                                        AppendDataBoundItems="true" DropDownWidth="280px" HighlightTemplatedItems="true"
                                                        AutoPostBack="false" MarkFirstMatch="true" DataTextField="REV_CODE" DataValueField="REV_COD_ID"
                                                        Height="150px" EmptyMessage="Select" ResolvedRenderMode="Classic" ChangeTextOnKeyBoardNavigation="true"
                                                        OnClientKeyPressing="Precert_OnClientKeyPressing">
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
                                                    <telerik:RadTextBox ID="rtbReqForEdit" Text='<%# Eval("REVENUE_CODES.DESCRIPTION") %>'
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ReadOnly="true" Width="100%" runat="server">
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
                                                        EnableLoadOnDemand="true" TabIndex="31" OnClientSelectedIndexChanged="rcbActueCode_OnClientSelectedIndexChanged"
                                                        OnClientDropDownClosed="rcbActueCode_OnClientDropDownClosed" AppendDataBoundItems="true"
                                                        DropDownWidth="330px" HighlightTemplatedItems="true" OnClientItemsRequested="Precert_OnClientItemsRequested"
                                                        AutoPostBack="false" MarkFirstMatch="true" DataTextField="PRE_ACU_CODE" DataValueField="PRE_ACU_ID"
                                                        Height="150px" EmptyMessage="Select" ResolvedRenderMode="Classic" ChangeTextOnKeyBoardNavigation="true"
                                                        OnClientKeyPressing="Precert_OnClientKeyPressing">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 80px;" align="left">
                                                                        <asp:Label ID="lblHeaderCode" runat="server" Text="Acute Code"></asp:Label>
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
                                                    <telerik:RadTextBox ID="rtbActueCodeEdit" Width="100%" Text='<%#Eval("PRE_ACUTE_CODES.DESCRIPTION")%>'
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ReadOnly="true" runat="server">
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
                                        <%-- insert item code --%>
                                        <table width="100%">
                                            <tr>
                                                <td style="width: 20%" valign="top">
                                                    <asp:Label ID="lblReasonCode" Width="100%" runat="server" Text="Reason Code"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadComboBox Filter="StartsWith" ID="rcbReasonCode" Width="100%" runat="server"
                                                        TabIndex="39" EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbReasonCode_OnClientSelectedIndexChanged"
                                                        AppendDataBoundItems="true" OnClientDropDownClosed="rcbReasonCode_OnClientDropDownClosed"
                                                        OnClientItemsRequested="Precert_OnClientItemsRequested" DropDownWidth="280px"
                                                        HighlightTemplatedItems="true" AutoPostBack="false" MarkFirstMatch="true" DataTextField="PRE_REA_CODE"
                                                        DataValueField="PRE_REA_ID" Height="150px" EmptyMessage="Select" ResolvedRenderMode="Classic"
                                                        ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="Precert_OnClientKeyPressing">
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
                                                                                            <td align="left" style="vertical-align:top">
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
                                                    <telerik:RadTextBox ID="rtbReasonCodeEdit" Text='<%#Eval("PRE_REASON_CODES.DESCRIPTION")%>'
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ReadOnly="true" Width="100%" runat="server">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 5%" valign="top">
                                                </td>
                                            </tr>
                                            <tr>
                                                <%-- INSERT ITEM --%>
                                                <td style="width: 20%" valign="top">
                                                    <asp:Label ID="lblDenialCode" Width="100%" runat="server" Text="Denial Code"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadComboBox Filter="StartsWith" ID="rcbDenialCode" Width="100%" runat="server"
                                                        EnableLoadOnDemand="true" TabIndex="40" OnClientItemsRequesting="rcbDenialCode_OnClientItemsRequesting"
                                                        OnClientSelectedIndexChanged="rcbDenialCode_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbDenialCode_OnClientDropDownClosed"
                                                        AppendDataBoundItems="true" DropDownWidth="330px" HighlightTemplatedItems="true"
                                                        AutoPostBack="false" MarkFirstMatch="true" DataTextField="INE_CODE" DataValueField="INE_ID"
                                                        Height="150px" EmptyMessage="Select" ResolvedRenderMode="Classic">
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
                                                                            <td align="left" style="vertical-align:top">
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
                                                    <telerik:RadTextBox ID="rtbDenialCodeEdit" Width="100%" runat="server" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        Text='<%#Eval("INELIGIBLE_CODES.INE_COMMENT")%>'>
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 5%" valign="top">
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 20%" valign="top">
                                                    <asp:Label ID="lblSymptomDate" runat="server" Width="100%" Text="Symptom Start Date"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadDatePicker ID="rdpSymptomDate" Width="100px" DateInput-DateFormat="MM-dd-yyyy"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        MaxDate="01-01-3000" MinDate="01-01-1800" DateInput-TabIndex="41" DbSelectedDate='<%# Bind("SYMPTOM_START_DATE") %>'
                                                        runat="server">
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
                                                        MaxLength="240" TabIndex="42" Text='<%# Bind("RC_TEAM") %>' runat="server">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 20%" valign="top">
                                                    <asp:Label ID="lblHHCDays" Width="100%" runat="server" Text="HHC Days"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadNumericTextBox NumberFormat-DecimalDigits="0" ID="rtbHHCDays" Width="100%"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Type="Number" EnabledStyle-HorizontalAlign="Right"
                                                        TabIndex="43" MaxLength="3" runat="server" Text='<%# Bind("HHC_DAYS") %>'>
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 20%" valign="top">
                                                    <asp:Label ID="lblInitialReqDays" Width="100%" runat="server" Text="Initial Req Days"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadNumericTextBox NumberFormat-DecimalDigits="0" ID="rtbInitialReqDays"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" EnabledStyle-HorizontalAlign="Right"
                                                        MaxLength="3" TabIndex="44" Width="100%" Text='<%# Bind("INITIAL_REQUESTED_DAYS") %>'
                                                        runat="server">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 20%" valign="top">
                                                    <asp:Label ID="lblTotalReqDays" Width="100%" runat="server" Text="Total Req Days"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadNumericTextBox ID="rtbTotalReqDays" MaxLength="3" TabIndex="45" Width="100%"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" MinValue="-999" MaxValue="999" Type="Number"
                                                        EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="0" Text='<%# Bind("TOTAL_REQUESTED_DAYS") %>'
                                                        runat="server">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td align="right" style="width: 20%;" valign="top">
                                                    <asp:Label ID="lblTotalGrantedDays" Width="100%" runat="server" Text="Total Granted Days"></asp:Label>
                                                </td>
                                                <td style="width: 25%" valign="top">
                                                    <table>
                                                        <tr>
                                                            <td valign="top">
                                                                <telerik:RadNumericTextBox ID="rtbTotalGrantedDays" NumberFormat-DecimalDigits="0"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" EnabledStyle-HorizontalAlign="Right"
                                                                    MaxLength="3" TabIndex="46" Width="100%" Text='<%# Bind("TOTAL_GRANTED_DAYS") %>'
                                                                    runat="server">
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
                                                    <telerik:RadNumericTextBox TabIndex="47" Width="100%" NumberFormat-DecimalDigits="2"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" EnabledStyle-HorizontalAlign="Right"
                                                        Text='<%# Bind("ESTIMATED_COST") %>' MaxLength="7" ID="rtbEstimatedCost" runat="server">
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
                                                    <telerik:RadTextBox ID="rtbDisChargeInfo" Style="text-transform: uppercase" TabIndex="48"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="60" Width="100%" Text='<%# Bind("DISCHARGE_INFO") %>' runat="server">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </fieldset>
                                </td>
                            </tr>
                            <tr>
                                <td width="100%" style="height: 20px" align="center" colspan="2">
                                    <telerik:RadButton ID="rtbInsert" runat="server" Text="Save" CommandName="PerformInsert"
                                        Enabled="false" ToolTip="Save" ValidationGroup="valPreCerts" OnClientClicking="imgSave_OnClientClick"
                                        TabIndex="49">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rtbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                        ToolTip="Cancel" TabIndex="50">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </InsertItemTemplate>
                    <EditItemTemplate>
                        <table width="100%">
                            <tr>
                                <td valign="top">
                                    <fieldset>
                                        <legend>
                                            <asp:Label ID="lblprecerts" runat="server" Text="Pre-Cert"></asp:Label>
                                        </legend>
                                        <table>
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 5%; white-space: nowrap" valign="top">
                                                        <asp:ImageButton ID="imgNew" runat="server" Height="18px" Width="18px" ToolTip="Add New Precert"
                                                            ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return imgNew_OnClientClick(this)" />
                                                        <asp:ImageButton ID="imgPrecert" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            Width="18px" Height="18px" OnClientClick="return imgPrecert_OnClientClick(this)" />
                                                    </td>
                                                    <td style="width: 10%" valign="top">
                                                        <asp:Label ID="lblPatient" runat="server" Text="Patient"></asp:Label>
                                                    </td>
                                                    <td style="width: 30%" valign="top">
                                                        <telerik:RadComboBox ID="rcbPatientSSN" runat="server" AppendDataBoundItems="true"
                                                            Enabled="false" Text='<%# Eval("PARTIES1.FID_SSN") %>' Width="89%" EmptyMessage="Select"
                                                            MarkFirstMatch="true" DropDownWidth="410px" DataTextField="fid_ssn" HighlightTemplatedItems="true"
                                                            AutoPostBack="true" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPatientSSN_OnClientItemsRequesting"
                                                            OnClientItemsRequested="Precert_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbPatientSSN_OnClientSelectedIndexChanged"
                                                            OnClientKeyPressing="Precert_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="false"
                                                            OnClientDropDownClosed="rcbPatientSSN_OnClientDropDownClosed">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 80px;">
                                                                            <asp:Label ID="lblSSN" runat="server" Text="SSN">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 170px;">
                                                                            <asp:Label ID="lblName" runat="server" Text="Name">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 120px;">
                                                                            <asp:Label ID="lblDOB" runat="server" Text="DOB">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 40px;">
                                                                            <asp:Label ID="lblGender" runat="server" Text="Gender">
                                                                            </asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                                         <table>
                                                                           <tr>
                                                                               <td align="left" style="width: 80px;vertical-align:top">
                                                                                       #= Text #
                                                                                 </td>
                                                                             <td align="left" style="width: 170px;vertical-align:top" >
                                                                                   #= Attributes.PtyName #     
                                                                                  </td>
                                                                                  <td align="left" style="width: 120px;vertical-align:top" >
                                                                                    #= Attributes.birth_date #     
                                                                                  </td>
                                                                                   <td align="left" style="width: 40px;vertical-align:top" >
                                                                                   #= Attributes.gender #     
                                                                                   <td>
                                                                              </tr>
                                                                                        </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbPatientSSNForPrecerts">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblrfvPatient" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvPatientSSN" runat="server" ControlToValidate="rcbPatientSSN"
                                                            Font-Size="Smaller" ErrorMessage="Please select Patient" ForeColor="Red" ValidationGroup="valPreCerts"
                                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 5%" valign="top">
                                                        <asp:ImageButton ID="imgPatient" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            Enabled="false" Width="18px" Height="18px" />
                                                    </td>
                                                    <td style="width: 45%" valign="top">
                                                        <telerik:RadTextBox ID="rtbPatientName" ReadOnly="true" Width="100%" Text='<%# Eval("PARTIES1.NAME") & ", " &  Eval("PARTIES1.FIRST_NAME")  & " " & Eval("PARTIES1.MIDDLE_INITIAL") %>'
                                                            runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 5%" align="left" valign="top">
                                                        <telerik:RadButton ID="btnPrecertSearch" Width="100%" Enabled="false" OnClientClicked="btnPrecertSearch_OnClientClicked"
                                                            AutoPostBack="false" runat="server" Text="Search">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 5%" valign="top">
                                                    </td>
                                                    <td style="width: 10%" valign="top">
                                                        <asp:Label ID="lblCode" runat="server" Width="100%" Text="Code"></asp:Label>
                                                    </td>
                                                    <td style="width: 30%" valign="top">
                                                        <telerik:RadTextBox ID="txbCode" ReadOnly="true" Width="97%" runat="server" Text='<%# Bind("PRE_CERT_CODE") %>'
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 5%" valign="top">
                                                        <asp:Label ID="lbldate" runat="server" Width="100%" Text="Date"></asp:Label>
                                                    </td>
                                                    <td style="width: 40%" valign="top">
                                                        <telerik:RadDatePicker ID="rdpPrecertDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            MaxDate="01-01-3000" MinDate="01-01-1800" Width="100px" DbSelectedDate='<%# Bind("PRE_CERT_DATE") %>'
                                                            Calendar-CellAlign="Center">
                                                            <DateInput ClientEvents-OnBlur="diPrecertDate_OnBlur" TabIndex="51" ID="diPrecertDate"
                                                                runat="server">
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
                                                        <telerik:RadTextBox ID="rtbDescription" Style="text-transform: uppercase" Width="95%"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            TabIndex="52" Text='<%# Bind("DESCRIPTION") %>' MaxLength="255" runat="server">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblDes" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDescription"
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
                                                        <asp:CheckBox ID="cbNoAuthorization" Width="100%" TabIndex="53" runat="server" Checked='<%# IIF(Eval("NO_AUTH_FLAG")="Y","True","False") %>' />
                                                    </td>
                                                    <td style="width: 24%" valign="top">
                                                        <asp:Label ID="lblNoAutorization" Width="100%" runat="server" Text="No Authorization?"></asp:Label>
                                                    </td>
                                                    <td style="width: 2%" valign="top">
                                                        <asp:CheckBox ID="cbLateAuthorization" Width="100%" runat="server" TabIndex="54"
                                                            Checked='<%# IIF(Eval("LATE_AUTH_FLAG")="Y","True","False") %>' />
                                                    </td>
                                                    <td style="width: 24%" valign="top">
                                                        <asp:Label ID="lblLateAuthorization" Width="100%" runat="server" Text="Late Authorization?"></asp:Label>
                                                    </td>
                                                    <td style="width: 2%" valign="top">
                                                        <asp:CheckBox ID="cbSameDayAdmission" Width="100%" runat="server" TabIndex="55" Checked='<%# IIF(Eval("SAME_DAY_ADMISSION_FLAG")="Y","True","False") %>' />
                                                    </td>
                                                    <td style="width: 26%" valign="top">
                                                        <asp:Label ID="lblSameDayAdmission" Width="100%" runat="server" Text="Same Day Admission?"></asp:Label>
                                                    </td>
                                                    <td style="width: 5%" valign="top">
                                                    </td>
                                                </tr>
                                            </table>
                                        </table>
                                    </fieldset>
                                </td>
                                <td valign="top">
                                    <fieldset>
                                        <legend>
                                            <asp:Label ID="lblReviewAndSSO" runat="server" Text="Review and SSO"></asp:Label>
                                        </legend>
                                        <table width="100%">
                                            <tr>
                                                <td style="width: 15%" valign="top">
                                                    <asp:Label ID="lblRefPhysician" Width="100%" runat="server" Text="Ref Physician"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadComboBox Filter="StartsWith" ID="rcbRefPhysician" runat="server" AppendDataBoundItems="true"
                                                        Text='<%# Eval("PARTIES3.FID_SSN")%>' Width="100%" EmptyMessage="Select" MarkFirstMatch="true"
                                                        DropDownWidth="700px" DataTextField="fid_ssn" HighlightTemplatedItems="true"
                                                        TabIndex="69" AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbRefPhysician_OnClientItemsRequesting"
                                                        OnClientItemsRequested="Precert_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbRefPhysician_OnClientSelectedIndexChanged"
                                                        OnClientKeyPressing="Precert_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="false"
                                                        OnClientDropDownClosed="rcbRefPhysician_OnClientDropDownClosed" ItemRequestTimeout="1000">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                        <asp:Label ID="lblTIN" runat="server" Text="TIN">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 160px;">
                                                                        <asp:Label ID="lblPtyName" runat="server" Text="Pty Name">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 200px;">
                                                                        <asp:Label ID="lblAddress" runat="server" Text="Address">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lbltermDate" runat="server" Text="Termination Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblAddressType" runat="server" Text="Address Type">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td align="left" style="width: 80px;vertical-align:top">
                                                                               #= Text #
                                                                         </td>
                                                                             <td align="left" style="width: 160px;vertical-align:top">
                                                                                   #= Attributes.pty_name #     
                                                                                  </td>
                                                                                  <td align="left" style="width: 200px;vertical-align:top">
                                                                                    #= Attributes.address #     
                                                                                  </td>
                                                                                   <td align="left" style="width: 100px;vertical-align:top">
                                                                                   #= Attributes.effective_date #     
                                                                                   <td>
                                                                                    <td align="left" style="width: 100px;vertical-align:top">
                                                                                   #= Attributes.termination_date #     
                                                                                   <td>
                                                                                    <td align="left" style="width: 100px;vertical-align:top">
                                                                                   #= Attributes.address_type #     
                                                                                   <td>
                                                                              </tr>
                                                                                        </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbHospitialSSN">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td style="width: 50%" colspan="2" valign="top">
                                                    <telerik:RadTextBox ID="rtbRefPhysicianName" ReadOnly="true" Text='<%# Eval("PARTIES3.NAME") & ", " &  Eval("PARTIES3.FIRST_NAME")  & " " & Eval("PARTIES3.MIDDLE_INITIAL") %>'
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        Width="100%" runat="server">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 5%" valign="top">
                                                    <telerik:RadButton ID="rbtnRefPhysician" Width="100%" Text="Search" OnClientClicked="rbtnRefPhysician_OnClientClicked"
                                                        TabIndex="70" AutoPostBack="false" runat="server">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 15%" valign="top">
                                                    <asp:Label ID="lblSSOProvider" runat="server" Width="100%" Text="SSO Provider"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadComboBox Filter="StartsWith" ID="rcbSSOProvider" runat="server" AppendDataBoundItems="true"
                                                        Text='<%# Eval("PARTIES4.FID_SSN")%>' Width="100%" EmptyMessage="Select" MarkFirstMatch="true"
                                                        DropDownWidth="740px" DataTextField="fid_ssn" HighlightTemplatedItems="true"
                                                        TabIndex="71" AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbSSOProvider_OnClientItemsRequesting"
                                                        OnClientItemsRequested="Precert_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbSSOProvider_OnClientSelectedIndexChanged"
                                                        OnClientKeyPressing="Precert_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="false"
                                                        OnClientDropDownClosed="rcbSSOProvider_OnClientDropDownClosed" ItemRequestTimeout="1000">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                        <asp:Label ID="lblTIN" runat="server" Text="TIN">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 160px;">
                                                                        <asp:Label ID="lblPtyName" runat="server" Text="Pty Name">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 200px;">
                                                                        <asp:Label ID="lblAddress" runat="server" Text="Address">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lbltermDate" runat="server" Text="Termination Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblAddressType" runat="server" Text="Address Type">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td align="left" style="width: 80px;vertical-align:top">
                                                                               #= Text #
                                                                         </td>
                                                                             <td align="left" style="width: 160px;vertical-align:top" >
                                                                                   #= Attributes.pty_name #     
                                                                                  </td>
                                                                                  <td align="left" style="width: 200px;vertical-align:top" >
                                                                                    #= Attributes.address #     
                                                                                  </td>
                                                                                   <td align="left" style="width: 100px;vertical-align:top" >
                                                                                   #= Attributes.effective_date #     
                                                                                   <td>
                                                                                    <td align="left" style="width: 100px;vertical-align:top" >
                                                                                   #= Attributes.termination_date #     
                                                                                   <td>
                                                                                    <td align="left" style="width: 100px;vertical-align:top" >
                                                                                   #= Attributes.address_type #     
                                                                                   <td>
                                                                              </tr>
                                                                                        </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbHospitialSSN">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td style="width: 50%" colspan="2" valign="top">
                                                    <telerik:RadTextBox ID="rtbSSOProviderName" ReadOnly="true" Text='<%# Eval("PARTIES4.NAME") & ", " &  Eval("PARTIES4.FIRST_NAME")  & " " & Eval("PARTIES4.MIDDLE_INITIAL") %>'
                                                        Width="100%" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 5%" valign="top">
                                                    <telerik:RadButton ID="rbtnSSOProvider" Width="100%" Text="Search" OnClientClicked="rbtnSSOProvider_OnClientClicked"
                                                        TabIndex="72" AutoPostBack="false" runat="server">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 15%" valign="top">
                                                    <asp:Label ID="lblReviewDate" Width="100%" runat="server" Text="Review Date"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadDatePicker ID="rdpReviewDate" DateInput-DateFormat="MM-dd-yyyy" runat="server"
                                                        MaxDate="01-01-3000" MinDate="01-01-1800" DateInput-TabIndex="73" Width="100px"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        DbSelectedDate='<%# Bind("REVIEW_DATE") %>'>
                                                    </telerik:RadDatePicker>
                                                </td>
                                                <td style="width: 5%" valign="top">
                                                    <asp:Label ID="lblreviewBy" Width="100%" runat="server" Text="By"></asp:Label>
                                                </td>
                                                <td style="width: 50%" valign="top">
                                                    <telerik:RadTextBox ID="rtbReviewDate" Style="text-transform: uppercase" Width="100%"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="30" TabIndex="74" runat="server" Text='<%# Bind("REVIEWED_BY") %>'>
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 15%" valign="top">
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <asp:CheckBox ID="cbSSORequired" runat="server" TabIndex="75" Text="SSO Required?"
                                                        Checked='<%# IIF(Eval("SSO_REQUIRED_FLAG")="Y","True","False") %>' />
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
                                                    <telerik:RadComboBox Filter="StartsWith" ID="rcbHospital" runat="server" AppendDataBoundItems="true"
                                                        Text='<%# Eval("PARTIES.FID_SSN")%>' AutoPostBack="false" Width="91%" EmptyMessage="Select"
                                                        MarkFirstMatch="true" DropDownWidth="740px" DataTextField="fid_ssn" HighlightTemplatedItems="true"
                                                        TabIndex="56" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbHospital_OnClientItemsRequesting"
                                                        DataValueField="FACILITY_PTY_ID" OnClientItemsRequested="Precert_OnClientItemsRequested"
                                                        OnClientSelectedIndexChanged="rcbHospital_OnClientSelectedIndexChanged" OnClientKeyPressing="Precert_OnClientKeyPressing"
                                                        ChangeTextOnKeyBoardNavigation="true" OnClientDropDownClosed="rcbHospital_OnClientDropDownClosed"
                                                        ItemRequestTimeout="1000">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                        <asp:Label ID="lblTIN" runat="server" Text="TIN">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 160px;">
                                                                        <asp:Label ID="lblPtyName" runat="server" Text="Pty Name">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 200px;">
                                                                        <asp:Label ID="lblAddress" runat="server" Text="Address">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lbltermDate" runat="server" Text="Termination Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblAddressType" runat="server" Text="Address Type">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td align="left" style="width: 80px;vertical-align:top">
                                                                               #= Text #
                                                                         </td>
                                                                             <td align="left" style="width: 160px;vertical-align:top">
                                                                                   #= Attributes.pty_name #     
                                                                                  </td>
                                                                                  <td align="left" style="width: 200px;vertical-align:top">
                                                                                    #= Attributes.address #     
                                                                                  </td>
                                                                                   <td align="left" style="width: 100px;vertical-align:top">
                                                                                   #= Attributes.effective_date #     
                                                                                   <td>
                                                                                    <td align="left" style="width: 100px;vertical-align:top">
                                                                                   #= Attributes.termination_date #     
                                                                                   <td>
                                                                                    <td align="left" style="width: 100px;vertical-align:top">
                                                                                   #= Attributes.address_type #     
                                                                                   <td>
                                                                              </tr>
                                                                                        </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbHospitialSSN">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblrfHospital" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvHospital" runat="server" ControlToValidate="rcbHospital"
                                                        Font-Size="Smaller" ErrorMessage="Please select Hospital" ForeColor="Red" ValidationGroup="valPreCerts"
                                                        Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                </td>
                                                <td colspan="2" style="width: 45%" valign="top">
                                                    <telerik:RadTextBox ID="rtbHospitalName" Text='<%# Eval("PARTIES.NAME") & ", " &  Eval("PARTIES.FIRST_NAME")  & " " & Eval("PARTIES.MIDDLE_INITIAL") %>'
                                                        ReadOnly="true" Width="100%" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 5%" valign="top">
                                                    <telerik:RadButton ID="btnHospitalSearch" Width="100%" Text="Search" AutoPostBack="false"
                                                        TabIndex="57" OnClientClicked="btnHospitalSearch_OnClientClicked" runat="server">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 20%" valign="top">
                                                    <asp:Label ID="lblProvidr" Width="100%" runat="server" Text="Provider"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadComboBox Filter="StartsWith" ID="rcbProvider" runat="server" AppendDataBoundItems="true"
                                                        Text='<%# Eval("PARTIES2.FID_SSN")%>' Width="100%" EmptyMessage="Select" MarkFirstMatch="true"
                                                        DropDownWidth="740px" DataTextField="fid_ssn" HighlightTemplatedItems="true"
                                                        TabIndex="58" AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbProvider_OnClientItemsRequesting"
                                                        OnClientItemsRequested="Precert_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbProvider_OnClientSelectedIndexChanged"
                                                        OnClientKeyPressing="Precert_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="false"
                                                        OnClientDropDownClosed="rcbProvider_OnClientDropDownClosed" ItemRequestTimeout="1000">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                        <asp:Label ID="lblTIN" runat="server" Text="TIN">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 160px;">
                                                                        <asp:Label ID="lblPtyName" runat="server" Text="Pty Name">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 200px;">
                                                                        <asp:Label ID="lblAddress" runat="server" Text="Address">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lbltermDate" runat="server" Text="Termination Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblAddressType" runat="server" Text="Address Type">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td align="left" style="width: 80px;vertical-align:top">
                                                                               #= Text #
                                                                         </td>
                                                                             <td align="left" style="width: 160px;vertical-align:top" >
                                                                                   #= Attributes.pty_name #     
                                                                                  </td>
                                                                                  <td align="left" style="width: 200px;vertical-align:top" >
                                                                                    #= Attributes.address #     
                                                                                  </td>
                                                                                   <td align="left" style="width: 100px;vertical-align:top" >
                                                                                   #= Attributes.effective_date #     
                                                                                   <td>
                                                                                    <td align="left" style="width: 100px;vertical-align:top" >
                                                                                   #= Attributes.termination_date #     
                                                                                   <td>
                                                                                    <td align="left" style="width: 100px;vertical-align:top" >
                                                                                   #= Attributes.address_type #     
                                                                                   <td>
                                                                              </tr>
                                                                                        </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbHospitialSSN">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td style="width: 45%" colspan="2" valign="top">
                                                    <telerik:RadTextBox ID="rtbProviderName" Text='<%# Eval("PARTIES2.NAME") & ", " &  Eval("PARTIES2.FIRST_NAME")  & " " & Eval("PARTIES2.MIDDLE_INITIAL") %>'
                                                        ReadOnly="true" Width="100%" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 5%" valign="top">
                                                    <telerik:RadButton ID="rbtnProvider" Text="Search" Width="100%" AutoPostBack="false"
                                                        TabIndex="59" OnClientClicked="rbtnProvider_OnClientClicked" runat="server">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                            <tr>
                                                <%-- edit item --%>
                                                <td style="width: 20%" valign="top">
                                                    <asp:Label ID="lblContact" runat="server" Width="100%" Text="Contact"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadComboBox Filter="StartsWith" ID="rcbContactEdit" Width="100%" runat="server"
                                                        Text='<%# Eval("PRE_CERT_CONTACT_TYPES.PRE_CON_TYP_CODE")%>' TabIndex="60" EnableLoadOnDemand="true"
                                                        OnClientItemsRequested="Precert_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbContact_OnClientSelectedIndexChanged"
                                                        OnClientDropDownClosed="rcbContactEdit_OnClientDropDownClosed" AppendDataBoundItems="true"
                                                        DropDownWidth="250px" HighlightTemplatedItems="true" AutoPostBack="false" MarkFirstMatch="true"
                                                        DataTextField="PRE_CON_TYP_CODE" DataValueField="PRE_CON_TYP_ID" Height="100"
                                                        EmptyMessage="Select" ResolvedRenderMode="Classic" OnClientKeyPressing="Precert_OnClientKeyPressing"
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
                                                    <telerik:RadTextBox ID="rtbContactNameEdit" Text='<%# Eval("PRE_CERT_CONTACT_TYPES.DESCRIPTION") %>'
                                                        ReadOnly="true" Width="100%" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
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
                                                        MaxDate="01-01-3000" MinDate="01-01-1800" DateInput-TabIndex="61" DateInput-ReadOnlyStyle-HorizontalAlign="Center"
                                                        Width="100px" DbSelectedDate='<%# Bind("CONTACT_DATE") %>'>
                                                    </telerik:RadDatePicker>
                                                </td>
                                                <td style="width: 10%" align="right" valign="top">
                                                    <asp:Label ID="lblBy" runat="server" Width="100%" Text="By"></asp:Label>
                                                </td>
                                                <td style="width: 30%" colspan="1" valign="top">
                                                    <telerik:RadTextBox ID="rtbContDateDesc" Style="text-transform: uppercase" Width="100%"
                                                        MaxLength="60" TabIndex="62" runat="server" Text='<%# Bind("CONTACTED_BY") %>'
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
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
                                                        Text='<%# Eval("BENEFIT_CODES.BEN_CODE")%>' EnableLoadOnDemand="true" TabIndex="63"
                                                        OnClientItemsRequested="Precert_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbBeneCode_OnClientSelectedIndexChanged"
                                                        OnClientDropDownClosed="rcbBeneCodeEdit_OnClientDropDownClosed" AppendDataBoundItems="true"
                                                        DropDownWidth="360px" HighlightTemplatedItems="true" AutoPostBack="false" MarkFirstMatch="true"
                                                        DataTextField="BEN_CODE" DataValueField="BEN_ID" Height="150px" EmptyMessage="Select"
                                                        ResolvedRenderMode="Classic" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="Precert_OnClientKeyPressing">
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
                                                    <telerik:RadTextBox ID="rtbBeneCodeDescEdit" Text='<%# Eval("BENEFIT_CODES.DESCRIPTION") %>'
                                                        ReadOnly="true" Width="100%" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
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
                                                        Text='<%# Eval("PRE_ADMISSION_TYPES.PRE_ADM_CODE")%>' EnableLoadOnDemand="true"
                                                        TabIndex="64" OnClientItemsRequested="Precert_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbAdmission_OnClientSelectedIndexChanged"
                                                        AppendDataBoundItems="true" DropDownWidth="280px" HighlightTemplatedItems="true"
                                                        AutoPostBack="false" MarkFirstMatch="true" DataTextField="PRE_ADM_CODE" DataValueField="PRE_ADM_ID"
                                                        Height="150px" EmptyMessage="Select" ResolvedRenderMode="Classic" OnClientKeyPressing="Precert_OnClientKeyPressing"
                                                        OnClientDropDownClosed="rcbAdmission_OnClientDropDownClosed" ChangeTextOnKeyBoardNavigation="true">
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
                                                    <telerik:RadTextBox ID="rtbAdmissionDescEdit" Text='<%# Eval("PRE_ADMISSION_TYPES.DESCRIPTION") %>'
                                                        ReadOnly="true" Width="100%" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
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
                                                        DateInput-TabIndex="65" Width="100px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        DbSelectedDate='<%# Bind("SCH_AUTH_DATE") %>'>
                                                    </telerik:RadDatePicker>
                                                </td>
                                                <td align="right" style="width: 15%" valign="top">
                                                    <asp:Label ID="lblSurgDate" runat="server" Width="100%" Text="Surg Date"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadDatePicker ID="rdpSurgDate" DateInput-DateFormat="MM-dd-yyyy" runat="server"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                        DateInput-TabIndex="66" Width="100px" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        DbSelectedDate='<%# Bind("SCH_SURGERY_DATE") %>'>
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
                                                        EnableLoadOnDemand="true" TabIndex="67" Text='<%# Eval("REVENUE_CODES.REV_CODE")%>'
                                                        OnClientItemsRequested="Precert_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbReqFor_OnClientSelectedIndexChanged"
                                                        OnClientDropDownClosed="rcbReqFor_OnClientDropDownClosed" AppendDataBoundItems="true"
                                                        DropDownWidth="400px" HighlightTemplatedItems="true" AutoPostBack="false" MarkFirstMatch="true"
                                                        DataTextField="REV_CODE" DataValueField="REV_COD_ID" Height="150px" EmptyMessage="Select"
                                                        ResolvedRenderMode="Classic" OnClientKeyPressing="Precert_OnClientKeyPressing"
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
                                                    <telerik:RadTextBox ID="rtbReqForEdit" Text='<%# Eval("REVENUE_CODES.DESCRIPTION") %>'
                                                        ReadOnly="true" Width="100%" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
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
                                                        EnableLoadOnDemand="true" TabIndex="68" Text='<%# Eval("PRE_ACUTE_CODES.PRE_ACU_CODE")%>'
                                                        OnClientSelectedIndexChanged="rcbActueCode_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbActueCode_OnClientDropDownClosed"
                                                        AppendDataBoundItems="true" DropDownWidth="330px" HighlightTemplatedItems="true"
                                                        OnClientItemsRequested="Precert_OnClientItemsRequested" AutoPostBack="false"
                                                        MarkFirstMatch="true" DataTextField="PRE_ACU_CODE" DataValueField="PRE_ACU_ID"
                                                        Height="150px" EmptyMessage="Select" ResolvedRenderMode="Classic" ChangeTextOnKeyBoardNavigation="true"
                                                        OnClientKeyPressing="Precert_OnClientKeyPressing">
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
                                                    <telerik:RadTextBox ID="rtbActueCodeEdit" Width="100%" Text='<%#Eval("PRE_ACUTE_CODES.DESCRIPTION")%>'
                                                        ReadOnly="true" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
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
                                                <td style="width: 20%" valign="top">
                                                    <asp:Label ID="lblReasonCode" Width="100%" runat="server" Text="Reason Code"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadComboBox Filter="StartsWith" ID="rcbReasonCode" Width="100%" runat="server"
                                                        Text='<%# Eval("PRE_REASON_CODES.PRE_REA_CODE")%>' TabIndex="76" EnableLoadOnDemand="true"
                                                        OnClientSelectedIndexChanged="rcbReasonCode_OnClientSelectedIndexChanged" AppendDataBoundItems="true"
                                                        OnClientDropDownClosed="rcbReasonCode_OnClientDropDownClosed" OnClientItemsRequested="Precert_OnClientItemsRequested"
                                                        DropDownWidth="280px" HighlightTemplatedItems="true" AutoPostBack="false" MarkFirstMatch="true"
                                                        DataTextField="PRE_REA_CODE" DataValueField="PRE_REA_ID" Height="150px" EmptyMessage="Select"
                                                        ResolvedRenderMode="Classic" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="Precert_OnClientKeyPressing">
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
                                                    <telerik:RadTextBox ID="rtbReasonCodeEdit" Text='<%#Eval("PRE_REASON_CODES.DESCRIPTION")%>'
                                                        ReadOnly="true" Width="100%" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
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
                                                        Text='<%# Eval("INELIGIBLE_CODES.INE_CODE")%>' EnableLoadOnDemand="true" TabIndex="77"
                                                        OnClientItemsRequesting="rcbDenialCode_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDenialCode_OnClientSelectedIndexChanged"
                                                        OnClientDropDownClosed="rcbDenialCode_OnClientDropDownClosed" AppendDataBoundItems="true"
                                                        DropDownWidth="330px" HighlightTemplatedItems="true" OnClientItemsRequested="Precert_OnClientItemsRequested"
                                                        AutoPostBack="false" MarkFirstMatch="true" DataTextField="INE_CODE" DataValueField="INE_ID"
                                                        Height="150px" EmptyMessage="Select" ResolvedRenderMode="Classic">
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
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        Text='<%#Eval("INELIGIBLE_CODES.INE_COMMENT")%>'>
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 5%" valign="top">
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 20%" valign="top">
                                                    <asp:Label ID="lblSymptomDate" runat="server" Width="100%" Text="Symptom Start Date"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadDatePicker ID="rdpSymptomDate" Width="100px" DateInput-DateFormat="MM-dd-yyyy"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                        DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" DateInput-TabIndex="78"
                                                        DbSelectedDate='<%# Bind("SYMPTOM_START_DATE") %>' runat="server">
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
                                                        MaxLength="240" TabIndex="79" Text='<%# Bind("RC_TEAM") %>' runat="server">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 20%" valign="top">
                                                    <asp:Label ID="lblHHCDays" Width="100%" runat="server" Text="HHC Days"></asp:Label>
                                                </td>
                                                <td style="width: 30%" valign="top">
                                                    <telerik:RadNumericTextBox NumberFormat-DecimalDigits="0" ID="rtbHHCDays" Width="100%"
                                                        EnabledStyle-HorizontalAlign="Right" TabIndex="80" runat="server" MaxLength="3"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("HHC_DAYS") %>'>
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
                                                        TabIndex="81" MaxLength="3" Width="100%" Text='<%# Bind("INITIAL_REQUESTED_DAYS") %>'
                                                        runat="server">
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
                                                        TabIndex="82" Width="100%" Text='<%# Bind("TOTAL_REQUESTED_DAYS") %>' runat="server">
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
                                                                    TabIndex="83" MaxLength="3" Width="100%" Text='<%# Bind("TOTAL_GRANTED_DAYS") %>'
                                                                    runat="server">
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
                                                        ID="rtbEstimatedCost" Text='<%# Bind("ESTIMATED_COST") %>' TabIndex="84" runat="server">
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
                                                        MaxLength="60" TabIndex="85" Text='<%# Bind("DISCHARGE_INFO") %>' runat="server">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </fieldset>
                                </td>
                            </tr>
                            <tr>
                                <td width="100%" style="height: 20px" align="center" colspan="2">
                                    <telerik:RadButton ID="imgSave" runat="server" Text="Update" CommandName="Update"
                                        TabIndex="86" ToolTip="Update" ValidationGroup="valPreCerts" OnClientClicking="imgSave_OnClientClick">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rtbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                        ToolTip="Cancel" TabIndex="87">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="imgDelete" runat="server" Text="Delete" CommandName="Delete"
                                        TabIndex="88" ToolTip="Delete" OnClientClicking="rbETDel_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </EditItemTemplate>
                </telerik:RadDataForm>
                <asp:SqlDataSource ID="sdsPrecertsNew" runat="server" ProviderName="System.Data.OracleClient">
                </asp:SqlDataSource>
            </td>
        </tr>
        <tr>
            <td style="width: 100%" valign="top">
                <table style="width: 100%">
                    <tr>
                        <td style="width: 53%" valign="top">
                            <telerik:RadGrid ID="rgDiagnosis" runat="server" AllowAutomaticDeletes="True" Font-Size="8pt"
                                Width="100%" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" AllowAutomaticInserts="True"
                                AllowAutomaticUpdates="True" DataSourceID="edsAccDiagnosis" GroupPanelPosition="Top"
                                ResolvedRenderMode="Classic" AllowSorting="True" AllowFilteringByColumn="false">
                                <ValidationSettings ValidationGroup="vgDiagnosis" />
                                <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" EnablePostBackOnRowClick="false">
                                    <ClientEvents OnGridCreated="rgDiagnosis_OnGridCreated" OnCommand="rgDiagnosis_OnCommand" />
                                    <Selecting AllowRowSelect="True" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PRE_DX_ID" DataSourceID="edsAccDiagnosis"
                                    ClientDataKeyNames="DX_ID,DIAGNOSIS_CODES.DX_CODE" CommandItemDisplay="Top" EditMode="InPlace"
                                    Width="100%" AllowMultiColumnSorting="True">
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
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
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
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                            UniqueName="DiagnosisEdit">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn DataField="DIAGNOSIS_CODES.ICD_TYPE" FilterControlAltText="Filter DIAGNOSIS_CODES.ICD_TYPE column"
                                            AutoPostBackOnFilter="true" HeaderText="Icd Type" DataType="System.String" FilterControlWidth="60%"
                                            SortExpression="DIAGNOSIS_CODES.ICD_TYPE" UniqueName="DIAGNOSIS_CODES.ICD_TYPE">
                                            <InsertItemTemplate>
                                                <telerik:RadComboBox ID="rcbIcdType" runat="server" OnClientSelectedIndexChanged="rcbIcdType_OnClientSelectedIndexChanged"
                                                    Width="98%" AutoPostBack="false" MarkFirstMatch="true" Filter="StartsWith" HighlightTemplatedItems="true"
                                                    TabIndex="100" OnClientDropDownClosed="rcbIcdType_OnClientDropDownClosed" OnClientDropDownOpening="rcbIcdType_OnClientDropDownOpening"
                                                    OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="ICD09" Value="ICD09" />
                                                        <telerik:RadComboBoxItem runat="server" Text="ICD10" Value="ICD10" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblrfvIcdType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvIcdType" runat="server" ControlToValidate="rcbIcdType"
                                                    Font-Size="Smaller" ErrorMessage="Please select Icd Type" ForeColor="Red" ValidationGroup="vgDiagnosis"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <asp:Label ID="lbIcdType" SkinID="NoBold" runat="server" Text='<%# Eval("DIAGNOSIS_CODES.ICD_TYPE") %>'></asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lbIcdType" SkinID="NoBold" runat="server" Text='<%# Eval("DIAGNOSIS_CODES.ICD_TYPE") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="25%" HorizontalAlign="Center" VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="25%" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="DIAGNOSIS_CODES.DX_CODE" FilterControlAltText="Filter DIAGNOSIS_CODES.DX_CODE column"
                                            AutoPostBackOnFilter="true" HeaderText="Code" FilterControlWidth="75%" SortExpression="DIAGNOSIS_CODES.DX_CODE"
                                            UniqueName="DIAGNOSIS_CODES.DX_CODE">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox Filter="StartsWith" ID="rcbDxCode" runat="server" EnableLoadOnDemand="true"
                                                    AutoPostBack="false" MarkFirstMatch="true" DropDownWidth="380px" HighlightTemplatedItems="true"
                                                    EmptyMessage="Select" AppendDataBoundItems="true" OnClientLoad="rcbDxCode_OnClientLoad"
                                                    OnClientItemsRequesting="rcbDxCode_OnClientItemRequesting" OnClientDropDownClosed="rcbDxCode_OnClientDropDownClosed"
                                                    OnClientItemsRequested="rcbDxCode_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbDxCode_OnClientSelectedIndexChanged"
                                                    TabIndex="101" Width="90%" MaxLength="10" ChangeTextOnKeyBoardNavigation="true"
                                                    OnClientKeyPressing="OnClientKeyPressing">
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
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lbldxcode" SkinID="NoBold" runat="server" Text='<%# Eval("DIAGNOSIS_CODES.DX_CODE") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Width="35%" HorizontalAlign="Center" VerticalAlign="Top" />
                                            <ItemStyle Width="35%" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="DIAGNOSIS_CODES.DESCRIPTION" FilterControlAltText="Filter DIAGNOSIS_CODES.DESCRIPTION column"
                                            HeaderText="Description" AutoPostBackOnFilter="true" SortExpression="DIAGNOSIS_CODES.DESCRIPTION"
                                            UniqueName="DIAGNOSIS_CODES.DESCRIPTION" AllowSorting="true" FilterControlWidth="75%"
                                            AllowFiltering="true">
                                            <EditItemTemplate>
                                                <asp:Label ID="lblEditDescription" MaxLength="255" runat="server" SkinID="NoBold"
                                                    Text='<%# Eval("DIAGNOSIS_CODES.DESCRIPTION") %>'></asp:Label>
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:Label ID="lblEditDescription" MaxLength="255" runat="server" SkinID="NoBold"></asp:Label>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblItemTermDesc" MaxLength="255" runat="server" Text='<%# Eval("DIAGNOSIS_CODES.DESCRIPTION") %>'
                                                    SkinID="NoBold"></asp:Label></ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" Width="65%" VerticalAlign="Top" Font-Bold="true"
                                                Wrap="true" />
                                            <ItemStyle HorizontalAlign="Left" Width="65%" VerticalAlign="Top" Wrap="true" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                            UniqueName="DiagnosisDeleteColumn" ConfirmTextFields="DIAGNOSIS_CODES.DX_CODE"
                                            ConfirmTextFormatString="Are you sure you want to delete this Diagnosis Code - {0} ?">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Left"></HeaderStyle>
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left"></ItemStyle>
                            </telerik:RadGrid>
                        </td>
                        <td style="width: 47%" valign="top">
                            <telerik:RadGrid ID="rgProcedure" runat="server" AllowAutomaticDeletes="True" Font-Size="8pt"
                                Width="100%" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" AllowAutomaticInserts="True"
                                AllowAutomaticUpdates="True" AllowSorting="True" AllowFilteringByColumn="false"
                                DataSourceID="edsProcedureCodes" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                <ValidationSettings ValidationGroup="vgProcedureCodes" />
                                <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" EnablePostBackOnRowClick="false">
                                    <ClientEvents OnCommand="rgProcedure_OnCommand" OnGridCreated="rgProcedure_OnGridCreated" />
                                    <Selecting AllowRowSelect="True" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" EditMode="InPlace"
                                    AllowMultiColumnSorting="True" DataKeyNames="PRE_PRC_ID" DataSourceID="edsProcedureCodes"
                                    ClientDataKeyNames="PROCEDURE_CODES.PRC_CODE,PRC_ID">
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
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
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
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                            UniqueName="ProcedureEdit">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn DataField="PROCEDURE_CODES.PRC_CODE" FilterControlAltText="Filter PROCEDURE_CODES.PRC_CODE column"
                                            HeaderText="Code" SortExpression="PROCEDURE_CODES.PRC_CODE" UniqueName="PROCEDURE_CODES.PRC_CODE"
                                            AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbPrcCode" Filter="StartsWith" runat="server" Width="80%"
                                                    TabIndex="106" AppendDataBoundItems="true" OnClientSelectedIndexChanged="rcbPrcCode_OnClientSelectedIndexChanged"
                                                    OnClientItemsRequesting="rcbPrcCode_OnClientItemRequesting" EmptyMessage="Select"
                                                    OnClientDropDownClosed="rcbPrcCode_OnClientDropDownClosed" HighlightTemplatedItems="true"
                                                    EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientLoad="rcbPrcCode_OnClientLoad"
                                                    DataTextField="PRC_CODE" DropDownWidth="380px" ChangeTextOnKeyBoardNavigation="false">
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
                                                <asp:Label ID="lblrPrcCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:CustomValidator ID="cvProcedure" runat="server" ControlToValidate="rcbPrcCode"
                                                    Font-Names="Verdana" Font-Bold="false" ValidationGroup="vgProcedureCodes" Display="Dynamic"
                                                    ValidateEmptyText="true" ErrorMessage="Please select Code" Font-Size="8pt" ForeColor="Red"
                                                    ClientValidationFunction="cvProcedure_ClientValidationFunction"></asp:CustomValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblITPrcCode" runat="server" Text='<%# Eval("PROCEDURE_CODES.PRC_CODE") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Width="32%" Wrap="false" HorizontalAlign="Center" />
                                            <ItemStyle Width="32%" Wrap="false" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="PROCEDURE_CODES.DESCRIPTION" FilterControlAltText="Filter PROCEDURE_CODES.DESCRIPTION column"
                                            HeaderText="Description" SortExpression="PROCEDURE_CODES.DESCRIPTION" UniqueName="PROCEDURE_CODES.DESCRIPTION"
                                            AutoPostBackOnFilter="true" FilterControlWidth="85%">
                                            <InsertItemTemplate>
                                                <asp:Label ID="lblProcedureDesc" SkinID="NoBold" runat="server" TabIndex="2" MaxLength="255"
                                                    Width="100%">
                                                </asp:Label>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <asp:Label ID="lblProcedureDesc" SkinID="NoBold" runat="server" MaxLength="255" Width="100%"
                                                    Text='<%# Eval("PROCEDURE_CODES.DESCRIPTION") %>'>
                                                </asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblPrcHcCDesc" runat="server" Text='<%# Eval("PROCEDURE_CODES.DESCRIPTION") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" Width="70%" VerticalAlign="Top" Wrap="true"
                                                Font-Bold="true" />
                                            <ItemStyle HorizontalAlign="Left" Width="70%" VerticalAlign="Top" Wrap="true" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                            UniqueName="DiagnosisDeleteColumn" ConfirmTextFields="PROCEDURE_CODES.PRC_CODE"
                                            ConfirmTextFormatString="Are you sure want to delete the Procedure Code - {0} ?">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                        <asp:EntityDataSource ID="edsAccDiagnosis" runat="server" ConnectionString="name=ClaimPrecertEntities"
                            DefaultContainerName="ClaimPrecertEntities" EnableDelete="True" EnableFlattening="False"
                            EnableInsert="True" EnableUpdate="True" EntitySetName="PRE_CERT_DIAGNOSIS" Include="DIAGNOSIS_CODES">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="hfDxID" Name="DX_ID" DbType="Int32" PropertyName="Value" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:ControlParameter ControlID="hfDxID" Name="DX_ID" DbType="Int32" PropertyName="Value" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                        <asp:EntityDataSource ID="edsProcedureCodes" runat="server" ConnectionString="name=ClaimPrecertEntities"
                            DefaultContainerName="ClaimPrecertEntities" EnableDelete="True" EnableFlattening="False"
                            EnableInsert="True" EnableUpdate="True" EntitySetName="PRE_CERT_PROC_CODES" Include="PROCEDURE_CODES">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="hfPrcID" Name="PRC_ID" DbType="Int32" PropertyName="Value" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:ControlParameter ControlID="hfPrcID" Name="PRC_ID" DbType="Int32" PropertyName="Value" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    <asp:EntityDataSource ID="edsPreCerts" runat="server" ConnectionString="name=ClaimPrecertEntities"
        DefaultContainerName="ClaimPrecertEntities" EnableDelete="True" EnableFlattening="False"
        EnableInsert="True" EnableUpdate="True" EntitySetName="PRE_CERTS" Include="PARTIES,PARTIES1,PARTIES2,PARTIES3,PARTIES4,PRE_REASON_CODES,INELIGIBLE_CODES,PRE_CERT_CONTACT_TYPES,BENEFIT_CODES,PRE_ADMISSION_TYPES,PRE_ACUTE_CODES,REVENUE_CODES">
        <InsertParameters>
            <asp:Parameter Name="NO_AUTH_FLAG" DbType="String" />
            <asp:Parameter Name="LATE_AUTH_FLAG" DbType="String" />
            <asp:Parameter Name="SAME_DAY_ADMISSION_FLAG" DbType="String" />
            <asp:Parameter Name="SSO_REQUIRED_FLAG" DbType="String" />
            <asp:ControlParameter ControlID="hfHospitalPtyID" Name="FACILITY_PTY_ID" DbType="Int32"
                PropertyName="Value" />
            <asp:ControlParameter ControlID="hfProviderPtyID" Name="PROVIDER_PTY_ID" DbType="Int32"
                PropertyName="Value" />
            <asp:ControlParameter ControlID="hfRefPhysicianPtyID" Name="REF_PROVIDER_PTY_ID"
                DbType="Int32" PropertyName="Value" />
            <asp:ControlParameter ControlID="hfSSOProviderPtyID" Name="SSO_PROVIDER_PTY_ID" DbType="Int32"
                PropertyName="Value" />
            <asp:ControlParameter ControlID="hfPreReaID" Name="PRE_REA_ID" DbType="Int32" PropertyName="Value" />
            <asp:ControlParameter ControlID="hfPatientPtyID" Name="PATIENT_PTY_ID" DbType="Int32"
                PropertyName="Value" />
            <asp:ControlParameter ControlID="hfIneID" Name="INE_ID" DbType="Int32" PropertyName="Value" />
            <asp:ControlParameter ControlID="hfPreConTypID" Name="PRE_CON_TYP_ID" DbType="Int32"
                PropertyName="Value" />
            <asp:ControlParameter ControlID="hfPreAdmID" Name="PRE_ADM_ID" DbType="Int32" PropertyName="Value" />
            <asp:ControlParameter ControlID="hfPreAcuID" Name="PRE_ACU_ID" DbType="Int32" PropertyName="Value" />
            <asp:ControlParameter ControlID="hfIRevID" Name="REV_COD_ID" DbType="Int32" PropertyName="Value" />
            <asp:ControlParameter ControlID="hfBenID" Name="BEN_ID" DbType="Int32" PropertyName="Value" />
        </InsertParameters>
        <UpdateParameters>
            <asp:Parameter Name="NO_AUTH_FLAG" DbType="String" />
            <asp:Parameter Name="LATE_AUTH_FLAG" DbType="String" />
            <asp:Parameter Name="SAME_DAY_ADMISSION_FLAG" DbType="String" />
            <asp:Parameter Name="SSO_REQUIRED_FLAG" DbType="String" />
            <asp:ControlParameter ControlID="hfHospitalPtyID" Name="FACILITY_PTY_ID" DbType="Int32"
                PropertyName="Value" />
            <asp:ControlParameter ControlID="hfProviderPtyID" Name="PROVIDER_PTY_ID" DbType="Int32"
                PropertyName="Value" />
            <asp:ControlParameter ControlID="hfRefPhysicianPtyID" Name="REF_PROVIDER_PTY_ID"
                DbType="Int32" PropertyName="Value" />
            <asp:ControlParameter ControlID="hfSSOProviderPtyID" Name="SSO_PROVIDER_PTY_ID" DbType="Int32"
                PropertyName="Value" />
            <asp:ControlParameter ControlID="hfPreReaID" Name="PRE_REA_ID" DbType="Int32" PropertyName="Value" />
            <asp:ControlParameter ControlID="hfIneID" Name="INE_ID" DbType="Int32" PropertyName="Value" />
            <asp:ControlParameter ControlID="hfPreConTypID" Name="PRE_CON_TYP_ID" DbType="Int32"
                PropertyName="Value" />
            <asp:ControlParameter ControlID="hfPreAdmID" Name="PRE_ADM_ID" DbType="Int32" PropertyName="Value" />
            <asp:ControlParameter ControlID="hfPreAcuID" Name="PRE_ACU_ID" DbType="Int32" PropertyName="Value" />
            <asp:ControlParameter ControlID="hfIRevID" Name="REV_COD_ID" DbType="Int32" PropertyName="Value" />
            <asp:ControlParameter ControlID="hfBenID" Name="BEN_ID" DbType="Int32" PropertyName="Value" />
        </UpdateParameters>
    </asp:EntityDataSource>
    <telerik:RadWindow runat="server" ID="rwSSN" Title="" VisibleStatusbar="false" AutoSize="true"
        Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close, Resize"
        KeepInScreenBounds="true">
        <ContentTemplate>
            <table>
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
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td align="center">
                                    <telerik:RadButton ID="rbFind" runat="server" AutoPostBack="false" Text="Find" TabIndex="2"
                                        ToolTip="Find" OnClientClicked="rbFind_OnClientClicked">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgSSN" runat="server" Width="750px" AllowSorting="true">
                                        <ClientSettings Selecting-AllowRowSelect="true">
                                            <ClientEvents OnGridCreated="rgSSN_OnGridCreated" OnCommand="rgSSN_OnCommand" OnRowSelected="rgSSN_OnRowSelected" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="pty_id,fid_ssn,pty_name"
                                            AllowMultiColumnSorting="true">
                                            <Columns>
                                                <telerik:GridClientSelectColumn>
                                                    <HeaderStyle HorizontalAlign="center" Width="30px" />
                                                    <ItemStyle HorizontalAlign="Center" Width="30px" />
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
    </form>
</body>
</html>
