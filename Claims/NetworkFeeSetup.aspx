<%@ Page Language="VB" AutoEventWireup="false" CodeFile="NetworkFeeSetup.aspx.vb"
    Inherits="Claims_NetworkFeeSetup" %>

<%@ Register Src="~/Tools/ucPlanProviderNetwork.ascx" TagName="ucPlanProviderNetwork"
    TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucInsuredParty.ascx" TagName="ucInsuredParty" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucProviderParty.ascx" TagName="ucProviderParty" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .SmallCheckbox input
        {
            width: 20px;
            height: 11px;
        }
    </style>
</head>
<body>
    <form id="fmNetwork" runat="server">
    <telerik:RadScriptManager ID="rsmNetworkFeeSetup" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpNetworkFeeSetup" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramNetworkFeeSetup" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblNetworkFeeSetup">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblNetworkFeeSetup" LoadingPanelID="ralpNetworkFeeSetup" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbNetworkFeeSetup" runat="server">
        <script type="text/javascript">
            var alertFlag = '';
            var NetworkFeeXML = "", RadWindFlag = 'N';
            var IsInsert = false;
            var populateAllRec = "N";
            var focusFlag = "N";
            var currEditRow;

            function pageLoad() {
                if ($telerik.findElement($find("<%= rgNetworkFeeSetup.ClientID %>").get_element(), "lnkNetworkShowFilter").innerHTML == "Hide Filter") {
                    document.getElementById("<%= cbActive.ClientID %>").checked = true;
                    $telerik.findElement($find("<%= rgNetworkFeeSetup.ClientID %>").get_element(), "lnkNetworkShowFilter").click();
                }
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function imgHotKeys_OnMouseOver(sender, args) {
                var grid = sender.id.split("_")[0];
                var radToolTip = $find("<%= ucHotKeys.ClientID %>" + "_rtHotKey");
                radToolTip.show();
                $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                if (grid == "rgNetworkFeeSetup") {
                    ShowHideHotKeys('N', 'Y', 'Y', 'N', 'N', 'N', 'N');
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

            function rgNetworkFeeSetup_OnGridCreated(sender, args) {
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
                browserWinHeight = (browserWinHeight - 150);

                var scrollArea = sender.GridDataDiv;
                var decHeight = browserWinHeight * 0.92;

                if (decHeight < 50)
                    decHeight = 50;

                if (scrollArea != null) {
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (decHeight > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decHeight + "px";
                    }
                }
            }

            function rgNetworkFeeSetup_OnCommand(sender, args) {
                args.set_cancel(true);
                var rgNetworkFeeSetup = $find("<%= rgNetworkFeeSetup.ClientID %>");
                var filterRow = $telerik.$(rgNetworkFeeSetup.get_element()).find(".rgFilterRow");
                var Eff_Date = $telerik.findElement(filterRow[0], "Eff_Date");
                var Term_Date = $telerik.findElement(filterRow[0], "Term_Date");
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    if (($find("rgNetworkFeeSetup").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgNetworkFeeSetup.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView())) == true) {
                        alert("Please save or cancel Changes.");
                        args.set_cancel(true);
                    }
                    else {
                        if (Eff_Date.value.indexOf("%") < 0 && Eff_Date.value.indexOf("-") < 0) {
                            if (Eff_Date.value.length >= 6) {
                                Eff_Date.value = received_date.value.substring(0, 2) + "-" + Eff_Date.value.substring(2, 4) + "-" + Eff_Date.value.substring(4);
                            }
                        }
                        if (Term_Date.value.indexOf("%") < 0 && Term_Date.value.indexOf("-") < 0) {
                            if (Term_Date.value.length >= 6) {
                                Term_Date.value = Term_Date.value.substring(0, 2) + "-" + Term_Date.value.substring(2, 4) + "-" + Term_Date.value.substring(4);
                            }
                        }
                        $find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView().clearSelectedItems();
                        BindNetworkFeeSetup();
                    }
                }
            }

            function NetworkSetup_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function NetworkSetup_OnClientItemsRequested(sender, args) {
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

            function rgNetworkFeeSetup_OnRowDataBound(sender, args) {
                var cbIpaFlag = args.get_item().findElement("cbIpaFlag");
                var cbCreateClmFlag = args.get_item().findElement("cbCreateClmFlag");
                var cbRtrFlag = args.get_item().findElement("cbRtrFlag");
                var cbIncdep = args.get_item().findElement("cbIncdep");
                var lblEmailPDF = args.get_item().findElement("lblEmailPDF");
                var lblEmailXLS = args.get_item().findElement("lblEmailXLS");
               
                if (cbIpaFlag != null) {
                    if (args.get_dataItem()["IPA_Flag"] == "Y") {
                        cbIpaFlag.checked = true;
                    }
                    else {
                        cbIpaFlag.checked = false;
                    }
                }

                if (cbCreateClmFlag != null) {
                    if (args.get_dataItem()["Claim_Flag"] == "Y") {
                        cbCreateClmFlag.checked = true;
                    }
                    else {
                        cbCreateClmFlag.checked = false;
                    }
                }

                if (cbRtrFlag != null) {
                    if (args.get_dataItem()["Retro_Enr"] == "Y") {
                        cbRtrFlag.checked = true;
                    }
                    else {
                        cbRtrFlag.checked = false;
                    }
                }

                if (cbIncdep != null) {
                    if (args.get_dataItem()["HeadCount_Incl_dep"] == "Y") {
                        cbIncdep.checked = true;
                    }
                    else {
                        cbIncdep.checked = false;
                    }
                }


                if (args.get_dataItem()["Email_PDF"] != null)
                    lblEmailPDF.innerText = args.get_dataItem()["Email_PDF"];
                else
                    lblEmailPDF.innerText = "";

                if (args.get_dataItem()["Email_Xls"] != null)
                    lblEmailXLS.innerText = args.get_dataItem()["Email_Xls"];
                else
                    lblEmailXLS.innerText = "";

                if (args.get_item().findElement("DeleteCommand") != null) {
                    args.get_item().findElement("DeleteCommand").setAttribute("rate_id", args.get_dataItem()["rate_id"]);
                    args.get_item().findElement("DeleteCommand").setAttribute("Group_num", args.get_dataItem()["Group_num"]);
                    args.get_item().findElement("DeleteCommand").setAttribute("onclick", "javascript:return DeleteNetworkFee(this);");
                }

             }

            function rgNetworkFeeSetup_OnBatchEditOpened(sender, args) {
                if (args.get_row().id.split("__")[1] <= -1) {
                    IsInsert = true;
                    if (args.get_columnUniqueName() == "Fee_Rate") {
                        var rntbFeeRate = $telerik.findControl(document, "rntbFeeRate");
                        if (rntbFeeRate.get_value() == "") {
                            rntbFeeRate.set_value("0.00");
                        }
                    }

                    if (args.get_columnUniqueName() == "Payment_Month") {
                        var rcbPaymentMonth = $telerik.findControl(args.get_cell(), "rcbPaymentMonth");
                        if (rcbPaymentMonth.get_text() == "") {
                            rcbPaymentMonth.findItemByValue("CURRENT").select();
                        }
                    }
                }

                if (focusFlag == "Y") {
                    if (args.get_columnUniqueName() == "clm_route_examiner_usr_id") {
                        if ($telerik.findControl(args.get_row(), "rtbclmrouid").get_value() == "") {
                            setTimeout(function () {
                                $telerik.findControl(args.get_row(), "rcbOrgUsers").get_inputDomElement().focus();
                            }, 450);
                            focusFlag == "N";
                            return false;
                        }
                        else if ($telerik.findControl(args.get_row(), "rtbclmrouid").get_value() == "null") {
                            setTimeout(function () {
                                $telerik.findControl(args.get_row(), "rcbOrgUsers").get_inputDomElement().focus();
                            }, 450);
                            focusFlag == "N";
                            return false;
                        }
                    }
                }

                if (args.get_columnUniqueName() == "HeadCount_Incl_dep" || args.get_columnUniqueName() == "IPA_Flag" || args.get_columnUniqueName() == "Retro_Enr" || args.get_columnUniqueName() == "Claim_Flag") {
                    if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                        var element = document.createElement("input");
                        element.setAttribute("type", "checkbox");
                        element.setAttribute("disabled", "true");
                        element.style.textAlign = "center";
                        args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                        args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                    }
                }

                if (populateAllRec == "Y") {                    //F4 option
                    var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                    var masterTableView = sender.get_masterTableView();
                    if (args.get_columnUniqueName() == "Group_num") {
                        var Group_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "Group_num").children[0].innerText.trim();
                        var grp_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "grp_id").children[0].innerText.trim();
                        $telerik.findControl(args.get_cell(), "rcbGroup").set_text(Group_num);
                        $telerik.findControl(args.get_cell(), "rcbGroup").set_value(grp_id);
                    }

                    if (args.get_columnUniqueName() == "grp_id") {
                        var grp_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "grp_id").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbgrpid").set_value(grp_id);
                    }

                    if (args.get_columnUniqueName() == "Funding_Type") {
                        var Funding_Type = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "Funding_Type").children[0].innerText.trim();
                        $telerik.findElement(args.get_cell(), "lblplnfndtyp").innerHTML = Funding_Type;
                    }

                    if (args.get_columnUniqueName() == "pln_fnd_id") {
                        var pln_fnd_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "pln_fnd_id").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbplfndid").set_value(pln_fnd_id);
                    }

                    if (args.get_columnUniqueName() == "Pty_Num") {
                        var Pty_Num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "Pty_Num").children[0].innerText.trim();
                        $telerik.findElement(args.get_cell(), "lblEditPtynum").innerHTML = Pty_Num;
                    }

                    if (args.get_columnUniqueName() == "network_pty_id") {
                        network_pty_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "network_pty_id").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbnetid").set_value(network_pty_id);
                    }

                    if (args.get_columnUniqueName() == "Eff_Date") {
                        var Eff_Date = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "Eff_Date").children[0].innerText.trim();
                        if (Eff_Date != "") {
                            $telerik.findControl(args.get_cell(), "rdpEffectiveDate").set_selectedDate(new Date(Eff_Date.trim()));
                        }
                    }

                    if (args.get_columnUniqueName() == "Term_Date") {
                        var Term_Date = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "Term_Date").children[0].innerText.trim();
                        if (Term_Date != "") {
                            $telerik.findControl(args.get_cell(), "Term_Date_rdpTerminationDate_dateInput").set_selectedDate(new Date(Term_Date.trim()));
                        }
                        else
                            $telerik.findControl(args.get_cell(), "Term_Date_rdpTerminationDate_dateInput").set_selectedDate(null);
                    }

                    if (args.get_columnUniqueName() == "fid_ssn") {
                        var fid_ssn = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fid_ssn").children[0].innerText.trim();  //Insert
                        var Prov_Id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "Prov_Id").children[0].innerText.trim();
                        $telerik.findControl(args.get_cell(), "rcbInsProviderssn").set_text(fid_ssn);
                        $telerik.findControl(args.get_cell(), "rcbInsProviderssn").set_value(Prov_Id);
                    }

                    if (args.get_columnUniqueName() == "member_id") {
                        var member_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "member_id").children[0].innerText.trim();
                        $telerik.findControl(args.get_cell(), "rtbMemberId").set_value(member_id);
                    }
                   
                    if (args.get_columnUniqueName() == "Prov_Id") {
                        var Prov_Id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "Prov_Id").children[0].innerText.trim();
                        $telerik.findControl(args.get_cell(), "rtbInsProviderid").set_value(Prov_Id);
                    }

                    if (args.get_columnUniqueName() == "Insured_party") {
                        var Insured_party = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "Insured_party").children[0].innerText.trim();
                        var insured_pty_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "insured_pty_id").children[0].innerText.trim();
                        $telerik.findControl(args.get_cell(), "rcbInsuredPersonssn").set_text(Insured_party);
                        $telerik.findControl(args.get_cell(), "rcbInsuredPersonssn").set_value(insured_pty_id);
                    }

                   
                    if (args.get_columnUniqueName() == "insured_pty_id") {
                        var insured_pty_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "insured_pty_id").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbinsurd").set_value(insured_pty_id);
                    }

                    if (args.get_columnUniqueName() == "Payment_Month") {
                        var Payment_Month = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "Payment_Month").children[0].innerText.trim();  //Insert
                        $telerik.findControl(args.get_cell(), "rcbPaymentMonth").set_text(Payment_Month);
                    }

                    if (args.get_columnUniqueName() == "Fee_Rate") {
                        var Fee_Rate = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "Fee_Rate").children[0].innerText.trim();  //Insert
                        $telerik.findControl(args.get_cell(), "rntbFeeRate").set_value(Fee_Rate.trim());
                    }

                    if (args.get_columnUniqueName() == "Run_Day") {
                        var Run_Day = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "Run_Day").children[0].innerText.trim();  //Insert
                        $telerik.findControl(args.get_cell(), "rntbPayRun").set_value(Run_Day.trim());
                    }

                    if (args.get_columnUniqueName() == "Email_PDF") {
                        var Email_PDF = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "Email_PDF").children[0].innerText.trim();  //Insert
                        $telerik.findControl(args.get_cell(), "rtbEmailPDF").set_value(Email_PDF.trim());
                    }

                    if (args.get_columnUniqueName() == "Email_Xls") {
                        var Email_Xls = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "Email_Xls").children[0].innerText.trim();  //Insert
                        $telerik.findControl(args.get_cell(), "rtbEmailXLS").set_value(Email_Xls.trim());
                    }

                    if (args.get_columnUniqueName() == "UserName") {
                        var UserName = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "UserName").children[0].innerText.trim();  //Insert
                        var clm_route_examiner_usr_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "clm_route_examiner_usr_id").children[0].innerText.trim();
                        if (clm_route_examiner_usr_id != "") {
                            $telerik.findControl(args.get_cell(), "rcbOrgUsers").set_text(UserName);
                            $telerik.findControl(args.get_cell(), "rcbOrgUsers").set_value(clm_route_examiner_usr_id);
                        }
                        else {
                            $telerik.findControl(args.get_cell(), "rcbOrgUsers").set_text("");
                            $telerik.findControl(args.get_cell(), "rcbOrgUsers").set_value("");
                        }
                    }

                    if (args.get_columnUniqueName() == "clm_route_examiner_usr_id") {
                        var clm_route_examiner_usr_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "clm_route_examiner_usr_id").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbclmrouid").set_value(clm_route_examiner_usr_id);
                    }

                    if (args.get_columnUniqueName() == "GrpName") {
                        var GrpName = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "GrpName").children[0].innerText.trim();
                        $telerik.findElement(args.get_cell(), "lblGrpName").innerHTML = GrpName;
                    }
                    rgNetworkFeeSetup_OnGridCreated("<%= rgNetworkFeeSetup.ClientID %>", '');
                }

            }

            function rgNetworkFeeSetup_OnBatchEditCellValueChanged(sender, args) {
                if (args.get_row().id.toString().indexOf("-") == -1) {
                    if (RadWindFlag == "N") {
                        if (args.get_columnUniqueName() == "grp_id" || args.get_columnUniqueName() == "pln_fnd_id" || args.get_columnUniqueName() == "network_pty_id" || args.get_columnUniqueName() == "IPA_Flag" || args.get_columnUniqueName() == "Eff_Date" || args.get_columnUniqueName() == "Term_Date" || args.get_columnUniqueName() == "Prov_Id" || args.get_columnUniqueName() == "Claim_Flag" || args.get_columnUniqueName() == "Retro_Enr" || args.get_columnUniqueName() == "insured_pty_id" || args.get_columnUniqueName() == "HeadCount_Incl_dep" || args.get_columnUniqueName() == "Payment_Month" || args.get_columnUniqueName() == "Fee_Rate" || args.get_columnUniqueName() == "Run_Day" || args.get_columnUniqueName() == "Email_PDF" || args.get_columnUniqueName() == "Email_Xls" || args.get_columnUniqueName() == "clm_route_examiner_usr_id" || args.get_columnUniqueName() == "self_funded_over_pay") {
                            var dataItem = args.get_row().control;
                            var rate_id = dataItem.getDataKeyValue("rate_id");
                            var OldGroup_num = dataItem.getDataKeyValue("grp_id");
                            var Oldpln_fnd_id = dataItem.getDataKeyValue("pln_fnd_id");
                            var OldIPA_Flag = dataItem.getDataKeyValue("IPA_Flag");
                            var OldPty_Num = dataItem.getDataKeyValue("network_pty_id");
                            var OldProv_Id = dataItem.getDataKeyValue("Prov_Id");
                            var OldClaim_Flag = dataItem.getDataKeyValue("Claim_Flag");
                            var OldRetro_Enr = dataItem.getDataKeyValue("Retro_Enr");
                            var OldInsured_party = dataItem.getDataKeyValue("insured_pty_id");
                            var OldHeadCount_Incl_dep = dataItem.getDataKeyValue("HeadCount_Incl_dep");
                            var OldPayment_Month = dataItem.getDataKeyValue("Payment_Month");
                            var OldFee_Rate = dataItem.getDataKeyValue("Fee_Rate");
                            var OldRun_Day = dataItem.getDataKeyValue("Run_Day");
                            var OldEmail_PDF = dataItem.getDataKeyValue("Email_PDF");
                            var OldEmail_Xls = dataItem.getDataKeyValue("Email_Xls");
                            var OldUserName;
                            if (dataItem.getDataKeyValue("clm_route_examiner_usr_id") != null) {
                                OldUserName = dataItem.getDataKeyValue("clm_route_examiner_usr_id");
                            }
                            else {
                                OldUserName = "";
                            }
                            var Oldself_funded_over_pay = dataItem.getDataKeyValue("self_funded_over_pay");
                            var OldEff_Date;
                            if (dataItem.getDataKeyValue("Eff_Date") != null) {
                                OldEff_Date = new Date(dataItem.getDataKeyValue("Eff_Date")).format("MM-dd-yyyy");
                            }
                            else {
                                OldEff_Date = "";
                            }
                            var OldTerm_Date;
                            if (dataItem.getDataKeyValue("Term_Date") != null) {
                                OldTerm_Date = new Date(dataItem.getDataKeyValue("Term_Date")).format("MM-dd-yyyy");
                            }
                            else {
                                OldTerm_Date = "";
                            }

                            //Group_num
                            if (args.get_columnUniqueName() == "grp_id") {
                                var NewGroup_num = args.get_editorValue();
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));
                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                var Newself_funded_over_pay;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //pln_fnd_id
                            if (args.get_columnUniqueName() == "pln_fnd_id") {
                                var Newpln_fnd_id = args.get_editorValue();
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));
                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //Pty_Num
                            if (args.get_columnUniqueName() == "network_pty_id") {
                                var NewPty_Num = args.get_editorValue();
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));
                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //IPA_Flag
                            if (args.get_columnUniqueName() == "IPA_Flag") {
                                var NewIPA_Flag;
                                if (args.get_editorValue() == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));
                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //Prov_Id
                            if (args.get_columnUniqueName() == "Prov_Id") {
                                var NewProv_Id = args.get_editorValue();
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //Claim_Flag
                            if (args.get_columnUniqueName() == "Claim_Flag") {
                                var NewClaim_Flag;
                                if (args.get_editorValue() == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //Retro_Enr
                            if (args.get_columnUniqueName() == "Retro_Enr") {
                                var NewRetro_Enr;
                                if (args.get_editorValue() == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));
                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //insured_pty_id
                            if (args.get_columnUniqueName() == "insured_pty_id") {
                                var Newinsured_pty_id = args.get_editorValue();
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));
                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //Headcount_Incl_Dep
                            if (args.get_columnUniqueName() == "HeadCount_Incl_dep") {
                                var NewHeadCount_Incl_dep;
                                if (args.get_editorValue() == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));
                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //Payment_Month
                            if (args.get_columnUniqueName() == "Payment_Month") {
                                var NewPayment_Month;
                                if (args.get_editorValue() == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));

                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //Fee_Rate
                            if (args.get_columnUniqueName() == "Fee_Rate") {
                                var NewFee_Rate = args.get_editorValue();
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));
                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //Run_Day
                            if (args.get_columnUniqueName() == "Run_Day") {
                                var NewRun_Day = args.get_editorValue();
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));
                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //Email_PDF
                            if (args.get_columnUniqueName() == "Email_PDF") {
                                var NewEmail_PDF = args.get_editorValue();
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));
                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //Email_Xls
                            if (args.get_columnUniqueName() == "Email_Xls") {
                                var NewEmail_Xls = args.get_editorValue();
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));
                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //clm_route_examiner_usr_id
                            if (args.get_columnUniqueName() == "clm_route_examiner_usr_id") {
                                var Newclm_route_examiner_usr_id = args.get_editorValue();
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));
                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //self_funded_over_pay
                            if (args.get_columnUniqueName() == "self_funded_over_pay") {
                                var Newself_funded_over_pay;
                                if (args.get_editorValue() == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));
                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //Eff_Date
                            if (args.get_columnUniqueName() == "Eff_Date") {
                                var NewEff_Date = args.get_editorValue();
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));
                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                                var NewTerm_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Term_Date"));
                            }

                            //Term_Date
                            if (args.get_columnUniqueName() == "Term_Date") {
                                var NewTerm_Date = args.get_editorValue();
                                var NewGroup_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                var Newpln_fnd_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_fnd_id"));
                                var NewPty_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "network_pty_id"));
                                var NewIPA_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "IPA_Flag")) == true)
                                    NewIPA_Flag = "Y";
                                else
                                    NewIPA_Flag = "N";
                                var NewProv_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Prov_Id"));
                                var NewClaim_Flag;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Claim_Flag")) == true)
                                    NewClaim_Flag = "Y";
                                else
                                    NewClaim_Flag = "N";
                                var NewRetro_Enr;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Retro_Enr")) == true)
                                    NewRetro_Enr = "Y";
                                else
                                    NewRetro_Enr = "N";
                                var Newinsured_pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "insured_pty_id"));
                                var NewHeadCount_Incl_dep;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "HeadCount_Incl_dep")) == true)
                                    NewHeadCount_Incl_dep = "Y";
                                else
                                    NewHeadCount_Incl_dep = "N";
                                var NewPayment_Month;
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Payment_Month")) == "CURRENT")
                                    NewPayment_Month = 'C';
                                else
                                    NewPayment_Month = 'L';
                                var NewFee_Rate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Fee_Rate"));
                                var NewRun_Day = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Run_Day"));
                                var NewEmail_PDF = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_PDF"));
                                var NewEmail_Xls = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Email_Xls"));
                                var Newclm_route_examiner_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "clm_route_examiner_usr_id"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "self_funded_over_pay")) == true)
                                    Newself_funded_over_pay = "Y";
                                else
                                    Newself_funded_over_pay = "N";
                                var NewEff_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Eff_Date"));
                            }

                            var rlNetworkFee = $find("<%= rlNetworkFee.ClientID %>");
                            var matchItem = rlNetworkFee.findItemByValue(rate_id);
                            if (Newclm_route_examiner_usr_id != "null") {
                                Newclm_route_examiner_usr_id = Newclm_route_examiner_usr_id;
                            }
                            else {
                                Newclm_route_examiner_usr_id = "";
                            }
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(NewGroup_num + "|" + Newpln_fnd_id + "|" + NewIPA_Flag + "|" + NewPty_Num + "|" + NewProv_Id + "|" + NewClaim_Flag + "|" + NewRetro_Enr + "|" + Newinsured_pty_id + "|" + NewHeadCount_Incl_dep + "|" + NewPayment_Month + "|" + NewFee_Rate + "|" + NewRun_Day + "|" + NewEmail_PDF + "|" + NewEmail_Xls + "|" + Newclm_route_examiner_usr_id + "|" + Newself_funded_over_pay + "|" + NewEff_Date + "|" + NewTerm_Date);
                                item.set_value(rate_id);
                                rlNetworkFee.trackChanges();
                                rlNetworkFee.get_items().add(item);
                                rlNetworkFee.commitChanges();
                            }
                            else {
                                if (NewGroup_num != OldGroup_num || Newpln_fnd_id != Oldpln_fnd_id || NewIPA_Flag != OldIPA_Flag || NewPty_Num != OldPty_Num || NewProv_Id != OldProv_Id || NewClaim_Flag != OldClaim_Flag || NewRetro_Enr != OldRetro_Enr || Newinsured_pty_id != OldInsured_party || NewHeadCount_Incl_dep != OldHeadCount_Incl_dep || NewPayment_Month != OldPayment_Month || NewFee_Rate != OldFee_Rate || NewRun_Day != OldRun_Day || NewEmail_PDF != OldEmail_PDF || NewEmail_Xls != OldEmail_Xls || Newclm_route_examiner_usr_id != OldUserName || Newself_funded_over_pay != Oldself_funded_over_pay || NewEff_Date != OldEff_Date || NewTerm_Date != OldTerm_Date) {
                                    matchItem.set_text(NewGroup_num + "|" + Newpln_fnd_id + "|" + NewIPA_Flag + "|" + NewPty_Num + "|" + NewProv_Id + "|" + NewClaim_Flag + "|" + NewRetro_Enr + "|" + Newinsured_pty_id + "|" + NewHeadCount_Incl_dep + "|" + NewPayment_Month + "|" + NewFee_Rate + "|" + NewRun_Day + "|" + NewEmail_PDF + "|" + NewEmail_Xls + "|" + Newclm_route_examiner_usr_id + "|" + Newself_funded_over_pay + "|" + NewEff_Date + "|" + NewTerm_Date);
                                }
                                else {
                                    rlNetworkFee.trackChanges();
                                    rlNetworkFee.get_items().remove(matchItem);
                                    rlNetworkFee.commitChanges();
                                }
                            }
                        }
                    }
                }
            }

            function rgNetworkFeeSetup_OnBatchEditOpening(sender, args) {
                if (args.get_row().id.split("__")[1] >= 0) {                 // Update
                    IsInsert = false;
                    if (args.get_columnUniqueName() == "Group_num") {
                        var rcbGroup = $telerik.findControl(document, "rcbGroup");
                        rcbGroup.set_value($find("rgNetworkFeeSetup").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id"));
                    }

                    if (args.get_columnUniqueName() == "insured_pty_id") {
                        var rcbInsuredPersonssn = $telerik.findControl(document, "rcbInsuredPersonssn");
                        rcbInsuredPersonssn.set_value($find("rgNetworkFeeSetup").get_masterTableView().get_selectedItems()[0].getDataKeyValue("insured_pty_id"));
                    }
                }
                else {
                    $telerik.findControl(document, "rcbGroup").set_value("");
                    $telerik.findControl(document, "rcbGroup").get_items().clear();
                }

                if (args.get_row().id.split("__")[1] >= 0) {
                    if (args.get_columnUniqueName() == "Group_num") {
                        args.set_cancel(true);
                    }
                }
            }

            function rgNetworkFeeSetup_OnBatchEditClosed(sender, args) {
                var rowIndex = args.get_row().control.get_itemIndexHierarchical();
                currEditRow = $find("<%= rgNetworkFeeSetup.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                if (args.get_columnUniqueName() == "self_funded_over_pay") {
                    var cbCreateClmFlag = $find("rgNetworkFeeSetup").get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(args.get_row().control, "Claim_Flag"));
                    var rcbOrgUsers = $find("rgNetworkFeeSetup").get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(args.get_row().control, "UserName"));
                    if (cbCreateClmFlag == true) {
                        if (rcbOrgUsers == "") {
                            alert("Enter Claims Route Examiner!");
                            focusFlag = "Y";

                            setTimeout(function () {
                                $find("<%= rgNetworkFeeSetup.ClientID%>").get_batchEditingManager().openRowForEdit(args.get_row());
                            }, 300);
                        }
                        else if (rcbOrgUsers == " ") {
                            alert("Enter Claims Route Examiner!");
                            focusFlag = "Y";

                            setTimeout(function () {
                                $find("<%= rgNetworkFeeSetup.ClientID%>").get_batchEditingManager().openRowForEdit(args.get_row());
                            }, 300);
                        }
                    }
                    else
                        focusFlag = "N";
                }
                rgNetworkFeeSetup_OnGridCreated($find("<%= rgNetworkFeeSetup.ClientID %>"), '');
            }

            function cbActive_OnClick(sender) {
                BindNetworkFeeSetup();
                return false;
            }

            function BindNetworkFeeSetup() {
                var ActiveFlag;
                if (document.getElementById("<%= cbActive.ClientID %>").checked == true) {
                    ActiveFlag = "Y";
                }
                else {
                    ActiveFlag = "N";
                }

                $find("<%= ralpNetworkFeeSetup.ClientID %>").show("<%= tblNetwork.ClientID %>");
                var FilterExp = getFilterExpression();
                var rgNetworkFeeSetup = $find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView();
                var GridHasChanges = $find("<%= rgNetworkFeeSetup.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView());
                if (GridHasChanges == true)
                    ClearBatchEditingChanges($find("<%= rgNetworkFeeSetup.ClientID %>"));
                DeleteNegativeIndexItem($find("<%= rgNetworkFeeSetup.ClientID %>"));
                PageMethods.GetNetworkFeeSetup(ActiveFlag,
                                         rgNetworkFeeSetup.get_currentPageIndex(), rgNetworkFeeSetup.get_pageSize(),
                                         rgNetworkFeeSetup.get_sortExpressions().toString(), FilterExp,
                                                                                    function GetNetworkFeeSetupSuccess(result) {
                                                                                        var rgNetworkFeeSetup = $find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView();
                                                                                        if (ActiveFlag == "N") {
                                                                                            document.getElementById("<%= cbActive.ClientID %>").checked = false;
                                                                                        }
                                                                                        else {
                                                                                            document.getElementById("<%= cbActive.ClientID %>").checked = true;
                                                                                        }
                                                                                        if (result.length > 0) {
                                                                                            if (result[0].ErrMsg == "SUCCESS") {
                                                                                                rgNetworkFeeSetup.set_virtualItemCount(result[0].RowCount);
                                                                                                rgNetworkFeeSetup.set_dataSource(result);
                                                                                                rgNetworkFeeSetup.clearSelectedItems();
                                                                                                rgNetworkFeeSetup.dataBind();
                                                                                                rgNetworkFeeSetup_OnGridCreated($find("<%= rgNetworkFeeSetup.ClientID %>"), '');
                                                                                                if (rgNetworkFeeSetup.get_selectedItems().length == 0) {
                                                                                                    rgNetworkFeeSetup.selectItem(rgNetworkFeeSetup.get_dataItems()[0].get_element());
                                                                                                }
                                                                                                else {
                                                                                                    alert(result[0].ErrMsg);
                                                                                                }
                                                                                            }
                                                                                            $find("<%= ralpNetworkFeeSetup.ClientID %>").hide("<%= tblNetwork.ClientID %>");
                                                                                        }
                                                                                        else {
                                                                                            BindEmptyNetworkFeeSetup();
                                                                                            $find("<%= ralpNetworkFeeSetup.ClientID %>").hide("<%= tblNetwork.ClientID %>");
                                                                                            return false;
                                                                                        }
                                                                                    }, GetNetworkFeeSetupFailure);

                return false;
            }

            function GetNetworkFeeSetupFailure(result) {
                $find("<%= ralpNetworkFeeSetup.ClientID %>").hide("<%= tblNetwork.ClientID %>");
                alert(result.get_message());
            }

            function BindEmptyNetworkFeeSetup() {
                var rgNetworkFeeSetup = $find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView();
                $find("<%= rgNetworkFeeSetup.ClientID %>").clearSelectedItems();
                rgNetworkFeeSetup.set_virtualItemCount(0);
                rgNetworkFeeSetup.set_dataSource(new Array());
                rgNetworkFeeSetup.dataBind();
                rgNetworkFeeSetup_OnGridCreated($find("<%= rgNetworkFeeSetup.ClientID %>"), '');
            }

            function rbNetworkFee_OnClientClicking(sender, args) {
                var rgNetworkFeeSetup = $find("<%= rgNetworkFeeSetup.ClientID %>");
                var filterRow = $telerik.$(rgNetworkFeeSetup.get_element()).find(".rgFilterRow");
                var Group_num = $telerik.findElement(filterRow[0], "Group_num");
                var Funding_Type = $telerik.findElement(filterRow[0], "Funding_Type");
                var Pty_Num = $telerik.findElement(filterRow[0], "Pty_Num");
                var rcbIpaFlag = $telerik.findControl(filterRow[0], "rcbIpaFlag");
                var Eff_Date = $telerik.findElement(filterRow[0], "Eff_Date");
                var Term_Date = $telerik.findElement(filterRow[0], "Term_Date");
                var fid_ssn = $telerik.findElement(filterRow[0], "fid_ssn");
                var member_id = $telerik.findElement(filterRow[0], "member_id");
                var Prov_Id = $telerik.findElement(filterRow[0], "Prov_Id");
                var rcbCreateClmFlag = $telerik.findControl(filterRow[0], "rcbCreateClmFlag");
                var rcbRetroFlag = $telerik.findControl(filterRow[0], "rcbRetroFlag");
                var Insured_party = $telerik.findElement(filterRow[0], "Insured_party");
                var rcbInclDep = $telerik.findControl(filterRow[0], "rcbInclDep");
                var rcbPaymntMonth = $telerik.findElement(filterRow[0], "rcbPaymntMonth");
                var Fee_Rate = $telerik.findElement(filterRow[0], "Fee_Rate");
                var Run_Day = $telerik.findElement(filterRow[0], "Run_Day");
                var Email_PDF = $telerik.findElement(filterRow[0], "Email_PDF");
                var Email_Xls = $telerik.findElement(filterRow[0], "Email_Xls");
                var UserName = $telerik.findElement(filterRow[0], "UserName");
                var Name = $telerik.findElement(filterRow[0], "GrpName");
                if (rgNetworkFeeSetup.get_masterTableView().get_dataItems().length > 0) {
                    if (rgNetworkFeeSetup.get_batchEditingManager().hasChanges(rgNetworkFeeSetup.get_masterTableView()) == true) {
                        alert("Please save or cancel Changes.");
                        args.set_cancel(true);
                    }
                    else {
                        if (Group_num.value == "" && Funding_Type.value == "" && Pty_Num.value == "" && rcbIpaFlag.get_text() == "All" && Eff_Date.value == "" && Term_Date.value == "" && fid_ssn.value == "" && member_id.value == "" && Prov_Id.value == "" && rcbCreateClmFlag.get_text() == "All" && rcbRetroFlag.get_text() == "All" && Insured_party.value == "" && rcbInclDep.get_text() == "All" && rcbPaymntMonth.value == "All" && Fee_Rate.value == "" && Run_Day.value == "" && Email_PDF.value == "" && Email_Xls.value == "" && UserName.value == "" && Name.value == "") {
                            alert("Please enter any one filter criteria.");
                            args.set_cancel(true);
                        }
                        else {
                            BindNetworkFeeSetup();
                        }
                    }
                }
                else {
                    BindNetworkFeeSetup();
                }
                return false;
            }

            function getFilterExpression() {
                var FilterExpressionQuery = "";
                var l_filterExpression = "";

                var rgNetworkFeeSetup = $find("<%= rgNetworkFeeSetup.ClientID %>");
                var filterRow = $telerik.$(rgNetworkFeeSetup.get_element()).find(".rgFilterRow");
                if (filterRow.length >= 1) {
                    var Group_num = $telerik.findElement(filterRow[0], "Group_num");
                    var Funding_Type = $telerik.findElement(filterRow[0], "Funding_Type");
                    var Pty_Num = $telerik.findElement(filterRow[0], "Pty_Num");
                    var rcbIpaFlag = $telerik.findControl(filterRow[0], "rcbIpaFlag");
                    var Eff_Date = $telerik.findElement(filterRow[0], "Eff_Date");
                    var Term_Date = $telerik.findElement(filterRow[0], "Term_Date");
                    var fid_ssn = $telerik.findElement(filterRow[0], "fid_ssn");
                    var member_id = $telerik.findElement(filterRow[0], "member_id");
                    var Prov_Id = $telerik.findElement(filterRow[0], "Prov_Id");
                    var rcbCreateClmFlag = $telerik.findControl(filterRow[0], "rcbCreateClmFlag");
                    var rcbRetroFlag = $telerik.findControl(filterRow[0], "rcbRetroFlag");
                    var Insured_party = $telerik.findElement(filterRow[0], "Insured_party");
                    var rcbInclDep = $telerik.findControl(filterRow[0], "rcbInclDep");
                    var rcbPaymntMonth = $telerik.findControl(filterRow[0], "rcbPaymntMonth");
                    var Fee_Rate = $telerik.findElement(filterRow[0], "Fee_Rate");
                    var Run_Day = $telerik.findElement(filterRow[0], "Run_Day");
                    var Email_PDF = $telerik.findElement(filterRow[0], "Email_PDF");
                    var Email_Xls = $telerik.findElement(filterRow[0], "Email_Xls");
                    var UserName = $telerik.findElement(filterRow[0], "UserName");
                    var Name = $telerik.findElement(filterRow[0], "GrpName");

                    if (Group_num.value != "") {
                        FilterExpressionQuery = getFilterQuery("Group_num", Group_num.value, rgNetworkFeeSetup.get_masterTableView().getColumnByUniqueName("Group_num").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (Funding_Type.value != "") {
                        FilterExpressionQuery = getFilterQuery("Funding_Type", Funding_Type.value, rgNetworkFeeSetup.get_masterTableView().getColumnByUniqueName("Funding_Type").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (Pty_Num.value != "") {
                        FilterExpressionQuery = getFilterQuery("Pty_Num", Pty_Num.value, rgNetworkFeeSetup.get_masterTableView().getColumnByUniqueName("Pty_Num").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (rcbIpaFlag.get_text() != "All") {
                        var IpaFlag = "";
                        if (rcbIpaFlag.get_text() == "Yes") {
                            IpaFlag = "Y";
                        }
                        else {
                            IpaFlag = "N";
                        }
                        l_filterExpression = l_filterExpression + " AND IPA_Flag = '" + IpaFlag + "'";
                    }

                    if (Eff_Date.value != "") {
                        if (Eff_Date.value.indexOf("-") < 0) {
                            if (Eff_Date.value.length >= 6)
                                Eff_Date.value = Eff_Date.value.substring(0, 2) + "-" + Eff_Date.value.substring(2, 4) + "-" + Eff_Date.value.substring(4);
                        }
                        FilterExpressionQuery = getFilterQuery("Eff_Date", new Date(Eff_Date.value).format("dd-MMM-yy"), rgNetworkFeeSetup.get_masterTableView().getColumnByUniqueName("Eff_Date").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (Term_Date.value != "") {
                        if (Term_Date.value.indexOf("-") < 0) {
                            if (Term_Date.value.length >= 6)
                                Term_Date.value = Term_Date.value.substring(0, 2) + "-" + Term_Date.value.substring(2, 4) + "-" + Term_Date.value.substring(4);
                        }
                        FilterExpressionQuery = getFilterQuery("Term_Date", new Date(Term_Date.value).format("dd-MMM-yy"), rgNetworkFeeSetup.get_masterTableView().getColumnByUniqueName("Term_Date").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (fid_ssn.value != "") {
                        FilterExpressionQuery = getFilterQuery("fid_ssn", fid_ssn.value, rgNetworkFeeSetup.get_masterTableView().getColumnByUniqueName("fid_ssn").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (member_id.value != "") {
                        FilterExpressionQuery = getFilterQuery("member_id", member_id.value, rgNetworkFeeSetup.get_masterTableView().getColumnByUniqueName("member_id").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (Prov_Id.value != "") {
                        FilterExpressionQuery = getFilterQuery("Prov_Id", Prov_Id.value, rgNetworkFeeSetup.get_masterTableView().getColumnByUniqueName("Prov_Id").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (rcbCreateClmFlag.get_text() != "All") {
                        var CreateClmFlag = "";
                        if (rcbCreateClmFlag.get_text() == "Yes") {
                            CreateClmFlag = "Y";
                        }
                        else {
                            CreateClmFlag = "N";
                        }
                        l_filterExpression = l_filterExpression + " AND Claim_Flag = '" + CreateClmFlag + "'";
                    }

                    if (rcbRetroFlag.get_text() != "All") {
                        var RetroFlag = "";
                        if (rcbRetroFlag.get_text() == "Yes") {
                            RetroFlag = "Y";
                        }
                        else {
                            RetroFlag = "N";
                        }
                        l_filterExpression = l_filterExpression + " AND Retro_Enr = '" + RetroFlag + "'";
                    }

                    if (Insured_party.value != "") {
                        FilterExpressionQuery = getFilterQuery("Insured_party", Insured_party.value, rgNetworkFeeSetup.get_masterTableView().getColumnByUniqueName("Insured_party").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (rcbInclDep.get_text() != "All") {
                        var InclDep = "";
                        if (rcbInclDep.get_text() == "Yes") {
                            InclDep = "Y";
                        }
                        else {
                            InclDep = "N";
                        }
                        l_filterExpression = l_filterExpression + " AND HeadCount_Incl_dep = '" + InclDep + "'";
                    }

                    if (rcbPaymntMonth.get_text() != "All") {
                        var PaymntMonth = "";
                        if (rcbPaymntMonth.get_text() == "CURRENT") {
                            PaymntMonth = "C";
                        }
                        else {
                            PaymntMonth = "L";
                        }
                        l_filterExpression = l_filterExpression + " AND Payment_Month = '" + PaymntMonth + "'";
                    }

                    if (Fee_Rate.value != "") {
                        FilterExpressionQuery = getFilterQuery("Fee_Rate", Fee_Rate.value, rgNetworkFeeSetup.get_masterTableView().getColumnByUniqueName("Fee_Rate").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (Run_Day.value != "") {
                        FilterExpressionQuery = getFilterQuery("Run_Day", Run_Day.value, rgNetworkFeeSetup.get_masterTableView().getColumnByUniqueName("Run_Day").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (Email_PDF.value != "") {
                        FilterExpressionQuery = getFilterQuery("Email_PDF", Email_PDF.value, rgNetworkFeeSetup.get_masterTableView().getColumnByUniqueName("Email_PDF").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (Email_Xls.value != "") {
                        FilterExpressionQuery = getFilterQuery("Email_Xls", Email_Xls.value, rgNetworkFeeSetup.get_masterTableView().getColumnByUniqueName("Email_Xls").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (UserName.value != "") {
                        FilterExpressionQuery = getFilterQuery("UserName", UserName.value, rgNetworkFeeSetup.get_masterTableView().getColumnByUniqueName("UserName").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (Name.value != "") {
                        FilterExpressionQuery = getFilterQuery("GrpName", Name.value, rgNetworkFeeSetup.get_masterTableView().getColumnByUniqueName("GrpName").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                    return l_filterExpression;
                }
                else
                    return l_filterExpression;
            }

            function getFilterQuery(fieldName, FieldValue, filterFunction) {
                var FilterExpressionVal = "";
                var strExpression;
                switch (filterFunction) {
                    case "NoFilter":
                        FilterExpressionVal = "1 = 1";
                        break;
                    case "Contains":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} LIKE '%{1}%' ", fieldName, FieldValue);
                            break;
                        }
                    case "DoesNotContain":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} NOT LIKE '%{1}%' ", fieldName, FieldValue);
                            break;
                        }
                    case "StartsWith":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} LIKE '{1}%' ", fieldName, FieldValue);
                            break;
                        }
                    case "EndsWith":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} LIKE '%{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "EqualTo":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "NotEqualTo":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "GreaterThan":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} > '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "LessThan":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} < '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "GreaterThanOrEqualTo":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} >= '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "LessThanOrEqualTo":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} <= '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "Between":
                        if (FieldValue != "") {
                            strExpression = FieldValue.split(" ")
                            FilterExpressionVal = String.format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression[0], strExpression[1]);
                            break;
                        }
                    case "NotBetween":
                        if (FieldValue != "") {
                            strExpression = FieldValue.split(" ")
                            FilterExpressionVal = String.format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression[0], strExpression[1]);
                            break;
                        }
                    case "IsEmpty":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "NotIsEmpty":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "IsNull":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} IS NULL ", fieldName);
                            break;
                        }
                    case "NotIsNull":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" NOT {0} IS NULL ", fieldName);
                            break;
                        }
                }
                return FilterExpressionVal;
            }

            function lnkNetworkShowFilter_OnClientClick(sender, args) {
                if ($find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if (($find("rgNetworkFeeSetup").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgNetworkFeeSetup.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView())) == true) {
                        alert("Please save or cancel Changes.");
                        return false;
                    }
                }
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgNetworkFeeSetup.ClientID %>").get_element(), "lnkNetworkClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgNetworkFeeSetup.ClientID %>").get_element(), "lnkNetworkClearFilter").style.display = "none";
                    ClearFilterNetworkFeeSetup();
                }
                rgNetworkFeeSetup_OnGridCreated($find("<%= rgNetworkFeeSetup.ClientID %>"), '');
                return false;
            }

            function lnkNetworkClearFilter_OnClientClick(sender) {
                if ($find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if (($find("rgNetworkFeeSetup").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgNetworkFeeSetup.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView())) == true)
                        alert("Please save or cancel Changes.");
                    else
                        ClearFilterNetworkFeeSetup();
                }
                else
                    ClearFilterNetworkFeeSetup();
                return false;
            }

            function ClearFilterNetworkFeeSetup(sender, args) {
                var rgNetworkFeeSetup = $find("<%= rgNetworkFeeSetup.ClientID %>");
                var filterRow = $telerik.$(rgNetworkFeeSetup.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "Group_num").value = "";
                $telerik.findElement(filterRow[0], "Funding_Type").value = "";
                $telerik.findElement(filterRow[0], "Pty_Num").value = "";
                $telerik.findControl(filterRow[0], "rcbIpaFlag").value = "";
                $telerik.findControl(document, "rcbIpaFlag").set_text("All");
                $telerik.findElement(filterRow[0], "Eff_Date").value = "";
                $telerik.findElement(filterRow[0], "Term_Date").value = "";
                $telerik.findElement(filterRow[0], "fid_ssn").value = "";
                $telerik.findElement(filterRow[0], "member_id").value = "";
                $telerik.findElement(filterRow[0], "Prov_Id").value = "";
                $telerik.findControl(filterRow[0], "rcbCreateClmFlag").value = "";
                $telerik.findControl(document, "rcbCreateClmFlag").set_text("All");
                $telerik.findControl(filterRow[0], "rcbRetroFlag").value = "";
                $telerik.findControl(document, "rcbRetroFlag").set_text("All");
                $telerik.findElement(filterRow[0], "Insured_party").value = "";
                $telerik.findControl(filterRow[0], "rcbInclDep").value = "";
                $telerik.findControl(document, "rcbInclDep").set_text("All");
                $telerik.findControl(filterRow[0], "rcbPaymntMonth").value = "";
                $telerik.findControl(document, "rcbPaymntMonth").set_text("All");
                $telerik.findElement(filterRow[0], "Fee_Rate").value = "";
                $telerik.findElement(filterRow[0], "Run_Day").value = "";
                $telerik.findElement(filterRow[0], "Email_PDF").value = "";
                $telerik.findElement(filterRow[0], "Email_Xls").value = "";
                $telerik.findElement(filterRow[0], "UserName").value = "";
                $telerik.findElement(filterRow[0], "GrpName").value = "";
                $telerik.findElement(filterRow[0], "self_funded_over_pay").value = "";
                BindNetworkFeeSetup();
            }

            function imgRefresh_OnClientClick(sender, args) {
                if (($find("rgNetworkFeeSetup").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgNetworkFeeSetup.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView())) == true)
                    alert("Please save or cancel Changes.");
                else
                    BindNetworkFeeSetup();
                return false;
            }

            function rcbGroup_OnClientDropDownOpening(sender, args) {
                if (sender.get_text() != "") {
                    sender.get_items().clear();
                    sender.requestItems(sender.get_text());
                }
            }

            function rcbGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "" || sender.get_text() == "") {
                    sender.set_text("");
                    $find(sender.get_id().replace("Group_num_rcbGroup", "grp_id_rtbgrpid")).set_value("");
                    document.getElementById(sender.get_id().replace("Group_num_rcbGroup", "Funding_Type_lblplnfndtyp")).innerHTML = "";
                    document.getElementById(sender.get_id().replace("Group_num_rcbGroup", "Pty_Num_lblEditPtynum")).innerHTML = "";
                    document.getElementById(sender.get_id().replace("Group_num_rcbGroup", "GrpName_lblGrpName")).innerHTML = "";
                    $find(sender.get_id().replace("Group_num_rcbGroup", "pln_fnd_id_rtbplfndid")).set_value("");
                    $find(sender.get_id().replace("Group_num_rcbGroup", "network_pty_id_rtbnetid")).set_value("");
                    $find(sender.get_id().replace("Group_num_rcbGroup", "insured_pty_id_rtbinsurd")).set_value("");
                    $find(sender.get_id().replace("Insured_party_rcbInsuredPersonssn", "insured_pty_id_rtbinsurd")).innerHTML = "";
                    $find(sender.get_id().replace("Group_num_rcbGroup", "Insured_party_rcbInsuredPersonssn")).set_text("");
                    $find(sender.get_id().replace("Group_num_rcbGroup", "Insured_party_rcbInsuredPersonssn")).clearSelection();
                    $find(sender.get_id().replace("Group_num_rcbGroup", "Insured_party_rcbInsuredPersonssn")).get_items().clear();
                }
                else {
                    if (sender.get_value() != null) {
                        if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                            if (sender.get_value() != $find(sender.get_id().replace("Group_num_rcbGroup", "grp_id_rtbgrpid")).get_value()) {
                                if (sender.get_highlightedItem() != null) {
                                    document.getElementById(sender.get_id().replace("Group_num_rcbGroup", "Funding_Type_lblplnfndtyp")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("pln_fnd_typ_code");
                                    document.getElementById(sender.get_id().replace("Group_num_rcbGroup", "Pty_Num_lblEditPtynum")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("Network");
                                    document.getElementById(sender.get_id().replace("Group_num_rcbGroup", "GrpName_lblGrpName")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("name");
                                    $find(sender.get_id().replace("Group_num_rcbGroup", "grp_id_rtbgrpid")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("grp_id"));
                                    $find(sender.get_id().replace("Group_num_rcbGroup", "pln_fnd_id_rtbplfndid")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("pln_fnd_id"));
                                    $find(sender.get_id().replace("Group_num_rcbGroup", "network_pty_id_rtbnetid")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("pty_id"));
                                    $find(sender.get_id().replace("Group_num_rcbGroup", "insured_pty_id_rtbinsurd")).set_value("");
                                    $find(sender.get_id().replace("Insured_party_rcbInsuredPersonssn", "insured_pty_id_rtbinsurd")).innerHTML = "";
                                    $find(sender.get_id().replace("Group_num_rcbGroup", "Insured_party_rcbInsuredPersonssn")).set_text("");
                                    $find(sender.get_id().replace("Group_num_rcbGroup", "Insured_party_rcbInsuredPersonssn")).clearSelection();
                                    $find(sender.get_id().replace("Group_num_rcbGroup", "Insured_party_rcbInsuredPersonssn")).get_items().clear();
                                    var self_funded_over_pay = document.getElementById(sender.get_id().replace("Group_num_rcbGroup", "self_funded_over_pay_cbself")).checked;
                                    if (document.getElementById(sender.get_id().replace("Group_num_rcbGroup", "Funding_Type_lblplnfndtyp")).innerHTML == "FULL-INS") {
                                        self_funded_over_pay = false;
                                    }
                                    else {
                                        var self_funded = (self_funded_over_pay == true ? 'Y' : 'N');
                                    }
                                }
                            }
                        }
                    }
                }
            }

            function ucInsuredPartyReturn(fid_ssn, pty_id, member_id) {
                if (currEditRow != undefined)
                    $find("<%= rgNetworkFeeSetup.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                $telerik.findControl(document, "rtbinsurd").set_value(pty_id);
                $telerik.findControl(document, "rcbInsuredPersonssn").set_text(fid_ssn);
                $telerik.findControl(document, "rtbMemberId").set_value(member_id);
            }

            function imgPartysearch_OnClientClicked(sender) {
                var grpId = $find(sender.id.replace("Insured_party_imgPartysearch", "grp_id_rtbgrpid")).get_value();
                if (grpId != "") {
                    document.getElementById("<%= ucInsuredParty.clientID %>" + "_hfAccGrpId").value = grpId;
                    ucInsuredParty(grpId);
                }
                else {
                    alert("Please select Grp Num");
                }
                return false;
            }

            function ucProviderPartyReturn(pty_id, fid_ssn) {
                RadWindFlag = "N";
                $telerik.findControl(document, "rtbInsProviderid").set_value(pty_id);
                $telerik.findControl(document, "rcbInsProviderssn").set_text(fid_ssn);
            }

            function imgSearchProviderParty_OnClientClicked(sender, args) {
                var grpId = $find(sender.id.replace("fid_ssn_imgSearchProviderParty", "grp_id_rtbgrpid")).get_value();
                if (grpId != "") {
                    RadWindFlag = "Y";
                    ucProviderParty();
                }
                else {
                    alert("Please select Grp Num");
                    return false;
                }
                return false;
            }

            function ucPlanProviderNetworkReturn(grpid, grp_num, pln_fnd_typ_code, pty_num, grpname, pty_id, pln_fnd_id) {
                $telerik.findControl(document, "rtbgrpid").set_value(grpid);
                $telerik.findControl(document, "rtbplfndid").set_value(pln_fnd_id);
                $telerik.findControl(document, "rtbnetid").set_value(pty_id);
                $telerik.findControl(document, "rcbGroup").set_text(grp_num);
                $telerik.findElement(document, "lblplnfndtyp").innerHTML = pln_fnd_typ_code;
                var self_funded_over_pay = $telerik.findElement(document, "cbself").checked;
                if ($telerik.findElement(document, "lblplnfndtyp").innerHTML == "FULL-INS") {
                    self_funded_over_pay = false;
                }
                else {
                    var self_funded = (self_funded_over_pay == true ? 'Y' : 'N');
                }
                $telerik.findElement(document, "lblEditPtynum").innerHTML = pty_num;
                $telerik.findElement(document, "lblGrpName").innerHTML = grpname;
            }

            function imgSearchProviderPartyForEdit_OnClientClicked(sender, args) {
                ucProviderParty();
                return false;
            }

            function imgSearchGrpnum_OnClientClicked(sender) {
                ucPlanProviderNetwork();
                return false;
            }

            function rcbGroup_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbInsProviderssn_OnClientDropDownClosing(sender, args) {
                if (sender.get_items().get_count() == 0 && sender.get_text() != "Select") {
                    alert("Please select valid Provider Party");
                    args.set_cancel(false);
                }
            }

            function rcbInsProviderssn_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbInsuredPersonssn_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["GrpID"] = $telerik.findControl(document, "rtbgrpid").get_value();
            }

            function rcbInsProviderssn_OnClientDropDownOpening(sender, args) {
                if (sender.get_text() != "") {
                    sender.get_items().clear();
                    sender.requestItems(sender.get_text());
                }
            }

            function rcbInsProviderssn_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "" || sender.get_text() == "") {
                    sender.set_text("");
                    $find(sender.get_id().replace("fid_ssn_rcbInsProviderssn", "Prov_Id_rtbInsProviderid")).set_value("");
                }

                else {
                    if (sender.get_value() != "") {
                        if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                            if (sender.get_value() != $find(sender.get_id().replace("fid_ssn_rcbInsProviderssn", "Prov_Id_rtbInsProviderid")).get_value()) {
                                if (sender.get_highlightedItem() != null) {
                                    $find(sender.get_id().replace("fid_ssn_rcbInsProviderssn", "Prov_Id_rtbInsProviderid")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("pty_id"));

                                }
                            }
                        }
                    }
                }
            }

            function rcbInsuredPersonssn_OnClientDropDownOpening(sender, args) {
                sender.requestItems(sender.get_text());
            }

            function rcbInsuredPersonssn_OnClientDropDownClosed(sender, args) {
               
                if (sender.get_value() == "" || sender.get_text() == "") {
                    sender.set_text("");
                    $find(sender.get_id().replace("Insured_party_rcbInsuredPersonssn", "insured_pty_id_rtbinsurd")).set_value("");
                }
                else {
                    if (sender.get_value() != null) {
                        if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                            if (sender.get_value() != $find(sender.get_id().replace("Insured_party_rcbInsuredPersonssn", "insured_pty_id_rtbinsurd")).get_value()) {
                                if (sender.get_highlightedItem() != null) {
                                    $find(sender.get_id().replace("Insured_party_rcbInsuredPersonssn", "insured_pty_id_rtbinsurd")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("pty_id"));
                                    $find(sender.get_id().replace("Insured_party_rcbInsuredPersonssn", "member_id_rtbMemberId")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("member_id"));
                                }
                            }
                        }
                    }
                }
            }

            function rcbOrgUsers_OnClientDropDownOpening(sender, args) {
                if (sender.get_text() != "") {
                    sender.get_items().clear();
                    sender.requestItems(sender.get_text());
                }
            }

            function rcbOrgUsers_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "" || sender.get_text() == "") {
                    $find(sender.get_id().replace("UserName_rcbOrgUsers", "clm_route_examiner_usr_id_rtbclmrouid")).set_value("");
                }
                else {
                    if (sender.get_value() != null) {
                        if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                            if (sender.get_highlightedItem() != null) {
                                $find(sender.get_id().replace("UserName_rcbOrgUsers", "clm_route_examiner_usr_id_rtbclmrouid")).set_value(sender.get_value()); ;
                            }
                        }
                    }
                }
            }

            function AddNewRecordButton_OnClientClick(sender) {
                focusFlag = "N";
                var rgNetworkFeeSetup = $find("<%= rgNetworkFeeSetup.ClientID %>");
                var lnkNetworkShowFilter = $telerik.findElement($find("<%= rgNetworkFeeSetup.ClientID %>").get_element(), "lnkNetworkShowFilter");
                IsInsert = true;
                if (lnkNetworkShowFilter.innerHTML == "Hide Filter")
                    alert("Please Hide Filter");
                else
                    rgNetworkFeeSetup.get_batchEditingManager().addNewRecord(rgNetworkFeeSetup.get_masterTableView());
                return false;
            }

            function ibSaveChanges_OnClientClick(sender, args) {
                var rgNetworkFeeSetup = $find("<%= rgNetworkFeeSetup.ClientID %>");
                if (!rgNetworkFeeSetup.get_batchEditingManager().hasChanges(rgNetworkFeeSetup.get_masterTableView())) {
                    alert("No changes to save");
                    return false;
                }
                if (!Page_ClientValidate("valNetworkFeeSetup"))
                    args.set_cancel(true);
                else {
                    var result;
                    if (rgNetworkFeeSetup.get_batchEditingManager().hasChanges(rgNetworkFeeSetup.get_masterTableView()) == true) {
                        result = FormNetworkFeeXML();
                        PageMethods.InsUpdNetworkFee("<net_pay>" + NetworkFeeXML + "</net_pay>", NetworkFeeSuccess, NetworkFeeFailure);
                        return false;
                    }
                }
            }

            function NetworkFeeSuccess(result) {
                if (result == "SUCCESS") {
                    BindNetworkFeeSetup();
                }
                else {
                    alert(result);
                }
            }

            function NetworkFeeFailure(result) {
                alert(result.get_message());
            }


            function FormNetworkFeeXML() {
                NetworkFeeXML = "";
                var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                //Update Items
                var rlNetworkFee = $find("<%= rlNetworkFee.ClientID %>");
                var listBoxItemCount = rlNetworkFee.get_items().get_count();
                for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                    var item = rlNetworkFee.getItem(listItemIndex);
                    AppendNetworkFeeXML(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[3], item.get_text().split("|")[4], item.get_text().split("|")[5], item.get_text().split("|")[6], item.get_text().split("|")[7], item.get_text().split("|")[8], item.get_text().split("|")[9], item.get_text().split("|")[10], item.get_text().split("|")[11], item.get_text().split("|")[12].replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] }), item.get_text().split("|")[13].replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] }), item.get_text().split("|")[14], item.get_text().split("|")[15], item.get_text().split("|")[16], item.get_text().split("|")[17], 'UPDATE');
                }
                //Insert Items
                var masterTableView = $find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView();
                var rgNetworkFeeSetup = $find("<%= rgNetworkFeeSetup.ClientID %>");
                var dataItemCount = masterTableView.get_dataItems().length;
                for (var ItemIndex = 0; ItemIndex < dataItemCount; ItemIndex++) {
                    var dataItem = masterTableView.get_dataItems()[ItemIndex];
                    if (dataItem.get_itemIndexHierarchical() < 0) {
                        var rate_id, ipa_flag, grp_num, pln_fnd_id, insured_party, network_pty_num, eff_date, Term_date, provider_pty_id, create_clm_flag, retro_enr, Headcount, payment_determination, Fee_Rate, Pay_Run, Email_Pdf, Email_Xls, clm_route_examiner_usr_id, self_funded_over_pay;
                        var rate_id_cell, ipa_flag_cell, grp_num_cell, pln_fnd_id_cell, insured_party_cell, network_pty_num_cell, eff_date_cell, Term_date_cell, provider_pty_id_cell, create_clm_flag_cell, retro_enr_cell, Headcount_cell, payment_determination_cell, Fee_Rate_cell, Pay_Run_cell, Email_Pdf_cell, Email_Xls_cell, clm_route_examiner_usr_id_cell, self_funded_over_pay_cell;
                        rate_id_cell = dataItem.get_cell("rate_id");
                        rate_id = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(rate_id_cell);
                        ipa_flag_cell = dataItem.get_cell("IPA_Flag");
                        ipa_flag = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(ipa_flag_cell);
                        if (ipa_flag == false) {
                            ipa_flag = "N";
                        }
                        else
                            ipa_flag = "Y";
                        grp_num_cell = dataItem.get_cell("grp_id");
                        grp_num = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(grp_num_cell);
                        pln_fnd_id_cell = dataItem.get_cell("pln_fnd_id");
                        pln_fnd_id = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(pln_fnd_id_cell);
                        insured_party_cell = dataItem.get_cell("insured_pty_id");
                        insured_party = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(insured_party_cell);
                        network_pty_num_cell = dataItem.get_cell("network_pty_id");
                        network_pty_num = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(network_pty_num_cell);
                        eff_date_cell = dataItem.get_cell("Eff_Date");
                        eff_date = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(eff_date_cell);
                        Term_date_cell = dataItem.get_cell("Term_Date");
                        Term_date = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(Term_date_cell);
                        if (Term_date != null) {
                            Term_date = Term_date;
                        }
                        else {
                            Term_date = "";
                        }
                        provider_pty_id_cell = dataItem.get_cell("Prov_Id");
                        provider_pty_id = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(provider_pty_id_cell);
                        create_clm_flag_cell = dataItem.get_cell("Claim_Flag");
                        create_clm_flag = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(create_clm_flag_cell);
                        if (create_clm_flag == false) {
                            create_clm_flag = "N";
                        }
                        else
                            create_clm_flag = "Y";
                        retro_enr_cell = dataItem.get_cell("Retro_Enr");
                        retro_enr = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(retro_enr_cell);
                        if (retro_enr == false) {
                            retro_enr = "N";
                        }
                        else
                            retro_enr = "Y";
                        Headcount_cell = dataItem.get_cell("HeadCount_Incl_dep");
                        Headcount = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(Headcount_cell);
                        if (Headcount == false) {
                            Headcount = "N";
                        }
                        else
                            Headcount = "Y";
                        payment_determination_cell = dataItem.get_cell("Payment_Month");
                        payment_determination = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(payment_determination_cell);
                        if (payment_determination == "CURRENT") {
                            payment_determination = "C";
                        }
                        else {
                            payment_determination = "L";
                        }
                        Fee_Rate_cell = dataItem.get_cell("Fee_Rate");
                        Fee_Rate = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(Fee_Rate_cell);
                        Pay_Run_cell = dataItem.get_cell("Run_Day");
                        Pay_Run = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(Pay_Run_cell);
                        Email_Pdf_cell = dataItem.get_cell("Email_PDF");
                        Email_Pdf = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(Email_Pdf_cell);
                        if (Email_Pdf != null) {
                            Email_Pdf = Email_Pdf.replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                        }
                        else {
                            Email_Pdf = "";
                        }
                        Email_Xls_cell = dataItem.get_cell("Email_Xls");
                        Email_Xls = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(Email_Xls_cell);
                        if (Email_Xls != null) {
                            Email_Xls = Email_Xls.replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                        }
                        else {
                            Email_Xls = "";
                        }
                        clm_route_examiner_usr_id_cell = dataItem.get_cell("clm_route_examiner_usr_id");
                        clm_route_examiner_usr_id = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(clm_route_examiner_usr_id_cell);
                        if (clm_route_examiner_usr_id != "null") {
                            clm_route_examiner_usr_id = clm_route_examiner_usr_id;
                        }
                        else {
                            clm_route_examiner_usr_id = "";
                        }
                        self_funded_over_pay_cell = dataItem.get_cell("self_funded_over_pay");
                        self_funded_over_pay = rgNetworkFeeSetup.get_batchEditingManager().getCellValue(self_funded_over_pay_cell);
                        if (self_funded_over_pay == false) {
                            self_funded_over_pay = "N";
                        }
                        else
                            self_funded_over_pay = "Y";
                        AppendNetworkFeeXML("", grp_num, pln_fnd_id, ipa_flag, network_pty_num, provider_pty_id, create_clm_flag, retro_enr, insured_party, Headcount, payment_determination, Fee_Rate, Pay_Run, Email_Pdf, Email_Xls, clm_route_examiner_usr_id, self_funded_over_pay, eff_date, Term_date, 'INSERT');
                    }
                    else
                        break;
                }
            }

            function AppendNetworkFeeXML(rate_id, grp_id, pln_fnd_id, ipa_flag, network_pty_id, Prov_Id, create_clm_flag, retro_enr, insured_pty_id, Headcount, payment_determination, Fee_Rate, Pay_Run, Email_Pdf, Email_Xls, clm_route_examiner_usr_id, self_funded_over_pay, eff_date, Term_date, net_mode) {
                if (eff_date != "") {
                    eff_date = new Date(eff_date).format("dd-MMM-yy");
                }
                if (Term_date != "") {
                    Term_date = new Date(Term_date).format("dd-MMM-yy");
                }
                NetworkFeeXML = NetworkFeeXML + "<net_rate><net_mode>" + net_mode + "</net_mode>";
                NetworkFeeXML = NetworkFeeXML + "<rate_id>" + rate_id + "</rate_id>";
                NetworkFeeXML = NetworkFeeXML + "<ipa_flag>" + ipa_flag + "</ipa_flag>";
                NetworkFeeXML = NetworkFeeXML + "<grp_id>" + grp_id + "</grp_id>";
                NetworkFeeXML = NetworkFeeXML + "<pln_fnd_id>" + pln_fnd_id + "</pln_fnd_id>";
                NetworkFeeXML = NetworkFeeXML + "<insured_pty_id>" + insured_pty_id + "</insured_pty_id>";
                NetworkFeeXML = NetworkFeeXML + "<network_pty_id>" + network_pty_id + "</network_pty_id>";
                NetworkFeeXML = NetworkFeeXML + "<effective_date>" + eff_date + "</effective_date>";
                NetworkFeeXML = NetworkFeeXML + "<termination_date>" + Term_date + "</termination_date>";
                NetworkFeeXML = NetworkFeeXML + "<provider_pty_id>" + Prov_Id + "</provider_pty_id>";
                NetworkFeeXML = NetworkFeeXML + "<create_clm_flag>" + create_clm_flag + "</create_clm_flag>";
                NetworkFeeXML = NetworkFeeXML + "<retro_enr>" + retro_enr + "</retro_enr>";
                NetworkFeeXML = NetworkFeeXML + "<headcount_include_dependent>" + Headcount + "</headcount_include_dependent>";
                NetworkFeeXML = NetworkFeeXML + "<payment_determination>" + payment_determination + "</payment_determination>";
                NetworkFeeXML = NetworkFeeXML + "<person_fee_rate>" + Fee_Rate + "</person_fee_rate>";
                NetworkFeeXML = NetworkFeeXML + "<run_day_of_month>" + Pay_Run + "</run_day_of_month>";
                NetworkFeeXML = NetworkFeeXML + "<email_pdf>" + Email_Pdf + "</email_pdf>";
                NetworkFeeXML = NetworkFeeXML + "<email_xls>" + Email_Xls + "</email_xls>";
                NetworkFeeXML = NetworkFeeXML + "<clm_route_examiner_usr_id>" + clm_route_examiner_usr_id + "</clm_route_examiner_usr_id>";
                NetworkFeeXML = NetworkFeeXML + "<self_funded_over_pay>" + self_funded_over_pay + "</self_funded_over_pay></net_rate>";
            }

            function ClearBatchEditingChanges(sender) {
                $find("<%= rlNetworkFee.ClientID %>").get_items().clear();
                NetworkFeeXML = "";
                sender.get_batchEditingManager()._changes = {};
                $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                sender.repaint();
                return false;
            }

            function ibCanCelChanges_OnClientClick() {
                var rgNetworkFeeSetup = $find("<%= rgNetworkFeeSetup.ClientID %>");
                if (rgNetworkFeeSetup.get_batchEditingManager().hasChanges(rgNetworkFeeSetup.get_masterTableView()) == true) {
                    if (!confirm("There are Unsaved Changes. Are you sure you want to continue?")) {
                        IsInsert = false;
                        return false;
                    }
                }
                ClearBatchEditingChanges(rgNetworkFeeSetup);
                DeleteNegativeIndexItem(rgNetworkFeeSetup);
                BindNetworkFeeSetup();
                return false;
            }

            function DeleteNegativeIndexItem(sender) {
                var masterTableView = sender.get_masterTableView();
                var itemCount = masterTableView.get_dataItems().length;
                if (itemCount > 0) {
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                        }
                        else
                            break;
                    }
                }
            }

            function DeleteNetworkFee(sender) {
                var rate_id = sender.getAttribute("rate_id");
                var Group_num = sender.getAttribute("Group_num");
                var rgNetworkFeeSetup = $find("<%= rgNetworkFeeSetup.ClientID %>");
                if (confirm("Are you sure you want to delete this group - " + Group_num + "?")) {
                    if (rgNetworkFeeSetup.get_batchEditingManager().hasChanges(rgNetworkFeeSetup.get_masterTableView()) == false) {
                        NetworkFeeXML = "";
                        AppendNetworkFeeXML(rate_id, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 'DELETE');
                        PageMethods.InsUpdNetworkFee("<net_pay>" + NetworkFeeXML + "</net_pay>", NetworkFeeSuccess, NetworkFeeFailure);
                    }
                    else {
                        alert("Please save or cancel changes");
                    }
                }
                return false;
            }

            //F3 option start
            function rcbGroup_onkeydown(sender, args) {
                if (IsInsert) {
                    var selIndex = $find("rgNetworkFeeSetup")._selectedIndexes;
                    var currentRecIndex = $find("<%= rgNetworkFeeSetup.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                            return false;
                        }
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_dataItems().length == 1) {
                            alert("No previous value to copy value from.");
                            return false;
                        }
                        if (selIndex >= 0) { //While inserting this event called 
                            sender.control.get_items().clear();
                            sender.control.showDropDown();
                            var selectedItem = $find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems()[0];
                            var Group_num = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "Group_num").children[0].innerText.trim();
                            var grp_id = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "grp_id").children[0].innerText.trim();
                            var pln_fnd_id = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "pln_fnd_id").children[0].innerText.trim();
                            var network_pty_id = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "network_pty_id").children[0].innerText.trim();
                            var Funding_Type = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "Funding_Type").children[0].innerText.trim();
                            var Pty_Num = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "Pty_Num").children[0].innerText.trim();
                            var GrpName = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "GrpName").children[0].innerText.trim();
                            sender.control.set_text(Group_num);
                            $find(sender.control.get_id().replace("Group_num_rcbGroup", "grp_id_rtbgrpid")).set_value(grp_id);
                            $find(sender.control.get_id().replace("Group_num_rcbGroup", "pln_fnd_id_rtbplfndid")).set_value(pln_fnd_id);
                            document.getElementById(sender.control.get_id().replace("Group_num_rcbGroup", "Funding_Type_lblplnfndtyp")).innerHTML = Funding_Type;
                            $find(sender.control.get_id().replace("Group_num_rcbGroup", "network_pty_id_rtbnetid")).set_value(network_pty_id);
                            document.getElementById(sender.control.get_id().replace("Group_num_rcbGroup", "Pty_Num_lblEditPtynum")).innerHTML = Pty_Num;
                            document.getElementById(sender.control.get_id().replace("Group_num_rcbGroup", "GrpName_lblGrpName")).innerHTML = GrpName;
                            $find(sender.id).requestItems();
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                PreventBackSpaceTemp(sender, args);
            }


            function EffDate_OnKeyDown(sender, args) {
                var currentRecIndex = $find("<%= rgNetworkFeeSetup.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                if (IsInsert) {
                    var selIndex = $find("rgNetworkFeeSetup")._selectedIndexes;
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                            return false;
                        }
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                            alert("No previous value to copy value from.");
                            return false;
                        }
                        if (selIndex >= 0) {
                            var selectedItem = $find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems()[0];
                            var Eff_Date = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "Eff_Date").children[0].innerText.trim();
                            sender.control.set_selectedDate(new Date(Eff_Date));
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                else if (IsInsert == false) { //while edit and use F3
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("rgNetworkFeeSetup").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                            var EffdatePrevRow = $find("rgNetworkFeeSetup").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            Eff_Date = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(EffdatePrevRow, "Eff_Date").children[0].innerHTML;
                            $find(sender.id).set_value(Eff_Date);
                        }
                        else {
                            alert("No previous value to copy value from.")
                        }
                        args.preventDefault();
                    }
                }
                PreventBackSpaceTemp(sender, args);
            }

            function TermDate_OnKeyDown(sender, args) {
                var currentRecIndex = $find("<%= rgNetworkFeeSetup.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                if (IsInsert) {
                    var selIndex = $find("rgNetworkFeeSetup")._selectedIndexes;
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                            return false;
                        }
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                            alert("No previous value to copy value from.");
                            return false;
                        }
                        if (selIndex >= 0) {
                            var selectedItem = $find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems()[0];
                            var Term_Date = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "Term_Date").children[0].innerText.trim();
                            if (Term_Date != "") {
                                Term_Date = sender.control.set_selectedDate(new Date(Term_Date));
                            }
                            else {
                                Term_Date = "";
                            }
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                else if (IsInsert == false) {
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("rgNetworkFeeSetup").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                            var TermPrevRow = $find("rgNetworkFeeSetup").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            Term_Date = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(TermPrevRow, "Term_Date").children[0].innerHTML;
                            $find(sender.id).set_value(Term_Date);
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                PreventBackSpaceTemp(sender, args);
            }

            function rcbInsProviderssn_OnKeyDown(sender, args) {
                var currentRecIndex = $find("<%= rgNetworkFeeSetup.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                if (IsInsert) {
                    var selIndex = $find("rgNetworkFeeSetup")._selectedIndexes;
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                            return false;
                        }
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_dataItems().length == 1) {
                            alert("No previous value to copy value from.");
                            return false;
                        }
                        if (selIndex >= 0) {
                            sender.control.get_items().clear();
                            sender.control.showDropDown();
                            var selectedItem = $find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems()[0];
                            var fid_ssn = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "fid_ssn").children[0].innerText.trim();
                            var Prov_Id = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "Prov_Id").children[0].innerText.trim();
                            sender.control.set_text(fid_ssn);
                            $find(sender.control.get_id().replace("fid_ssn_rcbInsProviderssn", "fid_ssn_rcbInsProviderssn")).set_value(fid_ssn);
                            $find(sender.control.get_id().replace("fid_ssn_rcbInsProviderssn", "Prov_Id_rtbInsProviderid")).set_value(Prov_Id);
                            $find(sender.id).requestItems();
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                else if (IsInsert == false) {
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("rgNetworkFeeSetup").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                            var fidPrevRow = $find("rgNetworkFeeSetup").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            var fid_ssn = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(fidPrevRow, "fid_ssn").children[0].innerHTML.trim();
                            var Prov_Id = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(fidPrevRow, "Prov_Id").children[0].innerHTML.trim();
                            $find(sender.id.replace("fid_ssn_rcbInsProviderssn", "Prov_Id_rtbInsProviderid")).set_value(Prov_Id);
                            $find(sender.id).set_text(fid_ssn);
                            $find(sender.id).requestItems();
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                PreventBackSpaceTemp(sender, args);
            }

            function rcbInsuredPersonssn_OnKeyDown(sender, args) {
                var currentRecIndex = $find("<%= rgNetworkFeeSetup.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                if (IsInsert) {
                    var selIndex = $find("rgNetworkFeeSetup")._selectedIndexes;
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                            return false;
                        }
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_dataItems().length == 1) {
                            alert("No previous value to copy value from.");
                            return false;
                        }
                        if (selIndex >= 0) {
                            sender.control.get_items().clear();
                            sender.control.showDropDown();
                            var selectedItem = $find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems()[0];
                            var grp_id = $find(sender.control.get_id().replace("Insured_party_rcbInsuredPersonssn", "grp_id_rtbgrpid")).get_value();
                            var Insured_party = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "Insured_party").children[0].innerHTML.trim();
                            var insured_pty_id = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "insured_pty_id").children[0].innerHTML.trim();
                            if (insured_pty_id != undefined) {
                                PageMethods.GetCountInsuredParty(grp_id, insured_pty_id, GetCountInsuredPartySuccess, GetCountInsuredPartyFailure);
                                sender.control.set_text(Insured_party);
                                $find(sender.control.get_id().replace("Insured_party_rcbInsuredPersonssn", "insured_pty_id_rtbinsurd")).set_value(Insured_party);
                                $find(sender.id).requestItems();
                            }
                            else {
                                sender.control.set_text("");
                            }
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                else if (IsInsert == false) {
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("rgNetworkFeeSetup").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                            var InsuredPrevRow = $find("rgNetworkFeeSetup").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            var grp_id = $find(sender.control.get_id().replace("Insured_party_rcbInsuredPersonssn", "grp_id_rtbgrpid")).get_value();
                            var Insured_party = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(InsuredPrevRow, "Insured_party").children[0].innerHTML.trim();
                            var insured_pty_id = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(InsuredPrevRow, "insured_pty_id").children[0].innerHTML.trim();
                            if (insured_pty_id != undefined) {
                                PageMethods.GetCountInsuredParty(grp_id, insured_pty_id, GetCountInsuredPartySuccess, GetCountInsuredPartyFailure);
                                sender.control.set_text(Insured_party);
                                $find(sender.control.get_id().replace("Insured_party_rcbInsuredPersonssn", "insured_pty_id_rtbinsurd")).set_value(Insured_party);
                                $find(sender.id).requestItems();
                            }
                            else {
                                sender.control.set_text("");
                            }
                            args.preventDefault();
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                PreventBackSpaceTemp(sender, args);
            }



            function GetCountInsuredPartySuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    if (result.split("|")[1] == 0) {
                        alert("This Insured Party is not belongs to this group");
                        $telerik.findControl(document, "rcbInsuredPersonssn").set_text("");
                        $telerik.findControl(document, "rtbinsurd").set_value("");
                        return false;
                    }
                }
                else if (result.split("|")[0] == "ERROR") {
                    alert(result.split("|")[1]);
                    return false;
                }
            }

            function GetCountInsuredPartyFailure(result) {
                alert(result.get_message());
            }

            function rcbPaymentMonth_OnKeyDown(sender, args) {
                var currentRecIndex = $find("<%= rgNetworkFeeSetup.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                if (IsInsert) {
                    var selIndex = $find("rgNetworkFeeSetup")._selectedIndexes;
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                            return false;
                        }
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                            alert("No previous value to copy value from.");
                            return false;
                        }
                        if (selIndex >= 0) {
                            var Payment;
                            var selectedItem = $find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems()[0];
                            var Payment_Month = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "Payment_Month").children[0].innerText.trim();
                            if (Payment_Month == "CURRENT")
                                Payment = "C";
                            else
                                Payment = "L";
                            sender.control.set_text(Payment_Month);
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                else if (IsInsert == false) {
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("rgNetworkFeeSetup").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                            var Payment;
                            var PaymentPrevRow = $find("rgNetworkFeeSetup").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            var Payment_Month = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(PaymentPrevRow, "Payment_Month").children[0].innerHTML.trim();
                            $find(sender.id.replace("Payment_Month_rcbPaymentMonth", "Payment_Month_rcbPaymentMonth")).set_value(Payment_Month);
                            if (Payment_Month.innerText == "CURRENT")
                                Payment = "C";
                            else
                                Payment = "L";
                            $find(sender.id).set_text(Payment_Month);
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                PreventBackSpaceTemp(sender, args);
            }

            function rntbFeeRate_OnKeyDown(sender, args) {
                var currentRecIndex = $find("<%= rgNetworkFeeSetup.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                if (IsInsert) {
                    var selIndex = $find("rgNetworkFeeSetup")._selectedIndexes;
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                            return false;
                        }
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                            alert("No previous value to copy value from.");
                            return false;
                        }
                        if (selIndex >= 0) {
                            var selectedItem = $find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems()[0];
                            var Fee_Rate = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "Fee_Rate").children[0].innerText.trim();
                            sender.control.set_value(Fee_Rate);
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                else if (IsInsert == false) {
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("rgNetworkFeeSetup").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                            var feeRatePrevRow = $find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            Fee_Rate = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(feeRatePrevRow, "Fee_Rate").children[0].innerHTML.trim();
                            $find(sender.id).set_value(Fee_Rate);
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                PreventBackSpaceTemp(sender, args);
            }

            function rntbPayRun_OnKeyDown(sender, args) {
                var currentRecIndex = $find("<%= rgNetworkFeeSetup.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                if (IsInsert) {
                    var selIndex = $find("rgNetworkFeeSetup")._selectedIndexes;
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                            return false;
                        }
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                            alert("No previous value to copy value from.");
                            return false;
                        }
                        if (selIndex >= 0) {
                            var selectedItem = $find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems()[0];
                            var Run_Day = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "Run_Day").children[0].innerText.trim();
                            sender.control.set_value(Run_Day);
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                else if (IsInsert == false) {
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("rgNetworkFeeSetup").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                            var PayRunPrevRow = $find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            Run_Day = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(PayRunPrevRow, "Run_Day").children[0].innerHTML.trim();
                            $find(sender.id).set_value(Run_Day);
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                PreventBackSpaceTemp(sender, args);
            }

            function rtbEmailPDF_OnKeyDown(sender, args) {
                var currentRecIndex = $find("<%= rgNetworkFeeSetup.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                if (IsInsert) {
                    var selIndex = $find("rgNetworkFeeSetup")._selectedIndexes;
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                            return false;
                        }
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                            alert("No previous value to copy value from.");
                            return false;
                        }
                        if (selIndex >= 0) {
                            var selectedItem = $find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems()[0];
                            var Email_PDF = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "Email_PDF").children[0].children[0].innerText;
                            sender.control.set_value(Email_PDF);
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                else if (IsInsert == false) {
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("rgNetworkFeeSetup").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                            var PDFPrevRow = $find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            var Email_PDF = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(PDFPrevRow, "Email_PDF").children[0].children[0].innerHTML;
                            $find(sender.id).set_value(Email_PDF);
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                PreventBackSpaceTemp(sender, args);
            }

            function rtbEmailXLS_OnKeyDown(sender, args) {
                var currentRecIndex = $find("<%= rgNetworkFeeSetup.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                if (IsInsert) {
                    var selIndex = $find("rgNetworkFeeSetup")._selectedIndexes;
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                            return false;
                        }
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                            alert("No previous value to copy value from.");
                            return false;
                        }
                        if (selIndex >= 0) {
                            var selectedItem = $find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems()[0];
                            var Email_Xls = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(selectedItem, "Email_Xls").children[0].innerText.trim();
                            sender.control.set_value(Email_Xls);
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                else if (IsInsert == false) {
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("rgNetworkFeeSetup").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                            var XlsPrevRow = $find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            var Email_Xls = $find("rgNetworkFeeSetup").get_masterTableView().getCellByColumnUniqueName(XlsPrevRow, "Email_Xls").children[0].children[0].innerHTML;
                            $find(sender.id).set_value(Email_Xls);
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                PreventBackSpaceTemp(sender, args);
            }

            function rcbOrgUsers_onkeydown(sender, args) {
                var rgNetworkFeeSetup = $find("rgNetworkFeeSetup").get_masterTableView();
                var currentRowIndex = $find("rgNetworkFeeSetup").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                if (IsInsert) {
                    var selIndex = $find("rgNetworkFeeSetup")._selectedIndexes;
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                            return false;
                        }
                        if ($find("<%= rgNetworkFeeSetup.ClientID%>").get_masterTableView().get_dataItems().length == 1) {
                            alert("No previous value to copy value from.");
                            return false;
                        }
                        if (selIndex >= 0) {
                            sender.control.get_items().clear();
                            sender.control.showDropDown();
                            var selectedItem = rgNetworkFeeSetup.get_selectedItems()[0];
                            var UserName = rgNetworkFeeSetup.getCellByColumnUniqueName(selectedItem, "UserName").children[0].innerText.trim();
                            if (UserName != "")
                                UserName = sender.control.set_text(UserName);
                            else
                                UserName = "";
                            $find(sender.control.get_id().replace("UserName_rcbOrgUsers", "clm_route_examiner_usr_id_rtbclmrouid")).set_value(UserName);
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }
                        args.preventDefault();
                    }
                }
                else if (IsInsert == false) {
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if ($find("rgNetworkFeeSetup").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                            var clmExamPrevRow = rgNetworkFeeSetup.get_dataItems()[parseInt(currentRowIndex) + GetAddedRecordCount() - 1];
                            UserName = rgNetworkFeeSetup.getCellByColumnUniqueName(clmExamPrevRow, "UserName").children[0].innerHTML.trim();
                            clm_route_examiner_usr_id = rgNetworkFeeSetup.getCellByColumnUniqueName(clmExamPrevRow, "clm_route_examiner_usr_id").children[0].innerHTML.trim();
                            $find(sender.id.replace("UserName_rcbOrgUsers", "clm_route_examiner_usr_id_rtbclmrouid")).set_value(clm_route_examiner_usr_id);
                            $find(sender.id).set_text(UserName);
                        }
                        else {
                            alert("No previous value to copy value from.");
                        }

                        args.preventDefault();
                    }
                }
                PreventBackSpaceTemp(sender, args);
            }

            function GetAddedRecordCount() {
                var count = 0;
                var totItemCount = $find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView().get_dataItems().length;
                for (itemIndex = 0; itemIndex < totItemCount; itemIndex++) {
                    if ($find("<%= rgNetworkFeeSetup.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0)
                        count++;
                    else
                        break;
                }
                return count;
            }
            //F3 End

            //F4 option-Start
            function gridKeyDown(sender, args) {
                if (args.keyCode == 119) {
                    rbNetworkFee.click();
                }
                if (IsInsert == true) {
                    return false;
                }
                else if (args.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                    IsInsert == false
                    populateAllRec = "Y";
                    var rgNetworkFeeSetup = $find("<%= rgNetworkFeeSetup.ClientID %>");
                    rgNetworkFeeSetup.get_masterTableView().fireCommand("InitInsert", "");
                    populateAllRec = "N";
                }
            }
            //END
          
        </script>
    </telerik:RadScriptBlock>
    <uc:ucPlanProviderNetwork ID="ucPlanProviderNetwork" runat="server"></uc:ucPlanProviderNetwork>
    <uc:ucProviderParty ID="ucProviderParty" runat="server"></uc:ucProviderParty>
    <uc:ucInsuredParty ID="ucInsuredParty" runat="server"></uc:ucInsuredParty>
    <uc:ucHotKeys ID="ucHotKeys" runat="server"></uc:ucHotKeys>
    <table id="tblNetwork" runat="server" cellpadding="0" cellspacing="0" style="table-layout: fixed;">
        <tr>
            <td>
                <table>
                    <tr>
                        <td>
                            <asp:CheckBox ID="cbActive" runat="server" Text="Active?" onclick="return cbActive_OnClick(this);" />
                        </td>
                        <td valign="top">
                        </td>
                        <td valign="top">
                        </td>
                        <td>
                            <telerik:RadButton ID="rbNetworkFee" runat="server" Text="Get NetworkFee(F8)" OnClientClicking="rbNetworkFee_OnClientClicking"
                                AutoPostBack="false">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
                <table id="tblNetworkFeeSetup" runat="server" width="100%" cellpadding="0" cellspacing="0"
                    style="table-layout: fixed;">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgNetworkFeeSetup" runat="server" TableLayout="Fixed" CellSpacing="-1"
                                AllowPaging="true" PageSize="100" AutoGenerateColumns="false" AllowCustomPaging="true"
                                AllowSorting="true" onkeydown="gridKeyDown(this,event);" GroupPanelPosition="Top"
                                AllowFilteringByColumn="true" PagerStyle-AlwaysVisible="true">
                                <ValidationSettings ValidationGroup="valNetworkFeeSetup" />
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings EnablePostBackOnRowClick="false">
                                    <ClientEvents OnCommand="rgNetworkFeeSetup_OnCommand" OnGridCreated="rgNetworkFeeSetup_OnGridCreated"
                                        OnRowDataBound="rgNetworkFeeSetup_OnRowDataBound" OnBatchEditOpening="rgNetworkFeeSetup_OnBatchEditOpening"
                                        OnBatchEditClosed="rgNetworkFeeSetup_OnBatchEditClosed" OnBatchEditOpened="rgNetworkFeeSetup_OnBatchEditOpened"
                                        OnBatchEditCellValueChanged="rgNetworkFeeSetup_OnBatchEditCellValueChanged" />
                                    <Selecting AllowRowSelect="True" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" EditMode="Batch"
                                    AllowMultiColumnSorting="True" ClientDataKeyNames="rate_id,grp_id,Group_num,Funding_Type,network_pty_id,Pty_Num,self_funded_over_pay,pln_fnd_id,IPA_Flag,Eff_Date,Term_Date,fid_ssn,member_id,pty_id,Prov_Id,Claim_Flag,Retro_Enr,insured_pty_id,Insured_party,HeadCount_Incl_dep,Payment_Month,Fee_Rate,Run_Day,Email_PDF,Email_Xls,clm_route_examiner_usr_id,UserName,GrpName">
                                    <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                    <CommandItemSettings AddNewRecordText="Add Network Fee Setup" />
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px">
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        ToolTip="Add Network Fee Setup" CommandName="InitInsert" OnClientClick="return AddNewRecordButton_OnClientClick(this);" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Network Fee Setup"
                                                        OnClientClick="return AddNewRecordButton_OnClientClick(this);"></asp:LinkButton>
                                                </td>
                                                <td style="white-space: nowrap; width: 100px;" align="left">
                                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                        ToolTip="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this);" />
                                                </td>
                                                <td style="white-space: nowrap; width: 120px" align="left">
                                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this);"></asp:LinkButton>
                                                </td>
                                                <td style="white-space: nowrap; width: 150px;" align="left">
                                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                        ToolTip="Cancel changes" OnClientClick="return ibCanCelChanges_OnClientClick(this);" />
                                                </td>
                                                <td style="white-space: nowrap; width: 150000px;" align="left">
                                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCanCelChanges_OnClientClick(this);"></asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                    <asp:LinkButton ID="lnkNetworkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                        OnClientClick="return lnkNetworkClearFilter_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="width: 63px; white-space: nowrap">
                                                    <asp:LinkButton ID="lnkNetworkShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                        OnClientClick="return lnkNetworkShowFilter_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 25px">
                                                    <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                        ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridTemplateColumn DataField="Group_num" FilterControlAltText="Filter Group_num column"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="false" DataType="System.String"
                                            HeaderText="Group Number" SortExpression="Group_num" UniqueName="Group_num" CurrentFilterFunction="StartsWith">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" TabIndex="1"
                                                    Width="80px" DropDownWidth="830px" HighlightTemplatedItems="true" DataTextField="grp_num"
                                                    DataValueField="grp_id" MaxLength="10" AutoPostBack="false" EnableLoadOnDemand="true"
                                                    MarkFirstMatch="true" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                    OnClientDropDownOpening="rcbGroup_OnClientDropDownOpening" OnClientItemsRequested="NetworkSetup_OnClientItemsRequested"
                                                    OnClientKeyPressing="NetworkSetup_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                    OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" Onkeydown="return rcbGroup_onkeydown(this,event);">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 80px; vertical-align: top">
                                                                    <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 80px; vertical-align: top">
                                                                    <asp:Label ID="lblPlanType" runat="server" Text="Plan Type"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 100px; vertical-align: top">
                                                                    <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 100px; vertical-align: top">
                                                                    <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 85px; vertical-align: top">
                                                                    <asp:Label ID="lblFundingType" runat="server" Text="Funding Type"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 100px; vertical-align: top">
                                                                    <asp:Label ID="lblNetwork" runat="server" Text="Network"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 150px; vertical-align: top">
                                                                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 150px; vertical-align: top">
                                                                    <asp:Label ID="lblNetworkName" runat="server" Text="Network Name"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate> 
                                                       <table>
                                                          <tr>
                                                            <td align="left" style="width: 80px; valign="top">
                                                                #= Text #  
                                                            </td>
                                                            <td align="left" style="width: 80px; valign="top">
                                                             #= Attributes.pln_typ_code #   
                                                            </td>
                                                            <td align="left" style="width: 100px; valign="top">
                                                            #= Attributes.effective_date #  
                                                            </td>
                                                            <td align="left" style="width: 100px; valign="top">
                                                             #= Attributes.termination_date #  
                                                            </td>
                                                            <td align="left" style="width: 80px; valign="top">
                                                             #= Attributes.pln_fnd_typ_code #  
                                                            </td>
                                                            <td align="left" style="width: 60px; valign="top">
                                                            #= Attributes.Network #  
                                                            </td>
                                                            <td align="left" style="width: 150px; valign="top">
                                                            #= Attributes.name #  
                                                            </td>
                                                            <td align="left" style="width: 150px; valign="top">
                                                            #= Attributes.NetworkName #  
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Path="../wsClaims.asmx" Method="GetGroups">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                                <asp:ImageButton ID="imgSearchGrpnum" runat="server" text="Enter Value Of Find" ImageUrl="~/Picture/FindImage.jpg"
                                                    Style="vertical-align: top" Width="18px" OnClientClick="return imgSearchGrpnum_OnClientClicked(this)" />
                                                <asp:Label ID="lblrfvGrpNum" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <asp:RequiredFieldValidator ID="rvGrpNum" runat="server" ControlToValidate="rcbGroup"
                                                    Display="Dynamic" ValidateEmptyText="true" ErrorMessage="<br/>Please select<br/> Group Number"
                                                    ValidationGroup="valNetworkFeeSetup" ForeColor="Red"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= Group_num #
                                            </ClientItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                Wrap="False" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Funding_Type" FilterControlAltText="Filter Funding_Type column"
                                            AutoPostBackOnFilter="false" HeaderText="Funding Type" FilterControlWidth="70%"
                                            CurrentFilterFunction="StartsWith" DataType="System.String" SortExpression="Funding_Type"
                                            UniqueName="Funding_Type">
                                            <EditItemTemplate>
                                                <asp:Label ID="lblplnfndtyp" SkinID="NoBold" runat="server"></asp:Label>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= Funding_Type #
                                            </ClientItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="110px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="110px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Pty_Num" FilterControlAltText="Filter Pty_Num column"
                                            DataType="System.String" AutoPostBackOnFilter="false" HeaderText="Network Party"
                                            FilterControlWidth="70%" SortExpression="Pty_Num" UniqueName="Pty_Num" CurrentFilterFunction="StartsWith">
                                            <EditItemTemplate>
                                                <asp:Label ID="lblEditPtynum" SkinID="NoBold" runat="server"></asp:Label>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= Pty_Num #
                                            </ClientItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="105px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="105px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="IPA_Flag" FilterControlAltText="Filter IPA_Flag column"
                                            HeaderText="IPA?" SortExpression="IPA_Flag" UniqueName="IPA_Flag" FilterControlWidth="60%"
                                            DataType="System.String">
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbIpaFlag" runat="server" TabIndex="2" CssClass="SmallCheckbox" />
                                            </EditItemTemplate>
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbIpaFlag" runat="server" Width="60px" OnClientKeyPressing="NetworkSetup_OnClientKeyPressing"
                                                    Filter="StartsWith" AutoPostBack="false" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("IPA_Flag").CurrentFilterValue %>'
                                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </FilterTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbIpaFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" HorizontalAlign="Center" Width="70px"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" HorizontalAlign="Center" Width="70px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Eff_Date" DataType="System.DateTime" FilterControlAltText="Filter Eff_Date column"
                                            AutoPostBackOnFilter="false" HeaderText="Effective Date" FilterControlWidth="70%"
                                            SortExpression="Eff_Date" UniqueName="Eff_Date" CurrentFilterFunction="EqualTo">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server" Width="100px">
                                                    <DateInput ID="diEff_Date" DateFormat="MM-dd-yyyy" TabIndex="3" runat="server" OnKeyDown="return EffDate_OnKeyDown(this,event);">
                                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblrfvEffectiveDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvEffectiveDate" runat="server" ControlToValidate="rdpEffectiveDate"
                                                    ErrorMessage="Please select<br/>EffectiveDate" ForeColor="Red" ValidationGroup="valNetworkFeeSetup"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= Eff_Date #
                                            </ClientItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="125px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="125px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Term_Date" DataType="System.DateTime" FilterControlAltText="Filter Term_Date column"
                                            AutoPostBackOnFilter="false" HeaderText="Termination Date" FilterControlWidth="70%"
                                            SortExpression="Term_Date" UniqueName="Term_Date" CurrentFilterFunction="EqualTo">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpTerminationDate" runat="server" Width="100px">
                                                    <DateInput ID="diTerm_Date" DateFormat="MM-dd-yyyy" runat="server" TabIndex="4" OnKeyDown="return TermDate_OnKeyDown(this,event);">
                                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= Term_Date #
                                            </ClientItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="125px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="125px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="fid_ssn" FilterControlAltText="Filter fid_ssn column"
                                            AutoPostBackOnFilter="false" HeaderText="Provider Party" DataType="System.String"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" SortExpression="fid_ssn"
                                            UniqueName="fid_ssn">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbInsProviderssn" runat="server" AppendDataBoundItems="true"
                                                    DataTextField="fid_ssn" DataValueField="pty_id" Width="85px" DropDownWidth="700px"
                                                    HighlightTemplatedItems="true" TabIndex="5" AutoPostBack="false" OnClientDropDownClosing="rcbInsProviderssn_OnClientDropDownClosing"
                                                    EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientItemsRequesting="rcbInsProviderssn_OnClientItemsRequesting"
                                                    OnClientItemsRequested="NetworkSetup_OnClientItemsRequested" OnKeyDown="return rcbInsProviderssn_OnKeyDown(this,event);"
                                                    MaxLength="12" OnClientDropDownClosed="rcbInsProviderssn_OnClientDropDownClosed"
                                                    OnClientDropDownOpening="rcbInsProviderssn_OnClientDropDownOpening" OnClientKeyPressing="NetworkSetup_OnClientKeyPressing"
                                                    ChangeTextOnKeyBoardNavigation="true">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 80px; vertical-align: top">
                                                                    <asp:Label ID="lblFidSSN" runat="server" Text="SSN"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 80px; vertical-align: top">
                                                                    <asp:Label ID="lblPartyID" runat="server" Text="Party ID"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 100px; vertical-align: top">
                                                                    <asp:Label ID="lblPtyName" runat="server" Text="Pty Name"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 140px; vertical-align: top">
                                                                    <asp:Label ID="lblAddress" runat="server" Text="Address"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 100px; vertical-align: top">
                                                                    <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 100px; vertical-align: top">
                                                                    <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 100px; vertical-align: top">
                                                                    <asp:Label ID="lblAddressType" runat="server" Text="Address Type"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate> 
                                                               <table>
                                                                <tr>
                                                                 <td align="left" style="width: 80px; valign="top">
                                                                   #= Text #  
                                                                 </td>
                                                                 <td align="left" style="width: 80px; valign="top">
                                                                   #= Attributes.pty_id #   
                                                                </td>
                                                                <td align="left" style="width: 100px; valign="top">
                                                                  #= Attributes.pty_name #  
                                                                </td>
                                                               <td align="left" style="width: 140px; valign="top">
                                                                  #= Attributes.address #  
                                                               </td>
                                                               <td align="left" style="width: 100px; valign="top">
                                                                  #= Attributes.effective_date #  
                                                               </td>
                                                               <td align="left" style="width: 100px; valign="top">
                                                                 #= Attributes.termination_date #  
                                                               </td>
                                                               <td align="left" style="width: 100px; valign="top">
                                                                 #= Attributes.address_type #  
                                                               </td>
                                                             </tr>
                                                          </table>
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbProviderParty">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                                <asp:ImageButton ID="imgSearchProviderParty" runat="server" text="Enter Value Of Find"
                                                    Style="vertical-align: top" ImageUrl="~/Picture/FindImage.jpg" Width="18px" OnClientClick="return imgSearchProviderParty_OnClientClicked(this)" />
                                                <asp:Label ID="lblrfvproviderssn" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <asp:RequiredFieldValidator ID="rvproviderssn" runat="server" ControlToValidate="rcbInsProviderssn"
                                                    Display="Dynamic" ValidateEmptyText="true" ErrorMessage="<br/>Please select<br/>Provider Party"
                                                    ValidationGroup="valNetworkFeeSetup" ForeColor="Red"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= fid_ssn #
                                            </ClientItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="125px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="125px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Prov_Id" FilterControlAltText="Filter Prov_Id column"
                                            AutoPostBackOnFilter="false" HeaderText="Provider ID" DataType="System.Int32"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="65%" SortExpression="Prov_Id"
                                            UniqueName="Prov_Id">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbInsProviderid" ReadOnly="true" runat="server" MaxLength="10"
                                                    Width="55px" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                             #= Prov_Id #
                                            </ClientItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="100px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="100px" HorizontalAlign="Right" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Claim_Flag" FilterControlAltText="Filter Claim_Flag column"
                                            HeaderText="Create Claim?" SortExpression="Claim_Flag" FilterControlWidth="65%"
                                            UniqueName="Claim_Flag" DataType="System.String">
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbCreateClmFlag" TabIndex="6" runat="server" CssClass="SmallCheckbox" />
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbCreateClmFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                            </ItemTemplate>
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbCreateClmFlag" runat="server" Width="65px" OnClientKeyPressing="NetworkSetup_OnClientKeyPressing"
                                                    AutoPostBack="false" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Claim_Flag").CurrentFilterValue %>'
                                                    Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </FilterTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" HorizontalAlign="Center" Width="100px"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Retro_Enr" FilterControlAltText="Filter Retro_Enr column"
                                            FilterControlWidth="70%" HeaderText="Retro ENR?" SortExpression="Retro_Enr" UniqueName="Retro_Enr"
                                            DataType="System.String">
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbRetroFlag" TabIndex="7" runat="server" CssClass="SmallCheckbox" />
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbRtrFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                            </ItemTemplate>
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbRetroFlag" runat="server" Width="65px" OnClientKeyPressing="NetworkSetup_OnClientKeyPressing"
                                                    Filter="StartsWith" AutoPostBack="false" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Retro_Enr").CurrentFilterValue %>'
                                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </FilterTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="95px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="95px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Insured_party" FilterControlAltText="Filter Insured_party column"
                                            DataType="System.String" AutoPostBackOnFilter="false" HeaderText="Insured Party"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="65%" SortExpression="Insured_party"
                                            UniqueName="Insured_party">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbInsuredPersonssn" runat="server" AppendDataBoundItems="true"
                                                    DataTextField="fid_ssn" DataValueField="pty_id" Width="80px" DropDownWidth="480px"
                                                    HighlightTemplatedItems="true" TabIndex="8" AutoPostBack="false" EnableLoadOnDemand="true"
                                                    MarkFirstMatch="true" OnKeyDown="return rcbInsuredPersonssn_OnKeyDown(this,event);"
                                                    OnClientItemsRequesting="rcbInsuredPersonssn_OnClientItemsRequesting" OnClientItemsRequested="NetworkSetup_OnClientItemsRequested"
                                                    OnClientDropDownClosed="rcbInsuredPersonssn_OnClientDropDownClosed" OnClientDropDownOpening="rcbInsuredPersonssn_OnClientDropDownOpening"
                                                    OnClientKeyPressing="NetworkSetup_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 80px; vertical-align: top">
                                                                    <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                                                </td>
                                                                 <td align="left" style="width: 100px; vertical-align: top">
                                                                    <asp:Label ID="lblMemberId" runat="server" Text="Member ID"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 150px; vertical-align: top">
                                                                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 100px; vertical-align: top">
                                                                    <asp:Label ID="lblDOB" runat="server" Text="DOB"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 50px; vertical-align: top">
                                                                    <asp:Label ID="lblGender" runat="server" Text="Gender"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate> 
                                                                 <table>
                                                                   <tr>
                                                                      <td align="left" style="width: 80px; valign="top">
                                                                       #= Text #  
                                                                      </td>
                                                                       <td align="left" style="width: 100px; valign="top">
                                                                      #= Attributes.member_id #   
                                                                      </td>
                                                                      <td align="left" style="width: 150px; valign="top">
                                                                      #= Attributes.pty_name #   
                                                                      </td>
                                                                      <td align="left" style="width: 100px; valign="top">
                                                                      #= Attributes.birth_date #  
                                                                      </td>
                                                                      <td align="left" style="width: 50px; valign="top">
                                                                      #= Attributes.gender #  
                                                                      </td>
                                                                  </tr>
                                                               </table>
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbInsuredPersonssn">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                                <asp:ImageButton ID="imgPartysearch" runat="server" text="Enter Value Of Find" ImageUrl="~/Picture/FindImage.jpg"
                                                    Style="vertical-align: top" Width="18px" OnClientClick="return imgPartysearch_OnClientClicked(this)" />
                                                <asp:Label ID="lblrfvInsuredssn" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <asp:RequiredFieldValidator ID="rvInsuredPersonssn" runat="server" ControlToValidate="rcbInsuredPersonssn"
                                                    Display="Dynamic" ValidateEmptyText="true" ErrorMessage="<br/>Please select<br/>Insured Party"
                                                    ValidationGroup="valNetworkFeeSetup" ForeColor="Red"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= Insured_party #
                                            </ClientItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="member_id" FilterControlAltText="Filter member_id column"
                                            AutoPostBackOnFilter="false" HeaderText="Insured Member ID" DataType="System.String" 
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="65%" SortExpression="member_id"
                                            UniqueName="member_id">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbMemberId" ReadOnly="true" runat="server" MaxLength="10"
                                                    Width="130px" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                             #= member_id #
                                            </ClientItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="HeadCount_Incl_dep" FilterControlAltText="Filter HeadCount_Incl_dep column"
                                            HeaderText="Incl Dep?" SortExpression="HeadCount_Incl_dep" UniqueName="HeadCount_Incl_dep"
                                            FilterControlWidth="70%" DataType="System.String">
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbIncldep" runat="server" TabIndex="9" CssClass="SmallCheckbox" />
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbIncdep" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                            </ItemTemplate>
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbInclDep" runat="server" Width="65px" OnClientKeyPressing="NetworkSetup_OnClientKeyPressing"
                                                    SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("HeadCount_Incl_dep").CurrentFilterValue %>'
                                                    Filter="StartsWith" AutoPostBack="false" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </FilterTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="75px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="75px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Payment_Month" FilterControlAltText="Filter Payment_Month column"
                                            HeaderText="Payment Month" SortExpression="Payment_Month" UniqueName="Payment_Month"
                                            FilterControlWidth="70%" DataType="System.String">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbPaymentMonth" TabIndex="10" runat="server" Width="85px"
                                                    EnableLoadOnDemand="true" DropDownWidth="103px" MarkFirstMatch="true" Filter="StartsWith"
                                                    OnKeyDown="return rcbPaymentMonth_OnKeyDown(this,event)" HighlightTemplatedItems="true"
                                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="NetworkSetup_OnClientKeyPressing">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="CURRENT" Value="CURRENT" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="LAST" Value="LAST" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= Payment_Month #
                                            </ClientItemTemplate>
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbPaymntMonth" runat="server" Width="100px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Payment_Month").CurrentFilterValue %>'
                                                    OnClientKeyPressing="NetworkSetup_OnClientKeyPressing" AutoPostBack="false" Filter="StartsWith"
                                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="CURRENT" Value="C" />
                                                        <telerik:RadComboBoxItem runat="server" Text="LAST" Value="L" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </FilterTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="110px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="110px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Fee_Rate" FilterControlAltText="Filter Fee_Rate column"
                                            AutoPostBackOnFilter="false" HeaderText="Fee Rate" DataType="System.Decimal"
                                            FilterControlWidth="65%" SortExpression="Fee_Rate" UniqueName="Fee_Rate" CurrentFilterFunction="StartsWith">
                                            <EditItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="border-style: none;">
                                                            <telerik:RadNumericTextBox ID="rntbFeeRate" runat="server" TabIndex="11" Width="60px"
                                                                NumberFormat-DecimalDigits="2" MaxLength="12" OnKeyDown="return rntbFeeRate_OnKeyDown(this,event);">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </telerik:RadNumericTextBox>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= Fee_Rate #
                                            </ClientItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="80px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="80px" HorizontalAlign="Right" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Run_Day" FilterControlAltText="Filter Run_Day column"
                                            AutoPostBackOnFilter="false" HeaderText="Pay Run" DataType="System.Int32" FilterControlWidth="70%"
                                            SortExpression="Run_Day" UniqueName="Run_Day" CurrentFilterFunction="StartsWith">
                                            <EditItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="border-style: none;">
                                                            <telerik:RadNumericTextBox ID="rntbPayRun" runat="server" TabIndex="12" Width="60px"
                                                                MaxLength="2" NumberFormat-DecimalDigits="0" OnKeyDown="return rntbPayRun_OnKeyDown(this,event);">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblrfvPayRun" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        </td>
                                                    </tr>
                                                </table>
                                                <asp:RangeValidator ID="rvPayRun" runat="server" ControlToValidate="rntbPayRun" MinimumValue="-99"
                                                    Type="Integer" MaximumValue="99" ErrorMessage="Must be in range <br /> -99 to 99"
                                                    ForeColor="Red" ValidationGroup="valNetworkFeeSetup" Display="Dynamic"></asp:RangeValidator>
                                                <asp:RequiredFieldValidator ID="rfvPayRun" runat="server" ErrorMessage="Please enter<br/>Pay Run "
                                                    ForeColor="Red" ValidationGroup="valNetworkFeeSetup" Display="Dynamic" ControlToValidate="rntbPayRun"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= Run_Day #
                                            </ClientItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="90px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="90px" HorizontalAlign="Right" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Email_PDF" FilterControlAltText="Filter Email_PDF column"
                                            AutoPostBackOnFilter="false" HeaderText="Email In PDF" FilterControlWidth="78%"
                                            SortExpression="Email_PDF" UniqueName="Email_PDF" DataType="System.String" CurrentFilterFunction="StartsWith">
                                            <EditItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="border-style: none;">
                                                            <telerik:RadTextBox ID="rtbEmailPDF" TabIndex="13" runat="server" MaxLength="300"
                                                                OnKeyDown="return rtbEmailPDF_OnKeyDown(this,event);" Style="text-transform: uppercase"
                                                                Width="200px">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </telerik:RadTextBox>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblEmailPDF" SkinID="NoBold" runat="server"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="220px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="220px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Email_Xls" FilterControlAltText="Filter Email_Xls column"
                                            DataType="System.String" AutoPostBackOnFilter="false" HeaderText="Email In XLS"
                                            FilterControlWidth="78%" SortExpression="Email_Xls" UniqueName="Email_Xls" CurrentFilterFunction="StartsWith">
                                            <EditItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="border-style: none;">
                                                            <telerik:RadTextBox ID="rtbEmailXLS" TabIndex="14" runat="server" Width="200px" MaxLength="300"
                                                                OnKeyDown="return rtbEmailXLS_OnKeyDown(this,event);" Style="text-transform: uppercase">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </telerik:RadTextBox>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblEmailXLS" SkinID="NoBold" runat="server"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="220px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="220px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="UserName" FilterControlAltText="Filter UserName column"
                                            AutoPostBackOnFilter="false" HeaderText="Claim Examiner" DataType="System.String"
                                            FilterControlWidth="75%" SortExpression="UserName" UniqueName="UserName" CurrentFilterFunction="StartsWith">
                                            <InsertItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="border-style: none;">
                                                            <telerik:RadComboBox ID="rcbOrgUsers" runat="server" AppendDataBoundItems="true"
                                                                Height="200" Width="100px" DropDownWidth="360px" OnClientDropDownOpening="rcbOrgUsers_OnClientDropDownOpening"
                                                                OnClientDropDownClosed="rcbOrgUsers_OnClientDropDownClosed" OnClientKeyPressing="NetworkSetup_OnClientKeyPressing"
                                                                TabIndex="15" HighlightTemplatedItems="true" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                                onkeydown="return rcbOrgUsers_onkeydown(this,event);" AutoPostBack="false" ChangeTextOnKeyBoardNavigation="true">
                                                                <WebServiceSettings Path="NetworkFeeSetup.aspx" Method="GetClaimExaminer">
                                                                </WebServiceSettings>
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td align="left" style="width: 120px; vertical-align: top">
                                                                                <asp:Label ID="lblUserName" runat="server" Text="Username">
                                                                                </asp:Label>
                                                                            </td>
                                                                            <td align="left" style="width: 120px; vertical-align: top">
                                                                                <asp:Label ID="lblLastName" runat="server" Text="Last Name">
                                                                                </asp:Label>
                                                                            </td>
                                                                            <td align="left" style="width: 120px; vertical-align: top">
                                                                                <asp:Label ID="lblFirstName" runat="server" Text="First Name">
                                                                                </asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ClientItemTemplate>
                                                               <table>
                                                                 <tr>
                                                                   <td valign="top" width="120px" valign="top">
                                                                    #= Text #
                                                                   </td>
                                                                   <td valign="top" width="120px" valign="top">
                                                                    #= Attributes.lastname #
                                                                   </td>
                                                                   <td valign="top" width="120px" valign="top">
                                                                   #= Attributes.firstname #
                                                                  </td>
                                                               </tr>
                                                              </table>
                                                                </ClientItemTemplate>
                                                            </telerik:RadComboBox>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </InsertItemTemplate>
                                            <ClientItemTemplate>
                                            #= UserName #
                                            </ClientItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="GrpName" FilterControlAltText="Filter GrpName column"
                                            AutoPostBackOnFilter="false" HeaderText="Group Name" DataType="System.String"
                                            FilterControlWidth="90%" SortExpression="GrpName" UniqueName="GrpName" CurrentFilterFunction="StartsWith">
                                            <EditItemTemplate>
                                                <asp:Label ID="lblGrpName" SkinID="NoBold" runat="server"></asp:Label>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                             #= GrpName #
                                            </ClientItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="280px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="280px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="grp_id" HeaderText="" SortExpression="grp_id"
                                            UniqueName="grp_id">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbgrpid" runat="server" Width="0px">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                             #= grp_id #
                                            </ClientItemTemplate>
                                            <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="network_pty_id" HeaderText="" SortExpression="network_pty_id"
                                            UniqueName="network_pty_id">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbnetid" runat="server" Width="50px">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= network_pty_id #
                                            </ClientItemTemplate>
                                            <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="pln_fnd_id" HeaderText="" SortExpression="pln_fnd_id"
                                            UniqueName="pln_fnd_id">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbplfndid" runat="server" Width="50px">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= pln_fnd_id #
                                            </ClientItemTemplate>
                                            <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="insured_pty_id" HeaderText="" SortExpression="insured_pty_id"
                                            UniqueName="insured_pty_id">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbinsurd" runat="server" Width="50px">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= insured_pty_id #
                                            </ClientItemTemplate>
                                            <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="clm_route_examiner_usr_id" HeaderText="" SortExpression="clm_route_examiner_usr_id"
                                            UniqueName="clm_route_examiner_usr_id">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbclmrouid" runat="server" Width="50px">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= clm_route_examiner_usr_id #
                                            </ClientItemTemplate>
                                            <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="self_funded_over_pay" HeaderText="" SortExpression="self_funded_over_pay"
                                            UniqueName="self_funded_over_pay">
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbself" runat="server" Enabled="false" />
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= self_funded_over_pay #
                                            </ClientItemTemplate>
                                            <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommand">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False"
                                                Font-Bold="false" />
                                            <ItemStyle HorizontalAlign="Center" Width="50px" Wrap="False" VerticalAlign="Top"
                                                Font-Bold="true" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <telerik:RadListBox ID="rlNetworkFee" runat="server" Style="display: none">
                            </telerik:RadListBox>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
